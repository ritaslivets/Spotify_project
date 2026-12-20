import UIKit
import SnapKit

protocol MainTabBarCoordinatorDelegate: AnyObject {
    func didLogout(_ coordinator: MainTabBarCoordinator)
}

final class MainTabBarCoordinator: Coordinator {
    var childCoordinators: [Coordinator] = []
    var navigationController: UINavigationController
    let tabBarController: UITabBarController
    private let diContainer: DIContainer
    weak var delegate: MainTabBarCoordinatorDelegate?
    
    init(navigationController: UINavigationController, diContainer: DIContainer) {
        self.navigationController = navigationController
        self.diContainer = diContainer
        self.tabBarController = UITabBarController()
    }
    
    @MainActor
    func start() {
        let homeNav = UINavigationController()
        homeNav.tabBarItem = UITabBarItem(
            title: AppStrings.Tabs.home,
            image: UIImage(systemName: AppIcons.home),
            selectedImage: UIImage(systemName: AppIcons.homeFill)
        )
        let homeCoordinator = HomeCoordinator(navigationController: homeNav, diContainer: diContainer)
        addChild(homeCoordinator)
        homeCoordinator.start()
        
        let searchNav = UINavigationController()
        searchNav.tabBarItem = UITabBarItem(
            title: AppStrings.Tabs.search,
            image: UIImage(systemName: AppIcons.search),
            selectedImage: UIImage(systemName: AppIcons.search)
        )
        let searchCoordinator = SearchCoordinator(navigationController: searchNav, diContainer: diContainer)
        addChild(searchCoordinator)
        searchCoordinator.start()
        
        let libraryNav = UINavigationController()
        libraryNav.tabBarItem = UITabBarItem(
            title: AppStrings.Tabs.library,
            image: UIImage(systemName: AppIcons.library),
            selectedImage: UIImage(systemName: AppIcons.libraryFill)
        )
        let libraryCoordinator = LibraryCoordinator(navigationController: libraryNav, diContainer: diContainer)
        addChild(libraryCoordinator)
        libraryCoordinator.start()
        
        let profileNav = UINavigationController()
        profileNav.tabBarItem = UITabBarItem(
            title: AppStrings.Tabs.profile,
            image: UIImage(systemName: AppIcons.profile),
            selectedImage: UIImage(systemName: AppIcons.profileFill)
        )
        let profileCoordinator = ProfileCoordinator(navigationController: profileNav, diContainer: diContainer)
        profileCoordinator.delegate = self
        addChild(profileCoordinator)
        profileCoordinator.start()
        
        tabBarController.viewControllers = [homeNav, searchNav, libraryNav, profileNav]
        tabBarController.tabBar.tintColor = AppColors.spotifyGreen
        
        setupMiniPlayer()
        
        navigationController.setNavigationBarHidden(true, animated: false)
        navigationController.setViewControllers([tabBarController], animated: true)
    }
    
    @MainActor
    private func setupMiniPlayer() {
        let miniPlayer = MiniPlayerView(playerService: diContainer.audioPlayerService)
        miniPlayer.onTap = { [weak self] in
            self?.presentFullPlayer()
        }
        
        tabBarController.view.addSubview(miniPlayer)
        miniPlayer.snp.makeConstraints { make in
            make.horizontalEdges.equalToSuperview().inset(AppLayout.Spacing.sm)
            make.bottom.equalTo(tabBarController.tabBar.snp.top).offset(-AppLayout.Spacing.xs)
            make.height.equalTo(AppLayout.Size.miniPlayerHeight)
        }
    }
    
    @MainActor
    private func presentFullPlayer() {
        let viewModel = FullPlayerViewModel(
            playerService: diContainer.audioPlayerService,
            musicRepository: diContainer.musicRepository
        )
        let fullPlayerVC = FullPlayerViewController(viewModel: viewModel)
        fullPlayerVC.modalPresentationStyle = .pageSheet
        tabBarController.present(fullPlayerVC, animated: true)
    }
}

extension MainTabBarCoordinator: ProfileCoordinatorDelegate {
    func didRequestLogout(_ coordinator: ProfileCoordinator) {
        delegate?.didLogout(self)
    }
}
