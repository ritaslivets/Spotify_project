//
//  SwiftDataEntities.swift
//  Spotify_progect
//
//  Created by Slivets Margarita on 11.12.26.
//

import Foundation
import SwiftData

@Model
final class CachedTrackEntity {
    @Attribute(.unique) var id: String
    var title: String
    var artistId: String
    var artistName: String
    var albumTitle: String
    var genre: String
    var duration: Double
    var audioUrl: String
    var coverUrl: String
    var playsCount: Int
    var isFavorite: Bool
    var localFileName: String?
    var lastPlayedAt: Date?
    
    init(from track: Track) {
        self.id = track.id
        self.title = track.title
        self.artistId = track.artistId
        self.artistName = track.artistName
        self.albumTitle = track.albumTitle
        self.genre = track.genre
        self.duration = track.duration
        self.audioUrl = track.audioUrl
        self.coverUrl = track.coverUrl
        self.playsCount = track.playsCount
        self.isFavorite = track.isFavorite
        self.localFileName = track.localFileName
    }
    
    func toDomain() -> Track {
        Track(
            id: id,
            title: title,
            artistId: artistId,
            artistName: artistName,
            albumTitle: albumTitle,
            genre: genre,
            duration: duration,
            audioUrl: audioUrl,
            coverUrl: coverUrl,
            playsCount: playsCount,
            isFavorite: isFavorite,
            isDownloaded: localFileName != nil,
            localFileName: localFileName
        )
    }
}

@Model
final class CachedPlaylistEntity {
    @Attribute(.unique) var id: String
    var title: String
    var playlistDescription: String
    var coverUrl: String
    var ownerId: String
    var trackIds: [String]
    
    init(from playlist: Playlist) {
        self.id = playlist.id
        self.title = playlist.title
        self.playlistDescription = playlist.description
        self.coverUrl = playlist.coverUrl
        self.ownerId = playlist.ownerId
        self.trackIds = playlist.trackIds
    }
    
    func toDomain() -> Playlist {
        Playlist(
            id: id,
            title: title,
            description: playlistDescription,
            coverUrl: coverUrl,
            ownerId: ownerId,
            trackIds: trackIds
        )
    }
}
