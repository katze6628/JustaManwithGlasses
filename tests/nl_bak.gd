extends SceneTree
## Schakelen met koppeling: wegrijden, opschakelen, afslaan, starten.
var g; var f := 0; var a; var inv := [0.0, 0.0, false, true]; const DT := 1.0 / 60
func _initialize() -> void: seed(4); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func _inv() -> Array: return inv
func loop(s: float, naam: String) -> void:
	var lo := 9999.0; var hi := 0.0
	for i in int(s * 60): g.rijder.voor(DT); g.verkeer.tik(DT); lo = minf(lo, a.toeren); hi = maxf(hi, a.toeren)
	print("%-34s v %5.1f km/u  versn %d  toeren %4d (%4d-%4d)  draait %s  koppel %.2f" % [naam, a.v * 3.6, a.bak, a.toeren, lo, hi, a.draait, a.koppel])
func _process(_d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1
	if f < 3: return false
	g.gepauzeerd = true; g.wereld.tik(Vector3(300, 0, 61), true); g.verkeer.aantal = 0
	for w in g.verkeer.wagens.duplicate(): g.verkeer._weg(w)
	a = g.verkeer.uit_parkeervak({"p": Vector3(272, 0, 61.6), "yaw": -PI / 2, "t": 0, "c": Color(.3, .03, .03), "k": 2, "nodes": [], "v": {"d": []}, "box": AABB()}); g.rijder.invoer = _inv; g.rijder.bakstand = 2; g.rijder.instappen(a); loop(2.0, "gestart, koppeling in"); g.rijder.schakel(1); loop(.5, "in zijn 1")
	inv = [0.0, 0.0, false, false]; loop(1.5, "koppeling laten opkomen zonder gas"); 
	if a.draait: inv = [0.0, -1.0, false, false]; loop(1.5, "remmen zonder koppeling")
	inv = [0.0, 0.0, false, true]; loop(.3, "koppeling in"); g.rijder.starten(); loop(1.5, "opnieuw gestart"); inv = [0.0, .5, false, true]; loop(.4, "beetje gas"); inv = [0.0, .6, false, false]; loop(2.5, "weggereden"); inv = [0.0, 0.0, false, true]; loop(.25, "koppeling in"); g.rijder.schakel(2); loop(.3, "in zijn 2"); inv = [0.0, .8, false, false]; loop(3.0, "optrekken 2"); g.rijder.schakel(3); loop(.2, "schakelen zonder koppeling (kraakt)"); inv = [0.0, 0.0, false, true]; loop(.25, "koppeling"); g.rijder.schakel(3); loop(.3, "3"); inv = [0.0, .8, false, false]; loop(3.0, "optrekken 3"); inv = [0.0, 0.0, false, false]; loop(3.0, "motorrem"); inv = [0.0, -1.0, false, false]; loop(4.0, "stoppen in 3 zonder koppeling"); return true
