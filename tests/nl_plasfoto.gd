extends SceneTree
## Los plassen van opzij: grond, muur en tegen een voorbijganger. Plus de wolk van een grote scheet.
var g; var f := 0; var i := 0; var w = null; var t := 0.0; var in_ := true; var c: Camera3D
func _initialize() -> void: seed(5); g = load("res://" + (OS.get_environment("SCENE") if OS.get_environment("SCENE") != "" else "scenes/open_wereld.tscn")).instantiate(); root.add_child(g)
func _in() -> bool: return in_
func _process(_d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; var P = g.spel.plassen; g.tekst.visible = false
	if f == 3: g.verkeer.aantal = 0; g.buurt.aantal_f = 0; g.kies_karakter("jebbe"); P.vast = _in; c = Camera3D.new(); c.fov = 42; root.add_child(c); c.current = true
	if f < 20: return false
	if t == 0.0:
		var p := Vector3(-3.5, 0, 33); var yaw := 0.0; g.cp = -.35; P.blaas = 1.0; in_ = true
		if i == 1: w = g.buurt.lopers.filter(func(q): return not q.vast and q.n.visible)[0]; w.v0 = 0.0; w.v = 0.0; p = Vector3(w.p.x, 0, w.p.y + 1.05); g.cp = -.05
		if i == 2: g.kies_karakter("juan")
		g.jebbe.plaats(p, yaw); g.cy = yaw; g.vorig_p = Vector3.INF; var m := p + Vector3(0, .85, -.6); c.look_at_from_position(m + (Vector3(2.7, .45, .5) if i < 2 else Vector3(2.6, .5, 2.6)), m)
		if i < 2: P.druk()
		else: g.spel.scheet.laat(3, true)
	t += 1.0 / 30.0; var T: float = [3.2, 1.5, 2.6][i]; RenderingServer.render_loop_enabled = t > T - (.4 if i < 2 else 1.6)
	if t >= T: root.get_texture().get_image().save_png("/tmp/kf/scheet%d.png" % i); i += 1; t = 0.0; P.klaar(); g.jebbe.clip = {}; g.jebbe.zet(g.Fighter.S.VRIJ)
	return i >= 3
