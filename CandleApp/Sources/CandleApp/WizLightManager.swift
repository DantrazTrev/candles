import Foundation
import Network
import SwiftUI

@MainActor
class WizLightManager: ObservableObject {
    @Published var discoveredLights: [WizLight] = []
    @Published var rooms: [Room] = []

    private let persistenceManager = PersistenceManager()
    private var connections: [String: NWConnection] = [:]

    init() {
        loadRooms()
    }

    func discoverLights() {
        Task {
            await performDiscovery()
        }
    }

    private func performDiscovery() async {
        let broadcastAddresses = getBroadcastAddresses()
        var newLights: [WizLight] = []

        for broadcastIP in broadcastAddresses {
            let subnet = getSubnet(from: broadcastIP)

            await withTaskGroup(of: WizLight?.self) { group in
                for i in 1...254 {
                    let ip = "\(subnet).\(i)"
                    group.addTask {
                        await self.checkLight(at: ip)
                    }
                }

                for await light in group {
                    if let light = light {
                        newLights.append(light)
                    }
                }
            }
        }

        await MainActor.run {
            self.discoveredLights = newLights.sorted { $0.ip < $1.ip }
            self.assignLightsToRooms()
        }
    }

    private func checkLight(at ip: String) async -> WizLight? {
        return await withCheckedContinuation { continuation in
            let connection = NWConnection(
                host: NWEndpoint.Host(ip),
                port: 38899,
                using: .udp
            )

            connection.start(queue: .global())

            let message = """
            {"method":"getPilot","params":{}}
            """

            let data = message.data(using: .utf8)!

            connection.send(content: data, completion: .contentProcessed { error in
                if error != nil {
                    connection.cancel()
                    continuation.resume(returning: nil)
                    return
                }

                connection.receive(minimumIncompleteLength: 1, maximumLength: 1024) { data, _, isComplete, error in
                    connection.cancel()

                    guard let data = data,
                          let responseString = String(data: data, encoding: .utf8),
                          let responseData = responseString.data(using: .utf8),
                          let json = try? JSONSerialization.jsonObject(with: responseData) as? [String: Any],
                          let result = json["result"] as? [String: Any] else {
                        continuation.resume(returning: nil)
                        return
                    }

                    let isOn = result["state"] as? Bool ?? false
                    let brightness = result["dimming"] as? Int ?? 100
                    let name = self.getSavedLightName(for: ip) ?? "Wiz Light (\(ip.suffix(3)))"

                    let light = WizLight(
                        ip: ip,
                        name: name,
                        isOn: isOn,
                        brightness: brightness
                    )

                    continuation.resume(returning: light)
                }
            })

            DispatchQueue.global().asyncAfter(deadline: .now() + 2) {
                connection.cancel()
                continuation.resume(returning: nil)
            }
        }
    }

    func toggleLight(_ light: WizLight) {
        Task {
            await performToggle(light)
        }
    }

    private func performToggle(_ light: WizLight) async {
        let connection = NWConnection(
            host: NWEndpoint.Host(light.ip),
            port: 38899,
            using: .udp
        )

        connection.start(queue: .global())

        let newState = !light.isOn
        let message = """
        {"method":"setPilot","params":{"state":\(newState)}}
        """

        let data = message.data(using: .utf8)!

        await withCheckedContinuation { continuation in
            connection.send(content: data, completion: .contentProcessed { error in
                connection.cancel()
                continuation.resume()
            })
        }

        await MainActor.run {
            if let index = discoveredLights.firstIndex(where: { $0.ip == light.ip }) {
                discoveredLights[index].isOn = newState
            }
        }
    }

    func toggleAllLights() {
        for light in discoveredLights {
            toggleLight(light)
        }
    }

    func toggleRoomLights(room: Room) {
        let roomLights = discoveredLights.filter { room.lightIPs.contains($0.ip) }
        for light in roomLights {
            toggleLight(light)
        }
    }

    func addRoom(name: String, icon: String) {
        let newRoom = Room(name: name, icon: icon)
        rooms.append(newRoom)
        saveRooms()
    }

    func addLightToRoom(lightIP: String, roomId: UUID) {
        if let roomIndex = rooms.firstIndex(where: { $0.id == roomId }) {
            if !rooms[roomIndex].lightIPs.contains(lightIP) {
                rooms[roomIndex].lightIPs.append(lightIP)
                saveRooms()
            }
        }
    }

    func removeLightFromRoom(lightIP: String, roomId: UUID) {
        if let roomIndex = rooms.firstIndex(where: { $0.id == roomId }) {
            rooms[roomIndex].lightIPs.removeAll { $0 == lightIP }
            saveRooms()
        }
    }

    private func assignLightsToRooms() {
        let unassignedLights = discoveredLights.filter { light in
            !rooms.contains { room in
                room.lightIPs.contains(light.ip)
            }
        }

        if !unassignedLights.isEmpty && rooms.isEmpty {
            addRoom(name: "All Lights", icon: "💡")
            for light in unassignedLights {
                addLightToRoom(lightIP: light.ip, roomId: rooms.first!.id)
            }
        }
    }

    private func getBroadcastAddresses() -> [String] {
        var addresses: [String] = []
        var ifaddr: UnsafeMutablePointer<ifaddrs>?

        guard getifaddrs(&ifaddr) == 0 else { return ["192.168.1.255"] }
        guard let firstAddr = ifaddr else { return ["192.168.1.255"] }

        for ifptr in sequence(first: firstAddr, next: { $0.pointee.ifa_next }) {
            let interface = ifptr.pointee
            let addrFamily = interface.ifa_addr.pointee.sa_family

            if addrFamily == UInt8(AF_INET) {
                let name = String(cString: interface.ifa_name)

                if name.contains("en") || name.contains("wifi") || name.contains("wlan") {
                    var addr = interface.ifa_addr.pointee
                    var hostname = [CChar](repeating: 0, count: Int(NI_MAXHOST))
                    getnameinfo(&addr, socklen_t(interface.ifa_addr.pointee.sa_len),
                               &hostname, socklen_t(hostname.count),
                               nil, socklen_t(0), NI_NUMERICHOST)

                    let address = String(cString: hostname)
                    if !address.isEmpty && address != "127.0.0.1" {
                        let components = address.split(separator: ".")
                        if components.count == 4 {
                            let broadcast = "\(components[0]).\(components[1]).\(components[2]).255"
                            addresses.append(broadcast)
                        }
                    }
                }
            }
        }

        freeifaddrs(ifaddr)
        return addresses.isEmpty ? ["192.168.1.255"] : addresses
    }

    private func getSubnet(from broadcastIP: String) -> String {
        let components = broadcastIP.split(separator: ".")
        if components.count >= 3 {
            return "\(components[0]).\(components[1]).\(components[2])"
        }
        return "192.168.1"
    }

    private func getSavedLightName(for ip: String) -> String? {
        return persistenceManager.getSavedLights().first { $0.ip == ip }?.name
    }

    private func loadRooms() {
        self.rooms = persistenceManager.loadRooms()
    }

    private func saveRooms() {
        persistenceManager.saveRooms(rooms)
    }
}