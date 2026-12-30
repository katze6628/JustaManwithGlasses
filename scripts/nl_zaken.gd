extends Node
## Vijf zaken waar je naar binnen kunt: De Klachtenfabriek, Woedekamer Lucht Op, Opslag Vergeten & Zonen, Kippenboksschool De Harde Kam en Botsproefcentrum Dummy BV.
## Ze gebruiken de kamer van nl_binnen; hier staat wat erin staat en wat je er kunt doen.
const Bw := preload("res://scripts/nl_bouw.gd"); const Inb := preload("res://scripts/nl_inboedel.gd"); const Geb := preload("res://scripts/nl_gebaar.gd"); const Stem := preload("res://scripts/nl_stem.gd"); const T := preload("res://scripts/nl_figurentekst.gd")
const NAAM := {"klacht": "De Klachtenfabriek", "woede": "Woedekamer Lucht Op", "opslag": "Opslag Vergeten & Zonen", "kip": "Kippenboksschool De Harde Kam", "dummy": "Botsproefcentrum Dummy BV"}
const WIE := {"klacht": ["lotte", "Mevrouw van de fabriek", Color(.42, .40, .10)], "woede": ["kees", "De man van Lucht Op", Color(.30, .05, .05)], "opslag": ["henk", "Vergeten senior", Color(.20, .22, .26)], "kip": ["bram", "De coach", Color(.55, .16, .04)], "dummy": ["els", "Mevrouw Dummy", Color(.62, .60, .55)]}
var g; var spel; var B; var F; var nu := ""; var klachten: Array = []; var haan_dag := -1; var kapot_nog := 0; var teken_t := 0.0; var straks_t := 0.0; var straks := Callable()
func start(m, s) -> void: g = m; spel = s; B = s.binnen; F = s.figuren
func na(dt: float) -> void:
	teken_t -= dt
	if straks.is_valid(): straks_t -= dt; if straks_t <= 0.0: var f := straks; straks = Callable(); f.call()
	if g.jebbe.position.x > 3870.0 and teken_t <= 0.0:
		teken_t = .7
		for k in NAAM: if F.Plek.BORD.has(k) and not F.ding.has("gevel_" + k) and F.plek(k).distance_to(_jp()) < 95.0 and g.wereld.vakken.has(Vector2i(roundi(F.plek(k).x / 60.0), roundi(F.plek(k).y / 120.0))): F._gevel(k)
	if B.st != "in" and nu != "" and not B.bezig: nu = ""
func _jp() -> Vector2: return Vector2(g.jebbe.position.x, g.jebbe.position.z)
func wat() -> Array:
	if B.bezig or not spel.keuzes.is_empty() or not g.jebbe.kan_iets() or g.verkeer.rijdt or B.st != "" or not F.stad(): return []
	for k in NAAM: if F.Plek.P.has(k) and F.plek(k).distance_to(_jp()) < 1.9: return ["zk_" + k, "E   %s" % NAAM[k]]
	return []
func doe(a: String) -> void:
	var k := a.trim_prefix("zk_"); if not NAAM.has(k): return
	if g.dag.uur < 7.0 or g.dag.uur > 22.5: g.rijder.zeg("Gesloten. Er brandt wel licht.", 3.0); return
	var q: Array = F.Plek.BORD[k]; nu = k; B.deur = {"p": q[0], "n": Vector2(sin(q[1]), cos(q[1]))}; B.id = absi(hash(k)) % 1000000007; B.zaak = k; B._naar_binnen(true)
