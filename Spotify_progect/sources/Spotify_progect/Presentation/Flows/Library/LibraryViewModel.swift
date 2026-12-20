//
//  LibraryViewModel.swift
//  Spotify_progect
//
//  Created by Slivets Margarita on 20.12.26.
//

import Foundation
import Combine

enum LibrarySection: Int, CaseIterable {
    case favorites = 0
    case playlists = 1
    case downloaded = 2
    case history = 3
    
    var title: String {
        switch self {
        case .favorites: return AppStrings.Library.favorites
        case .playlists: return AppStrings.Library.playlists
        case .downloaded: return AppStrings.Library.downloaded
        case .history: return AppStrings.Library.history
        }
    }
}

@MainActor
final class LibraryViewModel {
    private let musicRepository: MusicRepositoryProtocol
    let playerService: AudioPlayerServiceProtocol
    
    @Published var selectedSection: LibrarySection = .favorites {
        didSet { loadCurrentSection() }
    }
    
    @Published private(set) var tracks: [Track] = []
    @Published private(set) var playlists: [Playlist] = []
    
    init(musicRepository: MusicRepositoryProtocol, playerService: AudioPlayerServiceProtocol) {
        self.musicRepository = musicRepository
        self.playerService = playerService
    }
    
    func loadCurrentSection() {
        switch selectedSection {
        case .favorites:
            Task {
                let allTracks = (try? await musicRepository.fetchTracks()) ?? []
                self.tracks = allTracks.filter { $0.isFavorite }
            }
        case .playlists:
            Task {
                self.playlists = (try? await musicRepository.fetchPlaylists()) ?? []
            }
        case .downloaded:
            self.tracks = musicRepository.getDownloadedTracks()
        case .history:
            self.tracks = musicRepository.getListeningHistory()
        }
    }
    
    func playTrack(_ track: Track) {
        playerService.play(track: track, in: tracks)
        if selectedSection == .history {
            tracks = musicRepository.getListeningHistory()
        }
    }
    
    func toggleFavorite(for track: Track) {
        Task {
            if let newState = try? await musicRepository.toggleFavorite(track: track) {
                if playerService.currentTrack?.id == track.id {
                    playerService.updateCurrentTrackFavoriteState(isFavorite: newState)
                }
                loadCurrentSection()
            }
        }
    }
    
    func toggleDownload(for track: Track) {
        if track.isDownloaded {
            try? musicRepository.deleteDownloadedTrack(track)
            loadCurrentSection()
        } else {
            Task {
                _ = try? await musicRepository.downloadTrack(track)
                loadCurrentSection()
            }
        }
    }
    
    func createPlaylist(title: String, description: String) {
        Task {
            do {
                _ = try await musicRepository.createPlaylist(title: title, description: description)
                if selectedSection == .playlists {
                    loadCurrentSection()
                }
            } catch {
                print("Ошибка создания плейлиста: \(error.localizedDescription)")
            }
        }
    }
    
    func fetchPlaylistsForPicker() async -> [Playlist] {
        if playlists.isEmpty {
            playlists = (try? await musicRepository.fetchPlaylists()) ?? []
        }
        return playlists
    }
    
    func addTrack(_ track: Track, toPlaylist playlist: Playlist, completion: @escaping (Bool) -> Void) {
        Task {
            do {
                try await musicRepository.addTrack(track.id, toPlaylist: playlist.id)
                if let index = playlists.firstIndex(where: { $0.id == playlist.id }),
                   !playlists[index].trackIds.contains(track.id) {
                    let updatedIds = playlists[index].trackIds + [track.id]
                    let old = playlists[index]
                    playlists[index] = Playlist(
                        id: old.id,
                        title: old.title,
                        description: old.description,
                        coverUrl: old.coverUrl,
                        ownerId: old.ownerId,
                        trackIds: updatedIds
                    )
                }
                completion(true)
            } catch {
                print("\(AppStrings.Common.errorTitle): \(error.localizedDescription)")
                completion(false)
            }
        }
    }
}
