# Just a Man with Glasses

Je bent geen superheld en geen supercrimineel. Je bent Jebbe, 25, en je zit vol.

Versie 0.6: echte mensen, het verhaal van Jebbe, overprikkeling die je voelt, en na nacht 5 houdt het niet op. Voor 18+.
Je voortgang wordt na elke nacht vanzelf bewaard.

Over het verhaal: Jebbes geweld komt niet door zijn autisme. Het komt door jaren overbelasting, slaaptekort, pijn, somberheid, hulp die uitblijft en een groep die hem uitdaagt. Herken je iets van hem bij jezelf en is het zwaar? Praten helpt: 113.nl of bel 0800-0113.

## Spelen op Linux

1. Download **Godot 4.8** (gewone versie, niet .NET) op https://godotengine.org/download/linux/
2. Pak de zip uit en zet `Godot_v4.8-stable_linux.x86_64` in deze map.
3. Open een terminal in deze map en typ `bash spelen.sh`

Zelf aanpassen: start Godot, kies **Importeren**, wijs `project.godot` aan en druk op **F5**.

## Testlocatie: open Nederlandse wijk

Er rijdt verkeer dat voorrang geeft en voor je stopt, maar niet als je er vlak voor springt. Los van het spel. Start met `./openwereld.sh`. Er zijn fietsers en buurtbewoners. Sta je op het fietspad, dan bellen ze. `WASD` + muis lopen, `Shift` rennen, `T` middag / schemer / avond, `R` motregen aan of uit, `F1` kwaliteit, `F3` snelheid tonen, `Esc` muis los / stoppen.

**Rijden.** Loop naar een geparkeerde auto en druk op `E`.

| Toets in de auto | Actie |
|---|---|
| W A S D | gas, rem, sturen (stilstaan en dan S = achteruit bij de automaat) |
| Spatie | handrem |
| B | versnellingsbak: automaat (standaard), schakelen zonder koppeling, schakelen met koppeling |
| Shift / Ctrl | op / terug, bij schakelen zonder koppeling |
| Shift ingedrukt | koppeling, bij schakelen met koppeling |
| 1 t/m 5, N, R | versnelling, vrij, achteruit |
| T | motor starten als hij is afgeslagen |
| H / C / Z | toeter / camera / vertraagd beeld |
| E | uitstappen (eerst stoppen) |

**Auto stelen.** In elke rijdende auto zit iemand. Staat de auto stil (ga er even voor staan), loop dan naar het portier van de bestuurder en druk op `E`. Zit de deur op slot, sla dan eerst met de linkermuisknop de ruit in. Daarna kies je zelf: wegrijden, laten gaan of toetakelen (linkermuis slaan, rechtermuis trappen, mikken door te kijken). Ophouden en 112 bellen kan altijd.

Na een aanrijding kies je zelf: `E` bij het slachtoffer belt 112, of je loopt weg.

**Samen spelen.** `F2`. Uitleg over hosten en port forwarding staat in ONLINE.md.

## Windows

De eerste Windows-versie maak je met `godot --headless --export-release Windows JustAManWithGlasses.exe`. De testlocatie start je daar met `JustAManWithGlasses.exe -- --wijk`.

## Besturing

| Toets | Actie |
|---|---|
| W A S D + muis | lopen en kijken |
| Linkermuis | snelle klap, 3x achter elkaar is een combo |
| Rechtermuis | zware klap; na 2 rake klappen een opstoot |
| Shift | blokken; net voor de klap indrukken is pareren |
| Spatie | ontwijken |
| E | vastgrijpen, plank oprapen, loskomen als je vastzit |
| E / F bij het mes | pakken / wegschoppen |
| Met het mes | links snijden, rechts een lange haal, vooruit + rechts steken, **F: neerleggen, dat kan altijd** |
| Q | volle luier gooien: hij kotst en valt om |
| In een greep | links = knietje, rechts + looprichting = gooien |
| 1 2 3 | na het gevecht: helpen, portemonnee, blijven slaan |
| 4 5 6 | na het gevecht: plassen, kotsen, poepen |
| 7 | na het poepen: laat hem sorry zeggen |
| 8 / 9 / 0 | na het gevecht: arm breken / vingers breken / keel dichtdrukken. Linkermuis vasthouden is doorgaan, **loslaten is altijd stoppen** |
| C (vasthouden) | ademen: je hoofd wordt rustiger |
| H | koptelefoon op of af (12 seconden per nacht, 24 na een avond muziek) |
| 1 2 3 in het begin | kiezen in de weken ervoor |
| F3 | rustiger beeld en geluid: minder trillen, flitsen en piepen |
| F2 | bloed en verwondingen aan/uit |
| Esc / F1 / F11 / F10 | pauze / kwaliteit / volledig scherm / afsluiten |
| R / N | deze nacht opnieuw / helemaal opnieuw (in pauze) |

