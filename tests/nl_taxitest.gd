extends SceneTree
## De taxilijst: alles te bereiken, ook op een klein scherm, en klikken werkt
var g; var f := 0; var goed := 0; var fout := 0
func eis(ok: bool, wat: String) -> void:
	if ok: goed += 1; print("goed  ", wat)
	else: fout += 1; print("FOUT  ", wat)
func laatste() -> Vector2: var k = g.spel.kaart; var v: Rect2 = k._lijst(); return Vector2(v.get_center().x, v.position.y + (k.PLEK.size() - .5) * k.RH - k.rol)
func klik(p: Vector2, b := MOUSE_BUTTON_LEFT) -> void: var e := InputEventMouseButton.new(); e.button_index = b; e.pressed = true; e.position = p; g.spel.kaart._gui_input(e)
func _initialize() -> void: g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func _process(_d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1; var k = g.spel.kaart
	if f == 40:
		for h in [600.0, 720.0, 900.0]:
			k.size = Vector2(h * 16 / 9, h); k.open(true); k.rol = 0.0; var v: Rect2 = k._lijst(); eis(v.end.y < h and v.end.x + 12 < k.size.x, "lijst past op %d hoog" % h)
			for i in 20: klik(v.get_center(), MOUSE_BUTTON_WHEEL_DOWN)
			k.rol = clampf(k.rol, 0.0, maxf(0.0, k.PLEK.size() * k.RH - v.size.y)); eis(k.PLEK.size() * k.RH - k.rol <= v.size.y + 1, "onderste regel in beeld"); eis(v.has_point(laatste()) and k._regel(laatste()) == k.PLEK.size() - 1, "onderste regel aan te wijzen")
		var z0: float = k.zoom; klik(Vector2(300, 300), MOUSE_BUTTON_WHEEL_UP); eis(k.zoom > z0, "op de kaart zoomt het wiel nog"); klik(laatste())
	if f == 60: var q: Vector3 = k.PLEK[-1][2]; eis(not k.groot and Vector2(g.jebbe.position.x - q.x, g.jebbe.position.z - q.z).length() < 12.0, "klikken op de laatste brengt je erheen"); print("KLAAR  %d goed, %d fout" % [goed, fout]); quit(1 if fout else 0); return true
	return false
