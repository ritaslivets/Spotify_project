import UIKit

protocol AuthCoordinatorDelegate: AnyObject {
    func didFinishAuth(_ coordinator: AuthCoordinator)
}

final class AuthCoordinator: Coordinator {
    var childCoordinators: [Coordinator] = []
    var navigationController: UINavigationController
    private let authRepository: AuthRepositoryProtocol
    weak var delegate: AuthCoordinatorDelegate?
    
    init(navigationController: UINavigationController, authRepository: AuthRepositoryProtocol) {
        self.navigationController = navigationController
        self.authRepository = authRepository
    }
    
    @MainActor
    func start() {
        let viewModel = AuthViewModel(authRepository: authRepository)
        viewModel.onAuthSuccess = { [weak self] in
            guard let self else { return }
            self.delegate?.didFinishAuth(self)
        }
        
        let loginVC = LoginViewController(viewModel: viewModel)
        loginVC.onNavigateToRegister = { [weak self] in
            self?.showRegisterScreen()
        }
        
        navigationController.setViewControllers([loginVC], animated: false)
    }
    
    @MainActor
    private func showRegisterScreen() {
        let viewModel = AuthViewModel(authRepository: authRepository)
        viewModel.onAuthSuccess = { [weak self] in
            guard let self else { return }
            self.delegate?.didFinishAuth(self)
        }
        
        let registerVC = RegisterViewController(viewModel: viewModel)
        navigationController.pushViewController(registerVC, animated: true)
    }
}
