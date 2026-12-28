extends SceneTree
var g; var f := 0
func _initialize() -> void: g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func _process(_d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1
	if f == 3: g.verkeer.aantal = 0; g.net.kamer.met_upnp = false; g.net.open(); g.net.toon_code("K7RT-M2QX"); g.net._zeg("Je kamer is open. Geef de code K7RT-M2QX aan de ander.\nWachten op de ander."); g.spel.conditie.lucht = .4
	if f == 8: root.get_texture().get_image().save_png("/tmp/menu.png"); return true
	return false
