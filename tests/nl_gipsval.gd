extends SceneTree
## Iemand met gips en krukken neerslaan: glijdt hij weg? Vergeleken met iemand zonder.
var g; var f := 0; var t := 0.0; var w; var s; var i := 0; var mx := 0.0; var p0 := Vector2.ZERO; var kl := 0; var fout := 0; var pr := Vector2.ZERO; var glij := 0.0; var buf := []; var N := int(OS.get_environment("N")) if OS.has_environment("N") else 8; var gevallen := 0.0
const WIE := [["henk", ""], ["henk", "been"], ["sanne", "been"], ["mehmet", "arm"], ["daan", "been"], ["mei", "romp"], ["mehmet", ""], ["naomi", "been"]]
func _initialize() -> void: seed(int(OS.get_environment("ZAAD")) if OS.has_environment("ZAAD") else 4); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func _process(d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; t += d; var S = g.spel
	if f == 4: g.verkeer.aantal = 0; g.jebbe.plaats(Vector3(-3.5, 0, 33), 0); g.vorig_p = Vector3.INF
	if f < 30: return false
	g.buurt.aantal_l = 0; g.buurt.aantal_f = 0
	if w == null and s == null:
		for q in g.buurt.lopers.duplicate(): g.buurt._weg(q)
		for q in g.buurt.slacht.duplicate(): g.buurt.slacht.erase(q); q.queue_free()
		if i >= N: print("KLAAR %d fout" % fout); return true
		S.herstel.l = {}; if WIE[i % 8][1] != "": S.herstel.erbij(WIE[i % 8][0], {WIE[i % 8][1]: 1, WIE[i % 8][1] + "k": 1}); if S.herstel.has_method("meteen"): S.herstel.meteen()
		w = g.buurt._maak_loper(WIE[i % 8][0], 5, ""); w.p = Vector2(-3.5, 31.8); w.dir = Vector2(0, 1); w.vast = true; g.buurt.lopers.append(w); t = 0.0; kl = 0; mx = 0.0; glij = 0.0; g.jebbe.plaats(Vector3(-3.5, 0, 33), 0); g.vorig_p = Vector3.INF
	elif s == null:
		if t > .6 and w in g.buurt.lopers and fmod(t, .5) < d:
			g.jebbe.plaats(Vector3(w.p.x, 0, w.p.y + .95), 0); g.vorig_p = Vector3.INF; p0 = w.p; S.geweld.raak_mens(w, true, false); kl += 1
		if g.buurt.slacht.size(): s = g.buurt.slacht[0]; w = null; t = 0.0; pr = s.p
	else:
		if t > 1.6: glij += s.p.distance_to(pr)
		elif t > 1.5: gevallen = s.p.distance_to(p0)
		if OS.has_environment("KIJK") and fmod(t, .4) < d: buf.append("  t %.1f p %s heup %.2f hals %.2f hoofd %.2f knie %.2f %.2f voet %.2f %.2f hand %.2f %.2f snel %.2f traag %.2f rest %.2f laatst %.1f grond %.2f trek %d neg %s" % [t, s.p, s.mens.P[0].y, s.mens.P[1].y, s.mens.P[2].y, s.mens.P[10].y, s.mens.P[13].y, s.mens.P[11].y, s.mens.P[14].y, s.mens.P[5].y, s.mens.P[8].y, s.snel_, s.traag_t, s.rest, s.laatst, s._grond(s.mens.P[0]), s.trek.size(), s.negeer != null])
		pr = s.p; mx = maxf(mx, s.p.distance_to(p0))
		if t > 5.0:
			var ok: bool = mx < 1.95 and glij < .25; fout += int(not ok); if not ok: for q in buf: print(q)
			buf.clear(); print("%s %s %-5s klappen %d  uiterste %.2f m  na 1,6 s nog %.2f m gegleden  stijf %s" % ["goed " if ok else "FOUT ", WIE[i % 8][0], WIE[i % 8][1], kl, mx, glij, s.stijf]); s = null; w = null; i += 1
	return false
