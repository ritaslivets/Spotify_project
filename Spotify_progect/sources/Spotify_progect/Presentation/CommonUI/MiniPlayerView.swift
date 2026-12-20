import UIKit
import SnapKit
import Kingfisher
import Combine

final class MiniPlayerView: UIView {
    
    var onTap: (() -> Void)?
    
    private let playerService: AudioPlayerServiceProtocol
    private var cancellables = Set<AnyCancellable>()
    
    private let coverImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.layer.cornerRadius = AppLayout.Radius.coverSmall
        iv.clipsToBounds = true
        iv.backgroundColor = .darkGray
        return iv
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: AppLayout.FontSize.body, weight: .bold)
        label.textColor = AppColors.textPrimary
        return label
    }()
    
    private let artistLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: AppLayout.FontSize.caption, weight: .regular)
        label.textColor = AppColors.textSecondary
        return label
    }()
    
    private let playPauseButton: UIButton = {
        let button = UIButton(type: .system)
        button.tintColor = AppColors.textPrimary
        button.setImage(UIImage(systemName: AppIcons.play), for: .normal)
        return button
    }()
    
    private let nextButton: UIButton = {
        let button = UIButton(type: .system)
        button.tintColor = AppColors.textPrimary
        button.setImage(UIImage(systemName: AppIcons.next), for: .normal)
        return button
    }()
    
    private let progressView: UIProgressView = {
        let pv = UIProgressView(progressViewStyle: .bar)
        pv.trackTintColor = UIColor.white.withAlphaComponent(0.15)
        pv.progressTintColor = AppColors.spotifyGreen
        return pv
    }()
    
    init(playerService: AudioPlayerServiceProtocol) {
        self.playerService = playerService
        super.init(frame: .zero)
        setupUI()
        setupActions()
        bindPlayer()
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        backgroundColor = AppColors.surface
        layer.cornerRadius = AppLayout.Radius.miniPlayer
        clipsToBounds = true
        isHidden = true
        
        let textStack = UIStackView(arrangedSubviews: [titleLabel, artistLabel])
        textStack.axis = .vertical
        textStack.spacing = 2
        
        addSubview(coverImageView)
        addSubview(textStack)
        addSubview(playPauseButton)
        addSubview(nextButton)
        addSubview(progressView)
        
        coverImageView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(AppLayout.Spacing.sm)
            make.centerY.equalToSuperview().offset(-1)
            make.size.equalTo(AppLayout.Size.miniPlayerCover)
        }
        
        nextButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().inset(AppLayout.Spacing.md)
            make.centerY.equalToSuperview()
            make.size.equalTo(AppLayout.Size.playerControlButton)
        }
        
        playPauseButton.snp.makeConstraints { make in
            make.trailing.equalTo(nextButton.snp.leading).offset(-AppLayout.Spacing.sm)
            make.centerY.equalToSuperview()
            make.size.equalTo(AppLayout.Size.playerControlButton)
        }
        
        textStack.snp.makeConstraints { make in
            make.leading.equalTo(coverImageView.snp.trailing).offset(AppLayout.Spacing.sm)
            make.trailing.lessThanOrEqualTo(playPauseButton.snp.leading).offset(-AppLayout.Spacing.sm)
            make.centerY.equalToSuperview()
        }
        
        progressView.snp.makeConstraints { make in
            make.horizontalEdges.bottom.equalToSuperview()
            make.height.equalTo(2)
        }
    }
    
    private func setupActions() {
        playPauseButton.addAction(UIAction { [weak self] _ in
            self?.playerService.togglePlayPause()
        }, for: .touchUpInside)
        
        nextButton.addAction(UIAction { [weak self] _ in
            self?.playerService.playNext()
        }, for: .touchUpInside)
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleViewTap))
        addGestureRecognizer(tapGesture)
    }
    
    @objc private func handleViewTap() {
        onTap?()
    }
    
    private func bindPlayer() {
        playerService.currentTrackPublisher
            .receive(on: RunLoop.main)
            .sink { [weak self] track in
                guard let self else { return }
                guard let track else {
                    self.isHidden = true
                    return
                }
                self.isHidden = false
                self.titleLabel.text = track.title
                self.artistLabel.text = track.artistName
                if let url = URL(string: track.coverUrl) {
                    self.coverImageView.kf.setImage(with: url, placeholder: UIImage(systemName: AppIcons.trackPlaceholder))
                }
            }
            .store(in: &cancellables)
        
        playerService.isPlayingPublisher
            .receive(on: RunLoop.main)
            .sink { [weak self] isPlaying in
                let iconName = isPlaying ? AppIcons.pause : AppIcons.play
                self?.playPauseButton.setImage(UIImage(systemName: iconName), for: .normal)
            }
            .store(in: &cancellables)
        
        Publishers.CombineLatest(playerService.currentTimePublisher, playerService.durationPublisher)
            .receive(on: RunLoop.main)
            .sink { [weak self] currentTime, duration in
                guard duration > 0 else {
                    self?.progressView.progress = 0
                    return
                }
                self?.progressView.progress = Float(currentTime / duration)
            }
            .store(in: &cancellables)
    }
}
