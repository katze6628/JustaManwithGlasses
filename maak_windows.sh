#!/usr/bin/env bash
# Maakt de Windows-versie als zip. Met --github ook meteen een release erbij (gh moet zijn ingelogd en de commit gepusht).
#   GODOT=/pad/naar/godot ./maak_windows.sh [--github]      resultaat in ${UIT:-../windows}
set -e; cd "$(dirname "$(readlink -f "$0")")"
G=${GODOT:-godot}; U=${UIT:-../windows}; V=$(sed -n 's/^config\/version="\(.*\)"/\1/p' project.godot); D="$U/JustAManWithGlasses-$V"; Z="$U/JustAManWithGlasses-$V-windows.zip"
rm -rf "$D" "$Z"; mkdir -p "$D"; D=$(readlink -f "$D"); Z="$(readlink -f "$U")/$(basename "$Z")"
"$G" --headless --path . --export-release "Windows" "$D/JustAManWithGlasses.exe"
[ -s "$D/JustAManWithGlasses.exe" ] || { echo "Exporteren mislukt."; exit 1; }
printf '@echo off\r\nstart "" "%%~dp0JustAManWithGlasses.exe" -- --wijk\r\n' > "$D/Open wijk.bat"
printf '@echo off\r\nstart "" "%%~dp0JustAManWithGlasses.exe" -- --wijk-hd\r\n' > "$D/Open wijk HD.bat"
printf '@echo off\r\nstart "" "%%~dp0JustAManWithGlasses.exe" -- --wijk --host --naam=Jebbe --karakter=jebbe --helft=links\r\ntimeout /t 5 /nobreak >nul\r\nstart "" "%%~dp0JustAManWithGlasses.exe" -- --wijk --verbind=127.0.0.1 --naam=Juan --karakter=juan --helft=rechts\r\n' > "$D/Samen testen.bat"
printf 'Just a Man with Glasses %s (testversie)\r\n\r\nPak eerst de hele zip uit.\r\n\r\nJustAManWithGlasses.exe   het spel\r\nOpen wijk.bat             de open wijk met auto'"'"'s\r\nOpen wijk HD.bat          dezelfde wijk met de nieuwe graphics (zwaarder)\r\nSamen testen.bat          twee vensters naast elkaar om samen spelen te proberen\r\n\r\nEsc opent het menu met beeld, geluid en besturing.\r\nWindows kan waarschuwen dat de maker onbekend is, omdat het bestand niet ondertekend is.\r\nNodig: 64-bits Windows 10 of 11 en een videokaart met Vulkan.\r\n' "$V" > "$D/LEESMIJ.txt"
(cd "$U" && zip -qr -9 "$Z" "$(basename "$D")"); ls -la "$Z"
if [ "$1" = "--github" ]; then
	awk -v v="## $V" 'index($0,v)==1{a=1;next} /^## /{a=0} a' CHANGELOG.md > "$U/notities.md"
	gh release create "v$V-test" "$Z" --title "$V-test" --notes-file "$U/notities.md" --prerelease --target "$(git rev-parse HEAD)"
fi
