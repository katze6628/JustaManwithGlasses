extends SceneTree
## Naar binnen in echte huizen: deuren vinden, elk thema een keer, langs alle spullen lopen, bewoner wakker, slapend en als slotenmaker, en weer buiten staan waar je was
var g; var B; var f := 0; var s := 0; var t := 0.0; var goed := 0; var fout := 0; var i := 0; var dl: Array = []; var voor := Vector3.ZERO; var gezien := {}; var m := {}
func eis(ok: bool, wat: String) -> void:
	if ok: goed += 1; print("goed  ", wat)
	else: fout += 1; print("FOUT  ", wat)
func verder() -> void: s += 1; t = 0.0; m = {}
func _initialize() -> void: seed(4); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func zet(p: Vector3) -> void: g.wereld.tik(p, true); g.jebbe.plaats(p, 0); g.vorig_p = Vector3.INF
func kies(k: String) -> bool:
	for q in g.spel.keuzes: if str(q[0]).begins_with(k): var c: Callable = q[1]; g.spel._kies([]); c.call(); return true
	return false
func bij_deur(q: Array) -> void: var p := Vector3(q[0].x + q[1].x * .8, q[0].y, q[0].z + q[1].y * .8); p.y = g.Wereld.hoogte(p + Vector3(0, 1, 0)); zet(p); B.deur = {"p": q[0], "n": q[1]}; B.id = B.nummer(q[0])
func _process(d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; t += d
	if f == 4: B = g.spel.binnen; g.dag.uur = 13.0; g.dag.loopt = false; g.verkeer.aantal = 0; g.buurt.aantal_l = 0; g.buurt.aantal_f = 0; g.spel.vera.geweest = true; g.spel.oma.wacht = 1e9; zet(Vector3(7560, 2, -961))
	if f < 90: t = 0.0; return false
	match s:
		0:
			for v in g.wereld.vakken.values(): dl.append_array(v.get("deuren", []))
			eis(dl.size() > 40, "%d voordeuren in de buurt" % dl.size()); var ok := 0; var n := 0
			for q in dl:
				if q[0].distance_to(g.jebbe.position) > 150.0: continue
				n += 1; var p := Vector3(q[0].x + q[1].x * .8, q[0].y, q[0].z + q[1].y * .8); var u: Vector3 = g.wereld.duw_stil(p, .3); if Vector2(u.x - q[0].x, u.z - q[0].z).length() < 1.3: ok += 1
			eis(ok > n * .75, "bij %d van de %d kun je ervoor staan" % [ok, n]); bij_deur(dl[0]); verder()
		1:
			if t < .5: return false
			eis(B.wat().size() == 2, "voordeur is te openen"); g.spel.e(); eis(g.spel.keuzes.size() >= 4, "%d keuzes" % g.spel.keuzes.size()); g.spel._kies([]); verder()
		2:      # tot elk thema een keer geweest is
			if not m.has("in") and (i >= dl.size() or gezien.size() >= 9): eis(gezien.size() >= 8, "%d van de 9 soorten huizen gezien" % gezien.size()); verder(); return false
			if not m.has("in"):
				bij_deur(dl[i]); if gezien.has(B._k("thema") % 9): i += 1; return false
				voor = g.jebbe.position; B.huis()["ko"] = g.dag.dag; g.dag.uur = 13.0; B._naar_binnen(false); m["in"] = 1; m["k"] = 0; m["mis"] = 0; t = 0.0; return false
			if t < 1.2: return false
			if m.in == 1: gezien[B._k("thema") % 9] = 1; m.in = 2; m["n"] = B.dingen.size(); if B.st != "in" or g.jebbe.position.distance_to(B.O) > 8.0 or absf(g.jebbe.position.y) > .1: eis(false, "niet goed binnen %s %s" % [B.st, g.jebbe.position])
			if m.in == 2:      # vanuit de hal moet je bij alles kunnen komen
				var bereik := _bereik()
				for q in B.dingen: if not bereik.any(func(c): return c.distance_to(q.p) < q.r): m.mis += 1; print("FOUT  thema %d: kan niet bij %s" % [B._k("thema") % 9, q.naam])
				if m.mis: fout += 1
				B.eruit(); m.in = 3; t = 0.0; return false
			if m.in == 3 and t > 1.2:
				if B.st != "" or g.jebbe.position.distance_to(voor) > 1.6: eis(false, "niet terug waar je was: %s %s" % [B.st, g.jebbe.position.distance_to(voor)])
				m = {}; i += 1
		3:      # wakkere bewoner, je komt zomaar binnen
			if not m.has("in"):
				zoek("wakker")
				B._naar_binnen(false); m["in"] = 1; return false
			if t < 1.0: return false
			if m.in == 1: eis(B.bew != null, "er is iemand thuis %s" % [[B.st, B._thuis(), B.id, B.huis(), B.bew_st, B.bezig]]); m.in = 2; if B.bew == null: verder()
			if m.in == 2 and (g.spel.keuzes.size() or t > 25.0): eis(g.spel.keuzes.size() == 3, "wie ben jij? (na %.0f s)" % t); kies("Niks"); m.in = 3; t = 1.0
			if m.in == 3 and (B.st == "" or t > 40.0): eis(B.st == "", "en je staat weer buiten (%.0f s)" % t); eis(B.politie_t >= 0.0 or g.spel.figuren.agent != null, "met de politie onderweg"); verder()
		4:
			if t > 8.0: eis(g.spel.figuren.agent != null, "er komt een agent"); if g.spel.figuren.agent: g.buurt._weg(g.spel.figuren.agent); g.spel.figuren.agent = null
			if t > 8.0: B.politie_t = -1.0; g.spel.figuren.politie_kent = false; verder()
		5:      # slotenmaker
			if not m.has("in"): g.spel.figuren.geld = 10.0; B.baan = true; B._naar_binnen(true); m["in"] = 1; return false
			if t < 1.5: return false
			if m.in == 1: eis(B.st == "in", "binnengelaten"); B._ding(B.dingen[0]); eis(kies("Het slot"), "je kunt het slot maken"); m.in = 2; m["t0"] = t
			if m.in == 2 and B.pin.visible: if absf(B.pin.x - B.pin.doel) < .02: B.pin_e()
			if m.in == 2 and not B.pin.visible: eis(B.huis().get("goed", false) and g.spel.figuren.geld == 30.0, "slot gemaakt in %.0f s, %d euro" % [t - m.t0, g.spel.figuren.geld]); m.in = 3; t = 2.0
			if m.in == 3:      # alles een keer kapot, doorzocht en onder
				for q in B.dingen.duplicate():
					if q.stuk or B.st != "in": continue
					if q.k == "bank": B._zoek(q, 12); B._poep(q)
					elif q.k in ["kast", "was", "bed"]: B._zoek(q, 30)
					elif q.k == "tv": B._tv(q)
					elif q.k in ["tafel", "koelkast"]: B._sloop(q)
				eis(B.tvs == 1 and B.huis().leeg.size() >= 4, "tv mee, %d plekken doorzocht, %d luiers" % [B.huis().leeg.size(), B.luiers]); m.in = 4; t = 2.0
			if m.in == 4 and (B.st == "" or t > 45.0): eis(B.st == "" or B.bew == null, "je wordt eruit gezet"); if B.st == "in": B.eruit()
			if m.in == 4 and B.st == "" and t > 4.0: verder()
		6:      # 's nachts
			if not m.has("in") and B.bezig: t = 0.0; return false
			if not m.has("in"): g.dag.uur = 3.0; zoek("slaapt")
			if not m.has("in"): B._naar_binnen(false); m["in"] = 1; return false
			if t < 1.5: return false
			if m.in == 1: eis(B.bew_st == "slaapt" and B.bew == null, "iemand ligt in bed"); for k in 40: if B.bew == null: B.lawaai(.8)
			if m.in == 1: eis(B.bew != null, "en wordt wakker van lawaai"); m.in = 2
			if m.in == 2 and t > 3.0 and not m.has("om"): m["om"] = 1; g.buurt.omver(B.bew, null, Vector3(1, .3, .2)); g.spel.vies.plas(g.jebbe.position, Color(.4, .0, .0))
			if m.in == 2 and t > 7.0: eis(g.buurt.slacht.size() > 0, "je kunt de bewoner omver lopen"); B.eruit(); m.in = 3; t = 0.0
			if m.in == 3 and t > 1.2: eis(B.st == "" and not g.buurt.lopers.any(func(x): return absf(x.p.x - 15000.0) < 300.0) and not g.buurt.slacht.any(func(x): return absf(x.p.x - 15000.0) < 300.0) and not g.spel.vies.get_children().any(func(x): return not x.is_queued_for_deletion() and absf(x.position.x - 15000.0) < 300.0), "niemand en niets blijft achter"); print("KLAAR  %d goed, %d fout" % [goed, fout]); quit(1 if fout else 0); return true
	return false
func zoek(th: String) -> void:
	for q in dl:
		if q[0].distance_to(Vector3(7560, 2, -961)) > 150.0: continue
		B.id = B.nummer(q[0]); if B._thuis() == th and not B.huis().has("ko"): bij_deur(q); return
func _bereik() -> Array:
	var uit: Array = []; var ge := {}; var op := [Vector2i(0, 0)]; var c := Vector2(g.jebbe.position.x, g.jebbe.position.z)
	while op.size():
		var k: Vector2i = op.pop_back(); if ge.has(k): continue
		ge[k] = 1; var p := c + Vector2(k) * .2; var u: Vector3 = g.wereld.duw_stil(Vector3(p.x, 0, p.y), .28); if Vector2(u.x - p.x, u.z - p.y).length() > .03: continue
		uit.append(p); if uit.size() > 4000: eis(false, "je kunt uit het huis lopen"); return uit
		for e in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]: op.append(k + e)
	return uit
