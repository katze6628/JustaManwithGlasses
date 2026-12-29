extends SceneTree
## Een ander aanrijden: boos uitstappen, soms aanvallen, of klem zitten en gered worden. En: instappen gaat voor 112.
var g; var f := 0; var t := 0.0; var stap := 0; var goed := 0; var fout := 0; var a; var b; var L; var m := {}; var inv := [0.0, 0.0, false]
func eis(ok: bool, wat: String) -> void:
	if ok: goed += 1; print("goed  ", wat)
	else: fout += 1; print("FOUT  ", wat)
func verder() -> void: stap += 1; t = 0.0; m = {}
func _inv() -> Array: return inv
func auto_(p: Vector3, y: float, k: int): return g.verkeer.uit_parkeervak({"p": p, "yaw": y, "t": 0, "c": Color(.2, .2, .25), "k": k, "nodes": [], "v": {"d": []}, "box": AABB()})
func zet(v: float, proef: float) -> void:
	## b staat stil met een bestuurder, a (de speler) rijdt erop
	if g.verkeer.rijdt: g.rijder.auto.vel = Vector2.ZERO; g.rijder.uitstappen()
	for q in g.verkeer.wagens.duplicate(): g.verkeer._weg(q)
	for q in g.buurt.lopers.duplicate(): g.buurt._weg(q)
	for q in g.buurt.slacht.duplicate(): g.buurt.slacht.erase(q); q.queue_free()
	g.spel.klap.l = {}; g.spel.klap.proef = proef; g.spel._kies([])
	b = auto_(Vector3(330, 0, 58.4), -PI / 2, 3); b.bestuurd = true; b.houd = 99.0; b.slot = true
	a = auto_(Vector3(312, 0, 58.4), -PI / 2, 1); g.jebbe.plaats(Vector3(312, 0, 56), 0); g.vorig_p = Vector3.INF; g.rijder.instappen(a); a.vel = Vector2(v, 0); a.draait = true
func _initialize() -> void: seed(4); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func _process(d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; t += d; var S = g.spel; var K = S.klap; g.verkeer.aantal = 0; g.buurt.aantal_l = 0; g.buurt.aantal_f = 0
	if f == 4: g.rijder.invoer = _inv; g.wereld.tik(Vector3(320, 0, 58), true); g.jebbe.plaats(Vector3(312, 0, 56), 0); g.vorig_p = Vector3.INF
	if f < 40: return false
	match stap:
		0: zet(9.0, .5); verder()
		1:
			if t < 1.2 and a.vel.length() < 9.0 and a.pos.x < 324: a.vel = Vector2(9, 0)
			if K.l.has(b) and K.l[b].st == "buiten": L = K.l[b].L; eis(true, "tik op de bumper (%.1f m/s): %s stapt uit" % [K.l[b].dv, K.l[b].n]); eis(b.chauf == null and not b.bestuurd, "de auto is nu leeg"); verder()
			elif t > 12.0: eis(false, "de bestuurder stapt uit %s %s" % [b.get_meta("geraakt", 0), K.l]); quit(1); return true
		2:
			m["af"] = minf(m.get("af", 99.0), L.p.distance_to(a.midden())); var l: Vector2 = g.verkeer._lokaal(a, L.p); m["in"] = maxf(m.get("in", -9.0), minf(a.M.W - absf(l.x), a.M.L - absf(l.y)))
			if not L.deel.has("klap") or t > 40.0: eis(m.af < 2.6, "hij komt verhaal halen bij jouw raampje (%.1f m)" % m.af); eis(m["in"] < .12, "en loopt niet door je auto (%.2f m)" % m["in"]); eis(not L.deel.has("stuurt") or L.deel.has("gw"), "daarna laat hij het erbij (%.0f s)" % t); zet(9.0, .95); stap = 3; t = 0.0; m = {}
		3:
			if t < 1.2 and a.vel.length() < 9.0 and a.pos.x < 324: a.vel = Vector2(9, 0)
			var x: Array = g.buurt.lopers.filter(func(q): return q.deel.get("gw", {}).get("st", "") == "vecht")
			if x.size(): eis(g.verkeer.rijdt == null, "een enkele keer sleurt hij je uit de auto en valt aan (%.0f s)" % t); zet(17.0, .3); stap = 4; t = 0.0
			elif t > 40.0: eis(false, "hij valt aan"); zet(17.0, .3); stap = 4; t = 0.0
		4:
			if t < 1.0 and a.vel.length() < 17.0 and a.pos.x < 322: a.vel = Vector2(17, 0)
			if K.l.has(b) and K.l[b].st == "klem" and t > 6.0: eis(true, "harde klap (%.1f m/s): de bestuurder zit klem" % K.l[b].dv); eis(K.l[b].i > 0, "en smeekt om hulp"); a.vel = Vector2.ZERO; g.rijder.uitstappen(); eis(g.verkeer.rijdt == null, "jij kunt eruit"); verder()
			elif t > 16.0: eis(false, "bestuurder klem %s %s" % [b.get_meta("geraakt", 0), K.l]); quit(1); return true
		5:
			if t > .5 and not m.has("e"):
				m["e"] = 1; var z: Vector2 = b.midden() - Vector2(-b.fwd.y, b.fwd.x) * (b.M.W + .55) - b.fwd * (b.M.deur[0] + b.M.deur[1]) * .5; g.jebbe.plaats(Vector3(z.x, 0, z.y), 0); g.vorig_p = Vector3.INF
			if t > .8 and not m.has("e2"): m["e2"] = 1; eis(g.roof.aan_deur() == b and g.roof.hint(b).contains("helpen"), "bij de deur: %s" % g.roof.hint(b)); g.rijder._gebruik()
			if t > 6.0: eis(g.buurt.slacht.size() == 1 and g.buurt.slacht[0].letsel.has("been1"), "je trekt hem eruit, zijn been is open gebroken"); verder(); if g.buurt.slacht.is_empty(): quit(1); return true
		6:
			var s = g.buurt.slacht[0]
			if not m.has("e"):
				m["e"] = 1; var z: Vector2 = b.midden() - Vector2(-b.fwd.y, b.fwd.x) * (b.M.W + .55) - b.fwd * (b.M.deur[0] + b.M.deur[1]) * .5; g.jebbe.plaats(Vector3(z.x, 0, z.y), 0); g.vorig_p = Vector3.INF; print("  slachtoffer op %.1f m" % s.p.distance_to(z))
			if t > .5: eis(g.rijder.hint.text.contains("instappen"), "naast het portier staat: %s" % g.rijder.hint.text); g.rijder._gebruik(); eis(g.rijder.auto == b, "E is instappen, niet 112"); verder()
		7: print("KLAAR  %d goed, %d fout" % [goed, fout]); quit(1 if fout else 0); return true
	return false
