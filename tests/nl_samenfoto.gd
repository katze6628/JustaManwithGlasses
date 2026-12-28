extends SceneTree
## Twee losse spellen. ROL=rijder (zonder beeld) rijdt rondjes; ROL=kijker zit zelf in een auto en maakt foto's van wat hij ziet.
var g; var f := 0; var t := 0.0; var w; var rol := OS.get_environment("ROL"); var n := 0; var klaar := -1
func _initialize() -> void:
	seed(4); var sc := OS.get_environment("SCENE"); g = load("res://" + (sc if sc != "" else "scenes/open_wereld.tscn")).instantiate(); root.add_child(g)
func auto_op(p: Vector2, yaw: float, t_: int): g.wereld.tik(Vector3(p.x, 0, p.y), true); return g.verkeer.uit_parkeervak({"p": Vector3(p.x, 0, p.y), "yaw": yaw, "t": t_, "c": Color(.3, .03, .03) if rol == "rijder" else Color(.1, .15, .3), "k": 2, "nodes": [], "v": {"d": []}, "box": AABB()})
func _process(d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1
	if f == 3: g.verkeer.aantal = 0; g.buurt.aantal_f = 0; g.buurt.aantal_l = 0; for q in g.verkeer.wagens.duplicate(): if not q.los: g.verkeer._weg(q)
	if g.net.spelers.is_empty(): return false
	t += d
	if not w: w = auto_op(Vector2(300, 61.6) if rol == "kijker" else Vector2(306, 61.6), -PI / 2, 0 if rol == "kijker" else 1); g.rijder.instappen(w); g.rijder.stand = int(OS.get_environment("CAM")); g.tekst.visible = false; print(rol, " zit in de auto"); return false
	if rol == "rijder":
		g.rijder.invoer = _gas
		if int(t) != int(t - d): print("rijder ", int(t), " ", w.pos.snapped(Vector2.ONE * .1))
		return t > 70
	g.rijder.invoer = _stil
	n += 1
	if DisplayServer.get_name() == "headless":
		if n == 1500: g.menu.open(0); print("menu open, pauze ", paused)
		if n == 2400: g.menu.dicht(); print("menu dicht")
		if n % 150 == 0: var q = g.net.spelers.values()[0]; print("kijker ", snappedf(t, .1), " ander op ", q.auto.n.position.snapped(Vector3.ONE * .1) if q.auto else "-", " pauze ", paused)
		return n > 3000
	if n % 12 == 0:
		var s = g.net.spelers.values()[0]; print("kijker ", n, " ander: ", s.auto.pos if s.auto else "-", " zichtbaar ", s.auto.n.is_visible_in_tree() if s.auto else "-", " beeldplek ", g.cam.unproject_position(s.auto.n.position) if s.auto else "-")
		root.get_texture().get_image().save_png("/tmp/kf/samen%d.png" % (n / 12))
	return n >= 49
func _gas() -> Array: return [0.0, .35 if t > 25 and w.pos.x < 318 else -.4, false]
func _stil() -> Array: return [0.0, 0.0, false]
