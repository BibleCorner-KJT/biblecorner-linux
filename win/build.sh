#!/bin/bash
# Copyright (C) 2027 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE.
# Builds the Windows app and its installer. Run in MSYS2 (UCRT64) on Windows, from the top folder:   bash win/build.sh
set -euo pipefail
VER=$(sed -n "s/^VERSION = '\([0-9.]*\)'.*/\1/p" src/kjt/main.py); test -n "$VER"
W=$PWD/build-win; rm -rf "$W"; A="$W/app"; mkdir -p "$A/app"
P=mingw-w64-ucrt-x86_64
pacman -S --needed --noconfirm --noprogressbar $P-{gcc,python,python-gobject,python-cairo,python-pillow,gtk4,libadwaita,librsvg,gstreamer,gst-plugins-base,gst-plugins-good,gst-plugins-bad,glib-networking,ca-certificates,adwaita-icon-theme,hicolor-icon-theme} > "$W/pacman.txt" 2>&1 || { tail -40 "$W/pacman.txt"; exit 1; }
pacman -Q | grep -E "$P-(gtk4|libadwaita|python|gstreamer|glib2|cairo|pango|fontconfig) "
glib-compile-schemas "$MINGW_PREFIX/share/glib-2.0/schemas"
python win/prune.py "$(cygpath -m "$MINGW_PREFIX")" "$(cygpath -m "$A/runtime")"
# the app itself: the very files of the Linux app
cp -r src/kjt "$A/app/kjt"; cp win/start.py "$A/app/"; mkdir -p "$A/app/fonts"
# the little pictures in the words (Noto Color Emoji, open font licence): the same as on Linux and Android
curl -fsSL -o "$A/app/fonts/NotoColorEmoji.ttf" https://raw.githubusercontent.com/googlefonts/noto-emoji/v2.051/fonts/NotoColorEmoji.ttf
echo "72a635cb3d2f3524c51620cdde406b217204e8a6a06c6a096ff8ed4b5fd6e27b  $A/app/fonts/NotoColorEmoji.ttf" | sha256sum -c -
curl -fsSL -o "$A/app/fonts/OFL-NotoColorEmoji.txt" https://raw.githubusercontent.com/googlefonts/noto-emoji/v2.051/fonts/LICENSE
 cp LICENSE NOTICE TRADEMARK.md "$A/app/"; cp LICENSE "$A/"; printf '%s' "$VER" > "$A/version.txt"
PYV=$(python -c 'import sys;print("%d.%d"%sys.version_info[:2])')
for d in "$A/runtime/lib/python$PYV" "$A/app/kjt"; do python -m compileall -q --invalidation-mode unchecked-hash "$(cygpath -m "$d")" || true; done
python - "$(cygpath -m "$W/app.ico")" <<'P'
import sys
from PIL import Image
Image.open('mac/icon-1024.png').convert('RGBA').save(sys.argv[1], sizes=[(s, s) for s in (16, 20, 24, 32, 40, 48, 64, 128, 256)])
P
V4=$(echo "$VER.0.0" | cut -d. -f1-4); cat > "$W/app.rc" <<R
#include <winver.h>
1 ICON "app.ico"
1 24 "app.manifest"
1 VERSIONINFO
FILEVERSION ${V4//./,}
PRODUCTVERSION ${V4//./,}
BEGIN
 BLOCK "StringFileInfo"
 BEGIN
  BLOCK "040904B0"
  BEGIN
   VALUE "CompanyName", "Knowing Jesus Today"
   VALUE "FileDescription", "KJT Bible Corner"
   VALUE "FileVersion", "$VER"
   VALUE "ProductName", "KJT Bible Corner"
   VALUE "ProductVersion", "$VER"
   VALUE "LegalCopyright", "(C) 2026-2027 The KJT team, Knowing Jesus Today"
  END
 END
 BLOCK "VarFileInfo"
 BEGIN
  VALUE "Translation", 0x0409, 0x04B0
 END
END
R
cat > "$W/app.manifest" <<R
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<assembly xmlns="urn:schemas-microsoft-com:asm.v1" manifestVersion="1.0"><compatibility xmlns="urn:schemas-microsoft-com:compatibility.v1"><application><supportedOS Id="{8e0f7a12-bfb3-4fe8-b9a5-48fd50a15a9a}"/></application></compatibility>
<application xmlns="urn:schemas-microsoft-com:asm.v3"><windowsSettings><dpiAwareness xmlns="http://schemas.microsoft.com/SMI/2016/WindowsSettings">PerMonitorV2</dpiAwareness><longPathAware xmlns="http://schemas.microsoft.com/SMI/2016/WindowsSettings">true</longPathAware></windowsSettings></application></assembly>
R
(cd "$W" && windres app.rc -O coff -o app.res)
gcc -O2 -Wall -municode -mwindows -static -DPYDLL="L\"libpython$PYV.dll\"" -o "$A/KJT Bible Corner.exe" win/launcher.c "$W/app.res"
du -sh "$A"/* "$A"/runtime/* | sort -h | tail -12
ISCC=$(ls "/c/Program Files (x86)/Inno Setup 6/ISCC.exe" "/c/Program Files/Inno Setup 6/ISCC.exe" 2>/dev/null | head -1 || true)
[ -n "$ISCC" ] || { /c/ProgramData/chocolatey/bin/choco install innosetup -y --no-progress > "$W/choco.txt"; ISCC="/c/Program Files (x86)/Inno Setup 6/ISCC.exe"; }
MSYS2_ARG_CONV_EXCL='*' "$ISCC" /Q "/DAPPVER=$VER" "/DSRC=$(cygpath -w "$A")" "/DOUT=$(cygpath -w "$W")" "$(cygpath -w win/setup.iss)"
ls -l "$W"/*.exe
if [ -n "${TEST_UPDATE:-}" ]; then   # only for the test: the same app as "99.0", to see an update take the old one's place
  mkdir -p "$W/new"; cp "$W/app.ico" "$W/new/"; printf 99.0 > "$A/version.txt"
  MSYS2_ARG_CONV_EXCL='*' "$ISCC" /Q /DAPPVER=99.0 /DFAST "/DSRC=$(cygpath -w "$A")" "/DOUT=$(cygpath -w "$W/new")" "$(cygpath -w win/setup.iss)"; printf '%s' "$VER" > "$A/version.txt"
fi
