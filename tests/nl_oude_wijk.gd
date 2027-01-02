extends SceneTree
## De oude wijk (ten westen van x = 3870) wordt niet gebouwd en is ook in de verte weg.
var g; var f := 0; var fout := 0; var goed := 0
func eis(ok: bool, naam: String) -> void:
	if ok: goed += 1; print("GOED  " + naam)
	else: fout += 1; print("FOUT  " + naam)
func _initialize() -> void: seed(4); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func _process(_d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1
	if f < 30: return false
	var w = g.wereld; var n := 0
	for k in w.vakken.keys(): if k.x * w.CX <= 3870.0: n += 1; print("VAK ", k, " soort ", w.soort(k.x, k.y))
	eis(n == 0, "geen vak van de oude wijk gebouwd (%d)" % n)
	var aantal := 0
	for s in w.verte.mm: aantal += w.verte.mm[s].multimesh.instance_count
	eis(aantal == 0, "de verte toont geen oude wijk (%d)" % aantal)
	print("KLAAR  %d goed, %d fout" % [goed, fout]); quit(); return true
