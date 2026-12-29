#!/usr/bin/env bash
# Start De Man met de Bril. Zoekt Godot 4 in deze map, in Downloads en op je systeem.
#   ./spelen.sh                    het spel
#   ./spelen.sh --licht            lichtere versie, voor een zwakkere videokaart
#   ./spelen.sh --host             samen spelen: zelf hosten
#   ./spelen.sh --verbind=ADRES    samen spelen: verbinden met de ander
#   ./spelen.sh --meting           meten wat elk effect kost op jouw videokaart
[ "$1" = "--" ] && shift
cd "$(dirname "$(readlink -f "$0")")" || exit 1
for g in ./Godot_v4*linux.x86_64 ./godot "$HOME"/Downloads/Godot_v4*linux.x86_64 "$HOME"/Downloads/Godot_v4*/Godot_v4*linux.x86_64 "$(command -v godot4)" "$(command -v godot)"; do
	if [ -f "$g" ] && file -b "$g" 2>/dev/null | grep -q ELF || { [ -f "$g" ] && [ -x "$g" ]; }; then
		[ -x "$g" ] || chmod +x "$g"
		echo "Godot gevonden: $g"
		# Eerste keer, of na een update: letters en krantenfoto's klaarzetten. Duurt een paar tellen
		merk=.godot/klaar-$(sed -n 's/^config\/version="\(.*\)"/\1/p' project.godot)
		if [ ! -f "$merk" ]; then echo "Even klaarzetten ..."; "$g" --headless --path . --import >/dev/null 2>&1 && touch "$merk"; fi
		exec "$g" --path . ${1:+--} "$@"
	fi
done
if command -v flatpak >/dev/null && flatpak info org.godotengine.Godot >/dev/null 2>&1; then
	exec flatpak run org.godotengine.Godot --path "$PWD" ${1:+--} "$@"
fi
echo "Godot 4.8 niet gevonden."
echo "Download het op https://godotengine.org/download/linux/ , pak het uit"
echo "en zet het bestand Godot_v4.8-stable_linux.x86_64 in: $PWD"
exit 1
