import UIKit

final class AppCoordinator: Coordinator {
    var childCoordinators: [Coordinator] = []
    var navigationController: UINavigationController
    private let window: UIWindow
    private let diContainer: DIContainer
    
    init(window: UIWindow, diContainer: DIContainer) {
        self.window = window
        self.diContainer = diContainer
        self.navigationController = UINavigationController()
    }
    
    @MainActor
    func start() {
        window.rootViewController = navigationController
        window.overrideUserInterfaceStyle = .dark
        window.makeKeyAndVisible()
        
        if diContainer.authRepository.isUserLoggedIn {
            showMainFlow()
        } else {
            showAuthFlow()
        }
    }
    
    @MainActor
    private func showAuthFlow() {
        childCoordinators.removeAll()
        navigationController.setNavigationBarHidden(false, animated: false)
        let authCoordinator = AuthCoordinator(
            navigationController: navigationController,
            authRepository: diContainer.authRepository
        )
        authCoordinator.delegate = self
        addChild(authCoordinator)
        authCoordinator.start()
    }
    
    @MainActor
    private func showMainFlow() {
        childCoordinators.removeAll()
        let mainCoordinator = MainTabBarCoordinator(
            navigationController: navigationController,
            diContainer: diContainer
        )
        mainCoordinator.delegate = self
        addChild(mainCoordinator)
        mainCoordinator.start()
    }
}

extension AppCoordinator: AuthCoordinatorDelegate {
    @MainActor
    func didFinishAuth(_ coordinator: AuthCoordinator) {
        removeChild(coordinator)
        showMainFlow()
    }
}

extension AppCoordinator: MainTabBarCoordinatorDelegate {
    @MainActor
    func didLogout(_ coordinator: MainTabBarCoordinator) {
        try? diContainer.authRepository.signOut()
        removeChild(coordinator)
        showAuthFlow()
    }
}
