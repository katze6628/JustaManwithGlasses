extends SceneTree
## Slaan, terugvechten, mes, botten breken, onthoofden, de doek en fietsen stelen: alles echt doorlopen, inclusief ophouden.
var g; var f := 0; var stap := 0; var t := 0.0; var goed := 0; var fout := 0; var in_ := false; var w; var s; var m := {}; var st := Vector2.ZERO
func eis(ok: bool, wat: String) -> void:
	if ok: goed += 1; print("goed  ", wat)
	else: fout += 1; print("FOUT  ", wat)
func _initialize() -> void: seed(int(OS.get_environment("ZAAD")) if OS.has_environment("ZAAD") else 3); g = load("res://" + (OS.get_environment("SCENE") if OS.has_environment("SCENE") else "scenes/open_wereld.tscn")).instantiate(); root.add_child(g)
func verder() -> void: stap += 1; t = 0.0
func tot(ok: bool, wat: String, mx := 8.0) -> bool:
	if ok: eis(true, "%s (%.1f s)" % [wat, t]); verder(); return true
	if t > mx: eis(false, wat); verder(); return true
	return false
func leeg() -> void:
	for x in g.buurt.lopers.duplicate(): x.n.queue_free()
	g.buurt.lopers.clear()
	for x in g.buurt.slacht.duplicate(): x.queue_free()
	g.buurt.slacht.clear()
func loper(n: String, moed := 0.0):
	leeg(); g.spel.schuld.straks.clear(); g.spel.schuld.stil = 0.0; g.spel.schuld.dood.clear(); g.jebbe.clip = {}; if g.jebbe.state != g.Fighter.S.NEER: g.jebbe.zet(g.Fighter.S.VRIJ)
	if g.jebbe.state == g.Fighter.S.NEER: g.jebbe.sta_op()
	g.jebbe.plaats(Vector3(-3.5, 0, 33), 0); g.cy = 0.0; g.vorig_p = Vector3.INF; g.spel.ruzie.ik_hp = 100.0; var x = g.buurt._maak_loper(n, 5, ""); x.p = Vector2(-3.5, 31.9); x.dir = Vector2(0, 1); x.punten = PackedVector2Array([x.p, Vector2(-3.5, 10)]); x.i = 1; x.k = Vector2i(0, 0); g.buurt.lopers.append(x); g.spel.geweld._deel(x).moed = moed; x.v0 = 0.0; x.v = 0.0; g.buurt.geweld_t = 0.0; return x
func _zijn() -> Vector2: return st
func _vast() -> bool: return in_
func ligt():
	return g.buurt.slacht[0] if g.buurt.slacht.size() else null
func kies(deel: String) -> bool:
	g.spel.menu_open()
	for q in g.spel.keuzes: if str(q[0]).to_lower().contains(deel): var c: Callable = q[1]; g.spel._kies([]); c.call(); return true
	g.spel._kies([]); return false
