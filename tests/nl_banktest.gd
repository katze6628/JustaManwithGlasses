extends SceneTree
## Zitten in het bushokje: buren, jijzelf, en iemand die van de bank springt
var g; var f := 0; var t := 0.0; var stap := 0; var goed := 0; var fout := 0; var l: Array = []
func eis(ok: bool, wat: String) -> void:
	if ok: goed += 1; print("goed  ", wat)
	else: fout += 1; print("FOUT  ", wat)
func verder() -> void: stap += 1; t = 0.0
func _initialize() -> void: seed(3); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func _process(d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; t += d; var X = g.spel.straat
	if f == 4: g.verkeer.aantal = 0; g.dag.uur = 14.0; g.dag.loopt = false; g.dag.weer = 0; g.dag.meteen(); g.jebbe.plaats(Vector3(64, 0, 20), 0); g.vorig_p = Vector3.INF; g.wereld.tik(Vector3(64, 0, 20), true)
	if f < 60: return false
	match stap:
		0: for q in g.buurt.lopers.duplicate(): g.buurt._weg(q)
	if stap == 0: g.wereld.vakken[Vector2i(1, 0)].erase("abri"); X.klok = 0.0; seed(8); g.jebbe.plaats(Vector3(40, 0, 20), 0); g.vorig_p = Vector3.INF; verder()
	elif stap == 1:
		l = g.buurt.lopers.filter(func(w): return w.soort == "zit")
		if l.is_empty() and t > 1.0: g.wereld.vakken[Vector2i(1, 0)].erase("abri"); X.klok = 0.0
		if l.size() >= 2 or t > 12.0: eis(l.size() >= 1, "%d mensen op het bankje" % l.size()); g.jebbe.plaats(Vector3(66.5, 0, 14), 0); g.vorig_p = Vector3.INF; verder()
	elif stap == 2 and t > 1.5:
		var w = l[0]; eis(absf(w.mens.loc[0].y * w.mens.maat - .575 * w.mens.maat) < .06, "zitten op bankhoogte (%.2f m)" % (w.mens.loc[0].y * w.mens.maat)); print("  plek ", w.p, " kijkt ", w.dir)
		var vr: Array = X.plaatsen(Vector2i(1, 0)).filter(func(q): return not X._bezet(q[0])); if vr.is_empty(): g.buurt._weg(l.pop_back()); vr = X.plaatsen(Vector2i(1, 0)).filter(func(q): return not X._bezet(q[0]))
		g.jebbe.plaats(vr[0][0] + vr[0][1] * .6, 0); g.vorig_p = Vector3.INF; verder()
	elif stap == 3 and t > .4: eis(g.spel._wat().size() and g.spel._wat()[0] == "sz_zit", "je kunt erbij gaan zitten: %s" % [g.spel._wat()]); g.spel.e(); verder()
	elif stap == 4 and t > 1.0: eis(X.zit != null and g.jebbe.jp[0].y < .75 and g.jebbe.jp[4].y < 1.45, "je zit (heup op %.2f m, hoofd op %.2f m)" % [g.jebbe.jp[0].y, g.jebbe.jp[4].y]); g.spel.e(); verder()
	elif stap == 5 and t > .8: eis(X.zit == null and g.jebbe.jp[4].y > 1.4, "en staat weer op"); g.spel.geweld.raak_mens(l[0], false, false); verder()
	elif stap == 6 and t > 2.0: eis(l[0].soort == "" and l[0].mens.loc[0].y > .7, "wie geslagen wordt springt op van de bank"); print("KLAAR  %d goed, %d fout" % [goed, fout]); quit(1 if fout else 0); return true
	return false
