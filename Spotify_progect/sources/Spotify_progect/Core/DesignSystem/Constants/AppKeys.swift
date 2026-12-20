//
//  AppKeys.swift
//  Spotify_progect
//
//  Created by Slivets Margarita on 20.12.26.
//

import Foundation

enum AppKeys {
    enum UserDefaults {
        static let audioQuality = "user_audio_quality"
        static let isDarkTheme = "user_is_dark_theme"
    }
    
    enum FirestoreCollections {
        static let users = "users"
        static let tracks = "tracks"
        static let playlists = "playlists"
        static let artists = "artists"
        static let favorites = "favorites"
    }
    
    enum FirestoreFields {
        static let id = "id"
        static let email = "email"
        static let displayName = "displayName"
        static let subscriptionType = "subscriptionType"
        static let createdAt = "createdAt"
        static let userId = "userId"
        static let trackId = "trackId"
        static let trackIds = "trackIds"
        static let addedAt = "addedAt"
    }
    
    enum Storage {
        static let offlineFolderName = "OfflineTracks"
        static let audioFileExtension = "mp3"
    }
}
