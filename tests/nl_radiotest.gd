extends SceneTree
var g; var f := 0; var s := 0; var t := 0.0; var goed := 0; var fout := 0; var w
func eis(ok: bool, wat: String) -> void:
	if ok: goed += 1; print("goed  ", wat)
	else: fout += 1; print("FOUT  ", wat)
func _initialize() -> void: seed(4); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func _process(d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; t += d; var R = g.spel.radio
	if f < 80: return false
	match s:
		0: var l: Array = g.wereld.autos.values(); w = g.verkeer.uit_parkeervak(l[0]); eis(not g.spel.radio.toets(KEY_O), "te voet doet O niets"); g.rijder.instappen(w); R.zet(w, -1); eis(g.rijder.toets(KEY_O) and R.stand(w) >= 0, "O zet hem aan: " + g.rijder.midden.text); s = 1; t = 0.0
		1: if t > 1.0: eis(R.spelers.has(w) and R.spelers[w].playing and R.spelers[w].volume_db > -9.0, "hij speelt"); var a: int = R.stand(w); g.rijder.toets(KEY_L); eis(R.stand(w) == (a + 1) % 6, "L: " + g.rijder.midden.text); s = 2; t = 0.0
		2: if t > 1.0: w.vel = Vector2.ZERO; g.rijder.uitstappen(); s = 3; t = 0.0
		3: if t > 1.5: eis(g.rijder.auto == null and R.spelers.has(w) and R.spelers[w].attenuation_filter_cutoff_hz < 2000.0, "uitgestapt: gedempt verder"); g.rijder.instappen(w); g.rijder.toets(KEY_O); eis(R.stand(w) == -1 and not R.spelers.has(w), "uit"); for i in 6: eis(R._stream(i).get_length() > 40.0, "%s %.0f s" % [R.ZENDER[i][0], R._stream(i).get_length()]); print("KLAAR  %d goed, %d fout" % [goed, fout]); quit(1 if fout else 0); return true
	return false
