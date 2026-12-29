extends SceneTree
## De Beïnvloeder: elke dag een andere krant, bij allebei dezelfde, met wat er gisteren gebeurde en de verkeerde kop
var g; var f := 0; var stap := 0; var t := 0.0; var goed := 0; var fout := 0
func eis(ok: bool, s: String) -> void: goed += int(ok); fout += int(not ok); print("goed  " if ok else "FOUT  ", s)
func _initialize() -> void: seed(4); g = load("res://" + (OS.get_environment("SCENE") if OS.has_environment("SCENE") else "scenes/open_wereld.tscn")).instantiate(); root.add_child(g)
func _process(d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; t += d; var K = g.spel.krant; var P = g.spel.praatjes; g.dag.loopt = false; g.verkeer.aantal = 0; g.buurt.aantal_f = 0; g.buurt.aantal_l = 0
	if f < 60: return false
	match stap:
		0:
			eis(K.editie(5.0, 3) == 2 and K.editie(6.1, 3) == 3, "om zes uur ligt de nieuwe er"); eis(K.datum(0) == "woensdag 7 oktober" and K.datum(30).ends_with("6 november"), K.datum(0) + ", " + K.datum(30)); var gez := {}; var lang := 0.0
			for ed in 40: var u: Dictionary = K.inhoud(ed); gez[u.stuk[0].kop] = 1; eis(u.kort.size() == 4 and u.stuk.size() == 1, "") if u.kort.size() != 4 else null; K.maak(ed); for c in K.blad.get_children(): if c is Label: lang = maxf(lang, c.position.y + c.get_line_count() * c.get_line_height()) if c.position.x > 600.0 else lang
			eis(gez.size() > 9, "veertig dagen, %d verschillende koppen" % gez.size()); eis(lang < 1240.0, "alles past op de pagina: %.0f van 1240" % lang)
			var mis := 0
			for s in K.BERICHT:
				for i in 6:
					P.opnieuw(); g.dag.dag = 6; g.dag.uur = 9.0; P.gebeurt({"a": "feit", "s": s, "d": "juan", "w": ["", "truus", "mehmet"][i % 3], "z": {"henk": true, "anja": false, "mei": true}, "id": 100 + i * 7}); P.feiten[100 + i * 7].t = 6 * 24.0 - 4.0; var u: Dictionary = K.inhoud(6); var x: String = u.stuk[0].kop + u.stuk[0].tekst; if x.contains("{") or not x.contains("kok") and not s in ["fiets"] and u.stuk[0].id == 0: mis += 1; print(x)
					K.maak(6); var e: Label = null; for c in K.blad.get_children(): if c is Label and c.position.x < 600 and c.position.y > 300 and c.position.y < 1090: if c.position.y + c.get_line_count() * c.get_line_height() > 1118.0: mis += 1; print("te lang ", s, i, " ", c.text)
			eis(mis == 0, "elk soort bericht klopt en past"); eis(K.inhoud(7).stuk[0].id == 0, "overmorgen is het oud nieuws")
			g.dag.weer = -1; var tegen := 0; for ed in 20: var u: Dictionary = K.inhoud(ed); tegen += int(u.nat == (u.weer.begins_with("Het blijft droog"))); eis(true, "") if false else null
			eis(tegen == 20 and g.dag.weer == -1 and g.dag.dag == 6, "het weerbericht zit er altijd naast"); g.jebbe.plaats(K.REK[0] + Vector3(.9, 0, 0), 0.0); g.vorig_p = Vector3.INF; stap = 1; t = 0.0
		1: if t > .3: eis(g.spel._wat().size() == 2 and g.spel._wat()[0] == "krant", "krantenrek: %s %s %s" % [g.spel._wat(), K.wat(), g.jebbe.position]); K.lees(); eis(K.open_ and g.spel.toets(KEY_X), "tijdens het lezen doen andere toetsen niets"); g.spel.toets(KEY_E); eis(not K.open_, "E legt hem weg"); print("KLAAR  %d goed, %d fout" % [goed, fout]); return true
	return false
