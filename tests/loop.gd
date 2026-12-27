extends SceneTree
## meet hoe rustig Jebbe loopt en staat na een gevecht: schokken per gewricht (m/beeld^2)
func _init() -> void:
	var W = load("res://scripts/wereld.gd"); var F = load("res://scripts/fighter.gd"); var M = load("res://scripts/moves.gd")
	var stub := GDScript.new(); stub.source_code = "extends Node3D\nvar wereld; var sfx\nfunc speel(_a,_b,_c=0.0,_d=1.0): pass\nfunc stap(_a,_b,_c): pass\nfunc lijf_valt(_a,_b,_c): pass\nfunc plank_valt(_a): pass\nfunc drup(_a): pass\nfunc contact_speciaal(_a,_b): pass\n"; stub.reload()
	var g = stub.new(); g.sfx = g; root.add_child(g); var w = W.new(); w.plek = 0; g.wereld = w; g.add_child(w); await process_frame
	for geval in ["fris staan", "gewond staan", "gewond lopen", "gewond lopen, lijk achter hem", "gewond staan, lijk achter hem", "uitgeput lopen"]:
		seed(3); var f = F.new(); g.add_child(f); f.setup(load("res://assets/mens/jebbe.res"), g); f.speler = true; f.plaats(Vector3(0, 0, 0), 0); f.basis_houding = M.RELAX; f.snelheid = 2.55
		if geval.begins_with("gewond"): f.hp = 30
		if geval.begins_with("uitgeput"): f.adem = 5
		var ov = null; var oo = null; var som := {}; var n := 0; var sw := 0
		for q in 240:
			f.wil.move = Vector3(.02 * sin(q * .1), 0, 1.0).normalized() if geval.contains("lopen") else Vector3.ZERO
			f.look_point = f.position + Vector3(.05 * sin(q * .9), .2, 1.2 - f.position.z * 0) if false else (Vector3(.0, .15, -3.5) if geval.contains("lijk") else Vector3.ZERO)
			f.tick(1.0 / 60); var j: Array = []
			for i in [4, 7, 10, 0, 13, 16]: j.append(f.to_l(f.jp[i] if i != 4 else f.hoofd()))
			if q > 90:
				if oo != null and ov != null:
					for i in 6: var a: float = ((j[i] - oo[i]) - ov[i]).length(); som[i] = som.get(i, 0.0) + a
					n += 1
			if oo != null: ov = range(6).map(func(i): return j[i] - oo[i])
			oo = j
		print("%-34s hoofd %.2f  handL %.2f  handR %.2f  heup %.2f  voetL %.2f voetR %.2f  (mm schok/beeld)" % [geval, som[0] / n * 1000, som[1] / n * 1000, som[2] / n * 1000, som[3] / n * 1000, som[4] / n * 1000, som[5] / n * 1000]); f.queue_free()
	quit()
