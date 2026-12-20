import UIKit

final class SearchCoordinator: Coordinator {
    var childCoordinators: [Coordinator] = []
    var navigationController: UINavigationController
    private let diContainer: DIContainer
    
    init(navigationController: UINavigationController, diContainer: DIContainer) {
        self.navigationController = navigationController
        self.diContainer = diContainer
    }
    
    @MainActor
    func start() {
        let viewModel = SearchViewModel(
            musicRepository: diContainer.musicRepository,
            playerService: diContainer.audioPlayerService
        )
        let searchVC = SearchViewController(viewModel: viewModel)
        navigationController.setViewControllers([searchVC], animated: false)
    }
}
