extends SceneTree
var f := 0; var l := []
func _initialize() -> void:
	var M = load("res://scripts/nl_mens.gd"); var i := 0
	for n in ["els", "lotte", "aisha", "kees", "winston", "bram"]:
		var m = M.new(); root.add_child(m); m.maak(n, [Color(.10, .17, .22), Color(.34, .28, .19), Color(.24, .10, .16), Color(.09, .11, .07), Color(.045, .06, .10), Color(.20, .035, .035)][i], float(i % 3), Color(.42, .42, .47)); m.position = Vector3((i - 2.5) * .62, 0, 0); m.rotation.y = PI
		m.romp(m.J[0] * m.maat, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO)
		for k in 2: var s := -1.0 if k == 0 else 1.0; m.arm(k, m.schouder(k) + Vector3(s * .07, -.50, -.05) * m.maat, Vector3(s, 0, .5)); m.been(k, Vector3(s * .10, .085, 0) * m.maat, Vector3(s * .1, .1, -1), Basis())
		m.klaar(); m.ogen(.016); l.append(m); i += 1
	var c := Camera3D.new(); root.add_child(c); c.look_at_from_position(Vector3(0, 1.45, 2.05 if OS.get_environment("NAAM") == "a" else 4.2), Vector3(0, 1.45 if OS.get_environment("NAAM") == "a" else .95, 0)); c.fov = 50 if OS.get_environment("NAAM") == "a" else 38; var d := DirectionalLight3D.new(); root.add_child(d); d.rotation = Vector3(-.6, .5, 0); d.shadow_enabled = true; var e := WorldEnvironment.new(); var n := Environment.new(); n.background_mode = Environment.BG_COLOR; n.background_color = Color(.5, .55, .6); n.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; n.ambient_light_color = Color.WHITE; n.ambient_light_energy = .6; e.environment = n; root.add_child(e)
func _process(_d: float) -> bool:
	f += 1
	if f == 6: root.get_texture().get_image().save_png("/tmp/st/gez%s.png" % OS.get_environment("NAAM")); return true
	return false
