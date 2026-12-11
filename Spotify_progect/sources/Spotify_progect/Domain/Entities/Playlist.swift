//
//  Playlist.swift
//  Spotify_progect
//
//  Created by Slivets Margarita on 27.11.26.
//
import Foundation

struct Playlist: Hashable, Identifiable {
    let id: String
    let title: String
    let description: String
    let coverUrl: String
    let ownerId: String
    let trackIds: [String]
}
