extends SceneTree
## Beelden van dijk, winkelwagens, kabouterkraam en de ruzie met Cor.
var g; var f := 0; var i := int(OS.get_environment("VAN")); var t := 0.0; var c: Camera3D; var gezet := false
func _initialize() -> void: seed(5); g = load("res://" + (OS.get_environment("SCENE") if OS.get_environment("SCENE") != "" else "scenes/open_wereld.tscn")).instantiate(); root.add_child(g)
func _nul() -> float: return 0.0
func zet(p: Vector3, y: float) -> void: g.spel.reis(p); g.jebbe.plaats(p, y); g.cy = y; g.vorig_p = Vector3.INF
func kijk(a: Vector3, b: Vector3) -> void: c.look_at_from_position(a, b); c.current = true
func _process(d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; var K = g.spel.kar; var R = g.spel.ruzie; g.tekst.visible = false; g.tekst.text = ""
	if f == 3: g.verkeer.aantal = 0; g.kies_karakter("juan"); K.stuur = _nul; c = Camera3D.new(); c.fov = 55; root.add_child(c); RenderingServer.render_loop_enabled = false
	if f < 6: return false
	t += d; var T: float = [1.0, 1.0, 5.6, 1.5, 3.0, 1.0][i]
	if not gezet:
		gezet = true
		match i:
			0: zet(Vector3(299.1, 0, -24.1), PI); K._pak(K.karren[3])
			2: K._laatlos(0.0); K.karren[4].p = Vector2(300, -17); K.karren[4].yaw = PI; g.spel.meld("kar", {"a": "erin", "i": 4, "naam": "juan", "kl": [Color.WHITE, 0.0, Color.WHITE], "speler": 1}); K.karren[4].v = Vector2(0, 4)
			3: K._tik(K.karren[4], .016); zet(Vector3(303, 0, 40), 0.0)
			4: for x in g.spel.kar.pins: x.terug()
	if i == 4 and t < .05: zet(Vector3(42.4, 0, 12.2), -PI / 2); R.gebeurt({"a": "begin"}, 1); R.cor.p = Vector2(46.8, 11.6); R._fase(R.F.VECHT, "stoel"); R.pauze = 9.0; R.gebeurt({"a": "pak", "i": 11, "c": "cor"}, 1); R.pak_t = -9.0; R.cor.dir = Vector2(-1, 0); R.gebeurt({"a": "pak", "i": 1}, 1); R.ik_hp = 64.0; R.hp = 79.0
	if i == 4: R.pak_t = -5.0
	RenderingServer.render_loop_enabled = t > T - .35
	if t < T: return false
	match i:
		0: kijk(Vector3(302.6, 9.9, -26.6), Vector3(299.4, 8.6, -20))
		1: kijk(Vector3(308, 4.4, 43), Vector3(299.5, 3.0, 4))
		2: var w = K.karren[4]; kijk(Vector3(w.p.x + 2.2, w.h + 1.5, w.p.y + 3.2), Vector3(w.p.x, w.h + .8, w.p.y))
		3: kijk(Vector3(304.5, 2.2, 30.0), Vector3(299.6, .4, 38))
		4: kijk(Vector3(41.2, 2.0, 15.6), Vector3(45.0, 1.0, 11.4))
		5: kijk(Vector3(38.2, 1.5, 16.0), Vector3(34.4, .5, 12.6))
	if t < T + .30: return false
	root.get_texture().get_image().save_png("/tmp/kf/film%d.png" % i); i += 1; t = 0.0; gezet = false; RenderingServer.render_loop_enabled = false; return i >= 6