# ------------------------------------------------------------------ de ruimte
func bouw(k: String) -> void:
	## een zaal van 9,6 bij 8 met een balie. Wordt aangeroepen door nl_binnen
	var n: Node3D = B.n; var b = Bw.Bouw.new(); var W: float = B.W; var D: float = B.D; var H: float = B.H
	var kl: Color = {"klacht": Color(.60, .58, .44), "woede": Color(.30, .27, .27), "opslag": Color(.46, .48, .50), "kip": Color(.62, .50, .30), "dummy": Color(.66, .67, .68)}[k]; var m := Inb._m("zk_m_" + k, kl, .9); var vl := Inb._m("zk_v_" + k, kl * .55, .6); var pl := Inb._m("bi_plafond", Color(.72, .71, .68), .95); var hout := Inb._m("bi_hout", Color(.30, .19, .11), .55); var donker := Inb._m("bi_donker", Color(.03, .03, .035), .3)
	b.doos(vl, Vector3(W * .5, -.05, D * .5), Vector3(W + .3, .1, D + .3)); b.doos(pl, Vector3(W * .5, H + .06, D * .5), Vector3(W + .4, .12, D + .4))
	B._wand(b, Vector2(0, 0), Vector2(W, 0), [[5.2, .95]], m); B._wand(b, Vector2(0, D), Vector2(W, D), [], m); B._wand(b, Vector2(0, 0), Vector2(0, D), [], m); B._wand(b, Vector2(W, 0), Vector2(W, D), [], m); B._blok(Vector2(5.2, -.12), Vector2(.6, .06))
	b.doos(hout, Vector3(7.6, .52, 1.9), Vector3(2.2, 1.04, .55)); b.doos(donker, Vector3(7.6, 1.06, 1.9), Vector3(2.3, .05, .65)); B._blok(Vector2(7.6, 1.9), Vector2(1.12, .30), 1.1)
	match k:
		"klacht":
			for i in 5: b.doos("staal", Vector3(1.0 + i * 1.5, .75, 6.6), Vector3(1.3, .08, .8)); b.rond("staal", Vector3(.6 + i * 1.5, .1, 6.6), Vector3(.6 + i * 1.5, .7, 6.6), .06, .06, 8); b.doos("creme", Vector3(.9 + i * 1.5, .83, 6.5), Vector3(.3, .08, .22), Basis(Vector3.UP, i * .7)); b.doos("wit", Vector3(1.2 + i * 1.5, .80, 6.7), Vector3(.21, .02, .30), Basis(Vector3.UP, i * 1.3))
			B._blok(Vector2(4.0, 6.6), Vector2(3.7, .42), .9)
		"opslag":
			for i in 10: b.doos("zink", Vector3(.6 + i * .88, 1.1, 7.6), Vector3(.84, 2.15, .10)); b.doos("rood" if i == 6 else "blauw", Vector3(.6 + i * .88, 1.1, 7.53), Vector3(.76, 2.0, .04)); for j in 7: b.doos(donker, Vector3(.6 + i * .88, .3 + j * .27, 7.505), Vector3(.74, .012, .01))
			B._blok(Vector2(4.6, 7.6), Vector2(4.5, .12), 2.2)
		"kip":
			b.doos("zand", Vector3(2.6, .06, 5.0), Vector3(3.6, .12, 3.4)); for s in [-1.0, 1.0]: for q in [-1.0, 1.0]: b.rond("rood", Vector3(2.6 + s * 1.7, .1, 5.0 + q * 1.6), Vector3(2.6 + s * 1.7, 1.25, 5.0 + q * 1.6), .06, .06, 10)
			for h in [.55, .85, 1.15]: for s in [-1.0, 1.0]: b.rond("wit", Vector3(.9, h, 5.0 + s * 1.6), Vector3(4.3, h, 5.0 + s * 1.6), .018, .018, 6)
			for i in 9: _kip(b, Vector3(5.6 + (i % 5) * .75, .46 if i < 5 else .02, 7.1 - (i / 5) * .8), i)
			b.doos(hout, Vector3(7.2, .22, 7.1), Vector3(3.9, .42, .5)); B._blok(Vector2(7.2, 7.1), Vector2(1.95, .27), .5)
		"dummy":
			b.doos("beton", Vector3(.7, .9, 5.0), Vector3(.5, 1.8, 2.6)); for i in 5: b.doos("zwart" if i % 2 else "knol", Vector3(.96, .9, 3.95 + i * .52), Vector3(.02, 1.7, .5)); B._blok(Vector2(.7, 5.0), Vector2(.26, 1.32), 1.9)
			for z in [4.4, 5.6]: b.doos("staal", Vector3(4.0, .03, z), Vector3(6.0, .05, .08))
			for i in 3: b.rond("knol", Vector3(8.4, .0, 5.2 + i * .9), Vector3(8.4, .75, 5.2 + i * .9), .16, .13, 14); b.rond("knol", Vector3(8.4, .80, 5.2 + i * .9), Vector3(8.4, 1.06, 5.2 + i * .9), .10, .09, 14); b.doos("zwart", Vector3(8.29, .5, 5.2 + i * .9), Vector3(.02, .09, .09))
	var x := MeshInstance3D.new(); x.mesh = b.klaar(); n.add_child(x)
	for p in [Vector3(2.4, 2.45, 2.2), Vector3(7.2, 2.45, 2.2), Vector3(2.4, 2.45, 5.8), Vector3(7.2, 2.45, 5.8)]: Inb._lamp({"n": n}, p, 1.3, 7.0, Color(1.0, .93, .82))
	Inb._tekst({"n": n}, NAAM[k], Vector3(7.6, 2.05, .085), 0.0, 96, Color(.08, .07, .06)); var bord: String = {"klacht": "VANDAAG VERS\nBuren - Weer - Anderen", "woede": "REGELS\n1. Niet op mij", "opslag": "KWIJT IS OOK EEN PLEK", "kip": "DE KAM BLIJFT OP", "dummy": "0 dagen zonder ongeval\n(daar gaat het om)"}[k]; Inb._tekst({"n": n}, bord, Vector3(2.4, 1.75, .085), 0.0, 70, Color(.08, .07, .06))
	B._maak("naar buiten", "deur", Vector3(5.2, 0, .02), 0.0, Vector2(.4, .02), 0.0, func(d): d.doos("deur", Vector3(0, 1.03, 0), Vector3(.92, 2.06, .06)); d.doos("staal", Vector3(.33, 1.02, .06), Vector3(.12, .02, .02)), .9)
	B._maak("praten", "zk_balie", Vector3(7.6, 0, 2.2), 0.0, Vector2(.9, .1), 0.0, func(d): d.doos("creme", Vector3(-.5, 1.10, -.3), Vector3(.22, .03, .30)), 1.0)
	match k:
		"woede":
			var r := RandomNumberGenerator.new(); r.seed = g.dag.dag; kapot_nog = 0
			for i in 11:
				var p := Vector3(1.0 + (i % 4) * 1.35 + r.randf_range(-.15, .15), 0, 3.6 + (i / 4) * 1.45); var s := i % 4
				B._maak(["de printer", "de vaas", "het servies", "de stoel"][s], "zk_stuk", p, r.randf() * TAU, Vector2(.22, .22), .8, _breekbaar.bind(s, hout, donker), .8); kapot_nog += 1
		"opslag": for i in 10: B._maak("box %d" % (i + 1), "zk_box", Vector3(.6 + i * .88, 0, 7.48), 0.0, Vector2(.3, .05), 0.0, func(d): d.doos("staal", Vector3(.28, 1.05, -.03), Vector3(.05, .12, .04)), .62)
		"dummy": B._maak("de teststoel", "zk_stoel", Vector3(6.2, 0, 5.0), PI * .5, Vector2(.28, .30), .8, func(d): d.doos("zwart", Vector3(0, .34, 0), Vector3(.50, .16, .52)); d.doos("zwart", Vector3(0, .78, .25), Vector3(.48, .78, .14), Basis(Vector3.RIGHT, .15)); d.doos("staal", Vector3(0, .12, 0), Vector3(.40, .22, .60)); d.doos("knol", Vector3(.1, .72, .15), Vector3(.05, .70, .02), Basis(Vector3.BACK, .5)), 1.0)
