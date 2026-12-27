extends SceneTree
## Rit in de echte wijk: beeld tijdens het rijden, bij de klap en na het uitstappen.
var g; var f := 0; var t := 0.0; var a; var n := 0; var wacht := 0; const DT := 1.0 / 60; var inv := [0.0, 1.0, false]; const T := [2.5, 5.2, 5.6, 9.0]; var klap_t := -1.0; var klaar := false
func _initialize() -> void: seed(4); g = load("res://scenes/open_wereld.tscn").instantiate(); root.add_child(g)
func _inv() -> Array: return inv
func _process(_d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1
	if f == 3:
		g.gepauzeerd = true; g.rijder.bakstand = 1; g.wereld.tik(Vector3(300, 0, 61), true); a = g.verkeer.uit_parkeervak({"p": Vector3(272, 0, 61.6), "yaw": -PI / 2, "t": 0, "c": Color(.32, .035, .035), "k": 2, "nodes": [], "v": {"d": []}, "box": AABB()}); g.jebbe.position = Vector3(270, 0, 61.6); g.rijder.invoer = _inv; g.rijder.instappen(a); g.rijder.start_t = .3; a.bak = 1; a.naar = 1
		for w in g.verkeer.wagens.duplicate(): if w != a and w.f.distance_to(Vector2(300, 61.6)) < 60: g.verkeer._weg(w)
	if f < 4: return false
	if wacht > 0:
		wacht -= 1
		if wacht == 0:
			root.get_texture().get_image().save_png("/tmp/kf/%02d.png" % n); n += 1
			if n >= 5: return true
		return false
	var uur := Time.get_ticks_usec(); var k := 0; var stop := false
	while not stop:
		k += 1; t += DT
		if a.naar < 4 and a.toeren > 5200 and a.wisselt <= 0 and g.rijder.auto: g.rijder.schakel(a.naar + 1)
		if a.pos.x > 318 and klap_t < 0: inv = [-.55, 1.0, false]
		if a.klap > 2 and klap_t < 0: klap_t = t; inv = [0.0, 0.0, false]
		g.rijder.voor(DT); g.verkeer.tik(DT); g.buurt.tik(DT); if g.rijder.auto: g.rijder.camera(DT)
		g.rijder.na(DT)
		match n:
			0: stop = t > 3.0
			1: stop = a.pos.x > 325 or klap_t > 0
			2: stop = klap_t > 0 and t > klap_t + .15
			3: stop = klap_t > 0 and t > klap_t + 3.0
			4: stop = true
		if t > 25: stop = true
	if n == 4: g.rijder.uitstappen(); var p := Vector3(a.pos.x, .7, a.pos.y); g.jebbe.tick(DT); g.cam.global_position = p + Vector3(-a.fwd.y, 0, a.fwd.x) * 3.2 + Vector3(a.fwd.x, 0, a.fwd.y) * 4.0 + Vector3(0, 1.3, 0); g.cam.look_at(p)
	print("foto ", n, " t ", snappedf(t, .1), " v ", int(a.vel.length() * 3.6), " gang ", a.naar, " toer ", int(a.toeren), " pos ", a.pos, " kort ", a.kort, " auto's ", g.verkeer.wagens.size()); wacht = 3; return false
