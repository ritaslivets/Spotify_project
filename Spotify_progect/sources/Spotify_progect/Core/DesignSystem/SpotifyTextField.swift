import UIKit

final class SpotifyTextField: UITextField {
    
    init(placeholder: String, isSecure: Bool = false, keyboardType: UIKeyboardType = .default) {
        super.init(frame: .zero)
        setupUI(placeholder: placeholder, isSecure: isSecure, keyboardType: keyboardType)
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI(placeholder: String, isSecure: Bool, keyboardType: UIKeyboardType) {
        backgroundColor = AppColors.surface
        textColor = AppColors.textPrimary
        tintColor = AppColors.spotifyGreen
        font = .systemFont(ofSize: 16, weight: .medium)
        layer.cornerRadius = 8
        isSecureTextEntry = isSecure
        self.keyboardType = keyboardType
        autocapitalizationType = .none
        autocorrectionType = .no
        
        attributedPlaceholder = NSAttributedString(
            string: placeholder,
            attributes: [.foregroundColor: AppColors.textSecondary]
        )
        
        // Внутренние отступы текста слева и справа
        let leftPadding = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 48))
        leftView = leftPadding
        leftViewMode = .always
        
        let rightPadding = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 48))
        rightView = rightPadding
        rightViewMode = .always
    }
}
