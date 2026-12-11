//
//  AuthRepository.swift
//  Spotify_progect
//
//  Created by Slivets Margarita on 6.12.26.
//

import Foundation

final class AuthRepository: AuthRepositoryProtocol {
    private let authService: FirebaseAuthService
    
    init(authService: FirebaseAuthService) {
        self.authService = authService
    }
    
    var currentUserId: String? {
        authService.currentUserId
    }
    
    var isUserLoggedIn: Bool {
        authService.isUserLoggedIn
    }
    
    func signIn(email: String, password: String) async throws -> UserProfile {
        try await authService.signIn(email: email, password: password)
    }
    
    func signUp(email: String, password: String, displayName: String) async throws -> UserProfile {
        try await authService.signUp(email: email, password: password, displayName: displayName)
    }
    
    func fetchCurrentUserProfile() async throws -> UserProfile {
        try await authService.fetchCurrentUserProfile()
    }
    
    func signOut() throws {
        try authService.signOut()
    }
}
