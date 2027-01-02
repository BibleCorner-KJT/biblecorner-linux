#!/bin/bash
# the robot: taps through every game and page on the engine of the Android app (Java is stricter with kinds than Python).
# bash robot/run.sh [languages] [steps] [seed]; S: every scene of the Living Atlas. N (two players) needs the local website.
cd "$(dirname "$0")" && J=../out/games.jar && T=$(mktemp -d) && javac -nowarn -d $T -cp $J M.java S.java 2>/dev/null
java -XX:-OmitStackTraceInFastThrow -cp $J:$T M "${1:-en}" "${2:-300}" "${3:-$RANDOM}" 2>/dev/null; java -cp $J:$T S 390 800 en 2>/dev/null | tail -3
rm -rf "$T"
