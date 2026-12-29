extends SceneTree
## Wat de speler zelf tegenkwam: lopen door je auto heen, iemand uit de auto gooien en dan niets kunnen, in de sloot lopen, de nabestaande.
var g; var f := 0; var stap := 0; var t := 0.0; var goed := 0; var fout := 0; var ronde := 0; var w; var a; var m := {}; var inv := [0.0, 0.0, false]
func eis(ok: bool, wat: String) -> void:
	if ok: goed += 1; print("goed  ", wat)
	else: fout += 1; print("FOUT  ", wat)
func _inv() -> Array: return inv
func verder() -> void: stap += 1; t = 0.0; m = {}
func _initialize() -> void: seed(int(OS.get_environment("ZAAD")) if OS.has_environment("ZAAD") else 4); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func loper(n: String, p: Vector2, z: Vector2):
	var q = g.buurt._maak_loper(n, 5, ""); q.p = p; q.dir = (z - p).normalized(); q.k = Vector2i(roundi(p.x / 60.0), roundi(p.y / 120.0)); q.punten = PackedVector2Array([p, z, z + (z - p).normalized() * 40.0]); q.i = 1; q.plan = {"van": [q.k, 1, 1]}; q.deel["nat_t"] = 1e9; g.buurt.lopers.append(q); return q
func diep(q) -> float:
	var l: Vector2 = g.verkeer._lokaal(a, q.p); return minf(a.M.W - absf(l.x), a.M.L - absf(l.y))
func leeg() -> void:
	for q in g.buurt.lopers.duplicate(): g.buurt._weg(q)
	for q in g.verkeer.wagens.duplicate(): if q != a: g.verkeer._weg(q)
