//
//  AuthRepositoryProtocol.swift
//  Spotify_progect
//
//  Created by Slivets Margarita on 27.11.26.
//

import Foundation

protocol AuthRepositoryProtocol {
    var currentUserId: String? { get }
    var isUserLoggedIn: Bool { get }
    
    func signIn(email: String, password: String) async throws -> UserProfile
    func signUp(email: String, password: String, displayName: String) async throws -> UserProfile
    func fetchCurrentUserProfile() async throws -> UserProfile
    func signOut() throws
}
