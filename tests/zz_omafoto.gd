extends "res://tests/nl_omatest.gd"
var c: Camera3D; var klik := 0; var nm := ""; var gd := {}
func kiek(n_: String) -> void:
	if c == null: c = Camera3D.new(); root.add_child(c); c.fov = 46
	var P: Vector3 = g.jebbe.position; var o: Vector3 = Vector3(g.spel.oma.oma.p.x, 0, g.spel.oma.oma.p.y) if g.spel.oma.oma else Vector3(m.s.p.x, 0, m.s.p.y); var mid := (P + o) * .5 + Vector3(0, 1.0 if g.spel.oma.oma else .4, 0); var ri := (o - P); ri.y = 0; ri = ri.normalized().cross(Vector3.UP) if ri.length() > .2 else Vector3(1, 0, 0)
	nm = n_; gd[n_] = true; c.look_at_from_position(mid + ri * 2.7 + Vector3(0, .5, .4), mid); klik = 2; RenderingServer.render_loop_enabled = true
func _process(d: float) -> bool:
	if klik > 0:
		klik -= 1; g.env.fog_enabled = false; c.current = true; g.tekst.visible = false
		if klik == 0: root.get_texture().get_image().save_png("/tmp/st/oma_%s.png" % nm); print("FOTO ", nm); RenderingServer.render_loop_enabled = false
		return nm == "ring" and klik == 0
	var k: bool = super(d)
	if f == 5: RenderingServer.render_loop_enabled = false
	if s == 2 and t > 5.0 and not gd.has("arm") and g.spel.oma.oma: kiek("arm"); return false
	if s == 9 and t > 2.6 and not gd.has("trek") and g.spel.oma.oma: kiek("trek"); return false
	if s == 12 and t > 4.5 and not gd.has("ring"): kiek("ring"); return false
	return k
