extends SceneTree
## Omaatjes: helpen oversteken, halverwege loslaten, beroven, stoppen, teruggeven, de ring
var g; var f := 0; var s := 0; var t := 0.0; var goed := 0; var fout := 0; var m := {}
func eis(ok: bool, wat: String) -> void:
	if ok: goed += 1; print("goed  ", wat)
	else: fout += 1; print("FOUT  ", wat)
func verder() -> void: s += 1; t = 0.0
func bij(p: Vector2) -> void: g.jebbe.plaats(Vector3(p.x, 0, p.y), 0); g.vorig_p = Vector3.INF
func jp() -> Vector2: return Vector2(g.jebbe.position.x, g.jebbe.position.z)
func kies(k: String) -> bool:
	for q in g.spel.keuzes: if str(q[0]).begins_with(k): var c: Callable = q[1]; g.spel._kies([]); c.call(); return true
	return false
func _ja() -> bool: return true
func leeg() -> void:
	for w in g.buurt.lopers.duplicate(): g.buurt._weg(w)
	g.spel.oma.oma = null; g.spel.oma.st = ""; g.spel.oma.wacht = 1e9; g.spel.oma._vrij()
func _initialize() -> void: seed(int(OS.get_environment("ZAAD")) if OS.has_environment("ZAAD") else 4); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func _process(d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; t += d; var O = g.spel.oma
	if f == 4: g.dag.uur = 14.0; g.dag.loopt = false; g.dag.weer = 0; g.dag.meteen(); g.verkeer.aantal = 0; g.buurt.aantal_l = 0; g.buurt.aantal_f = 0; g.spel.pakket.wacht = 1e9
	if f < 60: return false
	match s:
		0:
			bij(Vector2(-3.5, 31)); var n := 0; for i in 40: if O._plek().size(): n += 1
			eis(n > 1, "er zijn genoeg plekken om over te steken (%d van 40)" % n); leeg(); var p := []; for i in 60: if p.is_empty(): p = O._plek()
			eis(O.komt(p), "ze staat er: %s" % [p]); bij(O.oma.p + (O.naar - O.van).normalized() * 1.1); verder()
		1:
			if t < .5: return false
			var W = g.spel._wat(); eis(W.size() and W[0] == "om_praat", "E: %s" % [W]); g.spel.e(); eis(kies("Een arm"), "arm geven"); m.a = O.van; m.b = O.naar; verder()
		2:
			if O.st == "arm": var ri: Vector2 = (m.b - m.a).normalized(); bij(O.oma.p + ri * .2 + ri.orthogonal() * .55); m.v = O.oma.p; m.w = O.oma
			if O.st == "arm" and t > 4.0 and not m.has("arm"): m.arm = true; eis(O.oma.deel.get("arm_om") != null, "ze houdt je arm vast")
			if O.st != "arm" or t > 40.0: eis(m.v.distance_to(m.b) < .8, "aan de overkant in %.0f s" % t); verder()
		3: if t > 9.0: leeg(); var p := []; for i in 60: if p.is_empty(): p = O._plek()
		4: pass
	if s == 3 and t > 9.0:
		var p := []; for i in 60: if p.is_empty(): p = O._plek()
		O.komt(p); bij(O.oma.p + (O.naar - O.van).normalized() * 1.1); m.n = O.oma.mens.naam; s = 5; t = 0.0
	elif s == 5 and t > .5: g.spel.e(); eis(kies("Haar tas"), "tas pakken"); s = 6; t = 0.0
	elif s == 6 and t > 2.0: eis(O.st == "trek", "ze houdt vast"); eis(g.spel.klik(MOUSE_BUTTON_RIGHT) and O.st == "", "loslaten kan"); eis(g.jebbe.kan_iets(), "je staat weer vrij"); s = 7; t = 0.0
	elif s == 7 and t > 2.0:
		leeg(); g.spel.buur.mening = {}; var p := []; for i in 60: if p.is_empty(): p = O._plek()
		O.komt(p); bij(O.oma.p + (O.naar - O.van).normalized() * 1.1); m.n = O.oma.mens.naam; s = 8; t = 0.0
	elif s == 8 and t > .5: O._pak(); s = 9; t = 0.0; m.k = 0.0
	elif s == 9:
		m.k += d
		if m.k > .2: m.k = 0.0; g.spel.klik(MOUSE_BUTTON_LEFT)
		if O.st != "trek" or t > 30.0: eis(O.stuk == 2 and g.buurt.slacht.size() == 1, "tas los na %.1f s, zij ligt" % t); m.s = g.buurt.slacht[0]; s = 10; t = 0.0
	elif s == 10 and t > 5.0:
		var q = m.s; eis(q.letsel.has("heup") and q.letsel.has("arm1") and q.letsel.has("sleutel1"), "letsel: %s" % [q.letsel.keys()]); eis(g.jebbe.kan_iets(), "je kunt weer bewegen")
		bij(q.p + Vector2(.8, 0)); s = 11; t = 0.0
	elif s == 11 and t > .6:
		var l := []; O.menu(l); eis(l.size() == 3, "keuzes: %s" % [l.map(func(x): return x[0])]); O._zoek(m.s); eis(O.geld > 0.0, "geld: %.2f" % O.geld); O._zoek(m.s); print(g.rijder.midden.text); O._zoek(m.s); O._zoek(m.s); l = []; O.menu(l)
		s = 115; t = 0.0
	elif s == 115 and t > 1.5 and (g.spel.geweld._vrij() or t > 12.0): g.spel.geweld.vast = _ja; g.spel.geweld.begin(m.s, "ring", 0); s = 12; t = 0.0
	elif s == 12 and (m.s.has_meta("ring") or t > 14.0): eis(m.s.has_meta("ring") and m.s.letsel.has("vinger0"), "de ring na %.1f s: %s" % [t, m.s.letsel.get("vinger0", {}).get("wat")]); g.spel.geweld.vast = Callable(); s = 13; t = 0.0
	elif s == 13 and t > 1.0: var gv: float = O.geld; O._terug(m.s); eis(O.geld < gv and not O.buit.has(m.n), "alles terug"); g.spel.herstel.meteen(); eis(g.spel.schuld.WIE.has(m.n), "ze telt mee voor de buurt"); s = 14; t = 0.0
	elif s == 14 and t > 1.0: print("KLAAR  %d goed, %d fout" % [goed, fout]); quit(1 if fout else 0); return true
	return false
