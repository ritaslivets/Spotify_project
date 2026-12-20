import Foundation

protocol UserSettingsStorageProtocol: AnyObject {
    var audioQuality: AudioQuality { get set }
    var isDarkTheme: Bool { get set }
}

final class UserSettingsStorage: UserSettingsStorageProtocol {
    private let defaults = UserDefaults.standard
    
    var audioQuality: AudioQuality {
        get {
            guard let rawValue = defaults.string(forKey: AppKeys.UserDefaults.audioQuality),
                  let quality = AudioQuality(rawValue: rawValue) else {
                return .high
            }
            return quality
        }
        set {
            defaults.set(newValue.rawValue, forKey: AppKeys.UserDefaults.audioQuality)
        }
    }
    
    var isDarkTheme: Bool {
        get {
            if defaults.object(forKey: AppKeys.UserDefaults.isDarkTheme) == nil {
                return true
            }
            return defaults.bool(forKey: AppKeys.UserDefaults.isDarkTheme)
        }
        set {
            defaults.set(newValue, forKey: AppKeys.UserDefaults.isDarkTheme)
        }
    }
}
