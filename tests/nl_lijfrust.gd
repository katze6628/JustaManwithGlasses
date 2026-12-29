extends SceneTree
## Een lijf op straat mag niet wegglijden of opvliegen: niet door steken, niet door snijden, niet bij een muur of auto.
var g; var f := 0; var ronde := 0; var stap := 0; var t := 0.0; var s; var in_ := false; var p0: Vector3; var hoog := 0.0; var ver := 0.0; var snel := 0.0; var vorig: Vector3; var fout := 0; var goed := 0; var n := 0
const PLEK := [Vector2(-3.5, 31.9), Vector2(-3.5, 52.0), Vector2(5.8, 20.0), Vector2(0.5, 12.0), Vector2(39.0, 12.0), Vector2(-3.8, -20.0)]
func ja() -> bool: return in_
func _initialize() -> void: seed(int(OS.get_environment("ZAAD")) if OS.has_environment("ZAAD") else 7); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func meet(d: float) -> void:
	var q: Vector3 = s.mens.P[0]; hoog = maxf(hoog, q.y - g.wereld.hoogte(q)); ver = maxf(ver, Vector2(q.x - p0.x, q.z - p0.z).length()); snel = maxf(snel, q.distance_to(vorig) / maxf(d, .001)); vorig = q
	if OS.has_environment("SPOOR") and (q.y - g.wereld.hoogte(q) > .27 or ver > .08) and f % 4 == 0: print("SPOOR r%d s%d t%.2f n%d h%.2f ver%.2f v%.2f rol%s stuip%s stijf%s beweegt%.2f bewust%.2f dood%s leunt%s j%.2f traag%.2f laatst%.1f rest%.2f" % [ronde, stap, t, n, q.y - g.wereld.hoogte(q), ver, q.distance_to(vorig), s.rol, s.stuip, s.stijf, s.beweegt, s.bewust, s.dood, s.leunt, g.jebbe.position.distance_to(q), s.traag_t, s.laatst, s.rest])
func begin() -> void: p0 = s.mens.P[0]; vorig = p0; hoog = 0.0; ver = 0.0; snel = 0.0
func uit(wat: String, mv: float, mh: float) -> void:
	var ok := ver < mv and hoog < mh; goed += int(ok); fout += int(not ok); print("goed  " if ok else "FOUT  ", ronde, " ", wat, "  verschoven %.2f m  hoogte %.2f m  snelheid %.1f" % [ver, hoog, snel])
func _process(d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; t += d; var W = g.spel.geweld
	if f == 4: g.verkeer.aantal = 0; g.buurt.aantal_l = 0; g.buurt.aantal_f = 0; W.vast = ja; W.mes_heb = true; W.mes_uit = true; g.kies_karakter("juan")
	if f < 6: return false
	g.spel.schuld.straks.clear(); g.spel.schuld.stil = 0.0; W.bang_t = 9.0
	match stap:
		0:
			for w in g.buurt.lopers.duplicate(): g.buurt._weg(w)
			for w in g.verkeer.wagens.duplicate(): g.verkeer._weg(w)
			for q in g.buurt.slacht.duplicate(): g.buurt.slacht.erase(q); q.queue_free()
			var p: Vector2 = PLEK[ronde]; g.wereld.tik(Vector3(p.x, 0, p.y), true); g.jebbe.plaats(Vector3(p.x, 0, p.y + 1.1), 0); g.jebbe.clip = {}; g.jebbe.zet(g.Fighter.S.VRIJ); g.vorig_p = Vector3.INF; var w = g.buurt._maak_loper(["mehmet", "truus", "daan", "henk", "mei", "naomi"][ronde], 5, ""); w.p = p; w.dir = Vector2(0, 1); g.buurt._houding(w, .016); w.n.position = Vector3(w.p.x, g.wereld.hoogte(Vector3(w.p.x, 0, w.p.y)), w.p.y); g.buurt.lopers.append(w); s = W.neer(w, Vector3(.3, .4, -1.3)); s.bestuurder = false
			if OS.has_environment("AUTO"): var a = g.verkeer.uit_parkeervak({"p": Vector3(p.x + 1.75, 0, p.y - .8), "yaw": .1, "t": ronde % 5, "c": Color(.3, .3, .3), "k": 0, "nodes": [], "v": {"d": []}, "box": AABB()}); a.bestuurd = false
			stap = 1; t = 0.0
		1: if t > 3.5: g.jebbe.plaats(Vector3(s.p.x + .75, 0, s.p.y), PI / 2); g.cy = PI / 2; g.vorig_p = Vector3.INF; begin(); n = 0; stap = 2; t = 0.0
		2:
			meet(d)
			if fmod(t, 1.1) < d and n < 7: n += 1; W.raak_liggend(s, [0, 1, 2, 0, 1, 10, 0][n - 1])
			if t > 9.5:
				uit("na zeven steken", .10, .30); in_ = true; begin(); stap = 3; t = 0.0
				if OS.has_environment("KOP"): stap = 4
				else: W.begin(s, "buik", 0)
		3:
			meet(d)
			if W.werk == null or t > 13.0: uit("buik opensnijden", .10, .30); stap = 4; t = 0.0; begin()
		4:
			meet(d)
			if t > 1.0 and W.werk == null and not s.kop_af and n < 99: n = 99; W.begin(s, "hoofd", 0)
			if s.kop_af and W.werk == null and n == 99: n = 100; t = 100.0
			if n == 100 and t > 104.0 or t > 14.0 and t < 90.0: uit("hoofd eraf en daarna", .10, .30); in_ = false; W.stop(); stap = 0; t = 0.0; ronde += 1
			if ronde >= PLEK.size(): print("KLAAR  %d goed, %d fout" % [goed, fout]); return true
	return false
