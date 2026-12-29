extends SceneTree
## Ziet de gast wat de host doet: mes, snijden, vingers breken, slaan, vallen?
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
func _vast() -> bool: return stap == 3 or stap == 5
func bij(g, nid: int, l: String):
	for w in g.buurt.get(l): if w.nid == nid and nid != 0: return w
	return null
func leeg() -> void:
	for g in [H, G]:
		for w in g.buurt.lopers.duplicate(): if w.baas == 0: g.buurt._weg(w)
		for s in g.buurt.slacht.duplicate(): if s.baas == 0: g.buurt.slacht.erase(s); s.queue_free()
func loper(g, n: String, p: Vector2):
	var x = g.buurt._maak_loper(n, 5, ""); x.p = p; x.dir = Vector2(0, 1); x.punten = PackedVector2Array([p, p + Vector2(0, -20)]); x.i = 1; x.v0 = 0.0; g.buurt.lopers.append(x); g.buurt._houding(x, .016); x.n.position = Vector3(p.x, 0, p.y); g.buurt.geweld_t = 0.0; return x
var s; var st := {}; var ver := 0.0; var beeld := 0; var open_ := false; var draag := 0.0; var dt_ := 0.0
func _amb(g):
	for w in g.verkeer.wagens: if w.lijf.get_node_or_null("zwaai"): return w
	return null
func _process(d: float) -> bool:
	if not H.is_node_ready() or not G.is_node_ready(): return false
	f += 1; t += d
	if f == 5:
		for w in [H, G]: w.verkeer.aantal = 0; w.buurt.aantal_l = 0; w.buurt.aantal_f = 0; w.nat = 0.0; w.net.mij = w.name; w.spel.geweld.vast = _vast; w.dag.uur = 13.0
		H.kies_karakter("jebbe"); G.kies_karakter("juan"); H.net.host(); zet(H, Vector3(-3.5, 0, 33)); zet(G, Vector3(-3.5, 0, 36))
	if f == 8: G.net.verbind("127.0.0.1")
	if f < 12: return false
	match stap:
		0:
			if H.net.spelers.size() and G.net.spelers.size() and H.net.spelers.values()[0].klaar and G.net.spelers.values()[0].klaar: verder()
			elif f > 3000: print("FOUT geen verbinding"); return true
		1:
			if t > 1.0: s = H.buurt.omver(loper(H, "henk", Vector2(-3.5, 30.5)), null, Vector3(.3, .5, .3)); H.spel.geweld.mes_heb = true; H.spel.geweld.mes_uit = true; verder()
		2: if t > 4.0: _gelijk("staan met mes"); eis(_L().mens and L_().mes != null and L_().mes.visible and L_().mes.global_position.distance_to(H.spel.geweld.mes.global_position) < .12, "het mes zit in zijn hand (%.2f m ernaast)" % (L_().mes.global_position.distance_to(H.spel.geweld.mes.global_position) if L_().mes else 9.0)); H.spel.geweld.mes_uit = false; H.spel.geweld.begin(s, "vingers", 0); beeld = 0; G.sfx.door = _hoort; verder()
		3:
			if t > 2.5 and not m.has("a"): m["a"] = 1; eis(H.spel.geweld.werk != null, "de host is bezig"); _gelijk("vingers breken")
			if t > 7.0: eis(beeld > 0, "de gast hoort het (%d geluiden)" % beeld); var b = bij_(); eis(b != null and b.vingers == s.vingers, "dezelfde vingers gebroken %s %s" % [s.vingers, b.vingers if b else null]); H.spel.geweld.stop(); verder()
		4: if t > .8: H.spel.geweld.mes_uit = true; H.spel.geweld.begin(s, "buik", 0); verder()
		5: if t > 2.5: eis(H.spel.geweld.werk != null, "snijden"); _gelijk("snijden"); H.spel.geweld.stop(); H.spel.geweld.mes_uit = false; verder()
		6: if t > 1.0: H.jebbe._start("jab"); verder()
		7: if t > .22: _gelijk("slaan", .30); verder()
		8: if t > 2.0: print("KLAAR  %d goed, %d fout" % [goed, fout]); quit(1 if fout else 0); return true
	return false
func L_(): return G.net.spelers.values()[0]
func _L(): return L_().lijf
func bij_():
	for q in G.buurt.slacht: if q.nid == s.nid: return q
	return null
func _gelijk(wat: String, mx := .12) -> void:
	var me = _L().mens; var j = H.jebbe; var ergst := 0.0
	for i in [4, 7, 10, 13, 16]: ergst = maxf(ergst, (_L().n.global_transform * (me.loc[i] * me.maat)).distance_to(H.houder.global_position + j.jp[i]))
	eis(ergst < mx, "%s: zelfde houding (%.2f m verschil)" % [wat, ergst])
func _hoort(_a, _b, _c, _d) -> void: beeld += 1
