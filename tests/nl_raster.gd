extends SceneTree
## Het zoekraster moet precies hetzelfde antwoord geven als alle obstakels nalopen. En hoeveel sneller is het?
var g; var f := 0
func oud(p: Vector3, r_: float) -> Vector3:
	for k in 2:
		for a in g.wereld._dozen(p):
			if p.y - r_ * .5 > a.end.y or p.y + r_ < a.position.y: continue
			var q = p.clamp(a.position, a.end); var d = p - q; d.y = 0; var l = d.length()
			if l > .0001:
				if l < r_: p += d / l * (r_ - l)
			elif a.has_point(Vector3(p.x, clampf(p.y, a.position.y, a.end.y), p.z)):
				var o = [p.x - a.position.x, a.end.x - p.x, p.z - a.position.z, a.end.z - p.z]; var m = o.find(o.min())
				match m:
					0: p.x = a.position.x - r_
					1: p.x = a.end.x + r_
					2: p.z = a.position.z - r_
					3: p.z = a.end.z + r_
	return p
func _initialize() -> void: seed(3); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func _process(_d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; if f < 10: return false
	var mis := 0; var weg := 0; var P := []; var c: Vector3 = g.jebbe.position
	for i in 6000: P.append([c + Vector3(randf_range(-60, 60), randf() * 2.0, randf_range(-90, 90)), [.09, .24, .3, .5][i % 4]])
	var u := []; var t0 := Time.get_ticks_usec(); for q in P: u.append(oud(q[0], q[1]))
	var t1 := Time.get_ticks_usec(); var n := []; for q in P: n.append(g.wereld.duw_stil(q[0], q[1]))
	var t2 := Time.get_ticks_usec(); for i in P.size(): if u[i] != P[i][0]: weg += 1
	for i in P.size(): if not (u[i] as Vector3).is_equal_approx(n[i]): mis += 1; if mis < 5: print(P[i], u[i], n[i])
	print("KLAAR  %d punten, %d verplaatst, %d anders, %.1f us werd %.1f us, vak %d dozen" % [P.size(), weg, mis, (t1 - t0) / 6000.0, (t2 - t1) / 6000.0, g.wereld._dozen(c).size()]); return true
