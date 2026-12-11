#!/bin/sh
# Captures the raw App Store screenshots from a booted iPad simulator, in English and Danish.
# Needs a Debug build installed (the screenshot scenes exist in debug builds only), on the
# 13-inch iPad, whose screen is the App Store slot:
#   appstore/capture.sh <simulator-udid>
# Then compose the posters with the hub's tool: see appstore/README.md.
set -eu
udid="${1:?usage: appstore/capture.sh <simulator-udid>}"
app=com.iamjarl.whiskerling
cd "$(dirname "$0")"
mkdir -p raw

xcrun simctl status_bar "$udid" override --time "9:41" --batteryState charged --batteryLevel 100 \
  --wifiBars 3 --cellularMode notSupported

# One line per shot: the file name, then the launch arguments. Summer, so no snow, blossom or
# leaves date the set.
shots="room|-screen room -debugSky day
gate|-screen gate -debugSky day
bake|-screen bake -bakeStep cut -debugSky day
fish|-screen fish -debugSky day
hide|-screen hide -hideSpot rug -debugSky day
wardrobe|-screen wardrobe -debugSky day
decor|-screen decor -debugSky day
two|-screen two -debugSky day
night|-screen night -debugSky night"

for lang in en da; do
  locale=$([ "$lang" = da ] && echo da_DK || echo en_US)
  echo "$shots" | while IFS='|' read -r name args; do
    xcrun simctl terminate "$udid" "$app" 2>/dev/null || true
    # shellcheck disable=SC2086
    xcrun simctl launch "$udid" "$app" -screenshots $args -debugSeason summer \
      -AppleLanguages "($lang)" -AppleLocale "$locale" >/dev/null
    sleep "${WAIT:-9}"
    xcrun simctl io "$udid" screenshot "raw/$lang-$name.png" >/dev/null
    echo "raw/$lang-$name.png"
  done
done
xcrun simctl terminate "$udid" "$app" 2>/dev/null || true
xcrun simctl status_bar "$udid" clear

# Crop the status bar off (the top 48 px on the 13-inch iPad), since the simulator shows its own
# date. Pillow comes from the hub's virtualenv, which the poster tool uses as well.
"${HUB_PY:-../../iamjarl-strategy/.venv/bin/python}" -I -c '
import sys
from PIL import Image
for p in sys.argv[1:]:
    im = Image.open(p).convert("RGB")
    if im.size == (2064, 2752):
        im.crop((0, 48, 2064, 2752)).save(p)
' raw/*.png
