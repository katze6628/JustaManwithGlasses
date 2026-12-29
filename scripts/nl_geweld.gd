extends Control
## Geweld tegen voorbijgangers: slaan, steken, botten breken. Alles is een keuze van de speler. Zwaar letsel gebeurt alleen zolang de muisknop
## ingedrukt blijft: loslaten is ophouden. Wie nog kan lopen, vlucht of vecht terug. 112 bellen kan altijd.
const Vies := preload("res://scripts/nl_vies.gd"); const Stem := preload("res://scripts/nl_stem.gd"); const Fighter := preload("res://scripts/fighter.gd"); const Mens := preload("res://scripts/nl_mens.gd"); const Wereld := preload("res://scripts/nl_wereld.gd"); const O_ := preload("res://scripts/nl_menudelen.gd"); const Slacht := preload("res://scripts/nl_slachtoffer.gd")
const BLOED := Color(.56, .022, .018); const PAD := "user://geweld.cfg"; const VINGER := ["wijsvinger", "middelvinger", "ringvinger", "pink"]
const DUUR := {"ring": 6.5, "arm": 2.6, "vingers": 5.2, "buik": 5.0, "hoofd": 6.5}      # seconden vasthouden
var g; var spel; var klok := 0.0; var mes_heb := false; var mes_uit := false; var mes: Node3D; var lem: StandardMaterial3D; var bebloed := 0.0; var slag = null; var combo := 0; var combo_t := 0.0; var werk = null; var vast := Callable(); var koppen: Array = []; var spuit: Array = []; var bang_t := 0.0; var strijd := 0.0; var doek = null; var kreet_t := 0.0; var doekje: MeshInstance3D; var hang: Node3D
func start(m, s) -> void:
	g = m; spel = s; mouse_filter = MOUSE_FILTER_IGNORE; var c := ConfigFile.new()
	if c.load(PAD) == OK: mes_heb = bool(c.get_value("mes", "heb", false))
	mes = Node3D.new(); g.add_child(mes); mes.visible = false; lem = Vies.stof(Color(.58, .58, .60), .12).duplicate(); var x := CylinderMesh.new(); x.top_radius = .002; x.bottom_radius = .021; x.height = .19; x.radial_segments = 4; var l := Vies.ding(mes, x, Vector3(0, .004, -.145), lem, Vector3(-PI / 2, 0, 0), Vector3(1, 1, 1)); l.scale = Vector3(.13, 1, 1); Vies.ding(mes, Vies.blok(Vector3(.017, .026, .115)), Vector3(0, 0, .01), Vies.stof(Color(.07, .045, .03), .5))
	hang = Node3D.new(); g.add_child(hang); hang.position = spel.Pl.KEUKEN + Vector3(-.9, 1.05, .0); var h2 := mes.duplicate(); h2.visible = true; hang.add_child(h2); h2.rotation = Vector3(0, .6, PI / 2)
	doekje = MeshInstance3D.new(); var q := BoxMesh.new(); q.size = Vector3(.15, .13, .03); doekje.mesh = q; doekje.material_override = Vies.stof(Color(.80, .79, .74), .95); doekje.visible = false; g.add_child(doekje)
func _exit_tree() -> void: pass
func _in() -> bool: return vast.call() if vast.is_valid() else (Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or Input.get_joy_axis(0, JOY_AXIS_TRIGGER_RIGHT) > .4)
func jp() -> Vector2: return Vector2(g.jebbe.position.x, g.jebbe.position.z)
func _vrij() -> bool: return g.jebbe.state == Fighter.S.VRIJ and not g.verkeer.rijdt and not spel.film.bezig and werk == null and doek == null and spel.ruzie.hand == null
# ------------------------------------------------------------------ mes
func wat() -> Array:
	if werk: return ["gw_stop", "linkermuis vasthouden   doorgaan          E   ophouden"]
	if doek: return ["gw_los", "linkermuis vasthouden   doek erop houden          E   loslaten"]
	if not mes_heb and not g.verkeer.rijdt and spel._dichtbij(hang.position, 1.5): return ["gw_mes", "E   koksmes pakken"]
	return []
func doe(k: String) -> void:
	match k:
		"gw_stop": stop()
		"gw_los": doek_los()
		"gw_mes":
			mes_heb = true; mes_uit = true; var c := ConfigFile.new(); c.set_value("mes", "heb", true); c.save(PAD); g.jebbe._start("oprapen"); g.sfx.speel("mespak", g.jebbe.position + Vector3(0, 1, 0), 0); g.rijder.zeg("Je hebt het koksmes. K is opbergen of pakken.\nWat je ermee doet is helemaal aan jou.", 6.0)
func toets_k() -> void:
	if not mes_heb: g.rijder.zeg("Je hebt geen mes. In de keuken van De Uitbuiter ligt er een.", 3.0); return
	if werk or not g.jebbe.kan_iets(): return
	mes_uit = not mes_uit; g.sfx.speel("messchuif" if mes_uit else "mespak", g.jebbe.position + Vector3(0, 1, 0), -4)
func _mes_tik(dt: float) -> void:
	hang.visible = not mes_heb and spel.aanwezig; bebloed = maxf(0.0, bebloed - dt * .004); var j = g.jebbe; var zien: bool = mes_uit and not g.verkeer.rijdt and not spel.film.bezig and not j.ligt() and spel.ruzie.hand == null and spel.fiets.rit == null; mes.visible = zien; j.mes = zien and werk == null
	if not zien: return
	lem.albedo_color = Color(.58, .58, .60).lerp(Color(.30, .012, .010), clampf(bebloed, 0, .92)); lem.metallic = lerpf(.6, .1, bebloed)
	var h: Vector3 = g.houder.global_position + j.jp[10]; var onder: Vector3 = (j.jp[10] - j.jp[9]).normalized(); var voor: Vector3 = -j.global_basis.z; var ri := (onder * .8 + voor * .7).normalized()
	if werk: ri = (Vector3(0, -.75, 0) + voor * .5).normalized()
	mes.global_position = h + onder * .075; mes.global_basis = Basis.looking_at(ri, Vector3.UP if absf(ri.y) < .95 else voor)
	# wie een mes ziet, loopt niet door
	bang_t -= dt
	if bang_t <= 0.0:
		bang_t = .6; var vr := Vector2(voor.x, voor.z)
		for w in g.buurt.lopers:
			if w.vast or w.deel.has("stuurt") or _speler(w) or w.p.distance_to(jp()) > 5.5 or vr.dot((w.p - jp()).normalized()) < .2 or randf() > .35: continue
			_vlucht(w); if randf() < .5: _roep(w); break
