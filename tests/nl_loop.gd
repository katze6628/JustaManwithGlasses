extends SceneTree
## Looptest: rent kilometers door de testlocatie en meldt vastlopen, in-een-muur staan en haperingen.
## godot --headless --path . -s res://tests/nl_loop.gd
var g; var f := 0; var vorige := Vector3.ZERO; var last := 0; var tijden: Array = []; var weg := 0.0; var binnen := 0; var vast := 0; var proef := Vector3.ZERO; var soorten := {}; var maxv := 0; var knopen := 0; var s0 := Vector3.ZERO
func _initialize() -> void:
	seed(5); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func toets(k: int, aan: bool) -> void:
	var e := InputEventKey.new(); e.physical_keycode = k; e.keycode = k; e.pressed = aan; Input.parse_input_event(e)
func _process(_d: float) -> bool:
	f += 1; var nu := Time.get_ticks_usec()
	if f > 30: tijden.append([(nu - last) / 1000.0, f])
	last = nu
	if f == 5: toets(KEY_W, true); toets(KEY_SHIFT, true); vorige = g.jebbe.position; proef = vorige
	if f > 5:
		var p: Vector3 = g.jebbe.position; weg += p.distance_to(vorige); vorige = p; maxv = maxi(maxv, g.wereld.vakken.size()); soorten[g.Wereld.soort(roundi(p.x / 60.0), roundi(p.z / 120.0))] = 1
		for a in g.wereld._dozen(p):
			var m = a.grow(-minf(.06, minf(a.size.x, a.size.z) * .4)) if a.size.y > .3 else AABB()
			if m.has_point(p + Vector3(0, .8, 0)): binnen += 1; print("BINNEN ", p, " ", a); break
		if not p.is_finite() or absf(g.h) > 3: print("RARE PLEK ", p, " ", g.h)
	if f % 90 == 0:
		if g.jebbe.position.distance_to(proef) < 1.0:
			vast += 1; g.cy += PI * randf_range(.4, 1.6)
		else: g.cy = lerp_angle(g.cy, roundf(g.cy / (PI / 2)) * PI / 2, .7) + randf_range(-.35, .35)
		proef = g.jebbe.position
	if f % 1200 == 0:
		var pp := Vector3(randi_range(-60, 60) * 60.0 + 1.0, 0, randi_range(-40, 40) * 120.0 + 5); g.jebbe.plaats(pp, 0); g.wereld.tik(pp, true); vorige = pp; proef = pp; last = Time.get_ticks_usec(); g.cy = 0
	if f % 1200 == 100: s0 = g.jebbe.position
	if f % 1200 == 130: print("snelheid %.2f m/s  %s" % [g.jebbe.position.distance_to(s0), g.jebbe.position])
	if f == 1500 or f == 3000: toets(KEY_T, true); toets(KEY_T, false)
	if f == 1000: knopen = get_node_count()
	if f >= int(OS.get_environment("BEELDEN") if OS.has_environment("BEELDEN") else "6000"):
		tijden.sort_custom(func(a, b): return a[0] > b[0]); var n := tijden.size()
		print("weg %.0f m  binnen %d  vastgelopen %d/%d  vakken max %d  soorten %s  knopen %d -> %d" % [weg, binnen, vast, f / 90, maxv, soorten.keys(), knopen, get_node_count()])
		print("ms: mediaan %.1f  99%% %.1f  zwaarste %s" % [tijden[n / 2][0], tijden[n / 100][0], tijden.slice(0, 8)]); return true
	return false
