import UIKit
import SnapKit
import Kingfisher

final class PlaylistCardCell: UICollectionViewCell {
    static let reuseIdentifier = "PlaylistCardCell"
    
    private let coverImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.layer.cornerRadius = AppLayout.Radius.card
        iv.clipsToBounds = true
        iv.backgroundColor = AppColors.surface
        return iv
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: AppLayout.FontSize.body, weight: .bold)
        label.textColor = AppColors.textPrimary
        label.numberOfLines = 1
        return label
    }()
    
    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: AppLayout.FontSize.caption, weight: .regular)
        label.textColor = AppColors.textSecondary
        label.numberOfLines = 2
        return label
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func configure(with playlist: Playlist) {
        titleLabel.text = playlist.title
        subtitleLabel.text = playlist.description
        if let url = URL(string: playlist.coverUrl), !playlist.coverUrl.isEmpty {
            coverImageView.kf.setImage(with: url, placeholder: UIImage(systemName: AppIcons.logo))
        } else {
            coverImageView.image = UIImage(systemName: AppIcons.logo)
            coverImageView.tintColor = AppColors.spotifyGreen
        }
    }
    
    private func setupUI() {
        contentView.addSubview(coverImageView)
        contentView.addSubview(titleLabel)
        contentView.addSubview(subtitleLabel)
        
        coverImageView.snp.makeConstraints { make in
            make.top.horizontalEdges.equalToSuperview()
            make.height.equalTo(coverImageView.snp.width)
        }
        
        titleLabel.snp.makeConstraints { make in
            make.top.equalTo(coverImageView.snp.bottom).offset(AppLayout.Spacing.sm)
            make.horizontalEdges.equalToSuperview()
        }
        
        subtitleLabel.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(2)
            make.horizontalEdges.equalToSuperview()
        }
    }
}
