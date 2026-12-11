//
//  FirebaseAuthService.swift
//  Spotify_progect
//
//  Created by Slivets Margarita on 6.12.26.
//

import Foundation
import FirebaseAuth
import FirebaseFirestore

enum AuthServiceError: LocalizedError {
    case userNotFound
    case invalidProfileData
    
    var errorDescription: String? {
        switch self {
        case .userNotFound:
            return "Пользователь не найден. Пожалуйста, войдите в аккаунт."
        case .invalidProfileData:
            return "Не удалось загрузить данные профиля."
        }
    }
}

final class FirebaseAuthService {
    private let auth = Auth.auth()
    private let db = Firestore.firestore()
    
    var currentUserId: String? {
        auth.currentUser?.uid
    }
    
    var isUserLoggedIn: Bool {
        auth.currentUser != nil
    }
    
    func signIn(email: String, password: String) async throws -> UserProfile {
        let result = try await auth.signIn(withEmail: email, password: password)
        return try await fetchUserProfile(uid: result.user.uid)
    }
    
    func signUp(email: String, password: String, displayName: String) async throws -> UserProfile {
        let result = try await auth.createUser(withEmail: email, password: password)
        let uid = result.user.uid
        
        let profile = UserProfile(
            id: uid,
            email: email,
            displayName: displayName,
            subscriptionType: "Spotify Premium",
            createdAt: Date()
        )
        
        // Сохраняем профиль в коллекцию users в Firestore
        let userData: [String: Any] = [
            "id": profile.id,
            "email": profile.email,
            "displayName": profile.displayName,
            "subscriptionType": profile.subscriptionType,
            "createdAt": Timestamp(date: profile.createdAt)
        ]
        
        try await db.collection("users").document(uid).setData(userData)
        return profile
    }
    
    func fetchCurrentUserProfile() async throws -> UserProfile {
        guard let uid = currentUserId else {
            throw AuthServiceError.userNotFound
        }
        return try await fetchUserProfile(uid: uid)
    }
    
    func signOut() throws {
        try auth.signOut()
    }
    
    private func fetchUserProfile(uid: String) async throws -> UserProfile {
        let snapshot = try await db.collection("users").document(uid).getDocument()
        guard let data = snapshot.data() else {
            throw AuthServiceError.invalidProfileData
        }
        
        let email = data["email"] as? String ?? auth.currentUser?.email ?? ""
        let displayName = data["displayName"] as? String ?? "Слушатель"
        let subscriptionType = data["subscriptionType"] as? String ?? "Spotify Free"
        let timestamp = data["createdAt"] as? Timestamp
        let createdAt = timestamp?.dateValue() ?? Date()
        
        return UserProfile(
            id: uid,
            email: email,
            displayName: displayName,
            subscriptionType: subscriptionType,
            createdAt: createdAt
        )
    }
}
