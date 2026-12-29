extends SceneTree
## Te veel slachtoffers: stemmen, mensen die er niet zijn, en de weg terug
var g; var f := 0; var s := 0; var t := 0.0; var goed := 0; var fout := 0; var m := {}
func eis(ok: bool, wat: String) -> void:
	if ok: goed += 1; print("goed  ", wat)
	else: fout += 1; print("FOUT  ", wat)
func verder() -> void: s += 1; t = 0.0
func _initialize() -> void: seed(4); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func _process(d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; t += d; var P = g.spel.psyche
	if f == 4: g.dag.uur = 14.0; g.dag.loopt = false; g.dag.weer = 0; g.dag.meteen(); g.verkeer.aantal = 0; g.spel.oma.wacht = 1e9; g.spel.vera.geweest = true; g.wereld.tik(Vector3(-3.6, 0, 40), true); g.jebbe.plaats(Vector3(-3.6, 0, 40), 0); g.vorig_p = Vector3.INF; g.cy = 0.0
	if f < 90: return false
	match s:
		0:
			P.erbij("henk", 1.0); P.erbij("anja", 1.0); eis(P.ernst() == 0.0 and P.hoor("Truus: \"Dag.\"") == "Truus: \"Dag.\"", "twee slachtoffers: nog niets")
			for n in ["daan", "mei", "kees", "els"]: P.erbij(n, 1.0)
			eis(P.ernst() > .5, "zes: ernst %.2f" % P.ernst()); P.begin(); verder()
		1:
			g.jebbe.position = Vector3(-3.6, 0, 40)
			if P.regel_t > 0.0: m["fl"] = true
			m["max"] = maxi(m.get("max", 0), P.beelden.size()); if P.beelden.size(): var b: Dictionary = P.beelden[0]; m["dicht"] = minf(m.get("dicht", 99.0), b.n.position.distance_to(g.jebbe.position)); m["stap"] = maxi(m.get("stap", 0), b.stap)
			g.cy = sin(t * .8) * 1.9      # rondkijken
			if t > 30.0: eis(P.env > .5 and g.spel.schuld.warp > .3, "het beeld verschuift (%.2f)" % P.env); eis(m.has("fl"), "gefluister"); eis(m.max > 0 and m.stap > 0, "er staan %d mensen, tot op %.1f m" % [m.max, m.get("dicht", 99.0)]); var n := 0; for i in 60: if P.hoor("Truus: \"Dag.\"") != "Truus: \"Dag.\"": n += 1
			if t > 30.0: eis(P.hoor("E  112 bellen") == "E  112 bellen", "uitleg blijft kloppen"); eis(g.jebbe.kan_iets(), "jij houdt de besturing"); verder()
		2: if P.bezig <= 0.0 and P.wacht < 900.0 and P.beelden.is_empty() or t > 60.0: eis(P.beelden.is_empty(), "na afloop is er niemand"); var l := []; P.menu(l); eis(l.size() == 1, "hulp zoeken kan"); l[0][1].call(); verder()
		3:
			if t > 5.0 and not m.has("z"): m["z"] = 1; eis(g.spel.schuld.zwart > .95 and P.ernst() == 0.0, "bij de arts")
			if t > 22.0: eis(g.spel.schuld.zwart < .05 and g.jebbe.kan_iets() and P.env <= .001 and g.spel.schuld.warp == 0.0, "en daarna is het stil"); print("KLAAR  %d goed, %d fout" % [goed, fout]); quit(1 if fout else 0); return true
	return false
