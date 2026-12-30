cd /home/claude/echt; set -e
if [ "$1" = raster ]; then python3 raster.py > ruw/raster.log 2>&1; fi
python3 net.py > ruw/net.log 2>&1
python3 vlak.py > ruw/vlak.log 2>&1
python3 spullen.py > ruw/spul.log 2>&1
python3 trein.py > ruw/trein.log 2>&1
python3 borden.py > ruw/borden.log 2>&1
python3 torens.py > ruw/borden.log 2>&1
python3 fiets.py > ruw/fiets.log 2>&1
python3 figplek.py > ruw/figplek.log 2>&1
python3 vakken.py > ruw/vak.log 2>&1
python3 pak.py ${2:-5} > ruw/pak.log 2>&1
python3 kaartje.py > ruw/kaart.log 2>&1
echo KETENKLAAR >> ruw/pak.log
