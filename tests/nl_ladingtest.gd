extends SceneTree
## Iemand die ligt: optillen, in de kofferbak, ermee rijden, er weer uit
var g; var f := 0; var s := 0; var t := 0.0; var goed := 0; var fout := 0; var q; var w; var L: Node3D
func eis(ok: bool, wat: String) -> void:
	if ok: goed += 1; print("goed  ", wat)
	else: fout += 1; print("FOUT  ", wat)
func verder() -> void: s += 1; t = 0.0
func _initialize() -> void: seed(4); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func _process(d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; t += d; var A = g.spel.lading
	if f == 4: g.dag.uur = 14.0; g.dag.loopt = false; g.dag.weer = 0; g.dag.meteen(); g.verkeer.aantal = 0; g.buurt.aantal_l = 0; g.buurt.aantal_f = 0; g.spel.oma.wacht = 1e9; g.spel.vera.geweest = true; g.wereld.tik(Vector3(-3.8, 0, 30), true); g.jebbe.plaats(Vector3(-3.8, 0, 30), 0); g.vorig_p = Vector3.INF; g.cy = 0.0
	if f < 60: return false
	match s:
		0: var x = g.buurt._maak_loper("kees", 5, ""); x.p = Vector2(-3.8, 28.9); x.dir = Vector2(0, 1); g.buurt.lopers.append(x); g.buurt._houding(x, .016); x.n.position = Vector3(-3.8, 0, 28.9); q = g.buurt.omver(x, null, Vector3(.2, .3, -.3)); verder()
		1: if t > 5.0: var p: Vector3 = q.mens.P[0]; g.jebbe.plaats(Vector3(p.x, 0, p.z + 1.0), 0); g.vorig_p = Vector3.INF; var l := []; A.menu(l); eis(l.size() == 1, "optillen kan"); A.til(q); verder()
		2: if t > 2.0: eis(A.draagt == q and q.mens.P[0].y > 1.2 and q.mens.P[0].distance_to(g.jebbe.position + Vector3(0, 1.5, 0)) < .5, "over je schouder (%.2f hoog)" % q.mens.P[0].y); w = g.verkeer.uit_parkeervak(g.wereld.autos.values()[0]); w.pos = Vector2(0, 30); w.fwd = Vector2(0, -1); w.vel = Vector2.ZERO; g.verkeer.botsen._na(w); g.jebbe.plaats(Vector3(.3, 0, 30 + w.M.L + .6), 0); g.vorig_p = Vector3.INF; verder()
		3: if t > .5: eis(g.spel._wat()[0] == "la_in", "E: %s" % [g.spel._wat()]); g.spel.e(); verder()
		4: if t > 2.0: var l: Vector2 = g.verkeer._lokaal(w, q.p); eis(A.draagt == null and absf(l.x) < w.M.W and l.y > .5 and l.y < w.M.L, "ligt in de kofferbak %s" % l); w.pos = Vector2(0, 20); g.verkeer.botsen._na(w); g.jebbe.plaats(Vector3(.3, 0, 20 + w.M.L + .6), 0); g.vorig_p = Vector3.INF; verder()
		5: if t > .5: eis(q.p.distance_to(w.pos) < 2.5, "hij rijdt mee"); eis(not g.spel.ambu._telt(q), "geen ambulance voor wie in een bak ligt"); eis(g.spel._wat()[0] == "la_uit", "E: %s" % [g.spel._wat()]); g.spel.e(); verder()
		6: if t > 1.5: eis(A.draagt == q, "weer over je schouder"); g.jebbe.plaats(Vector3(-3.8, 0, 26), 0); g.vorig_p = Vector3.INF; verder()
		7: if t > .5: eis(g.spel._wat()[0] == "la_neer", "neerleggen kan"); g.spel.e(); verder()
		8: if t > 5.0: eis(not q.gedragen and q.mens.P[0].y < .5 and g.jebbe.hand_w == 0.0, "ligt weer op de stoep (%.2f)" % q.mens.P[0].y); print("KLAAR  %d goed, %d fout" % [goed, fout]); quit(1 if fout else 0); return true
	return false
