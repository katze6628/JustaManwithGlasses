extends SceneTree
## Met zijn tweeen in Bolle: ziet de een de ander op de goede hoogte, en lopen er bij allebei mensen en auto's?
var H; var G; var f := 0; var t := 0.0; var goed := 0; var fout := 0; var na_ := -1.0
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
	for q in [[H, G], [G, H]]:
		var s = q[0].net.spelers.values()[0] if q[0].net.spelers.size() else null; eis(s != null and s.klaar, "verbonden")
		if s: eis(s.p.distance_to(Vector2(q[1].jebbe.position.x, q[1].jebbe.position.z)) < 1.0 and s.lijf != null and absf(s.lijf.n.position.y - q[1].jebbe.position.y) < .3, "ziet de ander op de goede plek, hoogte %.2f tegen %.2f" % [s.lijf.n.position.y if s.lijf else -9.0, q[1].jebbe.position.y])
		if s and s.lijf: var kh: float = s.lijf.mens.loc[4].y; eis(kh > 1.3 and kh < 1.9, "hoofd op %.2f m boven de voeten" % kh)
		eis(q[0].verkeer.wagens.size() > 3, "%d auto's" % q[0].verkeer.wagens.size()); eis(q[0].buurt.lopers.size() > 3, "%d mensen" % q[0].buurt.lopers.size())
	print("KLAAR  %d goed, %d fout" % [goed, fout]); quit(1 if fout else 0); return true
