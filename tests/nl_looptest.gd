extends SceneTree
## Meet hoe vloeiend Jebbe loopt: glijden van de standvoet, schokken in heup en knie. Met STRIP=1 ook een plaatjesstrip.
class W: func duw_uit(p, _r): return p
class G extends Node3D:
	var wereld = W.new(); var stappen := 0
	func stap(_a, _b, _c) -> void: stappen += 1
	func contact_speciaal(_a, _b) -> void: pass
	func drup(_a = null, _b = null, _c = null) -> void: pass
	func plank_valt(_a) -> void: pass
	func lijf_valt(_a, _b, _c) -> void: pass
var g; var j; var f := 0; var strip := OS.get_environment("STRIP") == "1"; var beeld: Image; var n := 0; var cam; var rij := []; var HZ := 60.0
func _initialize() -> void:
	RenderingServer.global_shader_parameter_add("nl_nat", RenderingServer.GLOBAL_VAR_TYPE_FLOAT, 0.0); RenderingServer.global_shader_parameter_add("nl_avond", RenderingServer.GLOBAL_VAR_TYPE_FLOAT, 0.0)
	g = G.new(); root.add_child(g); var F = load(OS.get_environment("FIGHTER") if OS.has_environment("FIGHTER") else "res://scripts/fighter.gd"); j = F.new(); g.add_child(j); j.setup(load("res://assets/mens/jebbe.res"), g, {}); j.speler = true; j.basis_houding = F.M.RELAX; j.in_gevecht = false; j.plaats(Vector3.ZERO, 0)
	if strip:
		root.size = Vector2i(200, 330); cam = Camera3D.new(); root.add_child(cam); cam.fov = 34; var l := DirectionalLight3D.new(); l.rotation = Vector3(-.8, .6, 0); root.add_child(l); var we := WorldEnvironment.new(); we.environment = Environment.new(); we.environment.background_mode = Environment.BG_COLOR; we.environment.background_color = Color(.55, .57, .6); we.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; we.environment.ambient_light_color = Color(.7, .7, .75); root.add_child(we); var pl := MeshInstance3D.new(); pl.mesh = PlaneMesh.new(); pl.mesh.size = Vector2(200, 200); root.add_child(pl); cam.make_current(); beeld = Image.create(200 * 10, 330 * 4, false, Image.FORMAT_RGB8)
func wens(t: float) -> Array:      # richting, snelheid
	if t < 1.0: return [Vector3.ZERO, 2.5]
	if t < 5.0: return [Vector3(0, 0, -1), 2.5]
	if t < 7.5: return [Vector3(1, 0, 0), 2.5]
	if t < 12.0: return [Vector3(1, 0, 0), 5.6]
	if t < 14.0: return [Vector3.ZERO, 2.5]
	return [Vector3(-1, 0, 0), 2.5]
func tel() -> void:
	var kn := []
	for i in 2: var a: Vector3 = j.jp[12 + i * 3] - j.jp[11 + i * 3]; var b: Vector3 = j.jp[13 + i * 3] - j.jp[12 + i * 3]; kn.append(a.angle_to(b))
	rij.append([j.position + Basis(Vector3.UP, j.yaw) * j.hips_pos * j.maat, kn, [j.jp[13], j.jp[16]], [j.foot[0], j.foot[1]], j.jp[7], j.yaw, j.last_v.length()])
func rapport() -> void:
	for d in [["wegwandelen", 1.0, 2.2], ["wandelen", 2.5, 5.0], ["bocht", 5.0, 6.0], ["naar rennen", 7.5, 8.8], ["rennen", 9.0, 12.0], ["stoppen", 12.0, 13.4], ["omdraaien", 14.0, 15.8]]:
		var h := 0.0; var k := 0.0; var sl := 0.0; var ns := 0; var c := 0; var hy := [9.0, -9.0]; var mxk := 0.0; var gy := 0.0
		for q in range(int(d[1] * HZ) + 1, int(d[2] * HZ) - 1):
			var a: Array = rij[q - 1]; var b: Array = rij[q]; var e: Array = rij[q + 1]; h += (e[0] - 2 * b[0] + a[0]).length_squared(); hy = [minf(hy[0], b[0].y), maxf(hy[1], b[0].y)]; gy = maxf(gy, absf(angle_difference(a[5], b[5])) * HZ)
			for i in 2:
				var x: float = absf(e[1][i] - 2 * b[1][i] + a[1][i]) * HZ * HZ; k += x * x; mxk = maxf(mxk, x)
				if b[3][i].y < .012 and a[3][i].y < .012: sl += Vector2(b[3][i].x - a[3][i].x, b[3][i].z - a[3][i].z).length() * HZ; ns += 1
			c += 1
		print("%-12s heup-versnelling %5.1f m/s2  heup op en neer %4.1f cm  knie-schok gem %5.0f max %5.0f rad/s2  voet glijdt %.2f m/s  draaien tot %.1f rad/s" % [d[0], sqrt(h / c) * HZ * HZ, (hy[1] - hy[0]) * 100, sqrt(k / c), mxk, sl / maxf(1, ns), gy])
func _process(_d: float) -> bool:
	if not strip:
		for i in int(16 * HZ): var w := wens(i / HZ); j.wil.move = w[0]; j.snelheid = lerpf(j.snelheid, w[1], .08); j.tick(1 / HZ); tel()
		rapport(); return true
	f += 1
	if f % 4 == 0:
		var im := root.get_texture().get_image(); im.convert(Image.FORMAT_RGB8); im.resize(int(330.0 * im.get_width() / im.get_height()), 330, Image.INTERPOLATE_LANCZOS); beeld.blit_rect(im, Rect2i(im.get_width() / 2 - 100, 0, 200, 330), Vector2i((n % 10) * 200, (n / 10) * 330)); n += 1
		if n >= 40: beeld.save_png(OS.get_environment("UIT")); OS.kill(OS.get_process_id()); return true
	elif f % 4 == 1:
		if n % 10 == 0: j.plaats(Vector3.ZERO, 0); j.walk = Vector3.ZERO; rij.clear()
		var t: float = [3.0, 9.6, 1.0, 12.0][n / 10] + (n % 10) * [.11, .075, .11, .11][n / 10]
		while rij.size() < int(t * 60): var w := wens(rij.size() / 60.0); j.wil.move = w[0]; j.snelheid = lerpf(j.snelheid, w[1], .08); j.tick(1 / 60.0); tel()
		var zij := Basis(Vector3.UP, j.yaw) * Vector3(1, 0, 0); cam.position = j.position + zij * 3.4 + Vector3(0, .95, 0); cam.look_at(j.position + Vector3(0, .88, 0))
	return false
