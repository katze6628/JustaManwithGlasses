extends SceneTree
## Hoeveel kost elk los onderdeel van verkeer en buurt, per beeld?
var g; var f := 0; var T := {}
func m(n: String, c: Callable, deel := 1.0) -> void: var a := Time.get_ticks_usec(); c.call(); T[n] = T.get(n, 0.0) + (Time.get_ticks_usec() - a) * deel
func _initialize() -> void: seed(3); g = load("res://hd/open_wereld_hd.tscn").instantiate(); root.add_child(g)
func _process(_d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1
	if f == 30: g.jebbe.plaats(Vector3(-3.5, 0, 33), 0); g.vorig_p = Vector3.INF
	if f < 400: return false
	var V = g.verkeer; var U = g.buurt; var d := .0001; var los: Array = V.wagens.filter(func(w): return not w.los)
	m("V denk (1/5)", func(): for w in los: V._denk(w), .2); m("V rij", func(): for w in los: V._rij(w, d)); m("V zet dichtbij", func(): for w in V.wagens: if w.af < 70.0: V._zet(w, d)); m("V zet ver", func(): for w in V.wagens: if w.af >= 70.0: V._zet(w, d)); m("V licht", func(): for w in V.wagens: V._licht(w))
	m("U denk fiets (1/6)", func(): for w in U.fietsers: U._denk_fiets(w), 1.0 / 6); m("U rij fiets", func(): for w in U.fietsers: U._rij_fiets(w, d)); m("U zet fiets", func(): for w in U.fietsers: U._zet_fiets(w, d)); m("U loop", func(): for w in U.lopers.duplicate(): if not w.deel.has("film"): U._loop(w, d))
	m("U aanrijdingen", func(): U._aanrijdingen()); m("U houding alle", func(): for w in U.lopers: U._houding(w, d), 0.0001); m("roof chauffeurs", func(): g.roof._chauffeurs(d)); m("roof binnenwerk", func(): g.roof._binnenwerk(d)); m("rijder.na", func(): g.rijder.na(d)); m("roof.na", func(): g.roof.na(d)); m("net", func(): g.net.tik(d)); m("spel.na", func(): g.spel.na(d)); m("jebbe", func(): g.jebbe.tick(d))
	m("rijder._dichtste", func(): g.rijder._dichtste()); m("spel.hint", func(): g.spel.hint()); m("spel._wat", func(): g.spel._wat()); m("aan_deur", func(): g.roof.aan_deur()); m("schuld", func(): g.spel.schuld.na(d)); m("leven", func(): g.spel.leven.na(d)); m("hoogte x100", func(): for i in 100: g.wereld.hoogte(Vector3(-3.5 + i, 0, 33)))
	if f == 700:
		var k := T.keys(); k.sort_custom(func(a, b): return T[a] > T[b]); for x in k: print("  %-22s %.3f ms" % [x, T[x] / 300000.0])
		print("KLAAR autos %d dichtbij %d fietsers %d lopers %d knopen %d" % [V.wagens.size(), V.wagens.filter(func(w): return w.af < 70).size(), U.fietsers.size(), U.lopers.size(), Performance.get_monitor(Performance.OBJECT_NODE_COUNT)]); return true
	return false
