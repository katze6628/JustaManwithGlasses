extends SceneTree
## Het draaiorgel: speelt overdag, de man staat ernaast, een euro geven, ertegenaan schoppen, 's avonds stil
var g; var f := 0; var t := 0.0; var s := 0; var goed := 0; var fout := 0
func eis(ok: bool, wat: String) -> void:
	if ok: goed += 1; print("goed  ", wat)
	else: fout += 1; print("FOUT  ", wat)
func ga(p: Vector2, y: float) -> void: g.jebbe.plaats(Vector3(p.x, 0, p.y), y); g.vorig_p = Vector3.INF; g.cy = y; s += 1; t = 0.0
func _initialize() -> void: seed(4); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func _process(d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; t += d; var O = g.spel.orgel
	if f == 4: g.dag.uur = 13.0; g.dag.loopt = false; g.dag.weer = 0; g.dag.meteen(); g.verkeer.aantal = 0
	if f < 40: return false
	match s:
		0: ga(Vector2(41, 20), 0)
		1:
			if t < 4.0: return false
			eis(O.kast != null and O.speelt, "het orgel staat er en speelt"); eis(O.man != null, "de man staat ernaast")
			if O.man == null: quit(1); return true
			ga(O.man.p + Vector2(1.6, 0), PI / 2)
		2: if t > 1.0: eis(g.spel._wat().size() and g.spel._wat()[0] == "or_geef", "E: %s" % [g.spel._wat()]); g.spel.e(); eis(g.rijder.midden.text.contains("Dank"), g.rijder.midden.text); ga(Vector2(O.P.x + 1.25, O.P.z), PI / 2)
		3: if t > 1.0: eis(g.spel.klik(MOUSE_BUTTON_RIGHT), "schop"); s += 1; t = 0.0
		4: if t > 1.0: eis(O.ziek > 3.0 and O.gl.pitch_scale < .95, "het liedje raakt van slag (%.2f)" % O.gl.pitch_scale); s += 1; t = 0.0
		5: if t > 7.0: eis(absf(O.gl.pitch_scale - 1.0) < .01, "en komt weer bij"); g.dag.uur = 22.0; s += 1; t = 0.0
		6: if t > 4.0: eis(not O.speelt and not O.gl.playing, "'s avonds is het stil"); print("KLAAR  %d goed, %d fout" % [goed, fout]); quit(1 if fout else 0); return true
	return false
