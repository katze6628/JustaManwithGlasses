extends "res://tests/nl_orgeltest.gd"
var c: Camera3D; var klik := 0
func _process(d: float) -> bool:
	if klik > 0:
		klik -= 1; g.env.fog_enabled = false; c.current = true; g.tekst.visible = false
		if klik == 0: root.get_texture().get_image().save_png("/tmp/st/orgel.png"); return true
		return false
	if f == 5: RenderingServer.render_loop_enabled = false
	if s == 2 and t > .8:
		c = Camera3D.new(); root.add_child(c); c.fov = 50; c.look_at_from_position(Vector3(39.0, 1.7, -13.2), Vector3(34.6, 1.25, -15.4)); g.jebbe.plaats(Vector3(37.6, 0, -16.4), PI / 2); klik = 3; RenderingServer.render_loop_enabled = true; return false
	return super(d)