func _speler(w) -> bool: return g.net.spelers.values().any(func(s): return s.lijf == w)
func _roep(w) -> void: Stem.speel("roep_" + w.mens.naam, w.n, 1.6, -2.0)
# ------------------------------------------------------------------ slaan en steken op iemand die staat
func doelwit(bereik := 1.9):
	var v3: Vector3 = -Basis(Vector3.UP, g.cy).z; var v := Vector2(v3.x, v3.z); var b = null; var d := bereik
	for w in g.buurt.lopers:
		if not w.n.visible or _speler(w): continue
		var r: Vector2 = w.p - jp(); var a := r.length()
		if a < d and (a < .5 or v.dot(r / a) > .45): d = a; b = w
	return b
func klik(knop: int) -> bool:
	if werk or doek: return true
	if not _vrij(): return false
	for k in koppen:      # een los hoofd kun je wegtrappen
		if k.p.distance_to(g.jebbe.position) < 1.5 and Vector2(k.p.x, k.p.z).distance_to(jp()) < 1.3 and knop == MOUSE_BUTTON_RIGHT: g.jebbe.draai(k.p - g.jebbe.position, 1.0); g.roof.s = null; g.jebbe._start("schop"); slag = {"kop": k, "t": .2}; return true
	if spel.schuld.bij_naast() and spel.schuld.praat != "beurt": spel.schuld.beurt(); return true
	var w = doelwit()
	if w == null: return false
	var j = g.jebbe; var r: Vector2 = w.p - jp(); var zwaar := knop == MOUSE_BUTTON_RIGHT; var n: String = ("haal" if zwaar else ["steek", "snij"][combo % 2]) if mes_uit else ("opstoot" if zwaar else ["jab", "cross", "hoek"][combo % 3])
	if combo_t > 1.2: combo = 0
	var c: Dictionary = j.M.CLIPS[n]; var af: float = float(c.ideaal) + (.20 if g.karakter == "juan" else .06); var ri: Vector2 = r.normalized() if r.length() > .05 else -w.dir
	j.yaw = atan2(-ri.x, -ri.y)
	if r.length() > af + .12 or r.length() < af - .25:
		var p := Vector3(w.p.x - ri.x * af, 0, w.p.y - ri.y * af); var vr: Vector3 = g.wereld.duw_uit(p, .25)
		if vr.distance_to(p) < .2: j.verplaats(vr, j.yaw, .13)
	j._start(n); combo += 1; combo_t = 0.0; slag = {"w": w, "t": float(c.raak) / j.clip_speed, "n": n, "zwaar": zwaar, "mes": mes_uit}; strijd = 8.0; return true
func _raak(q: Dictionary) -> void:
	if q.has("kop"): _trap_kop(q.kop); return
	var w = q.w
	if not w in g.buurt.lopers or not is_instance_valid(w.n) or w.p.distance_to(jp()) > 1.7: g.sfx.speel("zwiep0", g.jebbe.position + Vector3(0, 1.3, 0), -5); return
	raak_mens(w, q.zwaar, q.mes)
func _deel(w) -> Dictionary:
	g.net.mensen.neem(w)      # wie je aanraakt, reken jij verder uit
	if not w.deel.has("gw"): w.deel["gw"] = {"hp": 100.0, "st": "", "t": 0.0, "kb": Vector2.ZERO, "wond": [], "mate": [], "steek": 0, "buik": 0.0, "sl": 0.0, "moed": randf(), "klap": 0}
	return w.deel.gw
func raak_mens(w, zwaar: bool, mes_: bool) -> void:
	spel.praatjes.zag("steek" if mes_ else "slaan", w.p, "naaste" if w.deel.has("naaste") else w.mens.naam); var d := _deel(w); var broos: float = {"truus": .70, "henk": .74}.get(w.mens.naam, 1.0); var ri: Vector2 = (w.p - jp()).normalized(); var kop: Vector3 = w.n.global_position + Vector3(0, 1.58, 0) * w.mens.maat; var buik: Vector3 = w.n.global_position + Vector3(0, 1.08, 0) * w.mens.maat; d.klap += 1; w.mens.eigen_huid(); g.buurt.geweld(w.p); g.rijder.schud = maxf(g.rijder.schud, .30 if zwaar else .17)
	if mes_:
		d.hp -= (62.0 if zwaar else 44.0) / broos; d.steek += 1; bebloed = 1.0; g.sfx.speel("snij%d" % (randi() % 2), buik, 3, .9); g.sfx.speel("splat", buik, -5, 1.1); _bloed(buik - Vector3(ri.x, 0, ri.y) * .16, ri, 1.0); w.deel["vlek"] = w.deel.get("vlek", []); var x := randf_range(-.07, .07); w.deel.vlek.append(Vector4(x, randf_range(1.02, 1.28), Slacht.buik_z(w.mens.naam), .085)); w.mens.vlekken(w.deel.vlek.slice(0, 8)); d.buik = 1.0
	else:
		d.hp -= (30.0 if zwaar else 15.0) / broos; g.sfx.speel("klap%d" % (randi() % 3), kop, 3 if zwaar else 0, .85 if zwaar else 1.0); g.sfx.speel("dreun%d" % (randi() % 3), kop, -4 if not zwaar else 1, .8 if zwaar else .95); _bloed(kop - Vector3(ri.x, 0, ri.y) * .10, ri, .35 if not zwaar else .9)
		var z := 1.0 if randf() < .5 else -1.0; var pl: Vector4 = [Vector4(.004, 1.612, -.112, .026), Vector4(.036 * z, 1.664, -.083, .022), Vector4(.040 * z, 1.632, -.080, .034), Vector4(.010, 1.576, -.100, .026)][d.klap % 4]; if d.wond.size() < 8: d.wond.append(pl); d.mate.append(Vector4(.9, .2 + .25 * d.klap, 1.0, .10)); w.mens.huidletsel(d.wond, d.mate)
		if zwaar and randf() < .55: g.roof._tand(kop, Vector3(ri.x, 0, ri.y)); g.sfx.speel("knap%d" % (randi() % 2), kop, 0)
	g.sfx.speel("pers%d" % (randi() % 3), kop, -3, 1.0 if w.mens.naam in ["henk", "mehmet", "daan", "kees", "winston", "bram"] else 1.5); d.kb = ri * (3.2 if zwaar else 1.7); w.deel["schrik"] = 0.0
	if d.hp <= 0.0: neer(w, Vector3(ri.x, .5, ri.y) * (2.6 if zwaar else 1.5)); return
	d.st = "duizel"; d.t = .75 if zwaar else .5; w.deel["stuurt"] = _stuur
	if d.klap == 1: _roep(w)
