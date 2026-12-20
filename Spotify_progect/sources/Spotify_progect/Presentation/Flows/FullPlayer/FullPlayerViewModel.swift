import Foundation
import Combine

@MainActor
final class FullPlayerViewModel {
    
    let playerService: AudioPlayerServiceProtocol
    private let favoritesRepository: FavoritesRepositoryProtocol
    
    init(playerService: AudioPlayerServiceProtocol, musicRepository: FavoritesRepositoryProtocol) {
        self.playerService = playerService
        self.favoritesRepository = musicRepository
    }
    
    func toggleFavorite() {
        guard let currentTrack = playerService.currentTrack else { return }
        Task {
            do {
                let newFavoriteState = try await favoritesRepository.toggleFavorite(track: currentTrack)
                playerService.updateCurrentTrackFavoriteState(isFavorite: newFavoriteState)
            } catch {
                print("\(AppStrings.Common.errorTitle): \(error.localizedDescription)")
            }
        }
    }
}
