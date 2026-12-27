extends Node3D
## Bewegingsstudio: bekijk elke klap beeld voor beeld in neutraal licht.
## godot --path . res://tests/studio.tscn -- jab cross hoek
const Fighter := preload("res://scripts/fighter.gd")
const M := preload("res://scripts/moves.gd")
var wereld := self; var sfx := self
func duw_uit(p: Vector3, _r: float) -> Vector3: return p
func speel(_a, _b, _c := 0.0, _d := 1.0) -> void: pass
func stap(_a, _b, _c) -> void: pass
func contact_speciaal(_a, _b) -> void: pass
func lijf_valt(_a, _b, _c) -> void: pass
func plank_valt(_a) -> void: pass
func drup(_a) -> void: pass
var f; var pop; var lijst: Array = []; var i := 0; var k := 0; var cam: Camera3D; var N := 8
func _ready() -> void:
	var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(.22, .23, .25); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color.WHITE; e.ambient_light_energy = .45; e.tonemap_mode = Environment.TONE_MAPPER_ACES; e.tonemap_exposure = 1.3
	var w := WorldEnvironment.new(); w.environment = e; add_child(w)
	var l := DirectionalLight3D.new(); l.rotation = Vector3(-.9, .7, 0); l.light_energy = 1.6; l.shadow_enabled = true; add_child(l)
	var g := MeshInstance3D.new(); g.mesh = PlaneMesh.new(); g.mesh.size = Vector2(30, 30); add_child(g)
	cam = Camera3D.new(); cam.fov = 34; add_child(cam)
	for a in OS.get_cmdline_user_args(): lijst.append(a)
	call_deferred("_loop")
func nieuw(n: String):
	var x = Fighter.new(); add_child(x); x.setup(load("res://assets/mens/%s.res" % n), self, {"wallen": .85} if n == "jebbe" else ({"lichter": 2.1} if n == "roy" else {})); x.in_gevecht = true; x.basis_houding = M.GUARD
	for q in 40: x.tick(.016)
	return x
func _loop() -> void:
	for a in lijst:
		if a.begins_with("bot"):
			f = nieuw(a.get_slice("@", 1)); f.basis_houding = M.RELAX; f.in_gevecht = false; get_viewport().world_3d.environment.background_color = Color(.008, .018, .035)
			for st_ in 4:
				if st_ == 1: f.breek("kaak", 1.0)
				if st_ == 2: f.breek("jukL", 1.0); f.breek("neus", 1.0); f.breek("ribR", 1.0)
				f.rontgen(st_ < 3)
				for q in 60: f.tick(.016)
				for vw in 3:
					var c: Vector3 = (f.jp[4] + Vector3(0, .05, 0)) if vw < 2 else Vector3(0, .95, 0) + f.position; cam.fov = 20 if vw < 2 else 34; cam.position = c + Vector3([.45, -1.6, .8][vw], .05, -1).normalized() * (1.05 if vw < 2 else 3.3); cam.look_at(c)
					await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw
					get_viewport().get_texture().get_image().save_jpg("/tmp/studio/x%d_%d.jpg" % [vw, st_], .95)
			continue
		if a.begins_with("loop"):
			if f: f.queue_free()
			f = nieuw(a.get_slice("@", 1)); f.in_gevecht = false; f.basis_houding = M.RELAX; f.speler = true; f.snelheid = 2.55; f.hp = 30 if a.begins_with("loopmoe") else 100
			for q in 90: f.wil.move = Vector3(0, 0, -1); f.tick(.0166)
			for s in 8:
				for q in 7: f.wil.move = Vector3(0, 0, -1); f.tick(.0166)
				for vw in 3:
					var c: Vector3 = f.position + Vector3(0, .9, 0); cam.position = c + [Vector3(1, .12, -.12), Vector3(.25, .12, -1), Vector3(-.75, .25, .75)][vw].normalized() * 3.45; cam.look_at(c)
					await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw
					get_viewport().get_texture().get_image().save_jpg("/tmp/studio/%s_%d_%d.jpg" % [a, vw, s], .92)
			continue
		if a.begins_with("wond"):
			for stap_ in 4:
				if f: f.queue_free()
				f = nieuw(a.get_slice("@", 1)); seed(5); f.basis_houding = M.RELAX; f.in_gevecht = false
				for h in [0, 3, 8, 16][stap_]: f.gezicht(-1.0 if h % 3 else 1.0, 1.0 if h % 4 else 2.1, ["recht", "", "kin", "alles"][h % 4])
				if stap_ > 1: f.verwond(Vector3(.05, 1.3, -.115), .03, 0, 0, .8); f.verwond(f.J[10] + Vector3(.066, -.052, 0), .03, .2, .3, .5)
				for q in 400: f.tick(.02)
				for vw in 2:
					var c: Vector3 = f.jp[4] + Vector3(0, .02, 0); cam.fov = 20; cam.position = c + Vector3([.35, -.75][vw], .05, -1).normalized() * 1.25; cam.look_at(c)
					await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw
					get_viewport().get_texture().get_image().save_jpg("/tmp/studio/w_%s_%d_%d.jpg" % [a.get_slice("@", 1), vw, stap_], .95)
			cam.fov = 34; continue
		var wie: String = "jebbe"; var n: String = a
		if a.contains("@"): wie = a.get_slice("@", 1); n = a.get_slice("@", 0)
		if f: f.queue_free()
		f = nieuw(wie); var duur := 1.0; var basis: bool = n == n.to_upper()
		if basis:
			f.basis_houding = houding(n); f.in_gevecht = n in ["GUARD", "BLOCK"]
			if n == "BLOCK": f.wil.blok = true
			elif n != "GUARD": f.zet(Fighter.S.KNIEL if n in ["KNEEL"] else Fighter.S.DOET); f.speel("oprapen"); f.clip = {}
			for q in 60:
				if n != "GUARD" and n != "BLOCK": f.basis_houding = houding(n); f.state = Fighter.S.SMEEKT if n in ["BEG", "RELAX", "TOUGH", "HOLD", "HELD"] else f.state; f.clip = {}
				f._pose(.016); f.solve(.016)
		elif n.begins_with("op_"):
			f.opsta = n; f.zet(Fighter.S.OPSTAAN); duur = f.opsta_duur()
		else:
			f.zet(Fighter.S.AANVAL if n in ["jab","cross","hoek","zwaai","opstoot","plank"] else Fighter.S.DOET); f.speel(n); duur = f.clip.duur
		for view in 2:
			pass
		var t := 0.0
		for s in N:
			var tot := duur * s / (N - 1.0) if not basis else s * .25
			while t < tot - .004:
				t += .0083
				if basis: f._pose(.0083); f.solve(.0083)
				else: f.st += .0083; f.last_dt = .0083; f.solve(.0083)
			for vw in 3:
				var c: Vector3 = Vector3(0, .93, 0) + f.position; var r: Vector3 = [Vector3(1, .12, -.12), Vector3(.25, .12, -1), Vector3(-.75, .25, .75)][vw]
				cam.position = c + r.normalized() * 3.45; cam.look_at(c)
				await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw
				var im := get_viewport().get_texture().get_image(); im.save_jpg("/tmp/studio/%s_%d_%d.jpg" % [a, vw, s], .92)
	get_tree().quit()
func houding(n: String) -> Array:
	return {"GUARD": M.GUARD, "BLOCK": M.BLOCK, "RELAX": M.RELAX, "TOUGH": M.TOUGH, "HOLD": M.HOLD, "HELD": M.HELD, "BEG": M.BEG, "KNEEL": M.KNEEL}[n]
