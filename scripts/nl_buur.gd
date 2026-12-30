extends Node
## Een praatje met wie dan ook op straat. Wat ze zeggen klopt met wat ze echt aan het doen zijn, en met wat ze van je weten.
const Stem := preload("res://scripts/nl_stem.gd"); const T := preload("res://scripts/nl_stemtekst.gd"); const Geb := preload("res://scripts/nl_gebaar.gd")
var g; var spel; var w = null; var n := ""; var t := 0.0; var straks := Callable(); var gehad := {}; var mening := {}      # naam -> hoe hij over je denkt, van -1 tot 1
func start(m, s) -> void: g = m; spel = s
func _jp() -> Vector2: return Vector2(g.jebbe.position.x, g.jebbe.position.z)
func dichtbij():
	var b = null; var a := 2.0; var ri := Vector2(-sin(g.cy), -cos(g.cy))
	for q in g.buurt.lopers:
		if q.af > 4.0 or not spel.straat.vrij(q) or q.deel.get("hsw", []).size() or g.spel.straat.klok < q.deel.get("jij_na", 0.0): continue
		var d: Vector2 = q.p - _jp(); var af := d.length(); if af < a and (af < .6 or ri.dot(d / af) > .35): a = af; b = q
	return b
func wat() -> Array:
	if w != null or spel.keuzes.size() or not g.jebbe.kan_iets() or spel.geweld.mes_uit or g.verkeer.rijdt or spel.verhaal.w != null: return []
	if dichtbij() == null or not g.rijder._dichtste().is_empty() or g.roof.aan_deur() != null: return []
	return ["bu_aai", "E   de hond aaien"] if _hond(dichtbij()) else ["bu_praat", "E   praatje maken"]
func _hond(q) -> bool: return q != null and q.hond != null and q.hond.p.distance_to(_jp()) < 1.15 and q.hond.p.distance_to(_jp()) < q.p.distance_to(_jp()) and Vector2(-sin(g.cy), -cos(g.cy)).dot((q.hond.p - _jp()).normalized()) > .3
func _aai() -> void:
	## aaien telt: de hond onthoudt het niet, zijn baas wel
	if w == null: return
	w.hond.aai_bij = _jp(); if g.jebbe.kan_iets(): g.jebbe.draai(Vector3(w.hond.p.x - _jp().x, 0, w.hond.p.y - _jp().y), 1.0); g.jebbe._start("oprapen")
	var k := "ho_%d" % (randi() % 4); mening[n] = minf(1.0, mening.get(n, 0.0) + .25); _zeg("%s_%s" % [k, n], T.HOND[k], func(): if w: w.hond.aai_bij = Vector2.INF; _menu()); t += 1.2
func doe(_k: String) -> void:
	w = dichtbij(); if w == null: return
	n = w.mens.naam; g.net.mensen.neem(w); w.v = minf(w.v, .8); w.deel["stuurt"] = _staat; w.deel["voor_t"] = -20.0; gehad = {}
	if w.deel.get("geb", "") in ["bel", "app"]: w.v0 /= .8; Geb.weg(w)
	if spel.praatjes.bang(n) or mening.get(n, 0.0) < -.7:      # die moet niets van je hebben
		w.deel["schrik"] = .7; _zeg("echt_%s_jij" % n if spel.praatjes.bang(n) else "bu_boos1_" + n, "Jij was het. Ik heb het gezien." if spel.praatjes.bang(n) else T.BUUR["bu_boos1"], _weg.bind(true)); return
	if _k == "bu_aai": gehad["aai"] = true; t = .25; straks = _aai; return
	Geb.zet(w, "zwaai"); t = .9; straks = _menu
func _staat(x, dt: float) -> void: x.deel["let_op"] = g.jebbe.position + Vector3(0, 1.62, 0); spel.straat.sta(x, dt, _jp() - x.p)
func na(dt: float) -> void:
	if w == null: return
	if not is_instance_valid(w.n) or not w in g.buurt.lopers or w.deel.get("stuurt") != Callable(self, "_staat"): w = null; _dicht(); return
	if w.p.distance_to(_jp()) > 4.5: _dicht(); _weg(false); return
	t -= dt
	if t <= 0.0 and straks.is_valid(): var k := straks; straks = Callable(); k.call()
