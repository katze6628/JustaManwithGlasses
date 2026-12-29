extends Node
## Vragen wat er gebeurd is. Wie met gips of een verband rondloopt, heeft een verhaal. Soms weet hij niet dat jij het was. Soms wel.
const Stem := preload("res://scripts/nl_stem.gd"); const T := preload("res://scripts/nl_stemtekst.gd")
var g; var spel; var w = null; var n := ""; var t := 0.0; var rij: Array = []; var klaar_ := Callable()      # rij: [sleutel, tekst] die nog gezegd moeten worden
func start(m, s) -> void: g = m; spel = s
func _jp() -> Vector2: return Vector2(g.jebbe.position.x, g.jebbe.position.z)
func gewonde():
	## degene met gips die het dichtst bij je staat
	var b = null; var a := 2.1; var ri := Vector2(-sin(g.cy), -cos(g.cy))
	for q in g.buurt.lopers:
		if not q.n.visible or not q.deel.get("hsw", []) or q.deel.has("stuurt") or q.deel.has("film") or q.deel.has("naaste") or not spel.herstel.gewond(q.mens.naam): continue
		var d: Vector2 = q.p - _jp(); var af := d.length(); if af < a and (af < .7 or ri.dot(d / af) > .2): a = af; b = q
	return b
func wat() -> Array:
	if w != null or spel.keuzes.size() or not g.jebbe.kan_iets() or spel.geweld.mes_uit or g.verkeer.rijdt: return []
	var q = gewonde(); if q == null: return []
	var l: Dictionary = spel.herstel.l[q.mens.naam]; if l.get("verteld", -99.0) > spel.praatjes.nu() - 20.0: return []
	return ["vh_vraag", "E   vragen wat er gebeurd is"]
func doe(_k: String) -> void:
	w = gewonde(); if w == null: return
	n = w.mens.naam; g.net.mensen.neem(w); w.deel["praat"] = true; w.deel["stuurt"] = _staat; w.v = 0.0
	var l: Dictionary = spel.herstel.l[n]; var q: String = spel.herstel.erg(n); l["verteld"] = spel.praatjes.nu(); spel.schuld.vuil = 1.0; var ik: bool = l.get("d", "") == g.karakter
	if ik and (l.get("zag", false) or spel.praatjes.ergst(n, g.karakter) != 0 and spel.praatjes.weet[n].values().any(func(v): return v.d == g.karakter and v.get("zeker", false))):
		w.deel["schrik"] = 1.0; w.deel["bang"] = 1.0; rij = [["echt_%s_jij" % n, "Jij was het. Ik heb het gezien."], ["vg_%s_%s" % [n, q], T.GEVOLG[q]], ["he_%s_%s" % [n, q], Stem.HERSTEL["%s_%s" % [n, q]]]]; klaar_ = _herkend
	else:
		var c: String = l.get("c", "slaan"); var i: int = Stem_i(n)
		rij = [["vh_fijn_" + n, T.LOSZIN["vh_fijn"][i]], ["vh_%s_%s_%s" % [n, q, c], T.VERHAAL["%s_%s" % [q, c]]], ["vg_%s_%s" % [n, q], T.GEVOLG[q]], ["vh_na_" + n, T.LOSZIN["vh_na"][i]]]; klaar_ = _verteld.bind(ik)
	t = .35
static func Stem_i(k: String) -> int: return ["henk", "truus", "anja", "sanne", "naomi", "mei", "mehmet", "daan"].find(k) % 2
func _staat(x, dt: float) -> void:
	## blijft staan en kijkt je aan
	x.klok += dt; x.v = move_toward(x.v, 0.0, dt * 3.0); var d: Vector2 = _jp() - x.p; if d.length() > .1: x.dir = x.dir.slerp(d.normalized(), 1.0 - exp(-dt * 4.0)).normalized()
	x.kijk = lerpf(x.kijk, 0.0, 1.0 - exp(-dt * 4.0)); x.deel["schrik"] = move_toward(x.deel.get("schrik", 0.0), .35 if x.deel.has("bang") else 0.0, dt * .6); g.buurt._houding(x, dt); x.n.position = Vector3(x.p.x, x.h, x.p.y); x.n.rotation = Vector3(0, atan2(-x.dir.x, -x.dir.y), 0)
