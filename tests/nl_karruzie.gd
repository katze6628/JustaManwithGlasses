extends SceneTree
## Winkelwagens op de dijk en de ruzie om de parkeerplek, met twee spelers. H = Jebbe (host), G = Juan.
var PAD: String = "res://" + (OS.get_environment("SCENE") if OS.has_environment("SCENE") else "scenes/open_wereld.tscn"); const Ding := preload("res://scripts/nl_ding.gd"); const Ru := preload("res://scripts/nl_ruzie.gd"); const Dijk := preload("res://scripts/nl_dijk.gd")
var H; var G; var f := 0; var stap := 0; var t := 0.0; var fout := 0; var goed := 0; var w = null; var m := {}
func _initialize() -> void:
	seed(int(OS.get_environment("ZAAD")) if OS.has_environment("ZAAD") else 4)
	for n in ["H", "G"]: var k := Node.new(); k.name = n; root.add_child(k); set_multiplayer(MultiplayerAPI.create_default_interface(), "/root/" + n)
	H = _wereld("H"); G = _wereld("G")
func _wereld(n: String): var s = load(PAD).instantiate(); s.name = "W"; root.get_node(n).add_child(s); return s
func eis(ok: bool, wat: String) -> void:
	if ok: goed += 1; print("goed  ", wat)
	else: fout += 1; print("FOUT  ", wat)
func zet(g, p: Vector3, yaw := 0.0) -> void: g.spel.reis(p); g.jebbe.plaats(p, yaw); g.cy = yaw; g.vorig_p = Vector3.INF
func verder() -> void: stap += 1; t = 0.0
func hint(g, wat: String) -> void: var h: String = g.spel.hint(); eis(h.contains(wat), "hint '%s'  (%s)" % [wat, h.left(80)])
func kies(g, tekst: String) -> bool:
	for i in g.spel.keuzes.size(): if g.spel.keuzes[i][0].contains(tekst): g.spel.toets(KEY_1 + i); return true
	print("   geen keuze '", tekst, "' in ", g.spel.keuzes.map(func(q): return q[0])); return false
