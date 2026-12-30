extends SceneTree
## Speelt De Uitbuiter, de missie van Ruby en het onderplassen helemaal door, zonder beeld. Elke filmscene wordt echt afgespeeld en ook een keer overgeslagen.
var g; var S; var f := 0; var goed := 0; var fout := 0; var st := 0; var t := 0.0; var rest := []; var bezig := ""; var films := {}
const Pl := preload("res://scripts/nl_plekken.gd")
func _initialize() -> void: seed(3); g = load("res://" + (OS.get_environment("SCENE") if OS.has_environment("SCENE") else "scenes/open_wereld.tscn")).instantiate(); root.add_child(g)
func eis(ok: bool, w: String) -> void:
	if ok: goed += 1; print("goed  ", w)
	else: fout += 1; print("FOUT  ", w)
func zet(p: Vector3) -> void: g.jebbe.plaats(g.wereld.duw_stil(p, .3), 0); g.vorig_p = Vector3.INF
func e(verwacht: String) -> void: var h: String = S.hint(); eis(h.contains(verwacht), "hint '%s' bij %s" % [verwacht, h]); g.rijder._gebruik()
func _process(d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1
	if f < 5: return false
	S = g.spel; t += d
	if S.film.bezig:
		if S.film.naam != bezig: bezig = S.film.naam; films[bezig] = 0.0; print("film  ", bezig, "  ", S.film.S.size(), " shots, ", snappedf(S.film.S.reduce(func(a, q): return a + q.d, 0.0), .1), " s")
		films[bezig] += d
		if films[bezig] > 90.0: print("FOUT  film ", bezig, " loopt vast"); return true
		return false
	bezig = ""
	if t < .4: return false
	t = 0.0; st += 1
	match st:
		1: g.kies_karakter("juan"); eis(S.reis(Pl.DEUR), "taxi naar het restaurant"); g.wereld.tik(Pl.O, true); S.uitkomst = ""; g.verkeer.aantal = 0; g.buurt.aantal_l = 0
		2:
			var a := Vector3(Pl.UIN); var v := true      # lopend door de deur naar het luik, om de tafel heen
			for q in [Pl.UO + Vector3(20.3, 0, 13.5), Pl.UO + Vector3(20.3, 0, 5.0), Pl.UO + Vector3(22.0, 0, 3.5), Pl.UO + Vector3(22.9, 0, -2.1), Pl.UO + Vector3(26.5, 0, -2.1), Pl.KNECHT]:
				for k in 60: a = a.lerp(q, (k + 1) / 60.0); var b: Vector3 = g.wereld.duw_stil(a, .3); if b.distance_to(a) > .12: v = false; print("   klem bij ", a - Pl.UO, " -> ", b - Pl.UO); break
				a = q
			eis(v, "looproute van buiten naar de keuken is vrij"); var m: Vector3 = g.wereld.duw_stil(Pl.UO + Vector3(16.1, 0, 4.9), .3); eis(m.distance_to(Pl.UO + Vector3(16.1, 0, 4.9)) > .2, "door de muur kan niet")
			zet(Pl.LUIK)
		3: e("dienst"); eis(S.dienst == 1, "dienst begonnen")
		4: zet(Pl.KNECHT)
		5: e("gehaktbal"); eis(S.dienst == 2, "bord vast")
		10: eis(S.dienst == 3 and S.gsm.visible, "Jebbe appt een opdracht: " + S.gsm_t.text.get_slice("\n", 0)); S.toets(KEY_2); eis(S.dienst == 4, "weigeren kan"); zet(Pl.TAFEL + Vector3(-1.2, 0, 0))
		11: e("neerzetten"); eis(S.dienst == 0 and S.fooi == 5, "gewoon serveren geeft fooi")
		12: zet(Pl.LUIK); S.e(); zet(Pl.KNECHT); S.e()
		17: S.toets(KEY_1); eis(S.film.bezig and S.film.naam == S.OPDR[0], "opdracht aannemen start de scene")
		18: _na("schijt"); S.beurt = 1; zet(Pl.LUIK); S.e(); eis(_plassen() == 0, "nieuwe dienst: alles gedweild"); zet(Pl.KNECHT); S.e()
		23: S.toets(KEY_1)
		24: _na("pis"); S.beurt = 2; zet(Pl.LUIK); S.e(); zet(Pl.KNECHT); S.e()
		29: S.toets(KEY_1)
		30: _na("kots"); g.kies_karakter("jebbe"); zet(Pl.LUIK)
		31: e("Juan een opdracht"); eis(S.keuzes.size() == 4, "als Jebbe kies je de opdracht"); S.toets(KEY_2); eis(S.film.bezig, "Juan voert hem uit"); S.film.tt = 1.0; S.film.toets(KEY_SPACE); eis(not S.film.bezig and g.jebbe.visible, "scene overslaan werkt"); eis(_plassen() > 60, "ook dan ligt alles vol (%d)" % _plassen())
		32: zet(Pl.POORT); S.ruby_kijkt = false; S.ruby_t = 60.0
		33: e("missie beginnen"); eis(S.missie == 1, "missie loopt")
		34: zet(Pl.VDEUR + Vector3(0, 0, .8)); var w: Vector3 = g.wereld.duw_stil(Pl.VDEUR, .3); eis(w.distance_to(Pl.VDEUR) < .15, "door de deur van de voliere past")
		35: _vang(); S.ruby_kijkt = true; S.ruby_t = 2.5
		36: eis(S.vangst == 0, "Ruby betrapt je: parkiet weer los"); S.ruby_kijkt = false; S.ruby_t = 60.0; S.betrapt = 0.0; _vang()
		37: _vang()
		38: _vang(); eis(S.vangst == 3 and S.missie == 2, "drie parkieten gevangen"); zet(Pl.BBQ + Vector3(0, 0, 1.1))
		39: e("braden")
		40: eis(films.get("braden", 0) > 20 and S.missie == 3 and S.uitkomst == "opgegeten", "gebraden en opgegeten (%.0f s)" % films.get("braden", 0)); zet(Pl.RUBY + Vector3(1.2, 0, .3))
		41: e("Pietje"); eis(S.piet_s == 1 and S.piet.bruin == 0.0, "Pietje in de hand, geel")
		42: zet(Pl.DIXI + Vector3(0, 0, .9))
		43: e("wc-pot")
		44: eis(S.piet_s == 2, "Pietje is bruin"); zet(Pl.RUBY + Vector3(1.2, 0, .3))
		45: e("chocoladevogel")
		46: eis(S.piet_s == 3, "teruggegeven"); zet(Vector3(255, 0, 30)); var l = g.buurt._maak_loper("daan", 4, ""); l.p = Vector2(g.jebbe.position.x + 1.2, g.jebbe.position.z); l.vast = true; g.buurt.lopers.append(l); rest = [l]; l.n.visible = true
		47: eis(S.hint().contains("G"), "bij een voorbijganger: G"); S.menu_open(); S.toets(KEY_1); eis(S.film.bezig and S.film.naam == "nat", "alleen spelen: meteen onderpissen")
		48: eis(is_instance_valid(rest[0].n), "de voorbijganger leeft nog en loopt weg"); S.toets(KEY_M); S.kaart._process(.016); eis(S.kaart.groot and S.kaart.size.x > 300, "kaart open met M, en hij is ook echt te zien"); S.toets(KEY_4); eis(not S.kaart.groot and g.jebbe.position.distance_to(Vector3(-3.5, 0, 33)) < 2, "taxi naar huis")
		49: g.gepauzeerd = false; eis(S.film.A.is_empty() and S.film.los.is_empty(), "filmspullen opgeruimd"); print("KLAAR  %d onderdelen, %d fout" % [goed + fout, fout]); return true
	return false
func _plassen() -> int: return S.vies.get_children().filter(func(n): return n is MeshInstance3D and n.has_meta("lang") and not n.is_queued_for_deletion()).size()
func _na(n: String) -> void: eis(films.get(n, 0.0) > 25.0, "scene '%s' speelt helemaal af (%.0f s)" % [n, films.get(n, 0.0)]); eis(_plassen() > 60, "de hele zaak is ondergekotst (%d plassen)" % _plassen()); eis(g.jebbe.visible and S.dienst == 0, "daarna weer spelen")
func _vang() -> void:
	for v in S.vogels: if not v.weg: zet(Vector3(v.p.x, 0, clampf(v.p.z, Pl.VOLIERE.position.z + .5, Pl.VOLIERE.end.z - .5))); break
	var n: int = S.vangst; S.e(); eis(S.vangst == n + 1, "parkiet gegrepen")
