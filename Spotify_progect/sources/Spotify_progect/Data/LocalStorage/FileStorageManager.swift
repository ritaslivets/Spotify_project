import Foundation

final class FileStorageManager {
    private let fileManager = FileManager.default
    
    private var offlineDirectoryURL: URL {
        let documents = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let folder = documents.appendingPathComponent(AppKeys.Storage.offlineFolderName, isDirectory: true)
        if !fileManager.fileExists(atPath: folder.path) {
            try? fileManager.createDirectory(at: folder, withIntermediateDirectories: true)
        }
        return folder
    }
    
    func downloadAudio(from remoteURLString: String, trackId: String) async throws -> (fileName: String, localURL: URL) {
        guard let url = URL(string: remoteURLString) else {
            throw URLError(.badURL)
        }
        
        let (tempURL, _) = try await URLSession.shared.download(from: url)
        let fileName = "\(trackId).\(AppKeys.Storage.audioFileExtension)"
        let destinationURL = offlineDirectoryURL.appendingPathComponent(fileName)
        
        if fileManager.fileExists(atPath: destinationURL.path) {
            try fileManager.removeItem(at: destinationURL)
        }
        try fileManager.moveItem(at: tempURL, to: destinationURL)
        
        return (fileName, destinationURL)
    }
    
    func localFileURL(for fileName: String) -> URL? {
        let url = offlineDirectoryURL.appendingPathComponent(fileName)
        return fileManager.fileExists(atPath: url.path) ? url : nil
    }
    
    func deleteAudio(fileName: String) throws {
        let url = offlineDirectoryURL.appendingPathComponent(fileName)
        if fileManager.fileExists(atPath: url.path) {
            try fileManager.removeItem(at: url)
        }
    }
}
