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
	if f == 14: V = g.verkeer; g.gepauzeerd = true; g.tour = "x"; g.tekst.visible = false; g.nat = 0.0; g._licht(1.0); g.rijder.invoer = _inv; V.aantal = 0; g.buurt.aantal_f = 0; g.buurt.aantal_l = 0; ruim(); keus = Array(OS.get_environment("WELKE").split(","))
	if wacht > 0:
		wacht -= 1; g.houder.position.y = 0
		if naam.begins_with("binnen"): g.roof._binnenwerk(.016)
		if wacht == 0: root.get_texture().get_image().save_png("/tmp/kf/%s.png" % naam); print("foto ", naam)
		return false
	if rijtje.is_empty():
		if keus.is_empty(): OS.kill(OS.get_process_id()); return true
		RenderingServer.render_loop_enabled = false; call(keus.pop_front()); RenderingServer.render_loop_enabled = true
	var q: Array = rijtje.pop_front(); naam = q[0]
	if naam.begins_with("menu"): g.menu.open(int(naam[4])); paused = false
	g.cam.global_position = q[1]; g.cam.look_at(q[2]); g.cam.fov = 60; wacht = 6
	if g.has_method("na_foto"): g.na_foto(q[1]); wacht = 16
	return false
func paal() -> void:
	g.wereld.tik(Vector3(0, 0, 33), true); g.wereld.tik(Vector3(300, 0, 61), true); var r_ := route(g.wereld.palen.keys().filter(func(q): return absf(g.wereld.palen[q].L - 4.3) < .1)); var c := Vector2(r_[0].get_center().x, r_[0].get_center().z); auto_op(c - r_[1] * 6.0, r_[1], 15.0, 0); inv = [0.0, 0.0, false]; sim(2.5); var ri := Vector2(-r_[1].y, r_[1].x); foto("paal", w3(a.pos + ri * 4.6 + r_[1] * 3.4, 1.9), w3(a.pos + r_[1] * 1.2, .6))
func binnen() -> void:
	auto_op(Vector2(272, 61.6), Vector2(1, 0), 12.0, 0); inv = [0.0, .3, false]; sim(1.0); a.deur_d = 0.0; sim(.6); g.rijder.stand = 2; for i in 30: g.rijder.camera(DT); g.roof.na(DT)
	g.rijder.knipper(1); g.rijder.midden.text = ""; g.rijder.meter.modulate.a = 0.0
	var T: Transform3D = a.lijf.global_transform; foto("binnen", T * a.M.oog, T * (a.M.oog + Vector3(.12, -.22, -1.0))); foto("binnen3", T * (a.M.oog + Vector3(.1, .0, .05)), T * Vector3(-.9, .75, -.35)); foto("binnen2", T * (a.M.oog + Vector3(.35, .10, .75)), T * Vector3(-.05, .75, -1.0))
func zij() -> void:
	g.rijder.stand = 0; auto_op(Vector2(272, 61.6), Vector2(1, 0), 0.0, 0); g.rijder.uitstappen(); foto("zij", w3(a.pos + Vector2(-.6, -3.0), 1.45), w3(a.pos + Vector2(-.2, 0), .95)); foto("voor", w3(a.pos + Vector2(3.6, -1.2), 1.5), w3(a.pos, .85))
func spoor() -> void:
	ruim(); auto_op(Vector2(300, 61.65), Vector2(1, 0), 14.0); slacht_op(Vector2(309, 61.65), "daan"); inv = [0.0, 0.0, false]; sim(5.0); var s = g.buurt.slacht[0]; var ri := Vector2(-a.fwd.y, a.fwd.x); var ap: Vector2 = a.pos; var af: Vector2 = a.fwd
	foto("ruit", w3(ap + af * 3.0 - ri * .5, 1.75), w3(ap + af * .5, 1.0)); klaar_ = [s]
