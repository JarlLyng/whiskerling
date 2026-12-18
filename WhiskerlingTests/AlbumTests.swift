import XCTest
@testable import Whiskerling

/// The album (#63): a picture on each big day, the child's own pictures with Pro, a limit that
/// never throws anything away by itself, and an old save that loads with an album of its own.
@MainActor
final class AlbumTests: XCTestCase {
    private let suite = "whiskerling.tests.album"
    private var defaults: UserDefaults!
    private let day: TimeInterval = 86_400

    override func setUp() {
        defaults = UserDefaults(suiteName: suite)
        defaults.removePersistentDomain(forName: suite)
    }

    private func makeWorld() -> World {
        let sound = SoundEngine()
        sound.enabled = false
        let world = World(sound: sound)
        world.defaults = defaults // never the real cat, nor its album
        world.layout(CGSize(width: 1032, height: 1100))
        return world
    }

    /// A cat adopted `age` days ago, with every need looked after and the light on.
    private func cat(age days: Double, album: [AlbumEntry]? = []) -> SaveState {
        var s = SaveState(name: "Mis", coat: "orange")
        s.born = Date().addingTimeInterval(-days * day)
        s.stage = Catalog.stage(born: s.born, at: Date())
        s.grownUpParty = s.stage == Catalog.stages.count - 1 ? true : nil
        s.birthdays = SaveState.birthdaysPassed(born: s.born, at: Date())
        s.needs = Needs(food: 95, fun: 95, energy: 95, clean: 95)
        s.album = album
        return s
    }

    /// Runs the world for `seconds` in small steps, as the screen would.
    private func run(_ world: World, _ seconds: CGFloat) {
        var t: CGFloat = 0
        while t < seconds { world.update(0.1); t += 0.1 }
    }

    private func exists(_ entry: AlbumEntry, in world: World) -> Bool {
        FileManager.default.fileExists(atPath: AlbumStore.url(entry.id, in: world.albumFolder).path)
    }

    // MARK: The big days

    func testANewCatGetsAPictureOfTheDayItCame() throws {
        let world = makeWorld()
        world.startNewCat(name: "Mis", coat: "orange")
        XCTAssertEqual(world.album, [], "the picture waits a moment")
        XCTAssertEqual(world.save?.albumDue?.map(\.kind), [.arrived])
        run(world, World.momentDelay + 0.5)
        let entry = try XCTUnwrap(world.album.first)
        XCTAssertEqual(entry.kind, .arrived)
        XCTAssertEqual(entry.name, "Mis")
        XCTAssertNil(world.save?.albumDue)
        XCTAssertTrue(exists(entry, in: world), "the picture is a file")
        XCTAssertNotNil(AlbumStore.image(entry.id, in: world.albumFolder))
        XCTAssertNotEqual(world.albumFolder, AlbumStore.defaultFolder, "the tests never touch the real album")
    }

    func testABigDayWaitsForTheLightAndTheLivingRoom() {
        let world = makeWorld()
        world.loadExisting(cat(age: 1))
        world.noteMoment(.arrived, name: "Mis")
        world.save!.lightsOff = true
        run(world, World.momentDelay * 3)
        XCTAssertEqual(world.album, [], "no picture in the dark")
        world.save!.lightsOff = false
        world.isPro = true
        XCTAssertTrue(world.go(to: .kitchen))
        run(world, World.momentDelay * 3)
        XCTAssertEqual(world.album, [], "nor in another room")
        XCTAssertTrue(world.go(to: .living))
        run(world, World.momentDelay + 2)
        XCTAssertEqual(world.album.map(\.kind), [.arrived])
    }

    func testGrowingUpAndBirthdaysGoInTheAlbum() {
        let young = makeWorld()
        var s = cat(age: 2.5)
        s.stage = 0
        young.loadExisting(s)
        XCTAssertEqual(young.save?.albumDue?.map(\.kind), [.young])

        let grown = makeWorld()
        s = cat(age: 6.5)
        s.stage = 1
        grown.loadExisting(s)
        XCTAssertEqual(grown.save?.albumDue?.map(\.kind), [.grownUp])

        let birthday = makeWorld()
        s = cat(age: 366)
        s.birthdays = 0
        birthday.loadExisting(s)
        let due = birthday.save?.albumDue?.first
        XCTAssertEqual(due?.kind, .birthday)
        XCTAssertEqual(due?.age, 1)
        let caption = L10n.albumCaption(due!)
        XCTAssertTrue(caption.contains("Mis") && caption.contains("1"), caption)
    }

    func testASecondCatsArrivalGoesInTheAlbum() {
        let world = makeWorld()
        world.loadExisting(cat(age: 10))
        world.isPro = true
        world.adopt(name: "Pip", coat: "tuxedo")
        let due = world.save?.albumDue?.last
        XCTAssertEqual(due?.kind, .friend)
        XCTAssertEqual(due?.name, "Pip")
        XCTAssertEqual(due?.friend, "Mis")
    }

