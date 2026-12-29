extends SceneTree
## Hoe loopt een duw af? 120 mensen omduwen en de uitkomst tellen.
var g; var f := 0; var n := 0; var l := []; var t := 0.0; var uit := {}; var kop := []
const NAMEN := ["mehmet", "truus", "daan", "henk", "mei", "naomi", "anja", "sanne"]
func _initialize() -> void: seed(21); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func _process(d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; t += d; g.verkeer.aantal = 0; g.buurt.aantal_l = 0; g.buurt.aantal_f = 0
	if f < 5: return false
	if f == 5: g.wereld.tik(Vector3(312, 0, 61.65), true); g.jebbe.plaats(Vector3(312, 0, 61.65), 0); g.vorig_p = Vector3.INF; t = 99.0; for w in g.verkeer.wagens.duplicate(): g.verkeer._weg(w)
	if t > 7.0:
		for q in l:
			if not is_instance_valid(q): uit["opgestaan"] = uit.get("opgestaan", 0) + 1; continue
			if q.piek.has("2straat"): kop.append(q.piek["2straat"])
			var k := "dood" if q.dood else ("bewusteloos" if q.bewust < .5 else ("hoofdletsel" if q.letsel.has("hoofd") else ("iets gebroken" if q.iss >= 4 else "bont en blauw"))); uit[k] = uit.get(k, 0) + 1
			g.buurt.slacht.erase(q); q.queue_free()
		l = []; t = 0.0
		if n >= 120: kop.sort(); print("KLAAR ", uit, "  hoofd raakt straat bij %d van %d, midden %.1f m/s" % [kop.size(), n, kop[kop.size() / 2] if kop.size() else 0.0]); return true
		for i in 8:
			var w = g.buurt._maak_loper(NAMEN[i], 5, ""); w.p = Vector2(286 + i * 6, 61.65); w.dir = Vector2(0, 1); g.buurt._houding(w, .016); w.n.position = Vector3(w.p.x, g.wereld.hoogte(Vector3(w.p.x, 0, w.p.y)), w.p.y); g.buurt.lopers.append(w); var s = g.spel.geweld.neer(w, Vector3(randf_range(-.3, .3), .3, -randf_range(.8, 1.6)) * (1.0 if n % 16 < 8 else -1.0)); s.bestuurder = false; l.append(s); n += 1
			if OS.has_environment("SLAP"): s.bewust = 0.0; s.set_meta("slap", 1)
	return false