func _process(d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; t += d; var S = g.spel; var W = S.geweld
	if f == 4: g.verkeer.aantal = 0; g.buurt.aantal_f = 0; g.buurt.aantal_l = 0; W.vast = _vast; W.mes_heb = false; W.mes_uit = false; S.fiets.stuur = _zijn; g.nat = 0.0; g.kies_karakter("juan")
	if f < 6: return false
	match stap:
		0: w = loper("mehmet", 1.0); m = {"raak": 0.0}; verder()
		1:
			if t > .4 and not m.has("a"): m.a = 1; eis(W.klik(MOUSE_BUTTON_LEFT), "een klap uitdelen")
			if m.has("a"): tot(W._deel(w).hp < 100.0 and w.deel.gw.st == "duizel", "hij wankelt")
		2: tot(w.deel.gw.st == "vecht", "en vecht terug")
		3: tot(S.ruzie.ik_hp < 99.0, "jij krijgt ook een klap", 12.0)
		4:
			if w in g.buurt.lopers: if g.jebbe.kan_iets() and W.slag == null: W.klik(MOUSE_BUTTON_RIGHT)
			tot(ligt() != null, "genoeg klappen: hij gaat neer", 20.0)
		5: if t > 3.0: s = ligt(); eis(s.letsel.has("neus"), "letsel van het gevecht staat in het rapport"); eis(is_instance_valid(s) and s.position.is_finite() and absf(s.mens.P[0].y) < 1.0, "ligt normaal op de grond"); verder()
		6: w = loper("truus", 0.0); verder()
		7: if t > .3: W.klik(MOUSE_BUTTON_LEFT); verder()
		8: tot(w.deel.has("gw") and w.deel.gw.st == "vlucht", "wie niet durft, vlucht")
		9: tot(not w.deel.has("stuurt") and w.p.distance_to(W.jp()) > 5.0, "en is na een tijdje weer gewoon op straat", 12.0)
		10: w = loper("henk"); W.mes_heb = true; W.toets_k(); W.bang_t = 9.0; eis(W.mes_uit, "mes gepakt met K"); verder()
		11:
			W.bang_t = 9.0
			if t > .3: W.klik(MOUSE_BUTTON_LEFT); verder()
		12: tot(w.deel.has("gw") and w.deel.gw.steek == 1 and w.deel.gw.st == "vlucht", "steek: hij strompelt weg met zijn handen tegen zijn buik")
		13: if tot(ligt() != null, "en zakt verderop in elkaar", 30.0): pass
		14:
			s = ligt()
			if s == null: return true
			s.kracht = .99      # wie hier al sterft, laat Juan overgeven; dat zit in de schuldtest
			if t > 3.5: g.jebbe.plaats(Vector3(s.p.x + .7, 0, s.p.y), PI / 2); g.vorig_p = Vector3.INF; verder()
		15: if t > .3: eis(kies("arm breken"), "arm breken staat in het menu"); in_ = true; verder()
		16: if t > 1.2: in_ = false; eis(W.werk != null and W.werk.v > .1 and W.werk.v < .9, "loslaten zet het stil"); m.v = W.werk.v; verder()
		17: if t > .8: eis(W.werk.v == m.v, "er gebeurt niks zolang je loslaat"); S.e(); eis(W.werk == null and g.jebbe.kan_iets(), "E: ophouden, en je staat weer"); eis(s.mens.armknik[0] == Vector3.ZERO, "arm is nog heel"); kies("arm breken"); in_ = true; verder()
		18: tot(s.mens.armknik[0] != Vector3.ZERO and s.letsel["arm0"].ais == 3 and W.werk == null, "arm gebroken")
		19: if t > .6: in_ = true; eis(kies("vingers"), "vingers staan in het menu"); verder()
		20: tot(s.vingers[0] == 4 and W.werk == null, "vier vingers, een voor een", 12.0)
		21: if t > .6: eis(kies("buik open"), "buik opensnijden kan met mes"); verder()
		22: tot(s.buik_open >= 1.0 and s.sliert.size() == 2 and W.werk == null, "buik open, darmen eruit", 12.0)
		-1: pass
		23: if t > 2.0: eis(s.sliert[0].scale.y > .6, "darmen zakken uit"); eis(s.op_rug() > .2, "hij ligt op zijn rug (%.2f)" % s.op_rug()); eis(kies("hoofd"), "hoofd staat in het menu"); verder()
		24: tot(s.kop_af and W.koppen.size() == 1, "hoofd eraf", 14.0)
		25: if t > 5.0: var k = W.koppen[0]; eis(k.rust > .5 and k.p.y < .4, "het hoofd rolt uit en blijft liggen"); eis(s.dood and s.rapport().contains("Hoofd") or s.rapport().contains("Hals"), "rapport klopt"); eis(not kies("hoofd") and not kies("arm breken"), "geen tweede keer"); in_ = false; var kp: Vector3 = k.p; g.jebbe.plaats(Vector3(kp.x, 0, kp.z + .8), 0); g.cy = 0; g.vorig_p = Vector3.INF; m.kp = kp; verder()
		26: if t > .3: W.klik(MOUSE_BUTTON_RIGHT); verder()
		27: tot(W.koppen[0].p.distance_to(m.kp) > 1.0, "je kunt het wegtrappen")
		28: W.toets_k(); w = loper("mei"); m.g = {"s": null}; W.doek_op(w, func(a, _b): m.g.s = a); in_ = false; verder()
		29: tot(W.doek == null and w in g.buurt.lopers and w.deel.gw.st == "vlucht", "doek losgelaten: ze ontsnapt")
		30: if t > .5: w = loper("mei"); W.doek_op(w, func(a, _b): m.g.s = a); in_ = true; verder()
		31:
			if t > 1.0 and not m.has("dk"): m.dk = 1; eis(g.jebbe.position.distance_to(Vector3(w.p.x, g.jebbe.position.y, w.p.y)) < .6 and w.deel.graai > .3, "worsteling van achteren")
			tot(m.g.s != null and m.g.s.bewust < .5 and g.jebbe.kan_iets(), "na een tijd wordt ze slap", 9.0)
		32: in_ = false; leeg(); g.buurt.aantal_f = 8; verder()
		33:
			for x in g.buurt.fietsers: if x.v < 7.0: m.fw = x; break
			if m.has("fw") and t > 1.0: var x = m.fw; g.jebbe.plaats(Vector3(x.c.x - x.fwd.y * 1.0, 0, x.c.y + x.fwd.x * 1.0), 0); g.vorig_p = Vector3.INF; verder()
			elif t > 60.0: eis(false, "geen fietser gevonden"); return _uit()
		34: eis(S._wat().size() > 0 and S._wat()[0] == "fd_trap", "naast een fietser: E is trappen"); S.e(); verder()
		35: tot(g.buurt.wrakken.size() > 0 and ligt() != null, "van zijn fiets getrapt", 3.0)
		36:
			if g.buurt.wrakken.is_empty(): return _uit()
			var k = g.buurt.wrakken[0]
			if k.rest > .4 or t > 6.0: k.krom = 0.0; leeg(); g.jebbe.plaats(Vector3(k.P[4].x + .3, 0, k.P[4].z), 0); g.vorig_p = Vector3.INF; verder()
		37: if t > .2: eis(S._wat().size() > 0 and S._wat()[0] == "fd_pak", "fiets oppakken kan"); S.e(); eis(S.fiets.rit != null and not g.jebbe.visible, "je zit erop"); m.p0 = W.jp(); st = Vector2(0, 1); verder()
		38:
			if S.fiets.rit == null: eis(t > .5, "gevallen tijdens het fietsen"); verder(); return false
			m.vm = maxf(m.get("vm", 0.0), S.fiets.rit.v)
			if t > 5.0: eis(m.vm > 2.5 and W.jp().distance_to(m.p0) > 4.0, "je fietst: %.0f km/u" % (m.vm * 3.6)); st = Vector2.ZERO; S.fiets.afstappen(); verder()
		39: if t > 1.0: eis(S.fiets.rit == null and g.jebbe.visible and g.buurt.wrakken.size() > 0, "afgestapt, fiets ligt er nog"); verder()
		40: if t > 4.0: eis(not g.jebbe.position.is_equal_approx(Vector3.ZERO) and g.jebbe.kan_iets(), "je kunt weer lopen"); return _uit()
	return false
func _uit() -> bool: print("KLAAR  %d goed, %d fout" % [goed, fout]); var c := ConfigFile.new(); c.save("user://geweld.cfg"); return true
