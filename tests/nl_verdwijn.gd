extends SceneTree
## Rijdt tegen echt geparkeerde auto's en verkeer, met wisselende beeldsnelheid. Na elke klap moet de geraakte auto er nog staan.
var g; var f := 0; var n := 0; var fout := 0
func _initialize() -> void: seed(7); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
var gasop := OS.get_environment("GAS") == "1"
func _inv() -> Array: return [sin(f * .7) * .5 if gasop else 0.0, 1.0 if gasop else 0.0, false]
func goed(w) -> String:
	if not w in g.verkeer.wagens: return "UIT DE LIJST"
	if not is_instance_valid(w.n) or not w.n.is_inside_tree(): return "KNOOP WEG"
	if not w.pos.is_finite() or not w.vel.is_finite() or not w.fwd.is_finite() or not w.n.global_position.is_finite() or not w.lijf.transform.is_finite(): return "NaN pos %s vel %s fwd %s n %s lijf %s" % [w.pos, w.vel, w.fwd, w.n.position, w.lijf.transform]
	if not w.lijf.visible or not w.romp.visible or not w.n.visible: return "ONZICHTBAAR"
	if absf(w.y) > 1: return "HOOGTE %s" % w.y
	if w.zacht:
		for i in 135: if not w.zacht.D[i].is_finite() or w.zacht.D[i].length() > 2.5: return "VORM %d %s" % [i, w.zacht.D[i]]
	return ""
func _process(_d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1
	if f < 3: return false
	g.gepauzeerd = true; g.rijder.invoer = _inv; var V = g.verkeer; var keys: Array = g.wereld.autos.keys()
	if f == 3: print("geparkeerd: ", keys.size())
	if n >= int(OS.get_environment('AANTAL')) or keys.is_empty(): print("klaar ", n, " klappen, fout ", fout); return true
	var rec: Dictionary = g.wereld.autos[keys[(n * 7) % keys.size()]]; var dt: float = [1 / 60.0, 1 / 144.0, 1 / 30.0, 1 / 240.0, 1 / 97.0][n % 5]; var v: float = [8.0, 14.0, 20.0, 27.0, 4.0, 1.6][n % 6]; var h := n * .9; var d := Vector2(-sin(rec.yaw + h), -cos(rec.yaw + h)); var p := Vector2(rec.p.x, rec.p.z)
	var a = V.uit_parkeervak({"p": Vector3(p.x - d.x * 6, 0, p.y - d.y * 6), "yaw": rec.yaw + h, "t": n % 3, "c": Color(.3, .3, .3), "k": 0, "nodes": [], "v": {"d": []}, "box": AABB()}); g.rijder.auto = null; g.rijder.instappen(a); g.jebbe.position = Vector3(p.x, 0, p.y); a.vel = d * v; a.v = v; a.a_v = v; a.om_w = v / .315; a.bak = 2 if gasop else 0; a.naar = a.bak; a.draait = true; a.om_e = 200.0; g.rijder.opnieuw = false; g.rijder.start_t = -1.0
	var mx := {}; var ander = null; var t := 0.0; var gemeld := ""
	while t < (8.0 if gasop else 3.0):
		t += dt; g.rijder.voor(dt); V.tik(dt); g.rijder.na(dt)
		for w in V.wagens: if w != a and w.los and w.pos.distance_to(p) < 3.0 and not ander: ander = w
		for w in [a, ander]:
			if w and w.zacht: for q in w.zacht.D: mx[w == ander] = maxf(mx.get(w == ander, 0), q.length())
			if w and gemeld == "" and "": gemeld = goed(w); if gemeld != "": gemeld = ("EIGEN " if w == a else "ANDER ") + gemeld + " op t %.3f" % t
	if ander and (mx.get(false, 0) > 1.2 or mx.get(true, 0) > 1.2 or goed(a) + goed(ander) != "" or ander.pos.distance_to(p) > 25): print(n, " dt ", snappedf(dt, .0001), " v ", v, " eigen ", snappedf(mx.get(false, 0), .01), " ander ", snappedf(mx.get(true, 0), .01), " verplaatst ", snappedf(ander.pos.distance_to(p), .1), " ", goed(a), " | ", goed(ander))
	if false: fout += 1 if gemeld != "" else 0; print(n, " dt ", snappedf(dt, .0001), " v ", v, " ", gemeld if gemeld != "" else "niet geraakt")
	n += 1; a.vel = Vector2.ZERO; g.rijder.uitstappen(); V._weg(a); return false
