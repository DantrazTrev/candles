import Foundation
import Network

class WizLightManager: ObservableObject {
    @Published var lights: [WizLight] = []
    @Published var isDiscovering = false
    @Published var statusMessage = "Ready"

    private let discoveryPort: UInt16 = 38899
    private let discoveryMessage = """
    {"method":"getPilot","params":{}}
    """

    private let persistence = PersistenceManager()

    func discoverLights() async {
        await MainActor.run {
            isDiscovering = true
            statusMessage = "🔍 Discovering lights..."
            lights.removeAll()
        }

        do {
            // Create UDP connection for broadcast
            let connection = NWConnection(
                to: .hostPort(host: "255.255.255.255", port: NWEndpoint.Port(rawValue: discoveryPort)!),
                using: .udp
            )

            connection.stateUpdateHandler = { state in
                switch state {
                case .ready:
                    print("Discovery connection ready")
                case .failed(let error):
                    print("Discovery connection failed: \(error)")
                default:
                    break
                }
            }

            connection.start(queue: .main)

            // Send discovery message
            let data = discoveryMessage.data(using: .utf8)!
            connection.send(content: data, completion: .contentProcessed { error in
                if let error = error {
                    print("Send error: \(error)")
                }
            })

            connection.cancel()

            // Scan common IPs for lights
            var discoveredLights: [WizLight] = []
            await scanCommonIPs(&discoveredLights)

            await MainActor.run {
                self.lights = discoveredLights
                self.isDiscovering = false
                if self.lights.isEmpty {
                    self.statusMessage = "❌ No lights found"
                } else {
                    self.statusMessage = "✅ Found \(self.lights.count) light(s)"

                    // Update persistence with discovered lights
                    for light in self.lights {
                        self.persistence.updateLightState(ip: light.ip, state: LightState(
                            isOn: light.isOn,
                            brightness: light.brightness,
                            red: light.red,
                            green: light.green,
                            blue: light.blue,
                            scene: light.scene
                        ))
                    }
                }
            }

        } catch {
            await MainActor.run {
                self.isDiscovering = false
                self.statusMessage = "❌ Discovery failed: \(error.localizedDescription)"
            }
        }
    }

    private func scanCommonIPs(_ discoveredLights: inout [WizLight]) async {
        // Check common IP ranges
        let baseIPs = ["192.168.1.", "192.168.0.", "10.0.0.", "172.16.0."]

        await withTaskGroup(of: WizLight?.self) { group in
            for baseIP in baseIPs {
                for i in 100...110 { // Check common range
                    let ip = "\(baseIP)\(i)"
                    group.addTask {
                        await self.checkWizLight(ip: ip)
                    }
                }
            }

            for await light in group {
                if let light = light {
                    discoveredLights.append(light)
                }
            }
        }
    }

