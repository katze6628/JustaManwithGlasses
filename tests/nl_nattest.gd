extends SceneTree
## Na het plasfilmpje staat dezelfde persoon er nog, op dezelfde plek, en loopt dan pas weg
var g; var f := 0; var stap := 0; var t := 0.0; var goed := 0; var fout := 0; var w; var p := Vector2.ZERO; var ronde := 0
func eis(ok: bool, s: String) -> void: goed += int(ok); fout += int(not ok); print("goed  " if ok else "FOUT  ", s)
func _initialize() -> void: seed(5); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func _process(d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; t += d; g.dag.loopt = false; g.verkeer.aantal = 0; g.buurt.aantal_f = 0; g.buurt.aantal_l = 0; g.dag.uur = 12.5
	match stap:
		0:
			if f < 60: return false
			g.kies_karakter("juan"); g.jebbe.plaats(Vector3(-3.4, 0, 30), 0); g.vorig_p = Vector3.INF; var L = g.spel.leven; var n: String = ["truus", "daan"][ronde]
			if ronde == 0: w = g.buurt._maak_loper(n, 5, ""); w.p = Vector2(-3.4, 27.5); w.dir = Vector2(0, 1); w.vast = true; w.v0 = 1.3; g.buurt.lopers.append(w); g.buurt._houding(w, .016)
			else: w = L._maak(n, {"waar": "voor", "leg": 1}, Vector2(-3.4, 27.5)); w.dir = Vector2(0, 1); w.deel["bezoek_t"] = L.klok + 2.0      # was al bijna klaar met buiten staan
			p = w.p; g.spel.meld("film", {"n": "nat", "kar": ["juan"], "wie": n, "p": w.p, "dir": w.dir, "kl": [Color.GRAY, 0.5, Color.BLUE]}); eis(g.spel.film.bezig and not w.n.visible, "de scene speelt, de echte staat even achter de schermen"); stap = 1; t = 0.0
		1:
			if g.spel.film.bezig and t < 30.0: return false
			eis(w in g.buurt.lopers and is_instance_valid(w.n) and w.n.visible, "na %.1f s staat %s er nog" % [t, w.mens.naam]); eis(w.p.distance_to(p) < .3, "op dezelfde plek (%.2f m)" % w.p.distance_to(p)); stap = 2; t = 0.0
		2: if t > 1.5: eis(w in g.buurt.lopers and w.n.visible and w.p.distance_to(p) < 3.0, "en blijft nog even beduusd staan"); stap = 3; t = 0.0
		3: if t > 5.0: eis(w in g.buurt.lopers and w.n.visible or w.deel.has("leven"), "%.1f m verderop" % w.p.distance_to(p)); ronde += 1; stap = 0; t = 0.0; if ronde == 2: print("KLAAR  %d goed, %d fout" % [goed, fout]); return true
	return false