func neer(w, duw: Vector3):
	## van iemand die staat naar iemand die ligt, met alles wat hij al heeft opgelopen
	if w.mens.loc[0] == Vector3.ZERO: g.buurt._houding(w, .016); w.h = Wereld.hoogte(Vector3(w.p.x, 0, w.p.y)); w.n.position = Vector3(w.p.x, w.h, w.p.y); w.n.rotation.y = atan2(-w.dir.x, -w.dir.y)      # nog nooit in beeld geweest
	var d := _deel(w); var vl: Array = w.deel.get("vlek", []); var s = g.buurt.omver(w, null, duw); s.bestuurder = true; s.set_meta("straat", true); s.broos = {"truus": .70, "henk": .74}.get(s.naam, 1.0)
	for i in d.wond.size(): s._wond(Vector3(d.wond[i].x, d.wond[i].y, d.wond[i].z), d.wond[i].w, d.mate[i].x, d.mate[i].y, d.mate[i].z)
	for q in vl: s._vlek(q)
	if d.steek > 0: s.steken = d.steek; s.plas_doel = .18 + d.steek * .06; s._zet("buik", 3 if d.steek < 2 else 4, "Buik", "steekwond, darm geraakt" if d.steek < 2 else "%d steekwonden, lever geraakt" % d.steek, "mes", 8.0)
	elif d.klap > 0: s.teller["hoofd"] = d.klap * .7; s._zet("neus", 1, "Neus", "gebroken, bloedt achter in de keel", "grond", 7.0)
	return s
func _stuur(w, dt: float) -> void:
	## het gedrag van iemand die klappen krijgt: duizelen, terugvechten of vluchten
	var d: Dictionary = w.deel.gw; d.t -= dt; w.klok += dt; var naar: Vector2 = jp() - w.p; var af := naar.length(); naar = naar / maxf(af, .01); var wil := Vector2.ZERO; var kijk: Vector2 = naar
	w.deel["buikgreep"] = move_toward(w.deel.get("buikgreep", 0.0), 1.0 if d.steek > 0 else 0.0, dt * 4.0)
	match d.st:
		"duizel":
			w.deel["buig"] = lerpf(w.deel.get("buig", 0.0), .55, 1 - exp(-dt * 9.0)); w.deel["stoot"] = 0.0; w.deel["graai"] = lerpf(w.deel.get("graai", 0.0), .35 if d.steek == 0 else 0.0, 1 - exp(-dt * 10.0))
			if d.t <= 0.0:
				var vecht: bool = d.steek == 0 and not mes_uit and d.hp > 25.0 and d.moed > {"truus": .75, "henk": .45, "mehmet": .30, "daan": .35}.get(w.mens.naam, .55)
				if vecht:
					d.st = "vecht"; d.t = .5
					if not d.has("zei"): d["zei"] = true; g.rijder.zeg("%s vecht terug!" % w.mens.naam.capitalize(), 2.0)
				else: d.st = "vlucht"; d.t = 7.0; d["weg"] = -naar; if d.steek > 0: g.rijder.zeg("%s strompelt weg, twee handen tegen zijn buik." % w.mens.naam.capitalize() if w.mens.naam in ["henk", "mehmet", "daan", "kees", "winston", "bram"] else "%s strompelt weg, twee handen tegen haar buik." % w.mens.naam.capitalize(), 3.0)
		"vecht":
			strijd = maxf(strijd, 3.0); w.deel["buig"] = lerpf(w.deel.get("buig", 0.0), .12, 1 - exp(-dt * 6.0)); w.deel["graai"] = 0.0
			if g.jebbe.ligt() or af > 12.0 or mes_uit: d.st = "vlucht"; d.t = 6.0; d["weg"] = -naar
			elif af > 1.0: wil = naar * 2.5
			if d.sl > 0.0:
				var was: float = d.sl; d.sl -= dt; w.deel["stoot"] = smoothstep(.42, .24, d.sl) * smoothstep(0.0, .14, d.sl)
				if was > .24 and d.sl <= .24 and af < 1.35: spel.ruzie._raak_mij(9.0 if w.mens.naam != "truus" else 14.0, Vector3(naar.x, 0, naar.y) * 1.6, "Truus heeft een baksteen in haar tas." if w.mens.naam == "truus" else "")
			elif d.t <= 0.0 and af < 1.15: d.sl = .42; d.t = randf_range(.9, 1.6); g.sfx.speel("zwiep1", w.n.global_position + Vector3(0, 1.3, 0), -6)
		"vlucht":
			w.deel["stoot"] = 0.0; w.deel["graai"] = 0.0; w.deel["buig"] = lerpf(w.deel.get("buig", 0.0), .75 if d.steek > 0 else .1, 1 - exp(-dt * 4.0)); kijk = d.weg; wil = d.weg * (1.25 if d.steek > 0 else (3.3 if not w.mens.naam in ["truus", "henk"] else 2.1))
			if d.steek > 0:
				d.hp -= dt * 2.2
				if randf() < dt * 2.0: _druppel(w.p)
				if d.hp <= 0.0: neer(w, Vector3(d.weg.x, 0, d.weg.y) * .8); g.rijder.zeg("Een stukje verderop zakt iemand in elkaar.", 3.0); return
			if d.t <= 0.0 and d.steek == 0: w.deel.erase("stuurt"); w.deel["buig"] = 0.0; w.v = 0.0; w.stil = 0.0; spel.leven.bijkomen(w); return
	d.kb = d.kb * exp(-dt * 6.0); var v: Vector2 = wil + d.kb; var np2: Vector2 = g.buurt.stap(w.p, w.p + v * dt, .26, d.kb.length() < .5)      # een duw kan hem wel de sloot in helpen
	if d.st == "vlucht" and np2.distance_to(w.p) < wil.length() * dt * .5: d["weg"] = (d.weg as Vector2).rotated(dt * 4.0 * (1.0 if w.id % 2 else -1.0))
	if d.st == "vecht" and np2.distance_to(jp()) < .55: np2 = jp() - naar * .55
	w.p = np2; w.v = wil.length(); w.dir = w.dir.slerp(kijk, 1 - exp(-dt * 9.0)).normalized(); w.h = Wereld.hoogte(Vector3(w.p.x, 0, w.p.y)); g.buurt._houding(w, dt); w.n.position = Vector3(w.p.x, w.h, w.p.y); w.n.rotation = Vector3(0, atan2(-w.dir.x, -w.dir.y), 0)
