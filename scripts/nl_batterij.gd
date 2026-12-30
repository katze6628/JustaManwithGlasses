extends Node3D
## De batterij voor Slagerij Het Lieve Mensje: twaalf volwassen mensen in twee lagen hokken, een A4'tje de man. Zoals we dat met kippen heel gewoon vinden.
const Sl := preload("res://scripts/nl_slagerij.gd"); const Bw := preload("res://scripts/nl_bouw.gd"); const Pl := preload("res://scripts/nl_plekken.gd"); const Vies := preload("res://scripts/nl_vies.gd"); const Mens := preload("res://scripts/nl_mens.gd"); const Stem := preload("res://scripts/nl_stem.gd"); const T := preload("res://scripts/nl_stemtekst.gd")
const P := Sl.O + Vector3(14.55, 0, .9); const KOL := 6; const B := .80; const H := .80; const VOET := .34; const PRAAT := ["kees", "lotte", "daan", "truus"]
var g; var spel; var node: Node3D; var mens: Array = []; var t := 0.0; var klok := 0.0; var open_ := false; var dicht_na := 0.0; var zeg_t := 6.0; var deur: Array = []
func start(m, s) -> void: g = m; spel = s
func _jp() -> Vector2: return Vector2(g.jebbe.position.x, g.jebbe.position.z)
func _af() -> float: return _jp().distance_to(Vector2(P.x, P.z))
static func bouw(w, v: Dictionary) -> void:
	## het vaste deel hoort bij het gebouw: frame, gaas, goot met eieren en een bord
	Pl._stof(); var b = Bw.Bouw.new(); var o := P - Sl.O; var L := KOL * B
	for i in KOL + 1: for x in [-.40, .40]: b.doos("staal", o + Vector3(x, (VOET + 2 * H + .1) * .5, -L * .5 + i * B), Vector3(.035, VOET + 2 * H + .1, .035))
	for r in 3: b.doos("staal", o + Vector3(0, VOET + r * H + (.05 if r == 2 else 0.0), 0), Vector3(.86, .035, L + .04))
	for r in 2:
		for i in KOL * 8: b.doos("staal", o + Vector3(-.40, VOET + r * H + H * .5, -L * .5 + (i + .5) * .1), Vector3(.007, H, .007))
		for y in [.28, .56]: b.doos("staal", o + Vector3(-.40, VOET + r * H + y, 0), Vector3(.009, .009, L))
		for i in KOL + 1: for j in 6: b.doos("staal", o + Vector3(-.36 + j * .14, VOET + r * H + H * .5, -L * .5 + i * B), Vector3(.007, H, .007))
		b.doos("zk_rvs", o + Vector3(-.50, VOET + r * H - .03, 0), Vector3(.16, .02, L)); b.doos("zk_rvs", o + Vector3(-.575, VOET + r * H, 0), Vector3(.012, .07, L))
	b.doos("zk_rvs", o + Vector3(.02, VOET + 2 * H + .09, 0), Vector3(1.0, .03, L + .16)); b.doos("hout", o + Vector3(0, .03, 0), Vector3(1.05, .05, L + .2))
	b.doos("wit", o + Vector3(-.50, VOET + 2 * H + .26, 0), Vector3(.03, .30, 2.6))
	w._i(v.n, b.klaar(), Vector3.ZERO, 0, {}).name = "batterij"
	Pl._bord(v, "BATTERIJMENSEN", o + Vector3(-.525, VOET + 2 * H + .26, 0), -PI / 2, 46, Color(.45, .02, .03)); Pl._bord(v, "Eén A4'tje per persoon. Ruimer dan wettelijk verplicht.", o + Vector3(-.60, VOET + H + .0, 0), -PI / 2, 15, Color(.08, .07, .06))
	w._dicht(v, o + Vector3(-.55, 0, -L * .5 - .05), o + Vector3(.45, VOET + 2 * H + .1, L * .5 + .05))
func _vul() -> void:
	node = Node3D.new(); add_child(node); var l: Array = Mens.LOPERS.filter(func(n): return spel.schuld.leeft(n)); l = l if l.size() else Mens.LOPERS.duplicate(); var q := RandomNumberGenerator.new(); q.seed = 77; mens = []
	for r in 2:
		for i in KOL:
			var n := Node3D.new(); node.add_child(n); n.position = P + Vector3(.06, VOET + r * H + .02, -KOL * B * .5 + (i + .5) * B); n.rotation.y = PI / 2 + q.randf_range(-.22, .22); var m := Mens.new(); n.add_child(m); m.maak(l[(i * 2 + r * 5) % l.size()], [Color(.42, .40, .36), Color(.36, .34, .30), Color(.30, .30, .28)][q.randi() % 3], 2.0, Color(.30, .29, .26)); mens.append({"m": m, "n": n, "z": q.randf() * 9.0}); _pose(mens[-1], .016)
	var ei := SphereMesh.new(); ei.radius = .024; ei.height = .058; ei.radial_segments = 12; ei.rings = 6; var st := Vies.stof(Color(.84, .70, .55), .5)
	for r in 2: for i in 11: Vies.ding(node, ei, P + Vector3(-.51, VOET + r * H + .005, q.randf_range(-2.2, 2.2)), st, Vector3(PI / 2, q.randf() * 3.0, 0)).visibility_range_end = 25.0