var klaar_ := []
func spoor2() -> void:
	var s = klaar_[0]; g.rijder.meter.modulate.a = 0.0; g.rijder.midden.text = ""; var p: Vector2 = Vector2(s.mens.P[1].x, s.mens.P[1].z); auto_op(p - Vector2(6, .72), Vector2(1, 0), 6.0); inv = [0.0, .4, false]; sim(2.6); g.rijder.midden.text = ""; var U = g.buurt
	for i in 3: var w = U._maak_loper(["anja", "mehmet", "sanne"][i], i * 5 + 3, ""); w.p = p + Vector2(-.6 + i * 1.3, -2.6 + (i % 2) * .3); w.dir = Vector2(0, 1); w.vast = true; w.v = 0.0; w.id = i; U.lopers.append(w); w.deel["kijkt"] = s
	for k in 80: for w in U.lopers: w.klok += .03; w.af = 3.0; if k % 10 == 0: U._aandacht(w); w.n.position = Vector3(w.p.x, 0, w.p.y); w.n.rotation.y = atan2(-w.dir.x, -w.dir.y); U._houding(w, .03)
	foto("spoor", w3(p + Vector2(-2.6, 2.4), 1.9), w3(p + Vector2(.7, -.5), .55))
func menu() -> void:
	g._licht(0.0); paused = false
	for i in 4: foto("menu%d" % i, Vector3(-3.4, 1.6, 33), Vector3(-1, 1.7, 0))
func mensen() -> void:
	g.nat = 0.0; ruim(); g.wereld.tik(Vector3(300, 0, 61), true); var U = g.buurt; g.jebbe.position = Vector3(300, 0, 63.4); var L := []
	for i in 4: var w = U._maak_loper(["anja", "mehmet", "sanne", "henk"][i], i * 5 + 3, ""); w.p = Vector2(298.4 + i * 1.05, 61.2 - (i % 2) * .4); w.dir = Vector2(0, 1); w.vast = true; w.v = 0.0; w.id = i; U.lopers.append(w); L.append(w)
	for k in 90: for w in L: w.klok += .03; w.af = 3.0; if k % 10 == 0: U._aandacht(w); w.n.position = Vector3(w.p.x, 0, w.p.y); w.n.rotation.y = atan2(-w.dir.x, -w.dir.y); U._houding(w, .03)
	g.jebbe.visible = false; foto("mensen", Vector3(300, 1.55, 63.6), Vector3(299.9, 1.25, 61)); foto("ogen", Vector3(298.5, 1.58, 61.95), Vector3(298.4, 1.56, 61.2))
func samen() -> void:
	## zoals bij samen spelen: een andere speler rijdt, met iemand ernaast; en het beeld van de bijrijder zelf
	g.nat = 0.0; ruim(); g.wereld.tik(Vector3(300, 0, 61), true); g.jebbe.position = Vector3(302, 0, 63.4); var N = g.net; N._maak(7, "Kees"); N._maak(8, "Sanne"); var w = V.uit_parkeervak({"p": Vector3(300, 0, 61.6), "yaw": 0.35, "t": 1, "c": Color(.05, .09, .16), "k": 2, "nodes": [], "v": {"d": []}, "box": AABB()})
	var s = N.spelers[7]; s.auto = w; w.op_afstand = true; w.bestuurd = true; w.toeren = 2200.0; w.draait = true; s.klaar = true; s.p = w.pos; N.spelers[8].mee = w; N.spelers[8].klaar = true; w.stuur = -.2; w.af = 3.0
	for i in 40: g.roof.na(DT)
	V._zet(w, DT); g.jebbe.visible = false; mee_w = w; if OS.get_environment("MODUS") == "1":
		samen2(); return
	foto("samen_voor", w3(w.pos + w.fwd * 3.3 + Vector2(.7, 0), 1.45), w3(w.pos, 1.05)); foto("samen_zij", w3(w.pos + Vector2(w.fwd.y, -w.fwd.x) * 2.6 + w.fwd * .6, 1.4), w3(w.pos + w.fwd * .1, 1.0)); mee_w = w
	keus.push_front("samen2")
