extends SceneTree
## Leven op de stoep: praatje, regen, achtervolgd worden, tegen iemand aan lopen, een bal.
var g; var f := 0; var t := 0.0; var stap := 0; var goed := 0; var fout := 0; var a; var b; var m := {}
func eis(ok: bool, wat: String) -> void:
	if ok: goed += 1; print("goed  ", wat)
	else: fout += 1; print("FOUT  ", wat)
func verder() -> void: stap += 1; t = 0.0; m = {}
func bij(p: Vector2) -> void: g.jebbe.plaats(Vector3(p.x, 0, p.y), 0); g.vorig_p = Vector3.INF
func mens(n: String, p: Vector2, z: Vector2):
	var q = g.buurt._maak_loper(n, 5, ""); q.p = p; q.dir = (z - p).normalized(); q.k = Vector2i.ZERO; q.punten = PackedVector2Array([p, z, z + (z - p)]); q.i = 1; q.plan = {"van": [q.k, 1, 1]}; q.v = 1.2; g.buurt.lopers.append(q); return q
func leeg() -> void:
	for q in g.buurt.lopers.duplicate(): g.buurt._weg(q)
func _initialize() -> void: seed(4); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func _process(d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; t += d; var S = g.spel; var X = S.straat
	if f == 4: g.verkeer.aantal = 0; g.dag.uur = 14.0; g.dag.loopt = false; g.dag.weer = 0; g.dag.meteen(); g.nat = 0.0
	if f < 30: return false
	g.buurt.aantal_l = 0; g.buurt.aantal_f = 0
	match stap:
		0: leeg(); bij(Vector2(-3.5, 36)); X.proef = true; a = mens("henk", Vector2(-3.5, 24), Vector2(-3.5, 34)); b = mens("mei", Vector2(-3.2, 32), Vector2(-3.2, 14)); a.deel["tel_na"] = 1e9; b.deel["tel_na"] = 1e9; verder()
		1:
			if X.pr.size(): m["ja"] = true; m["af"] = a.p.distance_to(b.p); m["kijk"] = a.dir.dot((b.p - a.p).normalized()); m["st"] = maxi(m.get("st", 0), X.pr[0].st)
			if m.has("ja") and X.pr.is_empty(): eis(m.st >= 3 and t > 8.0, "twee buren blijven staan voor een praatje (%.0f s)" % t); eis(m.af > .7 and m.af < 1.6 and m.kijk > .8, "op praatafstand (%.2f m) en naar elkaar toe" % m.af); m = {}; stap = 2; t = 0.0
			elif t > 60.0: eis(false, "praatje %s" % m); verder()
		2: if t > 4.0: eis(a.v > .5 and b.v > .5 and not a.deel.has("stuurt"), "daarna lopen ze door (%.1f en %.1f m/s)" % [a.v, b.v]); leeg(); a = mens("daan", Vector2(-3.5, 20), Vector2(-3.5, 60)); bij(Vector2(-3.5, 40)); m = {}; g.nat = .9; stap = 3; t = 0.0
		3: if t > 2.5: eis(a.deel.get("geb", "") == "schuil" and a.v > 1.6, "in de regen rent hij met zijn handen boven zijn hoofd (%.1f m/s)" % a.v); g.nat = 0.0; leeg(); a = mens("sanne", Vector2(-3.5, 20), Vector2(-3.5, 400)); a.punten = PackedVector2Array([a.p, Vector2(-3.5, 47), Vector2(-3.5, 14), Vector2(-3.5, 47), Vector2(-3.5, 14)]); a.deel["tel_na"] = 1e9; verder()
		4:
			if a.p.distance_to(Vector2(g.jebbe.position.x, g.jebbe.position.z)) > 3.5 or t < .1: g.jebbe.position = Vector3(a.p.x - a.dir.x * 3.0, 0, a.p.y - a.dir.y * 3.0); g.vorig_p = Vector3.INF
			X.jv_proef = a.dir * 1.2; m["h"] = maxi(m.get("h", 0), a.deel.get("haast", 0))
			if m.h >= 2: eis(true, "loop je iemand achterna, dan merkt ze dat (%.0f s)" % t); verder()
			elif t > 70.0: eis(false, "achterna lopen %s %.1f" % [m, X.volg_t]); verder()
		5: leeg(); bij(Vector2(-3.5, 40)); a = mens("mehmet", Vector2(-3.5, 38.8), Vector2(-3.5, 60)); X.klok += 100.0; verder()
		6:
			X.jv_proef = Vector2(0, -3.5); g.jebbe.position = Vector3(a.p.x, 0, a.p.y + .5)
			if t > .3: eis(a.deel.has("au_na"), "ren je tegen iemand aan, dan zegt hij er wat van"); verder()
		7: X.bal(Vector3(-3.5, g.wereld.hoogte(Vector3(-3.5, 0, 38)), 38.0)); leeg(); m["i"] = X.ballen.size() - 1; bij(Vector2(-3.5, 38.35)); X.jv_proef = Vector2(0, -4.0); m["p"] = X.ballen[-1].position; stap = 8; t = 0.0
		8:
			if t > 4.0: var B = X.ballen[m.i]; eis(B.position.distance_to(m.p) > 3.0 and B.position.is_finite() and B.position.y < .5, "een trap tegen de bal: %.1f m verderop, rolt nog %.1f m/s" % [B.position.distance_to(m.p), B.v.length()]); verder()
		9: print("KLAAR  %d goed, %d fout" % [goed, fout]); quit(1 if fout else 0); return true
	return false