func _breekbaar(d, s: int, hout: String, donker: String) -> void:
	d.doos(hout, Vector3(0, .3, 0), Vector3(.42, .60, .42))
	match s:
		0: d.doos("wit", Vector3(0, .74, 0), Vector3(.40, .26, .36)); d.doos(donker, Vector3(0, .78, .185), Vector3(.30, .05, .01)); d.doos("creme", Vector3(0, .90, -.10), Vector3(.22, .12, .02), Basis(Vector3.RIGHT, -.3))
		1: d.rond("blauw", Vector3(0, .60, 0), Vector3(0, .82, 0), .06, .11, 16); d.rond("blauw", Vector3(0, .82, 0), Vector3(0, 1.0, 0), .11, .05, 16)
		2: for j in 7: d.rond("wit", Vector3(0, .60 + j * .025, 0), Vector3(0, .615 + j * .025, 0), .12, .14, 18)
		3: d.doos(hout, Vector3(0, .85, 0), Vector3(.40, .04, .40)); d.doos(hout, Vector3(0, 1.10, .18), Vector3(.40, .46, .04)); for a in [-.17, .17]: for c in [-.17, .17]: d.doos(hout, Vector3(a, .72, c), Vector3(.04, .24, .04))
func _kip(b, p: Vector3, i: int) -> void:
	var a := -PI * .5 + sin(i * 2.7) * .6; var bs := Basis(Vector3.UP, a); var kl := "wit" if i % 3 else "hout"; b.rond(kl, p + bs * Vector3(0, .17, .10), p + bs * Vector3(0, .20, -.10), .07, .10, 10); b.rond(kl, p + bs * Vector3(0, .22, -.10), p + bs * Vector3(0, .36, -.15), .055, .04, 8); b.rond("rood", p + bs * Vector3(0, .38, -.14), p + bs * Vector3(0, .43, -.15), .035, .008, 6); b.doos("knol", p + bs * Vector3(0, .345, -.21), Vector3(.025, .02, .05), bs); for s in [-.035, .035]: b.doos("knol", p + bs * Vector3(s, .06, 0), Vector3(.012, .13, .012), bs); b.doos(kl, p + bs * Vector3(0, .27, .17), Vector3(.03, .14, .10), bs * Basis(Vector3.RIGHT, .5))
