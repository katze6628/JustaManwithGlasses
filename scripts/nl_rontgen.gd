extends CanvasLayer
## Wie helemaal is neergeslagen, komt even als rontgenfoto in beeld: zijn eigen houding, zijn echte breuken, met wat het is en waardoor.
const Mens := preload("res://scripts/nl_mens.gd"); const F := preload("res://scripts/fighter.gd"); const O_ := preload("res://scripts/nl_menudelen.gd"); const Slacht := preload("res://scripts/nl_slachtoffer.gd")
var g; var spel; var vak: Control; var vp: SubViewport; var cam: Camera3D; var teken: Control; var kop: Label; var t := -1.0; var merk: Array = []; var duur := 9.0; var n := 0; var bezig = null; var m; var draai := 0.0; var midden := Vector3.ZERO; var as_ := Vector3.RIGHT
func start(x, s) -> void: g = x; spel = s; layer = 8; visible = false
func na(dt: float) -> void:
	if t < 0.0: _zoek(); return
	t += dt; var in_ := smoothstep(0.0, .45, t) * smoothstep(duur, duur - .5, t); vak.modulate.a = in_; vak.position.x = get_viewport().get_visible_rect().size.x - (vak.size.x + 28.0) * lerpf(.86, 1.0, in_)
	draai = sin(t * .55) * .22; cam.look_at_from_position(midden + (Vector3.UP * cos(draai) + as_.cross(Vector3.UP).normalized() * sin(draai)) * 3.0, midden, -as_.cross(Vector3.UP).normalized() if absf(as_.dot(Vector3.UP)) < .9 else Vector3.FORWARD); teken.queue_redraw()
	while n < merk.size() and t > 1.0 + n * .75: g.sfx.speel("knap%d" % (n % 2), g.jebbe.position + Vector3(0, 1.4, 0), -9, .8); n += 1
	if t >= duur or spel.film.bezig or g.verkeer.rijdt: _weg()
func _weg() -> void:
	t = -1.0; visible = false; bezig = null
	if vak: vak.queue_free(); vak = null
func _zoek() -> void:
	if spel.film.bezig or g.verkeer.rijdt or spel.geweld.werk: return
	for s in g.buurt.slacht:
		if s.af > 9.0 or not s.klaar_ or s.rest < .8 or s.kop_af or s.has_meta("doek") or s.letsel.is_empty() or s.gebeld > 0.0: continue
		if not (s.has_meta("straat") or s.steken > 0 or s.teller.size()) or s.laatst < 1.3: continue
		var som := 0; for k in s.letsel: som += s.letsel[k].ais
		var o: int = s.get_meta("foto", 0); if som < 3 or o > 0 and som < o + 4: continue
		if s.bewust > .5 and s.iss < 4: continue
		s.set_meta("foto", som); toon(s); return
func _punt(s, k: String) -> Vector3:
	## plek van een letsel op het lijf, in de ruimte van het lijf
	var L: Array = m.loc; var B: Array = m.B; var z := 1 if k.ends_with("1") else 0; var a := 5 + z * 3; var b := 11 + z * 3
	if k.begins_with("arm"): return (L[a + 1] as Vector3).lerp(L[a + 2], .5)
	if k.begins_with("pols") or k.begins_with("vinger"): return L[a + 2]
	if k.begins_with("sleutel"): return (L[a] as Vector3).lerp(L[2], .3)
	if k.begins_with("been"): return (L[b + 1] as Vector3).lerp(L[b + 2], .5)
	if k.begins_with("knie"): return L[b + 1]
	if k.begins_with("dij"): return (L[b] as Vector3).lerp(L[b + 1], .5)
	if k.begins_with("enkel") or k.begins_with("voet"): return L[b + 2]
	match k:
		"neus": return L[4] + B[4] * Vector3(0, .055, -.10)
		"kaak": return L[4] + B[4] * Vector3(.02, .0, -.07)
		"oogkas", "wenk": return L[4] + B[4] * Vector3(.035, .075, -.075)
		"hoofd": return L[4] + B[4] * Vector3(-.03, .14, -.02)
		"nek", "hals": return L[3]
		"borst": return L[2] + B[2] * Vector3(.09, .02, -.05)
		"milt": return L[1] + B[1] * Vector3(-.09, .10, -.03)
		"bekken", "heup": return L[0] + B[0] * Vector3(.07, .0, -.02)
	return L[1] + B[1] * Vector3(0, .05, -.05)
