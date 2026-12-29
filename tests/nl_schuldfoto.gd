extends SceneTree
var g; var c: Camera3D; var f := 0; var i := int(OS.get_environment("VANAF")); var t := 0.0; var b := false; var snap := -1; var in_ := false; var s
func ja() -> bool: return in_
func _initialize() -> void: seed(5); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func _process(d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; var X = g.spel.schuld; var W = g.spel.geweld; g.tekst.visible = false; g.tekst.text = ""; g.nat = 0.0
	if f == 3:
		for q in g.verkeer.wagens.duplicate(): g.verkeer._weg(q)
		g.verkeer.aantal = 0; g.buurt.aantal_f = 0; g.buurt.aantal_l = 0; W.vast = ja; W.mes_heb = true; g._licht(1.0); g.kies_karakter("juan"); c = Camera3D.new(); c.fov = 46; root.add_child(c); RenderingServer.render_loop_enabled = false
	if f < 6: return false
	t += d
	if snap >= 0:
		snap += 1
		if snap > 4: root.get_texture().get_image().save_png("/tmp/kf/film%d.png" % i); print("beeld ", i); snap = -1; i += 1; t = 0.0; b = false; RenderingServer.render_loop_enabled = false
		return i > 2
	var klaar := false
	match i:
		0:
			if not b: b = true; g.jebbe.plaats(Vector3(-3.5, 0, 33), 0); g.vorig_p = Vector3.INF; var w = g.buurt._maak_loper("mehmet", 5, ""); w.p = Vector2(-3.5, 31.9); w.dir = Vector2(0, 1); g.buurt.lopers.append(w); s = W.neer(w, Vector3(0, .3, -1.4))
			if t > 3.0 and W.werk == null: g.jebbe.plaats(Vector3(s.p.x + .7, 0, s.p.y), PI / 2); g.vorig_p = Vector3.INF; W.begin(s, "arm", 0); in_ = true
			if W.werk and W.werk.t > 1.2 and not s.has_meta("x"): s.set_meta("x", 1); X.smeek(s); X.telefoon(s); in_ = false; t = 100.0
			if t > 101.2 and t < 200.0: var h: Vector3 = s.mens.P[1]; c.look_at_from_position(h + Vector3(-1.7, 1.2, .9), h + Vector3(.2, .3, 0)); c.current = true; klaar = true
		1:
			if not b:
				b = true; W.stop()
				if s: g.buurt.slacht.erase(s); s.queue_free()
				X.bel = null; g.jebbe.plaats(Vector3(-3.5, 0, 60), 0); g.vorig_p = Vector3.INF; X.dood["mehmet"] = {"t": -999.0, "p": Vector2(-3.6, 31.5), "opgebiecht": false, "ik": true}; X.plekken["mehmet"] = X._plek("mehmet")
			if X.plekken.has("mehmet") and X.naast == null: X._zet_naast("mehmet")
			if t > 3.0: X.grijs = .5; var p: Vector3 = X.plekken.mehmet.position; g.jebbe.plaats(X.naast.position + Vector3(1.1, 0, .5), .4); g.vorig_p = Vector3.INF; c.look_at_from_position(p + Vector3(-1.6, 1.25, -2.3), p + Vector3(.3, .85, .6)); c.current = true; klaar = true
		2:
			var p: Vector3 = X.plekken.mehmet.position; g.rijder.midden.text = ""; var o: Node3D = X.plekken.mehmet; c.look_at_from_position(p + o.basis.z * 1.0 + Vector3(0, .75, 0), p + Vector3(0, .08, 0)); klaar = t > .3
	if klaar: snap = 0; RenderingServer.render_loop_enabled = true
	return i > 2
