extends SceneTree
## Etalage: elk model van voren, van opzij en van achteren
var f := 0; var n := 0; var cam: Camera3D; var lijst: Array; var hoeken: Array; var auto: Node3D; var Auto_ = load("res://scripts/nl_auto.gd")
func _initialize() -> void:
	load("res://tests/nl_kijk.gd").toneel(self); cam = Camera3D.new(); cam.fov = 30; root.add_child(cam); lijst = OS.get_environment("ALLEEN").split(","); hoeken = [Vector3(-4.2, 1.5, -6.2), Vector3(8.4, 1.2, 0.2), Vector3(4.4, 1.9, 6.0), Vector3(0.6, 1.0, -7.2)]
func zet(naam: String) -> void:
	if auto: auto.queue_free()
	auto = Node3D.new(); root.add_child(auto); var t: int = Auto_.NAAM.find(naam); var m := MeshInstance3D.new()
	if OS.get_environment("KAAL") == "1":
		m.mesh = load("res://assets/nl/auto_%s_0.res" % naam); auto.add_child(m); var k := [[Color(.10, .13, .20), .28, 0.0], [Color(.02, .025, .03, .5), .03, 0], [Color(.02, .02, .021), .6, 0], [Color(.7, .7, .7), .15, 1.0], [Color(1, 1, 1), .1, 0], [Color(.4, .01, .01), .1, 0], [Color(1, 1, 1), .8, 0]]
		for i in 7:
			var q := StandardMaterial3D.new(); q.albedo_color = k[i][0]; q.roughness = k[i][1]; q.metallic = k[i][2]; if i == 0: q.clearcoat_enabled = true; q.clearcoat_roughness = .03
			if i == 1: q.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; q.cull_mode = BaseMaterial3D.CULL_DISABLED
			if i == 4: q.emission_enabled = true; q.emission = Color(.8, .85, .9)
			if i == 6: q.vertex_color_use_as_albedo = true
			m.set_surface_override_material(i, q)
	else: m.mesh = Auto_.heel(naam, 0); auto.add_child(m); m.set_instance_shader_parameter("lak", Vector4(.10, .13, .20, t))
	if OS.get_environment("KAAL") == "1":
		var T := {"hatch": [2.04, .89, -1.27, 1.29, .315], "station": [2.27, .905, -1.37, 1.40, .32], "bus": [2.45, .955, -1.50, 1.48, .325], "suv": [2.21, .93, -1.33, 1.35, .35], "mini": [1.78, .82, -1.16, 1.18, .29]}[naam] as Array
		for i in 4: var w := MeshInstance3D.new(); w.mesh = Auto_.wiel(0); auto.add_child(w); w.transform = Transform3D(Basis(Vector3.UP, PI if i % 2 == 0 else 0.0).scaled(Vector3.ONE * T[4] / .315), Vector3((T[1] - .115) * (-1 if i % 2 == 0 else 1), T[4], T[2] if i < 2 else T[3]))
func _process(_d: float) -> bool:
	f += 1
	if f % 6 == 1:
		if n >= lijst.size() * 4: return true
		if n % 4 == 0: zet(lijst[n / 4])
		cam.position = hoeken[n % 4]; cam.look_at(Vector3(0, .68, 0))
	if f % 6 == 0: root.get_texture().get_image().save_png("/tmp/kf/%02d.png" % n); n += 1
	return false
