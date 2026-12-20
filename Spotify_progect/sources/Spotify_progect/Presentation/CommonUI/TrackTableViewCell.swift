import UIKit
import SnapKit
import Kingfisher

final class TrackTableViewCell: UITableViewCell {
    
    static let reuseIdentifier = "TrackTableViewCell"
    
    var onFavoriteTapped: (() -> Void)?
    var onDownloadTapped: (() -> Void)?
    var onAddToPlaylistTapped: (() -> Void)?
    
    private let coverImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.layer.cornerRadius = AppLayout.Radius.coverSmall
        iv.clipsToBounds = true
        iv.backgroundColor = AppColors.surface
        return iv
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: AppLayout.FontSize.headline, weight: .semibold)
        label.textColor = AppColors.textPrimary
        label.lineBreakMode = .byTruncatingTail
        return label
    }()
    
    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: AppLayout.FontSize.footnote, weight: .regular)
        label.textColor = AppColors.textSecondary
        label.lineBreakMode = .byTruncatingTail
        return label
    }()
    
    private let downloadButton: UIButton = {
        let button = UIButton(type: .system)
        button.tintColor = AppColors.textSecondary
        return button
    }()
    
    private let downloadSpinner: UIActivityIndicatorView = {
        let spinner = UIActivityIndicatorView(style: .medium)
        spinner.color = AppColors.spotifyGreen
        spinner.hidesWhenStopped = true
        return spinner
    }()
    
    private let favoriteButton: UIButton = {
        let button = UIButton(type: .system)
        return button
    }()
    
    private let moreButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: AppIcons.more), for: .normal)
        button.tintColor = AppColors.textSecondary
        button.showsMenuAsPrimaryAction = true
        return button
    }()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
        setupActions()
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func configure(with track: Track, isCurrentPlaying: Bool = false, isDownloading: Bool = false) {
        titleLabel.text = track.title
        titleLabel.textColor = isCurrentPlaying ? AppColors.spotifyGreen : AppColors.textPrimary
        subtitleLabel.text = "\(track.artistName) • \(track.duration.formattedDuration())"
        
        if let url = URL(string: track.coverUrl) {
            coverImageView.kf.setImage(with: url, placeholder: UIImage(systemName: AppIcons.trackPlaceholder))
        } else {
            coverImageView.image = UIImage(systemName: AppIcons.trackPlaceholder)
        }
        
        let heartImage = track.isFavorite ? AppIcons.heartFill : AppIcons.heart
        favoriteButton.setImage(UIImage(systemName: heartImage), for: .normal)
        favoriteButton.tintColor = track.isFavorite ? AppColors.spotifyGreen : AppColors.textSecondary
        
        if isDownloading {
            downloadButton.isHidden = true
            downloadSpinner.startAnimating()
        } else {
            downloadSpinner.stopAnimating()
            downloadButton.isHidden = false
            let dlImage = track.isDownloaded ? AppIcons.downloaded : AppIcons.download
            downloadButton.setImage(UIImage(systemName: dlImage), for: .normal)
            downloadButton.tintColor = track.isDownloaded ? AppColors.spotifyGreen : AppColors.textSecondary
        }
        
        setupContextMenu(for: track)
    }
    
    private func setupUI() {
        backgroundColor = .clear
        selectionStyle = .none
        
        let textStack = UIStackView(arrangedSubviews: [titleLabel, subtitleLabel])
        textStack.axis = .vertical
        textStack.spacing = AppLayout.Spacing.xs
        
        let actionsStack = UIStackView(arrangedSubviews: [downloadButton, favoriteButton, moreButton])
        actionsStack.axis = .horizontal
        actionsStack.spacing = AppLayout.Spacing.md
        actionsStack.alignment = .center
        
        contentView.addSubview(coverImageView)
        contentView.addSubview(textStack)
        contentView.addSubview(actionsStack)
        contentView.addSubview(downloadSpinner)
        
        coverImageView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(AppLayout.Spacing.lg)
            make.centerY.equalToSuperview()
            make.size.equalTo(AppLayout.Size.trackCover)
        }
        
        actionsStack.snp.makeConstraints { make in
            make.trailing.equalToSuperview().inset(AppLayout.Spacing.lg)
            make.centerY.equalToSuperview()
        }
        
        [downloadButton, favoriteButton, moreButton].forEach {
            $0.snp.makeConstraints { make in
                make.size.equalTo(AppLayout.Size.iconButton)
            }
        }
        
        downloadSpinner.snp.makeConstraints { make in
            make.center.equalTo(downloadButton)
        }
        
        textStack.snp.makeConstraints { make in
            make.leading.equalTo(coverImageView.snp.trailing).offset(AppLayout.Spacing.md)
            make.trailing.lessThanOrEqualTo(actionsStack.snp.leading).offset(-AppLayout.Spacing.sm)
            make.centerY.equalToSuperview()
        }
    }
    
    private func setupActions() {
        favoriteButton.addAction(UIAction { [weak self] _ in
            self?.onFavoriteTapped?()
        }, for: .touchUpInside)
        
        downloadButton.addAction(UIAction { [weak self] _ in
            self?.onDownloadTapped?()
        }, for: .touchUpInside)
    }
    
    private func setupContextMenu(for track: Track) {
        let addToPlaylistAction = UIAction(
            title: AppStrings.Player.addToPlaylist,
            image: UIImage(systemName: AppIcons.addToPlaylist)
        ) { [weak self] _ in
            self?.onAddToPlaylistTapped?()
        }
        
        let downloadTitle = track.isDownloaded ? AppStrings.Player.removeDownloaded : AppStrings.Player.downloadOffline
        let downloadIcon = track.isDownloaded ? AppIcons.trash : AppIcons.download
        let downloadAction = UIAction(
            title: downloadTitle,
            image: UIImage(systemName: downloadIcon),
            attributes: track.isDownloaded ? .destructive : []
        ) { [weak self] _ in
            self?.onDownloadTapped?()
        }
        
        moreButton.menu = UIMenu(children: [addToPlaylistAction, downloadAction])
    }
}
