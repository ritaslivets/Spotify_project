//
//  DIContainer.swift
//  Spotify_progect
//
//  Created by Slivets Margarita on 18.11.26.
//

import Foundation

final class DIContainer {
    // Сервисы
    let authService: FirebaseAuthService
    
    // Репозитории
    let authRepository: AuthRepositoryProtocol
    
    init() {
        self.authService = FirebaseAuthService()
        self.authRepository = AuthRepository(authService: authService)
    }
}
