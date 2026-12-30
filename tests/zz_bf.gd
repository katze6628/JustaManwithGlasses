extends SceneTree
var g; var f := 0; var i := 0; var cam: Camera3D; var n0 := 0
var S := []      # naam, plek (plan x,z, hoogte), kijk naar
func _initialize() -> void:
	seed(4); var u := OS.get_environment("SHOTS"); S = JSON.parse_string(FileAccess.get_file_as_string("/tmp/shots.json")); if u != "": S = S.filter(func(q): return q[0] in u.split(","))
	RenderingServer.render_loop_enabled = false; g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func _process(_d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1
	if f == 4: g.dag.uur = 14.0; g.dag.loopt = false; g.dag.weer = 0; g.dag.meteen(); cam = Camera3D.new(); cam.fov = 62; cam.far = 2500; root.add_child(cam);
	if f == 14: g.env.fog_density = .0006; g.env.fog_enabled = true; g.env.volumetric_fog_enabled = false; print("KLAAR mist ", g.env.fog_density, " ", g.env.fog_mode, " ", g.env.fog_depth_begin, " ", g.env.fog_depth_end); g.env.fog_enabled = false; g.process_mode = Node.PROCESS_MODE_DISABLED; n0 = f
	if f < 15: return false
	if i >= S.size(): quit(); return true
	var q: Array = S[i]; var B = g.wereld.Bolle.laad(); var fase := f - n0 - 6
	if fase == 0:
		var p := Vector3(q[1] + 6000.0, 0, q[2]); var t := Vector3(q[4] + 6000.0, 0, q[5]); p.y = B.land(q[1], q[2]) + q[3]; t.y = B.land(q[4], q[5]) + q[6]; var t0 := Time.get_ticks_msec(); g.wereld.tik(p, true); print("KLAAR  %s bouw %d ms, vakken %d" % [q[0], Time.get_ticks_msec() - t0, g.wereld.vakken.size()]); cam.position = p; cam.look_at(t); cam.make_current(); g.jebbe.visible = false
		for x in root.find_children("*", "CanvasLayer", true, false): x.visible = false
		if "kijk" in g.wereld: g.wereld.kijk = cam
	if fase == 6: RenderingServer.render_loop_enabled = true
	if fase == 11: root.get_texture().get_image().save_jpg("/tmp/bf_%s.jpg" % q[0], .88); RenderingServer.render_loop_enabled = false; i += 1; n0 = f - 5
	return false
