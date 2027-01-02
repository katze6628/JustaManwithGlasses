extends SceneTree
## Poep gooien (Q): raakt het een voorbijganger, dan staat Jebbe op als aap. Daarna is hij weer Jebbe.
var g; var f := 0; var fout := 0; var goed := 0
func eis(ok: bool, naam: String) -> void:
	if ok: goed += 1; print("GOED  " + naam)
	else: fout += 1; print("FOUT  " + naam)
func _initialize() -> void: seed(4); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func _process(_d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1
	if f < 3: return false
	g.gepauzeerd = true; g.verkeer.aantal = 0; g.cy = 0.0
	var A = g.spel.aap; var ri := Vector3(0, 0, -1); var jp: Vector3 = g.jebbe.position
	eis(not g.buurt.lopers.is_empty(), "er is een voorbijganger")
	if g.buurt.lopers.is_empty(): quit(); return true
	var w = g.buurt.lopers[0]; w.p = Vector2(jp.x + ri.x * 5, jp.z + ri.z * 5); if is_instance_valid(w.n): w.n.visible = true
	eis(A.gooi(), "gooien geeft true")
	eis(not A.gooi(), "tweede keer gooien direct na de eerste wordt geweigerd")
	for i in 120: A.na(1.0 / 60.0)
	eis(A.aap_t > 0.0 and A.beeld.visible, "voorbijganger geraakt: Jebbe is een aap")
	eis(not g.jebbe.visible, "het echte lijf is verborgen")
	eis(A.vlucht.is_empty(), "het projectiel is weg")
	A.aap_t = 1.0 / 60.0; A.na(1.0 / 60.0); A.na(1.0 / 60.0)
	eis(A.aap_t <= 0.0 and not A.beeld.visible and g.jebbe.visible, "na de tijd is Jebbe weer Jebbe")
	print("KLAAR  %d goed, %d fout" % [goed, fout]); quit(); return true
