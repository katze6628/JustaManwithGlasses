# Just a Man with Glasses
<img width="1199" height="1312" alt="Untitled" src="https://github.com/user-attachments/assets/790ab19e-38e7-449a-a1f1-ee6491b4f631" />


You are not a superhero and not a master criminal. You are Jebbe, 25, and you are full.

A dark, melee-only, third-person fighting game made with **Godot 4.8**. No guns, no canned animations: every punch, stumble and fall is calculated on the spot. The in-game text is in Dutch.

*Nederlandse uitleg: zie [LEESMIJ.md](LEESMIJ.md).*

> **18+ content warning.** Extreme violence, gore, bodily humiliation, death, depression and dark thoughts. Contains screen distortion and ringing sounds; press **F3** for a calmer picture and sound.

## About the story

Jebbe's violence is **not** caused by his autism. It comes from years of overload, lack of sleep, chronic pain, depression, help that never arrives and a group that pushes him one time too many. Nothing the game shows is meant as a solution.

Violence is always the player's choice, never the goal. You can walk away, help someone up or let go until the very last moment.

If something in it is close to home, talking helps. In the Netherlands: [113.nl](https://www.113.nl) or call 0800-0113. Elsewhere: [findahelpline.com](https://findahelpline.com).

## Features

- Physical fighting: springs for impact, stepping feet, inverse kinematics, ragdolls and motion-captured punches
- Realistic human characters with wounds that stay where they were made
- X-ray view when bones break
- Belly, bladder and overload that work against you
- Five story nights, then endless nights with new people, each with a name and a life
- A knife you can take, kick away or leave, and people who react to it
- The day after: the same street, a wanted poster and a local paper about what you did
- A home between the nights: rest, listen to music, play games, or shop

## Play (Linux)

1. Download **Godot 4.8** (standard version, not .NET) from <https://godotengine.org/download/linux/>
2. Clone this repository or download it as a zip
3. Put `Godot_v4.8-stable_linux.x86_64` in the project folder
4. Run `bash spelen.sh`

**Windows:** download the zip from the [releases page](https://github.com/katze6628/JustaManwithGlasses/releases) and unpack it. No Godot needed. It has only been tested without graphics, under Wine. Windows may warn about an unknown publisher, because the file is not signed.

On macOS: open Godot 4.8, choose **Import**, select `project.godot` and press **F5**. This has not been tested.

## Test location: an open Dutch neighbourhood

A first look at the new visual direction, separate from the game. Start it with `./openwereld.sh`.

**Multiplayer on one computer:** `./samen_test.sh` opens two connected windows, host on the left and guest on the right. Add `--hd` for the HD version, which is heavy when run twice.

**HD version** of the same neighbourhood: `./openwereld_hd.sh`. `Esc` opens the menu with graphics and sound settings. `F4` measures what each effect costs on your graphics card and saves a table in the game folder. `./openwereld_hd.sh --oud-meten` measures the original scene for comparison.

![Main road by day](docs/dutch-street-day.jpg)
![Traffic on the roundabout](docs/dutch-roundabout-traffic.jpg)
![Residential street in the evening](docs/dutch-street-evening.jpg)

Cars drive around, give way and stop for you, but not if you jump out right in front of them.

Cyclists and locals are out and about too. Cyclists ring their bell if you stand on the cycle path.

![New car models](docs/dutch-street-new-cars.jpg)

![A wrecked hatchback beside a ditch](docs/dutch-street-wreck.jpg)

Walk up to a parked car and press `E` to drive it. Cars bend, tear and lose parts where they are hit. People can be hit too, and the injuries are medically plausible. Nothing in the game asks for that: you can always brake, and afterwards you can call 112 and stay.

| Key in the car | Action |
|---|---|
| `WASD` | accelerate, brake, steer |
| `Space` | handbrake |
| `B` | gearbox: automatic (default), manual without clutch, manual with clutch |
| `Shift` / `Ctrl` | shift up / down (manual without clutch) |
| `Shift` held, `1`-`5`, `N`, `R` | clutch, gears, neutral, reverse (manual with clutch) |
| `T` | start the engine after stalling |
| `H` / `C` / `Z` | horn / camera / slow motion |
| `E` | get out |

Cars in traffic have drivers. When one stands still, walk to the driver's door and press `E`. A locked door needs a broken window first (left mouse button). Afterwards the choice is yours: drive off, let them run, or keep hitting (left mouse button punches, right kicks, aim by looking). `E` next to the victim calls 112.

`F2` opens the first version of online play for two players. Setup and port forwarding are explained in [ONLINE.md](ONLINE.md) (Dutch).

`WASD` + mouse walk, `Shift` run, `T` afternoon / dusk / evening, `R` drizzle on or off, `F1` graphics level, `F3` speed info, `Esc` release mouse / quit.

## Controls

| Key | Action |
|---|---|
| W A S D + mouse | walk and look |
| Left mouse | quick punch, three in a row is a combo |
| Right mouse | heavy punch; uppercut after two hits |
| Shift | block; press just before the hit to parry |
| Space | dodge |
| E | grab, pick up the plank, struggle free |
| E / F near the knife | pick it up / kick it away |
| With the knife | left: quick cuts, right: long slash, forward + right: stab, **F: put it down, always** |
| Q | throw a full diaper |
| C (hold) | breathe: clears your head |
| H | headphones on or off |
| 1 2 3 | after the fight: help, take wallet, keep hitting |
| 4 5 6 7 | after the fight: pee, vomit, poop, make him say sorry |
| 8 / 9 / 0 | after the fight: break his arm / fingers / close his throat. Hold left mouse to do it, **let go to stop, always** |
| F1 / F2 / F3 | graphics quality / blood on or off / calmer picture and sound |
| Esc / F11 / F10 | pause / full screen / quit |

A controller works too.

## Project layout

| Path | What it is |
|---|---|
| `scripts/moves.gd` | all poses and punches |
| `scripts/fighter.gd` | the body: steps, impact, IK, ragdoll, wounds |
| `scripts/vijand.gd` | enemy behaviour |
| `scripts/nachten.gd` | nights, people and story text |
| `scripts/armbreuk.gd`, `vingers.gd`, `keel.gd` | the hands-on scenes, each with a way to stop |
| `scripts/mes.gd`, `buikwond.gd` | the knife and what it does |
| `scripts/dag.gd`, `tekening.gd`, `krant.gd` | the day after, the drawing, the newspaper |
| `scripts/kop.gd` | overload, belly and bladder |
| `scripts/thuis.gd` | home, shop and saving |
| `scripts/main.gd` | game flow, choices, camera |
| `scripts/wereld.gd` | locations, light and weather |
| `shaders/` | skin, cloth, hair, eyes and screen effects |
| `tests/` | automatic player and other tests |

Let the test player run the campaign: `bash spelen.sh --headless --fixed-fps 60 -- --bot='mix!*'`

## Roadmap

1. Better graphics
2. Two-player co-op, later more players
3. An open district and businesses to run

## Credits

Crash and injury model based on: K. Campbell (1974), crush energy as speed at impact = b0 + b1 x crush; [Otte & Haasper](https://pmc.ncbi.nlm.nih.gov/articles/PMC3217507/) on lower leg fractures from bumpers; AAA Foundation for Traffic Safety (2011) and Rosén & Sander (2009) on injury risk by impact speed; Injury Severity Score (Baker, 1974). Simplified for a game, not a forensic tool.

- Scanned brick, concrete, metal and night sky: [ambientCG](https://ambientcg.com) (CC0), reworked into Dutch materials
- Characters, clothes, hair and skin: [MakeHuman](https://github.com/makehumancommunity/makehuman) (CC0), textures via ara3d-data (CC0), edited
- Movement: the data used in this project was obtained from [mocap.cs.cmu.edu](http://mocap.cs.cmu.edu). The database was created with funding from NSF EIA-0196217. BVH conversion by Bruce Hahne / cgspeed
- Injury locations: Fliotsos et al. 2021 (PMC8240847) and Ngai et al. 2008
- Fracture patterns: Cirignaco et al. 2025 (Medicina 61, 1443)
- Forearm fracture: Pintar et al. 1998, Begeman et al. 1999, and Duma et al. (bending strength and order in which the bones break)
- Finger injuries: J Hand Surg Am 1981 (volar plate), StatPearls NBK545182 and PMC6081790 (phalanx fractures)
- Screams: Arnal et al. 2015 (roughness of the human scream)
- Sound, locations and props are generated for this game

The voices of the neighbours are made with [eSpeak NG](https://github.com/espeak-ng/espeak-ng) and heavily processed.
## 📚 Credits, bronnen en dankbetuigingen

### Botsings- en letselmodel

Het botsings- en letselmodel is gebaseerd op verschillende wetenschappelijke onderzoeken en publicaties:

- **K. Campbell (1974):** relatie tussen energieabsorptie bij vervorming (crush energy) en de impactsnelheid, volgens de formule `b0 + b1 × crush`.
- **Otte & Haasper:** onderzoek naar onderbeenfracturen veroorzaakt door autobumpers. [Publicatie](https://pmc.ncbi.nlm.nih.gov/articles/PMC3217507/)
- **AAA Foundation for Traffic Safety (2011)** en **Rosén & Sander (2009):** onderzoek naar het risico op letsel bij verschillende botssnelheden.
- **Injury Severity Score (ISS), Baker (1974):** gebruikt als basis voor de benadering van de ernst van letsel.

Dit model is vereenvoudigd en aangepast voor gebruik in een videogame. Het is uitsluitend bedoeld voor simulatie en entertainment en is nadrukkelijk geen forensisch, medisch of wetenschappelijk beoordelingsinstrument.

### Gebruikte assets en databronnen

- **Baksteen-, beton-, metaal- en nachtluchttexturen:** afkomstig van [ambientCG](https://ambientcg.com) (CC0). Deze materialen zijn bewerkt en aangepast om bij de Nederlandse omgeving van de game te passen.
- **Personages, kleding, haar en huid:** gegenereerd met [MakeHuman](https://github.com/makehumancommunity/makehuman) (CC0). De gebruikte texturen zijn afkomstig van ara3d-data (CC0) en vervolgens aangepast.
- **Bewegingsdata (motion capture):** afkomstig van de [Carnegie Mellon University Motion Capture Database](http://mocap.cs.cmu.edu). De database is ontwikkeld met financiële ondersteuning van NSF-subsidie EIA-0196217. De BVH-conversie is uitgevoerd door Bruce Hahne / cgspeed.

### Wetenschappelijke bronnen voor letselsimulatie

De volgende publicaties zijn gebruikt als referentie voor de ontwikkeling van verschillende letsel- en fractuursimulaties:

- **Letsellocaties:** Fliotsos et al. (2021), PMC8240847, en Ngai et al. (2008).
- **Fractuurpatronen:** Cirignaco et al. (2025), *Medicina*, 61, 1443.
- **Onderarmfracturen:** Pintar et al. (1998), Begeman et al. (1999) en Duma et al. Deze onderzoeken zijn gebruikt als referentie voor buigsterkte en de volgorde waarin botten kunnen breken.
- **Vingerletsel:** *Journal of Hand Surgery American* (1981), met betrekking tot volaire plaatletsels, en StatPearls NBK545182 en PMC6081790 voor informatie over vingerkootjesfracturen.

### Geluid en stemmen

- **Schreeuwgeluiden:** gebaseerd op het onderzoek van Arnal et al. (2015) naar de ruwheid en akoestische eigenschappen van menselijke schreeuwen.
- **Omgevingsgeluiden, locaties en props:** speciaal gegenereerd voor dit gameproject.
- **Stemmen van buurtbewoners:** gegenereerd met [eSpeak NG](https://github.com/espeak-ng/espeak-ng) en vervolgens uitgebreid bewerkt en verwerkt voor gebruik in de game.

### Licenties en gebruik

De genoemde externe bronnen en assets blijven onder hun respectievelijke licenties vallen. De licentievoorwaarden van afzonderlijke bronnen en eventuele aanvullende assets zijn van toepassing.

Wetenschappelijke publicaties worden vermeld als inspiratie en referentiemateriaal voor vereenvoudigde gamesimulaties. De aanwezigheid van deze bronnen betekent niet dat de game wetenschappelijk gevalideerd is.
