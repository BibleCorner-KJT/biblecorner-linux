set -e
cd /home/claude/games; mkdir -p out
haxe -cp src kg.Main --macro "include('kg')" -dce no -python out/games.py
[ "$1" = py ] || haxe -cp src kg.Main --macro "include('kg')" -dce no --jvm out/games.jar
[ "$1" = py ] || python3 strip.py out/games.jar