func toon(s) -> void:
	bezig = s; t = 0.0; n = 0; visible = true; var sc: Vector2 = get_viewport().get_visible_rect().size; var br := minf(620.0, sc.x * .40); var ho := br * .66
	vak = Control.new(); vak.size = Vector2(br, ho); vak.position = Vector2(sc.x, (sc.y - ho) * .42); vak.mouse_filter = Control.MOUSE_FILTER_IGNORE; vak.clip_contents = true; add_child(vak); var ach := Panel.new(); ach.size = vak.size; ach.add_theme_stylebox_override("panel", O_.vlak(Color(.004, .010, .020, .96), 6, Color(.55, .70, .82, .35), 1)); ach.mouse_filter = Control.MOUSE_FILTER_IGNORE; vak.add_child(ach)
	vp = SubViewport.new(); vp.own_world_3d = true; vp.size = Vector2i(int(br * 1.5), int(ho * 1.5)); vp.msaa_3d = Viewport.MSAA_4X; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; vp.transparent_bg = true; vak.add_child(vp)
	var beeld := TextureRect.new(); beeld.texture = vp.get_texture(); beeld.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; beeld.stretch_mode = TextureRect.STRETCH_SCALE; beeld.mouse_filter = Control.MOUSE_FILTER_IGNORE; vak.add_child(beeld); beeld.size = vak.size
	m = Mens.new(); vp.add_child(m); m.maak(s.mens.naam, Color.WHITE, 0.0, Color.WHITE); for i in 17: m.B[i] = s.mens.B[i]; m.loc[i] = s.mens.loc[i]
	for i in 12: if i < s.mens.HB.size(): m.HB[i] = s.mens.HB[i]
	m.heup = s.mens.heup; m.breuk = s.mens.breuk.duplicate(); m.Bb = s.mens.Bb.duplicate(); m.klaar(); m.ver_.visible = false; m.mi.visible = true
	var xm := ShaderMaterial.new(); xm.shader = load("res://shaders/xlijf.gdshader"); for q in [m.mi, m.hand[0]]: q.material_override = xm
	_botten(s); var ma: float = m.maat; midden = Vector3.ZERO; for i in 17: midden += m.loc[i] * ma / 17.0
	as_ = (m.loc[4] - (m.loc[13] + m.loc[16]) * .5); as_.y = 0.0; as_ = as_.normalized() if as_.length() > .1 else Vector3.RIGHT
	var ver := .6; for i in 17: ver = maxf(ver, absf((m.loc[i] * ma - midden).dot(as_)) + .18)
	cam = Camera3D.new(); vp.add_child(cam); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.keep_aspect = Camera3D.KEEP_WIDTH; cam.size = ver * 2.5; cam.near = .05; cam.far = 8.0; cam.current = true
	var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(.004, .010, .020); cam.environment = e
	merk = []; var ks: Array = s.letsel.keys().filter(func(k): return k != "schaaf" and k != "blauw"); ks.sort_custom(func(a, b): return s.letsel[a].ais > s.letsel[b].ais); if ks.is_empty(): ks = s.letsel.keys()
	for k in ks.slice(0, 6): merk.append({"p": _punt(s, k) * ma, "deel": s.letsel[k].deel, "wat": s.letsel[k].wat, "erg": s.letsel[k].ais})
	duur = 6.0 + merk.size() * 1.1
	teken = Control.new(); teken.size = vak.size; teken.mouse_filter = Control.MOUSE_FILTER_IGNORE; vak.add_child(teken); teken.draw.connect(_teken)
	kop = O_.tekst(vak, "%s, %d jaar" % [str(Slacht.NAAM.get(s.naam, s.naam)).capitalize(), Slacht.LEEFTIJD.get(s.naam, 40)], 15, Color(.70, .82, .92, .85), true); kop.position = Vector2(16, 10)