func _dicht() -> void: if gehad.has("open"): spel._kies([]); gehad.erase("open")
func _zeg(k: String, tekst: String, daarna: Callable) -> void:
	var s = Stem.st(k); var L: float = s.get_length() if s else 2.0; Stem.speel(k, w.n, 1.6, 1.0); g.rijder.zeg("%s: \"%s\"" % [n.capitalize(), spel.verhaal._breek(tekst)], L + .8); Geb.zet(w, "praat"); t = L + .25; straks = daarna
func _menu() -> void:
	if w == null: return
	Geb.zet(w, "luister"); var l := []
	for q in [["hoe", "Hoe gaat het?", _hoe], ["heen", "Waar gaat u heen?", _heen], ["weer", "Weertje, hè?", _weer], ["nieuws", "Nog iets gebeurd?", _nieuws], ["lief", "Een compliment geven", _lief], ["boos", "Iets lelijks zeggen", _boos]] + ([["luier", "Een luier aanbieden (je hebt er %d)" % spel.binnen.luiers, _luier]] if spel.binnen and spel.binnen.luiers > 0 else []): if not gehad.has(q[0]): l.append([q[1], func(): gehad.erase("open"); gehad[q[0]] = true; q[2].call()])
	if w.hond and not gehad.has("aai"): l.append(["De hond aaien", func(): gehad.erase("open"); gehad["aai"] = true; _aai()])
	l.append(["Doei", _dag]); gehad["open"] = true; spel._kies(l, "", 25.0, func(): gehad.erase("open"); _dag())
func _hoe() -> void: if w: _zeg("bu_hoe_" + n, T.HOE.get(n, "Goed hoor."), _menu); mening[n] = minf(1.0, mening.get(n, 0.0) + .15)
func waarheen() -> String:
	## het echte antwoord, uit zijn eigen dag
	if w.deel.get("thuis", false): return "huis"
	if not w.deel.has("leven"): return "voor" if w.vast else ("hond" if w.soort == "hond" else "anders")
	var s: Dictionary = spel.leven.nu(w.deel.leven); if s.waar == "voor": return "voor"
	var d: String = str(s.get("doel", "")).get_slice(":", 0); if s.get("terug", false): return "winkelterug" if d == "winkel" else "huis"
	return d if T.HEEN.has(d) else "anders"
func _heen() -> void: if w: var k := waarheen(); _zeg("bu_%s_%s" % [k, n], T.HEEN[k], _menu)
func _weer() -> void: if w: var k := "bu_nat" if g.nat > .25 else "bu_droog"; _zeg("%s_%s" % [k, n], T.BUUR[k], _menu)
func _lief() -> void:
	if w == null: return
	var k := "bu_lief%d" % (randi() % 3); mening[n] = minf(1.0, mening.get(n, 0.0) + .4); w.mens.schrikt = 0.0; _zeg("%s_%s" % [k, n], T.BUUR[k], _menu)
const LELIJK := ["Jij ziet eruit als een gebruiksaanwijzing.", "Jij bent het soort mens dat klapt als de koelkast aangaat.", "Jouw schaduw loopt ook liever alleen.", "Jij hebt de uitstraling van een lauwe kroket.", "Jij zwaait terug naar automatische deuren.", "Als jij een kamer binnenkomt, gaat de verwarming uit.", "Jij bent een parkeerschijf met schoenen.", "Jij bewaart vast elastiekjes. Op kleur.", "Jouw mening past op een bonnetje. Met de btw erbij.", "Jij hebt een gezicht als een maandag in november.", "Jij staat in de rij voor dingen waar geen rij is.", "Bij jou thuis ruikt het naar batterijen.", "Jij bent de reden dat er een handleiding bij een lepel zit.", "Jij praat als een navigatie zonder satelliet.", "Zelfs je kapper kijkt weg.", "Jij hebt de diepgang van een stoeptegel."]
const FG := preload("res://scripts/nl_figurentekst.gd")
func _stemm() -> String: return "boos" if n in ["henk", "mehmet", "daan", "kees", "winston", "bram", "juan", "jebbe", "rinus"] else "boosv"
func _fg(k: String, daarna: Callable) -> void: _zeg("fg_%s_%s" % [_stemm(), k], FG.R[_stemm()][k], daarna)
func _aard() -> String:
	## hoe iemand tegen lelijke woorden kan: dat hoort bij hem en verandert niet
	return ["klap", "huil", "gelijk", "terug", "huil", "terug"][absi(hash(n + "aard")) % 6]
