extends SceneTree
var g; var f := 0; var a; var n := 0; var wacht := 0; var t := 0.0; var p: Vector2; var d: Vector2; var ander
func _initialize() -> void: seed(7); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func _inv() -> Array: return [0.0, 0.0, false]
func _process(_d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1
	if f == 3:
		g.gepauzeerd = true; g.rijder.invoer = _inv; var rec: Dictionary = g.wereld.autos[g.wereld.autos.keys()[int(OS.get_environment("NR"))]]; d = Vector2(-sin(rec.yaw + .5), -cos(rec.yaw + .5)); p = Vector2(rec.p.x, rec.p.z)
		a = g.verkeer.uit_parkeervak({"p": Vector3(p.x - d.x * 7, 0, p.y - d.y * 7), "yaw": rec.yaw + .5, "t": 0, "c": Color(.32, .035, .035), "k": 0, "nodes": [], "v": {"d": []}, "box": AABB()}); g.jebbe.position = Vector3(p.x - d.x * 7, 0, p.y - d.y * 7); g.rijder.instappen(a); a.bak = 0; a.naar = 0
	if f < 4: return false
	if wacht > 0:
		wacht -= 1
		if wacht == 0:
			root.get_texture().get_image().save_png("/tmp/kf/%02d.png" % n); n += 1
			if n == 1: a.vel = d * 14.0; a.v = 14.0
			if n == 4: return true
		return false
	for i in ([1, 26, 20, 150][n]):
		t += 1 / 60.0; g.rijder.voor(1 / 60.0); g.verkeer.tik(1 / 60.0); g.rijder.na(1 / 60.0)
	for w in g.verkeer.wagens: if w != a and w.los: ander = w
	var q := Vector3(p.x, .8, p.y); g.cam.global_position = q + Vector3(-d.y, 0, d.x) * 6.5 + Vector3(0, 3.2, 0) - Vector3(d.x, 0, d.y) * 3; g.cam.look_at(q)
	print(n, " ander ", ander != null, " ", [ander.pos, ander.kort, ander.zacht != null, ander.y] if ander else ""); wacht = 3; return false
