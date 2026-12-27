extends SceneTree
## valt duizend keer tegen muren en staat weer op: hoe ver komt een lichaam buiten de muur?
func _init() -> void:
	var W = load("res://scripts/wereld.gd"); var F = load("res://scripts/fighter.gd")
	var stub := GDScript.new(); stub.source_code = "extends Node3D\nvar wereld; var sfx; var max_n := 0\nfunc speel(_a,_b,_c=0.0,_d=1.0): pass\nfunc stap(_a,_b,_c): pass\nfunc lijf_valt(_a,_b,_c): pass\nfunc plank_valt(_a): pass\nfunc drup(_a): pass\nfunc contact_speciaal(_a,_b): pass\n"; stub.reload()
	var g = stub.new(); g.sfx = g; root.add_child(g); var erg := 0.0; var spr := 0.0; var n := 0; var wie := {}; var muur := 0.0; var gr := 0
	for plek in [1, 0, 4]:
		var w = W.new(); w.plek = plek; g.wereld = w; g.add_child(w)
		await process_frame
		for k in 60:
			seed(k * 7 + plek); var f = F.new(); g.add_child(f); f.setup(load("res://assets/mens/%s.res" % ["gert", "kevin", "jebbe"][k % 3]), g)
			var z := randf_range(-9, 12); f.plaats(w.duw_uit(Vector3((w.B - .4) * (1.0 if k % 2 else -1.0) if k % 4 < 2 else randf_range(-w.B, w.B), 0, z), .3), randf() * TAU); f.in_gevecht = true
			for q in 20: f.tick(.0166)
			f.val(Vector3(randf_range(-3, 3), 0, randf_range(-3, 3)), Vector3.ZERO)
			for q in 100: f.tick(.0166)
			f.sta_op(); var oud: PackedVector3Array = f.jp.duplicate()
			for q in 110:
				f.tick(.0166)
				for i in [0, 2, 4, 7, 10, 13, 16]:
					var d: Vector3 = w.duw_uit(f.jp[i], .0) - f.jp[i]; d.y = 0
					muur = maxf(muur, absf(f.jp[i].x) - w.B)
					if d.length() > erg: erg = d.length(); wie = {"plek": plek, "k": k, "bot": i, "st": f.state, "q": q}
					if i == 0 and q > 2: spr = maxf(spr, (f.jp[0] - oud[0]).length()); gr += int((f.jp[0] - oud[0]).length() > .08)
				oud = f.jp.duplicate()
			n += 1; f.queue_free()
		w.queue_free()
	print("MUUR proeven %d  diepst buiten muur/doos %.3f m  grootste sprong heup %.3f m per beeld %s  door echte muur %.3f  beelden>8cm %d" % [n, erg, spr, wie, muur, gr]); quit()
