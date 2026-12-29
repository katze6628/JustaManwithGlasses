extends SceneTree
## Geparkeerde auto's instappen en gas geven, vooruit en achteruit: geen enkele mag verspringen
var g; var f := 0; var l := []; var i := 0; var t := 0.0; var w; var vp := Vector2.ZERO; var fout := 0; var mx := 0.0; var gem := {}; var rd := 0.0
func _initialize() -> void: seed(4); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func _process(d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; t += d
	if f == 4: g.verkeer.aantal = 0; g.buurt.aantal_l = 0; g.buurt.aantal_f = 0; g.dag.loopt = false
	if f < 80: return false
	if l.is_empty() and i == 0: l = g.wereld.autos.values(); l.sort_custom(func(a, b): return a.p.distance_to(g.jebbe.position) < b.p.distance_to(g.jebbe.position)); l = l.slice(0, 40); print("auto's ", l.size())
	if w == null:
		if i >= l.size(): print("KLAAR  %d auto's, %d fout, hoogste sprong %.2f m, gereden %.1f m" % [i, fout, mx, rd]); quit(1 if fout else 0); return true
		w = g.verkeer.uit_parkeervak(l[i]); vp = w.pos; g.rijder.instappen(w); t = 0.0; return false
	rd += w.pos.distance_to(vp); var s: float = w.pos.distance_to(vp) - w.vel.length() * d; mx = maxf(mx, s); if s > .12 and not gem.has(i): gem[i] = 1; fout += 1; print("FOUT auto %d type %d op %s springt %.2f m na %.2f s, snelheid %.1f" % [i, w.t, vp, s, t, w.vel.length()])
	vp = w.pos; if t > .3 and w.vel.length() < 5.0: w.vel += w.fwd * (1.0 if i % 2 == 0 else -1.0) * 9.0 * d
	if t > 2.5: w.speler = false; g.rijder.auto = null; g.verkeer.rijdt = null; g.jebbe.visible = true; g.verkeer._weg(w); w = null; i += 1
	return false
