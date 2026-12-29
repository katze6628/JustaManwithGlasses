extends SceneTree
var f := 0
func _initialize() -> void:
	var o := Node3D.new(); root.add_child(o); var M = load("res://scripts/nl_mens.gd")
	for i in 3: var m = M.new(); o.add_child(m); m.maak(["henk", "sanne", "truus"][i], Color(.2, .1, .1), 0.0, Color.WHITE); m.position = Vector3(-.6 + i * .6, 0, 0)
	var l := DirectionalLight3D.new(); l.rotation = Vector3(-.7, 2.6, 0); l.shadow_enabled = true; o.add_child(l); var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = 1; e.environment.background_color = Color(.4, .5, .6); e.environment.ambient_light_source = 2; e.environment.ambient_light_color = Color(.5, .5, .5); o.add_child(e)
	var c := Camera3D.new(); o.add_child(c); c.position = Vector3(0, 1.4, -2.2); c.look_at_from_position(c.position, Vector3(0, 1.1, 0)); c.current = true
func _process(_d: float) -> bool:
	f += 1
	if f == 60: root.get_texture().get_image().save_png("/tmp/st/mens%s.png" % OS.get_environment("NR"))
	return f > 60
