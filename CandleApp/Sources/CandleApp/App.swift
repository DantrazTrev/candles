import SwiftUI
import AppKit

@main
struct CandleApp: App {
    @StateObject private var lightManager = WizLightManager()

    var body: some Scene {
        MenuBarExtra("🕯️", systemImage: "candle.fill") {
            CandleMenuView()
                .environmentObject(lightManager)
        }
        .menuBarExtraStyle(.window)

        WindowGroup {
            ContentView()
                .environmentObject(lightManager)
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentSize)
    }
}

struct ContentView: View {
    @EnvironmentObject var lightManager: WizLightManager
    @State private var showingRoomCreation = false
    @State private var newRoomName = ""
    @State private var newRoomIcon = "🏠"

    var body: some View {
        VStack(spacing: 20) {
            HeaderView()

            ScrollView {
                LazyVStack(spacing: 16) {
                    ForEach(lightManager.rooms) { room in
                        RoomView(room: room)
                    }
                }
                .padding(.horizontal)
            }

            Spacer()

            HStack {
                ElegantButton(title: "Discover Lights", icon: "magnifyingglass") {
                    lightManager.discoverLights()
                }

                ElegantButton(title: "Add Room", icon: "plus") {
                    showingRoomCreation = true
                }
            }
            .padding()
        }
        .frame(width: 400, height: 600)
        .background(Color(.windowBackgroundColor))
        .sheet(isPresented: $showingRoomCreation) {
            RoomCreationView(roomName: $newRoomName, roomIcon: $newRoomIcon) {
                lightManager.addRoom(name: newRoomName, icon: newRoomIcon)
                newRoomName = ""
                newRoomIcon = "🏠"
                showingRoomCreation = false
            }
        }
        .onAppear {
            lightManager.discoverLights()
        }
    }
}

struct CandleMenuView: View {
    @EnvironmentObject var lightManager: WizLightManager

    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: "candle.fill")
                    .foregroundColor(.orange)
                Text("Candle")
                    .font(.headline)
                    .fontWeight(.medium)
            }
            .padding(.top, 8)

            Divider()

            if lightManager.discoveredLights.isEmpty {
                Text("No lights discovered")
                    .foregroundColor(.secondary)
                    .font(.caption)
                    .padding(.vertical, 4)
            } else {
                ForEach(lightManager.discoveredLights, id: \.ip) { light in
                    MenuLightRow(light: light)
                }
            }

            Divider()

            Button("Toggle All") {
                lightManager.toggleAllLights()
            }
            .buttonStyle(.plain)
            .padding(.vertical, 4)

            Button("Quit Candle") {
                NSApplication.shared.terminate(nil)
            }
            .buttonStyle(.plain)
            .padding(.bottom, 8)
        }
        .frame(width: 200)
        .onAppear {
            if lightManager.discoveredLights.isEmpty {
                lightManager.discoverLights()
            }
        }
    }
}

struct HeaderView: View {
    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: "candle.fill")
                    .font(.title)
                    .foregroundColor(.orange)
                Text("Candle")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
            }

            Text("Smart Light Control")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.top)
    }
}

struct RoomView: View {
    let room: Room
    @EnvironmentObject var lightManager: WizLightManager

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(room.icon)
                    .font(.title2)
                Text(room.name)
                    .font(.headline)
                    .fontWeight(.semibold)

                Spacer()

                Button(action: {
                    lightManager.toggleRoomLights(room: room)
                }) {
                    Image(systemName: "power")
                        .foregroundColor(.orange)
                        .font(.title3)
                }
                .buttonStyle(.plain)
            }

            if room.lightIPs.isEmpty {
                Text("No lights in this room")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.leading, 30)
            } else {
                VStack(spacing: 8) {
                    ForEach(room.lightIPs, id: \.self) { ip in
                        if let light = lightManager.discoveredLights.first(where: { $0.ip == ip }) {
                            ElegantLightRow(light: light)
                        }
                    }
                }
                .padding(.leading, 30)
            }
        }
        .padding()
        .background(Color(.controlBackgroundColor))
        .cornerRadius(12)
    }
}

struct ElegantLightRow: View {
    let light: WizLight
    @EnvironmentObject var lightManager: WizLightManager

    var body: some View {
        HStack {
            Circle()
                .fill(light.isOn ? Color.orange : Color.gray)
                .frame(width: 12, height: 12)

            VStack(alignment: .leading, spacing: 2) {
                Text(light.name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                Text(light.ip)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            Button(action: {
                lightManager.toggleLight(light)
            }) {
                Image(systemName: light.isOn ? "lightbulb.fill" : "lightbulb")
                    .foregroundColor(light.isOn ? .orange : .gray)
                    .font(.title3)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color(.quaternaryLabelColor).opacity(0.3))
        .cornerRadius(8)
    }
}

struct MenuLightRow: View {
    let light: WizLight
    @EnvironmentObject var lightManager: WizLightManager

    var body: some View {
        Button(action: {
            lightManager.toggleLight(light)
        }) {
            HStack {
                Circle()
                    .fill(light.isOn ? Color.orange : Color.gray)
                    .frame(width: 8, height: 8)

                Text(light.name)
                    .font(.caption)

                Spacer()

                Image(systemName: light.isOn ? "lightbulb.fill" : "lightbulb")
                    .foregroundColor(light.isOn ? .orange : .gray)
                    .font(.caption)
            }
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 8)
        .padding(.vertical, 2)
    }
}

struct ElegantButton: View {
    let title: String
    let icon: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                    .font(.caption)
                Text(title)
                    .font(.caption)
                    .fontWeight(.medium)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(Color(.controlBackgroundColor))
            .foregroundColor(.primary)
            .cornerRadius(8)
        }
        .buttonStyle(.plain)
    }
}

struct RoomCreationView: View {
    @Binding var roomName: String
    @Binding var roomIcon: String
    let onCreate: () -> Void

    private let roomIcons = ["🏠", "🛏️", "🍽️", "📺", "🚿", "🏢", "🏖️", "⭐"]

    var body: some View {
        VStack(spacing: 20) {
            Text("Create New Room")
                .font(.headline)
                .fontWeight(.semibold)

            TextField("Room Name", text: $roomName)
                .textFieldStyle(.roundedBorder)

            VStack(alignment: .leading, spacing: 8) {
                Text("Choose Icon:")
                    .font(.caption)
                    .foregroundColor(.secondary)

                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 8) {
                    ForEach(roomIcons, id: \.self) { icon in
                        Button(action: {
                            roomIcon = icon
                        }) {
                            Text(icon)
                                .font(.title2)
                                .frame(width: 40, height: 40)
                                .background(roomIcon == icon ? Color.orange.opacity(0.3) : Color.clear)
                                .cornerRadius(8)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            HStack {
                Button("Cancel") {
                    roomName = ""
                    roomIcon = "🏠"
                }
                .buttonStyle(.plain)

                Spacer()

                Button("Create") {
                    onCreate()
                }
                .buttonStyle(.borderedProminent)
                .disabled(roomName.isEmpty)
            }
        }
        .padding()
        .frame(width: 300)
    }
}