func na(dt: float) -> void:
	if w == null: return
	if not is_instance_valid(w.n) or not w in g.buurt.lopers or w.deel.get("stuurt") != Callable(self, "_staat"): _los(false); return      # iemand gaf hem een klap, of hij is weg
	if w.p.distance_to(_jp()) > 6.0: _los(true); return
	if spel.schuld.grijs < .3: spel.schuld.grijs = .3
	t -= dt; if t > 0.0: return
	if rij.is_empty():
		if klaar_.is_valid(): var k := klaar_; klaar_ = Callable(); k.call(); t = 30.0
		else: _los(true)
		return
	var q: Array = rij.pop_front(); var s = Stem.st(q[0]); var L: float = s.get_length() if s else 1.5 + q[1].length() * .055
	Stem.speel(q[0], w.n, 1.55, 2.0, 1.0); g.rijder.zeg("%s: \"%s\"" % [n.capitalize(), _breek(q[1])], L + 1.0); t = L + .45
static func _breek(s: String) -> String:
	## lange verhalen over een paar regels
	var u := ""; var k := 0
	for x in s.split(" "):
		if k + x.length() > 74: u += "\n"; k = 0
		elif u != "": u += " "; k += 1
		u += x; k += x.length()
	return u
func _herkend() -> void:
	spel._kies([["Het spijt me.", _spijt], ["Je vergist je.", _ontken], ["Niets zeggen", _weg_]], "", 25.0, _weg_)
func _verteld(ik: bool) -> void:
	var l := [["Sterkte.", _weg_], ["Niets zeggen", _weg_]]
	if ik: l.insert(1, ["Dat was ik.", _beken])
	spel._kies(l, "", 25.0, _weg_)
func _spijt() -> void:
	spel.schuld.grijs = 1.0; spel.praatjes.verteld[n + "sorry"] = g.dag.dag; g.rijder.zeg("%s kijkt naar je handen. Niet naar jou." % n.capitalize(), 5.0); _los(true)
func _ontken() -> void:
	g.rijder.zeg("\"Nee,\" zegt %s. \"Ik vergis me niet.\"" % n.capitalize(), 5.0); w.deel["schrik"] = 1.0; _los(true, true)
func _beken() -> void:
	## hij wist het niet. Nu wel
	var l: Dictionary = spel.herstel.l.get(n, {}); l["zag"] = true; for id in spel.praatjes.feiten: var f: Dictionary = spel.praatjes.feiten[id]; if f.get("w", "") == n and f.d == g.karakter and spel.praatjes.weet.has(n): spel.praatjes.weet[n][id] = {"s": f.s, "d": f.d, "van": "", "t": f.t, "zeker": true}
	spel.schuld.grijs = 1.0; spel.schuld.stil = maxf(spel.schuld.stil, 6.0); g.rijder.zeg("Het duurt even. Dan doet %s een stap achteruit." % n.capitalize(), 6.0); w.deel["schrik"] = 1.0; _los(true, true)
func _weg_() -> void: _los(true)
func _los(netjes: bool, vlucht := false) -> void:
	var x = w; w = null; rij = []; klaar_ = Callable()
	if x == null or not is_instance_valid(x.n) or not x in g.buurt.lopers: return
	x.deel.erase("praat"); x.deel.erase("bang")
	if netjes and x.deel.get("stuurt") == Callable(self, "_staat"): x.deel.erase("stuurt"); x.stil = 0.0
	if vlucht: spel.scheet._vlucht(x, _jp(), 1)