func bemand() -> void:
	## wie er achter de balie staat
	var q: Array = WIE[nu]; var w = g.buurt._maak_loper(q[0], hash(nu) & 0xffff, ""); g.buurt._weg_kleding(w, q[2], 0.0, Color(.08, .08, .10)); w.vast = true; w.p = Vector2(B.O.x - B.W * .5 + 7.6, B.O.z - B.D * .5 + 1.05); w.h = 0.0; w.dir = Vector2(0, 1); w.deel["heet"] = q[1]; w.deel["geen"] = true; w.deel["vak"] = B.TEGEL; w.deel["stuurt"] = _staat; g.buurt.lopers.append(w); g.buurt._houding(w, .016); w.n.position = Vector3(w.p.x, 0, w.p.y); B.bew = w; B.bew_st = "zaak"; _na(.9, func(): _zeg("hoi"))
func _staat(x, dt: float) -> void: x.deel["let_op"] = g.jebbe.position + Vector3(0, 1.6, 0); spel.straat.sta(x, dt, _jp() - x.p)
func _na(s: float, f: Callable) -> void: straks_t = s; straks = f
func _zeg(k: String, daarna := Callable()) -> void:
	if nu == "": return
	var w = B.bew; var s = Stem.st("fg_%s_%s" % [nu, k]); var L: float = s.get_length() if s else 2.2
	if w != null and is_instance_valid(w.n): Stem.speel("fg_%s_%s" % [nu, k], w.n, 1.7, 2.0); Geb.zet(w, "praat")
	g.rijder.zeg("%s: \"%s\"" % [WIE[nu][1], T.R[nu][k]], L + 1.0); _na(L + .3, _uitgepraat.bind(daarna))
func _uitgepraat(daarna: Callable) -> void:
	if B.bew != null and is_instance_valid(B.bew.n): Geb.zet(B.bew, "luister")
	if daarna.is_valid(): daarna.call()
func _betaal(b: float) -> bool:
	if F.geld < b: _zeg("geld"); return false
	F.geld -= b; return true
# ------------------------------------------------------------------ wat je er kunt doen
const KLACHT := ["De dinsdag duurt te lang.", "Mijn buurman ademt opzettelijk.", "De stoep is te plat.", "Het regent, maar niet bij iedereen.", "De lantaarn kijkt naar binnen.", "Er zit te weinig brood om het brood.", "De brug doet alsof hij mij niet kent.", "Iemand heeft mijn klacht al ingediend."]
const BOX := ["Een ladder. Er hangt een kaartje aan: 'van Henk'.", "Twaalf dozen. In elke doos zit een kleinere doos.", "Een complete woonkamer. Er staat nog warme koffie.", "Niets. Maar wel netjes.", "Een groene stationwagen. Hij past er niet in, en toch.", "Een meneer op een krukje. Hij zegt dat hij zo wordt opgehaald.", "Jouw jas. Je hebt hem nog aan.", "Een box met daarin box acht.", "Kerstspullen van 1987 tot en met volgend jaar.", "Een deur. Erachter zie je de balie."]
func ding(q: Dictionary) -> void:
	match q.k:
		"zk_balie": _balie()
		"zk_stuk":
			if not q.get("mag", false) and not huur: g.rijder.zeg("Je moet eerst betalen. Dat maakt je al een beetje bozer.", 3.0); return
			B._sloop(q); kapot_nog -= 1
			if kapot_nog <= 0: huur = false; _na(1.4, func(): _zeg("klaar", func(): spel._kies([["Ja", func(): _zeg("ja")], ["Nee", func(): _zeg("nee")], ["Ik ben nu boos op iets anders", func(): _zeg("anders")]], "", 20.0)))
		"zk_box":
			var i: int = int(q.naam.trim_prefix("box ")) - 1; g.sfx.speel("deur", g.jebbe.position, -4, .7)
			if i == 6:
				if B._al(q): g.rijder.zeg("Box zeven is leeg. De foto hangt er nog.", 4.0)
				else: F.euro(15.0, "Een doos met jouw naam. Er zit geld in, en een foto van deze box.")
				return
			g.rijder.zeg("Box %d. %s" % [i + 1, BOX[i]], 5.0)
		"zk_stoel": _dummy()
