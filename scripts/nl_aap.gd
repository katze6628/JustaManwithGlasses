extends Node
## Poep gooien (Q). Raakt het een voorbijganger, dan staat Jebbe even later op als aap. Na een paar minuten is hij weer zichzelf.
## Het aapje is een eigen beeld dat de speler volgt; het echte lijf blijft verborgen en loopt gewoon mee.
const Stem := preload("res://scripts/nl_stem.gd"); const Vies := preload("res://scripts/nl_vies.gd"); const Wereld := preload("res://scripts/nl_wereld.gd")
const DUUR := 120.0; const SNEL := 12.0
var g; var spel; var aap_t := 0.0; var koel := 0.0; var zwaai := 0.0; var was := false; var beeld: Node3D; var armen: Array = []; var benen: Array = []; var vlucht: Array = []
var bruin := StandardMaterial3D.new(); var poep := StandardMaterial3D.new()
func start(m, s) -> void:
	g = m; spel = s; bruin.albedo_color = Color(.30, .18, .09); bruin.roughness = .95; poep.albedo_color = Color(.17, .085, .03); poep.roughness = .7
	beeld = _beeld(); g.add_child(beeld); beeld.visible = false
func _bol(o: Node3D, r: float, p: Vector3, sc: Vector3, m: Material) -> void:
	var n := MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = r; s.height = r * 2.0; n.mesh = s; n.material_override = m; n.position = p; n.scale = sc; o.add_child(n)
func _stok(o: Node3D, p: Vector3, h: float, r: float, m: Material) -> Node3D:
	var q := Node3D.new(); q.position = p; o.add_child(q); var n := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = r; c.bottom_radius = r * .8; c.height = h; n.mesh = c; n.material_override = m; n.position.y = -h * .5; q.add_child(n); return q
func _beeld() -> Node3D:
	var n := Node3D.new(); var gezicht := StandardMaterial3D.new(); gezicht.albedo_color = Color(.52, .36, .27); gezicht.roughness = .8
	_bol(n, .19, Vector3(0, .86, 0), Vector3(1, 1.25, .9), bruin)
	_bol(n, .16, Vector3(0, 1.24, -.03), Vector3.ONE, bruin)
	_bol(n, .085, Vector3(0, 1.22, -.14), Vector3(1, .85, .6), gezicht)
	for z in [-1, 1]: _bol(n, .05, Vector3(z * .15, 1.30, -.01), Vector3.ONE, bruin)
	for z in [-1, 1]:
		armen.append(_stok(n, Vector3(z * .23, 1.0, 0), .55, .045, bruin))
		benen.append(_stok(n, Vector3(z * .09, .70, 0), .66, .055, bruin))
	for i in 6: _bol(n, .05 - i * .006, Vector3(0, .42 + i * .1, .16 + i * .09), Vector3.ONE, bruin)
	return n
func gooi() -> bool:
	var j = g.jebbe
	if koel > 0.0 or not j.kan_iets() or g.rijder.auto or g.rijder.mee or spel.los.hand != null or spel.film.bezig or j.ligt(): return false
	koel = .8; var ri := Vector3(-sin(g.cy), 0, -cos(g.cy)); j.draai(ri, 1.0); j._start("werp")
	var p: Vector3 = j.global_position + Vector3(0, 1.35, 0) + ri * .4; var v := ri * SNEL + Vector3(0, 4.5, 0)
	for w in g.buurt.lopers:      # een beetje hulp bij het mikken: een voorbijganger vlak voor je
		var d := Vector3(w.p.x, 0, w.p.y) - p; var af := Vector2(d.x, d.z).length()
		if af < 2.0 or af > 16.0 or ri.angle_to(Vector3(d.x, 0, d.z)) > .12: continue
		var tt := af / SNEL; v = Vector3(d.x / tt, (Wereld.hoogte(Vector3(w.p.x, 0, w.p.y)) + 1.2 - p.y) / tt + 4.905 * tt, d.z / tt); break
	var n := MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = .075; s.height = .15; n.mesh = s; n.material_override = poep; g.add_child(n); n.global_position = p
	vlucht.append({"n": n, "p": p, "v": v, "t": 0.0}); g.sfx.speel("zwiep0", p, -8, 1.2); return true
func na(dt: float) -> void:
	koel = maxf(0.0, koel - dt)
	for x in vlucht.duplicate():
		x.t += dt; x.v.y -= 9.8 * dt; x.v *= exp(-dt * .08); x.p += x.v * dt; x.n.global_position = x.p
		var gr := Wereld.hoogte(x.p); var w = _raakt(x.p, gr)
		if w or x.p.y <= gr + .03 or x.t > 6.0:
			if w: _treft(x.p, w)
			else: spel.overal.spat(Vector3(x.p.x, gr + .03, x.p.z), Vies.STRONT, 40, 1.6, .005); g.sfx.speel("splat", x.p, -4, 1.0)
			x.n.queue_free(); vlucht.erase(x)
	var in_auto: bool = g.rijder.auto != null or g.rijder.mee != null
	if aap_t > 0.0:
		aap_t -= dt
		if aap_t <= 0.0: g.rijder.zeg("Je bent weer jezelf.", 3.0)
	var aan := aap_t > 0.0 and not in_auto
	if aan: g.jebbe.visible = false
	elif was: g.jebbe.visible = not in_auto
	was = aan; beeld.visible = aan
	if aan: _volg(dt)
func _raakt(p: Vector3, gr: float):
	if p.y < gr + .1 or p.y > gr + 2.0: return null
	for w in g.buurt.lopers:
		if is_instance_valid(w.n) and w.n.visible and Vector2(p.x, p.z).distance_to(w.p) < .45: return w
	return null
func _treft(p: Vector3, w) -> void:
	spel.overal.spat(p, Vies.STRONT, 60, 2.2, .006); g.sfx.speel("splat", p, 4, .8); g.sfx.speel("poep", p, 0, .8)
	spel.scheet._vlucht(w, Vector2(g.jebbe.position.x, g.jebbe.position.z), 1); Stem.speel("film_%s_stink" % w.mens.naam, w.n, 1.6, 0.0)
	if aap_t <= 0.0: g.rijder.zeg("Je staat ineens op als aap.", 4.0)
	aap_t = DUUR
func _volg(dt: float) -> void:
	var j = g.jebbe; var lv: Vector3 = j.last_v; var s := clampf(Vector2(lv.x, lv.z).length() / 2.5, 0.0, 1.2)
	beeld.global_position = j.global_position + Vector3(0, absf(sin(zwaai)) * .05 * s, 0); beeld.rotation.y = j.yaw
	zwaai += dt * (3.0 + 5.0 * s)
	for i in 2: armen[i].rotation.x = sin(zwaai + i * PI) * .7 * s; benen[i].rotation.x = -sin(zwaai + i * PI) * .5 * s
