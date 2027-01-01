extends SceneTree
## Stuurgedrag op vlakke weg (z = 61, x 200 tot 420): vaste stand van het stuur bij 50 en 80 km/h.
## Hoe ver draait de auto, hoeveel rolt hij, hoe schuin gaat hij, en hoe hoog staan de wielen links tegenover rechts.
var g; var f := 0; var inv := [0.0, 0.0, false]; var a; var klaar := false
func _initialize() -> void: seed(4); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func _inv() -> Array: return inv
func zet(kmu: float) -> void:
	var V = g.verkeer
	for w in V.wagens.duplicate(): if w != g.rijder.auto: V._weg(w)
	g.wereld.tik(Vector3(300, 0, 61), true); a = V.uit_parkeervak({"p": Vector3(276, 0, 61.6), "yaw": -PI / 2, "t": 0, "c": Color(.3, .3, .3), "k": 0, "nodes": [], "v": {"d": []}, "box": AABB()}); g.rijder.instappen(a)
	var v: float = kmu / 3.6; g.rijder.start_t = 0; a.vel = a.fwd * v; a.v = v; a.a_v = v; a.om_w = v / .315; a.bak = 5 if kmu > 60 else 3; a.naar = a.bak; g.jebbe.position = Vector3(300, 0, 61)
func stap(n: int) -> void:
	for i in n: g.rijder.voor(1.0 / 60.0); a.rem = a.rem_; g.verkeer.botsen.nat = 0.0; g.verkeer.botsen.stap(a, 1.0 / 60.0); g.verkeer._zet(a, 1.0 / 60.0)
func _process(_d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1
	if f < 3: return false
	if klaar: return true
	klaar = true; g.gepauzeerd = true; g.verkeer.aantal = 0; g.rijder.invoer = _inv
	for kmu in [50, 80, 130]:
		for stuur in [0.0, .15, .35]:
			zet(kmu); inv = [0.0, 0.0, false]; stap(60); inv = [stuur, 0.0, false]
			var p0: Vector2 = a.pos; var sl := 0.0; var rol := 0.0; var gi := 0.0; var links := 0.0; var n_ := 0
			for i in 120:
				stap(1)
				if i >= 90: sl += absf(a.slip); rol += absf(a.rol); gi += a.gw; links += absf((a.wy[0] + a.wy[2]) - (a.wy[1] + a.wy[3])) * .5; n_ += 1
			sl /= n_; rol /= n_; gi /= n_; links /= n_
			zet(kmu); inv = [0.0, 0.0, false]; stap(60); inv = [stuur, 0.0, false]; var t90 := -1.0; var doel := gi
			for i in 120:
				stap(1)
				if t90 < 0.0 and a.gw >= .9 * doel and doel > 0.0: t90 = i / 60.0
			if stuur > 0.0: print("  reactie %d km/u stuur %.2f: 90%% van de draaisnelheid na %.2f s" % [kmu, stuur, t90])
			var ay: float = a.v * a.gw
			var r_werk: float = absf(a.v / maxf(absf(a.gw), 1e-4))
			print("KLAAR %d km/u stuur %.2f: ay %.2f g, gier %.3f rad/s, rol %.1f gr, slip %.1f gr, wielhoogte links-rechts %.3f m, R %.1f m, stuurhoek %.1f gr, weg %.1f m" % [kmu, stuur, ay / 9.81, gi, rad_to_deg(rol), rad_to_deg(sl), links, r_werk, rad_to_deg(a.stuur), a.pos.distance_to(p0)])
	quit(); return true
