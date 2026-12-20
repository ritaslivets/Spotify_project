import UIKit

final class LibraryCoordinator: Coordinator {
    var childCoordinators: [Coordinator] = []
    var navigationController: UINavigationController
    private let diContainer: DIContainer
    
    init(navigationController: UINavigationController, diContainer: DIContainer) {
        self.navigationController = navigationController
        self.diContainer = diContainer
    }
    
    @MainActor
    func start() {
        let viewModel = LibraryViewModel(
            musicRepository: diContainer.musicRepository,
            playerService: diContainer.audioPlayerService
        )
        let libraryVC = LibraryViewController(viewModel: viewModel)
        navigationController.setViewControllers([libraryVC], animated: false)
    }
}
