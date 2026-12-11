//
//  SearchCoordinator.swift
//  Spotify_progect
//
//  Created by Slivets Margarita on 27.11.26.
//

import UIKit

final class SearchCoordinator: Coordinator {
    var childCoordinators: [Coordinator] = []
    var navigationController: UINavigationController
    
    init(navigationController: UINavigationController) {
        self.navigationController = navigationController
    }
    
    func start() {
        let vc = UIViewController()
        vc.view.backgroundColor = .systemBackground
        vc.title = "Поиск"
        navigationController.navigationBar.prefersLargeTitles = true
        navigationController.setViewControllers([vc], animated: false)
    }
}
