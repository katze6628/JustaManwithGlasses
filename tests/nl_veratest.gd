extends SceneTree
## Vera: valt ze goed, houdt ze je vast, kun je helpen en kun je weg?
var g; var f := 0; var s := 0; var t := 0.0; var goed := 0; var fout := 0; var weg := OS.get_environment("WEG") != ""; var h0 := 0.0; var nid := 0
func eis(ok: bool, wat: String) -> void:
	if ok: goed += 1; print("goed  ", wat)
	else: fout += 1; print("FOUT  ", wat)
func verder() -> void: s += 1; t = 0.0
func _initialize() -> void: seed(int(OS.get_environment("ZAAD")) if OS.has_environment("ZAAD") else 4); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func _process(d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; t += d; var V = g.spel.vera
	if f == 4: g.dag.uur = 14.0; g.dag.loopt = false; g.dag.weer = 0; g.dag.meteen(); g.verkeer.aantal = 0; g.buurt.aantal_l = 0; g.buurt.aantal_f = 0; g.spel.oma.wacht = 1e9; g.spel.pakket.wacht = 1e9; g.wereld.tik(Vector3(3.6, 0, 40), true); g.jebbe.plaats(Vector3(3.6, 0, 40), PI); g.vorig_p = Vector3.INF; g.cy = PI; V.wacht = 1e9
	if f < 90: return false
	match s:
		0: V.wacht = 0.0; if V.st == "rijdt" or t > 20.0: eis(V.st == "rijdt", "ze komt eraan na %.1f s" % t); verder()
		1: if V.st != "rijdt": eis(V.s != null and V.s.letsel.has("been0") and V.s.bot.size() > 0, "ze ligt, met een open breuk (%.1f s)" % t); eis(g.verkeer.wagens.size() >= 0 and V.sc != null, "de scooter ligt er ook"); verder()
		2:
			if t > 4.0: var a: Vector3 = V.s.mens.P[0]; eis(V.sv.length() < .1 and V.sc.global_basis.y.y < .3, "scooter ligt op zijn kant, %.1f m van je af" % V.sc.position.distance_to(g.jebbe.position)); print("goed  ze ligt op %.1f m, bewust %.1f, iss %d" % [Vector2(a.x - g.jebbe.position.x, a.z - g.jebbe.position.z).length(), V.s.bewust, V.s.iss]); if V.st != "vast": var ri: Vector3 = (g.jebbe.position - a); ri.y = 0; g.jebbe.plaats(Vector3(a.x, 0, a.z) + ri.normalized() * 1.0, 0.0); g.vorig_p = Vector3.INF
			if t > 4.0: verder()
		3: if V.st == "vast" or t > 8.0: eis(V.st == "vast" and g.spel.keuzes.size() == 2, "ze houdt je been vast"); verder()
		4:
			if t > 1.5: var i := 0 if V.s.mens.P[5].distance_to(V._enkel()) < V.s.mens.P[8].distance_to(V._enkel()) else 1; eis(V.s.mens.P[5 + i * 3].distance_to(V._enkel()) < .12, "haar hand zit om je enkel (%.2f m)" % V.s.mens.P[5 + i * 3].distance_to(V._enkel())); var k: Callable = g.spel.keuzes[1 if weg else 0][1]; g.spel._kies([]); k.call(); verder()
		5:
			if weg and t > .5: eis(V.st == "ligt" and V.los, "losgerukt"); g.jebbe.plaats(g.jebbe.position + Vector3(0, 0, 9), 0.0); g.vorig_p = Vector3.INF; verder()
			if not weg and t > 3.0: eis(V.st == "help" and V.s.gebeld > 0.0 and g.jebbe.clip_name == "breekarm", "je houdt haar been stil en 112 is gebeld"); verder()
		6:
			if weg and t > 3.0: eis(V.weg_, "ze roept je na"); eis(g.jebbe.kan_iets(), "en jij kunt verder"); V.wacht = 0.0; eis(not V.komt(), "ze komt geen tweede keer"); return _uit()
			if not weg and (V.s == null or t > 130.0): eis(V.s == null and g.jebbe.kan_iets(), "de ambulance neemt haar mee en jij staat weer (%.0f s) %s" % [t, [g.jebbe.state, g.jebbe.clip_name, V.st, g.spel.film.bezig, g.jebbe.visible]]); eis(is_instance_valid(V.sc), "de scooter blijft liggen"); return _uit()
	return false
func _uit() -> bool: print("KLAAR  %d goed, %d fout" % [goed, fout]); quit(1 if fout else 0); return true
