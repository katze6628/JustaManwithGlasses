extends SceneTree
## Bolle zelf: lopen op de terp, tegen huizen en kade aan, met de auto tegen schuine muren, over de brug, instappen in een schuin geparkeerde auto
var keus := 0; var g; var f := 0; var s := 0; var t := 0.0; var goed := 0; var fout := 0; var w; var B; var W; var geval := 0; var o: Array; var n: Vector2; var p0: Vector2; var diep := 0.0; var hmax := 0.0; var vorig := Vector3.INF; var rek := {}
const TOCHT := [["Stadsbrug in Kampfen", 1165, -40, 940, 90], ["door de poort van Bolle", 3440, 6290, 3190, 6040], ["Iesselmuden", 1560, -961, 1700, -640], ["van Kampfen naar Bolle", 1900, 1300, 2600, 5200]]
var ster: AStar2D
func eis(ok: bool, wat: String) -> void:
	if ok: goed += 1; print("goed  ", wat)
	else: fout += 1; print("FOUT  ", wat)
func verder() -> void: s += 1; t = 0.0
func zet(x: float, z: float) -> void: var p := Vector3(6000 + x, 0, z); p.y = W.hoogte(p); g.wereld.tik(p, true); g.jebbe.plaats(p, 0); g.vorig_p = Vector3.INF
func _initialize() -> void:
	seed(4); if OS.has_environment("TOCHT"): geval = int(OS.get_environment("TOCHT"))
	g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func pers() -> void: g.verkeer.aantal = 0; g.buurt.aantal_l = 0; g.buurt.aantal_f = 0; g.spel.oma.wacht = 1e9; g.spel.vera.geweest = true
