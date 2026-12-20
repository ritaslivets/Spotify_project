enum AudioQuality: String, CaseIterable {
    case low
    case normal
    case high
    
    var rawValue: String {
        switch self {
        case .low: return AppStrings.AudioQualityLabels.low
        case .normal: return AppStrings.AudioQualityLabels.normal
        case .high: return AppStrings.AudioQualityLabels.high
        }
    }
}
