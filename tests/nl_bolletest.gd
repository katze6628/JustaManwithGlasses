extends SceneTree
## Bolle zelf: lopen op de terp, tegen huizen en kade aan, met de auto tegen schuine muren, over de brug, instappen in een schuin geparkeerde auto
var g; var f := 0; var s := 0; var t := 0.0; var goed := 0; var fout := 0; var w; var B; var W; var geval := 0; var o: Array; var n: Vector2; var p0: Vector2; var diep := 0.0; var hmax := 0.0; var vorig := Vector3.INF; var rek := {}
func eis(ok: bool, wat: String) -> void:
	if ok: goed += 1; print("goed  ", wat)
	else: fout += 1; print("FOUT  ", wat)
func verder() -> void: s += 1; t = 0.0
func zet(x: float, z: float) -> void: var p := Vector3(6000 + x, 0, z); p.y = W.hoogte(p); g.wereld.tik(p, true); g.jebbe.plaats(p, 0); g.vorig_p = Vector3.INF
func _initialize() -> void: seed(4); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func pers() -> void: g.verkeer.aantal = 0; g.buurt.aantal_l = 0; g.buurt.aantal_f = 0; g.spel.oma.wacht = 1e9; g.spel.vera.geweest = true
func _process(d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; t += d
	if f == 4: pers(); W = g.wereld.get_script(); B = W.Bolle.laad(); zet(-30, 175)
	if f < 40: return false
	match s:
		0: eis(g.wereld.vakken.size() > 10 and g.wereld.schuin.size() > 20, "%d vakken, %d schuine dingen" % [g.wereld.vakken.size(), g.wereld.schuin.size()]); verder()
		1:      # lopen van de ring door de poort de terp op, langs de rijbaan van de brug
			if not rek.has("pad"): rek["pad"] = _route(Vector2(5970, 175), Vector2(6012, -20)); rek["i"] = 0; print("route ", rek.pad.size())
			var q: Array = rek.pad; if rek.i >= q.size() or t > 60.0: eis(g.jebbe.position.y > 1.5, "door de poort op de terp gelopen, hoogte %.2f, over %.0f m, hoogste sprong %.2f" % [g.jebbe.position.y, q.size() * 2.0, hmax]); eis(hmax < .12, "geen sprongen in hoogte"); verder(); return false
			var jp: Vector3 = g.jebbe.position; var e: Vector2 = q[rek.i] - Vector2(jp.x, jp.z); if e.length() < .5: rek.i += 1
			var nu: Vector3 = g.wereld.duw_stil(jp + Vector3(e.x, 0, e.y).limit_length(4.0 * d), .3); nu.y = W.hoogte(nu); hmax = maxf(hmax, absf(nu.y - jp.y)); g.jebbe.plaats(nu, 0); g.vorig_p = Vector3.INF
		2:      # duizend plekken rond huizen: na het duwen staat niemand nog in een muur of in het water
			var r := RandomNumberGenerator.new(); r.seed = 3; var mis := 0; var nat := 0
			for i in 3000:
				var x := Vector3(6000 + r.randf_range(-700, 900), 0, r.randf_range(-500, 500)); x = B.duw(x, .3); x = B.duw(x, .3); if B.duw(x, .28).distance_to(x) > .05: mis += 1
				if B.onder(x.x - 6000, x.z) == 2: nat += 1
			eis(mis < 30, "uit muren geduwd (%d van 3000 blijven klem)" % mis); eis(nat < 30, "niemand in het water (%d van 3000)" % nat); verder()
		3:      # zes schuine huizenrijen, telkens met 40 km/u er schuin tegenaan
			if w != null and w in g.verkeer.wagens: g.verkeer.wagens.erase(w); if is_instance_valid(w.n): w.n.queue_free()
			var l: Array = g.wereld.schuin.values().filter(func(q): return q[3] > 2.0 and absf(q[1].x) > .2 and absf(q[1].x) < .98)
			if geval >= 6 or l.is_empty(): s = 5; t = 0.0; return false
			o = l[(geval * 7) % l.size()]; n = Vector2(-o[1].y, o[1].x) * (1.0 if geval % 2 else -1.0); p0 = o[0] + n * (o[3] + 9.0); var ri: Vector2 = (-n + o[1] * .35).normalized(); zet(p0.x - 6000 + n.x * 6, p0.y + n.y * 6)
			w = g.verkeer.uit_parkeervak(g.wereld.autos.values()[0]) if g.wereld.autos.size() else null
			if w == null: geval += 1; return false
			w.los = true; w.pos = p0; w.fwd = ri; w.vel = ri * 11.0; w.gw = 0.0; g.verkeer.botsen._na(w); diep = -99.0; s = 4; t = 0.0
		4:
			var m: Vector2 = w.midden(); var e: Vector2 = m - o[0]; var di := minf(o[2] - absf(e.dot(o[1])), o[3] - absf(e.dot(Vector2(-o[1].y, o[1].x)))); diep = maxf(diep, di)
			if t > 2.5: eis(diep < -.35 and w.pos.is_finite(), "tegen huis %d: midden blijft %.2f m buiten de muur, snelheid nu %.1f, deuk %s" % [geval, -diep, w.vel.length(), w.zacht != null]); geval += 1; s = 3
		5:      # schuin geparkeerde auto: instappen en ernaast lopen
			zet(-95, -250); verder()
		6:
			if t < .5: return false
			var l: Array = g.wereld.autos.keys().filter(func(k): return absf(sin(g.wereld.autos[k].yaw)) > .2 and absf(cos(g.wereld.autos[k].yaw)) > .2); eis(l.size() > 0, "%d schuin geparkeerde auto's" % l.size())
			if l.is_empty(): s = 8; return false
			var rec: Dictionary = g.wereld.autos[l[0]]; var fw := Vector2(-sin(rec.yaw), -cos(rec.yaw)); var z := Vector2(-fw.y, fw.x); var c := Vector2(rec.p.x, rec.p.z); var q := Vector3(c.x + z.x * 1.35, 0, c.y + z.y * 1.35); var u: Vector3 = g.wereld.duw_stil(q, .3); eis(u.distance_to(q) < .05, "vlak naast een schuine auto kun je staan (%.2f m)" % u.distance_to(q))
			u = g.wereld.duw_stil(Vector3(c.x, 0, c.y), .3); eis(Vector2(u.x, u.z).distance_to(c) > 1.1, "erin staan kan niet"); rek["rec"] = rec; zet(c.x - 6000 - z.x * 1.3, c.y - z.y * 1.3); g.cy = 0.0; verder()
		7:
			if t < .4: return false
			var x: Dictionary = g.rijder._dichtbij(1.5) if g.rijder.has_method("_dichtbij") else {}; verder()
		8: print("KLAAR  %d goed, %d fout" % [goed, fout]); quit(1 if fout else 0); return true
	return false
func _route(a: Vector2, b: Vector2) -> Array:
	## kortste weg over de rijbanen (Dijkstra over de knooppunten), om de twee meter een punt
	var S = B; var van := 0; var naar := 0
	for i in S.plek_.size(): if S.plek_[i].distance_to(a) < S.plek_[van].distance_to(a): van = i
	for i in S.plek_.size(): if S.plek_[i].distance_to(b) < S.plek_[naar].distance_to(b): naar = i
	var af := {van: 0.0}; var uit := {}; var open := [van]
	while open.size():
		open.sort_custom(func(x, y): return af[x] < af[y]); var i: int = open.pop_front(); if i == naar: break
		for x in S.arm_[i]: var T: Dictionary = S.tak[x[0]]; var j: int = T.b if x[1] == 0 else T.a; var l: float = af[i] + T.p.size() * 2.0; if not af.has(j) or l < af[j]: af[j] = l; uit[j] = [i, x]; open.erase(j); open.append(j)
	var u := []; var k: int = naar
	while k != van and uit.has(k):
		var x: Array = uit[k][1]; var q: Array = Array(S.tak[x[0]].p)
		if x[1] == 1: q.reverse()
		u = q + u; k = uit[k][0]
	return u
