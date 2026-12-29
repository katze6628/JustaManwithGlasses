extends SceneTree
## Lang doorspelen: twaalf dagen, overal heen, van alles doen. Groeit het geheugen, of gaat er iets stuk?
var g; var f := 0; var t := 0.0; var beurt := 0; var meet := []; var r := RandomNumberGenerator.new(); var vh := false; var verhoren := 0; var N := int(OS.get_environment("BEURTEN")) if OS.has_environment("BEURTEN") else 60
func _initialize() -> void: r.seed = int(OS.get_environment("ZAAD")) if OS.has_environment("ZAAD") else 3; g = load("res://" + (OS.get_environment("SCENE") if OS.has_environment("SCENE") else "scenes/open_wereld.tscn")).instantiate(); root.add_child(g)
func _process(d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; t += d; g.jebbe.wil.move = Vector3(sin(t * .3), 0, cos(t * .23)) if not g.verkeer.rijdt else Vector3.ZERO
	if f % 240 == 0 and g.spel.keuzes.size(): g.spel.toets(KEY_1 + r.randi() % g.spel.keuzes.size())
	if g.spel.praatjes.verhoor.open_ and f % 90 == 0: g.spel.toets(KEY_1 + r.randi() % 3); vh = true
	if g.spel.praatjes.verhoor.open_ and t > 4.0: t = 4.0
	if t < 5.0: return false
	verhoren += int(vh); vh = false
	t = 0.0; beurt += 1; g.dag.vooruit(4.7); g.dag.weer = r.randi_range(-1, 3); var W = g.spel.geweld
	match r.randi() % 12:
		0, 1: var p := Vector3(r.randf_range(-400, 700), 0, r.randf_range(-400, 500)); g.wereld.tik(p, true); g.jebbe.plaats(g.wereld.duw_uit(p, .4), r.randf() * TAU); g.vorig_p = Vector3.INF
		2, 3: g.wereld.tik(Vector3(-3.5, 0, 30), true); g.jebbe.plaats(Vector3(-3.5, 0, 30), 0); g.vorig_p = Vector3.INF
		4, 9, 10, 11: if g.buurt.lopers.size(): var w = g.buurt.lopers.pick_random(); if w.baas == 0 and is_instance_valid(w.n) and not w.deel.has("stuurt"): g.spel.praatjes.klok += 99.0; g.spel.praatjes.zag(["slaan", "steek", "aanrijden", "auto", "fiets"].pick_random(), w.p, w.mens.naam); var s = W.neer(w, Vector3(r.randf_range(-1, 1), .3, 1.0)); s.breek_arm(r.randi() % 2); s.set_meta("schuld", true)
		5: g.spel.krant.lees(); g.spel.toets(KEY_E)
		6: g.klank.ganzen()
		7: if not g.verkeer.rijdt: g.spel.toets(KEY_G)
		8: g.spel.leven.doe("lv_bel")
	if beurt % 10 == 0: meet.append([Performance.get_monitor(Performance.OBJECT_COUNT), Performance.get_monitor(Performance.OBJECT_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT), int(Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0)]); print("dag %d  dingen %d  knopen %d  wees %d  geheugen %d MB  feiten %d  slacht %d  verhoren %d  gewond %d  brieven" % [g.dag.dag, meet[-1][0], meet[-1][1], meet[-1][2], meet[-1][3], g.spel.praatjes.feiten.size(), g.buurt.slacht.size(), verhoren, g.spel.herstel.l.size()])
	if beurt >= N: print("KLAAR"); return true
	return false
