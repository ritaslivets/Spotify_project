//
//  UIViewController+PlaylistAlert.swift
//  Spotify_progect
//
//  Created by Slivets Margarita on 20.12.26.
//

import UIKit

extension UIViewController {
    func showAddToPlaylistAlert(
        track: Track,
        playlists: [Playlist],
        onSelectPlaylist: @escaping (Playlist) -> Void
    ) {
        let alert = UIAlertController(
            title: "Добавить в плейлист",
            message: "Выберите плейлист для «\(track.title)»",
            preferredStyle: .actionSheet
        )
        
        if playlists.isEmpty {
            alert.message = "У вас пока нет плейлистов. Создайте плейлист во вкладке «Медиатека»."
        } else {
            for playlist in playlists {
                let alreadyAdded = playlist.trackIds.contains(track.id)
                let title = alreadyAdded ? "\(playlist.title) (уже добавлен)" : playlist.title
                
                let action = UIAlertAction(title: title, style: .default) { _ in
                    onSelectPlaylist(playlist)
                }
                action.isEnabled = !alreadyAdded
                alert.addAction(action)
            }
        }
        
        alert.addAction(UIAlertAction(title: AppStrings.Common.cancel, style: .cancel))
        present(alert, animated: true)
    }
    
    func showToast(message: String) {
        let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        present(alert, animated: true)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            alert.dismiss(animated: true)
        }
    }
}
