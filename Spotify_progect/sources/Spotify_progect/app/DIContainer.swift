import Foundation

@MainActor
final class DIContainer {
    // Network Services
    let authService: FirebaseAuthService
    let firestoreService: FirestoreService
    
    // Local Storage
    let swiftDataManager: SwiftDataManager
    let fileStorageManager: FileStorageManager
    let userSettingsStorage: UserSettingsStorageProtocol
    
    // Repositories
    let authRepository: AuthRepositoryProtocol
    let musicRepository: MusicRepositoryProtocol
    
    // Core Services
    let audioPlayerService: AudioPlayerServiceProtocol
    
    init() {
        self.authService = FirebaseAuthService()
        self.firestoreService = FirestoreService()
        
        self.swiftDataManager = SwiftDataManager()
        self.fileStorageManager = FileStorageManager()
        self.userSettingsStorage = UserSettingsStorage()
        
        self.authRepository = AuthRepository(authService: authService)
        self.musicRepository = MusicRepository(
            firestoreService: firestoreService,
            authService: authService,
            swiftDataManager: swiftDataManager,
            fileStorageManager: fileStorageManager
        )
        
        self.audioPlayerService = AudioPlayerService(
            fileStorageManager: fileStorageManager,
            musicRepository: musicRepository
        )
    }
}
