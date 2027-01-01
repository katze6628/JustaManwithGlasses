extends SceneTree
## Geparkeerde auto's met een bestuurder: kan Jebbe aan de bestuurderskant staan om de deur open te trekken?
var g; var f := 0; var gedaan := false
func _initialize() -> void: seed(4); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func _process(_d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1
	if f < 3: return false
	if gedaan: return true
	gedaan = true; g.gepauzeerd = true; g.verkeer.aantal = 0
	var jp := Vector2(g.jebbe.position.x, g.jebbe.position.z)
	var recs := []
	for k in g.wereld.autos.keys(): var rec: Dictionary = g.wereld.autos[k]; if rec.p is Vector3 and Vector2(rec.p.x, rec.p.z).distance_to(jp) < 400.0: recs.append(rec)
	var goed := 0; var fout := 0
	for rec in recs:
		var w = g.verkeer.uit_parkeervak(rec); w.slot = false; w.chauf = Node3D.new(); w.bestuurd = true
		var ri := Vector2(-w.fwd.y, w.fwd.x); var bij: Vector2 = w.midden() - ri * (w.M.W + .52) - w.fwd * (w.M.deur[1] - .28); var b3 := Vector3(bij.x, 0, bij.y)
		var weg: float = g.wereld.duw_stil(b3, .22).distance_to(b3)
		g.roof.bezig = null; g.roof.e(w)
		if g.roof.bezig == w: goed += 1
		else: fout += 1; print("FOUT  auto op %s, blokkade %.2f m, yaw %.2f" % [w.midden(), weg, w.fwd.angle()])
		g.roof.bezig = null; g.verkeer._weg(w)
	print("KLAAR  %d auto's: %d kan de deur open, %d niet" % [recs.size(), goed, fout]); quit(); return true
