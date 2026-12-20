import Foundation
import Combine

@MainActor
final class ProfileViewModel {
    private let authRepository: AuthRepositoryProtocol
    private let userSettings: UserSettingsStorageProtocol
    
    @Published private(set) var userProfile: UserProfile?
    @Published var selectedQuality: AudioQuality {
        didSet { userSettings.audioQuality = selectedQuality }
    }
    @Published var isDarkTheme: Bool {
        didSet { userSettings.isDarkTheme = isDarkTheme }
    }
    
    init(authRepository: AuthRepositoryProtocol, userSettings: UserSettingsStorageProtocol) {
        self.authRepository = authRepository
        self.userSettings = userSettings
        self.selectedQuality = userSettings.audioQuality
        self.isDarkTheme = userSettings.isDarkTheme
    }
    
    func loadProfile() {
        Task {
            do {
                self.userProfile = try await authRepository.fetchCurrentUserProfile()
            } catch {
                print("\(AppStrings.Common.errorTitle): \(error.localizedDescription)")
            }
        }
    }
}
