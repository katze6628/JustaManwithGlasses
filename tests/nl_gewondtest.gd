extends SceneTree
## Van klap tot gips: pas als je weg bent, daarna erover praten, blijven zitten bij plassen en vallen.
var g; var f := 0; var t := 0.0; var stap := 0; var goed := 0; var fout := 0; var w; var s; var m := {}
func eis(ok: bool, wat: String) -> void:
	if ok: goed += 1; print("goed  ", wat)
	else: fout += 1; print("FOUT  ", wat)
func verder() -> void: stap += 1; t = 0.0; m = {}
func bij(p: Vector2) -> void: g.jebbe.plaats(Vector3(p.x, 0, p.y), 0); g.vorig_p = Vector3.INF; g.cy = 0.0
func mens(n: String, p: Vector2):
	var q = g.buurt._maak_loper(n, 5, ""); q.p = p; q.dir = Vector2(0, 1); q.vast = true; q.deel["nat_t"] = 1e9; g.buurt.lopers.append(q); g.buurt._houding(q, .016); return q
func leeg() -> void:
	for q in g.buurt.lopers.duplicate(): g.buurt._weg(q)
	for q in g.buurt.slacht.duplicate(): g.buurt.slacht.erase(q); q.queue_free()
func _initialize() -> void: seed(4); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func _process(d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; t += d; var S = g.spel; var H = S.herstel; var V = S.verhaal
	if f == 4: g.verkeer.aantal = 0; bij(Vector2(-3.5, 33)); S.leven.set_process(false)
	if f < 30: return false
	g.buurt.aantal_l = 0; g.buurt.aantal_f = 0; g.dag.loopt = false
	match stap:
		0: leeg(); w = mens("henk", Vector2(-3.5, 31.8)); H.straks = {}; H.l = {}; H.erbij("henk", {"been": 1, "beenk": 1, "c": "auto", "d": "jebbe", "zag": false}); verder()
		1: if t > 3.0: eis(not H.gewond("henk") and w.deel.get("hsw", []).is_empty(), "zolang je erbij staat komt er geen gips uit de lucht vallen"); leeg(); bij(Vector2(300, 58)); g.wereld.tik(Vector3(300, 0, 58), true); verder()
		2:
			if t > 2.5: eis(H.gewond("henk"), "ben je ver weg, dan is hij intussen verzorgd"); bij(Vector2(-3.5, 33)); g.wereld.tik(Vector3(-3.5, 0, 33), true); w = mens("henk", Vector2(-3.5, 31.8)); verder()
		3:
			if t > .5: eis(w.deel.hsn.has("kruk0") and w.deel.hsn.been.is_visible_in_tree(), "hij loopt met krukken en gips"); eis(S._wat()[0] == "vh_vraag", "je kunt vragen wat er gebeurd is: %s" % [S._wat()]); S.e(); verder()
		4:
			if S.keuzes.size(): eis(t > 15.0, "hij vertelt het hele verhaal (%.0f s)" % t); eis(S.keuzes.size() == 3, "hij weet niet dat jij het was; je kunt het zeggen"); S.keuzes[1][1].call(); S._kies([]); eis(H.l.henk.zag == true, "nu weet hij het wel"); verder()
			elif t > 60.0: eis(false, "het verhaal komt af"); verder()
		5: if t > 1.0: leeg(); H.l.henk.erase("verteld"); w = mens("henk", Vector2(-3.5, 31.8)); verder()
		6: if t > .5: S.e(); eis(V.rij.size() == 3 and V.rij[0][0] == "echt_henk_jij", "nu herkent hij je en zegt wat het hem kost"); verder()
		7: if S.keuzes.size() or t > 40.0: eis(S.keuzes.size() == 3, "je kunt sorry zeggen (%.0f s)" % t); S.keuzes[0][1].call(); S._kies([]); eis(not w.deel.has("stuurt"), "daarna loopt hij verder"); verder()
		8:
			if t > .5 and not m.has("k"): m["k"] = 1; S.meld("film", {"n": "nat", "kar": ["jebbe"], "wie": "henk", "p": w.p, "dir": w.dir, "kl": w.n.get_meta("kleding"), "hsv": w.deel.hsw}); eis(S.film.bezig and S.film.m.has("lap") and S.film.m.lap.deel.hsn.has("been"), "ook in het plasfilmpje zit het gips erop")
			if m.has("k") and not S.film.bezig: eis(is_instance_valid(w.n) and w.n.visible and is_instance_valid(w.deel.hsn.been) and w.deel.hsn.has("kruk1"), "na het plassen heeft hij zijn krukken en gips nog"); verder()
		9: if t > 1.0: bij(w.p + Vector2(0, 1)); s = S.geweld.neer(w, Vector3(0, .3, -1)); verder()
		10:
			if t > 2.5: eis(s.has_meta("lap") and s.get_meta("lap").deel.hsn.been.is_visible_in_tree(), "op de grond zit het gips er nog om"); var c = s.get_meta("krukken"); eis(c.size() == 2 and c[0].global_position.y < .3 and c[0].global_position.distance_to(s.position) < 3.0, "zijn krukken liggen naast hem"); var a: Vector3 = s.get_meta("lap").deel.hsn.been.global_position; eis(a.distance_to(s.mens.P[13]) < .3, "het gips zit om zijn been (%.2f m)" % a.distance_to(s.mens.P[13])); s.iss = 1; s.dood = false; s.bewust = 1.0; g.roof._sta_op(s); verder()
		11: if t > 5.0: var l: Array = g.buurt.lopers.filter(func(q): return q.mens.naam == "henk"); eis(l.size() == 1 and l[0].deel.hsn.has("kruk0"), "staat hij op, dan loopt hij weer op krukken"); verder()
		12: print("KLAAR  %d goed, %d fout" % [goed, fout]); quit(1 if fout else 0); return true
	return false
