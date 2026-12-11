//
//  RegisterViewController.swift
//  Spotify_progect
//
//  Created by Slivets Margarita on 6.12.26.
//

import UIKit
import SnapKit

final class RegisterViewController: UIViewController {
    
    private let viewModel: AuthViewModel
    
    // MARK: - UI Elements
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Создать аккаунт"
        label.textColor = AppColors.textPrimary
        label.font = .systemFont(ofSize: 28, weight: .bold)
        label.textAlignment = .center
        return label
    }()
    
    private let nameTextField = SpotifyTextField(placeholder: "Как вас зовут?")
    private let emailTextField = SpotifyTextField(
        placeholder: "Электронная почта",
        keyboardType: .emailAddress
    )
    private let passwordTextField = SpotifyTextField(
        placeholder: "Пароль (минимум 6 символов)",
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
    
    private let registerButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Зарегистрироваться", for: .normal)
        button.setTitleColor(.black, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .bold)
        button.backgroundColor = AppColors.spotifyGreen
        button.layer.cornerRadius = 25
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
        navigationController?.navigationBar.tintColor = AppColors.textPrimary
        
        let stackView = UIStackView(arrangedSubviews: [
            nameTextField,
            emailTextField,
            passwordTextField,
            errorLabel,
            registerButton
        ])
        stackView.axis = .vertical
        stackView.spacing = 16
        stackView.setCustomSpacing(24, after: passwordTextField)
        
        view.addSubview(titleLabel)
        view.addSubview(stackView)
        registerButton.addSubview(activityIndicator)
        
        titleLabel.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).offset(24)
            make.horizontalEdges.equalToSuperview().inset(24)
        }
        
        [nameTextField, emailTextField, passwordTextField, registerButton].forEach {
            $0.snp.makeConstraints { make in
                make.height.equalTo(50)
            }
        }
        
        stackView.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(32)
            make.horizontalEdges.equalToSuperview().inset(24)
        }
        
        activityIndicator.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
    }
    
    private func setupActions() {
        registerButton.addAction(UIAction { [weak self] _ in
            guard let self else { return }
            self.errorLabel.isHidden = true
            self.viewModel.register(
                name: self.nameTextField.text,
                email: self.emailTextField.text,
                password: self.passwordTextField.text
            )
        }, for: .touchUpInside)
        
        let tapGesture = UITapGestureRecognizer(target: view, action: #selector(UIView.endEditing))
        view.addGestureRecognizer(tapGesture)
    }
    
    private func bindViewModel() {
        viewModel.onLoadingStateChanged = { [weak self] isLoading in
            guard let self else { return }
            self.registerButton.isEnabled = !isLoading
            self.registerButton.setTitle(isLoading ? "" : "Зарегистрироваться", for: .normal)
            isLoading ? self.activityIndicator.startAnimating() : self.activityIndicator.stopAnimating()
        }
        
        viewModel.onError = { [weak self] message in
            self?.errorLabel.text = message
            self?.errorLabel.isHidden = false
        }
    }
}
