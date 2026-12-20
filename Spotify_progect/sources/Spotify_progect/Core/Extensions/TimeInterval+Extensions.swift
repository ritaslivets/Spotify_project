//
//  TimeInterval+Extensions.swift
//  Spotify_progect
//
//  Created by Slivets Margarita on 14.12.26.
//

import Foundation

extension TimeInterval {
    func formattedDuration() -> String {
        guard !self.isNaN && !self.isInfinite && self >= 0 else {
            return "00:00"
        }
        let totalSeconds = Int(self)
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
