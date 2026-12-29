extends SceneTree
## Kliko's en fietsen: omschoppen, dominostenen, omverrijden, rechtop zetten
var g; var f := 0; var t := 0.0; var stap := 0; var goed := 0; var fout := 0; var q; var rij: Array = []; var w; var st := {}
func eis(ok: bool, wat: String) -> void:
	if ok: goed += 1; print("goed  ", wat)
	else: fout += 1; print("FOUT  ", wat)
func verder() -> void: stap += 1; t = 0.0
func alle(s: String) -> Array:
	var l: Array = []
	for k in g.wereld.vakken: for x in g.wereld.vakken[k].get("los", []): if x.get_meta("los") == s and not x.has_meta("st"): l.append(x)
	l.sort_custom(func(a, b): return a.global_position.length() < b.global_position.length()); return l
func bij(p: Vector3, yaw: float) -> void: g.jebbe.plaats(Vector3(p.x, 0, p.z), yaw); g.vorig_p = Vector3.INF; g.cy = yaw
func _initialize() -> void: seed(4); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func _process(d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; t += d; var S = g.spel
	if f == 4: g.verkeer.aantal = 0; g.buurt.aantal_l = 0; g.buurt.aantal_f = 0; g.dag.uur = 14.0; g.dag.loopt = false
	if f < 40: return false
	match stap:
		0:
			var l := alle("kliko")
			for x in l:
				var b: Array = l.filter(func(o): return o != x and o.global_position.distance_to(x.global_position) < .8)
				if b.size() == 1: 
					q = x; rij = [x, b[0]]
					while true:
						var v = null
						for z in l: if not z in rij and z.global_position.distance_to(rij[-1].global_position) < .8: v = z
						if v == null: break
						rij.append(v)
				if q: break
			if q == null: eis(false, "geen rijtje kliko's"); quit(1); return true
			var ri: Vector3 = (rij[1].global_position - q.global_position).normalized(); bij(q.global_position - ri * .85, atan2(-ri.x, -ri.z)); print("rijtje van ", rij.size(), " bij ", q.global_position); verder()
		1: if t > .6: eis(S.klik(MOUSE_BUTTON_RIGHT), "schop tegen de kliko"); verder()
		2: if t > 3.5: eis(q.get_meta("st", 0) == 3, "hij ligt (%s, rechtop %.2f)" % [q.get_meta("st", 0), q.global_basis.orthonormalized().y.y]); eis(rij[1].get_meta("st", 0) == 3, "en de volgende gaat mee"); eis(q.global_position.distance_to(rij[1].global_position) < 2.0 and absf(q.global_position.y) < .5, "nergens doorheen %s" % q.global_position); verder()
		3: S.los.t = 0; if t > .5: var W = S._wat(); eis(W.size() and W[0] == "lo_op", "E = rechtop zetten: %s" % [W]); S.e(); verder()
		4:
			if t < 1.5: return false
			eis(rij.any(func(x): return not x.has_meta("st") and x.global_basis.orthonormalized().y.y > .99), "hij staat weer")
			q = alle("fiets")[0]; var zz: Vector3 = q.global_basis.x.normalized(); var pr: Vector3 = q.global_position - zz * .9
			if g.wereld.duw_stil(pr, .3).distance_to(pr) > .05: zz = -zz
			bij(q.global_position - zz * .9, atan2(-zz.x, -zz.z)); verder()
		5: if t > .6: eis(S.klik(MOUSE_BUTTON_RIGHT), "schop tegen een fiets"); verder()
		6: if t > 2.5: eis(q.get_meta("st", 0) == 3 and absf(q.global_basis.orthonormalized().y.y) < .97, "de fiets ligt (%.2f st %s mx %s hoek %s)" % [q.global_basis.orthonormalized().y.y, q.get_meta("st",0), q.get_meta("mx",0), q.get_meta("hoek",0)]); verder()
		7:
			q = alle("kliko")[2]; w = {"pos": 0}; S.los.gooi(q, Vector2(0, 11.0)); st.p = q.global_position; st.max = 0.0; verder()
		8:
			st.max = maxf(st.max, q.global_position.y); eis(is_finite(q.global_position.x), "eindig") if not is_finite(q.global_position.x) else null
			if t > 7.0: var p: Vector3 = q.global_position; eis(q.get_meta("st") == 3, "aangereden kliko komt tot rust (%s) y %.2f rechtop %.2f, hoogst %.1f, %.1f m verder" % [q.get_meta("st"), p.y, q.global_basis.orthonormalized().y.y, st.max, p.distance_to(st.p)]); eis(p.y > -.1 and p.y < .7 and p.distance_to(st.p) < 25.0, "op de grond en niet te ver"); verder()
		9:
			if not st.has("x"): var r2 = S.los.liggend.filter(func(z): return is_instance_valid(z) and z.get_meta("k") in ["blik", "prop", "doos"]); eis(r2.size() > 0, "er ligt rommel: %d" % S.los.liggend.size()); st.x = r2[0]; st.x.global_position = Vector3(-3.5, .1, 30.6); bij(Vector3(-3.5, 0, 31), 0.0); t = 0.0; return false
			if t < .6: return false
			var W = S._wat(); eis(W.size() and W[0] == "lo_pak", "oprapen: %s" % [W]); S.e(); verder()
		10:
			if t < 1.0: return false
			eis(S.los.hand == st.x and st.x.global_position.distance_to(g.jebbe.position) < 1.6, "in de hand (%s)" % [st.x.global_position - g.jebbe.position]); st.x.set_meta("k", "blik")
			var L = g.buurt._maak_loper("henk", 5, ""); L.p = Vector2(-3.5, 26.0); L.k = Vector2i.ZERO; L.punten = PackedVector2Array([L.p, L.p + Vector2(0, 20)]); L.i = 1; L.plan = {"van": [L.k, 1, 1]}; L.v0 = .1; L.v = 0.0; L.dir = Vector2(0, 1); L.deel["tel_na"] = 1e9; g.buurt.lopers.append(L); st.L = L; g.cp = 0.0; g.cy = 0.0; eis(S.klik(MOUSE_BUTTON_LEFT), "gooien"); verder()
		11:
			if t < 3.0: return false
			eis(S.los.hand == null, "uit de hand"); eis(st.x.get_meta("raak"), "Henk krijgt het blikje tegen zich aan"); eis(S.buur.mening.get("henk", 0.0) < -.3, "en onthoudt dat"); eis(st.x.global_position.y < .2 and is_finite(st.x.global_position.x), "blikje ligt op %s" % st.x.global_position); print("KLAAR  %d goed, %d fout" % [goed, fout]); quit(1 if fout else 0); return true
	return false
