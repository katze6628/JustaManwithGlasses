extends SceneTree
## Racen tegen Jordy: komt zijn auto, start het aftellen, rijdt hij de hele route, en klopt het geld als je wint, verliest of weggaat?
var g; var R; var f := 0; var s := 0; var t := 0.0; var goed := 0; var fout := 0; var k; var g0 := 0.0; var ronde := 0
func eis(ok: bool, wat: String) -> void:
	if ok: goed += 1; print("goed  ", wat)
	else: fout += 1; print("FOUT  ", wat)
func verder() -> void: s += 1; t = 0.0
func _initialize() -> void: seed(4); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func _process(d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; t += d
	if f == 4: R = g.spel.race; g.dag.uur = 13.0; g.dag.loopt = false; g.buurt.aantal_l = 0; g.buurt.aantal_f = 0; g.spel.vera.geweest = true; g.spel.oma.wacht = 1e9; g.spel.figuren.geld = 50.0; g.spel.figuren.pet_t = 1e9; var p: Vector2 = g.spel.figuren.plek("jordy") + Vector2(1.5, 0); var q := Vector3(p.x, 0, p.y); q.y = g.Wereld.hoogte(q); g.wereld.tik(q, true); g.jebbe.plaats(q, 0); g.vorig_p = Vector3.INF
	if f < 60: t = 0.0; return false
	match s:
		0:
			if t < 3.0: return false
			eis(g.spel.figuren.hier.has("jordy"), "Jordy staat er"); eis(R._zet_klaar(), "zijn auto komt voorrijden, route van %d meter" % roundi(R.lengte)); if R.w == null: s = 9; return false
			R.st = "wacht"; R.t = 0.0; R.pech = -1.0; g0 = g.spel.figuren.geld; verder()
		1:
			if t < 3.0: return false
			eis(R.w in g.verkeer.wagens and R.w.v < .1, "hij wacht op je"); eis(g.wereld.autos.size() > 0, "er staat een auto in de buurt"); k = g.verkeer.uit_parkeervak(g.wereld.autos.values()[0]); k.pos = R.w.f + Vector2(4.5, 0); k.fwd = R.w.fwd; g.verkeer.botsen._na(k); g.rijder.instappen(k); verder()
		2:
			if t < 6.0: return false
			eis(R.st == "race" and R.doel() != null, "drie, twee, rijden (%s)" % R.st); verder()
		3:      # jij blijft naast hem staan kijken: hij rijdt de route uit
			if R.w: k.pos = R.w.f + Vector2(0, 40.0 if ronde == 0 else 0.0); k.vel = Vector2.ZERO
			if R.st == "" or t > 440.0: eis(R.st == "" and (g.spel.figuren.geld == g0 - 20.0 or t > 415.0), "hij is er na %.0f s, jij betaalt (%.0f euro over)" % [t, g.spel.figuren.geld]); verder()
		4:
			var p: Vector2 = g.spel.figuren.plek("jordy"); k.pos = p + Vector2(12, 0); eis(R._zet_klaar(), "nog een keer"); R.st = "tel"; R.t = 0.0; R.pech = -1.0; g0 = g.spel.figuren.geld; verder()
		5:
			if t < 6.0: return false
			k.pos = R.eind + Vector2(3, 0); k.vel = Vector2.ZERO; verder()
		6:
			if t < 1.0: return false
			eis(R.st == "" and g.spel.figuren.geld == g0 + 20.0, "eerder bij de streep: %.0f euro %s" % [g.spel.figuren.geld, [R.st, R.t, R._jp(), R.eind, k in g.verkeer.wagens]]); verder()
		_: print("KLAAR  %d goed, %d fout" % [goed, fout]); quit(1 if fout else 0); return true
	return false
