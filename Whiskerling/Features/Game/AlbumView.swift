import SwiftUI

/// The album (#63): the cat's big days and, with Pro, the child's own pictures, newest first.
/// It covers the room like a book laid open; a tap beside it closes it.
struct AlbumOverlay: View {
    let model: GameModel
    @State private var shown: AlbumEntry?
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        GeometryReader { geo in
            let narrow = geo.size.width < 520
            ZStack {
                Color.black.opacity(0.35).ignoresSafeArea()
                    .onTapGesture { model.overlay = nil }
                    .accessibilityHidden(true)
                // fewer, larger pictures to a row with large text (#42)
                panel(minimum: typeSize.isAccessibilitySize ? 260 : (narrow ? 140 : 190), roomy: !narrow)
                    .frame(maxWidth: 980)
                    .padding(narrow ? Tokens.Spacing.sm : Tokens.Spacing.lg)
                if let entry = shown {
                    AlbumPhoto(model: model, entry: entry) { shown = nil }
                }
            }
        }
        .accessibilityAddTraits(.isModal)
        .transition(.opacity)
    }

    private func panel(minimum: CGFloat, roomy: Bool) -> some View {
        let pictures = Array(model.album.reversed())
        return ScrollView {
            VStack(spacing: Tokens.Spacing.lg) {
                Text(verbatim: L10n.albumTitle).themeFont(roomy ? 28 : 24)
                    .accessibilityAddTraits(.isHeader)
                takeButton
                if pictures.isEmpty {
                    Text(verbatim: L10n.albumEmpty).themeFont(17, .semibold).foregroundStyle(Theme.muted)
                        .multilineTextAlignment(.center)
                        .padding(.vertical, Tokens.Spacing.xl)
                }
                LazyVGrid(columns: [GridItem(.adaptive(minimum: minimum), spacing: Tokens.Spacing.lg)],
                          spacing: Tokens.Spacing.lg) {
                    ForEach(Array(pictures.enumerated()), id: \.element.id) { i, entry in
                        Button {
                            model.sound.click()
                            shown = entry
                        } label: {
                            Polaroid(entry: entry, folder: model.albumFolder, tilt: i % 2 == 0 ? -1.5 : 1.5)
                        }
                        .buttonStyle(.plain)
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(Text(verbatim: "\(L10n.albumCaption(entry)), \(AlbumDate.text(entry.date))"))
                        .accessibilityAddTraits([.isButton, .isImage])
                    }
                }
                .padding(.horizontal, Tokens.Spacing.xs)
                Button(L10n.done) { model.overlay = nil }
                    .themeFont(20)
                    .padding(.horizontal, 34).padding(.vertical, Tokens.Spacing.xs).frame(minHeight: 56)
                    .background(Theme.option, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            }
            .padding(roomy ? Tokens.Spacing.xl : Tokens.Spacing.lg)
            .frame(maxWidth: .infinity)
        }
        .scrollBounceBehavior(.basedOnSize)
        .foregroundStyle(Theme.text)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .contentShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
    }

    /// Take a picture: with Pro, while the album has room. Locked, it leads to a grown-up.
    private var takeButton: some View {
        let locked = !model.isPro, full = !locked && model.albumFull
        return VStack(spacing: Tokens.Spacing.xs) {
            Button(action: model.takePicture) {
                HStack(spacing: Tokens.Spacing.sm) {
                    Text(verbatim: "📷").themeFont(30, .regular).opacity(locked || full ? 0.45 : 1)
                    Text(verbatim: L10n.takePicture).themeFont(20)
                }
                .padding(.horizontal, Tokens.Spacing.xl)
                .frame(minHeight: 64)
            }
            .buttonStyle(PillButtonStyle(color: locked || full ? Theme.restingFace : Theme.album))
            // the button's own label says Pro, so the padlock isn't read twice
            .overlay(alignment: .topTrailing) { if locked { LockBadge().offset(x: 6, y: -6).accessibilityHidden(true) } }
            .disabled(full)
            .accessibilityLabel(Text(verbatim: locked ? "\(L10n.takePicture), \(L10n.pro)" : L10n.takePicture))
            .accessibilityShowsLargeContentViewer { Text(verbatim: "📷 \(L10n.takePicture)") }
            if locked || full {
                Text(verbatim: locked ? "🔒 " + L10n.askGrownUp : L10n.albumFull)
                    .themeFont(15, .semibold).foregroundStyle(Theme.muted)
                    .multilineTextAlignment(.center)
            }
        }
    }
}

/// One picture, as a polaroid: the room, what the day was, and the date.
struct Polaroid: View {
    let entry: AlbumEntry
    let folder: URL
    var tilt: Double = 0
    @State private var image: UIImage?

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            // the whole room, as the child saw it, not cropped
            if let image {
                Image(uiImage: image).resizable().scaledToFit()
            } else {
                Color(hex: "EFE2CF").aspectRatio(1, contentMode: .fit)
            }
            Text(verbatim: L10n.albumCaption(entry)).themeFont(15).lineLimit(2)
                .foregroundStyle(Theme.onPastel)
                .padding(.top, 4)
            Text(verbatim: AlbumDate.text(entry.date)).themeFont(13, .semibold).lineLimit(1).minimumScaleFactor(0.8)
                .foregroundStyle(Theme.onPastelSoft)
        }
        .padding(10)
        .padding(.bottom, 6)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
        .shadow(color: .black.opacity(0.18), radius: 4, y: 2)
        .rotationEffect(.degrees(tilt))
        .task(id: entry.id) { image = AlbumThumbnails.image(entry.id, in: folder) }
    }
}

