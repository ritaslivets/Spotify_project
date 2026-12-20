//
//  HomeViewController.swift
//  Spotify_progect
//
//  Created by Slivets Margarita on 20.12.26.
//

import UIKit
import SnapKit
import Combine

final class HomeViewController: UIViewController {
    
    private let viewModel: HomeViewModel
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - UI Elements
    private let tableView: UITableView = {
        let tv = UITableView(frame: .zero, style: .plain)
        tv.backgroundColor = .clear
        tv.separatorStyle = .none
        tv.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 80, right: 0) // Отступ под мини-плеер
        return tv
    }()
    
    private lazy var playlistsCollectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.itemSize = CGSize(width: 144, height: 196)
        layout.minimumLineSpacing = 14
        layout.sectionInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.backgroundColor = .clear
        cv.showsHorizontalScrollIndicator = false
        cv.dataSource = self
        cv.register(PlaylistCardCell.self, forCellWithReuseIdentifier: PlaylistCardCell.reuseIdentifier)
        return cv
    }()
    
    private let refreshControl = UIRefreshControl()
    
    // MARK: - Init
    init(viewModel: HomeViewModel) {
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
        setupTableHeader()
        bindViewModel()
        viewModel.loadData()
    }
    
    // MARK: - Setup
    private func setupUI() {
        title = AppStrings.Home.title
        view.backgroundColor = AppColors.background
        navigationController?.navigationBar.prefersLargeTitles = true
        
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(TrackTableViewCell.self, forCellReuseIdentifier: TrackTableViewCell.reuseIdentifier)
        
        refreshControl.tintColor = AppColors.spotifyGreen
        refreshControl.addAction(UIAction { [weak self] _ in
            self?.viewModel.loadData()
        }, for: .valueChanged)
        tableView.refreshControl = refreshControl
        
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
    
    private func setupTableHeader() {
        let headerView = UIView(frame: CGRect(x: 0, y: 0, width: UIScreen.main.bounds.width, height: 290))
        
        let playlistsTitle = UILabel()
        playlistsTitle.text = AppStrings.Home.playlistsSection
        playlistsTitle.font = .systemFont(ofSize: 20, weight: .bold)
        playlistsTitle.textColor = AppColors.textPrimary
        
        let tracksTitle = UILabel()
        tracksTitle.text = AppStrings.Home.tracksSection
        tracksTitle.font = .systemFont(ofSize: 20, weight: .bold)
        tracksTitle.textColor = AppColors.textPrimary
        
        headerView.addSubview(playlistsTitle)
        headerView.addSubview(playlistsCollectionView)
        headerView.addSubview(tracksTitle)
        
        playlistsTitle.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(8)
            make.horizontalEdges.equalToSuperview().inset(16)
        }
        
        playlistsCollectionView.snp.makeConstraints { make in
            make.top.equalTo(playlistsTitle.snp.bottom).offset(12)
            make.horizontalEdges.equalToSuperview()
            make.height.equalTo(200)
        }
        
        tracksTitle.snp.makeConstraints { make in
            make.top.equalTo(playlistsCollectionView.snp.bottom).offset(16)
            make.horizontalEdges.equalToSuperview().inset(16)
        }
        
        tableView.tableHeaderView = headerView
    }
    
    private func bindViewModel() {
        viewModel.$playlists
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.playlistsCollectionView.reloadData()
            }
            .store(in: &cancellables)
        
        viewModel.$tracks
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.tableView.reloadData()
            }
            .store(in: &cancellables)
        
        viewModel.$downloadingTrackIds
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.tableView.reloadData()
            }
            .store(in: &cancellables)
        
        viewModel.$isLoading
            .receive(on: RunLoop.main)
            .sink { [weak self] isLoading in
                if !isLoading {
                    self?.refreshControl.endRefreshing()
                }
            }
            .store(in: &cancellables)
        
        viewModel.playerService.currentTrackPublisher
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.tableView.reloadData()
            }
            .store(in: &cancellables)
    }
}

// MARK: - UICollectionViewDataSource
extension HomeViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        viewModel.playlists.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: PlaylistCardCell.reuseIdentifier,
            for: indexPath
        ) as? PlaylistCardCell else {
            return UICollectionViewCell()
        }
        cell.configure(with: viewModel.playlists[indexPath.item])
        return cell
    }
}

// MARK: - UITableViewDataSource & Delegate
extension HomeViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.tracks.count
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        AppLayout.Size.trackCellHeight
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: TrackTableViewCell.reuseIdentifier,
            for: indexPath
        ) as? TrackTableViewCell else {
            return UITableViewCell()
        }
        
        let track = viewModel.tracks[indexPath.row]
        let isPlayingThis = viewModel.playerService.currentTrack?.id == track.id
        let isDownloading = viewModel.downloadingTrackIds.contains(track.id)
        
        cell.configure(with: track, isCurrentPlaying: isPlayingThis, isDownloading: isDownloading)
        cell.onFavoriteTapped = { [weak self] in
            self?.viewModel.toggleFavorite(for: track)
        }
        cell.onDownloadTapped = { [weak self] in
            self?.viewModel.toggleDownload(for: track)
        }
        cell.onAddToPlaylistTapped = { [weak self] in
            guard let self else { return }
            self.showAddToPlaylistAlert(track: track, playlists: self.viewModel.playlists) { playlist in
                self.viewModel.addTrack(track, toPlaylist: playlist) { success in
                    let message = success
                    ? "Добавлено в «\(playlist.title)»"
                    : "Не удалось добавить трек"
                    self.showToast(message: message)
                }
            }
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let track = viewModel.tracks[indexPath.row]
        viewModel.playTrack(track)
    }
}
