extends Node
## Slootjes in de polder: met de auto, de fiets, de winkelwagen of te voet. Je zakt erin, het spat, en je komt er langzaam weer uit.
const Wereld := preload("res://scripts/nl_wereld.gd"); const Vies := preload("res://scripts/nl_vies.gd"); const WATER := Color(.16, .20, .13)
var g; var spel; var nat_t := 0.0; var in_ := {}; var spat_t := 0.0; var klok := 0.0
func start(m, s) -> void: g = m; spel = s; name = "sloot"
static func diep(p: Vector2) -> float: return maxf(0.0, -.95 - Wereld.hoogte(Vector3(p.x, 0, p.y)))      # hoe ver onder het wateroppervlak ligt de bodem
func plons(p: Vector2, v: float) -> void:
	var q := Vector3(p.x, -.98, p.y); spel.overal.spat(q, WATER, int(20 + minf(v, 16.0) * 9), 1.2 + v * .28, .012); g.sfx.speel("splat", q, clampf(-8 + v, -8, 6), .55); g.sfx.speel("dreun0", q, clampf(-14 + v * 1.4, -14, 3), .6)
func na(dt: float) -> void:
	klok += dt; spat_t -= dt; var ik: Vector2 = Vector2(g.jebbe.position.x, g.jebbe.position.z)
	for w in g.verkeer.wagens:
		if not w.los or w.pos.distance_to(ik) > 90.0: continue
		var d := maxf(diep(w.f), diep(w.r)); var was: bool = in_.get(w, false); var v: float = w.vel.length(); in_[w] = d > 0.0
		if d <= 0.0: continue
		if not was:
			plons(w.f, v)
			if w == g.rijder.auto:
				g.rijder.schud = maxf(g.rijder.schud, clampf(v * .07, .1, 1.0)); g.rijder.zeg(["Je staat in de sloot.", "Sloot. Prachtig Nederlands ongeluk.", "Een eend kijkt je teleurgesteld aan.", "Het water komt door de deur. Het is koud."][randi() % 4], 3.5)
				if v > 13.0: w.motor = maxf(.03, w.motor - .35); w.stoom = true
		w.vel *= exp(-dt * (1.9 if v > 2.2 else .35)); w.gw *= exp(-dt * 1.5)
		if v > .8 and spat_t <= 0.0: spat_t = .09; for q in [w.f, w.r]: if diep(q) > 0.0: spel.overal.spat(Vector3(q.x, -.98, q.y), WATER, 8, 1.0 + v * .2, .009)
	for w in in_.keys(): if not w in g.verkeer.wagens: in_.erase(w)
	if g.verkeer.rijdt or spel.film.bezig: return
	var d2 := diep(ik); var j = g.jebbe
	if d2 > 0.0:
		if nat_t <= 0.0:
			plons(ik, 3.0); g.rijder.zeg("Je staat tot je knieën in de sloot." if spel.fiets.rit == null else "Met fiets en al.", 2.5); if spel.fiets.rit and spel.fiets.rit.v > 3.5: spel.fiets.afstappen(true)
		nat_t = 12.0; j.snelheid = minf(j.snelheid, 1.6)
		if spel.fiets.rit: spel.fiets.rit.v *= exp(-dt * 1.6)
		if j.last_v.length() > .4 and fmod(klok, .5) < dt: spel.overal.spat(Vector3(ik.x, -.98, ik.y), WATER, 10, 1.0, .007); g.sfx.speel("splat", j.position, -14, .8)
	elif nat_t > 0.0:
		nat_t -= dt; if j.last_v.length() > .5 and fmod(klok, .62) < dt: g.sfx.speel("splat", j.position, -22, 1.7)      # soppende schoenen