func _vlucht(w) -> void: var d := _deel(w); d.st = "vlucht"; d.t = 5.0; d["weg"] = (w.p - jp()).normalized(); w.deel["stuurt"] = _stuur
func _bloed(p: Vector3, ri: Vector2, k: float) -> void:
	var b = g.roof.bloed; b.global_position = p; (b.process_material as ParticleProcessMaterial).direction = Vector3(ri.x, .6, ri.y); b.amount_ratio = clampf(k, .1, 1); b.restart(); spel.overal.spat(p, BLOED, int(6 + 22 * k), 1.4 + k, .0032)
	spetters(p, ri, k)
var spet: MultiMeshInstance3D; var spet_n := 0; var spet_l: Array = []
func spetters(p: Vector3, ri: Vector2, k: float) -> void:
	## druppels die echt ergens landen: op straat of tegen de muur. Hoe schuiner ze neerkomen, hoe langer de vlek
	if spet == null:
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; var pl := PlaneMesh.new(); pl.size = Vector2(2, 2); mm.mesh = pl; mm.instance_count = 320; for i in 320: mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ZERO), Vector3.ZERO))
		spet = MultiMeshInstance3D.new(); spet.multimesh = mm; spet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; spet.custom_aabb = AABB(Vector3(-5000, -20, -5000), Vector3(10000, 60, 10000)); var m := ShaderMaterial.new(); m.shader = load("res://shaders/bloed.gdshader"); m.set_shader_parameter("spet", 1.0); spet.material_override = m; spet.top_level = true; add_child(spet)
	for i in int(3 + 9 * k):
		var v := Vector3(ri.x, 0, ri.y).rotated(Vector3.UP, randf_range(-.7, .7)) * randf_range(.4, 2.2 + 1.6 * k) + Vector3(0, randf_range(-.2, 1.6), 0); var gr := Wereld.hoogte(p); var T := (v.y + sqrt(maxf(0.0, v.y * v.y + 19.6 * (p.y - gr)))) / 9.8
		var q := p + Vector3(v.x, 0, v.z) * T; q.y = Wereld.hoogte(q) + .006 + randf() * .003; var nor := Vector3.UP; var val := v + Vector3(0, -9.8 * T, 0); var tegen: Vector3 = g.wereld.duw_stil(Vector3(q.x, .9, q.z), .02); var opz := Vector3(tegen.x - q.x, 0, tegen.z - q.z)
		if opz.length() > .025:      # daar staat een muur: de druppel blijft erop zitten en zakt uit
			nor = opz.normalized(); q = tegen - nor * .012; q.y = maxf(gr + .1, p.y + randf_range(-.5, .25)); val = Vector3(0, -1, 0) + v * .2
		var as_ := val - nor * val.dot(nor); if as_.length() < .05: as_ = nor.cross(Vector3(.3, .1, .9))
		as_ = as_.normalized(); var s := randf_range(.007, .020) * (1.0 + k * .8) * (1.9 if randf() < .12 else 1.0); var lang := clampf(1.0 + Vector2(v.x, v.z).length() / maxf(absf(val.y), .5) * 1.5, 1.0, 3.2)
		spet_l.append([T, Transform3D(Basis(nor.cross(as_) * s, nor, as_ * s * lang), q), randf()])
func _spet_tik(dt: float) -> void:
	for q in spet_l.duplicate():
		q[0] -= dt
		if q[0] <= 0.0: spet_l.erase(q); spet.multimesh.set_instance_transform(spet_n, q[1]); spet.multimesh.set_instance_custom_data(spet_n, Color(q[2], .0, 0, 0)); spet_n = (spet_n + 1) % 320
func _druppel(p: Vector2) -> void: var q := Vector3(p.x + randf_range(-.1, .1), 0, p.y + randf_range(-.1, .1)); q.y = Wereld.hoogte(q) + .012; var m = spel.overal.plas(q, BLOED); Vies.groei(m, randf_range(.05, .13), .2); spel.scheet.straks.append([90.0, Vies._op.bind(m.get_instance_id())])
# ------------------------------------------------------------------ op de grond: alleen zolang je de knop vasthoudt
func menu(l: Array) -> void:
	var q = g.roof._slachtoffer()
	if q == null or not _vrij() or q.rest < .2 and q.t < 2.5: return
	if not q.kop_af:
		for k in 2: if q.mens.armknik[k] == Vector3.ZERO: l.append(["%s arm breken" % ["Linker", "Rechter"][k], begin.bind(q, "arm", k)]); break
		for k in 2: if q.vingers[k] < 4: l.append(["Vingers breken, een voor een", begin.bind(q, "vingers", k)]); break
	if mes_uit:
		if q.buik_open < 1.0: l.append(["Buik opensnijden", begin.bind(q, "buik", 0)])
		if not q.kop_af: l.append(["Hoofd eraf snijden", begin.bind(q, "hoofd", 0)])
	elif mes_heb: l.append(["Mes pakken", toets_k])
func begin(q, soort: String, k: int) -> void:
	if not is_instance_valid(q) or not q in g.buurt.slacht or not _vrij(): return
	g.net.mensen.neem(q); var pt: Vector3 = _punt(q, soort, k); var lijf: Vector3 = (q.mens.P[0] - q.mens.P[1]); lijf.y = 0; lijf = lijf.normalized(); var zij := Vector3(-lijf.z, 0, lijf.x); var b := pt; var beste := 1e9
	for s in [1.0, -1.0]:      # aan de kant waar ruimte is, en het dichtst bij waar je al stond
		var p: Vector3 = pt + zij * s * (.50 if soort in ["buik", "hoofd"] else .42); p.y = 0; var vr: Vector3 = g.wereld.duw_uit(p, .25); var a := vr.distance_to(p) * 6.0 + vr.distance_to(Vector3(g.jebbe.position.x, 0, g.jebbe.position.z)); if a < beste: beste = a; b = vr
	var j = g.jebbe; var ri := pt - b; j.verplaats(b, atan2(-ri.x, -ri.z), .30); j.wil.move = Vector3.ZERO; j.clip = {}; j.zet(Fighter.S.DOET); j.speel("breekarm"); werk = {"q": q, "s": soort, "k": k, "v": 0.0, "n": q.vingers[k] if soort == "vingers" else 0, "t": 0.0, "stil": 0.0}
	if soort == "vingers": werk.v = q.vingers[k] / 4.0
	if soort == "buik": werk.v = q.buik_open
	if not q.stijf: q.bevries()
	kreet_t = .4; strijd = 6.0
