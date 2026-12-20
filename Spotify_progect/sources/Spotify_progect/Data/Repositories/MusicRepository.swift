//
//  MusicRepository.swift
//  Spotify_progect
//
//  Created by Slivets Margarita on 11.12.26.
//

import Foundation

@MainActor
final class MusicRepository: MusicRepositoryProtocol {
    private let firestoreService: FirestoreService
    private let authService: FirebaseAuthService
    private let swiftDataManager: SwiftDataManager
    private let fileStorageManager: FileStorageManager
    
    init(
        firestoreService: FirestoreService,
        authService: FirebaseAuthService,
        swiftDataManager: SwiftDataManager,
        fileStorageManager: FileStorageManager
    ) {
        self.firestoreService = firestoreService
        self.authService = authService
        self.swiftDataManager = swiftDataManager
        self.fileStorageManager = fileStorageManager
    }
    
    // MARK: - Content Fetching
    func fetchTracks() async throws -> [Track] {
        let cachedTracks = swiftDataManager.fetchCachedTracks()
        let cachedMap = Dictionary(uniqueKeysWithValues: cachedTracks.map { ($0.id, $0) })
        
        do {
            var remoteTracks = try await firestoreService.fetchTracks()
            let favoriteIds = (try? await fetchFavoriteTrackIds()) ?? []
            
            for index in remoteTracks.indices {
                let id = remoteTracks[index].id
                remoteTracks[index].isFavorite = favoriteIds.contains(id)
                if let localFile = cachedMap[id]?.localFileName,
                   fileStorageManager.localFileURL(for: localFile) != nil {
                    remoteTracks[index].localFileName = localFile
                    remoteTracks[index].isDownloaded = true
                }
            }
            
            swiftDataManager.saveTracks(remoteTracks)
            return remoteTracks
        } catch {
            // Если нет интернета — возвращаем локальный кэш из SwiftData
            if !cachedTracks.isEmpty {
                return cachedTracks
            }
            throw error
        }
    }
    
    func fetchPlaylists() async throws -> [Playlist] {
        do {
            let playlists = try await firestoreService.fetchPlaylists(for: authService.currentUserId)
            swiftDataManager.savePlaylists(playlists)
            return playlists
        } catch {
            let cached = swiftDataManager.fetchCachedPlaylists()
            if !cached.isEmpty {
                return cached
            }
            throw error
        }
    }
    
    func fetchArtists() async throws -> [Artist] {
        try await firestoreService.fetchArtists()
    }
    
    func searchTracks(query: String) async throws -> [Track] {
        let allTracks = try await fetchTracks()
        let lowercased = query.lowercased()
        return allTracks.filter {
            $0.title.lowercased().contains(lowercased) ||
            $0.artistName.lowercased().contains(lowercased) ||
            $0.genre.lowercased().contains(lowercased)
        }
    }
    
    // MARK: - Favorites
    func fetchFavoriteTrackIds() async throws -> Set<String> {
        guard let userId = authService.currentUserId else { return [] }
        return try await firestoreService.fetchFavoriteTrackIds(userId: userId)
    }
    
    func toggleFavorite(track: Track) async throws -> Bool {
        guard let userId = authService.currentUserId else {
            throw AuthServiceError.userNotFound
        }
        let newState = !track.isFavorite
        try await firestoreService.setFavorite(userId: userId, trackId: track.id, isFavorite: newState)
        swiftDataManager.updateFavorite(trackId: track.id, isFavorite: newState)
        return newState
    }
    
    // MARK: - User Playlists
    func createPlaylist(title: String, description: String) async throws -> Playlist {
        guard let userId = authService.currentUserId else {
            throw AuthServiceError.userNotFound
        }
        let playlist = try await firestoreService.createPlaylist(
            title: title,
            description: description,
            ownerId: userId
        )
        swiftDataManager.savePlaylists([playlist])
        return playlist
    }
    
    func addTrack(_ trackId: String, toPlaylist playlistId: String) async throws {
        try await firestoreService.addTrack(trackId, toPlaylist: playlistId)
    }
    
    // MARK: - Offline & History
    func downloadTrack(_ track: Track) async throws -> URL {
        let result = try await fileStorageManager.downloadAudio(from: track.audioUrl, trackId: track.id)
        swiftDataManager.updateLocalFileName(trackId: track.id, fileName: result.fileName)
        return result.localURL
    }
    
    func deleteDownloadedTrack(_ track: Track) throws {
        if let fileName = track.localFileName {
            try fileStorageManager.deleteAudio(fileName: fileName)
        }
        swiftDataManager.updateLocalFileName(trackId: track.id, fileName: nil)
    }
    
    func getDownloadedTracks() -> [Track] {
        swiftDataManager.getDownloadedTracks()
    }
    
    func recordTrackPlay(_ track: Track) {
        swiftDataManager.recordPlay(track: track)
    }
    
    func getListeningHistory() -> [Track] {
        swiftDataManager.getListeningHistory()
    }
}
