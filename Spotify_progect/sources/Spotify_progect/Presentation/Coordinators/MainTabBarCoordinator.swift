//
//  MainTabBarCoordinator.swift
//  Spotify_progect
//
//  Created by Slivets Margarita on 27.11.26.
//

import UIKit

protocol MainTabBarCoordinatorDelegate: AnyObject {
    func didLogout(_ coordinator: MainTabBarCoordinator)
}

final class MainTabBarCoordinator: Coordinator {
    var childCoordinators: [Coordinator] = []
    var navigationController: UINavigationController
    let tabBarController: UITabBarController
    weak var delegate: MainTabBarCoordinatorDelegate?
    
    init(navigationController: UINavigationController) {
        self.navigationController = navigationController
        self.tabBarController = UITabBarController()
    }
    
    func start() {
        // 1. Главная
        let homeNav = UINavigationController()
        homeNav.tabBarItem = UITabBarItem(
            title: "Главная",
            image: UIImage(systemName: "house"),
            selectedImage: UIImage(systemName: "house.fill")
        )
        let homeCoordinator = HomeCoordinator(navigationController: homeNav)
        addChild(homeCoordinator)
        homeCoordinator.start()
        
        // 2. Поиск
        let searchNav = UINavigationController()
        searchNav.tabBarItem = UITabBarItem(
            title: "Поиск",
            image: UIImage(systemName: "magnifyingglass"),
            selectedImage: UIImage(systemName: "magnifyingglass")
        )
        let searchCoordinator = SearchCoordinator(navigationController: searchNav)
        addChild(searchCoordinator)
        searchCoordinator.start()
        
        // 3. Медиатека
        let libraryNav = UINavigationController()
        libraryNav.tabBarItem = UITabBarItem(
            title: "Медиатека",
            image: UIImage(systemName: "books.vertical"),
            selectedImage: UIImage(systemName: "books.vertical.fill")
        )
        let libraryCoordinator = LibraryCoordinator(navigationController: libraryNav)
        addChild(libraryCoordinator)
        libraryCoordinator.start()
        
        // 4. Профиль
        let profileNav = UINavigationController()
        profileNav.tabBarItem = UITabBarItem(
            title: "Профиль",
            image: UIImage(systemName: "person"),
            selectedImage: UIImage(systemName: "person.fill")
        )
        let profileCoordinator = ProfileCoordinator(navigationController: profileNav)
        profileCoordinator.delegate = self
        addChild(profileCoordinator)
        profileCoordinator.start()
        
        tabBarController.viewControllers = [homeNav, searchNav, libraryNav, profileNav]
        tabBarController.tabBar.tintColor = UIColor(red: 0.11, green: 0.73, blue: 0.33, alpha: 1.0) 
        
        navigationController.setNavigationBarHidden(true, animated: false)
        navigationController.setViewControllers([tabBarController], animated: true)
    }
}

extension MainTabBarCoordinator: ProfileCoordinatorDelegate {
    func didRequestLogout(_ coordinator: ProfileCoordinator) {
        delegate?.didLogout(self)
    }
}
