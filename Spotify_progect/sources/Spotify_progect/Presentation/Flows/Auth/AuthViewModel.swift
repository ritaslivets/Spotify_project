import Foundation

@MainActor
final class AuthViewModel {
    private let authRepository: AuthRepositoryProtocol
    
    var onLoadingStateChanged: ((Bool) -> Void)?
    var onError: ((String) -> Void)?
    var onAuthSuccess: (() -> Void)?
    
    init(authRepository: AuthRepositoryProtocol) {
        self.authRepository = authRepository
    }
    
    func login(email: String?, password: String?) {
        guard let email = email?.trimmingCharacters(in: .whitespacesAndNewlines), !email.isEmpty,
              let password = password, !password.isEmpty else {
            onError?(AppStrings.Auth.emptyCredentialsError)
            return
        }
        
        onLoadingStateChanged?(true)
        Task {
            do {
                _ = try await authRepository.signIn(email: email, password: password)
                onLoadingStateChanged?(false)
                onAuthSuccess?()
            } catch {
                onLoadingStateChanged?(false)
                onError?(error.localizedDescription)
            }
        }
    }
    
    func register(name: String?, email: String?, password: String?) {
        guard let name = name?.trimmingCharacters(in: .whitespacesAndNewlines), !name.isEmpty else {
            onError?(AppStrings.Auth.emptyNameError)
            return
        }
        guard let email = email?.trimmingCharacters(in: .whitespacesAndNewlines), !email.isEmpty else {
            onError?(AppStrings.Auth.emptyEmailError)
            return
        }
        guard let password = password, password.count >= AppLayout.Timing.minPasswordLength else {
            onError?(AppStrings.Auth.shortPasswordError)
            return
        }
        
        onLoadingStateChanged?(true)
        Task {
            do {
                _ = try await authRepository.signUp(email: email, password: password, displayName: name)
                onLoadingStateChanged?(false)
                onAuthSuccess?()
            } catch {
                onLoadingStateChanged?(false)
                onError?(error.localizedDescription)
            }
        }
    }
}