const VERSIES := {
	"plas": ["Iemand heeft tegen een plant geplast.", "Drie man hebben een tuin onder water gezet.", "De halve wijk stond blank. De brandweer kwam met een boot."],
	"fiets": ["Er is een fiets weg.", "Er zijn elf fietsen weg. Allemaal damesfietsen.", "Er is een fietsenwinkel weg. Met de eigenaar er nog in."],
	"auto": ["Er is een auto gestolen.", "Er is een auto gestolen met een caravan erachter. En een gezin dat het wel best vond.", "Er is een parkeerplaats gestolen. De auto's staan er nog."],
	"slaan": ["Er heeft iemand een klap gehad.", "Zes man tegen één. En die ene won.", "Een complete fanfare. De tuba is nog kwijt."],
	"steek": ["Er is iemand gestoken.", "Door een zwaardvis, hoorde ik.", "Een zwaardvis met een hekel aan de gemeente. Hij is nog vrij."],
	"aanrijden": ["Er is iemand aangereden.", "Door een vrachtwagen. De halve straat ging mee.", "Het waren twee vrachtwagens. In de ene zat niemand, in de andere ook niet."],
	"dood": ["Er is iemand overleden.", "Er is iemand overleden. Ze zeggen een vrachtwagen.", "Het was die vrachtwagen. Hij komt elk jaar terug."],
	"koos": ["Opa Koos heeft verloren van iemand met sokken.", "Opa Koos heeft verloren van een heel sokkenleger.", "Opa Koos heeft verloren van zijn eigen klok."],
}
func _nieuws() -> void:
	## wat jij deed komt bij je terug, elke dag een beetje anders
	if w == null: return
	var l: Array = spel.stil.boek.filter(func(q): return VERSIES.has(q[1])) if spel.stil else []
	if l.is_empty(): _zeg("zo_niks_" + n, "Hier gebeurt nooit iets. Daar wordt over gesproken.", _menu); return
	var q: Array = l[absi(hash([n, g.dag.dag])) % l.size()]; var v: String = VERSIES[q[1]][clampi(g.dag.dag - int(q[0]) + absi(hash(n)) % 2, 0, 2)]
	_zeg("zo_heb_" + n, "Heb je het gehoord? " + v, func():
		if w == null: return
		gehad["open"] = true; spel._kies([["Dat was ik", func(): gehad.erase("open"); _zeg("zo_nee_" + n, "Jij? Nee joh. Ik heb het van iemand die erbij was.", _menu)], ["Knikken", func(): gehad.erase("open"); mening[n] = minf(1.0, mening.get(n, 0.0) + .1); _zeg("zo_ja_" + n, "Precies. Dat zeg ik ook tegen iedereen.", _menu)]], "", 20.0, func(): gehad.erase("open"); _menu()))
func _luier() -> void:
	if w == null: return
	spel.binnen.luiers -= 1; spel.binnen._bewaar(); var k: String = ["dank", "maat"][randi() % 2]; mening[n] = minf(1.0, mening.get(n, 0.0) + .1); _zeg("lu_%s_%s" % [k, n], {"dank": "Dank je. Voor later.", "maat": "Heb je hem ook in het blauw?"}[k], _menu)
func _boos() -> void:
	if w == null: return
	var l := []; var i := randi() % LELIJK.size()
	for j in 3: var z: String = LELIJK[(i + j * 5) % LELIJK.size()]; l.append([z, func(): gehad.erase("open"); _gezegd(z)])
	l.append(["Toch maar niet", func(): gehad.erase("open"); _menu()]); gehad["open"] = true; spel._kies(l, "Wat zeg je?", 25.0, func(): gehad.erase("open"); _menu())
