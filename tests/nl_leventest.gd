extends SceneTree
## Bewoners met een eigen dag: iedereen een huis, routes zonder vastlopen, slapen, boodschappen, aanbellen, en wie dood is komt niet meer
var g; var L; var f := 0; var stap := 0; var t := 0.0; var goed := 0; var fout := 0; var lijst: Array = []; var w; var m := {}; var st_ := 0.0; var vp := Vector2.ZERO; var gezegd := []
func eis(ok: bool, s: String) -> void: goed += int(ok); fout += int(not ok); print("goed  " if ok else "FOUT  ", s)
func _initialize() -> void: seed(int(OS.get_environment("ZAAD")) if OS.has_environment("ZAAD") else 6); g = load("res://" + (OS.get_environment("SCENE") if OS.has_environment("SCENE") else "scenes/open_wereld.tscn")).instantiate(); root.add_child(g)
func weg() -> void: for q in g.buurt.lopers.duplicate(): g.buurt._weg(q)
func _process(d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; t += d; L = g.spel.leven; g.dag.loopt = false; g.verkeer.aantal = 0; g.buurt.aantal_f = 0; g.buurt.aantal_l = 0
	match stap:
		0:
			if f < 60: return false
			eis(L.deuren.size() >= 8, "deuren gevonden: %d" % L.deuren.size()); var hz := {}; for n in L.WIE: hz[L.deur(n).p] = 1
			eis(hz.size() == 8, "acht bewoners, acht huizen"); var kapot := []; var lang := {}
			for n in L.WIE:
				for q in L.WIE[n].dag:
					if q[1] == "voor": continue
					var r: Array = L.route(n, q[1]); var s := 0.0; var gat := 0.0
					for i in r.size():
						s += L._len(r[i][3])
						if i > 0: gat = maxf(gat, r[i][3][0].distance_to(r[i - 1][3][-1]))
					lang[n + " " + q[1]] = roundi(s)
					if r.is_empty() or gat > .1 or s < 8.0 or s > 900.0: kapot.append([n, q[1], s, gat])
			eis(kapot.is_empty(), "alle routes sluiten aan %s" % [kapot]); print(lang)
			var nacht := 0; var dag_ := 0; var regel := ""
			for u in 24:
				var b := ""
				for n in L.WIE: var x: Dictionary = L.stand(n, u + .5, 3); b += {"thuis": ".", "loopt": "l", "weg": "w", "voor": "v"}[x.waar]; if u == 3 and x.waar == "thuis": nacht += 1
				regel += "%02d%s " % [u, b]
				if u == 11: dag_ = 8 - b.count(".")
			print(regel); eis(nacht >= 7, "om half vier s nachts ligt (bijna) iedereen in bed: %d" % nacht); eis(dag_ >= 4, "overdag is meer dan de helft weg: %d" % dag_); eis(L.drukte(3.0) < .12 and L.drukte(8.0) > 1.0, "nachts leeg, om acht uur druk")
			for q in [["henk", "winkel"], ["anja", "werk"], ["truus", "hond"], ["mei", "rondje"], ["naomi", "bezoek:sanne"], ["truus", "bezoek:anja"], ["daan", "werk"], ["henk", "hond"], ["mehmet", "winkel"]]: if L.WIE[q[0]].dag.any(func(x): return x[1] == q[1]): lijst.append(q)
			stap = 1; t = 0.0
		1: # iedere route een keer echt lopen, met de speler ernaast, op dubbele snelheid
			if w == null:
				if lijst.is_empty(): stap = 2; t = 0.0; weg(); return false
				var q: Array = lijst[0]; var e: Array = L.WIE[q[0]].dag.filter(func(x): return x[1] == q[1])[0]; g.dag.dag = 3; var u: float = e[0] - .4
				while (L.stand(q[0], u, 3).waar != "loopt" or L.stand(q[0], u, 3).doel != q[1] or L.stand(q[0], u, 3).terug) and u < e[0] + .5: u += .004
				g.dag.uur = u
				if m.get("wacht", 0) == 0: weg()
				var p: Vector2 = L.deur(q[0]).p; g.jebbe.plaats(Vector3(p.x - L.deur(q[0]).kant * 14.0, 0, p.y + 9.0), 0); g.vorig_p = Vector3.INF; w = L.figuur(q[0])
				if w == null:
					L.t = 0.0; m["wacht"] = m.get("wacht", 0) + 1
					if m.wacht > 200: eis(false, "%s %s komt niet naar buiten: %s" % [q[0], q[1], L.nu(q[0])]); lijst.pop_front(); m.wacht = 0
					return false
				m.wacht = 0; w.v0 = 2.2; t = 0.0; st_ = 0.0; vp = w.p
				return false
			if not w in g.buurt.lopers: var wq: Array = lijst.pop_front(); eis(vp.distance_to(L.route(wq[0], wq[1])[-1][3][-1]) < 13.0, "%s %s ging naar binnen" % wq); w = null; return false
			g.jebbe.position = Vector3(w.p.x + 7.0, 0, w.p.y + 7.0); g.vorig_p = Vector3.INF
			if fmod(t, 5.0) < d: st_ = st_ + 5.0 if w.p.distance_to(vp) < .6 and not w.deel.has("kijkt") else 0.0; vp = w.p
			if w.deel.get("aan", false): var q: Array = lijst.pop_front(); eis(true, "%s %s: aangekomen na %.0f s" % [q[0], q[1], t]); w = null
			elif st_ > 24.0 or t > 600.0: var q: Array = lijst.pop_front(); eis(false, "%s %s loopt vast op %s, wil naar %s  %s" % [q[0], q[1], w.p.snappedf(.1), w.punten[w.i].snappedf(.1), str([w.v, w.over, w.stil, w.deel]).left(700)]); w = null
		2: # aanbellen
			weg()
			g.dag.uur = 21.7; g.dag.dag = 3; L.t = 0.0; var n := "anja"; g.jebbe.plaats(Vector3(L.deur(n).s.x, 0, L.deur(n).p.y), 0); g.jebbe.position = Vector3(L.deur(n).p.x - L.deur(n).kant * .6, 0, L.deur(n).p.y); g.vorig_p = Vector3.INF
			if t > .5: eis(L.nu(n).waar == "thuis" and L.wat().size() and L.wat()[0] == "lv_bel", "E bij de deur: %s" % [L.wat()]); g.spel.e(); stap = 3; t = 0.0
		3: if t > 6.0: eis(L.figuur("anja") != null, "Anja doet open: %s" % g.rijder.midden.text); stap = 4; t = 0.0
		4: if t > 16.0: eis(L.figuur("anja") == null, "en gaat weer naar binnen"); g.dag.uur = 3.0; L.bel_t = 0.0; g.spel.e(); stap = 5; t = 0.0
		5: if t > 5.0: eis(L.figuur("anja") == null and g.rijder.midden.text.contains("nacht"), "s nachts: %s" % g.rijder.midden.text); g.spel.schuld.dood["anja"] = {"t": 0.0, "p": Vector2(500, 500), "opgebiecht": false, "ik": true}; g.dag.uur = 20.0; L.bel_t = 0.0; L.doe("lv_bel"); stap = 6; t = 0.0
		6: if t > 5.0: eis(g.rijder.midden.text.contains("Niemand"), "dood: %s" % g.rijder.midden.text); var d_: Dictionary = L.deur("anja"); var r: Vector4 = d_.huis.get_instance_shader_parameter("ruit_i"); eis(r.y > .5 and r.z == 0.0, "haar ramen blijven donker"); g.dag.uur = 8.0; weg(); stap = 7; t = 0.0
		7: if t > 8.0: eis(L.figuur("anja") == null, "en ze komt niet meer buiten"); print("KLAAR  %d goed, %d fout" % [goed, fout]); return true
	return false