func _punt(q, soort: String, k: int) -> Vector3:
	match soort:
		"arm": return q.mens.P[4 + k * 3].lerp(q.mens.P[5 + k * 3], .5)
		"vingers", "ring": return q.mens.P[5 + k * 3]
		"buik": return q.mens.P[0].lerp(q.mens.P[1], .22)
	return q.mens.P[1].lerp(q.mens.P[2], .35)
func stop() -> void:
	if werk == null: return
	var q = werk.q; if is_instance_valid(q): q.trek = {}
	var klaar_: bool = werk.v >= 1.0; werk = null; var j = g.jebbe; j.hand_w = 0.0; j.hand_doel[0] = Vector3.ZERO; j.hand_doel[1] = Vector3.ZERO; g.sfx.lus.smoren.volume_db = -70.0 if g.sfx.lus.has("smoren") else 0.0
	if j.state == Fighter.S.DOET: j.clip = {}; j.clip_name = ""; j.zet(Fighter.S.VRIJ)
	if not klaar_: g.rijder.zeg("Je houdt op.", 2.0)
func _werk_tik(dt: float) -> void:
	var w = werk; var q = w.q; var j = g.jebbe
	if not is_instance_valid(q) or not q in g.buurt.slacht or j.ligt() or j.clip_name != "breekarm" or spel.film.bezig or j.wil.move.length() > .5 and w.t > .8 and not _in(): stop(); return
	w.t += dt; strijd = 6.0; var pt := _punt(q, w.s, w.k); var aan: bool = w.t > .45 and _in(); var m = q.mens; var hv := Vector3(0, g.houder.position.y, 0); var voor: Vector3 = -Basis(Vector3.UP, j.yaw).z; var zij := Vector3(-voor.z, 0, voor.x)
	if w.s == "buik" and (q.rol.size() or w.v < .04 and q.op_rug() < .55 and w.t < 3.0):      # eerst op zijn rug
		q.trek = {}; q.rol_begin(); j.hand_w = move_toward(j.hand_w, 1.0, dt * 4.0); j.hand_doel[0] = m.P[3].lerp(m.P[6], .5) + Vector3(0, .1, 0) - hv; j.hand_doel[1] = m.P[0] + Vector3(0, .12, 0) - hv; return
	if aan: w.v = minf(1.0, w.v + dt / DUUR[w.s] * (1.0 if not w.s in ["buik", "hoofd"] else 1.0)); w.stil = 0.0; g.buurt.geweld(q.p); g.rijder.schud = maxf(g.rijder.schud, .05 + .08 * w.v)
	else: w.stil += dt
	j.hand_w = move_toward(j.hand_w, 1.0, dt * 4.0); var za: float = sin(klok * (13.0 if aan else 0.0)) * (.055 if aan else 0.0)
	match w.s:
		"arm":
			var a: int = 4 + w.k * 3; var op := smoothstep(0.0, .7, w.v); q.trek = {a: pt + Vector3(0, .02 + .05 * op, 0), a + 1: q.mens.P[a] + (pt - q.mens.P[a]).normalized() * .20 + Vector3(0, .05 + .22 * op, 0)}; j.hand_doel[0] = m.P[a] + Vector3(0, .05, 0) - hv; j.hand_doel[1] = m.P[a + 1] + Vector3(0, .04, 0) - hv
			if aan and int(klok * 6.0) != int((klok - dt) * 6.0) and w.v > .4: g.sfx.speel("krak", pt, -10 + w.v * 8, 1.5)
			if w.v >= 1.0: q.breek_arm(w.k); g.rijder.schud = .7; _gil(q, 5.0); g.rijder.zeg("Het geluid is droger dan je dacht. Als een tak.", 4.0); stop_na(); return
		"vingers":
			var h: Vector3 = m.P[5 + w.k * 3]; q.trek = {5 + w.k * 3: Vector3(h.x, Wereld.hoogte(h) + .16, h.z)}; var hd: Vector3 = (h - m.P[4 + w.k * 3]).normalized(); j.hand_doel[0] = m.P[4 + w.k * 3].lerp(h, .7) + Vector3(0, .05, 0) - hv; j.hand_doel[1] = h + hd * .12 + Vector3(0, .06 + .04 * fmod(w.v * 4.0, 1.0), 0) - hv
			if int(w.v * 4.0) > w.n:
				q.breek_vinger(w.k, w.n); g.rijder.schud = .4; _gil(q, 2.0); g.rijder.zeg("De %s.%s" % [VINGER[w.n], ["", "", " Er zit een trouwring om.", ""][w.n]], 1.6); w.n += 1; w.t = .15 if w.n < 4 else w.t
				if w.n >= 4: stop_na(); return
		"ring":      # een ring die er zestig jaar om zit, gaat er niet zomaar af
			var h: Vector3 = m.P[5]; q.trek = {5: Vector3(h.x, Wereld.hoogte(h) + .15 + .02 * sin(klok * 14.0) * float(aan), h.z)}; var hd: Vector3 = (h - m.P[4]).normalized(); j.hand_doel[0] = m.P[4].lerp(h, .7) + Vector3(0, .05, 0) - hv; j.hand_doel[1] = h + hd * (.10 + .05 * w.v) + Vector3(0, .05 + .01 * sin(klok * 16.0) * float(aan), 0) - hv
			if aan and w.n == 0 and w.v > .22: w.n = 1; g.rijder.zeg("Hij zit vast. Haar knokkel is dikker geworden dan de ring.", 3.0)
			if aan and w.n == 1 and w.v > .50: w.n = 2; g.sfx.speel("scheur", pt, 0, 1.4); g.sfx.speel("splat", pt, -8, 1.5); spel.overal.spat(pt, BLOED, 14, .7, .003); g.rijder.schud = .3; _gil(q, 5.0); g.rijder.zeg("De huid schuift mee. Als een handschoen die te krap is.", 3.5)
			if aan and w.n == 2 and w.v > .80: w.n = 3; g.sfx.speel("knap1", pt, 4, 1.3); _gil(q, 5.0)
			if w.v >= 1.0:
				spel.overal.spat(pt, BLOED, 30, 1.2, .004); g.sfx.speel("splat", pt, 2, 1.2); q.plas_doel = maxf(q.plas_doel, .16); q.set_meta("ring", true); bebloed = maxf(bebloed, .7); g.rijder.schud = .5
				if mes_uit: q.breek_vinger(0, 2); q._zet("vinger0", 3, "Hand links", "ringvinger afgesneden", "mes", 4.0); g.rijder.zeg("Je neemt de vinger mee. Dat scheelt tijd. Binnenin de ring staat: 'Voor altijd. Gerrit, 1964.'", 7.0)
				else: q._zet("vinger0", 3, "Hand links", "huid van de ringvinger afgestroopt tot op de pees", "handen", 4.0); g.rijder.zeg("De ring komt los, met wat er omheen zat. Binnenin staat: 'Voor altijd. Gerrit, 1964.'", 7.0)
				stop_na(); return
		"buik":
			j.hand_doel[0] = pt + zij * -.16 + Vector3(0, .12, 0) - hv; j.hand_doel[1] = pt + (m.P[12] - m.P[9]).normalized() * lerpf(-.12, .12, clampf(w.v * 1.6, 0, 1)) + voor * za * .5 + Vector3(0, .13, 0) - hv
			if aan: q.snijd_buik(w.v); _snijgeluid(pt, dt, q)
			if w.v >= 1.0: g.sfx.speel("splat", pt, 6, .7); g.sfx.speel("poep", pt, 0, .8); spel.overal.spat(pt, BLOED, 60, 1.6, .006); g.rijder.schud = .5; g.rijder.zeg("Het dampt in de kou.", 3.0); stop_na(); return
		"hoofd":
			j.hand_doel[0] = m.P[2] + Vector3(0, .10, 0) - hv; j.hand_doel[1] = pt + voor * za + Vector3(0, .12 - .08 * w.v, 0) - hv
			if aan:
				_snijgeluid(pt, dt, q); q.plas_doel = maxf(q.plas_doel, w.v * .5); if w.v > .12 and q.bewust > 0.0: q.bewust = 0.0; q._zet("hals", 5, "Hals", "beide halsslagaders doorgesneden", "mes", 5.0)
				if w.n == 0 and w.v > .06: w.n = 1; spel.overal.spat(pt, BLOED, 60, 2.6, .005); _straal(q, 5.0)
				if w.n == 1 and w.v > .62: w.n = 2; g.rijder.zeg("Je zit op de wervel. Daar moet je tussendoor.", 3.0)
				if w.v > .62 and int(klok * 5.0) != int((klok - dt) * 5.0): g.sfx.speel("krak", pt, -4, randf_range(1.1, 1.5))
			if w.v >= 1.0: _kop_af(q, pt); stop_na(); return
	kreet_t -= dt
	if aan and kreet_t <= 0.0 and q.bewust > .5: kreet_t = randf_range(1.6, 3.0); if randf() < .5: _gil(q, 0.0)
	if aan and q.bewust > .5:      # vanaf hier geen gekke stemmen meer
		w["sm"] = w.get("sm", 1.2) - dt
		if w.sm <= 0.0: w.sm = 3.6; spel.schuld.smeek(q)
	if aan and w.v > .35: spel.schuld.telefoon(q)
