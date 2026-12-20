import Foundation
import Combine

@MainActor
final class SearchViewModel {
    private let musicRepository: TrackCatalogRepositoryProtocol
    & FavoritesRepositoryProtocol
    & PlaylistManagementRepositoryProtocol
    let playerService: AudioPlayerServiceProtocol
    
    let genres = AppStrings.Search.genres
    
    @Published private(set) var allTracks: [Track] = []
    @Published private(set) var filteredTracks: [Track] = []
    @Published var selectedGenre: String = AppStrings.Search.allGenres {
        didSet { applyFilters() }
    }
    @Published var searchQuery: String = "" {
        didSet { applyFilters() }
    }
    @Published private(set) var playlists: [Playlist] = []
    
    init(
        musicRepository: TrackCatalogRepositoryProtocol
        & FavoritesRepositoryProtocol
        & PlaylistManagementRepositoryProtocol,
        playerService: AudioPlayerServiceProtocol
    ) {
        self.musicRepository = musicRepository
        self.playerService = playerService
    }
    
    func loadTracks() {
        Task {
            do {
                let tracks = try await musicRepository.fetchTracks()
                self.playlists = (try? await musicRepository.fetchPlaylists()) ?? []
                self.allTracks = tracks.sorted { $0.playsCount > $1.playsCount }
                applyFilters()
            } catch {
                print("\(AppStrings.Common.errorTitle): \(error.localizedDescription)")
            }
        }
    }
    
    func playTrack(_ track: Track) {
        playerService.play(track: track, in: filteredTracks)
    }
    
    func toggleFavorite(for track: Track) {
        Task {
            if let newState = try? await musicRepository.toggleFavorite(track: track) {
                if let idx = allTracks.firstIndex(where: { $0.id == track.id }) {
                    allTracks[idx].isFavorite = newState
                }
                applyFilters()
                if playerService.currentTrack?.id == track.id {
                    playerService.updateCurrentTrackFavoriteState(isFavorite: newState)
                }
            }
        }
    }
    
    private func applyFilters() {
        var result = allTracks
        
        if selectedGenre != AppStrings.Search.allGenres {
            result = result.filter { $0.genre.lowercased() == selectedGenre.lowercased() }
        }
        
        let query = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if !query.isEmpty {
            result = result.filter {
                $0.title.lowercased().contains(query) ||
                $0.artistName.lowercased().contains(query) ||
                $0.genre.lowercased().contains(query)
            }
        }
        
        filteredTracks = result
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