var huur := false
func _balie() -> void:
	if B.bew == null: g.rijder.zeg("Er staat niemand meer achter de balie.", 3.0); return
	match nu:
		"klacht":
			var l := [["Een klacht kopen (5 euro)", func(): if _betaal(5.0): var z: String = KLACHT[randi() % KLACHT.size()]; klachten.append(z); _zeg("koop", func(): g.rijder.zeg("Je hebt nu een klacht:\n\"%s\"" % z, 5.0))]]
			if klachten.size(): l.append(["Een klacht inleveren", func(): klachten.pop_back(); _zeg("terug", func(): F.euro(2.0))])
			else: l.append(["Een klacht inleveren", func(): _zeg("niks")])
			l.append(["Klagen over de klachten", func(): _zeg("over")]); l.append(["Laat maar", func(): pass]); spel._kies(l, "De Klachtenfabriek", 25.0)
		"woede": spel._kies([["Tien euro, en dan alles kapot", func(): if _betaal(10.0): huur = true; _zeg("ga")], ["Ik ben eigenlijk best rustig", func(): _zeg("nee")]], "Lucht Op", 25.0)
		"opslag": spel._kies([["Ja, dat weet ik nog", func(): _zeg("ja")], ["Nee", func(): _zeg("nee", func(): _zeg("box"))], ["Waar zijn uw zonen?", func(): _zeg("zoon")]], "Vergeten & Zonen", 25.0)
		"kip": spel._kies([["Een les, 10 euro", func(): if _betaal(10.0): _zeg("les", _les)], ["Ik kom alleen kijken", func(): g.rijder.zeg("De kippen kijken terug.", 3.0)]], "De Harde Kam", 25.0)
		"dummy": spel._kies([["Hoe werkt het?", func(): _zeg("uitleg")], ["Ik doe het niet", func(): _zeg("nee")]], "Dummy BV", 25.0)
func _les() -> void:
	B._pin_start(func(goed: bool):
		if goed: haan_dag = g.dag.dag; spel.geluid_op("vogel_krijs", g.jebbe.position + Vector3(0, 1.5, 0), 4.0, .8); _zeg("goed", func(): g.rijder.zeg("Je slaat vandaag als een kip. Je hoort het vanzelf.", 4.0))
		else: _zeg("fout"))
func slag(p: Vector3) -> void:
	## na een les klinkt elke klap die dag een beetje anders
	if haan_dag == g.dag.dag: spel.geluid_op("vogel_krijs", p, 5.0, randf_range(.7, .95))
func _dummy() -> void:
	spel._kies([["Gaan zitten (je krijgt 30 euro)", func(): _zeg("ga", func():
		B._doek(1.0, func():
			g.sfx.speel("crash", g.jebbe.position, 4); g.rijder.schud = 1.0; F.geld += 30.0; g.dag.uur = fposmod(g.dag.uur + 1.0, 24.0); var p: Vector3 = B.n.position + Vector3(2.2, 0, 5.0); g.jebbe.plaats(p, 0); g.vorig_p = Vector3.INF; _na(1.2, func(): _zeg("klaar", func(): g.rijder.zeg("Je hebt 30 euro. Je weet niet meer waarvoor.\nJe hebt nu %s." % F._bedrag(F.geld), 5.0)))))], ["Toch maar niet", func(): _zeg("nee")]], "De stoel staat op rails. Aan het eind van de rails staat een muur.", 25.0)
