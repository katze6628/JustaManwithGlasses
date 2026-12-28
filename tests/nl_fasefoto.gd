extends "res://tests/nl_rijtest.gd"
## Foto's van de rijproeven. WELKE=paal,binnen,zij,spoor  MODUS=0..2
var rijtje := []; var wacht := 0; var naam := ""
func foto(nm: String, van: Vector3, naar: Vector3) -> void: rijtje.append([nm, van, naar])
func w3(p: Vector2, y: float) -> Vector3: return Vector3(p.x, y, p.y)
var st := 0; var keus: Array
func _process(_d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1
	if f < 14: return false
	if f == 14: V = g.verkeer; if OS.has_environment("MODUS"): V.botsen.modus = int(OS.get_environment("MODUS")); g.gepauzeerd = true; g.tour = "x"; g.tekst.visible = false; g.nat = 0.0; g._licht(1.0); g.rijder.invoer = _inv; V.aantal = 0; g.buurt.aantal_f = 0; g.buurt.aantal_l = 0; ruim(); keus = Array(OS.get_environment("WELKE").split(","))
	if wacht > 0:
		wacht -= 1; g.houder.position.y = 0
		if wacht == 0: root.get_texture().get_image().save_png("/tmp/kf/%s.png" % naam); print("foto ", naam)
		return false
	if rijtje.is_empty():
		if keus.is_empty(): OS.kill(OS.get_process_id()); return true
		RenderingServer.render_loop_enabled = false; call(keus.pop_front()); RenderingServer.render_loop_enabled = true
	var q: Array = rijtje.pop_front(); naam = q[0]; g.cam.global_position = q[1]; g.cam.look_at(q[2]); g.cam.fov = 60; wacht = 6
	if g.has_method("na_foto"): g.na_foto(q[1]); wacht = 16
	return false
func paal() -> void:
	g.wereld.tik(Vector3(0, 0, 33), true); g.wereld.tik(Vector3(300, 0, 61), true); var r_ := route(g.wereld.palen.keys().filter(func(q): return absf(g.wereld.palen[q].L - 4.3) < .1)); var c := Vector2(r_[0].get_center().x, r_[0].get_center().z); auto_op(c - r_[1] * 6.0, r_[1], 15.0, 0); inv = [0.0, 0.0, false]; sim(2.5); var ri := Vector2(-r_[1].y, r_[1].x); foto("paal", w3(a.pos + ri * 4.6 + r_[1] * 3.4, 1.9), w3(a.pos + r_[1] * 1.2, .6))
func binnen() -> void:
	auto_op(Vector2(272, 61.6), Vector2(1, 0), 12.0, 0); inv = [0.0, .3, false]; sim(1.0); g.rijder.stand = 2; for i in 30: g.rijder.camera(DT); g.roof.na(DT)
	var T: Transform3D = a.lijf.global_transform; foto("binnen", T * a.M.oog, T * (a.M.oog + Vector3(.12, -.22, -1.0))); foto("binnen2", T * (a.M.oog + Vector3(.35, .10, .75)), T * Vector3(-.05, .75, -1.0))
func zij() -> void:
	g.rijder.stand = 0; auto_op(Vector2(272, 61.6), Vector2(1, 0), 0.0, 0); g.rijder.uitstappen(); foto("zij", w3(a.pos + Vector2(-.6, -3.0), 1.45), w3(a.pos + Vector2(-.2, 0), .95)); foto("voor", w3(a.pos + Vector2(3.6, -1.2), 1.5), w3(a.pos, .85))
func spoor() -> void:
	ruim(); auto_op(Vector2(300, 61.65), Vector2(1, 0), 13.0); slacht_op(Vector2(309, 61.65), "daan"); inv = [0.0, 0.0, false]; sim(6.0); var s = g.buurt.slacht[0]; var p: Vector2 = Vector2(s.mens.P[1].x, s.mens.P[1].z); auto_op(p - Vector2(6, .72), Vector2(1, 0), 6.0); inv = [0.0, .4, false]; sim(2.4); sim(1.0); foto("spoor", w3(p + Vector2(-2.8, 1.6), 1.7), w3(p + Vector2(1.6, 0), .1))
