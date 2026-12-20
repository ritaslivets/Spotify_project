import UIKit
import SnapKit
import Kingfisher
import Combine

final class FullPlayerViewController: UIViewController {
    
    private let viewModel: FullPlayerViewModel
    private var cancellables = Set<AnyCancellable>()
    private var isDraggingSlider = false
    
    private let dismissButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: AppIcons.chevronDown), for: .normal)
        button.tintColor = AppColors.textPrimary
        return button
    }()
    
    private let headerLabel: UILabel = {
        let label = UILabel()
        label.text = AppStrings.Player.nowPlaying
        label.font = .systemFont(ofSize: AppLayout.FontSize.caption, weight: .bold)
        label.textColor = AppColors.textSecondary
        label.textAlignment = .center
        return label
    }()
    
    private let coverImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.layer.cornerRadius = AppLayout.Radius.coverLarge
        iv.clipsToBounds = true
        iv.backgroundColor = AppColors.surface
        return iv
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: AppLayout.FontSize.playerTitle, weight: .bold)
        label.textColor = AppColors.textPrimary
        return label
    }()
    
    private let artistLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: AppLayout.FontSize.headline, weight: .medium)
        label.textColor = AppColors.textSecondary
        return label
    }()
    
    private let favoriteButton: UIButton = {
        let button = UIButton(type: .system)
        button.tintColor = AppColors.textSecondary
        return button
    }()
    
    private let progressSlider: UISlider = {
        let slider = UISlider()
        slider.minimumTrackTintColor = AppColors.spotifyGreen
        slider.maximumTrackTintColor = UIColor.white.withAlphaComponent(0.2)
        slider.setThumbImage(UIImage(systemName: AppIcons.sliderThumb), for: .normal)
        slider.tintColor = AppColors.textPrimary
        return slider
    }()
    
    private let elapsedTimeLabel: UILabel = {
        let label = UILabel()
        label.font = .monospacedDigitSystemFont(ofSize: AppLayout.FontSize.caption, weight: .regular)
        label.textColor = AppColors.textSecondary
        label.text = AppStrings.Player.zeroTime
        return label
    }()
    
    private let remainingTimeLabel: UILabel = {
        let label = UILabel()
        label.font = .monospacedDigitSystemFont(ofSize: AppLayout.FontSize.caption, weight: .regular)
        label.textColor = AppColors.textSecondary
        label.textAlignment = .right
        label.text = AppStrings.Player.zeroTime
        return label
    }()
    
    private let shuffleButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: AppIcons.shuffle), for: .normal)
        button.tintColor = AppColors.textSecondary
        return button
    }()
    
    private let previousButton: UIButton = {
        let button = UIButton(type: .system)
        let config = UIImage.SymbolConfiguration(pointSize: AppLayout.Spacing.xxl, weight: .bold)
        button.setImage(UIImage(systemName: AppIcons.previous, withConfiguration: config), for: .normal)
        button.tintColor = AppColors.textPrimary
        return button
    }()
    
    private let playPauseButton: UIButton = {
        let button = UIButton(type: .system)
        button.backgroundColor = AppColors.textPrimary
        button.tintColor = AppColors.background
        button.layer.cornerRadius = AppLayout.Radius.playButton
        return button
    }()
    
    private let nextButton: UIButton = {
        let button = UIButton(type: .system)
        let config = UIImage.SymbolConfiguration(pointSize: AppLayout.Spacing.xxl, weight: .bold)
        button.setImage(UIImage(systemName: AppIcons.next, withConfiguration: config), for: .normal)
        button.tintColor = AppColors.textPrimary
        return button
    }()
    
    private let repeatButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: AppIcons.repeatAll), for: .normal)
        button.tintColor = AppColors.textSecondary
        return button
    }()
    
    init(viewModel: FullPlayerViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupActions()
        bindViewModel()
    }
    
    private func setupUI() {
        view.backgroundColor = AppColors.background
        
        let titleStack = UIStackView(arrangedSubviews: [titleLabel, artistLabel])
        titleStack.axis = .vertical
        titleStack.spacing = AppLayout.Spacing.xs
        
        let controlsStack = UIStackView(arrangedSubviews: [
            shuffleButton,
            previousButton,
            playPauseButton,
            nextButton,
            repeatButton
        ])
        controlsStack.axis = .horizontal
        controlsStack.distribution = .equalSpacing
        controlsStack.alignment = .center
        
        view.addSubview(dismissButton)
        view.addSubview(headerLabel)
        view.addSubview(coverImageView)
        view.addSubview(titleStack)
        view.addSubview(favoriteButton)
        view.addSubview(progressSlider)
        view.addSubview(elapsedTimeLabel)
        view.addSubview(remainingTimeLabel)
        view.addSubview(controlsStack)
        
        dismissButton.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).offset(AppLayout.Spacing.md)
            make.leading.equalToSuperview().offset(AppLayout.Spacing.lg)
            make.size.equalTo(36)
        }
        
        headerLabel.snp.makeConstraints { make in
            make.centerY.equalTo(dismissButton)
            make.centerX.equalToSuperview()
        }
        
        coverImageView.snp.makeConstraints { make in
            make.top.equalTo(headerLabel.snp.bottom).offset(AppLayout.Spacing.xxl)
            make.horizontalEdges.equalToSuperview().inset(AppLayout.Spacing.xxl)
            make.height.equalTo(coverImageView.snp.width)
        }
        
        favoriteButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().inset(AppLayout.Spacing.xxl)
            make.centerY.equalTo(titleStack)
            make.size.equalTo(36)
        }
        
        titleStack.snp.makeConstraints { make in
            make.top.equalTo(coverImageView.snp.bottom).offset(AppLayout.Spacing.xxl)
            make.leading.equalToSuperview().offset(AppLayout.Spacing.xxl)
            make.trailing.equalTo(favoriteButton.snp.leading).offset(-AppLayout.Spacing.md)
        }
        
        progressSlider.snp.makeConstraints { make in
            make.top.equalTo(titleStack.snp.bottom).offset(AppLayout.Spacing.xl)
            make.horizontalEdges.equalToSuperview().inset(AppLayout.Spacing.xxl)
        }
        
        elapsedTimeLabel.snp.makeConstraints { make in
            make.top.equalTo(progressSlider.snp.bottom).offset(AppLayout.Spacing.xs)
            make.leading.equalTo(progressSlider)
        }
        
        remainingTimeLabel.snp.makeConstraints { make in
            make.top.equalTo(progressSlider.snp.bottom).offset(AppLayout.Spacing.xs)
            make.trailing.equalTo(progressSlider)
        }
        
        playPauseButton.snp.makeConstraints { make in
            make.size.equalTo(AppLayout.Size.playPauseLarge)
        }
        
        controlsStack.snp.makeConstraints { make in
            make.top.equalTo(elapsedTimeLabel.snp.bottom).offset(AppLayout.Spacing.xl)
            make.horizontalEdges.equalToSuperview().inset(AppLayout.Spacing.xxl)
        }
    }
    
    private func setupActions() {
        let player = viewModel.playerService
        
        dismissButton.addAction(UIAction { [weak self] _ in
            self?.dismiss(animated: true)
        }, for: .touchUpInside)
        
        favoriteButton.addAction(UIAction { [weak self] _ in
            self?.viewModel.toggleFavorite()
        }, for: .touchUpInside)
        
        playPauseButton.addAction(UIAction { _ in
            player.togglePlayPause()
        }, for: .touchUpInside)
        
        nextButton.addAction(UIAction { _ in
            player.playNext()
        }, for: .touchUpInside)
        
        previousButton.addAction(UIAction { _ in
            player.playPrevious()
        }, for: .touchUpInside)
        
        shuffleButton.addAction(UIAction { _ in
            player.toggleShuffle()
        }, for: .touchUpInside)
        
        repeatButton.addAction(UIAction { _ in
            player.cycleRepeatMode()
        }, for: .touchUpInside)
        
        progressSlider.addAction(UIAction { [weak self] _ in
            self?.isDraggingSlider = true
        }, for: .touchDown)
        
        progressSlider.addAction(UIAction { [weak self] _ in
            guard let self else { return }
            let targetTime = TimeInterval(self.progressSlider.value) * player.duration
            player.seek(to: targetTime)
            self.isDraggingSlider = false
        }, for: [.touchUpInside, .touchUpOutside])
    }
    
    private func bindViewModel() {
        let player = viewModel.playerService
        
        player.currentTrackPublisher
            .receive(on: RunLoop.main)
            .sink { [weak self] track in
                guard let self, let track else { return }
                self.titleLabel.text = track.title
                self.artistLabel.text = track.artistName
                
                let heartIcon = track.isFavorite ? AppIcons.heartFill : AppIcons.heart
                let config = UIImage.SymbolConfiguration(pointSize: AppLayout.FontSize.title1, weight: .semibold)
                self.favoriteButton.setImage(UIImage(systemName: heartIcon, withConfiguration: config), for: .normal)
                self.favoriteButton.tintColor = track.isFavorite ? AppColors.spotifyGreen : AppColors.textSecondary
                
                if let url = URL(string: track.coverUrl) {
                    self.coverImageView.kf.setImage(with: url, placeholder: UIImage(systemName: AppIcons.trackPlaceholder))
                }
            }
            .store(in: &cancellables)
        
        player.isPlayingPublisher
            .receive(on: RunLoop.main)
            .sink { [weak self] isPlaying in
                let icon = isPlaying ? AppIcons.pause : AppIcons.play
                let config = UIImage.SymbolConfiguration(pointSize: 26, weight: .bold)
                self?.playPauseButton.setImage(UIImage(systemName: icon, withConfiguration: config), for: .normal)
            }
            .store(in: &cancellables)
        
        Publishers.CombineLatest(player.currentTimePublisher, player.durationPublisher)
            .receive(on: RunLoop.main)
            .sink { [weak self] currentTime, duration in
                guard let self else { return }
                self.elapsedTimeLabel.text = currentTime.formattedDuration()
                self.remainingTimeLabel.text = duration.formattedDuration()
                if !self.isDraggingSlider && duration > 0 {
                    self.progressSlider.value = Float(currentTime / duration)
                }
            }
            .store(in: &cancellables)
        
        player.isShuffleEnabledPublisher
            .receive(on: RunLoop.main)
            .sink { [weak self] enabled in
                self?.shuffleButton.tintColor = enabled ? AppColors.spotifyGreen : AppColors.textSecondary
            }
            .store(in: &cancellables)
        
        player.repeatModePublisher
            .receive(on: RunLoop.main)
            .sink { [weak self] mode in
                switch mode {
                case .off:
                    self?.repeatButton.setImage(UIImage(systemName: AppIcons.repeatAll), for: .normal)
                    self?.repeatButton.tintColor = AppColors.textSecondary
                case .all:
                    self?.repeatButton.setImage(UIImage(systemName: AppIcons.repeatAll), for: .normal)
                    self?.repeatButton.tintColor = AppColors.spotifyGreen
                case .one:
                    self?.repeatButton.setImage(UIImage(systemName: AppIcons.repeatOne), for: .normal)
                    self?.repeatButton.tintColor = AppColors.spotifyGreen
                }
            }
            .store(in: &cancellables)
    }
}
