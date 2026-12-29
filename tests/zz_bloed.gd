extends SceneTree
var f := 0
func _initialize() -> void:
	var o := Node3D.new(); root.add_child(o); for q in [["nl_nat", 0.0], ["nl_avond", 0.0]]: RenderingServer.global_shader_parameter_add(q[0], RenderingServer.GLOBAL_VAR_TYPE_FLOAT, q[1])
	var gr := MeshInstance3D.new(); var p := PlaneMesh.new(); p.size = Vector2(8, 8); gr.mesh = p; var gm := StandardMaterial3D.new(); gm.albedo_color = Color(.36, .36, .37); gm.roughness = .9; var n := NoiseTexture2D.new(); n.seamless = true; var fn := FastNoiseLite.new(); fn.frequency = .2; n.noise = fn; gm.albedo_texture = n; gm.uv1_scale = Vector3(12, 12, 1); gr.material_override = gm; o.add_child(gr)
	for i in 4:
		var m := MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = Vector2(2, 2); m.mesh = q; var s := ShaderMaterial.new(); s.shader = load("res://shaders/%s.gdshader" % ("plasje" if i == 0 else "bloed")); s.set_shader_parameter("zaad", i * 7.3); m.material_override = s; o.add_child(m); m.position = Vector3(-1.2 + i * .8, .01, 0); m.scale = Vector3.ONE * .36
		if i == 0: s.set_shader_parameter("kleur", Color(.24, .008, .006)); s.set_shader_parameter("dik", 1.0)
		if i == 3: s.set_shader_parameter("oud", 1.0)
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; var pl := PlaneMesh.new(); pl.size = Vector2(2, 2); mm.mesh = pl; mm.instance_count = 60
	for i in 60: var s := randf_range(.007, .02) * 1.6; mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, randf_range(-.6, .6)) * Basis.from_scale(Vector3(s, 1, s * randf_range(1, 3))), Vector3(randf_range(-1, 1), .012, randf_range(.5, 1.0)))); mm.set_instance_custom_data(i, Color(randf(), 0, 0, 0))
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; var sm := ShaderMaterial.new(); sm.shader = load("res://shaders/bloed.gdshader"); sm.set_shader_parameter("spet", 1.0); mi.material_override = sm; o.add_child(mi)
	var l := DirectionalLight3D.new(); l.rotation = Vector3(-.8, .6, 0); l.light_energy = 2.2; o.add_child(l); var e := WorldEnvironment.new(); var en := Environment.new(); en.background_mode = 2; var sk := Sky.new(); sk.sky_material = ProceduralSkyMaterial.new(); en.sky = sk; en.tonemap_mode = 4; e.environment = en; o.add_child(e)
	var c := Camera3D.new(); o.add_child(c); c.position = Vector3(0, 1.1, 1.5); c.look_at_from_position(c.position, Vector3(0, 0, .25)); c.fov = 55; c.current = true
func _process(_d: float) -> bool:
	f += 1
	if f == 12: root.get_texture().get_image().save_png("/tmp/st/bloed.png")
	return f > 12
