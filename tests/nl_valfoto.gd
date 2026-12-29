extends SceneTree
## Vier beelden van een val, plus het kaartje bij de bloemen
var g; var c: Camera3D; var f := 0; var i := 0; var t := 0.0; var snap := -1; var s; var o := 0
const T := [.30, .55, .85, 4.0]
func _initialize() -> void: seed(5); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func _process(d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; g.nat = 0.0; g.tekst.visible = false; g.rijder.midden.text = ""
	if f == 3:
		for q in g.verkeer.wagens.duplicate(): g.verkeer._weg(q)
		g.verkeer.aantal = 0; g.buurt.aantal_f = 0; g.buurt.aantal_l = 0; g._licht(1.0); g.kies_karakter("juan"); g.jebbe.plaats(Vector3(-3.5, 0, 34.2), 0); c = Camera3D.new(); c.fov = 42; root.add_child(c); RenderingServer.render_loop_enabled = false
	if f < 6: return false
	c.look_at_from_position(Vector3(.6, 1.1, 32.2), Vector3(-3.3, .75, 31.6)); c.current = true
	if snap >= 0:
		snap += 1
		if snap > 4: root.get_texture().get_image().save_png("/tmp/kf/film%d.png" % i); print("beeld ", i); snap = -1; i += 1; s = null; RenderingServer.render_loop_enabled = false; g.gepauzeerd = false
		return i > 3
	if s == null:
		for q in g.buurt.slacht.duplicate(): g.buurt.slacht.erase(q); q.queue_free()
		seed(9); var w = g.buurt._maak_loper("daan", 5, ""); w.p = Vector2(-3.5, 32.6); w.dir = Vector2(0, 1); g.buurt._houding(w, .016); w.n.position = Vector3(w.p.x, g.wereld.hoogte(Vector3(w.p.x, 0, w.p.y)), w.p.y); g.buurt.lopers.append(w); s = g.spel.geweld.neer(w, Vector3(0, .4, -2.2)); s.bestuurder = false

	if s.t >= T[i]: g.gepauzeerd = true; snap = 0; RenderingServer.render_loop_enabled = true
	return i > 3
