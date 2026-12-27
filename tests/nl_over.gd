extends SceneTree
## Oversteektest: blijft een auto staan voor Jebbe, en wat gebeurt er als hij er vlak voor springt?
var g; var f := 0; var fase := 0; var t := 0.0; var doel; var raak := 0; var minste := 99.0; var hoogste := 0.0
func _initialize() -> void: seed(4); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func _process(_d: float) -> bool:
	f += 1; t += 1 / 30.0; var V = g.verkeer; var j = g.jebbe
	if f == 2:
		var oud: Callable = V.geraakt
		V.geraakt = func(w, v, x): raak += 1; print("geraakt %.1f km/u t=%.1f" % [v.length() * 3.6, t]); oud.call(w, v, x)
	match fase:
		0:
			for w in V.wagens:
				if f > 5 and not w.pad.knoop and w.pad.L - w.s > 28 and w.v > 6 and w.pad.d % 2 == 1:
					doel = w; j.plaats(Vector3(w.f.x + w.fwd.x * 24, 0, w.f.y + w.fwd.y * 24), 0); g.wereld.tik(j.position, true); fase = 1; t = 0; print("stilstaan op 24 m, auto rijdt %.1f km/u" % (doel.v * 3.6)); break
		1:
			minste = minf(minste, -V._lokaal(doel, Vector2(j.position.x, j.position.z)).y - doel.M.L)
			if t > 12: print("auto staat: v %.2f, afstand neus %.2f m, kleinste %.2f, geraakt %d, gewacht %.1f s" % [doel.v, -V._lokaal(doel, Vector2(j.position.x, j.position.z)).y - doel.M.L, minste, raak, doel.wacht]); fase = 2; j.plaats(j.position + Vector3(0, 0, 7), 0)
		2:
			if t > 14 and doel in V.wagens and doel.v > 8.0 and not doel.pad.knoop and doel.pad.L - doel.s > 8: j.plaats(Vector3(doel.f.x + doel.fwd.x * 3.0, 0, doel.f.y + doel.fwd.y * 3.0), 0); fase = 3; t = 0; print("ervoor gesprongen, auto rijdt %.1f km/u" % (doel.v * 3.6))
			elif t > 14 and (not doel in V.wagens or t > 60): doel = V.wagens[0]
		3:
			hoogste = maxf(hoogste, j.jp[1].y); var q: Vector2 = V._lokaal(doel, Vector2(j.position.x, j.position.z))
			if f % 15 == 0: print("  t %.1f ligt %s v auto %.1f  jebbe t.o.v. auto %s  bekken %.2f" % [t, j.ligt(), doel.v, q, j.jp[0].y])
			if t > 9: print("klaar: geraakt %d, staat weer %s, hoogste %.2f" % [raak, not j.ligt(), hoogste]); return true
	return f > 6000
