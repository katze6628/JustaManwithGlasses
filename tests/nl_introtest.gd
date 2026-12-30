extends SceneTree
## Het begin: speelt helemaal af, de eerste keer niet over te slaan, daarna wel, en je wordt wakker waar je hoort
var g; var F; var I; var f := 0; var st := 0; var t := 0.0; var goed := 0; var fout := 0; var thuis := Vector3(7560.3, 0, -961.4); var shots := {}; var zw := 0.0
func eis(ok: bool, wat: String) -> void:
	if ok: goed += 1; print("goed  ", wat)
	else: fout += 1; print("FOUT  ", wat)
func _initialize() -> void: seed(4); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func _process(d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; t += d
	if f == 4: F = g.spel.film; I = load("res://scripts/nl_intro.gd"); DirAccess.remove_absolute(ProjectSettings.globalize_path(I.PAD)); g.dag.uur = 9.0; g.dag.loopt = false; g.verkeer.aantal = 0; g.buurt.aantal_l = 0; g.buurt.aantal_f = 0; g.spel.vera.geweest = true
	if f < 40: t = 0.0; return false
	match st:
		0, 3: g.wereld.tik(thuis, true); g.jebbe.plaats(Vector3(thuis.x, g.Wereld.hoogte(thuis), thuis.z), .4); g.vorig_p = Vector3.INF; I.start(g, st == 3, Vector3.INF); eis(F.bezig and F.naam == "intro", "begint (%d beelden)" % F.S.size()); st += 1; t = 0.0; shots = {}
		1, 4:
			if t > 3.0 and t - d <= 3.0: F.toets(KEY_SPACE); eis(F.bezig, "eerste keer niet over te slaan")
			if F.bezig: shots[F.i] = 1
			if F.bezig and t < 160.0: return false
			eis(not F.bezig and t > 55.0, "duurt %.0f s, %d beelden" % [t, shots.size()]); eis(Vector2(g.jebbe.position.x - thuis.x, g.jebbe.position.z - thuis.z).length() < 1.5 and g.jebbe.visible, "wakker op je eigen plek"); eis(absf(g.dag.uur - 9.0) < .01, "de tijd klopt weer"); eis(not F.waas.visible and F.zwart.color.a < .01 or not F.laag.visible, "beeld is weer helder"); st += 1; t = 0.0
		2, 5:
			if t < 1.0: return false
			I.start(g, st == 5, Vector3.INF); st = 20 + st; t = 0.0
		22, 25:
			if t < 1.5: return false
			F.toets(KEY_SPACE); eis(not F.bezig, "tweede keer wel over te slaan"); eis(Vector2(g.jebbe.position.x - thuis.x, g.jebbe.position.z - thuis.z).length() < 1.5, "ook dan op je plek"); st = 3 if st == 22 else 9
		9: print("KLAAR  %d goed, %d fout" % [goed, fout]); quit(1 if fout else 0); return true
	return false
