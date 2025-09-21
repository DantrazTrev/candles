import Foundation
import HomeKit

@MainActor
class HomeKitBridge: NSObject, ObservableObject {
    @Published var homeManager: HMHomeManager?
    @Published var isSetup = false
    @Published var homes: [HMHome] = []
    @Published var accessories: [HMAccessory] = []

    private var wizLightManager: WizLightManager?

    override init() {
        super.init()
        setupHomeKit()
    }

    func setupHomeKit() {
        homeManager = HMHomeManager()
        homeManager?.delegate = self
    }

    func setWizLightManager(_ manager: WizLightManager) {
        self.wizLightManager = manager
    }

    func createBridge() async throws {
        guard let homeManager = homeManager else {
            throw HomeKitError.homeManagerNotAvailable
        }

        guard let primaryHome = homeManager.primaryHome else {
            let home = try await withCheckedThrowingContinuation { continuation in
                homeManager.addHome(withName: "Candle Home") { home, error in
                    if let error = error {
                        continuation.resume(throwing: error)
                    } else if let home = home {
                        continuation.resume(returning: home)
                    } else {
                        continuation.resume(throwing: HomeKitError.failedToCreateHome)
                    }
                }
            }
            return
        }

        await createAccessoriesForWizLights(in: primaryHome)
    }

    private func createAccessoriesForWizLights(in home: HMHome) async {
        guard let wizManager = wizLightManager else { return }

        for light in wizManager.discoveredLights {
            await createAccessoryForLight(light, in: home)
        }
    }

    private func createAccessoryForLight(_ light: WizLight, in home: HMHome) async {
        let accessoryName = "Wiz \(light.name)"

        if !home.accessories.contains(where: { $0.name == accessoryName }) {
            print("Creating HomeKit accessory for: \(accessoryName)")
        }
    }

    func addWizLightToHomeKit(_ light: WizLight) async throws {
        guard let homeManager = homeManager,
              let primaryHome = homeManager.primaryHome else {
            throw HomeKitError.homeNotAvailable
        }

        await createAccessoryForLight(light, in: primaryHome)
    }

    func toggleHomeKitLight(_ accessory: HMAccessory) async {
        guard let lightbulbService = accessory.services.first(where: { $0.serviceType == HMServiceTypeLightbulb }),
              let powerCharacteristic = lightbulbService.characteristics.first(where: { $0.characteristicType == HMCharacteristicTypePowerState }) else {
            return
        }

        do {
            let currentValue = powerCharacteristic.value as? Bool ?? false
            let newValue = !currentValue

            try await withCheckedThrowingContinuation { continuation in
                powerCharacteristic.writeValue(newValue) { error in
                    if let error = error {
                        continuation.resume(throwing: error)
                    } else {
                        continuation.resume()
                    }
                }
            }
        } catch {
            print("Failed to toggle HomeKit light: \(error)")
        }
    }

    func syncWizLightsWithHomeKit() async {
        guard let wizManager = wizLightManager else { return }

        do {
            try await createBridge()

            for light in wizManager.discoveredLights {
                try await addWizLightToHomeKit(light)
            }
        } catch {
            print("Failed to sync Wiz lights with HomeKit: \(error)")
        }
    }

    func removeAllAccessories() async {
        guard let homeManager = homeManager,
              let primaryHome = homeManager.primaryHome else { return }

        for accessory in primaryHome.accessories {
            if accessory.name.contains("Wiz") {
                do {
                    try await withCheckedThrowingContinuation { continuation in
                        primaryHome.removeAccessory(accessory) { error in
                            if let error = error {
                                continuation.resume(throwing: error)
                            } else {
                                continuation.resume()
                            }
                        }
                    }
                } catch {
                    print("Failed to remove accessory \(accessory.name): \(error)")
                }
            }
        }
    }
}

extension HomeKitBridge: HMHomeManagerDelegate {
    func homeManagerDidUpdateHomes(_ manager: HMHomeManager) {
        Task { @MainActor in
            self.homes = manager.homes
            self.isSetup = true

            if let primaryHome = manager.primaryHome {
                self.accessories = primaryHome.accessories
            }
        }
    }

    func homeManager(_ manager: HMHomeManager, didAdd home: HMHome) {
        Task { @MainActor in
            self.homes = manager.homes
        }
    }

    func homeManager(_ manager: HMHomeManager, didRemove home: HMHome) {
        Task { @MainActor in
            self.homes = manager.homes
        }
    }
}

extension HomeKitBridge: HMHomeDelegate {
    func home(_ home: HMHome, didAdd accessory: HMAccessory) {
        Task { @MainActor in
            self.accessories = home.accessories
        }
    }

    func home(_ home: HMHome, didRemove accessory: HMAccessory) {
        Task { @MainActor in
            self.accessories = home.accessories
        }
    }

    func home(_ home: HMHome, didUpdate room: HMRoom, for accessory: HMAccessory) {
        Task { @MainActor in
            self.accessories = home.accessories
        }
    }
}

enum HomeKitError: Error {
    case homeManagerNotAvailable
    case homeNotAvailable
    case failedToCreateHome
    case accessoryNotFound

    var localizedDescription: String {
        switch self {
        case .homeManagerNotAvailable:
            return "HomeKit manager is not available"
        case .homeNotAvailable:
            return "No HomeKit home is available"
        case .failedToCreateHome:
            return "Failed to create HomeKit home"
        case .accessoryNotFound:
            return "HomeKit accessory not found"
        }
    }
}