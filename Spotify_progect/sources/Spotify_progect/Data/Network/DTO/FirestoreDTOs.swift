//
//  FirestoreDTOs.swift
//  Spotify_progect
//
//  Created by Slivets Margarita on 11.12.26.
//
import Foundation
import FirebaseFirestore

struct TrackDTO: Codable {
    let id: String
    let title: String
    let artistId: String
    let artistName: String
    let albumTitle: String
    let genre: String
    let duration: Double
    let audioUrl: String
    let coverUrl: String
    let playsCount: Int
    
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
            playsCount: playsCount
        )
    }
}

struct PlaylistDTO: Codable {
    let id: String
    let title: String
    let description: String
    let coverUrl: String
    let ownerId: String
    let trackIds: [String]
    
    func toDomain() -> Playlist {
        Playlist(
            id: id,
            title: title,
            description: description,
            coverUrl: coverUrl,
            ownerId: ownerId,
            trackIds: trackIds
        )
    }
}

struct ArtistDTO: Codable {
    let id: String
    let name: String
    let imageUrl: String
    let genre: String
    
    func toDomain() -> Artist {
        Artist(
            id: id,
            name: name,
            imageUrl: imageUrl,
            genre: genre
        )
    }
}
