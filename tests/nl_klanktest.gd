extends SceneTree
## Geluid: galm hangt af van de plek, dof achter een muur, dieren per uur, de kerkklok slaat het juiste aantal, ganzen vliegen over, gras klinkt als gras
var g; var K; var f := 0; var stap := 0; var t := 0.0; var goed := 0; var fout := 0; var m := {}
func eis(ok: bool, s: String) -> void: goed += int(ok); fout += int(not ok); print("goed  " if ok else "FOUT  ", s)
func _initialize() -> void: seed(4); g = load("res://" + (OS.get_environment("SCENE") if OS.has_environment("SCENE") else "scenes/open_wereld.tscn")).instantiate(); root.add_child(g)
func zet(p: Vector3) -> void: g.wereld.tik(p, true); g.jebbe.plaats(p, 0.0); g.vorig_p = Vector3.INF; t = 0.0
func _process(d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; t += d; K = g.klank; g.dag.loopt = false; g.verkeer.aantal = 0; g.buurt.aantal_f = 0; g.buurt.aantal_l = 0
	match stap:
		0: if f > 60: zet(Vector3(-3.5, 0, 33)); stap = 1
		1: if t > 6.0: m.straat = K.galm.wet; m.open = K.open_; zet(Vector3(420, 0, 57)); stap = 2
		2: if t > 6.0: eis(m.straat > K.galm.wet * 2.0, "straat galmt (%.3f), polder niet (%.3f); open %.2f en %.2f" % [m.straat, K.galm.wet, m.open, K.open_]); eis(K.soort() == "polder" and K.lus.wind.volume_db > -20, "wind in de polder: %.1f dB" % K.lus.wind.volume_db); eis(K.lus.wieken.playing, "wieken te horen"); m.kerk = K.dichtst("kerk", 9); zet(Vector3(-3.5, 0, 33)); stap = 3
		3: if t > 1.0: var W = g.wereld.get_script(); eis(W.op_gras(Vector3(420, 0, 20)) and W.op_gras(Vector3(15, 0, 50)) and not W.op_gras(Vector3(0, 0, 20)) and not W.op_gras(Vector3(15, 0, 47)), "gras en stoep"); var p: Dictionary = g.spel.leven.deur("anja"); var o := Node3D.new(); g.add_child(o); o.position = Vector3(p.p.x + signf(p.p.x) * 3.0, 0, p.p.y); g.jebbe.plaats(Vector3(p.s.x, 0, p.s.y), 0.0); m.q = K.Stem_.speel("rd_anja_heb", o, 1.5) if "Stem_" in K else load("res://scripts/nl_stem.gd").speel("rd_anja_heb", o, 1.5); var o2 := Node3D.new(); g.add_child(o2); o2.position = Vector3(p.s.x, 0, p.s.y + 3.0); m.q2 = m.q.duplicate(); o2.add_child(m.q2); m.q2.add_to_group("klank"); m.q2.play(); stap = 4; t = 0.0
		4: if t > .3: g.cam.global_position = g.jebbe.position + Vector3(0, 1.6, 0); K._dempen(); eis(is_instance_valid(m.q) and m.q.bus == "Stemmen dof", "stem achter de gevel is dof"); eis(is_instance_valid(m.q2) and m.q2.bus == "Stemmen", "stem op de stoep is helder"); stap = 5; t = 0.0
		5: # kerkklok
			if m.kerk == Vector3.INF: eis(false, "geen kerk"); stap = 6; return false
			g.dag.uur = 14.99; K.uur = 14; zet(m.kerk + Vector3(80, 0, 0)); g.dag.uur = 15.01; m.n = 0; stap = 6; t = 0.0
		6: m.n = maxi(m.n, K.slagen); if t > 9.0: eis(m.n == 2 and K.slagen == 0, "drie uur is drie slagen"); stap = 7; t = 0.0; K.ganzen(); m.v = K.vlucht; m.p0 = K.vlucht.position
		7: if t > 4.0: eis(m.v.position.distance_to(m.p0) > 55.0 and m.v.multimesh.instance_count >= 17, "ganzen over: %d stuks" % m.v.multimesh.instance_count); g.dag.uur = 2.0; K.dier_t = 0.0; m.k = K.get_child_count(); stap = 8; t = 0.0
		8: if t > 2.0: eis(K.dier_t > 10.0, "s nachts slapen de vogels"); print("KLAAR  %d goed, %d fout" % [goed, fout]); return true
	return false
