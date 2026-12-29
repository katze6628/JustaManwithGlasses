extends SceneTree
var g; var f := 0
func _initialize() -> void: g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func _process(_d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1
	if f == 4: g.verkeer.aantal = 0; g.buurt.aantal_l = 0; g.jebbe.plaats(Vector3(2106.2, 0, 70), 0); g.vorig_p = Vector3.INF
	if f < 60: return false
	for P in [Vector2(2106.2, 76.1), Vector2(2165.9, 71.8)]:
		print("PLEK ", P, " soort ", g.Wereld.soort(roundi(P.x / 60.0), roundi(P.y / 120.0)))
		for z in range(-6, 7):
			var r := ""
			for x in range(-8, 9): var p := Vector3(P.x + x * .3, 0, P.y + z * .3); var u: Vector3 = g.wereld.duw_stil(p, .3); r += "%5.2f" % (u - p).length() if (u - p).length() > .01 else "  .  "
			print("RIJ %5.1f " % (P.y + z * .3), r)
	return true
