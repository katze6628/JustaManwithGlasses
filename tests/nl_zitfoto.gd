extends SceneTree
## Jebbe achter het stuur: van buiten, door de ruit en vanaf zijn eigen plek
var g; var f := 0; var w; var n := 0; var wacht := 0
func _initialize() -> void: seed(4); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func _inv() -> Array: return [.3, .4, false]
func _process(_d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1
	if f < 3: return false
	if wacht > 0:
		wacht -= 1
		if wacht == 0: root.get_texture().get_image().save_png("/tmp/kf/%02d.png" % n); n += 1
		return n >= 4 and wacht == 0
	if not w:
		g.gepauzeerd = true; g.wereld.tik(Vector3(300, 0, 61), true); g.rijder.invoer = _inv; w = g.verkeer.uit_parkeervak({"p": Vector3(290, 0, 61.6), "yaw": -PI / 2, "t": int(OS.get_environment("TYPE")), "c": Color(.32, .035, .035), "k": 2, "nodes": [], "v": {"d": []}, "box": AABB()}); g.jebbe.position = Vector3(290, 0, 60); g.rijder.instappen(w)
	for i in 100 if n == 0 else 3: var dt := 1 / 60.0; g.roof.voor(dt); g.rijder.voor(dt); g.verkeer.tik(dt); g.buurt.tik(dt); g.rijder.camera(dt); g.rijder.na(dt); g.roof.na(dt)
	g.rijder.stand = 2 if n == 3 else 0
	w.deur_d = 0.0
	if n == 1: g.verkeer.aantal = 0; for q in g.verkeer.wagens.duplicate(): if q != w: g.verkeer._weg(q)
	if n > 0 and n < 3:
		var T: Transform3D = w.lijf.global_transform; g.cam.global_position = T * [Vector3.ZERO, Vector3(-3.4, 1.35, -.6), Vector3(-.5, 1.65, -4.0)][n]; g.cam.fov = 20; g.cam.look_at(T * Vector3(-.30, 1.05, .1))
	if n == 3: for i in 40: g.rijder.camera(.03)
	if n == 3: g.roof.na(.01)
	wacht = 3; return false
