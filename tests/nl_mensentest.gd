extends SceneTree
## Zien twee spelers dezelfde mensen? H = host (Jebbe), G = gast (Juan), over het echte netwerk.
const PAD := "res://scenes/open_wereld.tscn"
var H; var G; var f := 0; var stap := 0; var t := 0.0; var fout := 0; var goed := 0; var m := {}; var in_ := false
func _initialize() -> void:
	seed(int(OS.get_environment("ZAAD")) if OS.has_environment("ZAAD") else 4)
	for n in ["H", "G"]: var k := Node.new(); k.name = n; root.add_child(k); set_multiplayer(MultiplayerAPI.create_default_interface(), "/root/" + n)
	H = _wereld("H"); G = _wereld("G")
func _wereld(n: String): var s = load(PAD).instantiate(); s.name = "W"; root.get_node(n).add_child(s); return s
func eis(ok: bool, wat: String) -> void:
	if ok: goed += 1; print("goed  ", wat)
	else: fout += 1; print("FOUT  ", wat)
func zet(g, p: Vector3, y := 0.0) -> void: g.wereld.tik(p, true); g.jebbe.plaats(p, y); g.cy = y; g.vorig_p = Vector3.INF
func verder() -> void: stap += 1; t = 0.0
func tot(ok: bool, wat: String, max_ := 6.0) -> bool:
	if ok: eis(true, "%s (%.2f s)" % [wat, t]); verder(); return true
	if t > max_: eis(false, wat); verder(); return true
	return false
func _vast() -> bool: return in_
func bij(g, nid: int, l: String):
	for w in g.buurt.get(l): if w.nid == nid and nid != 0: return w
	return null
func leeg() -> void:
	for g in [H, G]:
		for w in g.buurt.lopers.duplicate(): if w.baas == 0: g.buurt._weg(w)
		for s in g.buurt.slacht.duplicate(): if s.baas == 0: g.buurt.slacht.erase(s); s.queue_free()
func loper(g, n: String, p: Vector2):
	var x = g.buurt._maak_loper(n, 5, ""); x.p = p; x.dir = Vector2(0, 1); x.punten = PackedVector2Array([p, p + Vector2(0, -20)]); x.i = 1; x.v0 = 0.0; g.buurt.lopers.append(x); g.buurt.geweld_t = 0.0; return x
