extends SceneTree
## Scheten en los plassen: groottes, persen, ongelukje, reacties van buurt, restaurant en Ruby, en in de auto met twee spelers. H = Jebbe (host), G = Juan.
const PAD := "res://scenes/open_wereld.tscn"
var H; var G; var f := 0; var stap := 0; var t := 0.0; var fout := 0; var goed := 0; var w = null; var m := {}; var in_ := false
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
func klanken(g) -> int: return g.find_children("*", "AudioStreamPlayer3D", true, false).filter(func(q): return q.stream and q.stream.resource_path.contains("scheet_")).size()
func _process(d: float) -> bool:
	if not H.is_node_ready() or not G.is_node_ready(): return false
	for q_ in [H, G]: q_.spel.pers.gezien = q_.dag.dag      # de scene met het personeel heeft een eigen test
	f += 1; t += d; var S = H.spel.scheet; var P = H.spel.Pl
	if f == 5:
		for x in [H, G]: x.verkeer.aantal = 0; x.buurt.aantal_f = 0
		H.kies_karakter("jebbe"); G.kies_karakter("juan"); H.net.host(); S.vast = func(): return in_
	if f == 8: G.net.verbind("127.0.0.1")
	if f < 12: return false
	match stap:
		0:
			if H.net.spelers.size() and G.net.spelers.size() and H.spel._met("juan"): zet(G, Vector3(-3.5, 0, 90)); verder()
			elif f > 3000: print("FOUT geen verbinding"); return true
		1: if t > 2.0: H.spel.toets(KEY_X); in_ = true; verder()
		2:
			if t > .15: in_ = false
			if t > .3: eis(S.pers < 0 and klanken(H) == 1 and H.jebbe.state == H.Fighter.S.VRIJ, "tikken: kleintje, je loopt gewoon door"); H.spel.toets(KEY_X); eis(S.pers < 0, "niet meteen nog een"); verder()
		3:
			if t > 3.0: verder()
		4: # zoek een voorbijganger
			for q in H.buurt.lopers: if not q.vast and q.n.visible and H.spel.Stem.Z.has(q.mens.naam): w = q; break
			if w == null: return t > 20.0 and _uit()
			w.v0 = 0.0; w.v = 0.0; m.p = w.p; zet(H, Vector3(w.p.x + 1.4, 0, w.p.y)); w.v0 = 1.2; H.spel.toets(KEY_X); in_ = true; verder()
		5:
			w.v0 = 1.2 if not w.deel.has("ziek") else 0.0
			if t > .9 and not m.has("pose"): m.pose = true; eis(H.jebbe.clip_name == "pers", "persen: door de knieen"); zet(H, Vector3(w.p.x + 1.4, 0, w.p.y))
			if t > 1.7: in_ = false; m.v = w.p; verder()
		6:
			if w.deel.has("ziek"): m.ziek = true
			if t > .4 and not m.has("til"): m.til = true; eis(H.jebbe.clip_name == "scheet", "been omhoog"); eis(S.groen > .3, "groene waas"); eis(klanken(H) >= 1, "geluid")
			if t > 9.0: eis(m.has("ziek"), "wie vlakbij staat moet kokhalzen"); eis(not w in H.buurt.lopers or (w.p.distance_to(m.v) > 2.0 or w.v > 1.5) and not w.deel.has("ziek"), "en loopt daarna weg" + ("" if not w in H.buurt.lopers else "  %.1f m ziek %s v %.2f vast %s" % [w.p.distance_to(m.v), w.deel.has("ziek"), w.v, w.vast])); eis(H.jebbe.state == H.Fighter.S.VRIJ and H.jebbe.clip_name == "", "je kunt weer lopen"); eis(S.zieken.is_empty(), "niets blijft hangen"); verder()
		7: seed(1); H.spel.toets(KEY_X); in_ = true; verder()
		8: if t > 3.6: eis(S.pers < 0, "te lang inhouden: hij komt vanzelf"); in_ = false; S.laat(3, true); verder()
		9: if t > 1.0: eis(H.jebbe.skel.find_children("*", "Decal", true, false).size() >= 1, "ongelukje: vlek op de broek"); verder()
		10: # beide in de buurt van elkaar
			zet(H, Vector3(-3.5, 0, 33)); zet(G, Vector3(-3.5, 0, 34.5)); verder()
		11: if t > 5.0: m.k = klanken(G); m.g = G.spel.scheet.groen; S.laat(2); verder()
		12: if t > .5: eis(klanken(G) > m.k, "de ander hoort hem ook"); eis(G.spel.scheet.groen > m.g + .2, "en ruikt hem"); verder()
		13: # restaurant
			zet(H, P.KLANT + Vector3(1.3, 0, .2)); zet(G, Vector3(-3.5, 0, 33)); verder()
		14: if t > 1.0: S.laat(2); verder()
		15:
			if H.spel.klant.schrik > 0: m.kschrik = true
			if H.spel.klant.kots > 0: m.kkots = true
			if t > 8.0: eis(m.has("kschrik") and m.has("kkots"), "de klant schrikt en moet kotsen"); eis(H.spel.klant.kots == 0.0 and H.spel.klant.schrik == 0.0, "en zit daarna weer gewoon"); zet(H, P.RUBY + Vector3(1.6, 0, 0)); H.spel.missie = 1; H.spel.afgeleid = 0; S.laat(1); verder()
		16: if t > 1.5: eis(H.spel.afgeleid > 3.0, "Ruby is afgeleid door de lucht"); H.spel.missie = 0; verder()
		17: # samen in de auto
			for x in [H, G]: zet(x, Vector3(-3.5, 0, 33))
			m.w = H.verkeer.uit_parkeervak({"p": Vector3(-1.2, 0, 40), "yaw": 0.0, "t": 0, "c": Color(.3, .03, .03), "k": 2, "nodes": [], "v": {"d": []}, "box": AABB()}); H.rijder.instappen(m.w); H.rijder.invoer = _stil; verder()
		18:
			var ga = null
			for i in G.net.spelers: ga = G.net.spelers[i].auto
			if ga and t > 1.0: G.rijder.meerijden(ga); verder()
			elif t > 8.0: eis(false, "auto niet gezien door Juan"); return _uit()
		19: if t > 2.0: S.groen = 0; G.spel.scheet.groen = 0; m.k = klanken(G); H.spel.toets(KEY_X); in_ = true; verder()
		20: if t > 1.5: in_ = false; verder()
		21: if t > .5: eis(S.groen > .5 and G.spel.scheet.groen > .5, "in de auto: allebei in de walm"); eis(G.rijder.mee.n.get_children().any(func(q): return q is AudioStreamPlayer3D and q.stream.resource_path.contains("scheet_")), "Juan hoort hem naast zich"); eis(H.jebbe.state == H.Fighter.S.VRIJ, "geen poses in de auto"); verder()
		22: if t > 12.0: eis(S.groen == 0.0, "het trekt weer weg"); eis(S.straks.filter(func(q): return q[0] < 0).is_empty(), "alles netjes afgehandeld"); H.verkeer.rijdt.vel = Vector2.ZERO; G.rijder.mee_uit(true); H.rijder.uitstappen(); verder()
		23: # zelf plassen, op de grond
			if t > 1.0: eis(H.verkeer.rijdt == null, "uitgestapt"); zet(H, Vector3(-3.5, 0, 33)); zet(G, Vector3(-3.5, 0, 36)); H.spel.plassen.vast = func(): return in_
			if t > 1.0: H.cp = -.45; m.dec = H.spel.overal.get_child_count(); H.spel.toets(KEY_P); in_ = true; verder()
		24: if t > 2.0: eis(H.spel.plassen.bezig and H.jebbe.clip_name == "plast", "plassen: je staat stil en richt"); eis(H.spel.plassen.stralen.size() == 1 and H.spel.plassen.stralen.values()[0].n.visible, "er is een straal"); eis(H.spel.overal.get_children().any(func(q): return q.has_meta("lang")) and H.spel.overal.is_visible_in_tree(), "en een zichtbare plas"); eis(G.spel.plassen.stralen.size() == 1 and G.spel.plassen.stralen.values()[0].n.visible, "de ander ziet het ook"); in_ = false; verder()
		25: if t > 2.0: eis(not H.spel.plassen.bezig and H.jebbe.state == H.Fighter.S.VRIJ and H.spel.plassen.stralen.is_empty() and G.spel.plassen.stralen.is_empty(), "loslaten: stopt bij allebei, je kunt weer lopen"); verder()
		26: # tegen de ander
			H.jebbe.plaats(Vector3(-3.5, 0, 34.8), PI); H.cy = PI; H.cp = 0.0; H.vorig_p = Vector3.INF; G.jebbe.plaats(Vector3(-3.5, 0, 36), 0); G.vorig_p = Vector3.INF; verder()
		27: if t > 1.0: H.spel.toets(KEY_P); in_ = true; verder()
		28: if t > 2.5: eis(G.spel.plassen.stralen.size() == 1 and G.spel.plassen.stralen.values()[0].nat.has("ik"), "Juan merkt dat hij geraakt wordt"); in_ = false; verder()
		29: # tegen een voorbijganger
			w = null
			for q in H.buurt.lopers: if not q.vast and q.n.visible and H.spel.Stem.Z.has(q.mens.naam) and not q in H.net.spelers.values().map(func(x): return x.lijf): w = q; break
			if w == null: return t > 20 and _uit()
			w.v0 = 0.0; w.v = 0.0; m.v = w.p; H.jebbe.plaats(Vector3(w.p.x, 0, w.p.y + 1.1), 0); H.cy = 0.0; H.vorig_p = Vector3.INF; H.spel.plassen.blaas = 1.0; H.spel.toets(KEY_P); in_ = true; verder()
		30:
			if H.spel.plassen.stralen.size() and H.spel.plassen.stralen.values()[0].nat.has(w.id): m.nat = true
			m.vlucht = maxf(m.get("vlucht", 0.0), w.p.distance_to(m.v))
			if t > 5.0: eis(m.has("nat"), "voorbijganger wordt nat"); eis(m.vlucht > 1.5, "en maakt dat hij wegkomt"); verder()
		31: if t > 12.0: eis(H.spel.plassen.blaas < .5 and not H.spel.plassen.bezig, "blaas leeg: het houdt vanzelf op"); in_ = false; H.spel.plassen.blaas = .02; H.spel.toets(KEY_P); eis(not H.spel.plassen.bezig, "met een lege blaas komt er niks"); return _uit()
	return false
func _stil() -> Array: return [0.0, 0.0, true]
func _uit() -> bool: print("KLAAR  %d goed, %d fout" % [goed, fout]); return true
