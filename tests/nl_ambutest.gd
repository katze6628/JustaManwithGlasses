extends SceneTree
## 112 gebeld: komt de ambulance echt, helpen ze, nemen ze hem mee en rijden ze weer weg? Op een paar plekken (PLEK 0..5)
var g; var f := 0; var t := 0.0; var s; var st := ""; var plek := 0; var n := 0; var goed := 0; var fout := 0; var tijd := {}; var vp := {}; var sprong := 0; var w; var einde := 0.0; var blok = null; var door_ := 0
const PL := [Vector2(-3.5, 24), Vector2(-4.4, -20), Vector2(1.0, 30), Vector2(6, 62.0), Vector2(62, 20), Vector2(-20, 66)]
func eis(ok: bool, wat: String) -> void:
	if ok: goed += 1; print("goed  ", wat)
	else: fout += 1; print("FOUT  ", wat)
func _initialize() -> void: seed(int(OS.get_environment("ZAAD")) if OS.has_environment("ZAAD") else 4); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func begin() -> void:
	g.spel.ambu.wacht = 0.0
	var p: Vector2 = PL[plek]; for q in g.buurt.lopers.duplicate(): if q.p.distance_to(p) < 6.0: g.buurt._weg(q)
	g.jebbe.plaats(Vector3(p.x + 1.8, 0, p.y + 2.0), 0); g.vorig_p = Vector3.INF; g.wereld.tik(g.jebbe.position, true)
	var L = g.buurt._maak_loper("henk", 5, ""); L.p = p; L.h = g.Wereld.hoogte(Vector3(p.x, 0, p.y)); L.n.position = Vector3(p.x, L.h, p.y); g.buurt.lopers.append(L); g.buurt._houding(L, .016); s = g.buurt.omver(L, null, Vector3(1.0, .5, .3)); t = 0.0; st = ""; tijd = {}; vp = {}; sprong = 0; w = null; einde = 0.0
func _process(d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; t += d; var A = g.spel.ambu
	if f == 4: g.dag.uur = 14.0; g.dag.loopt = false; g.dag.weer = 0; g.dag.meteen()
	if f < 40: return false
	if f == 40: n = int(OS.get_environment("N")) if OS.has_environment("N") else 3; plek = int(OS.get_environment("PLEK")) if OS.has_environment("PLEK") else 0; begin()
	if is_instance_valid(s) and s.gebeld <= 0.0 and s.rest > 1.2: s.gebeld = .1; s.hulp = true
	if A.r and A.r.st != st: st = A.r.st; tijd[st] = snappedf(t, .1); w = A.r.w; if st == "rijdt": print("start %s halt %s op %.0f m, plan %d" % [w.f, w.halt, V2(w.f), w.plan.size()])
	if OS.get_environment("BLOK") != "" and A.r and st == "rijdt" and not tijd.has("blok"):      # zet auto's in de weg: op de weg vlak voor de plek, en achter hem
		tijd["blok"] = 1; var h: Dictionary = A.r.w.halt; var b: Dictionary = g.verkeer.baan(h.van, h.d); var ds := [14.0] if OS.get_environment("BLOK") == "voor" else [-9.5]
		for x in ds: var bp: Vector2 = b.p[clampi(int((h.s - x) / b.st), 0, b.p.size() - 1)]; var au: Dictionary = g.wereld.autos.values()[3]; var k = g.verkeer.uit_parkeervak(au); k.pos = bp; k.fwd = g.verkeer.D[h.d]; k.vel = Vector2.ZERO; g.verkeer.botsen._na(k); blok = k
	if A.r and A.r.br:
		var bt: Transform3D = A.r.br.global_transform
		for a in g.verkeer.wagens: if A.r.st != "in" or a != A.r.w: for z in [-.93, 0.0, .93]: for x in [-.24, .24]: var bp3: Vector3 = bt * Vector3(x, 0, z); var bl: Vector2 = g.verkeer._lokaal(a, Vector2(bp3.x, bp3.z)); if absf(bl.x) < a.M.W - .04 and absf(bl.y) < a.M.L - .04: door_ += 1; if door_ % 60 == 1: print("DOOR ", A.r.st, " %.1f" % A.r.t, " ", bl.snapped(Vector2(.01, .01)), " eigen ", a == A.r.w, " w ", A.r.w.midden().snapped(Vector2(.1, .1)), " L ", A.r.h[0].p.snapped(Vector2(.1, .1)), " s ", s.p.snapped(Vector2(.1,.1)), A.r.h[0].deel.has("weg"))
	if A.r and A.r.st != "rijdt": for h in A.r.h: if vp.has(h) and vp[h].distance_to(h.p) > .25: sprong += 1
	if f % 60 == 0 and OS.has_environment("LOG") and A.r and A.r.st != "rijdt": for h in A.r.h: print("LOG %s %.1f  %s naar %s v %.2f er %s weg %s kn %.1f klem %.1f kant %s" % [A.r.st, A.r.t, h.p, A._plek(h.deel.ambu)[0], h.v, h.deel.get("am_er"), h.deel.get("weg", []).size(), h.deel.get("kniel", 0.0), h.deel.get("klem", 0.0), A.r.get("kant")])
	vp = {}; if A.r: for h in A.r.h: vp[h] = h.p
	var wat := OS.get_environment("WAT")
	if wat != "" and A.r and A.r.st == "help" and A.r.t > 4.0:
		var h: Array = A.r.h.duplicate(); w = A.r.w
		if wat == "sla": g.buurt.omver(h[0], null, Vector3(1, .3, 0))
		else: g.rijder.instappen(w)
		einde = t
	if einde > 0.0 and t > einde + 6.0:
		eis(A.r == null, "%s: de hulp stopt" % wat); eis(w in g.verkeer.wagens and w.los, "de ambulance blijft staan"); eis(g.verkeer.rijdt == w if wat == "steel" else g.buurt._bij_test == null if "_bij_test" in g.buurt else true, "besturen")
		eis(g.buurt.lopers.all(func(q): return not q.deel.has("ambu") or not (q.deel.get("stuurt") is Callable and q.deel.stuurt == Callable(A, "_stuur"))), "niemand blijft aan een touwtje hangen"); print("KLAAR  %d goed, %d fout" % [goed, fout]); quit(); return true
	if A.r == null and tijd.has("weg") and not (is_instance_valid(s) and s in g.buurt.slacht) or t > 270.0:
		print("PLEK ", plek, " ", tijd); eis(tijd.has("loop"), "plek %d: hij komt aan" % plek); eis(not is_instance_valid(s) or not s in g.buurt.slacht, "Henk is meegenomen"); eis(tijd.has("weg") and A.r == null, "en ze rijden weg"); eis(sprong == 0, "niemand verspringt (%d)" % sprong); eis(door_ < 6, "brancard gaat niet door auto's (%d beelden)" % door_); door_ = 0; if blok and blok in g.verkeer.wagens: g.verkeer._weg(blok)
		if is_instance_valid(s) and s in g.buurt.slacht: g.buurt.slacht.erase(s); s.queue_free()
		if A.r: A._klaar_ermee()
		n -= 1; plek += 1
		if n <= 0 or plek >= PL.size(): print("KLAAR  %d goed, %d fout" % [goed, fout]); quit(1 if fout else 0); return true
		begin()
	return false
func V2(p: Vector2) -> float: return p.distance_to(Vector2(g.jebbe.position.x, g.jebbe.position.z))