var mee_w
func samen2() -> void:
	var w = mee_w; g.net.spelers[8].mee = null; g.rijder.mee = w; V.rijdt = w; g.rijder.stand = 1
	for i in 20: g.roof.na(DT)
	var T: Transform3D = w.lijf.global_transform; var o: Vector3 = w.M.oog * Vector3(-1, 1, 1); g.rijder.stand = 0; g.roof.na(DT); foto("samen_ik", w3(w.pos + Vector2(-w.fwd.y, w.fwd.x) * 2.6 + w.fwd * .6, 1.4), w3(w.pos + w.fwd * .1, 1.0))
	if OS.get_environment("MODUS") == "1": return
	foto("samen_binnen", T * o, T * (o + Vector3(-.62, -.16, -.8)))
func juan() -> void:
	g.nat = 0.0; ruim(); g._licht(0.0); g.wereld.tik(Vector3(300, 0, 61), true); g.rijder.stand = 0; g.kies_karakter("juan"); var j = g.jebbe; j.plaats(Vector3(300, 0, 63.4), PI * .5)
	for i in 70: j.wil.move = Vector3(-1, 0, 0); j.snelheid = 2.5; j.tick(DT)
	var o = g._speler("jebbe"); o.plaats(j.position + Vector3(.35, 0, -1.0), PI * .5); o.wil.move = Vector3.ZERO
	for i in 70: o.wil.move = Vector3(-1, 0, 0); o.tick(DT)
	o.position = j.position + Vector3(.35, 0, -1.05); o.tick(.0001)
	var p: Vector3 = j.position; foto("juan_loop", p + Vector3(-3.0, 1.5, 1.6), p + Vector3(0, .95, -.45)); foto("juan_gezicht", p + Vector3(-1.05, 1.72, .42), p + Vector3(0, 1.66, 0)); keus.push_front("juan2")
func juan2() -> void:
	auto_op(Vector2(300, 61.65), Vector2(1, 0), 0.0, 1); a.weg |= 1 << 4; V.botsen.verf(a); g.rijder.stand = 0; g.roof.na(DT); g.roof.na(DT); foto("juan_stuur", w3(a.pos + Vector2(.9, -2.1), 1.35), w3(a.pos + Vector2(-.1, 0), .95)); g.jebbe.visible = true
var zit_k := ["juan", "jebbe"]
func zitten() -> void:
	g.nat = 0.0; g._licht(0.0); g.rijder.auto = null; V.rijdt = null; ruim(); for w in V.wagens.duplicate(): V._weg(w)
	g.wereld.tik(Vector3(300, 0, 61), true); var k: String = zit_k.pop_front(); g.kies_karakter(k); auto_op(Vector2(300, 61.65), Vector2(1, 0), 0.0, 1); g.rijder.stand = 0; g.rijder.meter.modulate.a = 0.0; g.rijder.midden.text = ""; a.romp.visible = false; a.n.visible = true; for i in 3: g.roof.na(DT)
	for c in a.lijf.get_children(): if c is MeshInstance3D: c.visible = false
	foto("zit_" + k, w3(a.pos + Vector2(.75, 1.25), 1.35), w3(a.pos + Vector2(-.05, -.35), .95)); print(k, " armen ", g.roof.calc.loc[6], g.roof.calc.loc[7], g.roof.calc.loc[9], g.roof.calc.loc[10])
	if zit_k.size(): keus.push_front("zitten")
const Pl := preload("res://scripts/nl_plekken.gd")
func plekken() -> void:
	g.nat = 0.0; g._licht(0.0); ruim(); g.wereld.tik(Pl.O, true); g.jebbe.plaats(Pl.O + Vector3(12, 0, -4.4), -PI / 2); g.jebbe.visible = true; var o: Vector3 = Pl.O
	foto("pl_voor", o + Vector3(4, 2.2, -14), o + Vector3(18, 1.2, -3)); foto("pl_zaal", o + Vector3(17.0, 1.9, -13.0), o + Vector3(22, .9, 2)); foto("pl_keuken", o + Vector3(25.4, 1.9, 5.2), o + Vector3(28, .9, -5)); foto("pl_erf", o + Vector3(-13.5, 2.6, 6.5), o + Vector3(-24, .8, -6)); foto("pl_volire", o + Vector3(-20.6, 1.6, -5.2), o + Vector3(-26, 1.0, -10.5)); foto("pl_bbq", o + Vector3(17.5, 1.9, 13.6), o + Vector3(22, .8, 8.5))
