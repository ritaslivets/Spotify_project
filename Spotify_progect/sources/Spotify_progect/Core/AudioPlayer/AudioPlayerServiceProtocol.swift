//
//  AudioPlayerServiceProtocol.swift
//  Spotify_progect
//
//  Created by Slivets Margarita on 20.12.26.
//

import Foundation
import Combine

@MainActor
protocol AudioPlayerServiceProtocol: AnyObject {
    var currentTrack: Track? { get }
    var isPlaying: Bool { get }
    var currentTime: TimeInterval { get }
    var duration: TimeInterval { get }
    var isShuffleEnabled: Bool { get }
    var repeatMode: RepeatMode { get }
    
    var currentTrackPublisher: Published<Track?>.Publisher { get }
    var isPlayingPublisher: Published<Bool>.Publisher { get }
    var currentTimePublisher: Published<TimeInterval>.Publisher { get }
    var durationPublisher: Published<TimeInterval>.Publisher { get }
    var isShuffleEnabledPublisher: Published<Bool>.Publisher { get }
    var repeatModePublisher: Published<RepeatMode>.Publisher { get }
    
    func play(track: Track, in queue: [Track])
    func togglePlayPause()
    func resume()
    func pause()
    func playNext()
    func playPrevious()
    func seek(to time: TimeInterval)
    func toggleShuffle()
    func cycleRepeatMode()
    func updateCurrentTrackFavoriteState(isFavorite: Bool)
}
