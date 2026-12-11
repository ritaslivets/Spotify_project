//
//  AuthViewModel.swift
//  Spotify_progect
//
//  Created by Slivets Margarita on 6.12.26.
//

import Foundation

@MainActor
final class AuthViewModel {
    private let authRepository: AuthRepositoryProtocol
    
    // Замыкания для связи с View и Координатором
    var onLoadingStateChanged: ((Bool) -> Void)?
    var onError: ((String) -> Void)?
    var onAuthSuccess: (() -> Void)?
    
    init(authRepository: AuthRepositoryProtocol) {
        self.authRepository = authRepository
    }
    
    func login(email: String?, password: String?) {
        guard let email = email?.trimmingCharacters(in: .whitespacesAndNewlines), !email.isEmpty,
              let password = password, !password.isEmpty else {
            onError?("Введите email и пароль")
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
            onError?("Введите ваше имя")
            return
        }
        guard let email = email?.trimmingCharacters(in: .whitespacesAndNewlines), !email.isEmpty else {
            onError?("Введите корректный email")
            return
        }
        guard let password = password, password.count >= 6 else {
            onError?("Пароль должен содержать минимум 6 символов")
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