func _pose(e: Dictionary, dt: float) -> void:
	## opgevouwen: knieen bij de oren, hoofd tegen het dak, vingers om de spijlen
	var m = e.m; var k: float = klok + e.z; var ma: float = m.maat; var kj := 24.0 * sin(k * .43) * smoothstep(.2, .7, absf(sin(k * .19))); m.afstand(e.get("af", 9.0)); m.ogen(dt)
	m.romp(Vector3(.02 * sin(k * .3), .115, .20) * ma, Vector3(-8, 0, 0), Vector3(-30 + .8 * sin(k * 1.5), kj * .1, 3), Vector3(-34 + 1.0 * sin(k * 1.5), kj * .15, 4), Vector3(-26.0, kj, 10.0 * sin(e.z))); m.mond = maxf(m.mond, Stem.mond(m))
	for i in 2:
		var s := -1.0 if i == 0 else 1.0; m.been(i, Vector3(s * .13, .085, -.20 - .03 * i), Vector3(s * .55, 1.0, -.15), Basis(Vector3.UP, -s * .25)); m.arm(i, Vector3(s * (.20 + .05 * sin(e.z + i)), .34 + .12 * sin(e.z * 3.0 + i * 2.0), -.40), Vector3(s * 1.0, -.2, .2), Mens.handstand(i, Vector3(-s * .3, .7, -.5), Vector3(0, 0, -1)))
	m.greep(true); m.klaar()
func _staat() -> bool: var v = g.wereld.vakken.get(Sl.VAK); return v != null and is_instance_valid(v.n) and v.n.get_node_or_null("batterij") != null
func na(dt: float) -> void:
	klok += dt; t -= dt; zeg_t -= dt; var af := _af()
	if t <= 0.0:
		t = .5
		if open_ and klok > dicht_na and af > 70.0: open_ = false
		if node == null and af < 55.0 and not open_ and _staat(): _vul()
		elif node != null and (af > 75.0 or not _staat()): node.queue_free(); node = null; mens = []
	if node == null or mens.is_empty(): return
	var n := 12 if af < 6.0 else (4 if af < 18.0 else 1)
	for i in n: var e: Dictionary = mens[(Engine.get_process_frames() * n + i) % mens.size()]; e["af"] = af; _pose(e, dt * mens.size() / n)
	if zeg_t <= 0.0 and af < 6.0 and not g.verkeer.rijdt: zeg_t = randf_range(13.0, 24.0); var k := str(randi() % 4); var e: Dictionary = mens[randi() % mens.size()]; Stem.speel("ko_%s_%s" % [k, PRAAT[randi() % 4]], e.m, .5, 1.0); g.rijder.zeg("Uit een hok: \"%s\"" % T.KOOI[k], 4.5)
func wat() -> Array: return ["ba_open", "E   de hokken openzetten"] if node != null and mens.size() and g.jebbe.kan_iets() and not g.verkeer.rijdt and absf(_jp().x - (P.x - 1.0)) < .9 and absf(_jp().y - P.z) < 2.8 else []
func doe(_k: String) -> void: spel.meld("batterij", {})
func gebeurt(wie: int) -> void:
	open_ = true; dicht_na = klok + 480.0; g.sfx.speel("deur", P + Vector3(0, 1, 0), 2, .7); g.sfx.speel("krak", P + Vector3(0, .8, 0), 0, .8); if _af() < 25.0: g.rijder.zeg("Twaalf mensen strekken hun benen. Dat kraakt. Eén van hen vraagt of hij morgen weer terug mag.", 6.0)
	if node: node.queue_free(); node = null; mens = []
	if wie != spel.ik(): return
	for i in 4:
		var n: String = g.buurt._naam(); if n == "": return
		var v: Vector3 = g.wereld.duw_stil(P + Vector3(-1.1, 0, -1.8 + i * 1.2), .3); var L = g.buurt._maak_loper(n, 91 + i, ""); g.buurt._weg_kleding(L, Color(.42, .40, .36), 2.0, Color(.30, .29, .26)); L.p = Vector2(v.x, v.z); L.h = g.wereld.hoogte(v); L.dir = Vector2(-1, 0); L.punten = PackedVector2Array([L.p, L.p + Vector2(-6, 0)]); L.i = 1; g.buurt.lopers.append(L); g.buurt._houding(L, .016); L.n.position = Vector3(L.p.x, L.h, L.p.y); g.buurt.aan_de_loop(L, true)
