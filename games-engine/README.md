# The games and pages drawn by the app itself

One program in Haxe (`src/kg`), made into `games.py` for Linux and Mac and into `games.jar` for Android. No web page and no JavaScript.

- `make.sh` makes both (it needs Haxe 4.3 with hxpy and hxjava).
- `src/kg/Pen.hx` is what each app gives to the games: drawing, words, sounds and keeping. Linux and Mac: `src/kjt/native.py` with `gamepen.py`. Android: `Play.java`.
- The pictures, sounds and words are in `src/kjt/games`; Android gets the same files in `assets/play`.

The KJT team, Knowing Jesus Today. GPL-2.0-or-later.
