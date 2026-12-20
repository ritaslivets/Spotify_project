import UIKit

enum AppColors {
    static let background = UIColor { traitCollection in
        traitCollection.userInterfaceStyle == .dark
        ? UIColor(red: 0.07, green: 0.07, blue: 0.07, alpha: 1.0) // #121212 (тёмная)
        : UIColor.systemBackground                                // белая (светлая)
    }
    
    static let surface = UIColor { traitCollection in
        traitCollection.userInterfaceStyle == .dark
        ? UIColor(red: 0.16, green: 0.16, blue: 0.16, alpha: 1.0) // #282828 (тёмная)
        : UIColor.secondarySystemBackground                       // светло-серая (светлая)
    }
    
    static let spotifyGreen = UIColor(red: 0.11, green: 0.73, blue: 0.33, alpha: 1.0) // #1DB954
    
    static let textPrimary = UIColor.label // Чёрный в светлой, белый в тёмной
    
    static let textSecondary = UIColor.secondaryLabel // Тёмно-серый в светлой, светло-серый в тёмной
    
    static let errorRed = UIColor(red: 0.91, green: 0.25, blue: 0.20, alpha: 1.0)
}
