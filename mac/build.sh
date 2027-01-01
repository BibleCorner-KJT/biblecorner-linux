#!/bin/bash
# Copyright (C) 2027 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE.
# Builds "KJT Bible Corner.app" (Apple chip and Intel in one, macOS 12 and newer) and its .dmg.
# Run on a Mac, from the top folder, in a fresh copy of the source:   bash mac/build.sh
set -euo pipefail
PY=3.13; VER=$(sed -n "s/^VERSION = '\([0-9.]*\)'.*/\1/p" src/kjt/main.py); test -n "$VER"
W=$PWD/build-mac; test ! -e "$W" || { echo "build-mac is already there: start from a fresh copy"; exit 1; }
APP="$W/dmg/KJT Bible Corner.app"; RES="$APP/Contents/Resources"; mkdir -p "$RES/app" "$APP/Contents/MacOS" "$W/wheels"
ME=$([ "$(uname -m)" = arm64 ] && echo arm64 || echo x86_64)
MM=$W/micromamba; curl -fsSL "https://github.com/mamba-org/micromamba-releases/releases/latest/download/micromamba-osx-$([ $ME = arm64 ] && echo arm64 || echo 64)" -o "$MM"; chmod +x "$MM"
export MAMBA_ROOT_PREFIX=$W/mamba CONDA_OVERRIDE_OSX=12.0
PK="python=$PY gtk4 libadwaita pygobject pycairo gstreamer gst-plugins-base gst-plugins-good gst-libav glib-networking libsoup librsvg adwaita-icon-theme hicolor-icon-theme pyobjc-core pyobjc-framework-cocoa ca-certificates"
for A in arm64 x86_64; do
  echo "::group::$A"
  P=$([ $A = arm64 ] && echo osx-arm64 || echo osx-64); E=$W/env-$A; R=$RES/runtime-$A; mkdir -p "$R"
  "$MM" create -y -q -p "$E" --platform $P -c conda-forge --override-channels $PK
  ls "$E"/conda-meta/*.json | sed 's#.*/##;s#\.json$##' > "$W/packages-$A.txt"; grep -E "^(gtk4|libadwaita|python-3|gstreamer|pyobjc-core)" "$W/packages-$A.txt"
  # the Mac's own WebKit and location, for Python (by the makers of pyobjc-core)
  V=$(ls "$E"/conda-meta/pyobjc-core-*.json | sed -E 's#.*pyobjc-core-([0-9.]+)-.*#\1#')
  python3 -m pip download -q --no-deps --only-binary :all: --python-version $PY --implementation cp --platform macosx_10_13_universal2 --platform macosx_10_9_universal2 --platform macosx_11_0_universal2 -d "$W/wheels" "pyobjc-framework-WebKit==$V" "pyobjc-framework-CoreLocation==$V"
  for w in "$W"/wheels/*.whl; do unzip -qo "$w" -d "$E/lib/python$PY/site-packages"; done
  python3 mac/prune.py "$E" "$R"
  mkdir -p "$R/licenses"   # everyone's licence goes with their work
  while read -r n; do [ -d "$W/mamba/pkgs/$n/info/licenses" ] && mkdir -p "$R/licenses/$n" && cp -R "$W/mamba/pkgs/$n/info/licenses/." "$R/licenses/$n/" || true; done < "$W/packages-$A.txt"
  (arch -$A "$E/bin/gdk-pixbuf-query-loaders" || cat "$(find "$E/lib/gdk-pixbuf-2.0" -name loaders.cache | head -1)") | sed "s#$E#@RUNTIME@#g" > "$RES/app/loaders-$A.cache"
  arch -$A "$E/bin/glib-compile-schemas" "$R/share/glib-2.0/schemas"
  arch -$A "$E/bin/python" -m compileall -q --invalidation-mode unchecked-hash "$R/lib/python$PY" || true
  echo "::endgroup::"
done
# the app itself: the very files of the Linux app
cp -R src/kjt "$RES/app/kjt"; cp mac/start.py "$RES/app/"; cp LICENSE NOTICE TRADEMARK.md "$RES/"
"$W/env-$ME/bin/python" -m compileall -q --invalidation-mode unchecked-hash "$RES/app/kjt"
for A in arm64 x86_64; do clang -O2 -Wall -arch $A -mmacosx-version-min=12.0 -DPYVER="\"$PY\"" -Wl,-rpath,@executable_path/../Resources/runtime-$A/lib -o "$W/l-$A" mac/launcher.c; done
lipo -create "$W/l-arm64" "$W/l-x86_64" -output "$APP/Contents/MacOS/KJT Bible Corner"
python3 mac/plist.py "$VER" "$APP/Contents/Info.plist"; printf 'APPL????' > "$APP/Contents/PkgInfo"
mkdir "$W/i.iconset"; for s in 16 32 128 256 512; do sips -z $s $s mac/icon-1024.png --out "$W/i.iconset/icon_${s}x$s.png" >/dev/null; sips -z $((s*2)) $((s*2)) mac/icon-1024.png --out "$W/i.iconset/icon_${s}x$s@2x.png" >/dev/null; done
iconutil -c icns "$W/i.iconset" -o "$RES/app.icns"
# sealed without an Apple account: every library first, then the app
xattr -cr "$APP"
find "$APP/Contents/Resources" -type f \( -name '*.dylib' -o -name '*.so' -o -path '*/libexec/*' \) -print0 | xargs -0 -n 40 codesign -f -s - --timestamp=none 2>"$W/sign.log" || { tail -5 "$W/sign.log"; exit 1; }
codesign -f -s - --timestamp=none --identifier today.knowingjesus.KJT "$APP"; codesign --verify --strict --verbose=1 "$APP"
du -sh "$RES"/runtime-arm64/* "$RES"/runtime-arm64/lib/* | sort -h | tail -12
du -sh "$APP" "$RES"/* | sort -h | tail -6
python3 -m venv "$W/v"; "$W/v/bin/pip" -q install dmgbuild; APP="$APP" "$W/v/bin/dmgbuild" -s mac/dmg.py "KJT Bible Corner" "$W/KJT-Bible-Corner-$VER-mac.dmg"
ls -l "$W"/*.dmg
