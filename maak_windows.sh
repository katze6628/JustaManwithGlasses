#!/usr/bin/env bash
# Maakt de Windows-versie als zip. Met --github ook meteen een release erbij (gh moet zijn ingelogd en de commit gepusht).
#   GODOT=/pad/naar/godot ./maak_windows.sh [--github]      resultaat in ${UIT:-../windows}
set -e; cd "$(dirname "$(readlink -f "$0")")"
G=${GODOT:-godot}; U=${UIT:-../windows}; V=$(sed -n 's/^config\/version="\(.*\)"/\1/p' project.godot); D="$U/DeManMetDeBril-$V"; Z="$U/DeManMetDeBril-$V-windows.zip"
rm -rf "$D" "$Z"; mkdir -p "$D"; D=$(readlink -f "$D"); Z="$(readlink -f "$U")/$(basename "$Z")"
"$G" --headless --path . --export-release "Windows" "$D/DeManMetDeBril.exe"
[ -s "$D/DeManMetDeBril.exe" ] || { echo "Exporteren mislukt."; exit 1; }
printf '@echo off\r\nstart "" "%%~dp0DeManMetDeBril.exe" -- --licht\r\n' > "$D/Lichte versie.bat"
printf '@echo off\r\nstart "" "%%~dp0DeManMetDeBril.exe" -- --licht --host --naam=Jebbe --karakter=jebbe --helft=links\r\ntimeout /t 5 /nobreak >nul\r\nstart "" "%%~dp0DeManMetDeBril.exe" -- --licht --verbind=127.0.0.1 --naam=Juan --karakter=juan --helft=rechts\r\n' > "$D/Samen testen.bat"
printf 'DE MAN MET DE BRIL %s (pre-alpha)\r\n\r\nPak eerst de hele zip uit.\r\n\r\nDeManMetDeBril.exe    het spel\r\nLichte versie.bat     voor een zwakkere videokaart\r\nSamen testen.bat      twee vensters naast elkaar om samen spelen te proberen\r\n\r\nEsc opent het menu met beeld, geluid en besturing. M opent de kaart.\r\nWindows kan waarschuwen dat de maker onbekend is, omdat het bestand niet ondertekend is.\r\nNodig: 64-bits Windows 10 of 11 en een videokaart met Vulkan.\r\nVoor 18+.\r\n' "$V" > "$D/LEESMIJ.txt"
(cd "$U" && zip -qr -9 "$Z" "$(basename "$D")"); ls -la "$Z"
if [ "$1" = "--github" ]; then
	awk -v v="## $V" 'index($0,v)==1{a=1;next} /^## /{a=0} a' CHANGELOG.md > "$U/notities.md"
	gh release create "v$V-pre-alpha" "$Z" --title "$V-pre-alpha" --notes-file "$U/notities.md" --prerelease --target "$(git rev-parse HEAD)"
fi
