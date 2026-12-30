extends SceneTree
## Autosloperij: leeg, persen, iemand eruit halen, stoppen, en doorgaan
var g; var f := 0; var s := 0; var t := 0.0; var goed := 0; var fout := 0; var a; var geld := 0.0; var n := ""
func eis(ok: bool, wat: String) -> void:
	if ok: goed += 1; print("goed  ", wat)
	else: fout += 1; print("FOUT  ", wat)
func ga(p: Vector3) -> void: g.jebbe.plaats(Vector3(p.x, g.Wereld.hoogte(p), p.z), PI / 2); g.vorig_p = Vector3.INF; g.cy = PI
func verder() -> void: s += 1; t = 0.0
func auto_(klem: String):
	var w = g.verkeer.uit_parkeervak(g.wereld.autos.values()[0]); var P: Vector3 = g.spel.sloop.PERS; w.pos = Vector2(P.x, P.z); w.fwd = Vector2(1, 0); w.vel = Vector2.ZERO; g.verkeer.botsen._na(w); w.set_meta("klem", klem); return w
func _initialize() -> void: seed(4); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func _process(d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; t += d; var S = g.spel.sloop
	if f == 4: g.dag.uur = 14.0; g.dag.loopt = false; g.dag.weer = 0; g.dag.meteen(); g.verkeer.aantal = 0; g.buurt.aantal_l = 0; g.buurt.aantal_f = 0; g.spel.oma.wacht = 1e9; g.spel.pakket.wacht = 1e9; g.wereld.tik(S.HENDEL, true); ga(S.HENDEL + Vector3(-.2, 0, .9))
	if f < 60: return false
	match s:
		0: if t > 3.0: eis(S.kast != null, "de pers staat er"); var W: Array = g.spel._wat(); eis(W.size() and W[0] == "sp_hendel", "E: %s" % [W]); g.spel.e(); eis(S.w == null, "leeg persen kan niet"); verder()
		1: a = auto_(""); a.kleur = Color(.5, .03, .03); verder()
		2: if t > .5: g.spel.e(); eis(S.w == a and S.aan, "de pers loopt"); eis(not a in g.verkeer.wagens, "auto is van de pers"); geld = g.spel.oma.geld; verder()
		3: if S.w == null or t > 40.0: eis(S.w == null and S.blokken.size() == 1, "een blokje na %.0f s" % t); eis(g.spel.oma.geld > geld, "geld: %.0f" % g.spel.oma.geld); verder()
		4: if t > 9.0: eis(S.p < .01, "de pers is weer open"); n = "bram"; a = auto_(n); verder()
		5: if t > .5: g.spel.e(); eis(S.wie == n and S.m != null, "Bram zit erin"); verder()
		6: if S.p > .24: g.spel.e(); eis(not S.aan and S.wie == "", "gestopt op %.2f" % S.p); eis(g.buurt.lopers.any(func(q): return q.mens.naam == n), "hij is eruit"); eis(not S.dood, "en leeft"); verder()
		7: if t > 3.0: g.spel.e(); eis(S.aan, "verder persen kan"); verder()
		8: if S.w == null or t > 40.0: eis(S.blokken.size() == 2, "tweede blokje"); verder()
		9: if t > 9.0: n = "kees"; a = auto_(n); verder()
		10: if t > .5: g.spel.e(); verder()
		11: if S.dood or t > 40.0: eis(S.dood, "te laat op %.2f" % S.p); verder()
		12: if S.w == null or t > 40.0: eis(S.blokken.size() == 3 and S.straal.is_empty(), "derde blokje"); verder()
		13: if t > 9.0: eis(g.spel.schuld.dood.has(n), "Kees telt als dood"); eis(g.cam.current, "camera terug bij jou"); print("KLAAR  %d goed, %d fout" % [goed, fout]); quit(1 if fout else 0); return true
	return false