func stop_na() -> void: werk.v = 1.0; stop()
func _gil(q, vol: float) -> void: if q.bewust > .5: g.net.gil(q, "roep_" + q.get_meta("stem", q.naam), vol); Stem.speel("roep_" + q.get_meta("stem", q.naam), q, .5, vol, randf_range(.95, 1.12))
func _snijgeluid(p: Vector3, dt: float, q) -> void:
	bebloed = 1.0
	if int(klok * 3.2) != int((klok - dt) * 3.2): g.sfx.speel("snij%d" % (randi() % 2), p, -3, randf_range(.75, .95)); spel.overal.spat(p + Vector3(0, .05, 0), BLOED, 9, .9, .004); if randf() < .4: q.plas_doel = maxf(q.plas_doel, .2)
func _straal(q, duur: float) -> void: g.net.straal(q, duur); spuit.append({"q": q, "t": 0.0, "d": duur, "n": spel.overal.buisstraal(BLOED, BLOED, .0035, .85, .3, .25, 30.0, .10)})
func _spuiten(dt: float) -> void:
	## slagaderlijk bloed: met stoten, steeds zwakker
	for s in spuit.duplicate():
		s.t += dt; var q = s.q
		if s.t > s.d or not is_instance_valid(q): s.n.queue_free(); spuit.erase(s); continue
		var k: float = 1.0 - s.t / s.d; var pols := pow(maxf(0.0, sin(s.t * 7.5)), 2.0) * k; var a: Vector3 = q.mens.P[1].lerp(q.mens.P[2], .30); var ri: Vector3 = (q.mens.P[2] - q.mens.P[1]).normalized()
		if pols > .12: var naar := a + Vector3(ri.x, 0, ri.z) * (.25 + .85 * pols) + Vector3(sin(s.t * 3.0), 0, cos(s.t * 2.3)) * .08; naar.y = Wereld.hoogte(naar) + .02; Vies.stuur(s.n, a, naar, .22 + .16 * pols); if randf() < dt * 5.0: _druppel(Vector2(naar.x, naar.z))
		Vies.stroom(s.n, dt)
