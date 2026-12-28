#!/usr/bin/env bash
# Samen spelen uitproberen op 1 pc: opent twee vensters naast elkaar die met elkaar verbonden zijn. Links Jebbe (host), rechts Juan (gast).
#   ./samen_test.sh          de lichte versie (aangeraden, want hij draait twee keer)
#   ./samen_test.sh --mooi   het volle beeld, twee keer tegelijk: zwaar
cd "$(dirname "$(readlink -f "$0")")" || exit 1
L=--licht; [ "$1" = "--mooi" ] || [ "$1" = "--hd" ] && L=
./spelen.sh $L --host --naam=Jebbe --karakter=jebbe --helft=links & A=$!
sleep 5
./spelen.sh $L --verbind=127.0.0.1 --naam=Juan --karakter=juan --helft=rechts & B=$!
trap 'kill $A $B 2>/dev/null' INT TERM
echo "Links host, rechts gast. Esc maakt je muis los, klik dan in het andere venster. Ctrl+C hier sluit allebei."
wait
