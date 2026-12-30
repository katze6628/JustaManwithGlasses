extends SceneTree
## De tuinstoel, zes over vier, de groeten van Ria en het logboek
var g; var S; var f := 0; var s := 0; var t := 0.0; var goed := 0; var fout := 0; var a
func eis(ok: bool, wat: String) -> void:
	if ok: goed += 1; print("goed  ", wat)
	else: fout += 1; print("FOUT  ", wat)
func zet(p: Vector2) -> void: var q := Vector3(p.x, 0, p.y); g.wereld.tik(q, true); q = g.wereld.duw_stil(q, .35); q.y = g.Wereld.hoogte(q); g.jebbe.plaats(q, 0); g.vorig_p = Vector3.INF
func verder() -> void: s += 1; t = 0.0
func kies(k: String) -> void:
	for q in g.spel.keuzes: if str(q[0]).begins_with(k): var c: Callable = q[1]; g.spel._kies([]); c.call(); return
func _initialize() -> void: seed(4); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func _process(d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; t += d
	if f == 4: S = g.spel.stil; g.dag.uur = 12.0; g.dag.dag = 3; g.dag.loopt = false; g.verkeer.aantal = 0; g.spel.vera.geweest = true; g.spel.oma.wacht = 1e9; g.spel.figuren.pet_t = 1e9
	if f < 20: t = 0.0; return false
	match s:
		0:
			var mis := 0
			for p in S.PLEK: if S._vrije_plek(p) == Vector3.INF: mis += 1; print("FOUT plek ", p)
			eis(mis == 0, "op alle twaalf plekken kan de stoel staan"); zet(S.plek_nu() + Vector2(6004, 3)); verder()
		1:
			if t < 2.0: return false
			eis(S.stoelen.size() == 1, "er staat een stoel"); if S.stoelen.is_empty(): s = 4; return false
			var p: Vector3 = S.stoelen[0].position; zet(Vector2(p.x + .9, p.z)); verder()
		2:
			if t < .5: return false
			eis(S.wat().size() == 2, "je kunt er iets mee"); g.spel.e(); eis(g.spel.keuzes.size() == 4, "vier keuzes"); kies("Ernaast"); eis(S.boek.size() == 1, "het staat in het logboek"); verder()
		3:
			if t < 1.0: return false
			g.spel.e(); kies("Kapot"); eis(S.stoelen.is_empty() and S.stuk == 1, "stuk is stuk"); g.dag.dag = 4; zet(S.plek_nu() + Vector2(6004, 3)); verder()
		4:
			if t < 3.0: return false
			eis(S.stoelen.size() == 2, "de volgende dag staan er twee (%d)" % S.stoelen.size()); g.buurt.aantal_l = 16; zet(Vector2(9075, 6145)); g.dag.uur = 16.05; verder()
		5:
			if t < 15.0: return false
			g.dag.uur = 16.12; verder()
		6:
			if t < 1.2: return false
			eis(S.kijkers.size() > 0 and S.kijkers.all(func(x): return x.deel.get("geb", "") in ["horloge", ""]), "%d mensen kijken op hun horloge" % S.kijkers.size()); verder()
		7:
			if t < 5.0: return false
			eis(S.kijkers.is_empty() and not g.buurt.lopers.any(func(x): return x.deel.get("stuurt") == Callable(S, "_horloge")), "daarna loopt iedereen door"); S.ria_na = 0.0; verder()
		8:
			for x in g.buurt.lopers: if x.af > 4.0 and not x.vast and g.spel.straat.vrij(x) and S.ria == null and S.ria_dag != g.dag.dag and fmod(t, 1.0) < d: zet(x.p + x.dir * 1.6); break
			if S.ria != null: a = S.ria; eis(true, "groeten van Ria, van %s" % a.mens.naam); verder()
			elif t > 40.0: eis(false, "niemand doet je de groeten"); s = 10
		9:
			if g.spel.keuzes.size(): eis(g.spel.keuzes.size() == 3, "je kunt antwoorden"); kies("Doe haar"); verder()
			elif t > 10.0: eis(false, "geen keuzes"); verder()
		10:
			if t < 4.0: return false
			eis(S.ria == null and (a == null or not a.deel.has("stuurt")), "en hij loopt door"); eis(S.kaart_t > 50.0, "er komt een kaart"); var b = g.spel.buur; S.boek = [[1, "slaan"]]; b.w = g.buurt.lopers.filter(func(x): return x.mens.naam in ["anja", "sanne", "truus", "naomi", "mei", "henk", "mehmet", "daan"])[0]; b.n = b.w.mens.naam; b._nieuws(); b.straks.call(); eis(g.spel.keuzes.size() == 2, "nieuws over jezelf, en je mag knikken"); g.spel._kies([]); b.w = null; print("KLAAR  %d goed, %d fout" % [goed, fout]); quit(1 if fout else 0); return true
	return false
