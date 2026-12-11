//
//  MusicRepositoryProtocol.swift
//  Spotify_progect
//
//  Created by Slivets Margarita on 27.11.26.
//

import Foundation

protocol MusicRepositoryProtocol {
    // Получение контента
    func fetchTracks() async throws -> [Track]
    func fetchPlaylists() async throws -> [Playlist]
    func fetchArtists() async throws -> [Artist]
    func searchTracks(query: String) async throws -> [Track]
    
    // Избранное (лайки)
    func fetchFavoriteTrackIds() async throws -> Set<String>
    func toggleFavorite(track: Track) async throws -> Bool
    
    // Плейлисты пользователя
    func createPlaylist(title: String, description: String) async throws -> Playlist
    func addTrack(_ trackId: String, toPlaylist playlistId: String) async throws
    
    // Офлайн-скачивание и история
    func downloadTrack(_ track: Track) async throws -> URL
    func deleteDownloadedTrack(_ track: Track) throws
    func getDownloadedTracks() -> [Track]
    func recordTrackPlay(_ track: Track)
    func getListeningHistory() -> [Track]
}
