extends SceneTree
## Een praatje maken met een buur, en uitschelden
var g; var f := 0; var t := 0.0; var stap := 0; var goed := 0; var fout := 0; var a; var m := {}
func eis(ok: bool, wat: String) -> void:
	if ok: goed += 1; print("goed  ", wat)
	else: fout += 1; print("FOUT  ", wat)
func verder() -> void: stap += 1; t = 0.0; m = {}
func bij(p: Vector2) -> void: g.jebbe.plaats(Vector3(p.x, 0, p.y), 0); g.vorig_p = Vector3.INF; g.cy = 0.0
func leeg() -> void: for q in g.buurt.lopers.duplicate(): g.buurt._weg(q)
func mens(n: String, p: Vector2):
	var q = g.buurt._maak_loper(n, 5, ""); q.p = p; q.dir = Vector2(0, 1); q.k = Vector2i.ZERO; q.punten = PackedVector2Array([p, p + Vector2(0, 20), p + Vector2(0, 40)]); q.i = 1; q.plan = {"van": [q.k, 1, 1]}; q.v = 1.0; q.deel["tel_na"] = 1e9; g.buurt.lopers.append(q); return q
func kies(k: String) -> bool:
	for q in g.spel.keuzes: if str(q[0]).begins_with(k): var c: Callable = q[1]; g.spel._kies([]); c.call(); return true
	return false
func _initialize() -> void: seed(4); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func _process(d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; t += d; var S = g.spel; var B = S.buur
	if f == 4: g.verkeer.aantal = 0; g.dag.uur = 14.0; g.dag.loopt = false; g.dag.weer = 0; g.dag.meteen()
	if f < 40: return false
	g.buurt.aantal_l = 0; g.buurt.aantal_f = 0
	match stap:
		0: leeg(); bij(Vector2(-3.5, 31.5)); a = mens("truus", Vector2(-3.5, 30.2)); verder()
		1: if t > .3: eis(S._wat().size() and S._wat()[0] == "bu_praat", "je kunt een praatje maken: %s" % [S._wat()]); S.e(); verder()
		2: if S.keuzes.size() or t > 8: eis(S.keuzes.size() == 7, "zes onderwerpen en doei"); eis(kies("Hoe gaat"), "hoe gaat het?"); verder()
		3: if S.keuzes.size() or t > 20: eis(S.keuzes.size() == 6 and t > 2.0, "ze geeft antwoord (%.1f s)" % t); kies("Waar gaat"); verder()
		4: if S.keuzes.size() or t > 20: eis(S.keuzes.size() == 5, "en vertelt waar ze heen gaat"); kies("Doei"); verder()
		5: if t > 10.0: eis(not a.deel.has("stuurt") and a.v > .4 and B.w == null, "daarna loopt ze verder (%.1f m/s) %s stil %.1f p %s jij %s" % [a.v, a.deel, a.stil, a.p, g.jebbe.position]); leeg(); bij(Vector2(-3.5, 31.5)); a = mens("daan", Vector2(-3.5, 30.2)); seed(int(OS.get_environment("ZAAD")) if OS.has_environment("ZAAD") else 1); verder()
		6: if t > .3: S.e(); verder()
		7: if S.keuzes.size() or t > 8: eis(kies("Iets lelijks"), "je kunt iets lelijks zeggen"); m["ja"] = 1; stap = 8; t = 0.0
		8:
			if m.ja == 1 and S.keuzes.size(): eis(S.keuzes.size() == 4, "drie lelijke dingen en toch maar niet"); m.ja = 2; var c: Callable = S.keuzes[0][1]; S._kies([]); c.call()
			if t > 12.0: eis(a.deel.has("gw") or not a.deel.has("stuurt") or S.keuzes.any(func(q): return str(q[0]).contains("orry")), "uitgescholden: %s" % ("hij pikt het niet en komt op je af" if a.deel.has("gw") else "je kunt nog sorry zeggen" if S.keuzes.size() else "hij loopt weg")); eis(B.mening.get("daan", 0.0) <= -.5, "en hij onthoudt het"); S._kies([]); verder()
		9: leeg(); bij(Vector2(-3.5, 31.5)); a = g.buurt._maak_loper("anja", 5, "hond"); a.p = Vector2(-3.5, 28.5); a.dir = Vector2(0, 1); a.k = Vector2i.ZERO; a.punten = PackedVector2Array([a.p, a.p + Vector2(0, 20)]); a.i = 1; a.plan = {"van": [a.k, 1, 1]}; a.v = 0.0; a.v0 = .5; a.deel["tel_na"] = 1e9; g.buurt.lopers.append(a); verder()
		10: if t > .4 and S._wat().size() and S._wat()[0] == "bu_aai" or t > 9.0: eis(S._wat().size() and S._wat()[0] == "bu_aai", "de hond komt langs en je kunt hem aaien: %s" % [S._wat()]); S.e(); verder()
		11: if t > 2.0: eis(a.hond.aai > .9 and a.hond.p.distance_to(Vector2(g.jebbe.position.x, g.jebbe.position.z)) < 1.0, "hij gaat voor je zitten (%.2f m)" % a.hond.p.distance_to(Vector2(g.jebbe.position.x, g.jebbe.position.z))); verder()
		12: if S.keuzes.size() or t > 12.0: eis(S.keuzes.size() == 7, "de baas zegt iets en je kunt verder praten"); kies("Doei"); verder()
		13: if t > 6.0: eis(a.hond.aai < .1, "en de hond gaat weer mee"); verder()
		14: print("KLAAR  %d goed, %d fout" % [goed, fout]); quit(1 if fout else 0); return true
	return false