func _process(d: float) -> bool:
	if not H.is_node_ready() or not G.is_node_ready(): return false
	f += 1; t += d; var h = H.spel.geweld; var g = G.spel.geweld
	if f == 5:
		for w in [H, G]: w.verkeer.aantal = 0; w.nat = 0.0; w.net.mij = w.name; w.spel.geweld.vast = _vast; w.spel.geweld.mes_heb = true; w.spel.geweld.bang_t = 1e9
		H.kies_karakter("jebbe"); G.kies_karakter("juan"); H.net.host(); zet(H, Vector3(-3.5, 0, 33)); zet(G, Vector3(-3.5, 0, 36))
	if f == 8: G.net.verbind("127.0.0.1")
	if f < 12: return false
	match stap:
		0:
			if H.net.spelers.size() and G.net.spelers.size() and H.net.spelers.values()[0].klaar and G.net.spelers.values()[0].klaar: zet(G, Vector3(-3.5, 0, 36)); verder()
			elif f > 3000: print("FOUT geen verbinding"); return true
		1:
			if t > 4.0:      # iedereen in de buurt moet bij beiden bestaan, op dezelfde plek
				var n := 0; var mis := 0; var ver := 0.0; var pf := 0
				for q in [[H, G], [G, H]]:
					for w in q[0].buurt.lopers + q[0].buurt.fietsers:
						if w.baas != 0 or w.get("vast") == true: continue
						var lp: bool = w.get("punten") != null; var p: Vector2 = w.p if lp else w.c
						if not q[0].net.mensen.ander_bij(p, 120.0): continue
						n += 1; var z = bij(q[1], w.nid, "lopers" if lp else "fietsers")
						if z == null: mis += 1
						else:
							if p.distance_to(z.p if lp else z.c) > 1.4: print("   ver: ", "loper" if lp else "fietser", " v ", w.v, " ", p, z.p if lp else z.c, " bang ", w.deel if lp else "")
							ver = maxf(ver, p.distance_to(z.p if lp else z.c)); pf += 0 if lp else 1; if lp and z.mens.naam != w.mens.naam: mis += 1
				eis(n > 6 and mis == 0, "%d mensen in de buurt, allemaal bij beiden (%d mist, %d fietsers)" % [n, mis, pf]); eis(ver < 2.6, "op dezelfde plek (hooguit %.2f m verschil)" % ver); eis(H.buurt.fietsers.size() <= 20 and H.buurt.lopers.size() <= 26, "niet dubbel zo druk (%d lopers, %d fietsers)" % [H.buurt.lopers.size(), H.buurt.fietsers.size()]); verder()
	if stap == 2:
		for x in [H, G]:
			var nm: Array = x.buurt.lopers.filter(func(q): return q.deel.has("leven")).map(func(q): return q.deel.leven); var uniek := {}; for q in nm: uniek[q] = 1
			eis(uniek.size() == nm.size(), "elke bewoner hooguit een keer: %s" % [nm])
			x.buurt.aantal_l = 0; x.buurt.aantal_f = 0; x.spel.leven.t = 1e9; x.buurt.druk = 1.0      # verder zonder bewoners: alleen wie de test neerzet
		leeg(); m.w = loper(H, "mehmet", Vector2(-3.5, 31.9)); verder(); return false
	match stap:
		3: tot(m.w.nid != 0 and bij(G, m.w.nid, "lopers") != null and G.buurt.lopers.filter(func(q): return not q.vast).size() == 1, "nieuwe voorbijganger verschijnt bij de ander")
		4: if t > .4: h._deel(m.w).hp = 10.0; H.cy = 0.0; h.klik(MOUSE_BUTTON_LEFT); verder()
		5: tot(H.buurt.slacht.size() == 1 and G.buurt.slacht.size() == 1 and G.buurt.lopers.filter(func(q): return not q.vast).is_empty(), "Jebbe slaat hem neer: Juan ziet hem ook liggen")
		6: if t > 6.5: m.a = H.buurt.slacht[0]; m.b = G.buurt.slacht[0]; eis(m.a.p.distance_to(m.b.p) < .15 and m.a.mens.P[2].distance_to(m.b.mens.P[2]) < .2, "op dezelfde plek, in dezelfde houding"); print("  letsel ", m.b.letsel.keys(), " afst ", m.b.op_afstand, " klaar ", m.b.klaar_, " rust ", m.b.rest, " bron ", m.a.letsel.keys(), m.a.rest); eis(m.b.letsel.has("neus") and m.b.op_afstand, "met hetzelfde letsel"); zet(G, Vector3(m.b.p.x + .7, 0, m.b.p.y), PI / 2); verder()
		7: if t > .3: g.begin(m.b, "arm", 0); in_ = true; eis(g.werk != null and m.b.baas == 0, "Juan gaat verder: hij is nu de baas over dit lijf"); verder()
		8: tot(m.a.op_afstand and m.a.mens.armknik[0] != Vector3.ZERO and m.a.letsel.has("arm0"), "Jebbe ziet de arm breken", 8.0)
		9: if t > .5: in_ = true; m.b.kracht = .99; G.spel.geweld.mes_uit = true; g.begin(m.b, "buik", 0); eis(H.net.spelers.values()[0].doel.hc in [0, 4], "houding wordt doorgegeven"); verder()
		10: tot(m.a.buik_open >= .95, "Jebbe ziet de buik opengaan", 9.0)
		11: if t > 1.0: g.begin(m.b, "hoofd", 0); verder()
		12: tot(m.a.kop_af and H.spel.schuld.dood.has("mehmet") and G.spel.schuld.dood.has("mehmet") and h.koppen.size() == 1 and g.koppen.size() == 1, "hoofd eraf en dood, bij allebei %s" % [[m.a.kop_af, m.a.dood, H.spel.schuld.dood.keys(), G.spel.schuld.dood.keys(), h.koppen.size(), g.koppen.size(), h.werk != null, H.jebbe.clip_name, G.jebbe.clip_name, m.a.baas]], 11.0)
		13: in_ = false; leeg(); m.w = loper(H, "daan", Vector2(m.b.p.x if is_instance_valid(m.b) else 0.0, 25)); verder()
		14:
			if t > 1.0: m.z = bij(G, m.w.nid, "lopers"); eis(m.z != null, "volgende voorbijganger is er bij beiden"); g.raak_mens(m.z, false, false); eis(m.z.baas == 0, "Juan slaat de voorbijganger van Jebbe"); verder()
		15: tot(m.w.baas != 0 and m.w.p.distance_to(m.z.p) < 1.0 and m.w.deel.get("buig", 0.0) > .1, "Jebbe ziet hem wankelen", 3.0)
		16: leeg(); if t > 1.0: m.fi = H.buurt.maak_fietser("mei", 77); m.fi.f = Vector2(-1.0, 25); m.fi.fwd = Vector2(0, -1); m.fi.r = m.fi.f - m.fi.fwd * 1.12; m.fi.c = (m.fi.f + m.fi.r) * .5; m.fi.baas = 0; m.fi.pad = H.buurt.baan(Vector2i(0, 0), 0); H.buurt._verder(m.fi); H.buurt.fietsers.append(m.fi); verder()
		17: tot(bij(G, m.fi.nid, "fietsers") != null, "fietser verschijnt bij de ander")
		18: if t > .5: var z = bij(G, m.fi.nid, "fietsers"); eis(z.x.get_meta("zaad") == 77, "met dezelfde fiets"); G.buurt.omver(z, null, Vector3(3, 1, 0)); verder()
		19:
			if t > 5.9: print("   slacht ", H.buurt.slacht.map(func(s): return [s.mens.naam, s.baas]), " G ", G.buurt.slacht.map(func(s): return [s.mens.naam, s.baas]), " wrak ", H.buurt.wrakken.map(func(k): return k.baas), " G ", G.buurt.wrakken.map(func(k): return k.baas), " fi ", m.fi in H.buurt.fietsers, m.fi.baas)
			tot(H.buurt.slacht.filter(func(s): return s.mens.naam == "mei").size() == 1 and H.buurt.wrakken.filter(func(k): return k.baas != 0).size() == 1 and not m.fi in H.buurt.fietsers, "Juan rijdt hem aan: Jebbe ziet lijf en fiets")
		20: if t > 3.0: var a = G.buurt.wrakken[-1]; var b = H.buurt.wrakken[-1]; print("  rust ",a.rest," ",b.rest," ",a.P[0]," ",b.P[0]); eis(a.P[0].distance_to(b.P[0]) < .3, "de fiets ligt op dezelfde plek"); m.n = G.buurt.wrakken.size(); H.spel.fiets.opstappen(b); verder()
		21: tot(G.buurt.wrakken.size() == m.n - 1 and G.net.spelers.values()[0].fiets != null and not G.net.spelers.values()[0].lijf.n.visible, "Jebbe pakt de fiets: Juan ziet hem fietsen")
		22: if t > .5: H.spel.fiets.afstappen(); verder()
		23: tot(G.net.spelers.values()[0].fiets == null and G.net.spelers.values()[0].lijf.n.visible and G.buurt.wrakken.size() == m.n, "en weer afstappen")
		24: zet(H, Vector3(35.4, 0, 21.5), 0); zet(G, Vector3(37.5, 0, 22.5), 0); if t > .5: H.spel.kar._zit(H.spel.kar.karren[0]); verder()
		25: tot(G.spel.kar.karren[0].fig != null and not G.net.spelers.values()[0].lijf.n.visible, "Jebbe in de winkelwagen: Juan ziet een persoon, niet twee")
		26: if t > .6: H.spel.kar.doe("kar_uit"); verder()
		27: tot(G.spel.kar.karren[0].fig == null and G.net.spelers.values()[0].lijf.n.visible, "eruit: gewoon weer een persoon")
		28: m.p = H.buurt.lopers.size(); G.net.stop(); verder()
		29: if t > 1.0: eis(G.buurt.lopers.all(func(w): return w.baas == 0) and G.buurt.slacht.all(func(s): return s.baas == 0) and G.net.mensen.pop.is_empty(), "na het stoppen geen achterblijvers"); print("KLAAR  %d goed, %d fout" % [goed, fout]); return true
	return false
