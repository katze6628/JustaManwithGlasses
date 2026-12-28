extends SceneTree
## Vaste camerastandpunten in tegels (2x2 of 3x3), zodat grote beelden ook met weinig geheugen lukken.
## SCENE, FILTER="0,4", TEGELS=2, UIT=/map, KWAL
var P: Array = load("res://tests/nl_tour.gd").P; var g; var f := 0; var lijst: Array; var n := 0; var t := 0; var T := 2; var uit := "/tmp/gf"; var beeld: Image; var cam: Camera3D; var W := 20
func _initialize() -> void:
	if OS.has_environment("W"): W = int(OS.get_environment("W"))
	seed(5); T = int(OS.get_environment("TEGELS")) if OS.has_environment("TEGELS") else 2; uit = OS.get_environment("UIT") if OS.has_environment("UIT") else uit; DirAccess.make_dir_recursive_absolute(uit); lijst = Array(OS.get_environment("FILTER").split(",")).map(func(x): return int(x)); RenderingServer.render_loop_enabled = false
	g = load(OS.get_environment("SCENE") if OS.has_environment("SCENE") else "res://scenes/open_wereld.tscn").instantiate(); g.set("tour", ""); g.nat = float(OS.get_environment("NAT")); root.add_child(g)
func _process(_d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1
	if f == 1:
		if n >= lijst.size(): OS.kill(OS.get_process_id()); return true
		var q: Array = P[lijst[n]]; g.gepauzeerd = true; g.tekst.visible = false; g.jebbe.visible = lijst[n] in [0, 7]; g.jebbe.plaats(Vector3(q[0].x, 0, q[0].z) + (q[1] - q[0]).normalized() * Vector3(1, 0, 1) * (3.0 if lijst[n] in [0, 7] else 0.0), atan2(-(q[1] - q[0]).x, -(q[1] - q[0]).z)); g.jebbe.tick(.05); g.tijd = q[2]; g._licht(1.0); g.wereld.tik(q[0], true); g.houder.position.y = g.wereld.hoogte(g.jebbe.position); cam = g.cam; cam.global_position = q[0]; cam.look_at(q[1]); g.regen.position = q[0] + Vector3(0, 3, 0); t = 0
		if g.has_method("na_foto"): g.na_foto(q[0])
		var s: Vector2i = root.size; beeld = Image.create(s.x * T, s.y * T, false, Image.FORMAT_RGB8)
	if f == 2:
		RenderingServer.render_loop_enabled = true; var near := .06; var h := 2.0 * near * tan(deg_to_rad(62.0) * .5); var asp := float(root.size.x) / root.size.y; var ix := t % T; var iy := t / T; cam.set_frustum(h / T, Vector2((ix - (T - 1) * .5) * h / T * asp, -(iy - (T - 1) * .5) * h / T), near, 900.0)
	if f == 2 + (W if t == 0 else 9):
		var im := root.get_texture().get_image(); im.convert(Image.FORMAT_RGB8); beeld.blit_rect(im, Rect2i(Vector2i.ZERO, im.get_size()), Vector2i((t % T) * im.get_width(), (t / T) * im.get_height())); t += 1; f = 1
		if t >= T * T:
			beeld.save_png("%s/%02d.png" % [uit, lijst[n]]); print("foto %d  tekenopdrachten %d  driehoeken %.2f mln" % [lijst[n], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1e6]); n += 1; f = 0; RenderingServer.render_loop_enabled = false
	return false
