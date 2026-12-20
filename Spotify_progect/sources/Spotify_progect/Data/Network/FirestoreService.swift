import Foundation
import FirebaseFirestore

final class FirestoreService {
    private let db = Firestore.firestore()
    
    func fetchTracks() async throws -> [Track] {
        let snapshot = try await db.collection(AppKeys.FirestoreCollections.tracks).getDocuments()
        return snapshot.documents.compactMap { doc in
            try? doc.data(as: TrackDTO.self).toDomain()
        }
    }
    
    func fetchPlaylists(for userId: String?) async throws -> [Playlist] {
        let snapshot = try await db.collection(AppKeys.FirestoreCollections.playlists).getDocuments()
        let allPlaylists = snapshot.documents.compactMap { doc in
            try? doc.data(as: PlaylistDTO.self).toDomain()
        }
        return allPlaylists.filter { $0.ownerId == AppStrings.Common.systemOwnerId || $0.ownerId == userId }
    }
    
    func createPlaylist(title: String, description: String, ownerId: String) async throws -> Playlist {
        let docRef = db.collection(AppKeys.FirestoreCollections.playlists).document()
        let playlist = Playlist(
            id: docRef.documentID,
            title: title,
            description: description,
            coverUrl: "",
            ownerId: ownerId,
            trackIds: []
        )
        
        let dto = PlaylistDTO(
            id: playlist.id,
            title: playlist.title,
            description: playlist.description,
            coverUrl: playlist.coverUrl,
            ownerId: playlist.ownerId,
            trackIds: playlist.trackIds
        )
        
        try docRef.setData(from: dto)
        return playlist
    }
    
    func addTrack(_ trackId: String, toPlaylist playlistId: String) async throws {
        try await db.collection(AppKeys.FirestoreCollections.playlists).document(playlistId).updateData([
            AppKeys.FirestoreFields.trackIds: FieldValue.arrayUnion([trackId])
        ])
    }
    
    func fetchArtists() async throws -> [Artist] {
        let snapshot = try await db.collection(AppKeys.FirestoreCollections.artists).getDocuments()
        return snapshot.documents.compactMap { doc in
            try? doc.data(as: ArtistDTO.self).toDomain()
        }
    }
    
    func fetchFavoriteTrackIds(userId: String) async throws -> Set<String> {
        let snapshot = try await db.collection(AppKeys.FirestoreCollections.favorites)
            .whereField(AppKeys.FirestoreFields.userId, isEqualTo: userId)
            .getDocuments()
        
        let ids = snapshot.documents.compactMap { $0.data()[AppKeys.FirestoreFields.trackId] as? String }
        return Set(ids)
    }
    
    func setFavorite(userId: String, trackId: String, isFavorite: Bool) async throws {
        let docId = "\(userId)_\(trackId)"
        let docRef = db.collection(AppKeys.FirestoreCollections.favorites).document(docId)
        
        if isFavorite {
            try await docRef.setData([
                AppKeys.FirestoreFields.userId: userId,
                AppKeys.FirestoreFields.trackId: trackId,
                AppKeys.FirestoreFields.addedAt: Timestamp(date: Date())
            ])
        } else {
            try await docRef.delete()
        }
    }
}