Uitgeslagen tanden raap je op door eroverheen te lopen. Thuis verkoop je ze aan tandarts Wim.

Een controller werkt ook: X/Y slaan, A ontwijken, B grijpen, linkertrekker blokken, RB luier, linkerstick indrukken ademen, Back koptelefoon.

## Waar staat wat

- `scripts/moves.gd`: alle houdingen en klappen. **Begin hier** als je het vechten wilt aanpassen.
- `scripts/fighter.gd`: het lichaam (stappen, impact, IK, ragdoll)
- `scripts/vijand.gd`: gedrag van Kevin en Joost
- `scripts/nachten.gd`: alle nachten, vijanden en teksten. **Hier voeg je zelf mensen of nachten toe.**
- `scripts/thuis.gd`: winkel, moeder en opslaan
- `scripts/main.gd`: verloop, keuzes, camera, geluid bij klappen
- `scripts/wereld.gd`: alle locaties, licht en weer
- `tests/bot.gd`: speelt het spel automatisch door: `bash spelen.sh --headless --fixed-fps 60 -- --bot='mix!*'` (hele campagne), of met `--nacht=3` vanaf nacht 3

- `scripts/armbreuk.gd`, `vingers.gd`, `keel.gd`: de scènes die je zelf doet, met altijd een uitweg
- `scripts/kop.gd`: wat er in Jebbe gebeurt: prikkels, buik en blaas
- `shaders/lijf.gdshaderinc`: blauwe plekken, wonden en bloed; `huid` en `stof` gebruiken die
- `assets/mens/`: de mensen; `assets/tx/`: huid, kleding en haar
- `tests/studio.tscn`: bekijk elke beweging beeld voor beeld
- `assets/mocap.res`: echte bokser-opnames

Engelse uitleg: zie README.md

## Uitgangspunt

Geweld is altijd een keuze van de speler, nooit het doel. Je kunt weglopen, helpen en loslaten tot het laatste moment.

## Bronnen

- Gescande baksteen, beton, metaal en nachtlucht: ambientCG (CC0), omgewerkt tot Nederlandse materialen
- Mensen, kleding, haar en huid: MakeHuman (CC0), texturen via ara3d-data (CC0), bewerkt en aangepast
- Bewegingen: The data used in this project was obtained from mocap.cs.cmu.edu. The database was created with funding from NSF EIA-0196217. (BVH-omzetting: Bruce Hahne / cgspeed)
- Plek van verwondingen: Fliotsos e.a. 2021 (PMC8240847) en Ngai e.a. 2008 over vechtsportletsels
- Armbreuk: Pintar e.a. 1998, Begeman e.a. 1999 en Duma e.a. (hoe sterk een onderarm is, welk bot eerst breekt)
- Vingers: J Hand Surg Am 1981, StatPearls NBK545182, PMC6081790
- Buikwond: patientenreeksen over uitpuilende organen na steekwonden (PubMed 10528593 en 19023617)
- Gil: Arnal e.a. 2015
- Breuken in het rontgenbeeld: Cirignaco e.a. 2025 (Medicina 61, 1443)

## Hierna

1. Mooiere beelden: echte materialen, licht, haar en huid
2. Tweede speler (de besturing zit al los van het lichaam, in `wil`)
3. Een wijk om rond te lopen, auto's
4. Bedrijven kopen en de oneindige stad
