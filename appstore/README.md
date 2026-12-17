# App Store screenshots

One folder per release (`1.1/`), locales in subfolders, one file per slot: `1.1/en/ipad-13-1.png`
and so on. Superseded sets are deleted; git history keeps them. The app is iPad only, so the set
is the 13-inch iPad slot (2064 × 2752), which App Store Connect scales for the smaller iPads.

## The 1.1 set

| # | Scene | English | Danish |
|---|---|---|---|
| 1 | `room` | Your own kitten / to [look after]<br>Feed it, wash it, play with it and put it to bed.<br>Stickers: No ads, Works offline | Din egen killing / at [passe på]<br>Mad, bad, leg og sengetid.<br>Stickers: Ingen reklamer, Virker offline |
| 2 | `gate` | Purchases are / [for grown-ups]<br>No ads. A times-table question guards Pro.<br>Stickers: No subscription, No account | Køb er / [for voksne]<br>Ingen reklamer, og et gangestykke låser Pro.<br>Stickers: Intet abonnement, Ingen konto |
| 3 | `bake` | Bake cookies / [in the kitchen]<br>Fish cookies, from fish and flour to the jar.<br>Stickers: Pro, Every batch turns out | Bag småkager / [i køkkenet]<br>Fisk og mel, ovnen, og så i krukken.<br>Stickers: Pro, Kagerne lykkes hver gang |
| 4 | `fish` | In the garden, / it [catches fish]<br>Tap the fish, and it leaps after them.<br>Stickers: Pro, Twelve fish to catch | Ude i haven / [fanger den fisk]<br>Tryk på fiskene, så springer den efter dem.<br>Stickers: Pro, Tolv fisk at fange |
| 5 | `hide` | Hide and seek. / [Nobody loses.]<br>Look for a tail or two ears.<br>Stickers: Pro, No timer | Gemmeleg. / [Ingen taber.]<br>Kig efter en hale eller to ører.<br>Stickers: Pro, Ingen tidsgrænse |
| 6 | `wardrobe` | Earn hearts, / [dress it up]<br>Hearts are never spent.<br>Stickers: Nine coats with Pro | Få hjerter, / [og pynt den]<br>Hjerterne bliver aldrig brugt op.<br>Stickers: Ni pelsfarver med Pro |
| 7 | `decor` | Decorate / [the room]<br>Hearts unlock things for the room too.<br>Stickers: Most with Pro | Pynt / [stuen]<br>Hjerterne låser også ting til stuen op.<br>Stickers: De fleste med Pro |
| 8 | `two` | A kitten / [moves in]<br>Once your cat is grown up.<br>Stickers: Pro | En killing / [flytter ind]<br>Når din kat er voksen.<br>Stickers: Pro |
| 9 | `night` | Asleep at night. / [It never dies.]<br>Forgotten, it's only sad until you come back.<br>Stickers: It never runs away | Sover om natten. / [Den dør aldrig.]<br>En glemt kat er bare ked af det.<br>Stickers: Løber aldrig væk |

`[phrase]` is the chip, in the accent. The first shot says what it is, the second answers the
parent's first worry, then the rest follows the play and the cat growing up, so the first three that
show in search are three different rooms. Shots 3, 5, 7 and 8 show what 1.1 adds: the kitchen, hide
and seek (the cat under the rug), the room with everything put up, and a second cat. Every sticker
is something the build has or shows, and a count of things Pro unlocks says so ("Nine coats with
Pro"), since only two of each kind are free. No sticker covers anything in the scene: each sits on
plain wall, floor, tiles or grass. No prices on any shot, as Apple asks. The set is captured in
summer, so no snow, blossom or leaves date it.

## Making it again

1. **Capture.** Debug builds have a screenshot mode: `-screenshots -screen <scene>` with
   `-debugSky day|night` stages a sample cat called Luna in its own storage (a real cat is never
   touched), shows Pro as bought, and freezes the world so every capture is the same. With a Debug
   build installed on a booted iPad simulator:
   ```bash
   appstore/capture.sh <simulator-udid>
   ```
   Use a 13-inch iPad simulator, whose screen is the slot. It writes `raw/<lang>-<scene>.png` in
   English and Danish, and crops the status bar off (the top 48 px), since the simulator shows its
   own date. The crop uses Pillow from the hub's virtualenv (`HUB_PY` points elsewhere).
2. **Compose** with the IAMJARL hub's poster tool, with the hub cloned next to this repo:
   ```bash
   cd appstore && ../../iamjarl-strategy/.venv/bin/python ../../iamjarl-strategy/tools/appstore_screenshots.py batch manifest.json
   ```
   The posters follow the portfolio's concept from 2026-11-26 (the hub's `DESIGN.md`, "The owner's
   reference sets"), on Whiskerling's own light warm ground and pink accent (`#C2416A`):
   - a large, heavy, centred headline with one phrase in a `[chip]`, and one short muted subline
     under it on a single line;
   - the whole screen in the drawn iPad, never cropped (`shot_scale` 0.7, no bleed), on a soft
     accent glow (`glow` 0.16);
   - at most three tilted stickers at the edges, each a fact the build has or shows, never a
     price or a claim nobody can check. A count of something Pro unlocks names Pro. A sticker sits
     on empty wall, floor or grass, never over the cat, a dish, a menu or the bar, and keeps clear
     of the poster's edge (its right side at most 0.96 of the width), so its shadow is not cut.

   Break the headline by hand so the chip phrase stays whole, and keep the subline short enough
   for one line; the tool wraps anything longer.
3. **Check** the captions (no em-dashes, no hype) and that the tool printed no warnings, then
   upload through App Store Connect's Asset Library.

## The review screenshot for Pro

`1.1/review/pro-paywall-en.png` is the in-app purchase's review screenshot. App Review sees it, and
the store never shows it, so it shows the price. It is the paywall from 1.1 in English, full size
for the 13-inch iPad (2064 × 2752), with every row of what Pro gives. It replaces the 1.0 paywall,
which was uploaded to Whiskerling Pro on 2026-11-19; a review screenshot, once uploaded, can be
replaced but not removed. In 1.1 the paywall is taller than its sheet, so it is scrolled to the
end for the shot: the price shows, and the title sits above the edge.

The screenshot mode can't make it, because it shows Pro as bought. To make it again:

1. Set a 13-inch iPad simulator to US English, and run the `Whiskerling` scheme on it from Xcode.
   Only a run from Xcode uses `Whiskerling.storekit`, which gives the price (DKK 29.00 on its
   Danish storefront). `xcrun simctl status_bar <simulator-udid> override --time
   2026-12-12T08:41:00.000Z` shows 9:41 in Danish time, as on the earlier shot.
2. Bring a new kitten home, tap Go to, then the locked garden, and answer the gate.
3. Scroll the paywall to its end, then `xcrun simctl io <simulator-udid> screenshot`, and save it as
   RGB, since the simulator writes an alpha channel the screenshot doesn't use.
