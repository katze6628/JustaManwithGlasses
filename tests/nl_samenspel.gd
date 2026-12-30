extends SceneTree
## Dienst, opdrachten, toestemming, missie en scenes met twee spelers over het echte netwerk. H = Jebbe (host), G = Juan (gast).
const PAD := "res://scenes/open_wereld.tscn"
var H; var G; var f := 0; var stap := 0; var t := 0.0; var fout := 0; var goed := 0; var vast = null
func _initialize() -> void:
	seed(4)
	for n in ["H", "G"]: var k := Node.new(); k.name = n; root.add_child(k); set_multiplayer(MultiplayerAPI.create_default_interface(), "/root/" + n)
	H = _wereld("H"); G = _wereld("G")
func _wereld(n: String): var s = load(PAD).instantiate(); s.name = "W"; root.get_node(n).add_child(s); return s
func eis(ok: bool, wat: String) -> void:
	if ok: goed += 1; print("goed  ", wat)
	else: fout += 1; print("FOUT  ", wat)
func zet(g, p: Vector3) -> void: g.spel.reis(p); g.jebbe.plaats(p, 0); g.vorig_p = Vector3.INF
func verder() -> void: stap += 1; t = 0.0
func tot(ok: bool, wat: String, max_ := 6.0) -> bool:
	## wacht tot iets waar is
	if ok: eis(true, wat); verder(); return true
	if t > max_: eis(false, wat); verder(); return true
	return false
