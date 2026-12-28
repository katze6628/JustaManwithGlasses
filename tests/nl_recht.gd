extends SceneTree
## Blijft de auto rustig? Rechtdoor, stuurtik, volle bocht en noodstop bij verschillende snelheden.
var g; var inv := [0.0, 0.4, false]
func _initialize() -> void: seed(4); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func _inv() -> Array: return inv
func _process(_d: float) -> bool:
	if not g.is_node_ready(): return false
	g.gepauzeerd = true; g.rijder.invoer = _inv; var V = g.verkeer; V.aantal = 0
	for kmu in [50, 80, 110, 130]:
		for proef in ["recht", "tik", "bocht", "noodstop"]:
			for w in V.wagens.duplicate(): if w != g.rijder.auto: V._weg(w)
			g.wereld.tik(Vector3(300, 0, 61), true); var a = V.uit_parkeervak({"p": Vector3(276, 0, 61.6), "yaw": -PI / 2, "t": 0, "c": Color(.3, .3, .3), "k": 0, "nodes": [], "v": {"d": []}, "box": AABB()}); V.wereld.vakken = V.wereld.vakken; g.rijder.instappen(a); var v: float = kmu / 3.6; g.rijder.start_t = 0; a.vel = a.fwd * v; a.v = v; a.a_v = v; a.om_w = v / .315; a.bak = 5 if kmu > 60 else 3; a.naar = a.bak; g.jebbe.position = Vector3(300, 0, 61)
			var rol := 0.0; var duik := 0.0; var draai := 0; var vg := 0.0; var hist := []; var y0: float = a.pos.y; var ry := 0.0
			for i in 150:
				var t := i / 60.0; inv = [0.0, .4, false]
				if proef == "tik" and t > .3 and t < .7: inv[0] = .6
				if proef == "bocht" and t > .3: inv[0] = 1.0
				if proef == "noodstop" and t > .3: inv[1] = -1.0
				if a.v < 1: inv[1] = 0.0
				var bo = V.botsen; var oud = bo.wereld; g.rijder.voor(1 / 60.0); V._vrij_rijden(a, 1 / 60.0) if false else null; bo.nat = 0.0; a.rem = a.rem_; bo.stap(a, 1 / 60.0); V._zet(a, 1 / 60.0)
				rol = maxf(rol, absf(a.rol)); duik = maxf(duik, absf(a.duik)); if signf(a.gw) != signf(vg) and absf(a.gw - vg) > .004: draai += 1
				vg = a.gw if absf(a.gw) > .003 else vg; if i % 15 == 0: hist.append(snappedf(a.gw, .01))
			print(kmu, " ", proef, ": rol max %.1f gr, duik %.1f gr, gierwissels %d, slip %.0f gr, v eind %d, zijwaarts %.1f m, gier %s" % [rad_to_deg(rol), rad_to_deg(duik), draai, rad_to_deg(a.slip), a.v * 3.6, a.pos.y - y0, hist]); a.vel = Vector2.ZERO; g.rijder.uitstappen(); V._weg(a)
	return true
