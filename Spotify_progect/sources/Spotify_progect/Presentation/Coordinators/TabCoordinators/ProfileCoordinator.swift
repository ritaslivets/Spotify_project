import UIKit

protocol ProfileCoordinatorDelegate: AnyObject {
    func didRequestLogout(_ coordinator: ProfileCoordinator)
}

final class ProfileCoordinator: Coordinator {
    var childCoordinators: [Coordinator] = []
    var navigationController: UINavigationController
    private let diContainer: DIContainer
    weak var delegate: ProfileCoordinatorDelegate?
    
    init(navigationController: UINavigationController, diContainer: DIContainer) {
        self.navigationController = navigationController
        self.diContainer = diContainer
    }
    
    @MainActor
    func start() {
        let viewModel = ProfileViewModel(
            authRepository: diContainer.authRepository,
            userSettings: diContainer.userSettingsStorage
        )
        let profileVC = ProfileViewController(viewModel: viewModel)
        profileVC.onLogoutTapped = { [weak self] in
            guard let self else { return }
            self.delegate?.didRequestLogout(self)
        }
        navigationController.setViewControllers([profileVC], animated: false)
    }
}
