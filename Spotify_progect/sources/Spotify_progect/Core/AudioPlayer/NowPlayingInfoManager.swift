//
//  NowPlayingInfoManager.swift
//  Spotify_progect
//
//  Created by Slivets Margarita on 14.12.26.
//
import Foundation
import MediaPlayer
import Kingfisher

final class NowPlayingInfoManager {
    
    func updateNowPlayingInfo(
        track: Track,
        currentTime: TimeInterval,
        duration: TimeInterval,
        isPlaying: Bool
    ) {
        var nowPlayingInfo: [String: Any] = [
            MPMediaItemPropertyTitle: track.title,
            MPMediaItemPropertyArtist: track.artistName,
            MPMediaItemPropertyAlbumTitle: track.albumTitle,
            MPNowPlayingInfoPropertyElapsedPlaybackTime: currentTime,
            MPMediaItemPropertyPlaybackDuration: duration > 0 ? duration : track.duration,
            MPNowPlayingInfoPropertyPlaybackRate: isPlaying ? 1.0 : 0.0
        ]
        
        MPNowPlayingInfoCenter.default().nowPlayingInfo = nowPlayingInfo
        
        // Асинхронно загружаем обложку для экрана блокировки
        if let url = URL(string: track.coverUrl) {
            KingfisherManager.shared.retrieveImage(with: url) { result in
                if case .success(let imageResult) = result {
                    let artwork = MPMediaItemArtwork(boundsSize: imageResult.image.size) { _ in
                        return imageResult.image
                    }
                    nowPlayingInfo[MPMediaItemPropertyArtwork] = artwork
                    MPNowPlayingInfoCenter.default().nowPlayingInfo = nowPlayingInfo
                }
            }
        }
    }
    
    func clearNowPlayingInfo() {
        MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
    }
}
