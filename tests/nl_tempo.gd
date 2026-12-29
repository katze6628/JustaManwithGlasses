extends SceneTree
## Rekentijd per beeld (zonder videokaart) terwijl je door de wijk gaat: rijden, lopen. Zegt per hapering welk onderdeel het was
const Haper := preload("res://scripts/nl_haper.gd")
var g; var f := 0; var l := PackedFloat32Array(); var u := 0; var erg := []; var som := {}; var top := {}
func _initialize() -> void: seed(3); g = load("res://hd/open_wereld_hd.tscn").instantiate(); root.add_child(g)
func _process(_d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; var nu := Time.get_ticks_usec()
	if f > 121:
		l.append((nu - u) / 1000.0)
		for k in Haper.deel: som[k] = som.get(k, 0) + Haper.deel[k]; top[k] = maxi(top.get(k, 0), Haper.deel[k])
		if nu - u > 12000: var b := Haper.deel.duplicate(); var k := b.keys(); k.sort_custom(func(x, y): return b[x] > b[y]); erg.append("beeld %d  %.1f ms  x %d  %s" % [f, (nu - u) / 1000.0, g.jebbe.position.x, k.slice(0, 4).map(func(x): return "%s %.1f" % [x, b[x] / 1000.0])])
	if f > 60: g.jebbe.position = Vector3(-240 + (f - 60) * 28.0 / 60.0, 0, 61.6); g.jebbe.plaats(g.jebbe.position, 0.0); g.vorig_p = Vector3.INF; g.cam.global_position = g.jebbe.position + Vector3(-2, 1.7, 0)
	if f == 3000:
		l.sort(); print("KLAAR  midden %.1f ms   99%% %.1f ms   ergste %.1f ms   boven 12 ms: %d keer" % [l[l.size() / 2], l[int(l.size() * .99)], l[-1], erg.size()]); for e in erg.slice(0, 40): print(e)
		var k := som.keys(); k.sort_custom(func(x, y): return som[x] > som[y]); for x in k: print("  %-22s gemiddeld %.2f   ergste %.1f" % [x, som[x] / 1000.0 / l.size(), top[x] / 1000.0])
		return true
	u = Time.get_ticks_usec(); return false
