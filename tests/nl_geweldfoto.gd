extends SceneTree
## Beelden van vechten, mes, zwaar letsel, de doek en de gestolen fiets. VAN = eerste beeld.
var g; var c: Camera3D; var f := 0; var i := int(OS.get_environment("VAN")); var tot_ := int(OS.get_environment("TOT")) if OS.has_environment("TOT") else 8; var t := 0.0; var begonnen := false; var w; var s; var in_ := false; var snap := -1.0; var st := Vector2(0, 1)
func _vast() -> bool: return in_
func _st() -> Vector2: return st
func _initialize() -> void: seed(5); g = load("res://" + (OS.get_environment("SCENE") if OS.get_environment("SCENE") != "" else "scenes/open_wereld.tscn")).instantiate(); root.add_child(g)
func kijk(a: Vector3, b: Vector3) -> void: c.look_at_from_position(a, b); c.current = true
func leeg() -> void:
	for x in g.buurt.lopers.duplicate(): x.n.queue_free()
	g.buurt.lopers.clear()
	for x in g.buurt.slacht.duplicate(): x.queue_free()
	g.buurt.slacht.clear()
func loper(n: String, moed := 0.0):
	leeg(); g.jebbe.plaats(Vector3(-3.5, 0, 33), 0); g.cy = 0.0; g.vorig_p = Vector3.INF; var x = g.buurt._maak_loper(n, 5, ""); x.p = Vector2(-3.5, 31.9); x.dir = Vector2(0, 1); x.punten = PackedVector2Array([x.p, Vector2(-3.5, 10)]); x.i = 1; x.v0 = 0.0; g.buurt.lopers.append(x); g.spel.geweld._deel(x).moed = moed; g.buurt.geweld_t = 0.0; return x
func lig(n: String):
	w = loper(n); var q = g.spel.geweld.neer(w, Vector3(.4, .3, -1.6)); return q
