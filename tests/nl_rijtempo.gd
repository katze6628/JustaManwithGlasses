extends SceneTree
## Zoals een speler het merkt: zelf in de auto, ruim 100 km/u over de hoofdweg. Rekentijd per beeld, en wat er dan bezig was
const Haper := preload("res://scripts/nl_haper.gd")
var g; var f := 0; var l := PackedFloat32Array(); var u := 0; var erg := []; var som := {}; var top := {}; var w; var SN := 30.0; var x0 := 0.0
func _initialize() -> void: seed(3); g = load("res://hd/open_wereld_hd.tscn").instantiate(); root.add_child(g)
func _process(_d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; var nu := Time.get_ticks_usec()
	if f == 60:
		g.wereld.tik(Vector3(-300, 0, 61.6), true); g.jebbe.plaats(Vector3(-300, 0, 58), 0); g.vorig_p = Vector3.INF
	if f == 90:
		for q in g.verkeer.wagens.duplicate(): g.verkeer._weg(q)
		w = g.verkeer.uit_parkeervak({"p": Vector3(-300, 0, 61.6), "yaw": -PI / 2, "t": 0, "c": Color(.3, .3, .3), "k": 0, "nodes": [], "v": {"d": []}, "box": AABB()})
		g.rijder.instappen(w); g.rijder.start_t = -1.0; w.draait = true
	if f > 200:
		l.append((nu - u) / 1000.0)
		for k in Haper.deel: som[k] = som.get(k, 0) + Haper.deel[k]; top[k] = maxi(top.get(k, 0), Haper.deel[k])
		if nu - u > 13000: var b := Haper.deel.duplicate(); var k := b.keys(); k.sort_custom(func(x, y): return b[x] > b[y]); erg.append("beeld %d  %.1f ms  x %d  %s" % [f, (nu - u) / 1000.0, int(w.pos.x), k.slice(0, 4).map(func(x): return "%s %.1f" % [x, b[x] / 1000.0])])
	if f > 90: w.pos = Vector2(-300 + (f - 90) * SN / 60.0, 61.6); w.vel = Vector2(SN, 0); w.fwd = Vector2(1, 0); w.v = SN
	if f == 2300:
		l.sort(); print("KLAAR  %d km/u  midden %.1f ms   99%% %.1f ms   ergste %.1f ms   boven 13 ms: %d keer" % [SN * 3.6, l[l.size() / 2], l[int(l.size() * .99)], l[-1], erg.size()]); for e in erg.slice(0, 40): print(e)
		var k := som.keys(); k.sort_custom(func(x, y): return som[x] > som[y]); for x in k: if som[x] / l.size() > 20 or top[x] > 2500: print("  %-22s gemiddeld %.2f   ergste %.1f" % [x, som[x] / 1000.0 / l.size(), top[x] / 1000.0])
		return true
	u = Time.get_ticks_usec(); return false