/// A picture large, with its caption. One of the child's own can be thrown away from here.
struct AlbumPhoto: View {
    let model: GameModel
    let entry: AlbumEntry
    let onClose: () -> Void
    @State private var image: UIImage?
    @State private var asking = false

    var body: some View {
        GeometryReader { geo in
            // the card hugs the picture, which is as large as fits
            let room = CGSize(width: min(geo.size.width - 2 * Tokens.Spacing.lg, 820) - 28, height: geo.size.height * 0.6)
            let shown = AlbumPhoto.fitted(image?.size ?? CGSize(width: 4, height: 3), in: room)
            ZStack {
                Color.black.opacity(0.6).ignoresSafeArea()
                    .onTapGesture(perform: onClose)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: Tokens.Spacing.sm) {
                    Group {
                        if let image {
                            Image(uiImage: image).resizable()
                        } else {
                            Color(hex: "EFE2CF")
                        }
                    }
                    .frame(width: shown.width, height: shown.height)
                    .frame(maxWidth: .infinity)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(Text(verbatim: L10n.albumCaption(entry)))
                    .accessibilityAddTraits(.isImage)
                    Text(verbatim: L10n.albumCaption(entry)).themeFont(20).foregroundStyle(Theme.onPastel)
                    Text(verbatim: AlbumDate.text(entry.date)).themeFont(15, .semibold).foregroundStyle(Theme.onPastelSoft)
                    HStack(spacing: Tokens.Spacing.md) {
                        if entry.isOwn {
                            Button(L10n.throwAway) { asking = true }
                                .themeFont(18)
                                .padding(.horizontal, 24).frame(minHeight: 52)
                                .background(Color(hex: "FFD3D3"), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                        }
                        Spacer(minLength: 0)
                        Button(L10n.close, action: onClose)
                            .themeFont(18)
                            .padding(.horizontal, 30).frame(minHeight: 52)
                            .background(Color(hex: "FFE7C7"), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                    }
                    .foregroundStyle(Theme.onPastel)
                    .padding(.top, Tokens.Spacing.xs)
                }
                .frame(width: max(shown.width, min(room.width, 320)))
                .padding(14)
                .background(Color.white, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                .padding(Tokens.Spacing.lg)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .task(id: entry.id) { image = AlbumStore.image(entry.id, in: model.albumFolder) }
        .alert(L10n.throwAwayAsk, isPresented: $asking) {
            Button(L10n.throwAway, role: .destructive) {
                model.throwAway(entry)
                onClose()
            }
            Button(L10n.keepIt, role: .cancel) {}
        }
        .transition(.opacity)
    }

    static func fitted(_ size: CGSize, in box: CGSize) -> CGSize {
        let s = min(box.width / max(size.width, 1), box.height / max(size.height, 1))
        return CGSize(width: (size.width * s).rounded(), height: (size.height * s).rounded())
    }
}

/// The picture just taken: the room flashes softly, and the picture shows for a moment, then
/// drops down towards the album's button. With Reduce Motion it fades in and out where it is.
struct SnapshotView: View {
    let model: GameModel
    let shot: Snapshot
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var flash = 0.0
    @State private var shown = false
    @State private var away = false

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.white.opacity(flash)
                VStack(spacing: 0) {
                    Image(uiImage: shot.image).resizable().scaledToFit()
                }
                .padding(12).padding(.bottom, 28)
                .background(Color.white, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                .shadow(color: .black.opacity(0.25), radius: 10, y: 4)
                .frame(width: min(geo.size.width * 0.5, 440))
                .rotationEffect(.degrees(reduceMotion ? 0 : -3))
                .scaleEffect(reduceMotion ? 1 : (away ? 0.15 : (shown ? 1 : 1.12)))
                .offset(x: reduceMotion || !away ? 0 : geo.size.width * 0.4, y: reduceMotion || !away ? 0 : geo.size.height * 0.55)
                .opacity(shown && !away ? 1 : 0)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .task(id: shot.id) {
            AccessibilityNotification.Announcement(L10n.pictureTaken).post()
            flash = reduceMotion ? 0.45 : 0.85
            withAnimation(.easeOut(duration: 0.5)) { flash = 0 }
            withAnimation(.easeOut(duration: 0.35)) { shown = true }
            try? await Task.sleep(for: .seconds(1.4))
            withAnimation(.easeIn(duration: reduceMotion ? 0.4 : 0.55)) { away = true }
            try? await Task.sleep(for: .seconds(0.6))
            model.snapshotDone()
        }
    }
}

enum AlbumDate {
    static func text(_ date: Date) -> String { date.formatted(date: .long, time: .omitted) }
}
