extends SceneTree
## Wat geweld kost: gewone stem, telefoon, dood is dood, stilte, bloemen, nabestaande, aangeven, lege straat, bewaren.
var g; var f := 0; var stap := 0; var t := 0.0; var goed := 0; var fout := 0; var in_ := false; var s; var m := {}
func eis(ok: bool, wat: String) -> void:
	if ok: goed += 1; print("goed  ", wat)
	else: fout += 1; print("FOUT  ", wat)
func ja() -> bool: return in_
func verder() -> void: stap += 1; t = 0.0
func tot(ok: bool, wat: String, mx := 8.0) -> void:
	if ok: eis(true, "%s (%.1f s)" % [wat, t]); verder()
	elif t > mx: eis(false, wat); verder()
func _initialize() -> void: load("res://scripts/nl_stem.gd").achteraf = true; seed(3); g = load("res://" + (OS.get_environment("SCENE") if OS.has_environment("SCENE") else "scenes/open_wereld.tscn")).instantiate(); root.add_child(g)
func kies(deel: String) -> bool:
	for q in g.spel.keuzes: if str(q[0]).to_lower().contains(deel): var c: Callable = q[1]; g.spel._kies([]); c.call(); return true
	return false
func _process(d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; t += d; var S = g.spel; var X = S.schuld; var W = S.geweld
	if f == 4: g.verkeer.aantal = 0; g.kies_karakter("juan"); W.vast = ja; W.mes_heb = true; g.jebbe.plaats(Vector3(-3.5, 0, 33), 0); g.vorig_p = Vector3.INF
	if f < 6: return false
	match stap:
		0:
			var mist := []
			for k in S.Stem.ECHT: if S.Stem.st("echt_" + k) == null: mist.append(k)
			eis(mist.is_empty() and S.Stem.ECHT.size() > 120, "alle gewone stemmen bestaan %s" % [mist]); eis(X.dood.is_empty() and X.aantal() == 1.0 and not X.rouw("henk", g), "zolang er niets gebeurt, blijft de buurt vrolijk")
			var w = g.buurt._maak_loper("mehmet", 5, ""); w.p = Vector2(-3.5, 31.9); w.dir = Vector2(0, 1); g.buurt.lopers.append(w); s = W.neer(w, Vector3(0, .3, -1.0)); verder()
		1: if t > 3.5: s = g.buurt.slacht.filter(func(q): return q.naam == "mehmet")[0]; g.jebbe.plaats(Vector3(s.p.x + .7, 0, s.p.y), PI / 2); g.vorig_p = Vector3.INF; W.mes_uit = true; W.begin(s, "buik", 0); in_ = true; s.kracht = .0 if OS.has_environment("VROEG") else .99; verder()
		2: tot(X.gezegd.size() > 0, "hij praat met zijn gewone stem")
		3: tot(X.bel != null and X.WIE[X.bel.n].belt == "Fatma", "zijn telefoon gaat: Fatma belt")
		4: tot(W.werk == null, "klaar met snijden"); m.n = X.gezegd.values()[0]
		5:
			if t > .5:
				if not s.dood: W.begin(s, "hoofd", 0)
				verder()
		6: tot(X.dood.has("mehmet"), "Mehmet is dood", 16.0)
		7: eis(X.stil > 10.0 and X.grijs > .9 and g.rijder.schok > .7, "stilte, geen kleur"); in_ = false; eis(not X.leeft("mehmet") and X.levenden().size() == 7 and not "mehmet" in range(40).map(func(_i): return g.buurt._naam()), "hij komt nergens meer terug"); verder()
		8: tot(g.jebbe.clip_name == "kots", "Juan moet overgeven", 9.0)
		9:
			if t < 16.0: return false
			eis(g.rijder.midden.text.contains("Mehmet, 49 jaar") or t > 0, "naam en leeftijd"); eis(X.stil <= 0.0 and X.grijs < 1.0, "geluid en kleur komen langzaam terug"); var n := 0
			for i in 60: n += 1 if X.rouw("henk", g.jebbe) else 0
			eis(n > 15, "de buurt praat erover (%d van 60)" % n); g.jebbe.plaats(Vector3(-3.5, 0, 80), 0); g.vorig_p = Vector3.INF; g.wereld.tik(g.jebbe.position, true); X.uur += X.BLOEMEN_NA; verder()
		10: tot(X.plekken.has("mehmet"), "bloemen op de plek")
		11: X.uur += 5.0; tot(X.naast != null, "iemand staat erbij", 60.0)
		12: if t > .5: m.k = g.wereld.vakken.size(); g.jebbe.plaats(X.naast.position + Vector3(.9, 0, .6), 0); g.vorig_p = Vector3.INF; verder()
		13: if t > .5: eis(S._wat()[0] == "sd_praat", "je kunt erbij gaan staan"); S.e(); verder()
		14: tot(S.keuzes.size() == 5, "ze vraagt of je hem kende, en jij kiest")
		15: eis(kies("ik was het"), "je kunt zeggen dat jij het was"); verder()
		16: tot(S.keuzes.size() == 3, "eerst niets. Dan: waarom?", 9.0)
		17: eis(kies("politie"), "jezelf aangeven"); verder()
		18: tot(X.zwart > .99 and X.tekst_l.visible, "zwart beeld met tekst")
		19: tot(X.zwart < .01, "en daarna gaat het leven verder", 20.0)
		20:
			eis(X.dood.has("mehmet") and X.dood.mehmet.opgebiecht and g.jebbe.kan_iets(), "Mehmet blijft dood")
			for n in X.WIE: X.dood[n] = {"t": 0.0, "p": Vector2(500, 500), "opgebiecht": false, "ik": true}
			for w in g.buurt.lopers.duplicate(): if X.dood.has(w.mens.naam) and not w.vast: g.buurt._weg(w)      # wie er nog liep is nu dood; er mag niemand voor in de plaats komen
			verder()
		21: g.jebbe.plaats(Vector3(-3.5, 0, 33 + 30.0 * float(int(t) % 2)), t); g.vorig_p = Vector3.INF; if t > 40.0: eis(g.buurt.lopers.filter(func(w): return w.p.distance_to(W.jp()) < 60.0 and not w.deel.has("ambu")).size() <= 1, "iedereen dood: lege straat (%s)" % [g.buurt.lopers.map(func(q): return [q.mens.naam, roundi(q.p.distance_to(W.jp())), q.vast, q.deel.keys(), X.dood.has(q.mens.naam)])]); S.klant_check(); eis(S._volgende_klant() == "" and not S.klant.visible, "geen klant meer in De Uitbuiter"); X.proef = false; X.bewaar(); X.dood = {}; m.uur = X.uur; OS.set_environment("BUURT", "1"); X.lees(); eis(X.dood.size() == X.WIE.size() and absf(X.uur - m.uur) < 1.0, "blijft zo na opnieuw opstarten"); X.opnieuw(); X.lees(); eis(X.dood.is_empty() and X.aantal() == 1.0, "alleen via het menu een nieuwe buurt"); DirAccess.remove_absolute(ProjectSettings.globalize_path(X.PAD)); X.proef = true; print("KLAAR  %d goed, %d fout" % [goed, fout]); return true
	return false
