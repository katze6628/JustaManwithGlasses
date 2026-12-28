#!/usr/bin/env bash
# Samen spelen uitproberen op 1 pc: opent twee vensters naast elkaar die met elkaar verbonden zijn. Links Jebbe (host), rechts Juan (gast).
#   ./samen_test.sh        de gewone open wijk (lichter, aangeraden)
#   ./samen_test.sh --hd   de HD-wijk, twee keer tegelijk: zwaar
cd "$(dirname "$(readlink -f "$0")")" || exit 1
S=./openwereld.sh; [ "$1" = "--hd" ] && S=./openwereld_hd.sh
"$S" --host --naam=Jebbe --karakter=jebbe --helft=links & A=$!
sleep 5
"$S" --verbind=127.0.0.1 --naam=Juan --karakter=juan --helft=rechts & B=$!
trap 'kill $A $B 2>/dev/null' INT TERM
echo "Links host, rechts gast. Esc maakt je muis los, klik dan in het andere venster. Ctrl+C hier sluit allebei."
wait
