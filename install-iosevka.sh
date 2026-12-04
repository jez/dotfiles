#!/usr/bin/env bash
#
# Install Iosevka Fixed (SGr), patched so macOS apps size lines correctly.
#
# Iosevka's hhea table puts 70/1000 em of its 1.25em line height in lineGap,
# while its OS/2 typo metrics (which the font flags as authoritative) put it in
# the descent. macOS only reads hhea, and iTerm2 sizes cells as
# ascent + descent, so cells come out 1180 units tall instead of 1250 and
# full-height glyphs like the Powerline arrows hang out of the bottom of the
# cell. Upstream has gone back and forth on this (be5invis/Iosevka#283, #339,
# #355), so we copy the typo metrics into hhea ourselves. Total line height
# stays 1250 everywhere; Ghostty already uses these numbers.
#
# Safe to re-run. To upgrade, bump version and sha256 (GitHub lists each
# asset's digest), re-run, then restart apps using the font.
#
# In iTerm2, leave "Use built-in Powerline glyphs" off: the font's own glyphs
# now fit the cell and render sharper.

set -euo pipefail

version=34.9.2
sha256=95167eb99f5f782fe3717b3864f918891b3cb62adc96f2f74c05fb76764d2c65
fonttools_version=4.69.1

pkg="SuperTTC-SGr-IosevkaFixed-$version.zip"
url="https://github.com/be5invis/Iosevka/releases/download/v$version/$pkg"
dest="$HOME/Library/Fonts"

work="$(mktemp -d)"
cleanup() { [[ -n "$work" && -d "$work" ]] && rm -rf -- "$work"; }
trap cleanup EXIT

echo "Downloading $pkg ..."
curl -fL --retry 3 --progress-bar -o "$work/$pkg" "$url"
echo "$sha256  $work/$pkg" | shasum -a 256 -c -

mkdir "$work/font"
unzip -q "$work/$pkg" -d "$work/font"

python3 -m venv "$work/venv"
"$work/venv/bin/pip" install -q --disable-pip-version-check "fonttools==$fonttools_version"

shopt -s nullglob
ttcs=("$work/font"/*.ttc)
if [[ ${#ttcs[@]} -eq 0 ]]; then
  echo "error: no .ttc files in $pkg" >&2
  exit 1
fi

(cd "$work" && "$work/venv/bin/python" -I - "${ttcs[@]}") <<'EOF'
import sys
from fontTools.ttLib import TTCollection

for path in sys.argv[1:]:
    collection = TTCollection(path)
    for font in collection.fonts:
        name = font["name"].getDebugName(4)
        hhea, os2 = font["hhea"], font["OS/2"]
        hhea_total = hhea.ascent - hhea.descent + hhea.lineGap
        typo_total = os2.sTypoAscender - os2.sTypoDescender + os2.sTypoLineGap
        # Only move the gap around; never change the line height. If a future
        # release changes its metrics, stop and look rather than guess.
        if hhea.ascent != os2.sTypoAscender or hhea_total != typo_total:
            sys.exit(
                f"error: {name}: unexpected metrics "
                f"hhea={hhea.ascent}/{hhea.descent}/{hhea.lineGap} "
                f"typo={os2.sTypoAscender}/{os2.sTypoDescender}/{os2.sTypoLineGap}"
            )
        hhea.descent = os2.sTypoDescender
        hhea.lineGap = os2.sTypoLineGap
    collection.save(path)
    font = collection.fonts[0]
    print(f"patched {len(collection.fonts)} faces in {path.rsplit('/', 1)[-1]}: "
          f"hhea={font['hhea'].ascent}/{font['hhea'].descent}/{font['hhea'].lineGap}")
EOF

mkdir -p "$dest"
for ttc in "${ttcs[@]}"; do
  cp -f "$ttc" "$dest/"
  echo "installed $dest/$(basename "$ttc")"
done
echo "Restart apps using Iosevka Fixed (iTerm2, Ghostty, ...) to pick it up."
