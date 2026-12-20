//
//  ProfileViewController.swift
//  Spotify_progect
//
//  Created by Slivets Margarita on 20.12.26.
//

import UIKit
import SnapKit
import Combine

final class ProfileViewController: UIViewController {
    
    private let viewModel: ProfileViewModel
    var onLogoutTapped: (() -> Void)?
    
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - UI Elements
    private let avatarView: UIImageView = {
        let iv = UIImageView()
        iv.image = UIImage(systemName: "person.circle.fill")
        iv.tintColor = AppColors.spotifyGreen
        iv.contentMode = .scaleAspectFit
        return iv
    }()
    
    private let nameLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 22, weight: .bold)
        label.textColor = AppColors.textPrimary
        label.textAlignment = .center
        label.text = "Загрузка..."
        return label
    }()
    
    private let emailLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14, weight: .regular)
        label.textColor = AppColors.textSecondary
        label.textAlignment = .center
        return label
    }()
    
    private let subscriptionCard: UIView = {
        let view = UIView()
        view.backgroundColor = AppColors.surface
        view.layer.cornerRadius = 12
        return view
    }()
    
    private let subscriptionTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Текущая подписка"
        label.font = .systemFont(ofSize: 13, weight: .medium)
        label.textColor = AppColors.textSecondary
        return label
    }()
    
    private let subscriptionValueLabel: UILabel = {
        let label = UILabel()
        label.text = "Spotify Premium"
        label.font = .systemFont(ofSize: 18, weight: .bold)
        label.textColor = AppColors.spotifyGreen
        return label
    }()
    
    private let qualityLabel: UILabel = {
        let label = UILabel()
        label.text = "Качество аудио"
        label.font = .systemFont(ofSize: 16, weight: .semibold)
        label.textColor = AppColors.textPrimary
        return label
    }()
    
    private let qualitySegmentedControl: UISegmentedControl = {
        let sc = UISegmentedControl(items: ["Низкое", "Обычное", "Высокое"])
        sc.selectedSegmentTintColor = AppColors.spotifyGreen
        sc.setTitleTextAttributes([.foregroundColor: UIColor.black], for: .selected)
        sc.setTitleTextAttributes([.foregroundColor: AppColors.textPrimary], for: .normal)
        return sc
    }()
    
    private let themeLabel: UILabel = {
        let label = UILabel()
        label.text = "Темная тема"
        label.font = .systemFont(ofSize: 16, weight: .semibold)
        label.textColor = AppColors.textPrimary
        return label
    }()
    
    private let themeSwitch: UISwitch = {
        let sw = UISwitch()
        sw.onTintColor = AppColors.spotifyGreen
        return sw
    }()
    
    private let logoutButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Выйти из аккаунта", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .bold)
        button.backgroundColor = AppColors.errorRed
        button.layer.cornerRadius = 25
        return button
    }()
    
    // MARK: - Init
    init(viewModel: ProfileViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupActions()
        bindViewModel()
        viewModel.loadProfile()
    }
    
    // MARK: - Setup
    private func setupUI() {
        title = "Профиль"
        view.backgroundColor = AppColors.background
        navigationController?.navigationBar.prefersLargeTitles = true
        
        if let idx = AudioQuality.allCases.firstIndex(of: viewModel.selectedQuality) {
            qualitySegmentedControl.selectedSegmentIndex = idx
        }
        themeSwitch.isOn = viewModel.isDarkTheme
        
        subscriptionCard.addSubview(subscriptionTitleLabel)
        subscriptionCard.addSubview(subscriptionValueLabel)
        
        let themeStack = UIStackView(arrangedSubviews: [themeLabel, themeSwitch])
        themeStack.axis = .horizontal
        themeStack.alignment = .center
        
        view.addSubview(avatarView)
        view.addSubview(nameLabel)
        view.addSubview(emailLabel)
        view.addSubview(subscriptionCard)
        view.addSubview(qualityLabel)
        view.addSubview(qualitySegmentedControl)
        view.addSubview(themeStack)
        view.addSubview(logoutButton)
        
        avatarView.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).offset(16)
            make.centerX.equalToSuperview()
            make.size.equalTo(88)
        }
        
        nameLabel.snp.makeConstraints { make in
            make.top.equalTo(avatarView.snp.bottom).offset(12)
            make.horizontalEdges.equalToSuperview().inset(24)
        }
        
        emailLabel.snp.makeConstraints { make in
            make.top.equalTo(nameLabel.snp.bottom).offset(4)
            make.horizontalEdges.equalToSuperview().inset(24)
        }
        
        subscriptionCard.snp.makeConstraints { make in
            make.top.equalTo(emailLabel.snp.bottom).offset(28)
            make.horizontalEdges.equalToSuperview().inset(20)
            make.height.equalTo(74)
        }
        
        subscriptionTitleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(14)
            make.leading.equalToSuperview().offset(16)
        }
        
        subscriptionValueLabel.snp.makeConstraints { make in
            make.top.equalTo(subscriptionTitleLabel.snp.bottom).offset(4)
            make.leading.equalToSuperview().offset(16)
        }
        
        qualityLabel.snp.makeConstraints { make in
            make.top.equalTo(subscriptionCard.snp.bottom).offset(28)
            make.horizontalEdges.equalToSuperview().inset(20)
        }
        
        qualitySegmentedControl.snp.makeConstraints { make in
            make.top.equalTo(qualityLabel.snp.bottom).offset(10)
            make.horizontalEdges.equalToSuperview().inset(20)
            make.height.equalTo(36)
        }
        
        themeStack.snp.makeConstraints { make in
            make.top.equalTo(qualitySegmentedControl.snp.bottom).offset(28)
            make.horizontalEdges.equalToSuperview().inset(20)
        }
        
        logoutButton.snp.makeConstraints { make in
            make.top.equalTo(themeStack.snp.bottom).offset(40)
            make.horizontalEdges.equalToSuperview().inset(20)
            make.height.equalTo(50)
        }
    }
    
    private func setupActions() {
        qualitySegmentedControl.addAction(UIAction { [weak self] _ in
            guard let self else { return }
            let idx = self.qualitySegmentedControl.selectedSegmentIndex
            self.viewModel.selectedQuality = AudioQuality.allCases[idx]
        }, for: .valueChanged)
        
        themeSwitch.addAction(UIAction { [weak self] _ in
            guard let self else { return }
            let isDark = self.themeSwitch.isOn
            self.viewModel.isDarkTheme = isDark
            self.view.window?.overrideUserInterfaceStyle = isDark ? .dark : .light
        }, for: .valueChanged)
        
        logoutButton.addAction(UIAction { [weak self] _ in
            self?.onLogoutTapped?()
        }, for: .touchUpInside)
    }
    
    private func bindViewModel() {
        viewModel.$userProfile
            .receive(on: RunLoop.main)
            .sink { [weak self] profile in
                guard let self, let profile else { return }
                self.nameLabel.text = profile.displayName
                self.emailLabel.text = profile.email
                self.subscriptionValueLabel.text = profile.subscriptionType
            }
            .store(in: &cancellables)
    }
}