func _process(d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; t += d; var S = g.spel; var W = S.geweld
	if f == 4: g.verkeer.aantal = 0; g.buurt.aantal_l = 0; g.buurt.aantal_f = 0; g.rijder.invoer = _inv; g.wereld.tik(Vector3(300, 0, 61), true); g.nat = 0.0; S.leven.set_process(false)
	if f < 6: return false
	g.buurt.aantal_l = 0; g.buurt.aantal_f = 0
	match stap:
		0:
			leeg(); a = g.verkeer.uit_parkeervak({"p": Vector3(318, 0, 60), "yaw": -PI / 2, "t": 0, "c": Color(.3, .3, .3), "k": 0, "nodes": [], "v": {"d": []}, "box": AABB()}); g.jebbe.plaats(Vector3(318, 0, 58), 0); g.rijder.instappen(a); verder()
		1:
			if t < 1.5: return false
			if not m.has("l"):
				leeg(); m = {"l": [], "mx": -9.0, "kl": {}}; var c: Vector2 = a.midden(); var ri := Vector2(-a.fwd.y, a.fwd.x)
				for q in [["henk", a.fwd * 6.5, -a.fwd * 6.5], ["sanne", -a.fwd * 6.5 + ri * .5, a.fwd * 6.5 + ri * .4], ["daan", ri * 5.0, -ri * 5.0]]: var x = loper(q[0], c + q[1], c + q[2]); m.l.append(x); m.kl[x] = c + q[2]
				print("in de auto: ", g.verkeer.rijdt == a)
			for x in m.l:
				if is_instance_valid(x.n): m.mx = maxf(m.mx, diep(x)); if x.p.distance_to(m.kl[x]) < 1.6: x.deel["ok"] = true
			if m.l.all(func(x): return x.deel.has("ok")) or t > 40.0: eis(m.l.all(func(x): return x.deel.has("ok")), "alle drie zijn voorbij de auto waar je in zit (%.0f s) %s" % [t, m.l.map(func(x): return x.p)]); eis(m.mx < .0, "niemand liep door de auto (%.2f m in het blik)" % m.mx); verder()
		2:      # bestuurder uit de auto
			if not m.has("o"): m["o"] = 1; g.rijder.uitstappen(); leeg()
			if t > 2.0:
				g.verkeer._weg(a); a = g.verkeer.uit_parkeervak({"p": Vector3(318, 0, 61.6), "yaw": -PI / 2, "t": 0, "c": Color(.1, .13, .2), "k": 2, "nodes": [], "v": {"d": []}, "box": AABB()}); a.bestuurd = true; a.houd = 99.0; a.f = a.pos - a.fwd * a.M.voor; a.slot = false; a.kapot_t = 0.0; g.jebbe.plaats(Vector3(317.6, 0, 61.6 - a.M.W - .9), 0); g.vorig_p = Vector3.INF; verder()
		3: if t > .6: a.slot = false; g.roof.e(a); verder()
		4:
			if g.roof.bezig == null and t > 2.0:
				w = g.buurt.slacht[0] if g.buurt.slacht.size() else null; eis(w != null, "de bestuurder ligt op straat"); if w == null: quit(1); return true
				g.jebbe.plaats(Vector3(w.p.x + .6, 0, w.p.y - .3), 0); g.vorig_p = Vector3.INF; m["k"] = g.roof.klappen; stap = 5; t = 0.0
				if ronde == 1: g.jebbe.plaats(Vector3(w.p.x + 6.0, 0, w.p.y - 1.0), 0); g.vorig_p = Vector3.INF; stap = 6; m = {"br": w.mens.mi.get_instance_shader_parameter("broek")}; w._wond(Vector3(.004, 1.612, -.112), .026, .9, .4, 1.0); w.set_meta("leven", "henk")      # tweede keer: met rust laten
		5:
			if t > .4 and not m.has("kl"): m["kl"] = true; eis(S.klik(MOUSE_BUTTON_LEFT) or g.roof.klik(MOUSE_BUTTON_LEFT), "op de grond: klikken doet iets")
			if t > 2.0: eis(g.roof.klappen > m.k, "op de grond: de klap komt aan"); ronde = 1; stap = 2; t = 0.0; m = {"o": 1}; leeg(); w.queue_free(); g.buurt.slacht.clear(); g.jebbe.plaats(Vector3(318, 0, 70), 0); g.vorig_p = Vector3.INF
		6:
			var l: Array = g.buurt.lopers.filter(func(q): return q.deel.get("stuurt") != null)
			if l.size() and not m.has("op"): m["op"] = t; w = l[0]; print("staat op na %.1f s" % t)
			if m.has("op") and t > m.op + (1.0 if OS.has_environment("VROEG") else 3.6):
				eis(w in g.buurt.lopers, "hij is weer een gewoon mens op straat"); var p: Vector2 = w.p + w.dir * .9; g.jebbe.plaats(Vector3(p.x, 0, p.y), atan2(-(w.p - p).x, -(w.p - p).y)); g.cy = g.jebbe.yaw; g.vorig_p = Vector3.INF; eis(W.doelwit() == w, "hij is een doelwit"); eis(w.deel.has("gw") and w.deel.gw.wond.size() > 0 and w.deel.get("leven") == "henk" and w.mens.mi.get_instance_shader_parameter("broek") == m.br, "het is nog dezelfde mens: zijn wond, broek en naam zijn mee overeind gekomen"); eis(S.klik(MOUSE_BUTTON_LEFT), "klikken slaat toe"); verder()
			elif t > 40.0: eis(w.iss >= 9 or w.bewust < .5, "hij blijft liggen omdat hij er te slecht aan toe is %s" % [[w.iss, w.klaar_, w.laatst, w.rest, w.gebeld, w.bewust, w.dood, w.bestuurder, w.baas, w.p.distance_to(Vector2(g.jebbe.position.x, g.jebbe.position.z))]]); m = {}; stap = 8; t = 0.0
		7: if t > 1.2: eis(w.deel.has("gw") and w.deel.gw.klap > 0, "de klap komt aan"); verder()
		8:      # de sloot
			if not m.has("o"): m["o"] = 1; leeg(); g.jebbe.plaats(Vector3(412, 0, 26), 0); g.vorig_p = Vector3.INF; g.wereld.tik(Vector3(420, 0, 20), true)
			if t < 1.0: return false
			if not m.has("l"): leeg(); m["l"] = [loper("henk", Vector2(405, 20), Vector2(436, 20)), loper("mei", Vector2(405, 24), Vector2(436, 30)), loper("daan", Vector2(410, 16), Vector2(436, 16))]; m["laag"] = 9.0; W._vlucht(m.l[2]); m.l[2].deel.gw["weg"] = Vector2(1, 0); m["land"] = g.wereld.hoogte(Vector3(405, 0, 20))
			for x in m.l: if is_instance_valid(x.n): m.laag = minf(m.laag, g.wereld.hoogte(Vector3(x.p.x, 0, x.p.y)))
			if t > 25.0: eis(m.laag > -.62, "niemand loopt of vlucht uit zichzelf de sloot in (laagste punt %.2f m, land %.2f) %s" % [m.laag, m.land, m.l.map(func(x): return x.p.round())]); verder()
		9:      # erin geduwd: komt er weer uit
			if not m.has("l"): m["l"] = loper("sanne", Vector2(m_x(), 20), Vector2(405, 20))
			if int(t * 60) % 60 == 0: print("LOG %.0f %s h %.2f v %.2f weg %s om %s stil %.1f" % [t, m.l.p, g.wereld.hoogte(Vector3(m.l.p.x, 0, m.l.p.y)), m.l.v, m.l.deel.get("weg", []), m.l.deel.get("om"), m.l.stil]); if t > 11.5: print("LOG ", m.l.deel)
			if t > 12.0: var h: float = g.wereld.hoogte(Vector3(m.l.p.x, 0, m.l.p.y)); eis(h > -.62, "wie erin ligt, komt er zelf weer uit (%.2f m)" % h); verder()
		10:     # de nabestaande
			if not m.has("o"):
				m["o"] = 1; leeg(); g.kies_karakter("juan" if OS.has_environment("JUAN") else "jebbe"); g.jebbe.plaats(Vector3(-3.5, 0, 33), 0); g.vorig_p = Vector3.INF; var X = S.schuld; eis(not S.Stem.achteraf, "de stemmen achteraf staan uit")
				for n in ["anja", "naomi"]: eis(X.WIE[n].model != "sanne", "bij %s staat een oudere vrouw" % n)
				X.dood["henk"] = {"t": X.uur - 5000.0, "p": Vector2(-3.5, 30), "opgebiecht": false, "ik": true, "naast_weg": 0.0}
			if t > 1.0: var X = S.schuld; if not X.plekken.has("henk"): X.plekken["henk"] = X._plek("henk")
			if t > 1.5: var X = S.schuld; if X.naast == null: X._zet_naast("henk")
			if t > 2.0: var X = S.schuld; g.jebbe.plaats(X.naast.position + Vector3(1.2, 0, .3), 0); g.vorig_p = Vector3.INF; X.doe("sd_praat"); verder()
		11:
			for q in S.keuzes: if str(q[0]).begins_with("Zo. En nu"): var c: Callable = q[1]; m["ja"] = true; S._kies([]); c.call(); break
			if m.has("ja"): eis(S.film.bezig, "tijdens het gesprek kun je kiezen: de scène begint"); verder()
			elif t > 15.0: eis(false, "de keuze verschijnt"); verder()
		12:
			if not S.film.bezig or t > 25.0:
				eis(not S.film.bezig, "de scène is klaar (%.1f s)" % t); var l: Array = g.buurt.lopers.filter(func(q): return q.deel.has("naaste")); eis(l.size() == 1 and S.schuld.naast == null, "de nabestaande staat als gewoon mens op straat"); if l.is_empty(): quit(1); return true
				w = l[0]; g.jebbe.plaats(Vector3(w.p.x + w.dir.x * .9, 0, w.p.y + w.dir.y * .9), atan2(w.dir.x, w.dir.y)); g.cy = g.jebbe.yaw; g.vorig_p = Vector3.INF; eis(S.klik(MOUSE_BUTTON_LEFT), "je kunt slaan"); verder()
		13: if t > 1.2: eis(w.deel.gw.klap > 0, "de klap komt aan"); W.neer(w, Vector3(0, .3, -1)); verder()
		14:
			if t > 3.0: var l: Array = g.buurt.slacht.filter(func(q): return q.has_meta("naaste")); eis(l.size() == 1, "op de grond is het nog steeds de nabestaande"); verder()
		15: print("KLAAR goed %d fout %d" % [goed, fout]); quit(1 if fout else 0); return true
	return false
func m_x() -> float:
	var x := 405.0
	while g.wereld.hoogte(Vector3(x, 0, 20)) > -.9 and x < 445.0: x += .1
	return x
