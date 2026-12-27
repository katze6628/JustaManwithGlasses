extends "res://tests/studio.gd"
## meet hoe lichamen vallen: hoogste punt heup, tijd tot de grond, afstand
func _loop() -> void:
	var beeld := DisplayServer.get_name() != "headless"
	for nr in 12:
		if f: f.queue_free()
		f = nieuw("kevin"); seed(nr); var c: Dictionary = M.CLIPS[["zwaai", "opstoot", "cross", "plank"][nr % 4]]; f.stijf_kans = 0.0
		var dir := Vector3(c.get("zij", 0.0) * .9, c.get("omhoog", 0.0) * 1.1, 1).normalized(); f.stijf_kans = float(nr % 2); f.hp = 1
		var k: float = c.kracht
		f.val(Vector3(dir.x, 0, dir.z).normalized() * (.75 + k * .42), Vector3(dir.x, clampf(dir.y, 0, 1) * .45, dir.z) * (1.0 + k * .45)); f.uitgeschakeld = true
		var t := 0.0; var hy: float = 0; var ky: float = 0; var neer := -1.0; var s := 0; var p0: Vector3 = f.P[0]; var vmax := 0.0
		while t < 3.0:
			f.stop = 0; f.tick(1.0 / 60); t += 1.0 / 60; hy = maxf(hy, f.P[0].y); ky = maxf(ky, f.P[2].y)
			for i in 15: vmax = maxf(vmax, (f.P[i] - f.Q[i]).length() * 120)
			if neer < 0 and f.P[2].y < .22 and f.P[0].y < .22: neer = t
			if beeld and nr < 4 and s < 8 and t >= [.02, .15, .3, .45, .6, .8, 1.1, 2.5][s]:
				cam.position = Vector3(3.6, 1.3, .9); cam.look_at(Vector3(0, .7, .6))
				await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_jpg("/tmp/studio/val%d_%d.jpg" % [nr, s], .92); s += 1
		print("val %d stijf=%d heuptop=%.2f kopTop=%.2f neer=%.2fs afstand=%.2f vmax=%.1f eind=%.2f" % [nr, nr % 2, hy, ky, neer, Vector2(f.P[0].x - p0.x, f.P[0].z - p0.z).length(), vmax, f.P[0].y])
	get_tree().quit()
