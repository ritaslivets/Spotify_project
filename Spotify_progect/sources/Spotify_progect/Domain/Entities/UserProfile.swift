//
//  UserProfile.swift
//  Spotify_progect
//
//  Created by Slivets Margarita on 27.11.26.
//

import Foundation

struct UserProfile: Hashable, Identifiable {
    let id: String
    let email: String
    let displayName: String
    let subscriptionType: String
    let createdAt: Date
}
