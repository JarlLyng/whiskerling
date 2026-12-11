# App Store screenshots

One folder per release (`1.1/`), locales in subfolders, one file per slot: `1.1/en/ipad-13-1.png`
and so on. Superseded sets are deleted; git history keeps them. The app is iPad only, so the set
is the 13-inch iPad slot (2064 × 2752), which App Store Connect scales for the smaller iPads.

## The 1.1 set

| # | Scene | English | Danish |
|---|---|---|---|
| 1 | `room` | Your own kitten / to *look after* | Din egen killing / at *passe på* |
| 2 | `gate` | No ads, and / purchases are / *for grown-ups* | Ingen reklamer, / og køb er / *for voksne* |
| 3 | `bake` | Bake fish cookies / *in the kitchen* | Bag småkager / *i køkkenet* |
| 4 | `fish` | In the garden, / it *catches fish* | Ude i haven / *fanger den fisk* |
| 5 | `hide` | Hide and seek, / and *nobody loses* | Gemmeleg, / og *ingen taber* |
| 6 | `wardrobe` | Earn hearts, / *dress it up* | Få hjerter, / *og pynt den* |
| 7 | `decor` | Decorate / *the room* | Pynt / *stuen* |
| 8 | `two` | When it's grown, / a kitten *moves in* | Så flytter / *en killing ind* |
| 9 | `night` | It sleeps at night, / and it *never dies* | Den sover trygt, / og den *dør aldrig* |

The first shot says what it is, the second answers the parent's first worry, then the rest follows
the play and the cat growing up, so the first three that show in search are three different
rooms. Shots 1, 2, 4, 6 and 9 are 1.0's with the same captions; 3, 5, 7 and 8 show what 1.1
adds: the kitchen, hide and seek (the cat under the rug), the room with everything put up, and a
second cat. No prices on any shot, as Apple asks. The set is captured in summer, so no snow, blossom
or leaves date it.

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
   python3 ../iamjarl-strategy/tools/appstore_screenshots.py batch appstore/manifest.json
   ```
   `manifest.json` holds the captions, the light warm ground and the pink accent (`#C2416A`,
   above 3:1 on the ground). Captions alternate top and bottom; the top ones bleed.
3. **Check** the captions (no em-dashes, no hype) and that the tool printed no warnings, then
   upload through App Store Connect's Asset Library.

## The review screenshot for Pro

`1.0/review/pro-paywall-en.png` is the in-app purchase's review screenshot. App Review sees it, and
the store never shows it, so it shows the price. It is the paywall in English, full size for the
13-inch iPad (2064 × 2752). It was uploaded to Whiskerling Pro on 2026-11-19. Once uploaded, it can
be replaced but not removed.

The screenshot mode can't make it, because it shows Pro as bought. To make it again:

1. Set a 13-inch iPad simulator to US English, and run the `Whiskerling` scheme on it from Xcode.
   Only a run from Xcode uses `Whiskerling.storekit`, which gives the price (DKK 29.00 on its
   Danish storefront).
2. Bring a new kitten home, tap the locked garden and answer the gate.
3. `xcrun simctl io <simulator-udid> screenshot`, and save it as RGB, since the simulator writes an
   alpha channel the screenshot doesn't use.
