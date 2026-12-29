extends SceneTree
## Een drukke straathoek: veel verkeer, fietsers en mensen, plus zes gewonden op de grond. Rekentijd per beeld per onderdeel
const Haper := preload("res://scripts/nl_haper.gd")
var g; var f := 0; var l := PackedFloat32Array(); var u := 0; var som := {}; var top := {}; var fase := 0
func _initialize() -> void: seed(3); g = load("res://hd/open_wereld_hd.tscn").instantiate(); root.add_child(g)
func uit(n: String) -> void:
	l.sort(); print("KLAAR %s  midden %.1f ms   99%% %.1f ms   ergste %.1f ms" % [n, l[l.size() / 2], l[int(l.size() * .99)], l[-1]])
	var k := som.keys(); k.sort_custom(func(x, y): return som[x] > som[y]); for x in k.slice(0, 7): print("  %-22s gemiddeld %.2f   ergste %.1f" % [x, som[x] / 1000.0 / l.size(), top[x] / 1000.0])
	l.clear(); som = {}; top = {}
func _process(_d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; var nu := Time.get_ticks_usec()
	if f == 30: g.jebbe.plaats(Vector3(-3.5, 0, 33), 0); g.vorig_p = Vector3.INF
	if f > 400:
		l.append((nu - u) / 1000.0)
		for k in Haper.deel: som[k] = som.get(k, 0) + Haper.deel[k]; top[k] = maxi(top.get(k, 0), Haper.deel[k])
	if f == 1100:
		uit("druk"); for i in 6: var w = g.buurt._maak_loper(["henk", "sanne", "daan", "mei", "mehmet", "truus"][i], i, ""); w.p = Vector2(-4 + i * 1.2, 30); g.buurt.lopers.append(w); g.spel.geweld.neer(w, Vector3(0, .5, -2))
	if f == 1350: uit("zes vallen")
	if f == 2000: uit("zes liggen"); print("nodes %d  objecten %d  mensen %d fietsers %d autos %d" % [Performance.get_monitor(Performance.OBJECT_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_COUNT), g.buurt.lopers.size(), g.buurt.fietsers.size(), g.verkeer.wagens.size()]); return true
	u = Time.get_ticks_usec(); return false
