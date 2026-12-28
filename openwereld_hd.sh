#!/usr/bin/env bash
# Start de HD-testscene: dezelfde wijk met nieuw beeld. Meten: ./openwereld_hd.sh --meting   De oude scene meten: ./openwereld_hd.sh --oud-meten Zoekt Godot 4 in deze map, in Downloads en op je systeem.
[ "$1" = "--" ] && shift
SCENE=res://hd/open_wereld_hd.tscn; [ "$1" = "--oud-meten" ] && { shift; SCENE=res://hd/meting_oud.tscn; set -- --sluit "$@"; }
cd "$(dirname "$(readlink -f "$0")")" || exit 1
for g in ./Godot_v4*linux.x86_64 ./godot "$HOME"/Downloads/Godot_v4*linux.x86_64 "$HOME"/Downloads/Godot_v4*/Godot_v4*linux.x86_64 "$(command -v godot4)" "$(command -v godot)"; do
	if [ -f "$g" ] && file -b "$g" 2>/dev/null | grep -q ELF || { [ -f "$g" ] && [ -x "$g" ]; }; then
		[ -x "$g" ] || chmod +x "$g"
		echo "Godot gevonden: $g"
		exec "$g" --path . "$SCENE" ${1:+--} "$@"
	fi
done
if command -v flatpak >/dev/null && flatpak info org.godotengine.Godot >/dev/null 2>&1; then
	exec flatpak run org.godotengine.Godot --path "$PWD" "$SCENE" ${1:+--} "$@"
fi
echo "Godot 4.8 niet gevonden."
echo "Download het op https://godotengine.org/download/linux/ , pak het uit"
echo "en zet het bestand Godot_v4.8-stable_linux.x86_64 in: $PWD"
exit 1
