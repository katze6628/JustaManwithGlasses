extends Node
## Het personeel van De Uitbuiter van Kampfen. Juan jaagt ze op in een filmpje, daarna is het aan jou: aan het werk zetten, naar huis sturen, laten staan of slaan.
## Slaan loopt via nl_geweld, zoals bij iedereen op straat. Wie klappen krijgt werkt hier vandaag niet meer.
const Bw := preload("res://scripts/nl_bouw.gd"); const Pl := preload("res://scripts/nl_plekken.gd"); const Geb := preload("res://scripts/nl_gebaar.gd"); const Stem := preload("res://scripts/nl_stem.gd"); const T := preload("res://scripts/nl_figurentekst.gd")
const WIE := {"daan": ["Daan, afwas", Color(.12, .12, .13), Vector2(20.5, -3.5)], "naomi": ["Naomi, bediening", Color(.40, .39, .36), Vector2(21.3, -3.6)], "lotte": ["Lotte, was eigenlijk klant", Color(.22, .07, .07), Vector2(22.1, -3.5)]}
const WERK := {"afwas": ["Afwassen", "doet de afwas van drie weken"], "dweil": ["Dweilen", "dweilt om de vlek heen"], "poets": ["Tafels poetsen", "poetst een tafel die al schoon was"], "friet": ["Friet tellen", "telt de friet. Hardop"]}
const PUNT := {"afwas": [Vector2(28.35, -.6)], "dweil": [Vector2(20.6, 3.6), Vector2(21.6, -.6), Vector2(20.8, -3.2), Vector2(21.9, 2.9)], "poets": [Vector2(19.0, -7.7), Vector2(21.2, -9.9), Vector2(19.1, -11.6)], "friet": [Vector2(28.25, -3.2)]}
const KIJKT := {"afwas": Vector2(1, 0), "friet": Vector2(1, 0)}
var g; var spel; var U; var ploeg := {}; var gezien := -1; var weg_dag := {}; var tekst_t := 0.0; var verdiend := 0.0
func start(m, s) -> void: g = m; spel = s; U = s.uitb
func _jp() -> Vector2: return Vector2(g.jebbe.position.x, g.jebbe.position.z)
static func _w(p: Vector2) -> Vector2: return p + Vector2(Pl.UO.x, Pl.UO.z)
func open() -> bool: return g.dag.uur > 9.0 and g.dag.uur < 23.5
func na(dt: float) -> void:
	tekst_t -= dt
	if not U.binnen() and not spel.film.bezig:
		if ploeg.size() and not U.bezig: _leeg()
		return
	for n in WIE: if not ploeg.has(n) and weg_dag.get(n, -1) != g.dag.dag and open() and (spel.schuld == null or spel.schuld.leeft(n)): _zet_neer(n)
	for n in ploeg.keys():
		var x = ploeg[n].x
		if not is_instance_valid(x.n) or not x in g.buurt.lopers or x.deel.get("stuurt") != Callable(self, "_stuur"): _kwijt(n); continue
		var q: Dictionary = ploeg[n]
		if q.werk != "": _werkt(n, q, dt)
	# de eerste keer dat je de eetkamer in loopt
	if gezien != g.dag.dag and ploeg.size() == WIE.size() and not spel.film.bezig and spel.dienst == 0 and spel.keuzes.is_empty() and not U.bezig and g.jebbe.kan_iets() and _jp().y < 4.4 and _jp().y > -4.4 and _jp().x < Pl.UO.x + 24.0:
		gezien = g.dag.dag; spel.film.speel("personeel", {"ploeg": ploeg}, func(): g.rijder.zeg("Juan is even weg. Nu ben jij de baas.\nE bij iemand: aan het werk zetten, vragen of naar huis sturen.", 7.0))
func _zet_neer(n: String) -> void:
	var w = g.buurt._maak_loper(n, absi(hash("pers" + n)) & 0xffff, ""); g.buurt._weg_kleding(w, WIE[n][1], 0.0, Color(.02, .02, .025)); w.p = _w(WIE[n][2]); w.dir = Vector2(0, 1); w.h = 0.0; w.vast = true; w.deel["vak"] = Vector2i(roundi(w.p.x / 60.0), roundi(w.p.y / 120.0)); w.deel["heet"] = WIE[n][0]; w.deel["geen"] = true; w.deel["stuurt"] = _stuur
	g.buurt.lopers.append(w); g.buurt._houding(w, .016); w.n.position = Vector3(w.p.x, 0, w.p.y); ploeg[n] = {"x": w, "werk": "", "i": 0, "t": 0.0, "geld": 0.0, "moe": 0.0, "gek": 0}; _schort(w)
func _schort(w) -> void:
	var b = Bw.Bouw.new(); b.doos("wit", Vector3(0, -.02, -.135), Vector3(.30, .42, .012)); b.doos("wit", Vector3(0, -.30, -.140), Vector3(.40, .34, .012)); var x := MeshInstance3D.new(); x.mesh = b.klaar(); w.n.add_child(x); w.deel["schort"] = x
func _leeg() -> void:
	for n in ploeg: if ploeg[n].x in g.buurt.lopers: g.buurt._weg(ploeg[n].x)
	ploeg = {}; verdiend = 0.0
func _kwijt(n: String) -> void:
	## geslagen, weggerend of neergegaan: die komt vandaag niet meer terug, en de rest heeft het gezien
	weg_dag[n] = g.dag.dag; ploeg.erase(n); if spel.keuzes.size(): spel._kies([])
	spel.krant.set_meta("ontslag", n)
	for k in ploeg:
		var q: Dictionary = ploeg[k]; q.moe = -1.0
		if q.werk == "": q.werk = "dweil"; q.i = 0
	if ploeg.size(): var k: String = ploeg.keys()[0]; get_tree().create_timer(1.6).timeout.connect(func(): if ploeg.has(k) and U.binnen(): zeg(k, "zag"))
