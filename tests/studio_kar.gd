extends "res://tests/studio.gd"
func nieuw(n: String):
	var K = load("res://scripts/karakters.gd"); var x = Fighter.new(); add_child(x); x.setup(K.model(n), self, K.L[n].stijl); x.basis_houding = M.RELAX; x.in_gevecht = false
	for q in 40: x.tick(.016)
	return x
func _loop() -> void:
	var e := get_viewport().world_3d.environment; e.tonemap_mode = Environment.TONE_MAPPER_AGX; e.tonemap_exposure = 1.0; e.ambient_light_energy = .8; e.adjustment_enabled = true; e.adjustment_contrast = 1.14
	for c in get_children(): if c is DirectionalLight3D: c.light_energy = .62; c.light_angular_distance = 3.0
	var Mens = load("res://scripts/nl_mens.gd"); DirAccess.make_dir_recursive_absolute("/tmp/studio")
	for a in lijst:
		f = nieuw(a); f.position = Vector3.ZERO
		for vw in 7:
			var c: Vector3 = f.jp[4] + Vector3(0, .05, 0) if vw < 4 else Vector3(0, .95, 0); cam.fov = 20 if vw < 4 else 34; cam.position = c + [Vector3(.12, .03, -1), Vector3(-.75, .05, -.8), Vector3(1, .05, .02), Vector3(.5, .2, 1), Vector3(.3, .1, -1), Vector3(1, .05, 0), Vector3(0, .05, 1)][vw].normalized() * (1.15 if vw < 4 else 3.4); cam.look_at(c)
			for q in 3: f.tick(.016); await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("/tmp/studio/k_%s_%d.png" % [a, vw])
		f.queue_free(); var m = Mens.new(); add_child(m); m.maak(a, Color(.2, .2, .2), 0.0, Color.WHITE); m.romp(Vector3(0, m.J[0].y, 0), Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO)
		for i in 2: var sd := -1.0 if i == 0 else 1.0; m.been(i, Vector3(sd * .1, .09, 0), Vector3(0, 0, -1), Basis()); m.arm(i, Vector3(sd * .3, .85, -.05), Vector3(sd, 0, 1))
		m.klaar()
		for vw in 2:
			var c := Vector3(0, 1.62 * m.maat, 0) if vw == 0 else Vector3(0, .95, 0); cam.fov = 20 if vw == 0 else 34; cam.position = c + Vector3(.35, .05, -1).normalized() * (1.4 if vw == 0 else 3.4); cam.look_at(c); await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("/tmp/studio/m_%s_%d.png" % [a, vw])
		m.queue_free()
	get_tree().quit()
