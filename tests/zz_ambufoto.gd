extends "res://tests/nl_ambutest.gd"
var rest_ := [["til", 3.2], ["terug", 4.0], ["in", .7]]; var c: Camera3D; var klik := 0
func _process(d: float) -> bool:
	if klik > 0:
		g.env.fog_enabled = false; g.rijder.paneel.visible = false
		klik -= 1; c.current = true
		if klik == 0: root.get_texture().get_image().save_png("/tmp/st/ambu_%s.png" % rest_[0][0]); print("FOTO ", rest_[0][0]); rest_.pop_front(); RenderingServer.render_loop_enabled = false; if rest_.is_empty(): return true
		return false
	var k: bool = super(d)
	if f == 5: RenderingServer.render_loop_enabled = false; g.tekst.visible = false
	var A = g.spel.ambu
	if A.r and rest_.size() and A.r.st == rest_[0][0] and A.r.t > rest_[0][1]:
		if c == null: c = Camera3D.new(); root.add_child(c); c.fov = 55
		var w = A.r.w; var m := Vector3(w.midden().x, 1.0, w.midden().y); var fw := Vector3(w.fwd.x, 0, w.fwd.y); var ri := Vector3(-fw.z, 0, fw.x)
		match A.r.st:
			"rijdt": c.look_at_from_position(m + fw * 7.0 + ri * 3.2 + Vector3(0, .8, 0), m)
			"help", "haal", "til": var p := Vector3(s.p.x, .4, s.p.y); c.look_at_from_position(p + Vector3(2.4, 1.3, 2.6), p)
			_: var p2: Vector3 = A.r.br.global_position + Vector3(0, .9, 0); c.look_at_from_position(p2 - fw * 1.6 + ri * 3.4 + Vector3(0, .9, 0), p2)
		RenderingServer.render_loop_enabled = true; klik = 2
	return k
