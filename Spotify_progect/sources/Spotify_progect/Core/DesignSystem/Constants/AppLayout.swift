//
//  AppLayout.swift
//  Spotify_progect
//
//  Created by Slivets Margarita on 20.12.26.
//

import UIKit

enum AppLayout {
    enum Spacing {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 16
        static let xl: CGFloat = 24
        static let xxl: CGFloat = 28
        static let section: CGFloat = 32
    }
    
    enum Radius {
        static let coverSmall: CGFloat = 6
        static let card: CGFloat = 8
        static let miniPlayer: CGFloat = 10
        static let coverLarge: CGFloat = 12
        static let button: CGFloat = 25
        static let playButton: CGFloat = 34
    }
    
    enum Size {
        static let textFieldHeight: CGFloat = 50
        static let primaryButtonHeight: CGFloat = 50
        static let segmentedControlHeight: CGFloat = 34
        static let trackCellHeight: CGFloat = 68
        static let miniPlayerHeight: CGFloat = 58
        static let miniPlayerCover: CGFloat = 42
        static let trackCover: CGFloat = 52
        static let playlistCardWidth: CGFloat = 144
        static let playlistCardHeight: CGFloat = 196
        static let logoSize: CGFloat = 64
        static let avatarSize: CGFloat = 88
        static let iconButton: CGFloat = 28
        static let playerControlButton: CGFloat = 32
        static let playPauseLarge: CGFloat = 68
        static let subscriptionCardHeight: CGFloat = 74
        static let tableBottomInset: CGFloat = 80
    }
    
    enum FontSize {
        static let caption: CGFloat = 12
        static let footnote: CGFloat = 13
        static let body: CGFloat = 14
        static let subheadline: CGFloat = 15
        static let headline: CGFloat = 16
        static let title3: CGFloat = 18
        static let title2: CGFloat = 20
        static let title1: CGFloat = 22
        static let playerTitle: CGFloat = 24
        static let heroTitle: CGFloat = 28
    }
    
    enum Timing {
        static let progressUpdateInterval: Double = 0.5
        static let previousTrackRestartThreshold: TimeInterval = 3.0
        static let minPasswordLength: Int = 6
    }
}
