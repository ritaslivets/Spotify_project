import UIKit
import SnapKit

protocol ProfileCoordinatorDelegate: AnyObject {
    func didRequestLogout(_ coordinator: ProfileCoordinator)
}

final class ProfileCoordinator: Coordinator {
    var childCoordinators: [Coordinator] = []
    var navigationController: UINavigationController
    weak var delegate: ProfileCoordinatorDelegate?
    
    init(navigationController: UINavigationController) {
        self.navigationController = navigationController
    }
    
    func start() {
        let vc = UIViewController()
        vc.view.backgroundColor = .systemBackground
        vc.title = "Профиль"
        navigationController.navigationBar.prefersLargeTitles = true
        
        let logoutButton = UIButton(type: .system)
        logoutButton.setTitle("Выйти из аккаунта (тест)", for: .normal)
        logoutButton.tintColor = .systemRed
        logoutButton.addAction(UIAction { [weak self] _ in
            guard let self else { return }
            self.delegate?.didRequestLogout(self)
        }, for: .touchUpInside)
        
        vc.view.addSubview(logoutButton)
        logoutButton.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
        
        navigationController.setViewControllers([vc], animated: false)
    }
}