# ------------------------------------------------------------------ het hoofd
func _kop_af(q, pt: Vector3, zelf := true) -> void:
	var m = q.mens; var ri: Vector3 = (m.P[2] - m.P[1]).normalized(); var k := Node3D.new(); g.add_child(k); var h = Mens.new(); k.add_child(h); var ja = m.mi.get_instance_shader_parameter("jas"); h.maak(m.naam, Color(ja.x, ja.y, ja.z), ja.w, Color.WHITE); h.romp(h.J[0] * h.maat, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO)
	for i in 2: h.arm(i, h.schouder(i) + Vector3(0, -.5, 0), Vector3(0, 0, 1)); h.been(i, h.heupkop(i) + Vector3(0, -.8, 0), Vector3(0, 0, -1), Basis())
	h.klaar(); h.kap(true); h.huidletsel(q.wond, q.mate); h.mi.set_instance_shader_parameter("uitdr", Vector4(.55, .70, .25, 0)); h.ver_.visible = false; h.position = -Vector3(0, 1.645, -.005) * h.maat
	var at := BoneAttachment3D.new(); at.bone_name = "head"; h.skel.add_child(at); Vies.ding(at, load("res://assets/slager/nekstomp.res"), Vector3(0, Mens.KAP + .006, .010) - h.J[4], Slacht.vleesstof(), Vector3(PI - .18, 0, 0), Vector3.ONE * 1.03)
	k.global_transform = Transform3D(m.global_basis * m.B[4], m.P[2]); koppen.append({"n": k, "p": m.P[2], "v": ri * 1.3 + Vector3(randf_range(-.4, .4), 1.1, randf_range(-.4, .4)), "naam": m.naam, "t": 0.0, "rust": 0.0})
	q.onthoofd(); _straal(q, 7.0); spel.overal.spat(pt, BLOED, 70, 2.0, .006); g.sfx.speel("krak", pt, 5, .8); g.sfx.speel("splat", pt, 5, .8); if not zelf: return
	g.rijder.schud = .8; g.rijder.schok = 1.0; g.rijder.zeg("De ogen gaan nog een keer dicht.", 5.0)
func _trap_kop(k: Dictionary) -> void:
	if not is_instance_valid(k.n): return
	var v: Vector3 = -Basis(Vector3.UP, g.jebbe.yaw).z; k.v = v * randf_range(4.5, 6.0) + Vector3(0, 2.2, 0); k.rust = 0.0; g.sfx.speel("dreun0", k.p, 0, .9); g.sfx.speel("splat", k.p, -6); g.buurt.geweld(Vector2(k.p.x, k.p.z))
func _koppen(dt: float) -> void:
	for k in koppen.duplicate():
		k.t += dt
		if k.p.distance_to(g.jebbe.position) > 90.0 and k.t > 20.0: k.n.queue_free(); koppen.erase(k); continue
		if k.rust > .8: continue
		k.v.y -= 9.81 * dt; var oud: Vector3 = k.p; k.p += k.v * dt; var gr: float = Wereld.hoogte(k.p) + .088; var muur: Vector3 = g.wereld.duw_stil(Vector3(k.p.x, 0, k.p.z), .10)
		if Vector2(muur.x - k.p.x, muur.z - k.p.z).length() > .001: var n := Vector3(muur.x - k.p.x, 0, muur.z - k.p.z).normalized(); k.p.x = muur.x; k.p.z = muur.z; k.v = k.v - n * k.v.dot(n) * 1.35; if k.v.length() > 1.0: g.sfx.speel("dreun1", k.p, -6)
		if k.p.y < gr: 
			k.p.y = gr; if k.v.y < -1.0: g.sfx.speel("blok", k.p, clampf(-14 - k.v.y * 3, -12, 0), .8); if randf() < .8: _druppel(Vector2(k.p.x, k.p.z))
			k.v.y = -k.v.y * .22 if k.v.y < -.6 else 0.0; var f := exp(-dt * 1.7); k.v.x *= f; k.v.z *= f
		var dx: Vector3 = k.p - oud; dx.y = 0; if dx.length() > .0001: k.n.global_basis = (Basis(Vector3.UP.cross(dx).normalized(), dx.length() / .095) * k.n.global_basis).orthonormalized()
		k.rust = k.rust + dt if k.v.length() < .12 else 0.0; k.n.global_position = k.p
# ------------------------------------------------------------------ de doek: iemand verdoven voor het busje
func doek_op(w, klaar_: Callable) -> void:
	var j = g.jebbe; j.wil.move = Vector3.ZERO; j.clip = {}; j.zet(Fighter.S.DOET); j.speel("houdt"); doek = {"w": w, "v": .12, "t": 0.0, "klaar": klaar_, "los": 0.0}; _deel(w); w.deel["stuurt"] = _greep; w.deel["schrik"] = 0.0; Stem.speel("film_%s_vang" % w.mens.naam, w.n, 1.6, 3.0); spel.scheet._tekst(w.n, "film_%s_vang" % w.mens.naam); g.sfx.speel("scheur", j.position + Vector3(0, 1.3, 0), -4, .8); g.buurt.geweld(w.p); strijd = 6.0
func _greep(w, dt: float) -> void:
	if doek == null or doek.w != w: w.deel.erase("stuurt"); return
	w.klok += dt; var v: float = doek.v; var fel := 1.0 - smoothstep(.45, .95, v); w.deel["graai"] = lerpf(w.deel.get("graai", 0.0), fel, 1 - exp(-dt * 8.0)); w.deel["buig"] = .18 + .22 * sin(w.klok * 5.3) * fel + .55 * smoothstep(.7, 1.0, v); w.v = 0.0; w.dir = w.dir.rotated((sin(w.klok * 6.1) + sin(w.klok * 9.7) * .6) * fel * dt * 2.6).normalized()
	var sj := Vector2(sin(w.klok * 4.3), cos(w.klok * 3.7)) * fel * dt * .55; var np: Vector3 = g.wereld.duw_stil(Vector3(w.p.x + sj.x, 0, w.p.y + sj.y), .3); w.p = Vector2(np.x, np.z); w.h = Wereld.hoogte(np); g.buurt._houding(w, dt); w.n.position = Vector3(w.p.x, w.h - .28 * smoothstep(.75, 1.0, v), w.p.y); w.n.rotation = Vector3(0, atan2(-w.dir.x, -w.dir.y), 0)
	# de speler staat er strak achter en beweegt mee
	var j = g.jebbe; var a: Vector2 = w.p - w.dir * .34; a = Vector2(j.position.x, j.position.z).move_toward(a, 7.5 * dt); j.position.x = a.x; j.position.z = a.y; g.vorig_p = j.position; j.yaw = atan2(-w.dir.x, -w.dir.y); j.rotation.y = j.yaw
	j.walk = Vector3.ZERO; j.vel = Vector3.ZERO
	for i in 2:      # voeten schuifelen mee, met kleine pasjes
		var vt: Vector3 = j.to_w(Vector3(-.17 if i == 0 else .19, 0, -.08 if i == 0 else .20)); vt.y = absf(sin(w.klok * 9.0 + i * PI * .5)) * .03 * fel; j.foot[i] = j.foot[i].lerp(vt, 1 - exp(-dt * 14.0)); j.foot_t[i] = 1.0; j.foot_a[i] = j.foot[i]; j.foot_yaw[i] = j.yaw; j.foot_ya[i] = j.yaw
	var ma: float = w.mens.maat; var mond: Vector3 = w.n.global_transform * ((w.mens.loc[4] + w.mens.B[4] * Vector3(0, .055, -.115)) * ma); var hv := Vector3(0, g.houder.position.y, 0); j.hand_doel[1] = mond + w.n.global_basis * Vector3(.02, 0, -.045) - hv; j.hand_doel[0] = w.n.global_transform * (w.mens.loc[2] * ma + Vector3(-.06, .02, -.20)) - hv; j.hand_w = move_toward(j.hand_w, 1.0, dt * 6.0)
	doekje.visible = true; doekje.global_position = mond; doekje.global_basis = w.n.global_basis * Basis(Vector3.RIGHT, .1)
