extends RefCounted
## Een dag in de wijk: klok, stand van de zon boven Nederland, bewolking, regen en opdrogen.
## Alles volgt uit "uur", "dag" en "weer", zodat twee spelers precies dezelfde lucht zien.
const DUUR := 48.0 * 60.0                    # een etmaal duurt 48 minuten
const BREED := .911; const DECL := -.075     # 52,2 graden noord, begin oktober
const VAST := [13.5, 19.05, 22.5]            # middag, schemer, avond uit het menu
var uur := 10.2; var dag := 0; var zaad := 0.0; var spoel := 0.0; var loopt := true
var weer := -1                               # -1 gaat vanzelf, 0 helder, 1 half bewolkt, 2 grijs, 3 regen
var wolk := .45; var nat := 0.0; var vocht := 0.0; var gat := 1.0
func tik(dt: float) -> void:
	var stap := dt * 24.0 / DUUR if loopt else 0.0
	if spoel > 0.0: var s := minf(spoel, dt * 1.6); spoel -= s; stap += s      # doorspoelen: je ziet de zon trekken
	vooruit(stap); var d := doel(); var k := 1.0 - exp(-dt * .25 - stap * 3.0); wolk = lerpf(wolk, d.x, k); nat = lerpf(nat, d.y, 1.0 - exp(-dt * .8 - stap * 6.0))
	# nat worden gaat snel. Opdrogen duurt lang, en gaat harder in de zon
	vocht = move_toward(vocht, 1.0, dt * .06 * nat + stap * 3.0 * nat) if nat > .25 else move_toward(vocht, 0.0, (stap + dt * .0004) * lerpf(.35, 1.1, clampf(hoogte() * 3.0, 0, 1) * (1.0 - wolk)))
	gat = lerpf(1.0, clampf(smoothstep(.30, .62, _ruis(uur * 26.0 + dag * 7.0)) + maxf(0, .55 - wolk) * 1.6, 0, 1), smoothstep(.12, .5, wolk))      # een wolk voor de zon
func vooruit(u: float) -> void:
	uur += u
	while uur >= 24.0: uur -= 24.0; dag += 1
func naar(u: float) -> void: uur = fposmod(u, 24.0); spoel = 0.0; meteen()
func meteen() -> void: var d := doel(); wolk = d.x; nat = d.y; vocht = maxf(vocht * (0.0 if weer in [0, 1] else 1.0), nat)
func _ruis(x: float) -> float: var i := floorf(x); var f := x - i; f = f * f * (3.0 - 2.0 * f); return lerpf(_h(i), _h(i + 1.0), f)
func _h(i: float) -> float: return fposmod(sin(i * 127.1 + zaad * 31.7) * 43758.5453, 1.0)
func doel() -> Vector2:
	## (bewolking, regen) die bij dit moment hoort
	match weer:
		0: return Vector2(.10, 0)
		1: return Vector2(.46, 0)
		2: return Vector2(.96, 0)
		3: return Vector2(1.0, 1.0)
	var x := dag * 24.0 + uur; var w := clampf(_ruis(x * .31) * .65 + _ruis(x * .83 + 40.0) * .45, 0, 1); return Vector2(clampf((w - .16) * 1.35, .06, 1.0), smoothstep(.80, .86, w))
func richting(u := -1.0) -> Vector3:
	## van de straat naar de zon. +X oost, -Z noord
	var H := deg_to_rad(((uur if u < 0 else u) - 13.6) * 15.0); return Vector3(-cos(DECL) * sin(H), sin(BREED) * sin(DECL) + cos(BREED) * cos(DECL) * cos(H), -(cos(BREED) * sin(DECL) - sin(BREED) * cos(DECL) * cos(H)))
func hoogte() -> float: return richting().y
func delen() -> Vector3:
	## gewicht van dag, schemer en nacht
	var y := hoogte(); var c := 1.0 - smoothstep(-.19, -.07, y); var b := (1.0 - c) * (1.0 - smoothstep(-.03, .10, y)); return Vector3(1.0 - b - c, b, c)
func kleur() -> Color:
	## zonlicht nadat het door de lucht is gegaan: hoe lager, hoe langer die weg en hoe roder
	var m := 1.0 / (maxf(hoogte(), 0.0) + .045); return Color(exp(-m * .035), exp(-m * .080), exp(-m * .175))
func vrij() -> float: return smoothstep(-.012, .05, hoogte()) * (1.0 - smoothstep(.74, .93, wolk)) * lerpf(.10, 1.0, gat)
func klok() -> String: return "%02d:%02d" % [int(uur), int(fmod(uur, 1.0) * 60.0)]
func lees(a) -> void:
	if not (a is Array and a.size() == 7): return
	for x in a: if not (x is float or x is int) or not is_finite(x): return
	uur = fposmod(a[0], 24.0); dag = clampi(int(a[1]), 0, 99999); zaad = clampf(a[2], 0, 1000); weer = clampi(int(a[3]), -1, 3); vocht = clampf(a[4], 0, 1); wolk = clampf(a[5], 0, 1); nat = clampf(a[6], 0, 1)
func stand() -> Array: return [uur, dag, zaad, weer, vocht, wolk, nat]
