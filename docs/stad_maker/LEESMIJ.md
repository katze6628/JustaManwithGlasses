# 1-op-1 kaart (30-12-2026) - werkaantekeningen
- haal.py/haal2.py/tiles.py/glb.py: ruwe data in ruw/ (k = Kampen+IJsselmuiden rd 188900,505900..193200,510300; z = Zwolle rd 198600,501700..204000,506400).
- node/dec.mjs meshopt -> geb1.py -> ruw/geb_{k,z}.pkl (LoD2.2 per BAG-pand in RD/NAP, 3 mm nauwkeurig).
- opp.py: oppervlak direct in Godot-formaat (RenderingServer surface), getest gelijk aan Godot.
- Plan-coordinaten: K x=rdx-190000, z=508100-rdy ; Z x=rdx-199700, z=2460+506400-rdy ; wereld x=plan+6000. Gezamenlijke ringweg z=2330.
- Nieuw bestandsformaat per vak 60x120: deel A (raster, botsdozen) en deel B (oppervlakken, ramen, spullen), los ingepakt; laden als nodig.
- Hoogte = NAP. Dek (bruggen/viaducten) is tweede laag.
- Overige: stemmen moeten kleiner (ogg) anders past zip niet in 400 MiB.

Volgorde: haal.py, haal2.py, tiles.py, glb.py, node/dec.mjs, ahn.py, lagen.py, raster.py, geb1.py, huis.py en daarna keten3.sh. De ruwe gegevens zitten niet in de repo.
