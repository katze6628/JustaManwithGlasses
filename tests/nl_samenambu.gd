extends SceneTree
## Ziet de gast de ambulance van de host komen, helpen en weer weggaan?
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
var s; var st := {}; var ver := 0.0; var beeld := 0; var open_ := false; var draag := 0.0; var dt_ := 0.0
func _amb(g):
	for w in g.verkeer.wagens: if w.lijf.get_node_or_null("zwaai"): return w
	return null
func _process(d: float) -> bool:
	if not H.is_node_ready() or not G.is_node_ready(): return false
	f += 1; t += d
	if f == 5:
		for w in [H, G]: w.verkeer.aantal = 0; w.nat = 0.0; w.net.mij = w.name; w.spel.geweld.vast = _vast; w.dag.uur = 13.0
		H.kies_karakter("jebbe"); G.kies_karakter("juan"); H.net.host(); zet(H, Vector3(-3.5, 0, 33)); zet(G, Vector3(-3.5, 0, 36))
	if f == 8: G.net.verbind("127.0.0.1")
	if f < 12: return false
	match stap:
		0:
			if H.net.spelers.size() and G.net.spelers.size() and H.net.spelers.values()[0].klaar and G.net.spelers.values()[0].klaar: verder()
			elif f > 3000: print("FOUT geen verbinding"); return true
		1: if t > 1.0: s = H.buurt.omver(loper(H, "henk", Vector2(-3.5, 24)), null, Vector3(1, .5, .3)); verder()
		2: if s.rest > 1.2 or t > 9.0: s.gebeld = .1; verder()
		3:
			var r = H.spel.ambu.r; if r: st[r.st] = true
			var a = _amb(H); var b = _amb(G)
			if a and b and a.f.distance_to(b.f) < 60.0: beeld += 1; ver = maxf(ver, a.midden().distance_to(b.midden())) if a.v < 1.0 else ver; if b.lijf.get_node("zwaai").open_d > .5: open_ = true
			for q in G.buurt.lopers: if q.deel.get("kniel", 0.0) > .9: m["kn"] = true
			for q in G.buurt.lopers: if q.deel.has("duwt"): m["du"] = true
			if G.spel.ambu.bij_gast.size(): m["br"] = m.get("br", 0) + 1
			if r and r.st == "terug" and r.t > 1.5: for q in G.buurt.slacht: draag = maxf(draag, q.mens.P[0].y)
			if st.has("weg") and r == null or t > 150.0:
				eis(st.has("weg") and r == null, "bij de host maakt hij zijn rit af %s" % [st.keys()]); eis(beeld > 100, "de gast ziet hem rijden (%d beelden)" % beeld); eis(ver < 1.6, "op dezelfde plek als hij stilstaat (%.2f m)" % ver); eis(m.has("kn") and m.has("du"), "hulpverleners knielen en duwen ook bij de gast"); eis(open_, "met de achterdeuren open"); eis(draag > .7, "Henk ligt ook bij de gast op de brancard (%.2f m hoog)" % draag); verder()
		4: if t > 4.0: eis(m.get("br", 0) > 20 and G.spel.ambu.bij_gast.is_empty(), "de gast zag de brancard (%d), en die is nu weg" % m.get("br", 0)); eis(_amb(G) == null or _amb(H) == null, "en daarna is hij bij de gast ook weg"); eis(G.buurt.slacht.is_empty(), "Henk ook %s" % [G.buurt.slacht.map(func(q): return [q.naam, q.baas, q.nid, q.p, q.dood, q.t])]); print("KLAAR  %d goed, %d fout" % [goed, fout]); quit(1 if fout else 0); return true
	return false
