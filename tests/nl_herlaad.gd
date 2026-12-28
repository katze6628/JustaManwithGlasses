extends SceneTree
## De mooie wereld drie keer achter elkaar openen, zoals via het titelscherm. Er mag geen shader stuk gaan.
var f := 0; var n := 0; var w
func _process(_d: float) -> bool:
	f += 1
	if f % 30 == 1:
		if w: w.free()
		n += 1; print("RONDE ", n)
		if n > 3: return true
		w = load("res://hd/open_wereld_hd.tscn").instantiate(); root.add_child(w)
	return false
