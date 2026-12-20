//
//  LibraryViewController.swift
//  Spotify_progect
//
//  Created by Slivets Margarita on 20.12.26.
//

import UIKit
import SnapKit
import Combine

final class LibraryViewController: UIViewController {
    
    private let viewModel: LibraryViewModel
    private var cancellables = Set<AnyCancellable>()
    
    private let segmentedControl: UISegmentedControl = {
        let items = LibrarySection.allCases.map { $0.title }
        let sc = UISegmentedControl(items: items)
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
    
    private let emptyLabel: UILabel = {
        let label = UILabel()
        label.textColor = AppColors.textSecondary
        label.font = .systemFont(ofSize: 15, weight: .medium)
        label.textAlignment = .center
        label.numberOfLines = 0
        label.isHidden = true
        return label
    }()
    
    // MARK: - Init
    init(viewModel: LibraryViewModel) {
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
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // Обновляем данные при каждом переходе на вкладку (чтобы видеть новые лайки и историю)
        viewModel.loadCurrentSection()
    }
    
    // MARK: - Setup
    private func setupUI() {
        title = "Медиатека"
        view.backgroundColor = AppColors.background
        navigationController?.navigationBar.prefersLargeTitles = true
        
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "plus"),
            style: .plain,
            target: self,
            action: #selector(didTapAddPlaylist)
        )
        navigationItem.rightBarButtonItem?.tintColor = AppColors.spotifyGreen
        
        segmentedControl.addAction(UIAction { [weak self] _ in
            guard let self,
                  let section = LibrarySection(rawValue: self.segmentedControl.selectedSegmentIndex) else { return }
            self.viewModel.selectedSection = section
        }, for: .valueChanged)
        
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(TrackTableViewCell.self, forCellReuseIdentifier: TrackTableViewCell.reuseIdentifier)
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "PlaylistRowCell")
        
        view.addSubview(segmentedControl)
        view.addSubview(tableView)
        view.addSubview(emptyLabel)
        
        segmentedControl.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).offset(8)
            make.horizontalEdges.equalToSuperview().inset(16)
            make.height.equalTo(34)
        }
        
        tableView.snp.makeConstraints { make in
            make.top.equalTo(segmentedControl.snp.bottom).offset(8)
            make.horizontalEdges.bottom.equalToSuperview()
        }
        
        emptyLabel.snp.makeConstraints { make in
            make.center.equalTo(tableView)
            make.horizontalEdges.equalToSuperview().inset(32)
        }
    }
    
    private func bindViewModel() {
        viewModel.$tracks
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.updateUIState()
            }
            .store(in: &cancellables)
        
        viewModel.$playlists
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.updateUIState()
            }
            .store(in: &cancellables)
        
        viewModel.playerService.currentTrackPublisher
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.tableView.reloadData()
            }
            .store(in: &cancellables)
    }
    
    private func updateUIState() {
        tableView.reloadData()
        switch viewModel.selectedSection {
        case .favorites:
            emptyLabel.text = "У вас пока нет любимых треков.\nНажмите на сердечко, чтобы добавить."
            emptyLabel.isHidden = !viewModel.tracks.isEmpty
        case .playlists:
            emptyLabel.text = "Плейлистов пока нет.\nНажмите +, чтобы создать свой."
            emptyLabel.isHidden = !viewModel.playlists.isEmpty
        case .downloaded:
            emptyLabel.text = "Нет скачанных треков.\nНажмите на иконку загрузки рядом с треком."
            emptyLabel.isHidden = !viewModel.tracks.isEmpty
        case .history:
            emptyLabel.text = "История прослушивания пуста."
            emptyLabel.isHidden = !viewModel.tracks.isEmpty
        }
    }
    
    @objc private func didTapAddPlaylist() {
        let alert = UIAlertController(
            title: "Новый плейлист",
            message: "Введите название и описание",
            preferredStyle: .alert
        )
        alert.addTextField { $0.placeholder = "Название плейлиста" }
        alert.addTextField { $0.placeholder = "Описание (необязательно)" }
        
        alert.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        alert.addAction(UIAlertAction(title: "Создать", style: .default) { [weak self] _ in
            guard let title = alert.textFields?[0].text?.trimmingCharacters(in: .whitespacesAndNewlines),
                  !title.isEmpty else { return }
            let desc = alert.textFields?[1].text ?? ""
            self?.viewModel.createPlaylist(title: title, description: desc)
        })
        
        present(alert, animated: true)
    }
}

// MARK: - UITableViewDataSource & Delegate
extension LibraryViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.selectedSection == .playlists ? viewModel.playlists.count : viewModel.tracks.count
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        68
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if viewModel.selectedSection == .playlists {
            let cell = tableView.dequeueReusableCell(withIdentifier: "PlaylistRowCell", for: indexPath)
            let playlist = viewModel.playlists[indexPath.row]
            var content = cell.defaultContentConfiguration()
            content.text = playlist.title
            content.secondaryText = playlist.description.isEmpty ? "Треков: \(playlist.trackIds.count)" : playlist.description
            content.textProperties.color = AppColors.textPrimary
            content.secondaryTextProperties.color = AppColors.textSecondary
            content.image = UIImage(systemName: "music.note.list")
            content.imageProperties.tintColor = AppColors.spotifyGreen
            cell.contentConfiguration = content
            cell.backgroundColor = .clear
            cell.selectionStyle = .none
            return cell
        }
        
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: TrackTableViewCell.reuseIdentifier,
            for: indexPath
        ) as? TrackTableViewCell else {
            return UITableViewCell()
        }
        
        let track = viewModel.tracks[indexPath.row]
        let isPlayingThis = viewModel.playerService.currentTrack?.id == track.id
        cell.configure(with: track, isCurrentPlaying: isPlayingThis)
        cell.onFavoriteTapped = { [weak self] in
            self?.viewModel.toggleFavorite(for: track)
        }
        cell.onDownloadTapped = { [weak self] in
            self?.viewModel.toggleDownload(for: track)
        }
        cell.onAddToPlaylistTapped = { [weak self] in
            guard let self else { return }
            Task { @MainActor in
                let playlists = await self.viewModel.fetchPlaylistsForPicker()
                self.showAddToPlaylistAlert(track: track, playlists: playlists) { playlist in
                    self.viewModel.addTrack(track, toPlaylist: playlist) { success in
                        let message = success
                        ? "Добавлено в «\(playlist.title)»"
                        : "Не удалось добавить трек"
                        self.showToast(message: message)
                    }
                }
            }
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        guard viewModel.selectedSection != .playlists else { return }
        let track = viewModel.tracks[indexPath.row]
        viewModel.playTrack(track)
    }
}