func _teken() -> void:
	var f: Font = O_.letter(); var W: Vector2 = vak.size; var k := W.x / vp.size.x; var li := 0; var re := 0
	var y := fmod(t * W.y * .55, W.y * 1.6); if t < 3.0 and y < W.y: teken.draw_rect(Rect2(0, y - 2, W.x, 3), Color(.55, .80, 1.0, .35)); teken.draw_rect(Rect2(0, y - 26, W.x, 24), Color(.55, .80, 1.0, .05))
	for i in n:
		var q: Dictionary = merk[i]; var p: Vector2 = cam.unproject_position(q.p) * k; var a := clampf((t - 1.0 - i * .75) * 4.0, 0, 1); var links: bool = i % 2 == 0; var rij := li if links else re; if links: li += 1
		else: re += 1
		var r := 9.0 + 5.0 * (1.0 - a) + sin(t * 4.0 + i) * 1.2; var kl := Color(1.0, .16, .10, a) if q.erg >= 3 else Color(1.0, .52, .18, a)
		teken.draw_circle(p, r * 1.7, Color(kl, .16 * a)); teken.draw_arc(p, r, 0, TAU, 28, kl, 1.8, true)
		var tx := 16.0 if links else W.x * .56; var ty := (64.0 + rij * 50.0) if links else (W.y - 34.0 - (2 - mini(rij, 2)) * 50.0); var br := W.x * .42
		teken.draw_line(p + (Vector2(tx + 6, ty + 4) - p).normalized() * r, Vector2(tx + 6, ty + (6 if ty < p.y else -30)), Color(kl, .45 * a), 1.0, true); teken.draw_string(O_.letter(true), Vector2(tx, ty - 14), q.deel, HORIZONTAL_ALIGNMENT_LEFT, br, 15, Color(.92, .95, 1.0, a))
		teken.draw_multiline_string(f, Vector2(tx, ty + 2), q.wat, HORIZONTAL_ALIGNMENT_LEFT, br, 12, 2, Color(.70, .80, .90, a * .9))
func _botten(s) -> void:
	## het echte skelet in dezelfde houding. Wat gebroken is, staat ook echt scheef
	var bm: ArrayMesh = load("res://assets/botten.res"); var bj: PackedVector3Array = bm.get_meta("joints"); var sk := Skeleton3D.new(); m.add_child(sk); sk.scale = Vector3.ONE * m.maat; var skin := Skin.new(); var L: Array = m.loc; var B: Array = m.B; var le: Dictionary = s.letsel
	for i in 41:
		sk.add_bone("b%d" % i); var spil: Vector3 = bj[i] if i < 17 else (bj[F.HULP[i - 17]] if i < 29 else (F.SPIL[i - 29] if i < 38 else bj[6 if i < 40 else 9])); skin.add_bind(i, Transform3D(Basis(), -spil)); var p: Vector3; var b: Basis
		if i < 17: p = L[i]; b = B[i]
		elif i < 29: p = L[F.HULP[i - 17]]; b = m.HB[i - 17]
		elif i < 38:
			var j := 2 if i in [35, 36] else 4; var v := Vector3.ZERO; var r := Basis(); b = B[j]; var kaak_: bool = le.has("kaak") or le.has("hoofd") and le.hoofd.ais >= 4
			if i in [29, 30, 31] and kaak_: v = [Vector3(-.006, -.008, .004), Vector3(.013, -.013, .006), Vector3(.008, .002, .006)][i - 29]; r = Basis.from_euler([Vector3(.1, .16, .14), Vector3(.16, .1, .26), Vector3(.05, -.12, -.1)][i - 29])
			if i in [32, 33] and le.has("oogkas") and i == 32: v = Vector3(.007, -.005, .015); r = Basis.from_euler(Vector3(.12, .34, .14))
			if i == 34 and le.has("neus"): v = Vector3(.009, -.004, .009); r = Basis.from_euler(Vector3(.35, .3, .7))
			if i in [35, 36] and le.has("borst"): var z := -1.0 if i == 36 else 1.0; v = Vector3(.020 * z, -.006, 0); r = Basis.from_euler(Vector3(.10, .22 * z, .16 * z))
			p = L[j] + B[j] * (spil - bj[j] + v); b = B[j] * r
		else:
			var a := 6 if i < 40 else 9; var kn: bool = le.has("arm%d" % (0 if a == 6 else 1)) and le["arm%d" % (0 if a == 6 else 1)].ais >= 2; p = L[a]; b = B[a]
			if kn and i in [38, 40]: var h: Vector3 = (bj[a + 1] - bj[a]) * .5; var r := Basis(Vector3.BACK, .42); p = L[a] + B[a] * (h - r * h + Vector3(.006, 0, .008)); b = B[a] * r
		sk.set_bone_rest(i, Transform3D(Basis(), spil)); sk.set_bone_pose_position(i, p); sk.set_bone_pose_rotation(i, b.get_rotation_quaternion())
	var x := MeshInstance3D.new(); x.mesh = bm; sk.add_child(x); x.skin = skin; x.skeleton = NodePath(".."); x.extra_cull_margin = 2.0; var bo := ShaderMaterial.new(); bo.shader = load("res://shaders/xbot.gdshader"); x.material_override = bo
