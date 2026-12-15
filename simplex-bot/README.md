# Bible Corner – KJT on SimpleX

A SimpleX contact anyone can talk to, in English, Arabic, Greek, Russian, Spanish, French, Hindi, Tagalog and Chinese.

- Send a Bible reference and it sends the passage: `John 3:16`, `Psalm 23`, `1 Cor 13:4-8`, `Иоанн 3:16`, `يوحنا 3:16`, `Κατά Ιωάννην 3:16`, `约翰福音3:16`.
- `/today`: the day in the Orthodox Church (feast, saints, fast, readings) and the verse of the day.
- `/morning`: the same message every morning. Send it again to stop.
- `/lang fr`: the language and Bible of the replies.
- In a group it answers only commands (`/v John 3:16`, `/today`) and never plain messages.

The Bibles and the calendar come from the apps' offline pack, which is the branch `pack` of this repository and is updated weekly. The bot never calls the website.

It keeps only one thing for each contact: the language chosen, and whether the morning message is on. No message is stored.

## Install (Linux, needs podman and git)

```
curl -fsSL https://raw.githubusercontent.com/BibleCorner-KJT/biblecorner-linux/main/simplex-bot/install.sh | bash
```

The installer:
- builds a small container;
- runs it now and every time the computer starts, even when nobody is logged in;
- updates the Bibles and the calendar every Sunday;
- prints the bot's address, which is also kept in `~/.local/share/bible-corner-bot/data/address.txt`.

Run the same command again to update the bot.

- See what it is doing: `journalctl --user -u bible-corner-bot -f`
- Stop it: `systemctl --user disable --now bible-corner-bot`
- Morning hour (default 7): `MORNING_HOUR=6 bash install.sh`

Back up `~/.local/share/bible-corner-bot/data`, because it holds the bot's identity and contacts. If it is lost, the bot gets a new address.

## Check without SimpleX

```
npm install && node test.js /path/to/pack
```

Uses the official SimpleX bot library ([simplex-chat on npm](https://www.npmjs.com/package/simplex-chat)), AGPL-3.0.
