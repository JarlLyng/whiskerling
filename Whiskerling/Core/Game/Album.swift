import UIKit

/// What a picture in the album (#63) shows: one of the cat's big days, kept by the app, or a
/// picture the child took (Pro).
enum AlbumKind: String, Codable {
    case arrived, young, grownUp, birthday, friend, began, own
}

/// One picture in the album. The picture itself is a file (see `AlbumStore`); the save keeps this.
struct AlbumEntry: Codable, Equatable, Identifiable {
    var id: String
    var kind: AlbumKind
    /// The cat the day was about, or for the child's own pictures the cats in it.
    var name: String
    var date: Date
    /// A birthday's age.
    var age: Int?
    /// For a second cat's arrival: the cat it came to live with.
    var friend: String?

    init(kind: AlbumKind, name: String, date: Date = Date(), age: Int? = nil, friend: String? = nil) {
        id = UUID().uuidString
        self.kind = kind
        self.name = name
        self.date = date
        self.age = age
        self.friend = friend
    }

    /// The child's own pictures can be thrown away; the big days stay.
    var isOwn: Bool { kind == .own }
}

/// The album's pictures, as JPEG files in Application Support on this iPad. Nothing is shared or
/// synced; like all app data they are in the iPad's own backup. The dates live in the save, so
/// no file dates are read.
enum AlbumStore {
    static var defaultFolder: URL {
        let base = (try? FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask,
                                                 appropriateFor: nil, create: true))
            ?? FileManager.default.temporaryDirectory
        return base.appendingPathComponent("Album", isDirectory: true)
    }

    static func url(_ id: String, in folder: URL) -> URL {
        folder.appendingPathComponent(id).appendingPathExtension("jpg")
    }

    @discardableResult
    static func write(_ image: UIImage, id: String, in folder: URL) -> Bool {
        guard let data = image.jpegData(compressionQuality: 0.82) else { return false }
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            try data.write(to: url(id, in: folder), options: .atomic)
            return true
        } catch {
            return false
        }
    }

    static func image(_ id: String, in folder: URL) -> UIImage? {
        UIImage(contentsOfFile: url(id, in: folder).path)
    }

    static func remove(_ id: String, in folder: URL) {
        try? FileManager.default.removeItem(at: url(id, in: folder))
    }

    static func removeAll(in folder: URL) {
        try? FileManager.default.removeItem(at: folder)
    }
}

/// Small copies of the pictures for the album's pages, made once and kept while the app runs.
@MainActor
enum AlbumThumbnails {
    private static let cache = NSCache<NSString, UIImage>()

    static func image(_ id: String, in folder: URL) -> UIImage? {
        if let hit = cache.object(forKey: id as NSString) { return hit }
        guard let full = AlbumStore.image(id, in: folder) else { return nil }
        let w: CGFloat = 520
        let small = full.preparingThumbnail(of: CGSize(width: w, height: w * full.size.height / max(full.size.width, 1))) ?? full
        cache.setObject(small, forKey: id as NSString)
        return small
    }

    static func forget(_ id: String) { cache.removeObject(forKey: id as NSString) }
    static func forgetAll() { cache.removeAllObjects() }
}