func _doek_tik(dt: float) -> void:
	var w = doek.w; var j = g.jebbe; doek.t += dt; strijd = 4.0
	if not w in g.buurt.lopers or not is_instance_valid(w.n) or j.ligt() or j.clip_name != "houdt" or spel.film.bezig: _doek_weg(); spel.slager.bezig = 0.0; return
	if _in() or doek.t < .7: doek.v += dt / 5.5; doek.los = 0.0; g.rijder.schud = maxf(g.rijder.schud, .10 * (1.0 - doek.v))
	else:
		doek.v -= dt * .12; doek.los += dt
		if doek.los > .9: doek_los(); return
	if int(doek.t * 1.4) != int((doek.t - dt) * 1.4) and doek.v < .8: g.sfx.speel("smoren", w.n.global_position + Vector3(0, 1.5, 0), 2, randf_range(.9, 1.3)); if randf() < .4: g.sfx.speel("dreun%d" % (randi() % 3), j.position, -6)
	if doek.t > 1.6 and not doek.has("a"): doek["a"] = 1; g.rijder.zeg("Het duurt veel langer dan in films.", 3.0)
	if doek.v > .72 and not doek.has("b"): doek["b"] = 1; g.rijder.zeg("De nagels in je arm laten los. De knieën worden slap.", 3.0)
	if doek.v >= 1.0:
		var f: Callable = doek.klaar; var ri: Vector2 = w.dir; _doek_weg(); w.deel.erase("stuurt"); w.n.position.y = w.h; var q := {"wie": w.mens.naam, "kl": w.n.get_meta("kleding")}; var s = g.buurt.omver(w, null, Vector3(ri.x, 0, ri.y) * .3)
		if s.gil: s.gil.queue_free(); s.gil = null
		s.bewust = 0.0; s._zet("blauw", 1, "Lichaam", "verdoofd, blauwe plekken op beide armen", "handen", 2.0); s.set_meta("doek", true); g.sfx.speel("val", s.position, -2); f.call(s, q)
func _doek_weg() -> void:
	doek = null; doekje.visible = false; var j = g.jebbe; j.hand_w = 0.0; j.hand_doel[0] = Vector3.ZERO; j.hand_doel[1] = Vector3.ZERO
	if j.state == Fighter.S.DOET: j.clip = {}; j.clip_name = ""; j.zet(Fighter.S.VRIJ)
func doek_los() -> void:
	if doek == null: return
	var w = doek.w; _doek_weg(); spel.slager.bezig = 0.0
	if w in g.buurt.lopers and is_instance_valid(w.n): _vlucht(w); w.deel["graai"] = 0.0; w.deel["buig"] = 0.0; _roep(w); g.rijder.zeg("%s rukt zich los en rent gillend weg." % w.mens.naam.capitalize(), 3.0)
# ------------------------------------------------------------------ elk beeld
func raak_liggend(q, i: int) -> Dictionary: 
	bebloed = 1.0; spel.praatjes.zag("steek", q.p, q.naam); var u: Dictionary = q.steek(i)
	if randf() < .6 and q.bewust > .5: _gil(q, 0.0)
	return u
func na(dt: float) -> void:
	if spet_l.size(): _spet_tik(dt)
	klok += dt; combo_t += dt; strijd = maxf(0.0, strijd - dt); position = Vector2.ZERO; size = get_viewport_rect().size
	if slag: slag.t -= dt; if slag.t <= 0.0: var q = slag; slag = null; _raak(q)
	if werk: _werk_tik(dt)
	if doek: _doek_tik(dt)
	_mes_tik(dt); _koppen(dt); _spuiten(dt); queue_redraw()
func _draw() -> void:
	if spel.film.bezig or g.menu.open_: return
	var v := -1.0; var t := ""
	if werk: v = werk.v; t = {"ring": "Ring afpakken", "arm": "Arm breken", "vingers": "Vingers breken", "buik": "Buik opensnijden", "hoofd": "Hoofd eraf"}[werk.s]
	elif doek: v = doek.v; t = "Doek"
	if v >= 0.0: _balk(Vector2(size.x * .5 - 130, size.y - 176), 260.0, v, Color(.70, .06, .05) if werk else Color(.78, .76, .66), t + "   (loslaten is ophouden)")
	elif strijd > 0.0 and spel.ruzie.ik_hp < 99.0 and not spel.ruzie.bezig(): _balk(Vector2(size.x * .5 - 100, size.y - 150), 200.0, spel.ruzie.ik_hp / 100.0, Color(.55, .70, .25), spel.Kar.L[g.karakter].naam)
	if strijd > 0.0 and v < 0.0:      # hoe staat de ander ervoor
		for w in g.buurt.lopers:
			if w.deel.has("gw") and w.deel.gw.klap > 0 and w.n.visible and w.p.distance_to(jp()) < 9.0:
				var p: Vector3 = w.n.global_position + Vector3(0, 2.0, 0); if g.cam.is_position_behind(p): continue
				var s: Vector2 = g.cam.unproject_position(p); draw_rect(Rect2(s - Vector2(35, 4), Vector2(70, 8)), Color(0, 0, 0, .55)); draw_rect(Rect2(s - Vector2(33, 2), Vector2(66 * clampf(w.deel.gw.hp / 100.0, 0, 1), 4)), Color(.80, .12, .09))
func _balk(p: Vector2, b: float, v: float, k: Color, t: String) -> void: draw_style_box(O_.vlak(Color(0, 0, 0, .6), 7), Rect2(p - Vector2(5, 5), Vector2(b + 10, 22))); draw_rect(Rect2(p, Vector2(b * clampf(v, 0, 1), 12)), k); draw_string(O_.letter(true), p + Vector2(-60, -14), t, HORIZONTAL_ALIGNMENT_CENTER, b + 120, 17, O_.WIT)
