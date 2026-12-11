//
//  Artiss.swift
//  Spotify_progect
//
//  Created by Slivets Margarita on 27.11.26.
//

import Foundation

struct Artist: Hashable, Identifiable {
    let id: String
    let name: String
    let imageUrl: String
    let genre: String
}
