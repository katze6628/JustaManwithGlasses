extends SceneTree
## Met de auto, te voet en op de fiets door een sloot, en er weer uit. En plassen in de auto.
var g; var f := 0; var inv := [0.0, 1.0, false]; var stap := 0; var t := 0.0; var a; var goed := 0; var fout := 0; var laag := 0.0; var in_ := false; var vm := 0.0
func eis(ok: bool, wat: String) -> void:
	if ok: goed += 1; print("goed  ", wat)
	else: fout += 1; print("FOUT  ", wat)
func _inv() -> Array: return inv
func _p() -> bool: return in_
func _initialize() -> void: seed(4); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func _process(d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; t += d
	if f == 4: g.verkeer.aantal = 0; g.buurt.aantal_l = 0; g.buurt.aantal_f = 0; g.rijder.invoer = _inv; g.spel.plassen.vast = _p; g.wereld.tik(Vector3(420, 0, 20), true); g.nat = 0.0
	if f < 6: return false
	match stap:
		0: a = g.verkeer.uit_parkeervak({"p": Vector3(405, 0, 20), "yaw": -PI / 2, "t": 0, "c": Color(.3, .3, .3), "k": 0, "nodes": [], "v": {"d": []}, "box": AABB()}); print(g.wereld.soort(9, 0), g.wereld.hoogte(Vector3(420, 0, 20))); g.rijder.instappen(a); stap = 1; t = 0.0
		1:
			laag = minf(laag, a.lijf.global_position.y if a.lijf.is_inside_tree() else 0.0); vm = maxf(vm, a.vel.length())
			if a.pos.x > 428.0 or t > 25.0: eis(a.pos.x > 428.0, "door de sloot en er weer uit (%.0f s, top %.0f km/u, diepste %.2f m)" % [t, vm * 3.6, laag]); eis(g.spel.sloot.in_.has(a), "de sloot is gemerkt"); eis(a.pos.is_finite() and a.vel.is_finite(), "auto is heel"); in_ = true; g.spel.plassen.blaas = 1.0; g.spel.plassen.druk(); inv = [0.0, 0.0, false]; stap = 2; t = 0.0
		2: if t > 3.4: in_ = false; stap = 3; t = 0.0
		3: if t > .2: eis(a.has_meta("nat") and g.spel.plassen.blaas < .8 and g.spel.plassen.auto_t < 0.0, "plassen in de auto"); a.vel = Vector2.ZERO; g.rijder.uitstappen(); stap = 4; t = 0.0
		4: if t > 1.0: g.jebbe.plaats(Vector3(420, 0, 10), 0); g.vorig_p = Vector3.INF; stap = 5; t = 0.0
		5: if t > 1.0: eis(g.houder.position.y < -1.0 and g.spel.sloot.nat_t > 0.0, "te voet in de sloot (%.2f m)" % g.houder.position.y); print("KLAAR  %d goed, %d fout" % [goed, fout]); return true
	return false
