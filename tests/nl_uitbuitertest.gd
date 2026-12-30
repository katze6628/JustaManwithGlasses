extends SceneTree
## De Uitbuiter van Kampfen: naar binnen, bestellen, de scene met Juan, personeel aan het werk, eentje slaan, en weer naar buiten
var g; var U; var P; var f := 0; var st := 0; var t := 0.0; var goed := 0; var fout := 0; var g0 := 0.0; var x0; var p0 := Vector2.ZERO
func eis(ok: bool, wat: String) -> void:
	if ok: goed += 1; print("goed  ", wat)
	else: fout += 1; print("FOUT  ", wat)
func kies(k: String) -> bool:
	for q in g.spel.keuzes: if str(q[0]).begins_with(k): var c: Callable = q[1]; g.spel._kies([]); c.call(); return true
	print("   geen keuze ", k, " bij ", g.spel.keuzes.map(func(q): return q[0])); return false
func zet(p: Vector2, yaw := 0.0) -> void: g.jebbe.plaats(U.Pl.UO + Vector3(p.x, 0, p.y), yaw); g.cy = yaw; g.vorig_p = Vector3.INF
func ga() -> void: st += 1; t = 0.0
func _initialize() -> void: seed(4); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func _process(d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; t += d
	if f == 4: U = g.spel.uitb; P = g.spel.pers; g.dag.uur = 13.0; g.dag.loopt = false; g.verkeer.aantal = 0; g.buurt.aantal_l = 0; g.buurt.aantal_f = 0; g.spel.vera.geweest = true; g.spel.oma.wacht = 1e9; g.spel.figuren.pet_t = 1e9; g.spel.figuren.geld = 50.0
	if f < 40: t = 0.0; return false
	match st:
		0: eis(g.spel.reis(U.Pl.DEUR), "taxi naar de kade"); ga()
		1:
			if t < 2.0: return false
			eis(U.gevel != null and absf(U.gevel.position.y - g.jebbe.position.y) < .4, "gevel staat op straat"); eis(not U.wat().is_empty(), "deur"); g.spel.e(); ga()
		2:
			if t < 2.0: return false
			eis(U.binnen(), "binnen"); zet(Vector2(20.8, 9.0)); ga()
		3:
			if t < .5: return false
			g.spel.e(); ga()
		4:
			if t < 6.0: return false
			g0 = g.spel.figuren.geld; eis(kies("Een biertje"), "bestellen"); eis(g.spel.figuren.geld == g0 - 3.0, "drie euro"); eis(P.ploeg.size() == 3, "drie medewerkers"); zet(Vector2(21.0, 3.0)); ga()
		5:
			if t < 1.0: return false
			eis(g.spel.film.bezig, "Juan begint"); ga()
		6:
			if g.spel.film.bezig and t < 90.0: return false
			eis(not g.spel.film.bezig and t > 15.0, "scene duurt %.0f s" % t); eis(P.ploeg.size() == 3, "iedereen staat er nog"); p0 = P.ploeg.daan.x.p; zet(p0 - U.Pl._xz(U.Pl.UO) + Vector2(0, 1.1)); ga()
		7:
			if t < 1.0: return false
			g.spel.e(); eis(kies("Aan het werk"), "aan het werk"); eis(kies("Afwassen"), "afwassen"); P._zet_aan("naomi", "dweil"); zet(Vector2(20.3, 1.0)); ga()
		8:
			if t < 25.0: return false
			eis(P.ploeg.daan.x.p.distance_to(P._w(P.PUNT.afwas[0])) < .7, "Daan staat bij de afwas"); eis(P.ploeg.naomi.x.p.distance_to(p0) > 1.5, "Naomi loopt te dweilen"); g0 = g.spel.figuren.geld; ga()
		9:
			if t < 75.0: return false
			eis(g.spel.figuren.geld > g0, "het levert iets op (%d euro)" % (g.spel.figuren.geld - g0)); x0 = P.ploeg.lotte.x; g.spel.geweld.raak_mens(x0, false, false); ga()
		10:
			if t < 3.0: return false
			eis(not P.ploeg.has("lotte") and P.weg_dag.has("lotte"), "Lotte werkt hier niet meer na een klap"); eis(P.ploeg.size() == 2 and x0.p.x > 15000.0, "de rest werkt door"); P._naar_huis("naomi"); ga()
		11:
			if t < 42.0: return false
			eis(not P.ploeg.has("naomi"), "Naomi is naar huis"); g.spel._kies([]); zet(Vector2(18.6, 14.9)); ga()
		12:
			if t < .5: return false
			g.spel.e(); ga()
		13:
			if t < 2.0: return false
			eis(not U.binnen() and Vector2(g.jebbe.position.x - U.Pl.DEUR.x, g.jebbe.position.z - U.Pl.DEUR.z).length() < 2.0, "weer op de kade"); eis(P.ploeg.is_empty() and not g.buurt.lopers.any(func(x): return x.p.x > 15500.0 and x.deel.get("stuurt") == Callable(P, "_stuur")), "binnen opgeruimd"); print("KLAAR  %d goed, %d fout" % [goed, fout]); quit(1 if fout else 0); return true
	return false
