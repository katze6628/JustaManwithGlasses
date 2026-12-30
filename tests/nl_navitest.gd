extends SceneTree
## Navigatie: echte adressen vinden, een route over de wegen, rijden zonder te verdwalen, en de aanwijzingen kloppen
var g; var N; var K; var f := 0; var st := 0; var t := 0.0; var goed := 0; var fout := 0; var w; var s := 0.0; var gez := {}
func eis(ok: bool, wat: String) -> void:
	if ok: goed += 1; print("goed  ", wat)
	else: fout += 1; print("FOUT  ", wat)
func eerste(q: String) -> String: var l: Array = N.zoek(q); return "%s | %s" % [l[0][0], l[0][1]] if l.size() else "-"
func _initialize() -> void: seed(4); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func _process(d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; t += d
	if f == 4: N = g.spel.navi; K = g.spel.kaart; g.dag.uur = 13.0; g.dag.loopt = false; g.verkeer.aantal = 0; g.buurt.aantal_l = 0; g.buurt.aantal_f = 0; g.spel.vera.geweest = true; g.spel.oma.wacht = 1e9
	if f < 40 or not N.klaar and f < 2000: return false
	match st:
		0:
			eis(N.klaar and N.N > 50000, "%d adressen, %d straten" % [N.N, N.straat.size()]); for q in [["Oudestraat 212", "Oudestraat 212 | 8261 CA Kampfen"], ["8261CA 212", "Oudestraat 212 | 8261 CA Kampfen"], ["oudestraat 212a", "Oudestraat 212A | 8261 CA Kampfen"], ["Diezerstr", "Diezerstraat"], ["8261", "Kampfen"]]: var u := eerste(q[0]); eis(u.contains(q[1]), "%s  ->  %s" % [q[0], u])
			eis(N.zoek("Bestaatnietstraat 4").is_empty(), "onzin geeft niets"); eis(not N.straat.any(func(q): return q[1] in ["Kampen", "Zwolle", "IJsselmuiden"]), "plaatsnamen zijn anders"); eis(N.straat.any(func(q): return q[0] == "IJsselkade"), "straatnamen zijn echt")
			var p: Vector2 = N.zoek("Oudestraat 212")[0][2]; g.spel.reis(Vector3(p.x, 0, p.y)); var u: Array = N.zoek("Station"); st = 1; t = 0.0
		1:
			if t < 1.0: return false
			K.open(true); K.zoom = 1.0; var z: Array = N.zoek("Burgemeester Van Engelenweg"); z = z if z.size() else N.zoek("Dorpsweg"); N.naar(z[0][2], z[0][0]); eis(N.weg.size() > 10 and N.lengte > 500.0, "route van %d m met %d aanwijzingen naar %s" % [N.lengte, N.acties.size(), N.naam]); var spr := 0.0
			for i in N.weg.size() - 1: spr = maxf(spr, N.weg[i].distance_to(N.weg[i + 1]))
			eis(spr < 60.0, "route zonder gaten (%.0f m)" % spr); var m := 0; for a in N.acties: m += 1 if a[1] != "er" and a[2] == "" else 0
			K.zoom = 8.0; K.mid = K.ik(); K.queue_redraw(); eis(N.acties[-1][1] == "er", "eindigt bij het doel"); st = 2; t = 0.0
		2:
			if t < 1.0: return false
			K.open(false); w = g.verkeer.uit_parkeervak({"p": Vector3(N.weg[0].x, 0, N.weg[0].y), "yaw": 0.0, "t": 0, "c": Color(.3, .03, .03), "k": 2, "nodes": [], "v": {"d": []}, "box": AABB()}); g.rijder.instappen(w); s = 0.0; st = 3; t = 0.0
		3:      # de auto langs de route schuiven alsof hij rijdt
			if t < 2.0: return false
			s += d * 14.0; var u := 0.0; var p: Vector2 = N.weg[-1] if N.weg.size() else Vector2.ZERO
			if N.doel == Vector2.INF: eis(s > 400.0 and gez.size() >= 2, "aangekomen na %d m, aanwijzingen: %s" % [s, gez.keys()]); st = 4; return false
			for i in N.weg.size() - 1:
				var e: float = N.weg[i].distance_to(N.weg[i + 1]); if u + e >= s: p = N.weg[i].lerp(N.weg[i + 1], (s - u) / maxf(e, .01)); var ri: Vector2 = (N.weg[i + 1] - N.weg[i]).normalized(); w.fwd = ri; w.vel = ri * 14.0; break
				u += e
			w.pos = p; g.jebbe.position = Vector3(p.x, g.jebbe.position.y, p.y); g.vorig_p = Vector3.INF
			if N.acties.size(): gez[N.acties[N.ai][1]] = 1
			if t > 400.0: eis(false, "komt nooit aan, nog %d m" % N.over); st = 4
		4: print("KLAAR  %d goed, %d fout" % [goed, fout]); quit(1 if fout else 0); return true
	return false
