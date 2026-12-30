#!/bin/sh
# Baut die drei Pakete: Steam Deck, Windows ARM64, Windows x64. Lehnt sie ab, wenn Texturen im falschen Format oder gar nicht enthalten sind.
cd "$(dirname "$0")/.."; mkdir -p build/deck build/windows build/windows-x64; bad=0
one() { sh tools/godot.sh --headless --path . --export-release "$1" "$2" 2>&1 | grep -E '^(ERROR|SCRIPT)|Parse|rror:' | head -8
  pck="${2%.*}.pck"; [ -f "$pck" ] && [ -f "$2" ] || { echo "ABGELEHNT: $1 wurde nicht gebaut"; return 1; }
  # nur Bilder, die als VRAM-Textur eingelesen werden (compress/mode=2), brauchen S3TC
  w=$(grep -rl 'compress/mode=2' kunst --include='*.import' 2>/dev/null | wc -l); n=$(grep -aoE '[A-Za-z0-9_.-]+\.s3tc\.ctex' "$pck" | sort -u | wc -l)
  echo "$1: $n von $w VRAM-Texturen im Paket, $(du -m "$pck" | cut -f1) MB"; [ "$n" -ge "$w" ] || { echo "ABGELEHNT: Texturen fehlen"; return 1; }; }
one "Steam Deck" build/deck/Nethermost.x86_64 || bad=1
one "Windows ARM" build/windows/Nethermost.exe || bad=1
one "Windows x64" build/windows-x64/Nethermost.exe || bad=1
[ $bad -eq 0 ] || exit 1
sh tools/godot.sh --headless --path . --script res://tools/godot_lizenz.gd >/dev/null 2>&1; [ -s build/GODOT-LIZENZEN.txt ] || { echo "ABGELEHNT: Lizenztexte fehlen"; exit 1; }
cat kunst/schrift/*-OFL.txt > build/SCHRIFT-LIZENZEN.txt; python tools/notizen.py > build/NOTIZEN.md || exit 1
for d in deck windows windows-x64; do cp ANLEITUNG.md MANUAL.md LIZENZEN.md build/GODOT-LIZENZEN.txt build/SCHRIFT-LIZENZEN.txt "build/$d/"; done
# Windows kennt keine Ausfuehrrechte, deshalb setzt sie das Archiv
tar -C build --transform 's,^deck,Nethermost,' --owner=0 --group=0 --mode='u=rwX,go=rX' --exclude='*.x86_64' -cf build/v.tar deck
tar -C build --transform 's,^deck,Nethermost,' --owner=0 --group=0 --mode='0755' -rf build/v.tar deck/Nethermost.x86_64
gzip -c build/v.tar > build/Nethermost-SteamDeck.tar.gz & a=$!
python tools/packe_windows.py build/windows build/Nethermost-Windows-ARM64.zip & b=$!
python tools/packe_windows.py build/windows-x64 build/Nethermost-Windows-x64.zip & c=$!
wait $a || bad=1; wait $b || bad=1; wait $c || bad=1
rm -f build/v.tar; ls -l build/*.gz build/*.zip; exit $bad
