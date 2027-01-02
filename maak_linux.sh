#!/usr/bin/env bash
# Maakt de Linux-versie als zip. Met --github ook meteen een release erbij (gh moet zijn ingelogd en de commit gepusht).
#   GODOT=/pad/naar/godot ./maak_linux.sh [--github]      resultaat in ${UIT:-../linux}
set -e; cd "$(dirname "$(readlink -f "$0")")"
G=${GODOT:-godot}; U=${UIT:-../linux}; V=$(sed -n 's/^config\/version="\(.*\)"/\1/p' project.godot); D="$U/DeManMetDeBril-$V"; Z="$U/DeManMetDeBril-$V-linux.zip"
rm -rf "$D" "$Z"; mkdir -p "$D"; D=$(readlink -f "$D"); Z="$(readlink -f "$U")/$(basename "$Z")"
"$G" --headless --path . --export-release "Linux" "$D/DeManMetDeBril.x86_64"
[ -s "$D/DeManMetDeBril.x86_64" ] || { echo "Exporteren mislukt."; exit 1; }
chmod +x "$D/DeManMetDeBril.x86_64"
printf '#!/usr/bin/env bash\ncd "$(dirname "$0")" && ./DeManMetDeBril.x86_64 -- --licht\n' > "$D/Lichte versie.sh"
printf '#!/usr/bin/env bash\ncd "$(dirname "$0")"\n./DeManMetDeBril.x86_64 -- --licht --host --naam=Jebbe --karakter=jebbe --helft=links &\nsleep 5\n./DeManMetDeBril.x86_64 -- --licht --verbind=127.0.0.1 --naam=Juan --karakter=juan --helft=rechts\n' > "$D/Samen testen.sh"
chmod +x "$D/Lichte versie.sh" "$D/Samen testen.sh"
printf 'DE MAN MET DE BRIL %s (pre-alpha)\n\nPak eerst de hele zip uit.\n\nDeManMetDeBril.x86_64  het spel\nLichte versie.sh        voor een zwakkere videokaart\nSamen testen.sh         twee vensters naast elkaar om samen spelen te proberen\n\nEsc opent het menu met beeld, geluid en besturing. M opent de kaart.\nNodig: 64-bits Linux met een videokaart met Vulkan.\nVoor 18+.\n' "$V" > "$D/LEESMIJ.txt"
(cd "$U" && zip -qr -9 "$Z" "$(basename "$D")"); ls -la "$Z"
if [ "$1" = "--github" ]; then
	awk -v v="## $V" 'index($0,v)==1{a=1;next} /^## /{a=0} a' CHANGELOG.md > "$U/notities.md"
	gh release create "v$V-pre-alpha" "$Z" --title "$V-pre-alpha" --notes-file "$U/notities.md" --prerelease --target "$(git rev-parse HEAD)"
fi
