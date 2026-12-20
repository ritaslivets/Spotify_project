//
//  AudioPlayerService.swift
//  Spotify_progect
//
//  Created by Slivets Margarita on 14.12.26.
//

import Foundation
import AVFoundation
import MediaPlayer
import Combine

enum RepeatMode {
    case off
    case all
    case one
}

@MainActor
final class AudioPlayerService: ObservableObject {
    
    // MARK: - Published State (для подписки из UI)
    @Published private(set) var currentTrack: Track?
    @Published private(set) var isPlaying: Bool = false
    @Published private(set) var currentTime: TimeInterval = 0
    @Published private(set) var duration: TimeInterval = 0
    @Published private(set) var isShuffleEnabled: Bool = false
    @Published private(set) var repeatMode: RepeatMode = .off
    
    // MARK: - Private Properties
    private var player: AVPlayer?
    private var timeObserverToken: Any?
    private var itemEndObserver: NSObjectProtocol?
    
    private var originalQueue: [Track] = []
    private var activeQueue: [Track] = []
    private var currentIndex: Int = 0
    
    private let fileStorageManager: FileStorageManager
    private let musicRepository: MusicRepositoryProtocol
    private let nowPlayingManager = NowPlayingInfoManager()
    
    // MARK: - Init
    init(fileStorageManager: FileStorageManager, musicRepository: MusicRepositoryProtocol) {
        self.fileStorageManager = fileStorageManager
        self.musicRepository = musicRepository
        setupAudioSession()
        setupRemoteCommandCenter()
    }
    
    deinit {
        if let token = timeObserverToken {
            player?.removeTimeObserver(token)
        }
        if let observer = itemEndObserver {
            NotificationCenter.default.removeObserver(observer)
        }
    }
    
