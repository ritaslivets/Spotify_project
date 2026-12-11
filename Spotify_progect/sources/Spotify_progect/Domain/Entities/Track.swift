//
//  Track.swift
//  Spotify_progect
//
//  Created by Slivets Margarita on 27.11.26.
//

import Foundation

struct Track: Hashable, Identifiable {
    let id: String
    let title: String
    let artistId: String
    let artistName: String
    let albumTitle: String
    let genre: String
    let duration: TimeInterval
    let audioUrl: String
    let coverUrl: String
    let playsCount: Int
    
    var isFavorite: Bool = false
    var isDownloaded: Bool = false
    var localFileName: String? = nil
}
