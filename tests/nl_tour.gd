extends RefCounted
## Fotorondje langs de testlocatie: godot --path . res://scenes/open_wereld.tscn -- --tour=map
var g; var uit := ""; var i := -1; var f := 0; var n := 0; static var zelf
const P := [[Vector3(-3.4, 1.6, 33), Vector3(-1, 1.7, 0), 0], [Vector3(1.2, 1.5, 20), Vector3(-9, 2.6, 6), 0], [Vector3(-5.2, 1.3, 9), Vector3(4, .8, 2), 0], [Vector3(66.5, 1.7, 24), Vector3(48, 2, -8), 0], [Vector3(52, 1.8, -16), Vector3(76, 5, 6), 0], [Vector3(50, 2.6, 44), Vector3(62, 0, 62), 0], [Vector3(-240, 1.6, 50), Vector3(-262, .2, 20), 0], [Vector3(-3.4, 1.6, 33), Vector3(-1, 1.7, 0), 2], [Vector3(66.5, 1.7, 24), Vector3(48, 2, -8), 1], [Vector3(-4.4, 1.0, 14), Vector3(-8.3, 1.4, 11), 0], [Vector3(244, 1.7, 30), Vector3(256, 3, 0), 0], [Vector3(-29.4, 1.6, 40), Vector3(-29.4, 1.6, 0), 0], [Vector3(240, 0, 40), Vector3(60, 0, 60), 0, "ring"], [Vector3(66, 0, 0), Vector3(60, 0, 60), 0, "bocht"], [Vector3(66, 0, 24), Vector3(60, 0, 60), 2, "weg"], [Vector3(-6, 0, 52), Vector3(0, 0, 60), 0, "drempel"], [Vector3(60, 0, 40), Vector3(60, 0, 60), 0, "fiets"], [Vector3(66, 0, 48), Vector3(60, 0, 60), 0, "fbocht"], [Vector3(66, 0, 20), Vector3(60, 0, 60), 0, "hond"], [Vector3(66, 0, 20), Vector3(60, 0, 60), 0, "paraplu"], [Vector3(66, 0, 10), Vector3(60, 0, 60), 0, "rook"], [Vector3(-3.5, 0, 0), Vector3(60, 0, 60), 0, "armen"], [Vector3(60, 0, 44), Vector3(60, 0, 60), 0, "sta"], [Vector3(-6, 0, 50), Vector3(60, 0, 60), 2, "fiets"]]
func start(m, d: String) -> void: g = m; uit = d; zelf = self; DirAccess.make_dir_recursive_absolute(d); g.get_tree().process_frame.connect(_f); RenderingServer.render_loop_enabled = false
var wag
func if_auto() -> void:
	## rijdende auto opzoeken en er schuin voor gaan staan
	if P[i].size() < 4: return
	if P[i][3] in ["fiets", "fbocht", "hond", "paraplu", "rook", "armen", "sta"]: _wie(P[i][3]); return
	var V = g.verkeer; var st: String = P[i][3]
	if f == 3:
		V.vul(); wag = null
		for n in 1500:
			V.tik(.04); g.jebbe.position = P[i][0]
			for w in V.wagens:
				if w.t < 2 and w.v > 2.5 and ((st == "ring" and w.pad.knoop and w.pad.ring and w.gier < -.35) or (st == "bocht" and w.pad.knoop and not w.pad.ring and absf(w.stuur) > .35) or (st == "weg" and w.v > 9 and not w.pad.knoop) or (st == "drempel" and w.pad.d % 2 == 0 and absf(absf(w.f.y - roundf(w.f.y / 120.0) * 120) - 23) < .4)): wag = w; break
			if wag: break
		if wag: print("foto van auto ", wag.pad.d, " v ", wag.v, " stuur ", rad_to_deg(wag.stuur))
	if wag and f >= 3:
		var c: Vector2 = wag.midden(); var a := Vector2(-wag.fwd.y, wag.fwd.x); var q: Vector2 = (c + wag.fwd * 5.2 - a * 3.6) if i != 15 else (c + wag.fwd * 2.2 - a * 3.4); g.cam.global_position = Vector3(q.x, 1.15 if i != 15 else .7, q.y); g.cam.look_at(Vector3(c.x, .55, c.y))
