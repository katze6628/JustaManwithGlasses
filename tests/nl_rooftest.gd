extends SceneTree
## Bestuurder uit de auto trekken, laten gaan of toetakelen. Met KIJK=1 worden er foto's gemaakt.
var g; var f := 0; var w; var foto := OS.get_environment("KIJK") == "1"; var T := 0.0; var n := 0; var wacht := 0; const DT := 1.0 / 60; var stap := 0; var momenten := []; var gemaakt := {}; var af_ := {}
func _initialize() -> void: seed(4); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func sim() -> void:
	T += DT; g.roof.voor(DT); g.rijder.voor(DT); if not g.verkeer.rijdt: g.jebbe.tick(DT)
	g.verkeer.tik(DT); g.buurt.tik(DT); g._overeind(DT); g.h = lerpf(g.h, g.wereld.hoogte(g.jebbe.position), .2); g.houder.position.y = g.h; g.rijder.na(DT); g.roof.na(DT)
func knip(naam: String, p: Vector3, van: Vector3) -> void:
	if not foto: return
	g.cam.global_position = p + van; g.cam.look_at(p); wacht = 3; gemaakt[naam] = 1
func _process(_d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1
	if f < 3: return false
	if wacht > 0:
		wacht -= 1
		if wacht == 0: root.get_texture().get_image().save_png("/tmp/kf/%02d.png" % n); n += 1
		return false
	if stap == 0:
		g.gepauzeerd = true; g.tour = "x"; g.wereld.tik(Vector3(300, 0, 61), true)
		for q in g.verkeer.wagens.duplicate(): g.verkeer._weg(q)
		g.verkeer.aantal = 0; g.buurt.aantal_f = 0; g.buurt.aantal_l = 0; w = g.verkeer.uit_parkeervak({"p": Vector3(318, 0, 61.6), "yaw": -PI / 2, "t": int(OS.get_environment("TYPE")), "c": Color(.10, .13, .20), "k": 2, "nodes": [], "v": {"d": []}, "box": AABB()}); w.bestuurd = true; w.houd = 99.0; w.f = w.pos - w.fwd * w.M.voor; g.jebbe.plaats(Vector3(317.6, 0, 61.6 - w.M.W - .9), 0); g.kwal = 1; stap = 1; w.slot = false; w.kapot_t = 0
	if stap == 1:
		for i in 30: sim()
		w.slot = false; print("aan deur: ", g.roof.aan_deur() != null, " chauf ", w.chauf != null); stap = 2; if OS.get_environment("SLA") + OS.get_environment("RIJ") == "": knip("zit", Vector3(317.8, 1.0, 61.3), Vector3(1.6, .7, -2.6)); return false
	if stap == 2: g.roof.e(w); T = 0; stap = 3; momenten = [.5, .88, 1.25, 1.65, 2.1, 3.0] if OS.get_environment('SLA') == '' and OS.get_environment('RIJ') == '' else [3.0]
	if stap == 3:
		while momenten.size() and T < momenten[0]: sim()
		var s = g.roof.s
		if s: print("t %.2f  heup %s  hoofd %s  hoogste snelheid %.1f  negeer %s" % [T, s.mens.P[0].snapped(Vector3.ONE * .01), s.mens.P[2].snapped(Vector3.ONE * .01), range(15).map(func(i): return s.mens.P[i].distance_to(s.mens.Q[i]) * 120).max(), s.negeer != null])
		if momenten.size(): var m = momenten.pop_front(); if OS.get_environment("SLA") + OS.get_environment("RIJ") == "": knip("t%.1f" % m, g.jebbe.position + Vector3(.2, .8, .4), Vector3(2.4, 1.0, -2.2)); return false
		stap = 4 if OS.get_environment("SLA") != "" else 10
	if stap == 4:      # toetakelen
		for i in 150: sim()
		var s = g.roof.s; g.jebbe.position = Vector3(s.p.x - .9, 0, s.p.y + .2)
		for k in int(OS.get_environment("SLA")):
			for i in 70: sim()
			var doel: int = [2, 2, 1, 2, 8, 2, 13, 13, 1, 2, 2, 1, 2, 2, 2][k % 15]; g.cam.global_position = g.jebbe.position + Vector3(0, 1.7, 0); g.cam.look_at(s.mens.P[doel]); if foto and k == int(OS.get_environment('SLA')) - 1: stap = 5
			var ok = g.roof.klik(MOUSE_BUTTON_LEFT if k % 3 == 0 else MOUSE_BUTTON_RIGHT)
			for i in (24 if stap == 4 else 21): sim()
			if stap == 5: knip("klap", s.mens.P[2].lerp(g.jebbe.position + Vector3(0, .9, 0), .45), Vector3(1.9, .7, -1.6)); break
			print("klap ", k, " ok ", ok, " mik ", g.roof.mik, " teller ", s.teller, " iss ", s.iss, " bij ", s.bewust)
			
		if stap == 5: stap = 6; return false
		stap = 6
	if stap == 6:
		for i in 400: sim()
		var s = g.roof.s; if s and s in g.buurt.slacht: print(s.rapport()); knip("eind", s.mens.P[2], Vector3(.5, 1.1, -.9))
		stap = 7; return false
	if stap == 7: return true
	if stap == 10:      # met rust laten: hij hoort op te staan en weg te rennen
		g.jebbe.plaats(Vector3(312, 0, 58), 0)
		for i in 60 * 14:
			sim()
			if i % 60 == 0: print("sec ", i / 60, " ", g.buurt.slacht.map(func(q): return [snappedf(q.rest, .1), snappedf(q.laatst, .1), q.klaar_, q.iss, q.bestuurder, q.bewust, q.dood, q.negeer != null, range(15).map(func(k): return snappedf(q.mens.P[k].distance_to(q.mens.Q[k]) * 120, .1)), range(15).map(func(k): return snappedf(q.mens.P[k].y, .01))]), " slacht ", g.buurt.slacht.size(), " vlucht ", g.roof.weg_.map(func(x): return [x.L.p.snapped(Vector2(.1, .1)), snappedf(x.t, .1)]))
		g.jebbe.plaats(Vector3(317.6, 0, 61.6 - w.M.W - .7), 0); print("instappen: ", g.rijder._gebruik(), " auto ", g.rijder.auto != null)
		for i in 180: sim()
		print("deur dicht ", w.deur_n == null, " jebbe zichtbaar ", g.jebbe.visible); knip("rijdt", w.lijf.global_position + Vector3(0, .9, 0), Vector3(-1.5, 1.0, -3.4)); stap = 11; return false
	return true
