extends SceneTree
## Rekentijd per beeld (zonder videokaart) terwijl je 50 km/u door de wijk gaat. Zoekt haperingen
var g; var f := 0; var l := PackedFloat32Array(); var u := 0; var erg := []
func _initialize() -> void: seed(3); g = load("res://hd/open_wereld_hd.tscn").instantiate(); root.add_child(g)
func _process(_d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; var nu := Time.get_ticks_usec()
	if f > 120: l.append((nu - u) / 1000.0); if (nu - u) > 25000: erg.append([f, (nu - u) / 1000, int(g.jebbe.position.x)])
	if f > 60: g.jebbe.position = Vector3(-240 + (f - 60) * 14.0 / 60.0, 0, 61.6); g.vorig_p = Vector3.INF; g.cam.global_position = g.jebbe.position + Vector3(-2, 1.7, 0)
	if f == 1900: l.sort(); print("KLAAR  midden %.1f ms   99%% %.1f ms   ergste %.1f ms   boven 25 ms: %d keer %s" % [l[l.size() / 2], l[int(l.size() * .99)], l[-1], erg.size(), erg.slice(0, 10)]); return true
	u = Time.get_ticks_usec(); return false
