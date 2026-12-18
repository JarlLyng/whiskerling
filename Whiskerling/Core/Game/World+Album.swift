import SwiftUI

/// The album (#63): a picture of the room on each of the cat's big days, taken by the app, and
/// with Pro the child's own pictures. Nothing asks the child to come back: a big day that happens
/// while the app is closed gets its picture on the next visit, like the party.
extension World {
    /// The most of the child's own pictures the album holds. The big days don't count, and
    /// nothing is thrown away by itself: when it is full, the child chooses what goes.
    static let ownPictureLimit = 100
    /// How long the living room has to be in view, with the light on, before a big day's picture
    /// is taken, so the party is up and the cat has turned round.
    static let momentDelay: CGFloat = 3

    var album: [AlbumEntry] { save?.album ?? [] }
    var ownPictures: Int { album.lazy.filter(\.isOwn).count }
    var albumFull: Bool { ownPictures >= World.ownPictureLimit }

    /// A big day: its picture is taken once the living room is in view with the light on.
    func noteMoment(_ kind: AlbumKind, name: String, age: Int? = nil, friend: String? = nil) {
        guard save != nil else { return }
        save!.albumDue = (save!.albumDue ?? []) + [AlbumEntry(kind: kind, name: name, age: age, friend: friend)]
        albumWait = World.momentDelay
    }

    /// A cat from before the album gets one, with a first picture on this visit, since days that
    /// have passed can't be drawn.
    func beginAlbumIfNeeded() {
        guard save != nil, save!.album == nil else { return }
        save!.album = []
        noteMoment(.began, name: save!.name)
    }

    func updateAlbum(_ dt: CGFloat) {
        guard let due = save?.albumDue?.first else { return }
        guard W > 1, mode == .normal, room == .living, save!.lightsOff == false, roomFade <= 0 else {
            albumWait = World.momentDelay
            return
        }
        albumWait -= dt
        guard albumWait <= 0 else { return }
        albumWait = 1 // a second one the same day waits a moment
        save!.albumDue!.removeFirst()
        if save!.albumDue!.isEmpty { save!.albumDue = nil }
        var entry = due
        entry.date = Date()
        _ = keep(entry)
        persist()
        hudDue = true
    }

    /// The child's own picture of the room as it is (Pro, checked by the caller). Nil when the
    /// album is full or the picture couldn't be kept.
    func takeOwnPicture() -> (entry: AlbumEntry, image: UIImage)? {
        guard let s = save, !albumFull else { return nil }
        let names = s.companion.map { L10n.twoNames(s.name, $0.name) } ?? s.name
        let entry = AlbumEntry(kind: .own, name: names)
        guard let image = keep(entry) else { return nil }
        persist()
        hudDue = true
        return (entry, image)
    }

    /// Throws away one of the child's own pictures. The big days stay.
    func throwAway(_ id: String) {
        guard let i = save?.album?.firstIndex(where: { $0.id == id }), save!.album![i].isOwn else { return }
        save!.album!.remove(at: i)
        AlbumStore.remove(id, in: albumFolder)
        AlbumThumbnails.forget(id)
        persist()
        hudDue = true
    }

    /// Draws the room into a file and adds it to the album.
    private func keep(_ entry: AlbumEntry) -> UIImage? {
        guard let image = still(), AlbumStore.write(image, id: entry.id, in: albumFolder) else { return nil }
        save!.album = (save!.album ?? []) + [entry]
        return image
    }

    /// The room as it is now, as a picture: what the child sees, without a speech bubble.
    func still(width: CGFloat = 1200) -> UIImage? {
        guard W > 1, H > 1 else { return nil }
        let view = Canvas { ctx, _ in self.drawStill(ctx) }.frame(width: W, height: H)
        let renderer = ImageRenderer(content: view)
        renderer.scale = width / W
        renderer.isOpaque = true
        return renderer.uiImage
    }

    private func drawStill(_ ctx: GraphicsContext) {
        stillDrawing = true
        draw(Pen(ctx))
        stillDrawing = false
    }
}