    // MARK: - Audio Session & Lock Screen Controls
    private func setupAudioSession() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default)
            try session.setActive(true)
        } catch {
            print("Ошибка настройки AVAudioSession: \(error.localizedDescription)")
        }
    }
    
    private func setupRemoteCommandCenter() {
        let commandCenter = MPRemoteCommandCenter.shared()
        
        commandCenter.playCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.resume() }
            return .success
        }
        
        commandCenter.pauseCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.pause() }
            return .success
        }
        
        commandCenter.nextTrackCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.playNext() }
            return .success
        }
        
        commandCenter.previousTrackCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.playPrevious() }
            return .success
        }
        
        commandCenter.changePlaybackPositionCommand.addTarget { [weak self] event in
            guard let positionEvent = event as? MPChangePlaybackPositionCommandEvent else {
                return .commandFailed
            }
            Task { @MainActor in self?.seek(to: positionEvent.positionTime) }
            return .success
        }
    }
    
    // MARK: - Playback Controls
    func play(track: Track, in queue: [Track] = []) {
        let tracksToPlay = queue.isEmpty ? [track] : queue
        self.originalQueue = tracksToPlay
        self.activeQueue = isShuffleEnabled ? tracksToPlay.shuffled() : tracksToPlay
        
        if let index = activeQueue.firstIndex(where: { $0.id == track.id }) {
            self.currentIndex = index
        } else {
            self.activeQueue.insert(track, at: 0)
            self.currentIndex = 0
        }
        
        startPlayback(for: track)
    }
    
    func togglePlayPause() {
        isPlaying ? pause() : resume()
    }
    
    func resume() {
        guard let player, currentTrack != nil else { return }
        player.play()
        isPlaying = true
        updateLockScreen()
    }
    
    func pause() {
        player?.pause()
        isPlaying = false
        updateLockScreen()
    }
    
    func playNext() {
        guard !activeQueue.isEmpty else { return }
        
        if repeatMode == .one, let currentTrack {
            seek(to: 0)
            resume()
            return
        }
        
        let nextIndex = currentIndex + 1
        if nextIndex < activeQueue.count {
            currentIndex = nextIndex
            startPlayback(for: activeQueue[currentIndex])
        } else if repeatMode == .all {
            currentIndex = 0
            startPlayback(for: activeQueue[currentIndex])
        } else {
            pause()
            seek(to: 0)
        }
    }
    
    func playPrevious() {
        guard !activeQueue.isEmpty else { return }
        
        // Если трек играет дольше 3 секунд, кнопка "Назад" перематывает его в начало
        if currentTime > AppLayout.Timing.previousTrackRestartThreshold {
            seek(to: 0)
            return
        }
        
        let prevIndex = currentIndex - 1
        if prevIndex >= 0 {
            currentIndex = prevIndex
            startPlayback(for: activeQueue[currentIndex])
        } else if repeatMode == .all {
            currentIndex = activeQueue.count - 1
            startPlayback(for: activeQueue[currentIndex])
        } else {
            seek(to: 0)
        }
    }
    
    func seek(to time: TimeInterval) {
        let cmTime = CMTime(seconds: time, preferredTimescale: 600)
        player?.seek(to: cmTime) { [weak self] _ in
            Task { @MainActor in
                self?.currentTime = time
                self?.updateLockScreen()
            }
        }
    }
    
    func toggleShuffle() {
        isShuffleEnabled.toggle()
        guard let currentTrack else { return }
        
        if isShuffleEnabled {
            var shuffled = originalQueue.filter { $0.id != currentTrack.id }.shuffled()
            shuffled.insert(currentTrack, at: 0)
            activeQueue = shuffled
            currentIndex = 0
        } else {
            activeQueue = originalQueue
            currentIndex = activeQueue.firstIndex(where: { $0.id == currentTrack.id }) ?? 0
        }
    }
    
    func cycleRepeatMode() {
        switch repeatMode {
        case .off: repeatMode = .all
        case .all: repeatMode = .one
        case .one: repeatMode = .off
        }
    }
    
    func updateCurrentTrackFavoriteState(isFavorite: Bool) {
        guard var track = currentTrack else { return }
        track.isFavorite = isFavorite
        currentTrack = track
        
        if let idx = activeQueue.firstIndex(where: { $0.id == track.id }) {
            activeQueue[idx].isFavorite = isFavorite
        }
        if let idx = originalQueue.firstIndex(where: { $0.id == track.id }) {
            originalQueue[idx].isFavorite = isFavorite
        }
    }
    
    // MARK: - Internal Playback Setup
    private func startPlayback(for track: Track) {
        cleanupObservers()
        
        let playbackURL: URL?
        if let localFileName = track.localFileName,
           let localURL = fileStorageManager.localFileURL(for: localFileName) {
            playbackURL = localURL
            print("▶️ Играем ЛОКАЛЬНО: \(localURL)")
        } else {
            playbackURL = URL(string: track.audioUrl)
            print("▶️ Играем ИЗ СЕТИ: \(track.audioUrl)")
        }
        
        guard let url = playbackURL else {
            print("❌ Ошибка: неверный URL аудиофайла для трека \(track.title)")
            return
        }
        
        let playerItem = AVPlayerItem(url: url)
        player = AVPlayer(playerItem: playerItem)
        player?.volume = 1.0 // Явно ставим максимальную громкость
        
        currentTrack = track
        currentTime = 0
        duration = track.duration
        isPlaying = true
        
        musicRepository.recordTrackPlay(track)
        
        player?.play()
        setupObservers(for: playerItem)
        updateLockScreen()
    }
    
    private func setupObservers(for item: AVPlayerItem) {
        // Обновление прогресса каждые 0.5 секунды
        let interval = CMTime(seconds: AppLayout.Timing.progressUpdateInterval, preferredTimescale: 600)
        timeObserverToken = player?.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] time in
            Task { @MainActor in
                guard let self else { return }
                self.currentTime = time.seconds
                if let itemDuration = self.player?.currentItem?.duration.seconds,
                   !itemDuration.isNaN && itemDuration > 0 {
                    self.duration = itemDuration
                }
            }
        }
        
        // Автопереход к следующему треку по окончании текущего
        itemEndObserver = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: item,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.playNext()
            }
        }
    }
    
    private func cleanupObservers() {
        if let token = timeObserverToken {
            player?.removeTimeObserver(token)
            timeObserverToken = nil
        }
        if let observer = itemEndObserver {
            NotificationCenter.default.removeObserver(observer)
            itemEndObserver = nil
        }
    }
    
    private func updateLockScreen() {
        guard let currentTrack else { return }
        nowPlayingManager.updateNowPlayingInfo(
            track: currentTrack,
            currentTime: currentTime,
            duration: duration,
            isPlaying: isPlaying
        )
    }
}

extension AudioPlayerService: AudioPlayerServiceProtocol {
    var currentTrackPublisher: Published<Track?>.Publisher { $currentTrack }
    var isPlayingPublisher: Published<Bool>.Publisher { $isPlaying }
    var currentTimePublisher: Published<TimeInterval>.Publisher { $currentTime }
    var durationPublisher: Published<TimeInterval>.Publisher { $duration }
    var isShuffleEnabledPublisher: Published<Bool>.Publisher { $isShuffleEnabled }
    var repeatModePublisher: Published<RepeatMode>.Publisher { $repeatMode }
}
