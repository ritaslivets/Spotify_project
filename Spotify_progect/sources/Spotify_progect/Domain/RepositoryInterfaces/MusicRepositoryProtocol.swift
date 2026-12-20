import Foundation

protocol TrackCatalogRepositoryProtocol {
    func fetchTracks() async throws -> [Track]
    func fetchPlaylists() async throws -> [Playlist]
    func fetchArtists() async throws -> [Artist]
    func searchTracks(query: String) async throws -> [Track]
}

protocol FavoritesRepositoryProtocol {
    func fetchFavoriteTrackIds() async throws -> Set<String>
    func toggleFavorite(track: Track) async throws -> Bool
}

protocol PlaylistManagementRepositoryProtocol {
    func createPlaylist(title: String, description: String) async throws -> Playlist
    func addTrack(_ trackId: String, toPlaylist playlistId: String) async throws
}

protocol OfflineAndHistoryRepositoryProtocol {
    func downloadTrack(_ track: Track) async throws -> URL
    func deleteDownloadedTrack(_ track: Track) throws
    func getDownloadedTracks() -> [Track]
    func recordTrackPlay(_ track: Track)
    func getListeningHistory() -> [Track]
}

// Объединяющий протокол для обратной совместимости
typealias MusicRepositoryProtocol = TrackCatalogRepositoryProtocol
& FavoritesRepositoryProtocol
& PlaylistManagementRepositoryProtocol
& OfflineAndHistoryRepositoryProtocol
