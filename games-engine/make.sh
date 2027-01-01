set -e
cd /home/claude/games; mkdir -p out
haxe -cp src kg.Main --macro "include('kg')" -dce no -python out/games.py
[ "$1" = py ] || haxe -cp src kg.Main --macro "include('kg')" -dce no -D android --jvm out/games.jar
[ "$1" = py ] || python3 strip.py out/games.jar

# 4.83: Android refuses the Java setting UNICODE_CHARACTER_CLASS (256), and then no game opens: "-D android" leaves it out. Never build without it.
[ "$1" = py ] || { ! javap -p -c -cp out/games.jar haxe.root.EReg 2>/dev/null | grep -q "sipush *256" || { echo "STOP: games.jar would crash on Android"; exit 1; }; }
