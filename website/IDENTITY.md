# Site identity

Six decisions about how whiskerling.iamjarl.com looks, made on purpose rather than inherited.

| Decision | Whiskerling |
|---|---|
| **Ground** | Warm cream, `#FDF1E0`, light only: the start screen of the game, a sunny room. Cards one step lighter, `#FFF8EE`. |
| **Accent** | The pink of the kitten's bow and the curtains, `#E76B86`, for fills and lines only (2.7:1). A deeper `#A8325A` for links and any text (5.8:1 on the ground). |
| **Type voice** | The app's own face: SF Rounded on Apple devices, the system face elsewhere. Nothing to download. |
| **Imagery mode** | The game itself: real screens, frameless, with the iPad's rounded corners. No photographs and no drawings beside the game's own. |
| **Motion** | None. Nothing on the page moves. |
| **Signature** | The cat clock and the cream room, carried by the screens rather than by decoration. |

## How it is enforced

- **The design system comes from one release, served from this site:**
  `assets/iamjarl-design@v1.40.0/`, taken with `scripts/iamjarl-vendor.mjs`, the design system's
  own `dist/vendor.mjs`: `node scripts/iamjarl-vendor.mjs vX.Y.Z --root website`. It copies only
  what the pages load (`tokens.css`, `identity/whiskerling.css`, `kit/kit.css`,
  `components/ij-footer.js`, Apple's black App Store badges in English and Danish, and the
  licence), checks every sheet and script against the tag's `dist/sri.json` and gives it its
  integrity, pastes the store buttons, the Smart App Banner and the English cross-links again from
  the same tag, and removes the old copy. Nothing in the copy is edited by hand; `--check` writes
  nothing and fails if anything would change.
- **The identity sheet,** `dist/identity/whiskerling.css`, sets the colours on the kit's own
  variable names. `site.css` keeps what the sheet doesn't set: the app's rounded face
  (`--ij-font-display` and `--ij-font-ui`, `ui-rounded`, which the design system doesn't ship as a
  file), the two hooks `--ij-display-weight` and `--ij-wordmark-em`, and the two border colours.
- **The footer is the portfolio's `<ij-footer app="whiskerling">`:** the site's own links, the
  cross-links to other IAMJARL apps and the copyright, all in the served HTML so crawlers read them
  without JavaScript. The script, `dist/components/ij-footer.js`, is served from the copy and loads
  nothing from elsewhere; both privacy pages say so. On the Danish pages the cross-links are
  pasted by hand from `dist/footers/whiskerling.da.html`, because the vendor script pastes only
  the English file, so check them by hand after a bump.
- **Light only.** The site has no `prefers-color-scheme` rule of its own; the identity sheet sets
  `color-scheme: light` and holds the page in the cream room whatever the visitor's setting. One
  `theme-color`, `#FDF1E0`.
- **The App Store button comes from the store registry:** the hero and the closing carry the black
  fragments (`whiskerling.<lang>.black.html` and `.footer.black.html`), black because the page is
  always light. They hold Apple's own badge, the campaign link, Umami's `store-click` event with the
  store, the placement and the language (what both privacy pages describe), and the price and
  iPadOS line. Every page has the registry's Smart App Banner in its head.
- **Nothing third-party but Umami:** the one script from elsewhere is IAMJARL's own cookieless Umami
  instance (#45). No cookies, no fonts from elsewhere. The privacy pages describe exactly what the
  site loads, so changing that means changing both pages in the same commit.
- **Everything is in the served HTML,** including the FAQ, so crawlers that don't run JavaScript
  read the whole page. The FAQ is also in the JSON-LD, and the visible page and the JSON-LD say the
  same price: free, with one optional purchase.

## The screens

`assets/<lang>-<scene>.jpg` are the raw App Store captures (`appstore/raw/`), scaled to 900 px.
Make them again whenever the screenshots are made again. `og-image.png` is the social card
(1200 × 630): the name, one line of outcome and the room.
