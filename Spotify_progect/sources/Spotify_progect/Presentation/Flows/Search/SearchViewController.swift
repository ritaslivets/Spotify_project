//
//  SearchViewController.swift
//  Spotify_progect
//
//  Created by Slivets Margarita on 20.12.26.
//

import UIKit
import SnapKit
import Combine

final class SearchViewController: UIViewController {
    
    private let viewModel: SearchViewModel
    private var cancellables = Set<AnyCancellable>()
    
    private let searchController = UISearchController(searchResultsController: nil)
    
    private let genreSegmentedControl: UISegmentedControl = {
        let sc = UISegmentedControl(items: ["Все", "Pop", "Rock", "Hip-Hop", "Electronic"])
        sc.selectedSegmentIndex = 0
        sc.selectedSegmentTintColor = AppColors.spotifyGreen
        sc.setTitleTextAttributes([.foregroundColor: UIColor.black], for: .selected)
        sc.setTitleTextAttributes([.foregroundColor: AppColors.textPrimary], for: .normal)
        return sc
    }()
    
    private let tableView: UITableView = {
        let tv = UITableView(frame: .zero, style: .plain)
        tv.backgroundColor = .clear
        tv.separatorStyle = .none
        tv.contentInset = UIEdgeInsets(top: 8, left: 0, bottom: 80, right: 0)
        return tv
    }()
    
    // MARK: - Init
    init(viewModel: SearchViewModel) {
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
        bindViewModel()
        viewModel.loadTracks()
    }
    
    // MARK: - Setup
    private func setupUI() {
        title = "Поиск"
        view.backgroundColor = AppColors.background
        navigationController?.navigationBar.prefersLargeTitles = true
        
        searchController.searchResultsUpdater = self
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.searchBar.placeholder = "Треки, артисты или жанры"
        navigationItem.searchController = searchController
        navigationItem.hidesSearchBarWhenScrolling = false
        definesPresentationContext = true
        
        genreSegmentedControl.addAction(UIAction { [weak self] _ in
            guard let self else { return }
            let index = self.genreSegmentedControl.selectedSegmentIndex
            self.viewModel.selectedGenre = self.viewModel.genres[index]
        }, for: .valueChanged)
        
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(TrackTableViewCell.self, forCellReuseIdentifier: TrackTableViewCell.reuseIdentifier)
        
        view.addSubview(genreSegmentedControl)
        view.addSubview(tableView)
        
        genreSegmentedControl.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).offset(8)
            make.horizontalEdges.equalToSuperview().inset(16)
            make.height.equalTo(34)
        }
        
        tableView.snp.makeConstraints { make in
            make.top.equalTo(genreSegmentedControl.snp.bottom).offset(8)
            make.horizontalEdges.bottom.equalToSuperview()
        }
    }
    
    private func bindViewModel() {
        viewModel.$filteredTracks
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.tableView.reloadData()
            }
            .store(in: &cancellables)
        
        viewModel.playerService.currentTimePublisher
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.tableView.reloadData()
            }
            .store(in: &cancellables)
    }
}

// MARK: - UISearchResultsUpdating
extension SearchViewController: UISearchResultsUpdating {
    func updateSearchResults(for searchController: UISearchController) {
        viewModel.searchQuery = searchController.searchBar.text ?? ""
    }
}

// MARK: - UITableViewDataSource & Delegate
extension SearchViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.filteredTracks.count
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        68
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: TrackTableViewCell.reuseIdentifier,
            for: indexPath
        ) as? TrackTableViewCell else {
            return UITableViewCell()
        }
        
        let track = viewModel.filteredTracks[indexPath.row]
        let isPlayingThis = viewModel.playerService.currentTrack?.id == track.id
        cell.configure(with: track, isCurrentPlaying: isPlayingThis)
        cell.onFavoriteTapped = { [weak self] in
            self?.viewModel.toggleFavorite(for: track)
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
        let track = viewModel.filteredTracks[indexPath.row]
        viewModel.playTrack(track)
    }
}