func _process(d: float) -> bool:
	if not H.is_node_ready() or not G.is_node_ready(): return false
	for q_ in [H, G]: q_.spel.pers.gezien = q_.dag.dag      # de scene met het personeel heeft een eigen test
	f += 1; t += d; var h = H.spel; var g = G.spel; var P = h.Pl
	if f == 5:
		for w in [H, G]: w.verkeer.aantal = 0; w.buurt.aantal_f = 0; w.nat = 0.0
		H.kies_karakter("jebbe"); G.kies_karakter("juan"); H.net.host()
	if f == 8: G.net.verbind("127.0.0.1")
	if f < 12: return false
	match stap:
		0:
			if H.net.spelers.size() and G.net.spelers.size() and h._met("juan") and g._met("jebbe"): print("verbonden"); zet(H, P.TAFEL + Vector3(2, 0, 1.5)); zet(G, P.KNECHT); g.missie = 0; h.missie = 0; g.uitkomst = ""; h.uitkomst = ""; verder()
			elif f > 3000: print("FOUT geen verbinding"); return true
		1: if t > 1.0: eis(g.e(), "Juan begint zijn dienst"); verder()
		2: tot(h.dienst == 1 and h.kok == G.multiplayer.get_unique_id(), "Jebbe ziet dat Juan dienst heeft")
		3: eis(g.e(), "Juan pakt het bord"); verder()
		4: if tot(h.dienst == 2, "Jebbe ziet het bord"): h.stuur("pis")
		5: tot(g.dienst == 3 and g.opdracht == "pis", "het bericht van de echte Jebbe komt bij Juan aan")
		6: eis(not h.film.bezig, "Jebbe kan het niet voor hem beslissen"); g.toets(KEY_2); verder()
		7: tot(h.dienst == 4 and g.dienst == 4 and not h.film.bezig and not g.film.bezig, "Juan weigert: bij allebei gebeurt er niets")
		8: zet(G, P.TAFEL + Vector3(-1.0, 0, .4)); verder()
		9: if t > .3: eis(g.e(), "Juan serveert gewoon"); verder()
		10: if tot(h.dienst == 0, "dienst klaar bij allebei"): zet(G, P.KNECHT); g.e(); g.e()
		11: if tot(h.dienst == 2, "tweede dienst"): h.stuur("kots")
		12: if tot(g.dienst == 3, "kots-opdracht binnen"): g.toets(KEY_1)
		13: tot(h.film.bezig and g.film.bezig and h.film.naam == "kots", "scene start bij allebei")
		14: if tot(not h.film.bezig and not g.film.bezig, "scene klaar bij allebei", 60.0): eis(h.dienst == 0 and g.dienst == 0 and H.jebbe.visible and G.jebbe.visible, "daarna weer gewoon spelen")
		# samen onderpissen
		15:
			for w in [H, G]: zet(w, Vector3(-3.5, 0, 33))
			verder()
		16:
			if t > 3.0:
				for w in H.buurt.lopers:
					if h.Stem.Z.has(w.mens.naam) and w.n.visible and not w in H.net.spelers.values().map(func(s): return s.lijf): vast = w; break
				if vast: verder()
				elif t > 30: eis(false, "geen voorbijganger"); return _uit()
		17: vast.v0 = 0.0; vast.v = 0.0; zet(H, Vector3(vast.p.x + 1.2, 0, vast.p.y)); zet(G, Vector3(vast.p.x + 3.0, 0, vast.p.y + 1.0)); verder()
		18: if t > .5: h.menu_open(); eis(h.keuzes.size() > 1 and h.keuzes[0][0].begins_with("Vraag"), "menu: " + (h.keuzes[0][0] if h.keuzes.size() else "leeg")); h.toets(KEY_1); verder()
		19: if tot(g.keuzes.size() == 2, "Juan krijgt de vraag"): eis(not h.film.bezig, "zonder antwoord gebeurt er niets"); g.toets(KEY_2)
		20: if t > 1.0: eis(not h.film.bezig and not g.film.bezig and h.gevraagd.is_empty(), "Juan zegt nee: er gebeurt niets"); zet(H, Vector3(vast.p.x + 1.2, 0, vast.p.y)); h.menu_open(); h.toets(KEY_1); verder()
		21: if tot(g.keuzes.size() == 2, "nog een keer gevraagd"): g.toets(KEY_1)
		22: tot(h.film.bezig and g.film.bezig and h.film.naam == "nat" and h.film.A.size() == 2 and g.film.A.size() == 2, "Juan zegt ja: scene met allebei, bij allebei")
		23: if t > 1.0: h.toets(KEY_SPACE); g.toets(KEY_SPACE); verder()
		24: tot(not h.film.bezig and not g.film.bezig, "overslaan kan bij allebei")
		# missie
		25: zet(H, P.RUBY + Vector3(1.4, 0, 0)); zet(G, P.VOLIERE.get_center() * Vector3(1, 0, 1)); verder()
		26: if t > .3: eis(g._wat().size() > 0 and g._wat()[0] == "begin", "Juan begint de missie"); g.e(); verder()
		27: if tot(h.missie == 1, "missie bij Jebbe ook begonnen"): eis(h.e(), "Jebbe leidt Ruby af")
		28: tot(g.afgeleid > 0, "Juan hoort dat Ruby is afgeleid")
		29:
			g.afgeleid = 5.0
			if g.missie == 1:
				var i := 0
				for v in g.vogels: if not v.weg: break
				for v in g.vogels: if not v.weg: zet(G, Vector3(v.p.x, 0, v.p.z)); break
				if g._vogel() >= 0: g.meld("vang", {"i": g._vogel()})
			if g.missie == 2: tot(h.missie == 2 and h.vangst == 3 and h.vogels.filter(func(v): return v.weg).size() == 3, "drie vogels, bij allebei geteld")
			elif t > 20: tot(false, "drie vogels", 0)
		30: zet(G, P.BBQ + Vector3(0, 0, 1.2)); zet(H, P.BBQ + Vector3(1.5, 0, 1.0)); verder()
		31: if t > .5: eis(g.e(), "braden"); verder()
		32: tot(h.film.bezig and g.film.bezig and h.film.A.size() == 2, "samen aan de barbecue")
		33: tot(not h.film.bezig and not g.film.bezig and h.missie == 3 and g.missie == 3, "missie bij allebei klaar", 50.0)
		34: zet(H, P.RUBY + Vector3(1.4, 0, 0)); zet(G, P.VOLIERE.get_center() * Vector3(1, 0, 1)); verder()
		35: if t > .3: g.e(); verder()
		36: eis(not h._mag_missie() and not g._mag_missie() and (g._wat().is_empty() or g._wat()[0] != "begin"), "de missie van Ruby kan maar een keer"); verder()
		37: h.meld("piet", {"s": 1}); verder()
		38: if tot(g.piet_s == 1 and g.piet_van == H.spel.ik(), "Pietje in de hand van Jebbe, ook bij Juan"): G.net.stop() if G.net.has_method("stop") else null
		39: if t > 3.0: return _uit()
	return false
func _uit() -> bool: print("KLAAR  %d goed, %d fout" % [goed, fout]); return true
