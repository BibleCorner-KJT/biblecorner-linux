# KJT Bible Corner™

*by Knowing Jesus Today*

The Holy Bible, the Church Fathers, the Bible Dictionary and the Bible Maps of
[knowingjesus.today](https://knowingjesus.today), in an app of its own that works without the internet. For Android, Linux computers, Linux phones, Windows and Mac.

- **The Holy Bible**: many Bibles, the app in 24 languages, search, two Bibles side by side, listening, highlights, notes and Study Pads.
- **The Church Fathers** beside every chapter, and their writings to read like books.
- **Bible Dictionary**: names, places, the Apostles, the Fathers, and every place of the maps.
- **Living Atlas**: the peoples and kingdoms of the Bible lands on a map that moves through time, from 3000 BC to today.
- **Bible Maps**: the land in its real colours, every place of Scripture, and story maps (Abraham, the Exodus, the Twelve Tribes, St Paul ...).
- **Today with God**: the verse of the day, the feast, the fast, the saints and the day's readings.
- **Prayer**: the daily prayers, the hymns of Christmas and Pascha, and a prayer board.
- **And more**: You Today, the alphabet, measures and money, games, churches near you.
- **My KJT**: sign in to keep your study in step with the website and KJT Bible Corner on your phone.

The Android app's source is here too, in [android/](android/) (same licence).

Made with Python, GTK 4 and libadwaita. Fits screens from 340 pixels wide.

| | |
|---|---|
| ![The Holy Bible with the Church Fathers](screenshots/reader.png) | ![Today with God](screenshots/today.png) |
| ![The Living Atlas](screenshots/atlas.png) | ![The Bible Maps](screenshots/maps.png) |
| ![The Church Fathers](screenshots/fathers.png) | ![The Bible Study Journey](screenshots/study.png) |

## Install

**Easiest:** open the [Releases](../../releases) page, download `knowing-jesus-today.flatpak`, double-click it and press **Install**.

**Build it yourself:** `bash build.sh` (needs Flatpak; it fetches the GNOME runtime from Flathub).

**Try it without installing** (Fedora: `sudo dnf install python3-gobject gtk4 libadwaita`):
`KJT_LIB=src python3 src/kjt-app`

## The real app, and copies

The real KJT Bible Corner™ comes only from [knowingjesus.today](https://knowingjesus.today) (and our Bible website
[biblecorner.com](https://biblecorner.com)) and from [github.com/BibleCorner-KJT](https://github.com/BibleCorner-KJT).

Every Android file is signed with the same certificate. Its public SHA-256 fingerprint is

`98:59:A7:5D:2F:2D:76:1B:CA:5A:8F:E3:33:14:26:C8:14:BC:FE:66:FE:11:C2:80:A7:11:98:6A:6D:EE:61:9E`

The Android app looks at its own signature: **Settings › About** says "Genuine: signed by the KJT team", or warns you.

The code is free for everybody under the GPL. The names KJT, Knowing Jesus Today and KJT Bible Corner, and the icon,
are not: a changed version needs its own name and icon. See [TRADEMARK.md](TRADEMARK.md). Found a weakness?
See [SECURITY.md](SECURITY.md).

## Licence

Copyright (C) 2026 The KJT team, Knowing Jesus Today. Licence: GPL-2.0-or-later (see [LICENSE](LICENSE)).

**The code is free to use. The KJT names and logos are not.** See [TRADEMARK.md](TRADEMARK.md).

Texts, translations, icons, music, pictures and data from others keep their own licences. Everyone whose work is in the app is listed in [NOTICE](NOTICE).
