import Foundation

// MARK: - Data Models
struct Room: Identifiable, Codable, Hashable {
    let id = UUID()
    var name: String
    var icon: String
    var lightIPs: [String] = []
    var createdAt = Date()

    static let defaultRooms: [Room] = [
        Room(name: "Living Room", icon: "sofa.fill"),
        Room(name: "Bedroom", icon: "bed.double.fill"),
        Room(name: "Kitchen", icon: "fork.knife"),
        Room(name: "Office", icon: "desktopcomputer"),
        Room(name: "Bathroom", icon: "bathtub.fill")
    ]
}

struct SavedLight: Identifiable, Codable {
    let id = UUID()
    let ip: String
    var name: String
    var roomID: UUID?
    var lastSeen = Date()
    var isOnline: Bool = false
    var currentState: LightState = LightState()

    var displayName: String {
        name.isEmpty ? ip : name
    }
}

struct LightState: Codable {
    var isOn: Bool = false
    var brightness: Int = 255
    var red: Int = 255
    var green: Int = 255
    var blue: Int = 255
    var scene: Int = 12
    var lastUpdated = Date()
}

// MARK: - Persistence Manager
class PersistenceManager: ObservableObject {
    @Published var rooms: [Room] = []
    @Published var savedLights: [SavedLight] = []

    private let roomsKey = "CandleApp_Rooms"
    private let lightsKey = "CandleApp_SavedLights"

    init() {
        loadData()

        // Create default rooms if none exist
        if rooms.isEmpty {
            rooms = Room.defaultRooms
            saveRooms()
        }
    }

    // MARK: - Room Management
    func addRoom(name: String, icon: String) {
        let room = Room(name: name, icon: icon)
        rooms.append(room)
        saveRooms()
    }

    func deleteRoom(_ room: Room) {
        // Remove room reference from lights
        for i in savedLights.indices {
            if savedLights[i].roomID == room.id {
                savedLights[i].roomID = nil
            }
        }

        rooms.removeAll { $0.id == room.id }
        saveRooms()
        saveLights()
    }

    func updateRoom(_ room: Room) {
        if let index = rooms.firstIndex(where: { $0.id == room.id }) {
            rooms[index] = room
            saveRooms()
        }
    }

    // MARK: - Light Management
    func saveLight(ip: String, name: String, roomID: UUID? = nil) {
        if let index = savedLights.firstIndex(where: { $0.ip == ip }) {
            savedLights[index].name = name
            savedLights[index].roomID = roomID
        } else {
            let light = SavedLight(ip: ip, name: name, roomID: roomID)
            savedLights.append(light)
        }
        saveLights()
    }

    func deleteLight(_ light: SavedLight) {
        savedLights.removeAll { $0.id == light.id }
        saveLights()
    }

    func updateLightState(ip: String, state: LightState) {
        if let index = savedLights.firstIndex(where: { $0.ip == ip }) {
            savedLights[index].currentState = state
            savedLights[index].lastSeen = Date()
            savedLights[index].isOnline = true
        }
        saveLights()
    }

    func markLightOffline(ip: String) {
        if let index = savedLights.firstIndex(where: { $0.ip == ip }) {
            savedLights[index].isOnline = false
        }
        saveLights()
    }

    func assignLightToRoom(lightIP: String, roomID: UUID?) {
        if let lightIndex = savedLights.firstIndex(where: { $0.ip == lightIP }) {
            savedLights[lightIndex].roomID = roomID
        }

        // Update room's light list
        for i in rooms.indices {
            rooms[i].lightIPs.removeAll { $0 == lightIP }
        }

        if let roomID = roomID,
           let roomIndex = rooms.firstIndex(where: { $0.id == roomID }) {
            if !rooms[roomIndex].lightIPs.contains(lightIP) {
                rooms[roomIndex].lightIPs.append(lightIP)
            }
        }

        saveRooms()
        saveLights()
    }

    func getRoomForLight(ip: String) -> Room? {
        guard let light = savedLights.first(where: { $0.ip == ip }),
              let roomID = light.roomID else { return nil }
        return rooms.first { $0.id == roomID }
    }

    func getLightsInRoom(_ room: Room) -> [SavedLight] {
        return savedLights.filter { $0.roomID == room.id }
    }

    // MARK: - Persistence
    private func saveRooms() {
        if let data = try? JSONEncoder().encode(rooms) {
            UserDefaults.standard.set(data, forKey: roomsKey)
        }
    }

    private func saveLights() {
        if let data = try? JSONEncoder().encode(savedLights) {
            UserDefaults.standard.set(data, forKey: lightsKey)
        }
    }

    private func loadData() {
        // Load rooms
        if let data = UserDefaults.standard.data(forKey: roomsKey),
           let decodedRooms = try? JSONDecoder().decode([Room].self, from: data) {
            rooms = decodedRooms
        }

        // Load lights
        if let data = UserDefaults.standard.data(forKey: lightsKey),
           let decodedLights = try? JSONDecoder().decode([SavedLight].self, from: data) {
            savedLights = decodedLights
        }
    }
}