extends "res://tests/nl_pakkettest.gd"
var c: Camera3D; var klik := 0; var nm := ""; var gd := {}
func kiek(n_: String, van: Vector3, naar: Vector3) -> void:
	if c == null: c = Camera3D.new(); root.add_child(c); c.fov = 50
	nm = n_; gd[n_] = true; c.look_at_from_position(van, naar); klik = 2; RenderingServer.render_loop_enabled = true
func _process(d: float) -> bool:
	if klik > 0:
		klik -= 1; g.env.fog_enabled = false; c.current = true
		if klik == 0: root.get_texture().get_image().save_png("/tmp/st/pak_%s.png" % nm); print("FOTO ", nm); RenderingServer.render_loop_enabled = false
		return gd.size() >= 4 and klik == 0
	var k: bool = super(d)
	if f == 5: RenderingServer.render_loop_enabled = false; g.tekst.visible = false
	var K = g.spel.pakket; var D = g.spel.duiven
	if K.r and K.r.L and K.r.st in ["stoep", "bel"] and K.r.t > 1.2 and not gd.has(K.r.st): var p := Vector3(K.r.L.p.x, 1.0, K.r.L.p.y); var fw := Vector3(K.r.L.dir.x, 0, K.r.L.dir.y); kiek(K.r.st, p + fw * (2.6 if K.r.st == "stoep" else -2.4) + fw.cross(Vector3.UP) * 1.7 + Vector3(0, .5, 0), p); return false
	for z in D.zwermen:
		if not gd.has("duif") and z.v.all(func(q_): return q_.st == 0): var p := Vector3(z.p.x, g.Wereld.hoogte(Vector3(z.p.x, 0, z.p.y)), z.p.y); kiek("duif", p + Vector3(1.6, .8, 1.6), p + Vector3(0, .1, 0)); return false
		if gd.has("duif") and not gd.has("vlucht") and z.v.any(func(q_): return q_.st == 1 and q_.s > .15 and q_.s < .3): var p: Vector3 = z.v[0].p; kiek("vlucht", p + Vector3(2.0, -.5, 1.8), p); return false
	return k
