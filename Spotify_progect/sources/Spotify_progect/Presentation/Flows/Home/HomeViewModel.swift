//
//  HomeViewModel.swift
//  Spotify_progect
//
//  Created by Slivets Margarita on 20.12.26.
//

import Foundation
import Combine

@MainActor
final class HomeViewModel {
    private let musicRepository: MusicRepositoryProtocol
    let playerService: AudioPlayerServiceProtocol
    
    @Published private(set) var playlists: [Playlist] = []
    @Published private(set) var tracks: [Track] = []
    @Published private(set) var recentTracks: [Track] = []
    @Published private(set) var downloadingTrackIds: Set<String> = []
    @Published private(set) var isLoading: Bool = false
    
    init(musicRepository: MusicRepositoryProtocol, playerService: AudioPlayerServiceProtocol) {
        self.musicRepository = musicRepository
        self.playerService = playerService
    }
    
    func loadData() {
        isLoading = true
        Task {
            do {
                async let fetchedPlaylists = musicRepository.fetchPlaylists()
                async let fetchedTracks = musicRepository.fetchTracks()
                
                self.playlists = try await fetchedPlaylists
                self.tracks = try await fetchedTracks
                self.recentTracks = musicRepository.getListeningHistory()
            } catch {
                print("Ошибка загрузки данных на Главной: \(error.localizedDescription)")
            }
            self.isLoading = false
        }
    }
    
    func playTrack(_ track: Track) {
        playerService.play(track: track, in: tracks)
        recentTracks = musicRepository.getListeningHistory()
    }
    
    func toggleFavorite(for track: Track) {
        Task {
            do {
                let newState = try await musicRepository.toggleFavorite(track: track)
                if let index = tracks.firstIndex(where: { $0.id == track.id }) {
                    tracks[index].isFavorite = newState
                }
                if playerService.currentTrack?.id == track.id {
                    playerService.updateCurrentTrackFavoriteState(isFavorite: newState)
                }
            } catch {
                print("Ошибка лайка: \(error.localizedDescription)")
            }
        }
    }
    
    func toggleDownload(for track: Track) {
        if track.isDownloaded {
            try? musicRepository.deleteDownloadedTrack(track)
            if let index = tracks.firstIndex(where: { $0.id == track.id }) {
                tracks[index].isDownloaded = false
                tracks[index].localFileName = nil
            }
        } else {
            downloadingTrackIds.insert(track.id)
            Task {
                do {
                    let localURL = try await musicRepository.downloadTrack(track)
                    if let index = tracks.firstIndex(where: { $0.id == track.id }) {
                        tracks[index].isDownloaded = true
                        tracks[index].localFileName = localURL.lastPathComponent
                    }
                } catch {
                    print("Ошибка скачивания: \(error.localizedDescription)")
                }
                downloadingTrackIds.remove(track.id)
            }
        }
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
