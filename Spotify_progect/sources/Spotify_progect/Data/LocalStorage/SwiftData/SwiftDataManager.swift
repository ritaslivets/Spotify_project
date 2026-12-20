//
//  SwiftDataManager.swift
//  Spotify_progect
//
//  Created by Slivets Margarita on 11.12.26.
//

import Foundation
import SwiftData

@MainActor
final class SwiftDataManager {
    private let container: ModelContainer
    private var context: ModelContext { container.mainContext }
    
    init() {
        do {
            let schema = Schema([
                CachedTrackEntity.self,
                CachedPlaylistEntity.self
            ])
            let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
            self.container = try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Не удалось инициализировать SwiftData ModelContainer: \(error)")
        }
    }
    
    // MARK: - Tracks Cache
    func saveTracks(_ tracks: [Track]) {
        for track in tracks {
            if let existing = fetchTrackEntity(id: track.id) {
                existing.title = track.title
                existing.artistName = track.artistName
                existing.albumTitle = track.albumTitle
                existing.genre = track.genre
                existing.duration = track.duration
                existing.audioUrl = track.audioUrl
                existing.coverUrl = track.coverUrl
                existing.playsCount = track.playsCount
                existing.isFavorite = track.isFavorite
                if let localName = track.localFileName {
                    existing.localFileName = localName
                }
            } else {
                let entity = CachedTrackEntity(from: track)
                context.insert(entity)
            }
        }
        try? context.save()
    }
    
    func fetchCachedTracks() -> [Track] {
        let descriptor = FetchDescriptor<CachedTrackEntity>(
            sortBy: [SortDescriptor(\.title)]
        )
        let entities = (try? context.fetch(descriptor)) ?? []
        return entities.map { $0.toDomain() }
    }
    
    func updateFavorite(trackId: String, isFavorite: Bool) {
        if let entity = fetchTrackEntity(id: trackId) {
            entity.isFavorite = isFavorite
            try? context.save()
        }
    }
    
    func updateLocalFileName(trackId: String, fileName: String?) {
        if let entity = fetchTrackEntity(id: trackId) {
            entity.localFileName = fileName
            try? context.save()
        }
    }
    
    func getDownloadedTracks() -> [Track] {
        let descriptor = FetchDescriptor<CachedTrackEntity>(
            predicate: #Predicate { $0.localFileName != nil },
            sortBy: [SortDescriptor(\.title)]
        )
        let entities = (try? context.fetch(descriptor)) ?? []
        return entities.map { $0.toDomain() }
    }
    
    // MARK: - Listening History
    func recordPlay(track: Track) {
        if let entity = fetchTrackEntity(id: track.id) {
            entity.lastPlayedAt = Date()
        } else {
            let entity = CachedTrackEntity(from: track)
            entity.lastPlayedAt = Date()
            context.insert(entity)
        }
        try? context.save()
    }
    
    func getListeningHistory() -> [Track] {
        let descriptor = FetchDescriptor<CachedTrackEntity>(
            predicate: #Predicate { $0.lastPlayedAt != nil },
            sortBy: [SortDescriptor(\.lastPlayedAt, order: .reverse)]
        )
        let entities = (try? context.fetch(descriptor)) ?? []
        return entities.map { $0.toDomain() }
    }
    
    // MARK: - Playlists Cache
    func savePlaylists(_ playlists: [Playlist]) {
        for playlist in playlists {
            if let existing = fetchPlaylistEntity(id: playlist.id) {
                existing.title = playlist.title
                existing.playlistDescription = playlist.description
                existing.coverUrl = playlist.coverUrl
                existing.ownerId = playlist.ownerId
                existing.trackIds = playlist.trackIds
            } else {
                context.insert(CachedPlaylistEntity(from: playlist))
            }
        }
        try? context.save()
    }
    
    func fetchCachedPlaylists() -> [Playlist] {
        let descriptor = FetchDescriptor<CachedPlaylistEntity>()
        let entities = (try? context.fetch(descriptor)) ?? []
        return entities.map { $0.toDomain() }
    }
    
    // MARK: - Private Helpers
    private func fetchTrackEntity(id: String) -> CachedTrackEntity? {
        let descriptor = FetchDescriptor<CachedTrackEntity>(
            predicate: #Predicate { $0.id == id }
        )
        return try? context.fetch(descriptor).first
    }
    
    private func fetchPlaylistEntity(id: String) -> CachedPlaylistEntity? {
        let descriptor = FetchDescriptor<CachedPlaylistEntity>(
            predicate: #Predicate { $0.id == id }
        )
        return try? context.fetch(descriptor).first
    }
}
