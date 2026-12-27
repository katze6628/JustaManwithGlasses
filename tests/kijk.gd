extends "res://tests/studio.gd"
## portretten: gezicht, vuist, open hand, bewusteloos, rontgen
func _loop() -> void:
	get_window().size = Vector2i(420, 420); get_viewport().world_3d.environment.background_color = Color(.10, .105, .115)
	get_viewport().world_3d.environment.ambient_light_energy = .35
	print("start ", lijst)
	for a in lijst:
		if f: f.queue_free()
		f = nieuw(a); f.basis_houding = M.RELAX; f.in_gevecht = false; seed(5)
		for q in 80: f.tick(.016)
		print("klaar ", a)
		f.knip_t = 2.0
		var n := 0
		for w in 8:
			var c: Vector3; var r: Vector3; var af := .95; cam.fov = 22
			match w:
				0: c = f.jp[4] + Vector3(0, .07, 0); r = Vector3(.25, .02, -1)
				1: c = f.jp[4] + Vector3(0, .07, 0); r = Vector3(-1, .02, -.25)
				2: c = f.jp[10] + Vector3(0, -.06, 0); r = Vector3(.8, .1, -.7); af = .8
				3:
					if OS.has_environment("GIPS"): f.zet_gips(1)
					f.in_gevecht = true; f.basis_houding = M.GUARD
					for q in 80: f.tick(.016)
					c = f.jp[10]; r = Vector3(.3, .1, -1); af = .8
				4: c = f.jp[10]; r = Vector3(-.5, .15, -1); af = .75; c = f.jp[7]
				5:
					for h in 5: f.gezicht(-1.0 if h % 2 else 1.0, 1.9, ["recht", "", "kin"][h % 3])
					f.breek("neus", 1.0)
					f.speel("dreun"); f.zet(Fighter.S.GERAAKT); f.stun = .9
					for q in 14: f.tick(.016)
					c = f.jp[4] + f.global_basis * f.B[4] * Vector3(0, .07, 0); r = f.global_basis * f.B[4] * Vector3(.2, .05, -1)
				6:
					f.clip = {}; f.zet(Fighter.S.VRIJ); f.in_gevecht = false; f.basis_houding = M.RELAX
					for q in 300: f.tick(.016)
					f.uitgeschakeld = true; f.state = Fighter.S.NEER; f.slaapt = 1.0; f._gezicht(0.0); c = f.jp[4] + Vector3(0, .09, 0); r = Vector3(.1, .02, -1); af = .5
				7: f.state = Fighter.S.VRIJ; f.rontgen(true); c = f.jp[4] + Vector3(0, .05, 0); r = Vector3(-.7, .02, -1)
			cam.position = c + r.normalized() * af; cam.look_at(c)
			await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_jpg("/tmp/studio/%s_%d.jpg" % [a, w], .95)
	get_tree().quit()