    private func checkWizLight(ip: String) async -> WizLight? {
        return await withCheckedContinuation { continuation in
            let connection = NWConnection(
                to: .hostPort(host: NWEndpoint.Host(ip), port: NWEndpoint.Port(rawValue: discoveryPort)!),
                using: .udp
            )

            var hasResponded = false

            connection.stateUpdateHandler = { state in
                switch state {
                case .ready:
                    // Send state query to get current light status
                    let data = self.discoveryMessage.data(using: .utf8)!
                    connection.send(content: data, completion: .contentProcessed { _ in
                        // Try to receive response
                        connection.receive(minimumIncompleteLength: 1, maximumLength: 1024) { data, _, isComplete, error in
                            connection.cancel()
                            if !hasResponded {
                                hasResponded = true

                                guard let data = data,
                                      let response = String(data: data, encoding: .utf8),
                                      let jsonData = response.data(using: .utf8),
                                      let json = try? JSONSerialization.jsonObject(with: jsonData) as? [String: Any],
                                      let result = json["result"] as? [String: Any] else {
                                    continuation.resume(returning: nil)
                                    return
                                }

                                // Parse light state
                                let isOn = result["state"] as? Bool ?? false
                                let brightness = result["dimming"] as? Int ?? 255
                                let scene = result["sceneId"] as? Int ?? 12

                                var rgb = (255, 255, 255)
                                if let r = result["r"] as? Int,
                                   let g = result["g"] as? Int,
                                   let b = result["b"] as? Int {
                                    rgb = (r, g, b)
                                }

                                let light = WizLight(
                                    ip: ip,
                                    isOn: isOn,
                                    brightness: brightness,
                                    red: rgb.0,
                                    green: rgb.1,
                                    blue: rgb.2,
                                    scene: scene
                                )

                                continuation.resume(returning: light)
                            }
                        }
                    })

                    // Timeout after 500ms
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        connection.cancel()
                        if !hasResponded {
                            hasResponded = true
                            continuation.resume(returning: nil)
                        }
                    }

                case .failed(_):
                    connection.cancel()
                    if !hasResponded {
                        hasResponded = true
                        continuation.resume(returning: nil)
                    }
                default:
                    break
                }
            }

            connection.start(queue: .main)
        }
    }

    func toggleLight(_ light: WizLight) async {
        await sendCommand(to: light.ip, command: ["method": "setPilot", "params": ["state": !light.isOn]])
        // Update local state
        if let index = lights.firstIndex(where: { $0.ip == light.ip }) {
            await MainActor.run {
                lights[index].isOn.toggle()
            }
        }
    }

    func toggleAllLights() async {
        await MainActor.run {
            statusMessage = "🔄 Toggling all lights..."
        }

        let anyOn = lights.contains { $0.isOn }
        let newState = !anyOn

        await withTaskGroup(of: Void.self) { group in
            for light in lights {
                group.addTask {
                    await self.sendCommand(to: light.ip, command: [
                        "method": "setPilot",
                        "params": ["state": newState]
                    ])
                }
            }
        }

        await MainActor.run {
            for i in lights.indices {
                lights[i].isOn = newState
            }
            statusMessage = newState ? "✅ All lights turned on" : "✅ All lights turned off"
        }
    }

    func turnAllOff() async {
        await MainActor.run {
            statusMessage = "⚫ Turning all lights off..."
        }

        await withTaskGroup(of: Void.self) { group in
            for light in lights {
                group.addTask {
                    await self.sendCommand(to: light.ip, command: [
                        "method": "setPilot",
                        "params": ["state": false]
                    ])
                }
            }
        }

        await MainActor.run {
            for i in lights.indices {
                lights[i].isOn = false
            }
            statusMessage = "✅ All lights turned off"
        }
    }

    private func sendCommand(to ip: String, command: [String: Any]) async {
        do {
            let jsonData = try JSONSerialization.data(withJSONObject: command)

            let connection = NWConnection(
                to: .hostPort(host: NWEndpoint.Host(ip), port: NWEndpoint.Port(rawValue: discoveryPort)!),
                using: .udp
            )

            await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
                connection.stateUpdateHandler = { state in
                    switch state {
                    case .ready:
                        connection.send(content: jsonData, completion: .contentProcessed { _ in
                            connection.cancel()
                            continuation.resume()
                        })
                    case .failed(_):
                        connection.cancel()
                        continuation.resume()
                    default:
                        break
                    }
                }
                connection.start(queue: .main)
            }
        } catch {
            print("Failed to send command to \(ip): \(error)")
        }
    }
}

struct WizLight: Identifiable, Hashable {
    let id = UUID()
    let ip: String
    var isOn: Bool = false
    var brightness: Int = 255
    var red: Int = 255
    var green: Int = 255
    var blue: Int = 255
    var scene: Int = 12

    init(ip: String, isOn: Bool = false, brightness: Int = 255, red: Int = 255, green: Int = 255, blue: Int = 255, scene: Int = 12) {
        self.ip = ip
        self.isOn = isOn
        self.brightness = brightness
        self.red = red
        self.green = green
        self.blue = blue
        self.scene = scene
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(ip)
    }

    static func == (lhs: WizLight, rhs: WizLight) -> Bool {
        lhs.ip == rhs.ip
    }
}