extends SceneTree
## Autosloperij met zijn tweeën: ziet de gast hetzelfde blokje?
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
func zet(g, p: Vector3, y := 0.0) -> void: g.wereld.tik(p, true); p.y = g.Wereld.hoogte(p); g.jebbe.plaats(p, y); g.cy = y; g.vorig_p = Vector3.INF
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
		for w in [H, G]: w.verkeer.aantal = 0; w.buurt.aantal_l = 0; w.buurt.aantal_f = 0; w.nat = 0.0; w.net.mij = w.name; w.spel.geweld.vast = _vast; w.dag.uur = 13.0
		H.kies_karakter("jebbe"); G.kies_karakter("juan"); H.net.host(); zet(H, (H.spel.sloop.O + Vector3(17.9, 0, 4.4))); zet(G, (H.spel.sloop.O + Vector3(15.0, 0, 5.0)))
	if f == 8: G.net.verbind("127.0.0.1")
	if f < 12: return false
	match stap:
		0:
			if H.net.spelers.size() and G.net.spelers.size() and H.net.spelers.values()[0].klaar and G.net.spelers.values()[0].klaar: verder()
			elif f > 3000: print("FOUT geen verbinding"); return true
		1:
			if t > 3.0:
				eis(H.spel.sloop.kast != null and G.spel.sloop.kast != null, "de pers staat er bij allebei"); s = H.verkeer.uit_parkeervak(H.wereld.autos.values()[0]); s.pos = Vector2(H.spel.sloop.PERS.x, H.spel.sloop.PERS.z); s.fwd = Vector2(1, 0); H.verkeer.botsen._na(s); s.set_meta("klem", "kees"); verder()
		2:
			var b = null
			for w in G.verkeer.wagens: if w.net_id == s.net_id and s.net_id: b = w
			if t > 1.5: eis(b != null and b.pos.distance_to(s.pos) < .3, "de gast ziet de auto in de pers"); H.spel.sloop.haal(); verder()
		3: if t > 1.0: eis(G.spel.sloop.w != null and G.spel.sloop.wie == "kees", "bij de gast loopt de pers ook, met Kees"); G.spel.sloop.haal(); verder()
		4: if t > 1.0: eis(not H.spel.sloop.aan and not G.spel.sloop.aan, "de gast kan hem stoppen"); eis(H.buurt.lopers.filter(func(q): return q.mens.naam == "kees").size() + G.buurt.lopers.filter(func(q): return q.mens.naam == "kees" and q.baas == 0).size() == 1, "Kees komt er één keer uit"); H.spel.sloop.haal(); verder()
		5: if H.spel.sloop.w == null and G.spel.sloop.w == null and t > 4.0 or t > 40.0: eis(H.spel.sloop.blokken.size() == 1 and G.spel.sloop.blokken.size() == 1, "allebei een blokje"); eis(not G.verkeer.wagens.any(func(w): return w.net_id == s.net_id), "de auto is bij de gast weg"); print("KLAAR  %d goed, %d fout" % [goed, fout]); quit(1 if fout else 0); return true
	return false
