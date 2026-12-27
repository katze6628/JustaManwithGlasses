extends SceneTree
## Twee spelers op een pc: host rijdt tegen een muur, gast kijkt mee. Gebruik: -- --host of --verbind=127.0.0.1
var g; var t := 0.0; var a; var ik := ""; var laatst := 0; var inv := [0.0, 1.0, false]; var s0 := Vector2.ZERO
func _initialize() -> void: seed(4); ik = "HOST" if "--host" in OS.get_cmdline_user_args() else "GAST"; g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func _inv() -> Array: return inv
func _process(d: float) -> bool:
	if not g.is_node_ready(): return false
	t += d; var N = g.net
	if ik == "HOST" and (N.spelers.size() or "--vroeg" in OS.get_cmdline_user_args()) and not a:
		t = 0; g.wereld.tik(Vector3(300, 0, 61), true); a = g.verkeer.uit_parkeervak({"p": Vector3(334, 0, 61.6), "yaw": 0.0, "t": 1, "c": Color(.3, .03, .03), "k": 2, "nodes": [], "v": {"d": []}, "box": AABB()}); g.rijder.invoer = _inv; g.rijder.instappen(a); a.vel = a.fwd * 14.0; a.v = 14.0; a.om_w = 44.0; a.bak = 4; a.naar = 4
	if a and t > 7 and g.rijder.auto: a.vel = Vector2.ZERO; g.rijder.uitstappen()
	if a and t > 7: g.jebbe.wil.move = Vector3(1, 0, 0)
	if ik == "GAST" and N.spelers.size() and g.jebbe.position.x < 200 and N.spelers[1].klaar: g.jebbe.plaats(Vector3(326, 0, 50), 0)
	if int(t) != laatst:
		laatst = int(t)
		for i in N.spelers: var s = N.spelers[i]; print(ik, " ", laatst, "s  ", s.naam, "  p ", s.p.snapped(Vector2(.01, .01)), " auto ", [s.auto.pos.snapped(Vector2(.01, .01)), int(s.auto.v * 3.6), s.auto.kort.map(func(x): return snappedf(x, .01)), s.auto.weg, s.auto.wiel_weg] if s.auto else "-", " lijf ", s.lijf.n.visible, " tijd ", g.tijd)
		if ik == "GAST": for w in g.verkeer.wagens: if w.net_id: print("GAST ziet auto ", w.net_id % 1000, " ", w.pos.snapped(Vector2(.01, .01)), " ", w.kort.map(func(x): return snappedf(x, .01)), " weg ", w.weg, " wiel ", w.wiel_weg, " D ", w.zacht.D[7].snapped(Vector3.ONE * .01) if w.zacht else "-")
		if a: print(ik, " ", laatst, "s  zelf auto ", a.pos.snapped(Vector2(.01, .01)), " ", int(a.v * 3.6), " ", a.kort.map(func(x): return snappedf(x, .01)), " ", a.weg, " ", a.wiel_weg, " D ", a.zacht.D[7].snapped(Vector3.ONE * .01) if a.zacht else "-")
	return t > (14.0 if ik == "HOST" else 16.0)
