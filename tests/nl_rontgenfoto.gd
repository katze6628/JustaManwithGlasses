extends SceneTree
## Slaat iemand neer en bewaart hoe de rontgenfoto eruitziet
var g; var f := 0; var s; var t := 0.0
func _initialize() -> void: seed(7); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func _process(d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; t += d; g.verkeer.aantal = 0; g.buurt.aantal_l = 0; g.buurt.aantal_f = 0
	if f == 4: g.jebbe.plaats(Vector3(-3.5, 0, 33), 0); g.vorig_p = Vector3.INF; g.env.fog_enabled = false
	if f == 10: RenderingServer.render_loop_enabled = DisplayServer.get_name() == "headless"
	if f == 19: g.jebbe.plaats(Vector3(-3.5, 0, 33), 0); g.vorig_p = Vector3.INF
	if f == 20:
		var w = g.buurt._maak_loper("henk", 5, ""); w.p = Vector2(-3.5, 31.8); w.dir = Vector2(0, 1); g.buurt.lopers.append(w); s = g.spel.geweld.neer(w, Vector3(.2, .4, -1.6))
	if f > 20 and f < 200 and f % 25 == 0 and s.rest > .5: s.klop([2, 1, 5, 13][(f / 25) % 4], 10.0, "stamp", Vector3(0, -1, 0))
	var R = g.spel.rontgen
	if R.t > .0 and R.t < R.duur - 2.2: return false
	if R.t > 0.0 and not has_meta("k"): set_meta("k", f); RenderingServer.render_loop_enabled = true; print("rontgen aan, %d letsels: %s" % [R.merk.size(), R.merk.map(func(q): return q.deel)])
	if has_meta("k") and f > get_meta("k") + 6: if DisplayServer.get_name() != "headless": root.get_texture().get_image().save_png("/tmp/st/rontgen.png")
	if has_meta("k") and f > get_meta("k") + 6: print("KLAAR"); return true
	if f > 1500: print("FOUT  geen rontgen ", g.jebbe.position, s.p, g.jebbe.state, s.letsel.keys(), [s.iss, s.klaar_, s.rest, s.laatst, s.af, s.gebeld, s.bewust, s.teller, s.has_meta("straat"), R.t, s.get_meta("foto", -1), g.verkeer.rijdt, g.spel.film.bezig, g.spel.geweld.werk]); return true
	return false