func _gezegd(z: String) -> void:
	if w == null: return
	g.rijder.zeg("Jij: \"%s\"" % z, 2.6); mening[n] = maxf(-1.0, mening.get(n, 0.0) - .5); w.deel["schrik"] = .5; gehad["boos_n"] = gehad.get("boos_n", 0) + 1; t = 2.2; straks = _reactie
func _reactie() -> void:
	if w == null: return
	var a := _aard(); if a in ["terug", "gelijk"] and gehad.boos_n > 1: a = "klap" if a == "terug" and randf() < .6 else "huil"
	match a:
		"klap": Geb.zet(w, "nee"); _fg("klap", _klap if randf() < .7 or gehad.boos_n > 1 else _na_boos)
		"huil": _fg("huil", _na_boos)
		"gelijk": _fg("gelijk", _na_boos)
		_: var k := "bu_boos%d" % (randi() % 3); Geb.zet(w, "nee"); _zeg("%s_%s" % [k, n], T.BUUR[k], _na_boos)
func _na_boos() -> void:
	if w == null: return
	Geb.zet(w, "luister"); gehad["open"] = true
	spel._kies([["Sorry. Dat was niet aardig", func(): gehad.erase("open"); _sorry()], ["Er nog een schepje bovenop doen", func(): gehad.erase("open"); _boos()], ["Weglopen", func(): gehad.erase("open"); _weg(_aard() == "huil")]], "", 20.0, func(): gehad.erase("open"); _weg(_aard() == "huil"))
func _sorry() -> void:
	if w == null: return
	if _aard() == "klap" and randf() < .45: _fg("nietgoed", _klap)
	elif _aard() == "terug" and randf() < .35: _fg("nietgoed", _weg.bind(false))
	else: spel.stil.schrijf("sorry"); mening[n] = minf(1.0, mening.get(n, 0.0) + .45); _fg("goed", _menu)
func _klap() -> void:
	## hij pikt het niet. Een duw, en dan is het aan jou
	if w == null: return
	var x = w; w = null; if x.hond: x.hond.aai_bij = Vector2.INF
	Geb.weg(x); x.deel.erase("let_op"); var d: Dictionary = spel.geweld._deel(x); d["moed"] = 1.0; d.st = "vecht"; d.t = .5; x.deel["stuurt"] = spel.geweld._stuur; spel.geweld.strijd = 6.0
func _dag() -> void: if w: _zeg("bu_dag_" + n, T.BUUR["bu_dag"], _weg.bind(false)); Geb.zet(w, "zwaai")
func _weg(vlucht: bool) -> void:
	var x = w; w = null; straks = Callable(); if x and x.hond: x.hond.aai_bij = Vector2.INF
	if x == null or not is_instance_valid(x.n) or not x in g.buurt.lopers: return
	Geb.weg(x); x.deel.erase("let_op"); x.deel["jij_na"] = spel.straat.klok + 12.0; x.stil = 0.0
	if x.deel.get("stuurt") == Callable(self, "_staat"): x.deel.erase("stuurt")
	if vlucht: spel.scheet._vlucht(x, _jp(), 1)
func toeter(p: Vector2, ri: Vector2) -> void:
	## je claxonneert: wie voor je auto loopt schrikt zich een ongeluk
	for x in g.buurt.lopers:
		var d: Vector2 = x.p - p; if d.length() > 14.0 or not spel.straat.vrij(x): continue
		x.deel["schrik"] = .8 if d.length() < 8.0 else .4; x.deel["let_op"] = Vector3(p.x, 1.3, p.y); get_tree().create_timer(2.5).timeout.connect(func(): if x in g.buurt.lopers: x.deel.erase("let_op"))
		if d.length() < 8.0 and d.normalized().dot(ri) > .5 and spel.straat.klok > x.deel.get("toet_na", 0.0): x.deel["toet_na"] = spel.straat.klok + 8.0; Stem.speel("bu_toet_" + x.mens.naam, x.n, 1.6, 2.0); Geb.zet(x, "nee"); get_tree().create_timer(1.6).timeout.connect(func(): if x in g.buurt.lopers: Geb.weg(x))
