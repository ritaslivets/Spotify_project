import Foundation
import FirebaseAuth
import FirebaseFirestore

enum AuthServiceError: LocalizedError {
    case userNotFound
    case invalidProfileData
    
    var errorDescription: String? {
        switch self {
        case .userNotFound:
            return AppStrings.Auth.userNotFoundError
        case .invalidProfileData:
            return AppStrings.Auth.invalidProfileError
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
            subscriptionType: AppStrings.Auth.premiumSubscription,
            createdAt: Date()
        )
        
        let userData: [String: Any] = [
            AppKeys.FirestoreFields.id: profile.id,
            AppKeys.FirestoreFields.email: profile.email,
            AppKeys.FirestoreFields.displayName: profile.displayName,
            AppKeys.FirestoreFields.subscriptionType: profile.subscriptionType,
            AppKeys.FirestoreFields.createdAt: Timestamp(date: profile.createdAt)
        ]
        
        try await db.collection(AppKeys.FirestoreCollections.users).document(uid).setData(userData)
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
        let snapshot = try await db.collection(AppKeys.FirestoreCollections.users).document(uid).getDocument()
        guard let data = snapshot.data() else {
            throw AuthServiceError.invalidProfileData
        }
        
        let email = data[AppKeys.FirestoreFields.email] as? String ?? auth.currentUser?.email ?? ""
        let displayName = data[AppKeys.FirestoreFields.displayName] as? String ?? AppStrings.Auth.defaultUserName
        let subscriptionType = data[AppKeys.FirestoreFields.subscriptionType] as? String ?? AppStrings.Auth.defaultSubscription
        let timestamp = data[AppKeys.FirestoreFields.createdAt] as? Timestamp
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