func doe(q, soort: String, k: int, v: float) -> void: g.jebbe.plaats(Vector3(q.p.x + .7, 0, q.p.y), PI / 2); g.vorig_p = Vector3.INF; g.spel.geweld.begin(q, soort, k); if g.spel.geweld.werk: g.spel.geweld.werk.v = v
func _process(d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; var S = g.spel; var W = S.geweld; g.tekst.visible = false; g.tekst.text = ""; S.kaart.visible = false
	if f == 3:
		for q in g.verkeer.wagens.duplicate(): g.verkeer._weg(q)
		g.verkeer.aantal = 0; g.buurt.aantal_f = 0; g.buurt.aantal_l = 0; W.vast = _vast; S.fiets.stuur = _st; W.mes_heb = true; g.nat = 0.0; g._licht(1.0); g.kies_karakter("juan"); c = Camera3D.new(); c.fov = 48; root.add_child(c); RenderingServer.render_loop_enabled = false
	if f < 6: return false
	t += d; W.bang_t = 9.0; g.nat = 0.0
	if snap >= 0.0:
		snap += 1.0
		if snap > 3.0: root.get_texture().get_image().save_png("/tmp/kf/film%d.png" % i); print("beeld ", i); snap = -1.0; i += 1; t = 0.0; begonnen = false; RenderingServer.render_loop_enabled = false
		return i > tot_
	var jp: Vector3 = g.jebbe.position; var klaar := false
	match i:
		0:      # vuistgevecht
			if not begonnen: begonnen = true; w = loper("mehmet", 1.0); W.klik(MOUSE_BUTTON_LEFT)
			if t > 1.0 and w.deel.has("gw") and w.deel.gw.sl > .20 and w.deel.gw.sl < .27 or t > 9.0: var p: Vector3 = w.n.position; kijk((jp + p) * .5 + Vector3(2.6, 1.5, .3), (jp + p) * .5 + Vector3(0, 1.15, 0)); klaar = true
		1:      # steek
			if not begonnen: begonnen = true; w = loper("henk"); W.mes_uit = true; W.combo = 0; W.combo_t = 0.0
			if t > .3 and not w.deel.has("k"): w.deel["k"] = 1; W.klik(MOUSE_BUTTON_LEFT)
			if t > .62: kijk(jp + Vector3(1.9, 1.5, .2), Vector3(-3.5, 1.1, 32.3)); klaar = true
		2:      # strompelt weg
			if not begonnen: begonnen = true
			if t > .9: var p: Vector3 = w.n.position; var v := Vector3(w.dir.x, 0, w.dir.y); kijk(p + v * 2.0 + Vector3(.8, 1.35, 0), p + Vector3(0, 1.0, 0)); klaar = true
		3:      # vingers en arm
			if not begonnen: begonnen = true; W.mes_uit = false; s = lig("daan")
			if t > 3.0 and W.werk == null and s.vingers[0] == 0: s.breek_arm(1); doe(s, "vingers", 0, 0.0); in_ = true
			if s.vingers[0] >= 4 and W.werk == null: g.jebbe.visible = false; var h: Vector3 = s.mens.P[5]; kijk(h + Vector3(.30, .62, .30), h); klaar = true
		4:      # buik
			if not begonnen: g.jebbe.visible = true; begonnen = true; in_ = false; W.stop(); W.mes_uit = true; s = lig("mehmet")
			if t > 3.0 and W.werk == null and s.buik_open == 0.0: doe(s, "buik", 0, 0.05); in_ = true
			if W.werk and W.werk.v > .72: var h: Vector3 = s.mens.P[0].lerp(s.mens.P[1], .3); var z: Vector3 = (h - jp); z.y = 0; z = z.normalized(); kijk(h + z * 1.0 + Vector3(.5, 1.25, .3), h + Vector3(0, .15, 0)); klaar = true
		5:
			if s.buik_open >= 1.0 and s.sliert.size() and s.sliert[0].scale.y > .97: var h: Vector3 = s.mens.P[0].lerp(s.mens.P[1], .3); kijk(h + Vector3(.5, 1.15, .7), h); klaar = true
		6:      # onthoofden
			if not begonnen: begonnen = true; in_ = false; W.stop(); doe(s, "hoofd", 0, .4); in_ = true
			if W.werk and W.werk.v > .60: var h: Vector3 = s.mens.P[2]; var z: Vector3 = (h - jp); z.y = 0; z = z.normalized(); kijk(h + z * 1.1 + Vector3(.3, 1.0, 0), h + Vector3(0, .15, 0)); klaar = true
		7:
			if s.kop_af and W.koppen.size() and W.koppen[0].rust > .3: var h: Vector3 = s.mens.P[1]; var k: Vector3 = W.koppen[0].p; kijk((h + k) * .5 + Vector3(.5, .9, .95), (h + k) * .5); klaar = true
		8:      # doek
			if not begonnen: begonnen = true; W.mes_uit = false; w = loper("mei"); W.doek_op(w, func(_a, _b): pass); in_ = true
			if t > 1.6: var p: Vector3 = w.n.position; var v := Vector3(w.dir.x, 0, w.dir.y); kijk(p + v * 1.9 + v.cross(Vector3.UP) * 1.0 + Vector3(0, 1.6, 0), p + Vector3(0, 1.3, 0)); klaar = true
		9:      # fiets
			if not begonnen:
				begonnen = true; in_ = false; W._doek_weg(); leeg(); for q in g.verkeer.wagens.duplicate(): g.verkeer._weg(q)
				g.jebbe.plaats(Vector3(1.0, 0, 34), 0); g.vorig_p = Vector3.INF; var x = load("res://scripts/nl_fiets.gd").new(); g.buurt.add_child(x); x.maak("daan", 7); var kr = g.buurt.Slacht.Wrak.new(); g.buurt.add_child(kr); var m = x.mens; x.remove_child(m); m.queue_free(); x.mens = null; x.get_parent().remove_child(x); kr.add_child(x); kr.maak(x, Transform3D(Basis(), Vector3(1.0, 0, 34)), Vector3.ZERO, g.verkeer, g.sfx); S.fiets.opstappen(kr)
			if t > 2.6: var p: Vector3 = jp; var v: Vector3 = Vector3(S.fiets.rit.f.x, 0, S.fiets.rit.f.y); kijk(p + v * 2.4 - v.cross(Vector3.UP) * 1.5 + Vector3(0, 1.4, 0), p + v * .3 + Vector3(0, .95, 0)); klaar = true
	if t > 25.0: print("GEEN beeld ", i); i += 1; t = 0.0; begonnen = false
	if klaar: snap = 0.0; RenderingServer.render_loop_enabled = true
	return i > tot_
