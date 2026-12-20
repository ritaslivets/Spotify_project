//
//  LoginViewController.swift
//  Spotify_progect
//
//  Created by Slivets Margarita on 6.12.26.
//

import UIKit
import SnapKit

final class LoginViewController: UIViewController {
    
    private let viewModel: AuthViewModel
    var onNavigateToRegister: (() -> Void)?
    
    // MARK: - UI Elements
    private let logoImageView: UIImageView = {
        let iv = UIImageView()
        iv.image = UIImage(systemName: "music.note.list")
        iv.tintColor = AppColors.spotifyGreen
        iv.contentMode = .scaleAspectFit
        return iv
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = AppStrings.Auth.loginTitle
        label.textColor = AppColors.textPrimary
        label.font = .systemFont(ofSize: AppLayout.FontSize.heroTitle, weight: .bold)
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()
    private let emailTextField = SpotifyTextField(
        placeholder: "Электронная почта",
        keyboardType: .emailAddress
    )
    
    private let passwordTextField = SpotifyTextField(
        placeholder: "Пароль",
        isSecure: true
    )
    
    private let errorLabel: UILabel = {
        let label = UILabel()
        label.textColor = AppColors.errorRed
        label.font = .systemFont(ofSize: 13, weight: .medium)
        label.textAlignment = .center
        label.numberOfLines = 0
        label.isHidden = true
        return label
    }()
    
    private let loginButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Войти", for: .normal)
        button.setTitleColor(.black, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .bold)
        button.backgroundColor = AppColors.spotifyGreen
        button.layer.cornerRadius = 25
        return button
    }()
    
    private let registerPromptButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Нет аккаунта? Зарегистрироваться", for: .normal)
        button.setTitleColor(AppColors.textPrimary, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 14, weight: .semibold)
        return button
    }()
    
    private let activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .medium)
        indicator.color = .black
        indicator.hidesWhenStopped = true
        return indicator
    }()
    
    // MARK: - Init
    init(viewModel: AuthViewModel) {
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
    }
    
    // MARK: - Setup
    private func setupUI() {
        view.backgroundColor = AppColors.background
        
        let stackView = UIStackView(arrangedSubviews: [
            emailTextField,
            passwordTextField,
            errorLabel,
            loginButton,
            registerPromptButton
        ])
        stackView.axis = .vertical
        stackView.spacing = 16
        stackView.setCustomSpacing(24, after: passwordTextField)
        
        view.addSubview(logoImageView)
        view.addSubview(titleLabel)
        view.addSubview(stackView)
        loginButton.addSubview(activityIndicator)
        
        logoImageView.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).offset(32)
            make.centerX.equalToSuperview()
            make.size.equalTo(64)
        }
        
        titleLabel.snp.makeConstraints { make in
            make.top.equalTo(logoImageView.snp.bottom).offset(20)
            make.horizontalEdges.equalToSuperview().inset(24)
        }
        
        emailTextField.snp.makeConstraints { make in
            make.height.equalTo(50)
        }
        
        passwordTextField.snp.makeConstraints { make in
            make.height.equalTo(50)
        }
        
        loginButton.snp.makeConstraints { make in
            make.height.equalTo(50)
        }
        
        stackView.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(36)
            make.horizontalEdges.equalToSuperview().inset(24)
        }
        
        activityIndicator.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
    }
    
    private func setupActions() {
        loginButton.addAction(UIAction { [weak self] _ in
            guard let self else { return }
            self.errorLabel.isHidden = true
            self.viewModel.login(
                email: self.emailTextField.text,
                password: self.passwordTextField.text
            )
        }, for: .touchUpInside)
        
        registerPromptButton.addAction(UIAction { [weak self] _ in
            self?.onNavigateToRegister?()
        }, for: .touchUpInside)
        
        let tapGesture = UITapGestureRecognizer(target: view, action: #selector(UIView.endEditing))
        view.addGestureRecognizer(tapGesture)
    }
    
    private func bindViewModel() {
        viewModel.onLoadingStateChanged = { [weak self] isLoading in
            guard let self else { return }
            self.loginButton.isEnabled = !isLoading
            self.loginButton.setTitle(isLoading ? "" : "Войти", for: .normal)
            isLoading ? self.activityIndicator.startAnimating() : self.activityIndicator.stopAnimating()
        }
        
        viewModel.onError = { [weak self] message in
            self?.errorLabel.text = message
            self?.errorLabel.isHidden = false
        }
    }
}