func _process(d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; t += d
	if f == 4: pers(); W = g.wereld.get_script(); B = W.Bolle.laad(); zet(3388, 6190)
	if f < 40: return false
	match s:
		0: eis(g.wereld.vakken.size() > 10 and g.wereld.schuin.size() > 20, "%d vakken, %d schuine dingen" % [g.wereld.vakken.size(), g.wereld.schuin.size()]); verder()
		1:      # drie wandelingen over de rijbanen: Stadsbrug in Kampfen, de poort van Bolle in, en door Iesselmuden
			if not rek.has("pad"):
				if geval >= TOCHT.size(): geval = 0; verder(); return false
				var T: Array = TOCHT[geval]; rek["pad"] = _route(Vector2(6000 + T[1], T[2]), Vector2(6000 + T[3], T[4])); rek["i"] = 0; hmax = 0.0; rek["y"] = -99.0; rek["t0"] = t
				if rek.pad.is_empty(): eis(false, T[0] + ": geen weg"); geval += 1; rek.erase("pad"); return false
				zet(rek.pad[0].x - 6000, rek.pad[0].y)
			var q: Array = rek.pad; var T2: Array = TOCHT[geval]
			if rek.i >= q.size() or t - rek.t0 > q.size() * 2.0 / 4.0 * 1.6 + 5.0: eis(rek.i >= q.size() and hmax < .30, "%s: %d van %d punten gelopen, hoogste punt %.2f, hoogste sprong %.2f bij %s, staat nu %s, wil naar %s, duw %s" % [T2[0], rek.i, q.size(), rek.y, hmax, rek.get("hp", ""), (g.jebbe.position - Vector3(6000, 0, 0)).snapped(Vector3.ONE * .1), (q[mini(rek.i, q.size() - 1)] - Vector2(6000, 0)).snapped(Vector2.ONE * .1), g.wereld._vlakbij(g.jebbe.position).filter(func(a): return a.grow(1.0).has_point(g.jebbe.position))]); geval += 1; rek.erase("pad"); return false
			for keer in 3:
				var jp: Vector3 = g.jebbe.position; if rek.i >= q.size(): break
				var e: Vector2 = q[rek.i] - Vector2(jp.x, jp.z); if e.length() < .9: rek.i += 1
				var nu: Vector3 = g.wereld.duw_stil(jp + Vector3(e.x, 0, e.y).limit_length(4.0 * d), .3); nu.y = W.hoogte(nu); if absf(nu.y - jp.y) > hmax and rek.i > 1: hmax = absf(nu.y - jp.y); rek["hp"] = Vector2(nu.x - 6000, nu.z).snapped(Vector2.ONE * .1)
				rek.y = maxf(rek.y, nu.y); g.jebbe.plaats(nu, 0); g.vorig_p = Vector3.INF
		2:      # duizenden plekken in de drie plaatsen: na het duwen staat niemand nog in een muur of in het water
			var r := RandomNumberGenerator.new(); r.seed = 3
			for gb in [["Iesselmuden", 1100, -1300, 2200, -300], ["Kampfen", 500, -200, 1500, 900], ["Bolle", 2700, 5700, 3700, 6500], ["Stadshagen", 0, 4600, 1200, 5600]]:
				var mis := 0; var nat := 0; var ex := []
				for i in 1500:
					var x := Vector3(6000 + r.randf_range(gb[1], gb[3]), 0, r.randf_range(gb[2], gb[4])); x.y = B.land(x.x - 6000, x.z); if B.ruw(x.x - 6000, x.z) in [2, 6]: continue      # midden in een huis of in de rivier begint niemand
					x = B.duw(x, .3); x = B.duw(x, .3); x.y = W.hoogte(x)
					if B.duw(x, .28).distance_to(x) > .05: mis += 1; ex.append(Vector2(x.x - 6000, x.z).snapped(Vector2.ONE))
					if B.onder(x.x - 6000, x.z) == 2 and B.dek(x.x - 6000, x.z).x == 0.0: nat += 1
				eis(mis < 45, "%s: uit muren geduwd (%d van 1500 blijven klem) %s" % [gb[0], mis, ex.slice(0, 3)]); eis(nat < 15, "%s: niemand in het water (%d van 1500)" % [gb[0], nat])
			zet(1500, -700); verder()
		3:      # zes schuine huizenrijen, telkens met 40 km/u er schuin tegenaan
			if w != null and w in g.verkeer.wagens: g.verkeer.wagens.erase(w); if is_instance_valid(w.n): w.n.queue_free()
			var l: Array = g.wereld.schuin.values().filter(func(q): return q[3] > 2.0 and q[2] > 2.0 and absf(q[1].x) > .2 and absf(q[1].x) < .98)
			if geval >= 6 or l.is_empty(): eis(l.size() > 0, "%d schuine muren in de buurt" % l.size()); s = 5; t = 0.0; return false
			o = l[(geval * 7 + keus) % l.size()]; n = Vector2(-o[1].y, o[1].x) * (1.0 if geval % 2 else -1.0); p0 = o[0] + n * (o[3] + 9.0)
			var vrij := func(m_: Vector2) -> bool: return [2.5, 4.0, 6.0, 9.0, 11.0].all(func(a_): var z_: Vector2 = o[0] + m_ * (o[3] + a_); return B.ruw(z_.x - 6000.0, z_.y) != 6)
			if not vrij.call(n):      # aan die kant staat meteen het volgende huis: neem de andere kant, of een ander huis
				n = -n; p0 = o[0] + n * (o[3] + 9.0)
				if not vrij.call(n) and keus < 60: keus += 1; return false
			var ri: Vector2 = (-n + o[1] * .35).normalized(); zet(p0.x - 6000 + n.x * 6, p0.y + n.y * 6)
			w = g.verkeer.uit_parkeervak(g.wereld.autos.values()[0]) if g.wereld.autos.size() else null
			if w == null: geval += 1; return false
			w.los = true; w.pos = p0; w.fwd = ri; w.vel = ri * 11.0; w.gw = 0.0; g.verkeer.botsen._na(w); diep = -99.0; s = 4; t = 0.0
		4:
			var m: Vector2 = w.midden(); var e: Vector2 = m - o[0]; var di := minf(o[2] - absf(e.dot(o[1])), o[3] - absf(e.dot(Vector2(-o[1].y, o[1].x)))); diep = maxf(diep, di)
			if t > 2.5: eis(diep < -.35 and w.pos.is_finite(), "tegen huis %d (%s): midden blijft %.2f m buiten de muur, snelheid nu %.1f, deuk %s" % [geval, [o[0] - Vector2(6000, 0), o.slice(1)], -diep, w.vel.length(), w.zacht != null]); geval += 1; s = 3
		5: s = 6; t = 0.0
		6:
			if t < .5: return false
			var l: Array = g.wereld.autos.keys().filter(func(k): return absf(sin(g.wereld.autos[k].yaw)) > .2 and absf(cos(g.wereld.autos[k].yaw)) > .2); eis(l.size() > 0, "%d schuin geparkeerde auto's" % l.size())
			if l.is_empty(): s = 8; return false
			var rec: Dictionary = g.wereld.autos[l[0]]; var c := Vector2(rec.p.x, rec.p.z)
			var u: Vector3 = g.wereld.duw_stil(Vector3(c.x, rec.p.y, c.y), .3); eis(Vector2(u.x, u.z).distance_to(c) > .9, "erin staan kan niet (%.2f)" % Vector2(u.x, u.z).distance_to(c)); s = 8
		8: print("KLAAR  %d goed, %d fout" % [goed, fout]); quit(1 if fout else 0); return true
	return false
func _route(a: Vector2, b: Vector2) -> Array:
	## kortste weg over de rijbanen (Dijkstra over de knooppunten), om de twee meter een punt
	var S = B; var van := 0; var naar := 0
	for i in S.plek_.size(): if S.plek_[i].distance_to(a) < S.plek_[van].distance_to(a): van = i
	for i in S.plek_.size(): if S.plek_[i].distance_to(b) < S.plek_[naar].distance_to(b): naar = i
	if ster == null:
		ster = AStar2D.new(); for i in S.plek_.size(): ster.add_point(i, S.plek_[i])
		for T in S.tak: if T.a != T.b: ster.connect_points(T.a, T.b)
	var u := []; var l: PackedInt64Array = ster.get_id_path(van, naar)
	for i in l.size() - 1:
		for x in S.arm_[l[i]]:
			var T: Dictionary = S.tak[x[0]]; if (T.b if x[1] == 0 else T.a) != l[i + 1]: continue
			var q: Array = Array(T.p)
			if x[1] == 1: q.reverse()
			u += q; break
	return u