func zeg(n: String, k: String) -> void:
	var x = ploeg[n].x; var s := "fg_%s_%s" % [n, k]; if Stem.st(s): Stem.speel(s, x.n, 1.6, 2.0)
	Geb.zet(x, "praat"); tekst_t = 7.0; g.rijder.zeg("%s: \"%s\"" % [WIE[n][0].get_slice(",", 0), spel.verhaal._breek(T.R[n][k])], 4.5); get_tree().create_timer(3.0).timeout.connect(func(): if ploeg.has(n) and ploeg[n].werk == "": Geb.weg(x))
func _dichtste() -> String:
	var b := ""; var d := 1.8
	for n in ploeg: var a: float = ploeg[n].x.p.distance_to(_jp()); if a < d: d = a; b = n
	return b
func wat() -> Array:
	if not U.binnen() or not spel.keuzes.is_empty() or not g.jebbe.kan_iets() or spel.dienst != 0: return []
	var n := _dichtste(); return ["pe_" + n, "E   %s" % WIE[n][0]] if n != "" else []
func doe(a: String) -> void:
	var n := a.trim_prefix("pe_"); if not ploeg.has(n): return
	var q: Dictionary = ploeg[n]; q.x.dir = (_jp() - q.x.p).normalized(); var l := [["Aan het werk zetten", func(): _welk(n)], ["Hoe gaat het?", func(): if ploeg.has(n): zeg(n, "hoe%d" % (q.gek % 2)); q.gek += 1]]
	if q.werk != "": l.append(["Pauze", func(): if ploeg.has(n): q.werk = ""; Geb.weg(q.x); zeg(n, "pauze")])
	l.append(["Naar huis sturen", func(): _naar_huis(n)]); l.append(["Laat maar", func(): pass]); spel._kies(l, WIE[n][0], 20.0)
func _welk(n: String) -> void:
	var l := []; for k in WERK: l.append([WERK[k][0], func(): _zet_aan(n, k)])
	spel._kies(l, "Wat gaat %s doen?" % WIE[n][0].get_slice(",", 0), 20.0)
func _zet_aan(n: String, k: String) -> void:
	if not ploeg.has(n): return
	var q: Dictionary = ploeg[n]; q.werk = k; q.i = 0; q.t = 0.0; q.x.deel.erase("weg"); zeg(n, "werk"); Geb.weg(q.x)
func _naar_huis(n: String) -> void:
	if not ploeg.has(n): return
	zeg(n, "huis"); var q: Dictionary = ploeg[n]; q.werk = "huis"; q.t = 0.0; q.x.deel.erase("weg")
func _werkt(n: String, q: Dictionary, dt: float) -> void:
	q.t += dt
	if q.werk == "huis":
		if q.x.p.distance_to(_w(Vector2(18.6, 15.2))) < 1.0 or q.t > 40.0: g.sfx.speel("bel_deur", g.jebbe.position, -10); weg_dag[n] = g.dag.dag; g.buurt._weg(q.x); ploeg.erase(n)
		return
	if q.moe < 0.0: q.moe = 0.0
	q.moe += dt
	if q.moe > 30.0 and tekst_t <= 0.0:      # af en toe levert het iets op, en ze zeggen er wat van
		q.moe = 0.0; verdiend += 2.0; if randf() < .5: zeg(n, "mop%d" % (randi() % 2)); return
		tekst_t = 6.0; spel.figuren.euro(2.0, "%s %s." % [WIE[n][0].get_slice(",", 0), WERK[q.werk][1]])
func _stuur(x, dt: float) -> void:
	var n := ""; for k in ploeg: if ploeg[k].x == x: n = k
	var s = x.deel.get("schort"); if s != null and is_instance_valid(s): var m = x.mens; s.transform = Transform3D(m.B[1].orthonormalized() * Basis.from_scale(Vector3.ONE * m.maat), m.loc[1] * m.maat)
	if n == "": spel.straat.sta(x, dt, x.dir); return
	var q: Dictionary = ploeg[n]; var film: bool = spel.film.bezig; var nar: Vector2 = Vector2(0, 1) if film else (_jp() - x.p if x.af < 5.0 else Vector2(0, 1))
	if x.af < 5.0 and q.werk == "" and not film: x.deel["let_op"] = g.jebbe.position + Vector3(0, 1.6, 0)
	else: x.deel.erase("let_op")
	if q.werk == "" or film: spel.straat.sta(x, dt, nar); return
	if spel.keuzes.size() and _dichtste() == n: spel.straat.sta(x, dt, _jp() - x.p); return
	var doel: Vector2 = _w(Vector2(18.6, 15.2)) if q.werk == "huis" else _w(PUNT[q.werk][q.i % PUNT[q.werk].size()])
	if x.p.distance_to(doel) > .45: Geb.weg(x); spel.figuren._loop_doel(x, doel, 1.5 if q.werk == "huis" else 1.15, dt); q["bij"] = 0.0; return
	q["bij"] = float(q.get("bij", 0.0)) + dt; Geb.zet(x, {"dweil": "veeg", "poets": "bak", "afwas": "bak", "friet": "app"}.get(q.werk, "")); spel.straat.sta(x, dt, KIJKT.get(q.werk, x.dir if q.werk == "dweil" else {0: Vector2(-1, 0), 1: Vector2(1, .2), 2: Vector2(-1, -.2)}[q.i % 3]))
	if q.werk in ["dweil", "poets"] and q.bij > 7.0: q.i += 1; q.bij = 0.0
