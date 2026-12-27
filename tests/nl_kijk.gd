extends SceneTree
## Proefopstelling voor de fietshouding: rijtje fietsers in verschillende standen, van opzij en van voren.
var f := 0; var cam: Camera3D; var fs := []; var shots := []
func _initialize() -> void:
	toneel(self)
	var S := load("res://scripts/nl_fiets.gd"); var namen: Array = ["anja", "sanne", "truus", "naomi", "mei", "henk", "mehmet", "daan"]
	for i in 8:
		var x = S.new(); root.add_child(x); x.maak(namen[i], 11 + i * 7); x.position = Vector3(i * 1.6, 0, 0); x.trap = i * PI / 4.0; fs.append(x)
	fs[1].wijs = [1.0, 0.0]; fs[1].kijk = 30.0; fs[4].telefoon = 1.0; fs[4].knik = 22.0; fs[5].zit = 0.0; fs[5].hel = .13; fs[5].trap = .9; fs[7].hel = -.16; fs[7].stuur = -.12
	for x in fs:
		x.zet(); x.rotation.z = x.hel
	cam = Camera3D.new(); cam.fov = 30; root.add_child(cam)
	for i in 8: shots.append([Vector3(i * 1.6 + 4.2, 1.15, -.05), Vector3(i * 1.6, .88, 0), i])
	for i in 4: shots.append([Vector3([1, 4, 5, 7][i] * 1.6 - 1.4, 1.35, -4.0), Vector3([1, 4, 5, 7][i] * 1.6, .9, 0), [1, 4, 5, 7][i]])
func _process(_d: float) -> bool:
	f += 1; var n := f / 4
	if n >= shots.size(): return true
	cam.position = shots[n][0]; cam.look_at(shots[n][1])
	for i in 8: fs[i].visible = i == shots[n][2]
	if f % 4 == 3: root.get_texture().get_image().save_png("/tmp/kf/%02d.png" % n)
	return false
static func toneel(t: SceneTree) -> void:
	for q in [["nl_nat", .3], ["nl_avond", 0.0]]: RenderingServer.global_shader_parameter_add(q[0], RenderingServer.GLOBAL_VAR_TYPE_FLOAT, q[1])
	var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(.55, .58, .6); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(.75, .8, .85); e.ambient_light_energy = .9; e.tonemap_mode = Environment.TONE_MAPPER_AGX; e.ssao_enabled = true; var we := WorldEnvironment.new(); we.environment = e; t.root.add_child(we)
	var z := DirectionalLight3D.new(); z.rotation = Vector3(-.9, .7, 0); z.light_energy = 1.1; z.shadow_enabled = true; t.root.add_child(z); var gr := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(600, 600); gr.mesh = pm; var gm := StandardMaterial3D.new(); var gt := GradientTexture2D.new(); gt.width = 64; gt.height = 64; var g_ := Gradient.new(); g_.set_color(0, Color(.26, .26, .26)); g_.set_color(1, Color(.33, .33, .33)); gt.gradient = g_; gt.fill_to = Vector2(1, 0); gm.albedo_texture = gt; gm.uv1_scale = Vector3(600, 600, 1); gr.material_override = gm; t.root.add_child(gr)
