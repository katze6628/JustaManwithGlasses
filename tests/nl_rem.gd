extends SceneTree
## Remweg op vlakke weg (z = 61): vol remmen vanaf 50 en 100 km/h, droog en nat. Meet de afstand tot stilstand.
var g; var f := 0; var inv := [0.0, 0.0, false]; var a; var nat := 0.0; var klaar := false
func _initialize() -> void: seed(4); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func _inv() -> Array: return inv
func zet(kmu: float) -> void:
	var V = g.verkeer
	for w in V.wagens.duplicate(): if w != g.rijder.auto: V._weg(w)
	g.wereld.tik(Vector3(300, 0, 61), true); a = V.uit_parkeervak({"p": Vector3(276, 0, 61.6), "yaw": -PI / 2, "t": 0, "c": Color(.3, .3, .3), "k": 0, "nodes": [], "v": {"d": []}, "box": AABB()}); g.rijder.instappen(a)
	var v: float = kmu / 3.6; g.rijder.start_t = 0; a.vel = a.fwd * v; a.v = v; a.a_v = v; a.om_w = v / .315; a.bak = 5 if kmu > 60 else 3; a.naar = a.bak; g.jebbe.position = Vector3(300, 0, 61)
func stap(n: int) -> void:
	for i in n: g.rijder.voor(1.0 / 60.0); a.rem = a.rem_; g.verkeer.botsen.nat = nat; g.verkeer.botsen.stap(a, 1.0 / 60.0); g.verkeer._zet(a, 1.0 / 60.0)
func _process(_d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1
	if f < 3: return false
	if klaar: return true
	klaar = true; g.gepauzeerd = true; g.verkeer.aantal = 0; g.rijder.invoer = _inv
	for kmu in [50, 100]:
		for n in [0.0, 1.0]:
			nat = n; zet(kmu); inv = [0.0, 0.0, false]; stap(60)
			var p0: Vector2 = a.pos; inv = [0.0, -1.0, false]; var t := 0.0; var gem := 0.0
			while a.v > .2 and t < 12.0:
				stap(1); t += 1.0 / 60.0
			var dist: float = a.pos.distance_to(p0); var gem_g: float = (kmu / 3.6) / maxf(t, .001) / 9.81
			print("KLAAR %d km/u %s: stilstand na %.1f m in %.1f s (gemiddeld %.2f g)" % [kmu, "nat" if n > 0 else "droog", dist, t, gem_g])
	quit(); return true
