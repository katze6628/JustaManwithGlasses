extends SceneTree
## De bezorger: komt aanrijden, belt aan, legt het neer, rijdt weg; en het pakje openmaken
var g; var f := 0; var t := 0.0; var st := ""; var goed := 0; var fout := 0; var tijd := {}; var w; var n := 0; var klaar_ := 0; var s := 0; var q
func eis(ok: bool, wat: String) -> void:
	if ok: goed += 1; print("goed  ", wat)
	else: fout += 1; print("FOUT  ", wat)
func _initialize() -> void: seed(int(OS.get_environment("ZAAD")) if OS.has_environment("ZAAD") else 4); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func _process(d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; t += d; var K = g.spel.pakket
	if f == 4: g.dag.uur = 14.0; g.dag.loopt = false; g.dag.weer = 0; g.dag.meteen(); g.jebbe.plaats(Vector3(-3.5, 0, 31), 0); g.vorig_p = Vector3.INF; K.wacht = 1e9
	if f < 60: return false
	if s == 0:
		for i in 30: if K.r == null: K.bestel()
		if K.r: s = 1; t = 0.0; tijd = {}; st = ""; w = K.r.w; print("naar deur ", K.r.d.p, " halt ", w.halt)
		elif t > 30: eis(false, "geen bestelling"); return true
		return false
	for z in K.dozen: z.duur = 1e9
	if s == 1:
		if K.r and K.r.st != st: st = K.r.st; tijd[st] = snappedf(t, .1)
		if K.r == null or t > 170.0:
			print("TIJD ", tijd); eis(tijd.has("weg") and K.r == null, "bezorgd en weer weg"); eis(K.dozen.size() > n, "er ligt een pakje"); n = K.dozen.size(); klaar_ += 1; s = 0; t = 0.0; if K.r: K._stop()
			if klaar_ >= 3: s = 2
		return false
	if s == 2:
		q = K.dozen[0]; var v2: Vector2 = q.p + (q.d.s - q.d.p).normalized() * .9; g.jebbe.plaats(Vector3(v2.x, 0, v2.y), 0); g.vorig_p = Vector3.INF; s = 3; t = 0.0
	elif s == 3 and t > .5:
		var W = g.spel._wat(); print(W, " ", q.p.distance_to(Vector2(g.jebbe.position.x, g.jebbe.position.z))); g.spel.e(); s = 4; t = 0.0
	elif s == 4 and t > 1.0:
		eis(g.spel.keuzes.size() == 2, "openmaken of laten liggen"); if g.spel.keuzes.size(): var c: Callable = g.spel.keuzes[0][1]; g.spel._kies([]); c.call()
		eis(K.dozen.size() == n - 1, "opengemaakt: %s" % g.rijder.midden.text); print("KLAAR  %d goed, %d fout" % [goed, fout]); quit(1 if fout else 0); return true
	return false
