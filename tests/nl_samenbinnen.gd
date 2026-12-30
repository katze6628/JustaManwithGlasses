extends SceneTree
## Met zijn tweeen ieder een eigen huis in: niemand staat in het huis van de ander, en buiten zie je elkaar weer
var H; var G; var f := 0; var t := 0.0; var goed := 0; var fout := 0; var na_ := -1.0; var fase := 0; var t2 := 0.0; const W2 := 4.8
func _initialize() -> void:
	seed(4)
	for n in ["H", "G"]: var k := Node.new(); k.name = n; root.add_child(k); set_multiplayer(MultiplayerAPI.create_default_interface(), "/root/" + n)
	H = _w("H"); G = _w("G")
func _w(n: String): var s = load("res://scenes/open_wereld.tscn").instantiate(); s.name = "W"; root.get_node(n).add_child(s); return s
func eis(ok: bool, wat: String) -> void:
	if ok: goed += 1; print("goed  ", wat)
	else: fout += 1; print("FOUT  ", wat)
func zet(g, x: float, z: float) -> void: var p := Vector3(6000 + x, 0, z); p.y = g.wereld.grond(p); g.wereld.tik(p, true); g.jebbe.plaats(p, 0); g.vorig_p = Vector3.INF
func _process(d: float) -> bool:
	if not H.is_node_ready() or not G.is_node_ready(): return false
	f += 1; t += d
	if f == 5:
		for w in [H, G]: w.net.mij = w.name
		H.kies_karakter("jebbe"); G.kies_karakter("juan"); H.net.host(); zet(H, 3388, 6190); zet(G, 3390, 6192)
	if f == 8: G.net.verbind("127.0.0.1")
	if f < 12 or t < 8.0: return false
	if t < 60.0 and (H.net.spelers.is_empty() or G.net.spelers.is_empty() or not H.net.spelers.values()[0].klaar or not G.net.spelers.values()[0].klaar): return false
	if na_ < 0.0: na_ = t; print("verbonden na %.0f s" % t)
	if t - na_ < 12.0: return false
	if fase == 0:
		for w in [H, G]:
			var b = w.spel.binnen; var dl: Array = []; for v in w.wereld.vakken.values(): dl.append_array(v.get("deuren", []))
			eis(dl.size() > 0, "deuren"); b.deur = {"p": dl[0][0], "n": dl[0][1]}; b.id = b.nummer(dl[0][0]) + (0 if w == H else 7); b._naar_binnen(true)
		fase = 1; t2 = t; return false
	if fase == 1 and t - t2 < 3.0: return false
	if fase == 1:
		eis(H.spel.binnen.st == "in" and G.spel.binnen.st == "in", "allebei binnen"); eis(H.jebbe.position.distance_to(G.jebbe.position) > 300.0, "ieder in zijn eigen huis (%.0f m uit elkaar)" % H.jebbe.position.distance_to(G.jebbe.position))
		for w in [H, G]: var u: Vector3 = w.wereld.duw_stil(w.spel.binnen.O + Vector3(-W2, 0, 0), .3); eis(u.x > w.spel.binnen.O.x - W2 + .1, "de muren doen het")
		H.spel.binnen.eruit(); G.spel.binnen.eruit(); fase = 2; t2 = t; return false
	if t - t2 < 3.0: return false
	for q in [[H, G], [G, H]]:
		var s = q[0].net.spelers.values()[0] if q[0].net.spelers.size() else null; eis(s != null and s.klaar, "verbonden")
		if s: eis(s.p.distance_to(Vector2(q[1].jebbe.position.x, q[1].jebbe.position.z)) < 1.0 and s.lijf != null and absf(s.lijf.n.position.y - q[1].jebbe.position.y) < .3, "ziet de ander op de goede plek, hoogte %.2f tegen %.2f" % [s.lijf.n.position.y if s.lijf else -9.0, q[1].jebbe.position.y])
		if s and s.lijf: var kh: float = s.lijf.mens.loc[4].y; eis(kh > 1.3 and kh < 1.9, "hoofd op %.2f m boven de voeten" % kh)
		eis(q[0].verkeer.wagens.size() > 0, "%d auto's" % q[0].verkeer.wagens.size()); eis(q[0].buurt.lopers.size() > 3, "%d mensen" % q[0].buurt.lopers.size())
	print("KLAAR  %d goed, %d fout" % [goed, fout]); quit(1 if fout else 0); return true
