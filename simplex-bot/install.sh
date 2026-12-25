#!/bin/bash
# Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE.
# Bible Corner – KJT on SimpleX: installs the bot on this computer or server and keeps it running.
# Needs podman and git (Fedora Silverblue and Kinoite have both). Run it again to update the bot.
set -euo pipefail
REPO=https://github.com/BibleCorner-KJT/biblecorner-linux
D="$HOME/.local/share/bible-corner-bot"
U="$HOME/.config/systemd/user"
HOUR="${MORNING_HOUR:-7}"
for t in podman git; do command -v $t >/dev/null || { echo "Please install $t first."; exit 1; }; done
mkdir -p "$D/data" "$U"

echo "1/4 The bot"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd || true)"
if [ -n "$HERE" ] && [ -f "$HERE/bot.js" ]; then rm -rf "$D/src"; mkdir -p "$D/src"; cp "$HERE"/{package.json,bible.js,words.js,bot.js,test.js,Containerfile} "$D/src/"
else rm -rf "$D/repo"; git clone -q --depth 1 --filter=blob:none --sparse "$REPO" "$D/repo"; git -C "$D/repo" sparse-checkout set simplex-bot; rm -rf "$D/src"; cp -r "$D/repo/simplex-bot" "$D/src"; rm -rf "$D/repo"; fi

echo "2/4 The Bibles and the Church calendar (about 15 MB)"
if [ ! -d "$D/pack/.git" ]; then
  git clone -q --depth 1 --filter=blob:none --no-checkout -b pack "$REPO" "$D/pack"
  git -C "$D/pack" sparse-checkout set --no-cone /info.json /today/ /bibles/
  git -C "$D/pack" checkout -q pack
else git -C "$D/pack" fetch -q --depth 1 origin pack && git -C "$D/pack" reset -q --hard FETCH_HEAD; fi

echo "3/4 The container (a few minutes the first time)"
podman build -q -t bible-corner-bot "$D/src" >/dev/null

echo "4/4 Running it now and at every start"
TZ_HERE="$(timedatectl show -p Timezone --value 2>/dev/null || echo UTC)"
cat > "$U/bible-corner-bot.service" <<EOF
[Unit]
Description=Bible Corner – KJT on SimpleX
Wants=network-online.target
After=network-online.target

[Service]
ExecStartPre=-/usr/bin/podman rm -f bible-corner-bot
ExecStart=/usr/bin/podman run --rm --name bible-corner-bot --userns=keep-id -v "$D/data:/data:Z" -v "$D/pack:/pack:ro,Z" -e TZ=$TZ_HERE -e MORNING_HOUR=$HOUR localhost/bible-corner-bot
ExecStop=/usr/bin/podman stop -t 10 bible-corner-bot
Restart=always
RestartSec=30

[Install]
WantedBy=default.target
EOF
cat > "$U/bible-corner-bot-pack.service" <<EOF
[Unit]
Description=Bible Corner – KJT on SimpleX: new Bibles and calendar days

[Service]
Type=oneshot
ExecStart=/bin/sh -c 'git -C "$D/pack" fetch -q --depth 1 origin pack && git -C "$D/pack" reset -q --hard FETCH_HEAD'
EOF
cat > "$U/bible-corner-bot-pack.timer" <<EOF
[Unit]
Description=Bible Corner – KJT on SimpleX: weekly update of the Bibles and calendar

[Timer]
OnCalendar=Sun 03:00
Persistent=true

[Install]
WantedBy=timers.target
EOF
systemctl --user daemon-reload
systemctl --user enable -q --now bible-corner-bot-pack.timer
systemctl --user enable -q bible-corner-bot.service
systemctl --user restart bible-corner-bot.service
loginctl enable-linger "$USER" 2>/dev/null || true   # keeps it running when nobody is logged in

echo -n "Waiting for the bot's address"
for i in $(seq 1 90); do [ -s "$D/data/address.txt" ] && break; echo -n .; sleep 2; done; echo
if [ -s "$D/data/address.txt" ]; then
  echo; echo "Done. The bot's address (open it in SimpleX, or share it):"; echo; cat "$D/data/address.txt"
else
  echo "The bot is starting. Its address will be in: $D/data/address.txt"
  echo "To see what it is doing:  journalctl --user -u bible-corner-bot -f"
fi
