extends SceneTree
## Duiven: komen aanvliegen, lopen rond, gaan de lucht in als je komt, nooit in een muur en nooit verspringen
var g; var f := 0; var t := 0.0; var fout := 0; var mx := 0; var op := 0; var vp := {}; var sprong := 0; var in_muur := 0; var land := 0
func _initialize() -> void: seed(9); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func _process(d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; t += d
	if f == 4: g.dag.uur = 12.0; g.dag.loopt = false; g.dag.weer = 0; g.dag.meteen(); g.jebbe.plaats(Vector3(-3.5, 0, 31), 0); g.vorig_p = Vector3.INF
	if f < 30: return false
	var D = g.spel.duiven; mx = maxi(mx, D.zwermen.size()); var nu := {}
	for z in D.zwermen:
		for i in z.v.size():
			var q: Dictionary = z.v[i]; var k := [z.mi.get_instance_id(), i]; nu[k] = q.p
			if not q.p.is_finite(): fout += 1
			if vp.has(k) and vp[k].distance_to(q.p) > 1.1: sprong += 1; if sprong < 4: print("SPRONG ", vp[k], q)
			if q.st == 0 and f % 20 == 0 and g.wereld.duw_stil(q.p, .05).distance_to(q.p) > .02: in_muur += 1
		if z.v.all(func(q): return q.st == 0):
			land += 1
			if land % 500 == 0: var was: Vector2 = z.p; g.jebbe.plaats(Vector3(z.p.x + 1.5, 0, z.p.y), 0); g.vorig_p = Vector3.INF; D.t = 0.0; D.na(.016); if z.v.all(func(q): return q.st == 1): op += 1
	vp = nu
	if t > 90.0: print("zwermen max %d, opgevlogen %d, geland-beelden %d, sprongen %d, in muur %d" % [mx, op, land, sprong, in_muur]); print("KLAAR  4 getest, %d fout" % (int(mx == 0) + int(op == 0) + int(sprong > 0) + int(in_muur > 3) + fout)); return true
	return false
