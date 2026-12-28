extends SceneTree
## Beelden van een grote scheet naast een voorbijganger, van opzij.
var g; var f := 0; var i := 0; var w = null; var in_ := false; var t := 0.0; const T := [1.5, 2.9, 4.6]
func _initialize() -> void: seed(5); g = load("res://" + (OS.get_environment("SCENE") if OS.get_environment("SCENE") != "" else "scenes/open_wereld.tscn")).instantiate(); root.add_child(g)
func _process(_d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; var S = g.spel.scheet
	if f == 3: g.verkeer.aantal = 0; g.buurt.aantal_f = 0; g.kies_karakter("juan"); S.vast = func(): return in_
	if f == 20:
		var d := 1e9; g.tekst.visible = false
		for q in g.buurt.lopers: if not q.vast and q.p.distance_to(Vector2(g.jebbe.position.x, g.jebbe.position.z)) < d: d = q.p.distance_to(Vector2(g.jebbe.position.x, g.jebbe.position.z)); w = q
		w.v0 = 0.0; w.v = 0.0; w.dir = Vector2(0, 1); var p: Vector3 = g.wereld.duw_stil(Vector3(w.p.x + .5, 0, w.p.y - 1.5), .35); g.jebbe.plaats(p, atan2(-(p.x - w.p.x), -(p.z - w.p.y)) + 0.0); g.vorig_p = Vector3.INF; g.cpos = p + Vector3(0, 1.45, 0); S.druk(); in_ = true; var c := Camera3D.new(); root.add_child(c); c.fov = 45; var mid := Vector3((p.x + w.p.x) * .5, .95, (p.z + w.p.y) * .5); c.look_at_from_position(mid + Vector3(3.6, .5, -.6), mid); c.current = true
	if f < 20: return false
	t += 1.0 / 30.0; RenderingServer.render_loop_enabled = i < T.size() and t > T[i] - .7
	if t > 2.4: in_ = false
	if t >= T[i]: root.get_texture().get_image().save_png("/tmp/kf/scheet%d.png" % i); i += 1
	return i >= T.size()