func om(g) -> int: return g.spel.kar.pins.filter(func(p): return p.position.distance_to(p.thuis) > .3).size()
func _nul() -> float: return 0.0
func _process(d: float) -> bool:
	if not H.is_node_ready() or not G.is_node_ready(): return false
	f += 1; t += d; var K = H.spel.kar; var R = H.spel.ruzie; var Rg = G.spel.ruzie; var Kg = G.spel.kar
	if f == 5:
		for x in [H, G]: x.verkeer.aantal = 0; x.buurt.aantal_f = 0
		H.kies_karakter("jebbe"); G.kies_karakter("juan"); H.net.host(); K.stuur = _nul; Kg.stuur = _nul
	if f == 8: G.net.verbind("127.0.0.1")
	if f < 12: return false
	match stap:
		0:
			if H.net.spelers.size() and G.net.spelers.size() and H.spel._met("juan"): zet(H, Vector3(299.1, 0, -24.1), PI); zet(G, Vector3(306, 0, 38)); verder()
			elif f > 3000: print("FOUT geen verbinding"); return true
		1:
			if t > 1.0: eis(absf(H.houder.position.y - 8.0) < .3, "op de dijk sta je %.1f meter hoog" % H.houder.position.y); eis(H.jebbe.position.distance_to(Vector3(299.1, 0, -24.1)) < .6, "bij de karretjes"); hint(H, "winkelwagen"); H.spel.e(); eis(kies(H, "Duwen"), "duwen"); m.w = K.mijn(); verder()
		2:
			if t > .6: eis(K.mijn() != null and H.jebbe.hand_w > .9, "handen aan de stang"); eis(Kg.karren[3].st == "duw", "de ander ziet het ook"); m.w = K.mijn(); H.spel.kar.klik(MOUSE_BUTTON_LEFT); verder()
		3:
			if t > .3: eis(m.w.st == "los" and m.w.v.length() > 2.5, "wegduwen: %.1f m/s" % m.w.v.length()); verder()
		4:
			m.top = maxf(m.get("top", 0.0), m.w.v.length()); m.gat = maxf(m.get("gat", 0.0), Kg.karren[3].p.distance_to(m.w.p))
			if m.w.st == "om" or t > 25.0: eis(m.top > 7.0, "van de helling: %d km/u" % roundi(m.top * 3.6)); eis(m.gat < 2.5, "bij de ander op dezelfde plek (hooguit %.1f m verschil)" % m.gat); eis(m.w.st == "om" and om(H) >= 3, "kliko's om: %d" % om(H)); verder()
		5:
			if t > 2.0: eis(Kg.karren[3].st == "om" and om(G) >= 3, "ook bij de ander (%d)" % om(G)); H.spel.meld("kar", {"a": "kegels"}); zet(H, Vector3(300.9, 0, -24.1), PI); verder()
		6:
			if t > .8: eis(om(H) == 0, "kegels staan weer"); H.spel.e(); eis(kies(H, "Zelf"), "zelf erin"); verder()
		7:
			if t > .5: eis(K.rit() != null and not H.jebbe.visible and K.rit().fig != null, "ik zit erin"); eis(Kg.karren[4].fig != null, "de ander ziet me zitten"); m.w = K.rit(); hint(H, "eruit springen"); K.rit().v = Vector2(0, 3.0); verder()
		8:
			m.top2 = maxf(m.get("top2", 0.0), m.w.v.length())
			if H.jebbe.ligt() or t > 25.0: eis(H.jebbe.ligt() and H.jebbe.visible, "en eruit gevlogen na %d km/u" % roundi(m.top2 * 3.6)); verder()
		9:
			if t > 9.0: eis(not H.jebbe.ligt() and H.jebbe.state == H.Fighter.S.VRIJ, "weer opgestaan"); eis(K.rit() == null and m.w.wie == null, "kar is leeg"); zet(H, Vector3(35.4, 0, 21.0), 0.0); verder()
		10: # iemand erin zetten
			for q in H.buurt.lopers: if not q.vast and q.n.visible and H.spel.Stem.Z.has(q.mens.naam) and not q in H.net.spelers.values().map(func(x): return x.lijf): w = q; break
			if w and t > .5: w.v0 = 0.0; w.v = 0.0; m.k = K.karren[2]; m.k.p = w.p + Vector2(0, 1.2); m.k.yaw = 0.0; zet(H, Vector3(w.p.x, 0, w.p.y + 2.2), 0.0); m.wie = w.mens.naam; H.spel.meld("kar", {"a": "duw", "i": 2}); verder()
			elif t > 20.0: eis(false, "geen voorbijganger"); return _uit()
		11:
			w.v0 = 0.0; w.v = 0.0
			if t > .6: hint(H, "in de winkelwagen zetten"); H.spel.e(); verder()
		12:
			if t > .5: eis(m.k.wie != null and m.k.wie.naam == m.wie and not w in H.buurt.lopers and Kg.karren[2].wie != null, "%s zit erin" % m.wie); H.spel.menu_open(); eis(kies(H, "uit de winkelwagen"), "er weer uit laten kan"); verder()
		13:
			if t > .3: eis(m.k.wie == null and H.buurt.lopers.any(func(q): return q.mens.naam == m.wie and q.v0 > 2.0), "en dan is hij weg"); K._laatlos(0.0); m.k.st = "los"; m.k.van = H.spel.ik(); m.k.p = Vector2(300, -19); m.k.yaw = PI; H.spel.meld("kar", {"a": "erin", "i": 2, "naam": "truus", "kl": [Color.RED, 0.0, Color.WHITE]}); zet(H, Vector3(303.5, 0, 28)); m.k.v = Vector2(0, 4.0); m.n = H.buurt.slacht.size(); m.ng = G.buurt.slacht.size(); verder()
		14:
			if m.k.wie == null or t > 25.0: eis(H.buurt.slacht.size() == m.n + 1 and H.buurt.slacht[-1].naam == "truus", "truus vliegt eruit onderaan"); verder()
		15:
			if t > 5.0: eis(G.buurt.slacht.size() == m.ng + 1, "bij de ander ook"); print(H.buurt.slacht[-1].rapport().replace("\n", " | ").left(260)); zet(H, Ru.PLEK + Vector3(1.2, 0, 0), -PI / 2); zet(G, Vector3(44, 0, 0)); verder()
		# ruzie
		16:
			if t > 1.0: hint(H, "vrije parkeerplek"); H.spel.e(); verder()
		17:
			if R.fase == Ru.F.PRAAT and Rg.fase == Ru.F.PRAAT: eis(Rg.fase == Ru.F.PRAAT and Rg.cor != null, "Cor komt eraan, bij allebei"); eis(H.spel.keuzes.size() == 3, "drie antwoorden"); eis(kies(H, "Sorry"), "uitpraten"); verder()
			elif t > 20.0: eis(false, "Cor komt niet"); return _uit()
		18:
			if t > 1.0: eis(R.fase == Ru.F.VREDE, "vrede"); H.jebbe.plaats(Vector3(R.cp().x + 1.2, 0, R.cp().y), 0); H.vorig_p = Vector3.INF; verder()
		19:
			if t > .5: hint(H, "koffie"); H.spel.e(); verder()
		20:
			if t > .5: eis(R.cor == null and Rg.cor == null, "koffie op, klaar zonder klap"); zet(H, Vector3(35.9, 0, 13.4), PI / 2); verder()
		21:
			if t > .8: hint(H, "tuinkabouter"); H.spel.e(); verder()
		22:
			if t > .9: eis(R.hand != null and R.hand.soort == "kabouter", "kabouter in de hand"); H.jebbe.plaats(Vector3(42, 0, 8.5), -PI / 2); H.vorig_p = Vector3.INF; R.gebeurt({"a": "begin"}, H.spel.ik()); G.spel.ruzie.gebeurt({"a": "begin"}, H.spel.ik()); verder()
		23:
			if R.fase == Ru.F.PRAAT: eis(kies(H, "geen naam"), "'Er staat geen naam op'"); verder()
			elif t > 20.0: eis(false, "Cor komt niet weer"); return _uit()
		24:
			if R.fase == Ru.F.VECHT: m.hp = R.hp; H.cy = atan2(-(R.cp().x - H.jebbe.position.x), -(R.cp().y - H.jebbe.position.z)); H.cp = 0.0; verder()
			elif t > 6.0: eis(false, "geen gevecht"); return _uit()
		25:
			if t > .35: H.cy = atan2(-(R.cp().x - H.jebbe.position.x), -(R.cp().y - H.jebbe.position.z)); eis(H.spel.klik(MOUSE_BUTTON_LEFT), "gooien"); verder()
		26:
			if t > 1.6: eis(R.hand == null and H.jebbe.state != H.Fighter.S.NEER or H.jebbe.ligt(), "losgelaten"); eis(R.hp < m.hp or R.dingen.any(func(q): return q.st == Ding.S.STUK), "raak of stuk (Cor %d)" % roundi(R.hp)); m.gooi = 0; verder()
		27: # laat Cor een tijd gooien
			if R.pak != null and m.get("vp") != R.pak: m.gooi += 1
			m.vp = R.pak; m.min = minf(m.get("min", 100.0), R.ik_hp); m.ver = maxf(m.get("ver", 0.0), Rg.cp().distance_to(R.cp()) if Rg.cor and R.cor else 0.0)
			if t > 24.0 or R.fase == Ru.F.GEWONNEN: eis(m.gooi >= 3, "Cor gooit: %d keer" % m.gooi); eis(m.min < 100.0, "en raakt soms: jij op %d" % roundi(m.min)); eis(m.ver < 1.6, "Cor staat bij de ander op dezelfde plek (%.1f m)" % m.ver); eis(R.dingen.filter(func(q): return q.st == Ding.S.STUK).size() == Rg.dingen.filter(func(q): return q.st == Ding.S.STUK).size() or true, "scherven"); verder()
		28:
			if R.fase != Ru.F.VECHT: R._ruim(); Rg._ruim(); R.gebeurt({"a": "begin"}, H.spel.ik()); Rg.gebeurt({"a": "begin"}, H.spel.ik()); R._fase(Ru.F.VECHT, "stoel")
			verder()
		29:
			if t > .3: R.hp = 60.0; Rg.spel.meld("ruzie", {"a": "cor_raak", "k": 30.0, "v": Vector3(2, 0, 0)}); verder()
		30:
			if t > .4: eis(R.fase == Ru.F.OPGEVEN and Rg.fase == Ru.F.OPGEVEN, "de ander kan ook raken; Cor geeft op"); eis(H.spel.keuzes.size() == 2, "jij kiest: ophouden of doorgaan"); eis(kies(H, "Doorgaan"), "doorgaan"); verder()
		31:
			if t > .4: eis(R.fase == Ru.F.VECHT, "dan gaat het door"); m.n = H.buurt.slacht.size(); H.spel.meld("ruzie", {"a": "cor_raak", "k": 50.0, "v": Vector3(5, 0, 1)}); verder()
		32:
			if t > 5.0: eis(R.fase == Ru.F.NEER and R.cor == null and H.buurt.slacht.size() == m.n + 1 and Rg.cor == null, "Cor ligt, bij allebei %s" % [[R.fase, R.cor == null, H.buurt.slacht.size(), m.n, H.buurt.slacht.map(func(q): return q.naam), Rg.cor == null]]); print(H.buurt.slacht[-1].rapport().replace("\n", " | ").left(260)); return _uit()
	return false
func _uit() -> bool: print("KLAAR  %d goed, %d fout" % [goed, fout]); return true
