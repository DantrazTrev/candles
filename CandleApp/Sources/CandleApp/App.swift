import SwiftUI

@main
struct SimpleCandleApp: App {
    @StateObject private var lightManager = WizLightManager()

    var body: some Scene {
        WindowGroup {
            SimpleContentView()
                .frame(minWidth: 700, minHeight: 500)
                .environmentObject(lightManager)
        }
        .windowResizability(.contentSize)

        MenuBarExtra("🕯️", systemImage: "candle.fill") {
            CandleMenuView()
                .environmentObject(lightManager)
        }
    }
}

struct SimpleContentView: View {
    @EnvironmentObject var lightManager: WizLightManager
    @State private var selectedLight: WizLight?

    var body: some View {
        VStack(spacing: 0) {
            // Clean Header
            VStack(spacing: 12) {
                HStack(spacing: 12) {
                    Image(systemName: "lightbulb.fill")
                        .font(.title)
                        .foregroundColor(.orange)

                    Text("Candle")
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundColor(.primary)

                    Spacer()

                    // Status indicator
                    HStack(spacing: 6) {
                        Circle()
                            .fill(lightManager.isDiscovering ? .orange : (lightManager.lights.isEmpty ? .red : .green))
                            .frame(width: 8, height: 8)
                            .scaleEffect(lightManager.isDiscovering ? 1.3 : 1.0)
                            .animation(.easeInOut(duration: 1).repeatForever(autoreverses: true), value: lightManager.isDiscovering)

                        Text(lightManager.lights.isEmpty ? "No lights" : "\(lightManager.lights.count) lights")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }

                Text(lightManager.statusMessage)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding()
            .background(Color(.controlBackgroundColor))

            // Content
            VStack(spacing: 16) {
                // Control Buttons
                HStack(spacing: 12) {
                    ElegantButton(
                        icon: "magnifyingglass",
                        label: "Discover",
                        color: .blue,
                        isLoading: lightManager.isDiscovering
                    ) {
                        Task {
                            await lightManager.discoverLights()
                        }
                    }

                    ElegantButton(
                        icon: "arrow.triangle.2.circlepath",
                        label: "Toggle All",
                        color: .orange
                    ) {
                        Task {
                            await lightManager.toggleAllLights()
                        }
                    }

                    ElegantButton(
                        icon: "power",
                        label: "All Off",
                        color: .red
                    ) {
                        Task {
                            await lightManager.turnAllOff()
                        }
                    }
                }
                .padding(.horizontal)

                // Lights List
                if !lightManager.lights.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Image(systemName: "house.fill")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text("Discovered Lights")
                                .font(.headline)
                                .fontWeight(.medium)
                            Spacer()
                        }
                        .padding(.horizontal)

                        ScrollView {
                            LazyVStack(spacing: 8) {
                                ForEach(lightManager.lights) { light in
                                    ElegantLightRow(
                                        light: light,
                                        isSelected: selectedLight?.ip == light.ip,
                                        onSelect: { selectedLight = light },
                                        onToggle: {
                                            Task {
                                                await lightManager.toggleLight(light)
                                            }
                                        }
                                    )
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                } else {
                    VStack(spacing: 16) {
                        Image(systemName: "lightbulb.slash")
                            .font(.system(size: 48))
                            .foregroundColor(.secondary.opacity(0.6))

                        VStack(spacing: 4) {
                            Text("No lights found")
                                .font(.headline)
                                .foregroundColor(.primary)

                            Text("Make sure your Wiz lights are connected to the same network")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                        }
                    }
                    .padding()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }

                Spacer()
            }
            .padding(.top)
        }
        .background(Color(.textBackgroundColor))
        .onAppear {
            Task {
                await lightManager.discoverLights()
            }
        }
    }

}
// MARK: - Elegant UI Components

struct ElegantButton: View {
    let icon: String
    let label: String
    let color: Color
    var isLoading: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: color))
                        .scaleEffect(0.9)
                } else {
                    Image(systemName: icon)
                        .font(.title2)
                        .foregroundColor(color)
                }

                Text(label)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.controlBackgroundColor))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color(.separatorColor), lineWidth: 0.5)
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
        .disabled(isLoading)
    }
}

struct ElegantLightRow: View {
    let light: WizLight
    let isSelected: Bool
    let onSelect: () -> Void
    let onToggle: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            // Status indicator
            Circle()
                .fill(light.isOn ? Color.green : Color.red)
                .frame(width: 8, height: 8)

            // Light info
            VStack(alignment: .leading, spacing: 2) {
                Text(light.ip)
                    .font(.system(.body, design: .monospaced))
                    .fontWeight(.medium)

                Text("Wiz Smart Light • \(light.isOn ? "On" : "Off")")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            // Toggle button
            Button(action: onToggle) {
                Image(systemName: light.isOn ? "lightbulb.fill" : "lightbulb")
                    .font(.title3)
                    .foregroundColor(light.isOn ? .orange : .secondary)
            }
            .buttonStyle(PlainButtonStyle())
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(isSelected ? Color.blue.opacity(0.1) : Color(.controlBackgroundColor))
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(isSelected ? Color.orange.opacity(0.5) : Color(.separatorColor), lineWidth: isSelected ? 1 : 0.5)
                )
        )
        .onTapGesture {
            onSelect()
        }
    }
}

// MARK: - Menu Bar View
struct CandleMenuView: View {
    @EnvironmentObject var lightManager: WizLightManager

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Header
            HStack {
                Image(systemName: "candle.fill")
                    .foregroundColor(.orange)
                Text("Candle")
                    .font(.headline)
                    .fontWeight(.semibold)
                Spacer()
                Text("\(lightManager.lights.count)")
                    .font(.caption)
                    .foregroundColor(.white)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Capsule().fill(.blue))
            }
            .padding(.horizontal)

            Divider()

            // Quick actions
            Button("🔍 Discover Lights") {
                Task {
                    await lightManager.discoverLights()
                }
            }
            .disabled(lightManager.isDiscovering)

            Button("🔄 Toggle All") {
                Task {
                    await lightManager.toggleAllLights()
                }
            }
            .disabled(lightManager.lights.isEmpty)

            Button("⚫ All Off") {
                Task {
                    await lightManager.turnAllOff()
                }
            }
            .disabled(lightManager.lights.isEmpty)

            if !lightManager.lights.isEmpty {
                Divider()

                // Individual lights
                ForEach(lightManager.lights.prefix(5)) { light in
                    HStack {
                        Circle()
                            .fill(light.isOn ? .green : .red)
                            .frame(width: 8, height: 8)

                        Text(light.ip)
                            .font(.system(.caption, design: .monospaced))

                        Spacer()

                        Button(light.isOn ? "Off" : "On") {
                            Task {
                                await lightManager.toggleLight(light)
                            }
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.mini)
                    }
                    .padding(.horizontal)
                }

                if lightManager.lights.count > 5 {
                    Text("... and \(lightManager.lights.count - 5) more")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .padding(.horizontal)
                }
            }

            Divider()

            Button("Open Main App") {
                NSApp.activate(ignoringOtherApps: true)
            }

            Button("Quit Candle") {
                NSApplication.shared.terminate(nil)
            }
        }
        .padding(.vertical)
        .frame(width: 220)
    }
}
