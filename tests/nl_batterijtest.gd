extends SceneTree
## De batterij voor de slagerij: staan ze er, zitten ze binnen hun hok, kun je ze vrijlaten?
var g; var f := 0; var goed := 0; var fout := 0
func eis(ok: bool, wat: String) -> void:
	if ok: goed += 1; print("goed  ", wat)
	else: fout += 1; print("FOUT  ", wat)
func _initialize() -> void: seed(4); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func _process(_d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; var B = g.spel.batterij
	if f == 4: g.dag.uur = 14.0; g.dag.loopt = false; g.verkeer.aantal = 0; g.buurt.aantal_f = 0; g.buurt.aantal_l = 0; var p: Vector3 = B.P + Vector3(-1.0, 0, 0); g.wereld.tik(p, true); g.jebbe.plaats(p, -PI / 2); g.vorig_p = Vector3.INF
	if f == 200:
		eis(B.mens.size() == 12, "twaalf mensen"); var uit := 0.0
		for e in B.mens: for i in [0, 2, 4, 5, 8, 11, 12, 13, 14, 15, 16]: var p: Vector3 = e.n.global_transform * (e.m.loc[i] * e.m.maat) - e.n.global_position; uit = maxf(uit, maxf(absf(p.z) - .52, p.y - .80))
		eis(uit < .06, "ze passen in hun hok (%.2f m eruit)" % uit); var w: Array = g.spel._wat(); eis(w.size() and w[0] == "ba_open", "E: %s" % [w]); g.spel.e()
	if f == 260: eis(B.mens.is_empty() and g.buurt.lopers.size() >= 3, "vrij: %d lopen weg" % g.buurt.lopers.size()); print("KLAAR  %d goed, %d fout" % [goed, fout]); quit(1 if fout else 0); return true
	return false
