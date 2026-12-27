extends RefCounted
## Fotorondje langs de testlocatie: godot --path . res://scenes/open_wereld.tscn -- --tour=map
var g; var uit := ""; var i := -1; var f := 0; var n := 0; static var zelf
const P := [[Vector3(-3.4, 1.6, 33), Vector3(-1, 1.7, 0), 0], [Vector3(1.2, 1.5, 20), Vector3(-9, 2.6, 6), 0], [Vector3(-5.2, 1.3, 9), Vector3(4, .8, 2), 0], [Vector3(66.5, 1.7, 24), Vector3(48, 2, -8), 0], [Vector3(52, 1.8, -16), Vector3(76, 5, 6), 0], [Vector3(50, 2.6, 44), Vector3(62, 0, 62), 0], [Vector3(-240, 1.6, 50), Vector3(-262, .2, 20), 0], [Vector3(-3.4, 1.6, 33), Vector3(-1, 1.7, 0), 2], [Vector3(66.5, 1.7, 24), Vector3(48, 2, -8), 1], [Vector3(-4.4, 1.0, 14), Vector3(-8.3, 1.4, 11), 0], [Vector3(244, 1.7, 30), Vector3(256, 3, 0), 0], [Vector3(-29.4, 1.6, 40), Vector3(-29.4, 1.6, 0), 0]]
func start(m, d: String) -> void: g = m; uit = d; zelf = self; DirAccess.make_dir_recursive_absolute(d); g.get_tree().process_frame.connect(_f); RenderingServer.render_loop_enabled = false
func _f() -> void:
	f += 1; var keus := OS.get_environment("FILTER")
	if i >= 0 and f <= 3:
		var q: Array = P[i]; g.jebbe.plaats(Vector3(q[0].x, 0, q[0].z) + (q[1] - q[0]).normalized() * Vector3(1, 0, 1) * (3.0 if i in [0, 7] else 0.0), atan2(-(q[1] - q[0]).x, -(q[1] - q[0]).z)); g.jebbe.tick(.05); g.tijd = q[2]; g._licht(1.0); g.wereld.tik(q[0], true); g.jebbe.visible = i in [0, 7]
	if i >= 0: g.houder.position.y = g.wereld.hoogte(g.jebbe.position); g.cam.global_position = P[i][0]; g.cam.look_at(P[i][1]); g.gepauzeerd = f > 3; g.tekst.visible = false; g.regen.position = P[i][0] + Vector3(0, 3, 0); RenderingServer.render_loop_enabled = f > 4
	if i < 0 or f > int(OS.get_environment("BEELDEN") if OS.has_environment("BEELDEN") else "14"):
		if i >= 0:
			if DisplayServer.get_name() != "headless": g.get_viewport().get_texture().get_image().save_png("%s/%02d.png" % [uit, i])
			print("foto %d  tekenopdrachten %d  driehoeken %.2f mln  vakken %d" % [i, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1e6, g.wereld.vakken.size()])
		i += 1; f = 0; RenderingServer.render_loop_enabled = false; g.gepauzeerd = false
		while i < P.size() and keus != "" and not str(i) in keus.split(","): i += 1
		if i >= P.size(): g.get_tree().quit()
