extends SceneTree
var f := 0; var mm: MultiMesh
func _initialize() -> void:
	var V = load("res://scripts/nl_vogels.gd"); mm = MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.use_colors = true; mm.mesh = V.mesh(); mm.instance_count = 6
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; root.add_child(mi)
	for i in 6: mm.set_instance_color(i, Color.WHITE); mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, [0.6, 1.6, 2.6, .9, 1.2, 4.0][i]), Vector3((i % 3 - 1) * .45, -.15 if i < 3 else .3, 0))); mm.set_instance_custom_data(i, Color(1.0 if i > 2 else 0.0, 1.0 if i == 1 else 0.0, i * .17, 1.0 if i in [2, 5] else 0.0))
	var c := Camera3D.new(); root.add_child(c); c.look_at_from_position(Vector3(0, .55, 1.5), Vector3(0, .18, 0)); c.fov = 45; var l := DirectionalLight3D.new(); root.add_child(l); l.rotation = Vector3(-.9, .5, 0); var e := WorldEnvironment.new(); var n := Environment.new(); n.background_mode = Environment.BG_COLOR; n.background_color = Color(.5, .55, .6); n.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; n.ambient_light_color = Color.WHITE; n.ambient_light_energy = .5; e.environment = n; root.add_child(e)
func _process(_d: float) -> bool:
	f += 1
	if f == 6: root.get_texture().get_image().save_png("/tmp/st/duif.png"); return true
	return false
