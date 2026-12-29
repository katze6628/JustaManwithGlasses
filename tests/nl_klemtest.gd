extends SceneTree
## Klem tussen een auto en een bankje/muur/heg: Jebbe mag nooit dwars door iets heen of verspringen
var g; var f := 0; var i := 0; var t := 0; var fout := 0; var L: Array = []; var a: AABB; var kant := 1.0; var w; var las := 0; var stuk := 0
func _initialize() -> void: seed(3); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func _process(_d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1
	if f == 4: g.verkeer.aantal = 0; g.buurt.aantal_l = 0; g.buurt.aantal_f = 0; g.dag.loopt = false; g.jebbe.plaats(Vector3(-3.5, 0, 31), 0); g.vorig_p = Vector3.INF
	if f < 60: return false
	if L.is_empty():
		for k in g.wereld.vakken: for d: AABB in g.wereld.vakken[k].d: if d.size.y > .35 and d.size.y < 3.5 and minf(d.size.x, d.size.z) < .8 and maxf(d.size.x, d.size.z) > 1.4 and Vector2(d.get_center().x, d.get_center().z).length() < 90.0: L.append(d)
		seed(5); L.shuffle(); L = L.slice(0, 40); print("BLOKKEN ", L.size())
	if t == 0:
		if i >= L.size(): print("KLAAR  %d getest, %d fout" % [i, fout]); quit(1 if fout else 0); return true
		a = L[i]; kant = 1.0 if i % 2 else -1.0; var c := a.get_center(); var smal_x := a.size.x < a.size.z
		var n := Vector3(1, 0, 0) if smal_x else Vector3(0, 0, 1); var half := (a.size.x if smal_x else a.size.z) * .5
		g.jebbe.plaats(Vector3(c.x, 0, c.z) + n * kant * (half + .32), 0); g.vorig_p = Vector3.INF; las = 0; stuk = 0
		w = [n, half, c]
	# een onzichtbare kracht duwt hem er elk beeld tegenaan, zoals een auto
	var p: Vector3 = g.jebbe.position; var na: Vector3 = g.wereld.duw_veilig(p, p - w[0] * kant * .9, .30)
	var s0: float = (p - w[2]).dot(w[0]) * kant; var s1: float = (na - w[2]).dot(w[0]) * kant
	if s0 > 0 and s1 < 0 and absf((na - w[2]).dot(Vector3(w[0].z, 0, w[0].x))) < maxf(a.size.x, a.size.z) * .5: stuk += 1
	t += 1
	if t > 8:
		t = 0; i += 1
		if stuk: fout += 1; print("FOUT door ", a, " ", stuk)
	return false