    // MARK: Old saves

    func testAnOldSaveLoadsAndItsAlbumBeginsNow() throws {
        var json = try JSONSerialization.jsonObject(with: JSONEncoder().encode(cat(age: 10, album: nil))) as! [String: Any]
        json.removeValue(forKey: "album")
        json.removeValue(forKey: "albumDue")
        let old = try JSONDecoder().decode(SaveState.self, from: JSONSerialization.data(withJSONObject: json))
        XCTAssertNil(old.album)

        let world = makeWorld()
        world.loadExisting(old)
        XCTAssertEqual(world.save?.album, [])
        XCTAssertEqual(world.save?.albumDue?.map(\.kind), [.began], "a first picture on this visit")
        run(world, World.momentDelay + 0.5)
        XCTAssertEqual(world.album.map(\.kind), [.began])

        let again = makeWorld()
        again.loadExisting(world.save!)
        XCTAssertNil(again.save?.albumDue, "the album begins once")
    }

    func testTheAlbumIsKeptWithTheCat() {
        var s = cat(age: 3)
        s.album = [AlbumEntry(kind: .arrived, name: "Mis"), AlbumEntry(kind: .own, name: "Mis")]
        SaveStore.save(s, to: defaults)
        XCTAssertEqual(SaveStore.load(from: defaults)?.album, s.album)
    }

    // MARK: The child's own pictures

    func testOwnPicturesStopAtTheLimitAndNothingGoesByItself() {
        let world = makeWorld()
        let bigDays = [AlbumEntry(kind: .arrived, name: "Mis"), AlbumEntry(kind: .young, name: "Mis")]
        let own = (0..<(World.ownPictureLimit - 1)).map { _ in AlbumEntry(kind: .own, name: "Mis") }
        world.loadExisting(cat(age: 3, album: bigDays + own))
        XCTAssertFalse(world.albumFull, "the big days don't count")
        let shot = world.takeOwnPicture()
        XCTAssertNotNil(shot)
        XCTAssertEqual(shot?.entry.kind, .own)
        XCTAssertTrue(world.albumFull)
        XCTAssertNil(world.takeOwnPicture(), "a full album takes no more")
        XCTAssertEqual(world.album.count, bigDays.count + World.ownPictureLimit, "and throws nothing away")
    }

    func testOnlyTheChildsOwnPicturesCanBeThrownAway() throws {
        let world = makeWorld()
        world.startNewCat(name: "Mis", coat: "orange")
        run(world, World.momentDelay + 0.5)
        let arrived = try XCTUnwrap(world.album.first)
        let own = try XCTUnwrap(world.takeOwnPicture()).entry
        XCTAssertTrue(exists(own, in: world))

        world.throwAway(arrived.id)
        XCTAssertEqual(world.album.count, 2, "a big day stays")
        world.throwAway(own.id)
        XCTAssertEqual(world.album.map(\.kind), [.arrived])
        XCTAssertFalse(exists(own, in: world), "the file goes too")
    }

    func testTwoCatsAreBothNamedOnTheChildsPicture() {
        let world = makeWorld()
        var s = cat(age: 10)
        s.companion = CatRecord(name: "Pip", coat: "tuxedo", born: Date())
        world.loadExisting(s)
        XCTAssertEqual(world.takeOwnPicture()?.entry.name, L10n.twoNames("Mis", "Pip"))
    }

    func testStartOverRemovesTheAlbum() throws {
        let world = makeWorld()
        world.startNewCat(name: "Mis", coat: "orange")
        let own = try XCTUnwrap(world.takeOwnPicture()).entry
        XCTAssertTrue(exists(own, in: world))
        world.removeCat()
        XCTAssertFalse(FileManager.default.fileExists(atPath: world.albumFolder.path))
        world.startNewCat(name: "Luna", coat: "gray")
        XCTAssertEqual(world.album, [], "a new cat starts a new album")
    }

    // MARK: Pro

    func testTakingAPictureNeedsProAndIsFinishedAfterBuying() async throws {
        SaveStore.save(cat(age: 3), to: defaults)
        let model = GameModel(defaults: defaults)
        model.sound.enabled = false
        model.world.layout(CGSize(width: 1032, height: 1100))
        model.proChanged()
        model.openAlbum()
        XCTAssertEqual(model.overlay, .album, "the album is free")
        model.takePicture()
        XCTAssertEqual(model.adult, .paywall, "a picture of your own is Pro")
        XCTAssertFalse(model.album.contains { $0.isOwn })

        model.store.forcePro()
        model.proChanged()
        XCTAssertNil(model.adult)
        try await Task.sleep(for: .seconds(1))
        XCTAssertEqual(model.album.filter(\.isOwn).count, 1, "after buying, the picture is taken")
        XCTAssertNil(model.overlay, "the album closes so the room shows")
        XCTAssertNotNil(model.snapshot)
    }
}