func _wie(st: String) -> void:
	var U = g.buurt; var V = g.verkeer
	if f == 3:
		wag = null; g.cam.global_position = P[i][0] + Vector3(0, 1.6, 0)
		for w in U.fietsers.duplicate() + U.lopers.duplicate(): U._weg(w)
		V.vul(); U.vul()
		for n in 2500:
			V.tik(.04); U.tik(.04); g.jebbe.position = P[i][0]
			for w in U.fietsers:
				if w.af < 40 and ((st == "fiets" and w.v > 3.5 and w.trapt and not w.pad.knoop) or (st == "fbocht" and w.pad.knoop and absf(w.leun) > .14) or (st == "sta" and w.sta > 1.0)): wag = w; break
			for w in U.lopers:
				if w.af < 60 and w.soort == st and (w.vast or (w.v > .7 and n > 60)) and (st != "rook" or fposmod(w.klok, 9.0) > 2.0 and fposmod(w.klok, 9.0) < 2.8): wag = w; break
			if wag: break
		if wag:
			wag.af = 3.0; print("foto van ", st, " ", wag.id)
			if st in ["fiets", "fbocht", "sta"]: U.teller = 12 * 6 - wag.denk; U._zet_fiets(wag, .016); print("  leun %.1f stuur %.1f v %.1f" % [rad_to_deg(wag.leun), rad_to_deg(wag.stuur), wag.v])
			else: U._houding(wag, .016)
	if wag and f >= 3:
		var fi: bool = st in ["fiets", "fbocht", "sta"]; var c: Vector2 = wag.c if fi else wag.p; var fw: Vector2 = wag.fwd if fi else wag.dir; var a := Vector2(-fw.y, fw.x); var q: Vector2 = c + fw * (2.6 if fi else 2.7) + a * (2.4 if fi else 1.5) * (-1.0 if st != "fiets" else 1.0); g.cam.global_position = Vector3(q.x, 1.45, q.y); g.cam.look_at(Vector3(c.x, .92, c.y))
func _f() -> void:
	f += 1; var keus := OS.get_environment("FILTER")
	if i >= 0 and f <= 3:
		var q: Array = P[i]; g.jebbe.plaats(Vector3(q[0].x, 0, q[0].z) + (q[1] - q[0]).normalized() * Vector3(1, 0, 1) * (3.0 if i in [0, 7] else 0.0), atan2(-(q[1] - q[0]).x, -(q[1] - q[0]).z)); g.jebbe.tick(.05); g.tijd = q[2]; g._licht(1.0); g.wereld.tik(q[0], true); g.jebbe.visible = i in [0, 7]
	if i >= 0: g.houder.position.y = g.wereld.hoogte(g.jebbe.position); g.cam.global_position = P[i][0]; g.cam.look_at(P[i][1]); g.gepauzeerd = f > 3; if_auto(); g.tekst.visible = false; g.regen.position = P[i][0] + Vector3(0, 3, 0); RenderingServer.render_loop_enabled = f > 4
	if i < 0 or f > int(OS.get_environment("BEELDEN") if OS.has_environment("BEELDEN") else "14"):
		if i >= 0:
			if DisplayServer.get_name() != "headless": g.get_viewport().get_texture().get_image().save_png("%s/%02d.png" % [uit, i])
			print("foto %d  tekenopdrachten %d  driehoeken %.2f mln  vakken %d" % [i, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1e6, g.wereld.vakken.size()])
		i += 1; f = 0; RenderingServer.render_loop_enabled = false; g.gepauzeerd = false
		while i < P.size() and keus != "" and not str(i) in keus.split(","): i += 1
		if i >= P.size(): g.get_tree().quit()
