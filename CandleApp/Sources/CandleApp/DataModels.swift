import Foundation

struct WizLight: Identifiable, Codable, Hashable {
    let id = UUID()
    let ip: String
    var name: String
    var isOn: Bool
    var brightness: Int

    enum CodingKeys: String, CodingKey {
        case ip, name, isOn, brightness
    }

    init(ip: String, name: String, isOn: Bool = false, brightness: Int = 100) {
        self.ip = ip
        self.name = name
        self.isOn = isOn
        self.brightness = brightness
    }
}

struct Room: Identifiable, Codable, Hashable {
    let id = UUID()
    var name: String
    var icon: String
    var lightIPs: [String] = []

    init(name: String, icon: String) {
        self.name = name
        self.icon = icon
    }
}

struct SavedLight: Identifiable, Codable {
    let id = UUID()
    let ip: String
    var name: String
    var roomId: UUID?

    init(ip: String, name: String, roomId: UUID? = nil) {
        self.ip = ip
        self.name = name
        self.roomId = roomId
    }
}

class PersistenceManager {
    private let userDefaults = UserDefaults.standard
    private let roomsKey = "CandleApp_Rooms"
    private let lightsKey = "CandleApp_SavedLights"

    func saveRooms(_ rooms: [Room]) {
        if let encoded = try? JSONEncoder().encode(rooms) {
            userDefaults.set(encoded, forKey: roomsKey)
        }
    }

    func loadRooms() -> [Room] {
        guard let data = userDefaults.data(forKey: roomsKey),
              let rooms = try? JSONDecoder().decode([Room].self, from: data) else {
            return []
        }
        return rooms
    }

    func saveLights(_ lights: [SavedLight]) {
        if let encoded = try? JSONEncoder().encode(lights) {
            userDefaults.set(encoded, forKey: lightsKey)
        }
    }

    func getSavedLights() -> [SavedLight] {
        guard let data = userDefaults.data(forKey: lightsKey),
              let lights = try? JSONDecoder().decode([SavedLight].self, from: data) else {
            return []
        }
        return lights
    }

    func saveLightName(ip: String, name: String, roomId: UUID? = nil) {
        var savedLights = getSavedLights()

        if let index = savedLights.firstIndex(where: { $0.ip == ip }) {
            savedLights[index].name = name
            if let roomId = roomId {
                savedLights[index].roomId = roomId
            }
        } else {
            let newLight = SavedLight(ip: ip, name: name, roomId: roomId)
            savedLights.append(newLight)
        }

        saveLights(savedLights)
    }

    func removeSavedLight(ip: String) {
        var savedLights = getSavedLights()
        savedLights.removeAll { $0.ip == ip }
        saveLights(savedLights)
    }

    func clearAllData() {
        userDefaults.removeObject(forKey: roomsKey)
        userDefaults.removeObject(forKey: lightsKey)
    }
}