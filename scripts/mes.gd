extends Node
## Het mes dat er gewoon ligt. Pakken, wegschoppen of laten liggen: alles mag, en iedereen reageert erop.
## Bewust geen handleiding: schade, tijden en krachten zijn spelwaarden.
const Buikwond := preload("res://scripts/buikwond.gd")
var main; var n: MeshInstance3D; var van: Node3D; var ligt := true; var weg := false; var v := Vector3.ZERO; var draai := 0.0; var bloed := 0.0; var bm: Array = []
var wonden := {}      # fighter -> Buikwond
var wil: Node3D; var wil_t := 0.0; var gezegd := {}; var schuif := 0.0; var licht: OmniLight3D
func begin(m) -> void:
	main = m; n = MeshInstance3D.new(); var me: ArrayMesh = load("res://assets/mes.res"); n.mesh = me; add_child(n)
	for i in me.get_surface_count():
		var q := StandardMaterial3D.new(); q.vertex_color_use_as_albedo = true; q.vertex_color_is_srgb = true; q.roughness = me.get_meta("rough")[i]; q.metallic = 0.0 if i == 1 else .85; n.set_surface_override_material(i, q); bm.append(q)
	var p := Vector3(-.95, .011, 4.9); p = main.wereld.duw_uit(p, .25); p.y = .011; n.position = p; n.basis = _plat(2.2); wil_t = randf_range(14, 26)
	licht = OmniLight3D.new(); licht.omni_range = 1.3; licht.light_energy = .55; licht.light_color = Color(.85, .92, 1); licht.position = p + Vector3(.2, .5, .2); add_child(licht)
func _plat(a: float) -> Basis: return Basis(Vector3.UP, a) * Basis(Vector3.FORWARD, PI * .5)
func afstand(f: Node3D) -> float: return Vector2(f.position.x - n.position.x, f.position.z - n.position.z).length() if ligt and not weg else 99.0

func pak(f: Node3D) -> bool:
	if afstand(f) > 1.35: return false
	ligt = false; van = f; f.mes = true; f.garde = main.M.MES; licht.visible = false; wil = null; main.sfx.speel("mespak", n.position, 0)
	if f == main.jebbe: _iedereen_schrikt()
	else:
		main.hud.zeg(f.naam, ["Zo. En nu?", "Kom maar. Kom maar!", "Blijf staan. Ik meen het."][randi() % 3], 3); f.agressie = clampf(f.agressie * 1.2, .3, .95); main.stats.vijandmes = 1
	return true
func schop(f: Node3D) -> void:
	if afstand(f) > 1.3: return
	var d := -Basis(Vector3.UP, f.yaw).z; v = (d + Vector3(randf() - .5, 0, 0) * .3).normalized() * 7.0; draai = 16.0; main.sfx.speel("messchuif", n.position, 3); licht.visible = false
	if f == main.jebbe: main.stats.messchop = 1; main.hud.zeg("", "Het mes verdwijnt in het donker. Nu heeft niemand het.", 3)
func val(f: Node3D) -> void:
	if van != f: return
	van = null; f.mes = false; f.garde = main.M.GUARD; ligt = true; v = Vector3(randf() - .5, 1.2, randf() - .5); draai = 5.0; n.position = f.jp[10]; wil_t = randf_range(8, 16)
	for e in main.vijanden: if e.garde == main.M.WIJK: e.garde = main.M.GUARD
func laat_los() -> void:
	## F met het mes in je hand: neerleggen kan altijd
	if van != main.jebbe: return
	val(van); main.stats.mesneer = 1; var a: Array = main.vijanden.filter(func(e): return main.actief(e))
	if a.size() > 0: main.hud.zeg(a[0].naam, ["...Oké. Oké. Goed zo.", "Dat was het slimste wat je vandaag deed.", "Jezus, man. Jezus."][randi() % 3], 3)
func _iedereen_schrikt() -> void:
	main.stats.mes = 1; main.kop.plus(.06); var a: Array = main.vijanden.filter(func(e): return main.actief(e)); var i := 0
	for e in a:
		e.garde = main.M.WIJK; e.denk_t = .9; e.plan = "cirkel"
		if e.lef < .45 and a.size() > 1 and i > 0 and randf() < .7: e.weg = true; e.lot = "gegaan"; e.los(); main.hud.zeg(e.naam, "Hier ga ik niet voor dood.", 3)
		i += 1
	if a.size() > 0: get_tree().create_timer(.7).timeout.connect(func(): if is_instance_valid(main) and main.actief(a[0]): main.hud.zeg(a[0].naam, ["Hij heeft een mes. Hij heeft een MES.", "Doe normaal, man. Leg dat ding neer.", "Rustig. Rustig! We kunnen praten."][randi() % 3], 3))
	main.hud.tip("Links: snijden     Rechts: lange haal     Vooruit + rechts: steken\nF: mes neerleggen. Dat kan altijd.", 7)

func tick(dt: float) -> void:
	if van:
		var b: Basis = van.skel.global_transform.basis.orthonormalized() * van.B[10]; var d := (b * Vector3(.50, -.52, -.70)).normalized(); var y := (b * Vector3(-.45, .30, -.55)); y = (y - d * y.dot(d)).normalized()      # lemmet steekt uit de duimkant van de vuist
		n.global_transform = Transform3D(Basis(y.cross(-d).normalized(), y, -d), van.jp[10] + b * Vector3(.046, -.056, -.008) * van.maat)
	elif v.length() > .05 or n.position.y > .02:
		v.y -= 9.8 * dt; n.position += v * dt; var q: Vector3 = main.wereld.duw_uit(n.position, .05)
		if Vector2(q.x - n.position.x, q.z - n.position.z).length() > .001: v.x *= -.25; v.z *= -.3; main.sfx.speel("mesval", n.position, -4); n.position = Vector3(q.x, n.position.y, q.z)
		n.rotate_y(draai * dt); draai = move_toward(draai, 0, dt * 12)
		if n.position.y < .011:
			if v.y < -1.0: main.sfx.speel("mesval", n.position, -2)
			n.position.y = .011; v.y = 0; v = v.move_toward(Vector3.ZERO, dt * 5.5); n.basis = n.basis.orthonormalized().slerp(_plat(atan2(-n.basis.z.x, -n.basis.z.z) + PI), minf(1, dt * 14))
			if main.stats.has("messchop") and v.length() < .3: weg = true
	for w in wonden.values(): w.tick(dt)
	_slachtoffers(dt)
	if main.fase == main.F.STEEG or main.fase == main.F.GEVECHT:
		var a := afstand(main.jebbe)
		if a < 1.5 and not gezegd.has("tip"): gezegd.tip = 1; main.hud.zeg("", "Er ligt een mes. Van niemand. Van wie het pakt.", 4)
		if a < 1.35: main.hud.tip("E: mes pakken     F: wegschoppen     of laat het liggen", .4)
	if main.fase == main.F.GEVECHT and ligt and not weg: _iemand_kijkt(dt)
func _iemand_kijkt(dt: float) -> void:
	## laat je het liggen, dan kan een ander op ideeen komen
	if wil:
		if not main.actief(wil) or wil.state in [6, 7]: wil = null; wil_t = 12.0
		return
	wil_t -= dt
	if wil_t > 0: return
	wil_t = randf_range(9, 16); var a: Array = main.vijanden.filter(func(e): return main.actief(e) and e.hp < e.hp_max * .75 and e.agressie > .45 and e.plank == 0 and not wonden.has(e))
	if a.size() > 0 and randf() < .45 and not gezegd.has("greep"): wil = a[randi() % a.size()]; gezegd.greep = 1; main.hud.zeg("", "%s kijkt naar het mes." % wil.naam, 2.5)

# ------------------------------------------------------------------ wat het mes doet
func raak(v_: Node3D, dader: Node3D, i: Dictionary) -> void:
	var soort: String = i.mes; var mij: bool = v_ == main.jebbe; var p: Vector3 = i.punt; bloed = minf(1, bloed + .3); bm[0].albedo_color = Color.WHITE.lerp(Color(.55, .10, .09), bloed); bm[0].metallic = .85 - .5 * bloed
	if i.soort == "blok":      # met je armen een mes afweren
		var k := randi() % 2; v_.arm_snede(k, randf_range(.35, .75), randf_range(.0022, .0040), .5); main.sfx.speel("snij%d" % (randi() % 2), p, 1); main.wereld.bloed((v_.jp[6 + k * 3] + v_.jp[7 + k * 3]) * .5, i.dir, .35); v_.bloedverlies += .03
		if not mij and not gezegd.has("afweer"): gezegd.afweer = 1; main.hud.zeg(v_.naam, "Mijn arm- je snijdt in mijn ARM-", 2)
		return
	main.sfx.speel("steek" if soort == "steek" else "snij%d" % (randi() % 2), p, 4 if soort != "snij" else 1); main.schud = maxf(main.schud, .25 + .2 * i.kracht); main.stats.gesneden = main.stats.get("gesneden", 0) + (0 if mij else 1)
	if randf() < .7: main.sfx.speel("pers%d" % (randi() % 3), v_.jp[4], 0, .95)
	match soort:
		"snij":
			var q := randf(); var kant := -1.0 if dader.clip_name == "snij" else 1.0
			if q < .45: v_.arm_snede(0 if kant < 0 else 1, randf_range(.25, .75), randf_range(.0025, .0045), .5); main.wereld.bloed(p, i.dir, .4)
			elif q < .86:
				var y := randf_range(1.16, 1.33); var x := randf_range(-.03, .03); var h := randf_range(.02, .05) * kant; var L := randf_range(.055, .095); _snij_romp(v_, Vector2(x - L, y - h), Vector2(x + L, y + h), randf_range(.0028, .0048), .4); main.wereld.bloed(p, i.dir, .35)
			else: v_.verwond(v_.PLEK.jukb * Vector3(-kant, .985, 1), .032, .05, 1.3, .7); main.wereld.bloed(v_.kin() + Vector3(0, .06, 0), i.dir, .5)
			v_.set_meta("mesbloed", v_.get_meta("mesbloed", 0.0) + .25)
		"steek":
			var c := Vector2(randf_range(-.075, .075), randf_range(1.00, 1.13)); var r := Vector2(.013, .006).rotated(randf_range(-.6, .6)); var s := _snij_romp(v_, c - r, c + r, .0048, .9); v_.set_meta("mesbloed", v_.get_meta("mesbloed", 0.0) + (.5 if mij else 1.3)); v_.set_meta("steken", v_.get_meta("steken", 0) + 1); main.wereld.bloed(p, i.dir, .3)
			if not mij and not wonden.has(v_): _wond(v_, s[0], s[1], false)
			_houdt_vast(v_, mij)
		"haal":
			var h := randf_range(-.012, .012); var y := 1.058; var a := Vector2(.105, y + h); var b := Vector2(-.105, y - h)
			if mij: _snij_romp(v_, a * Vector2(.7, 1), b * Vector2(.7, 1), .0042, .4); v_.set_meta("mesbloed", v_.get_meta("mesbloed", 0.0) + .4); main.wereld.bloed(p, i.dir, .5); return
			var diep: int = v_.get_meta("haal", 0) + (2 if i.get("tegen", false) else 1); v_.set_meta("haal", diep); var s: Array
			if diep < 2:      # huid en vet open, de buikwand houdt het nog
				var za: Vector3 = Vector3(a.x, a.y, v_.huid_z(a.x, a.y)); var zb: Vector3 = Vector3(b.x, b.y, v_.huid_z(b.x, b.y)); v_.snijd(za, zb, .0080, .5, 0); v_.verwond((za + zb) * .5 + Vector3(0, -.03, 0), .055, 0, 0, .7); v_.set_meta("mesbloed", v_.get_meta("mesbloed", 0.0) + .5); main.wereld.bloed(p, i.dir, .7)
				if not gezegd.has("haal1"): gezegd.haal1 = 1; main.hud.zeg("", "Huid en vet liggen open. De buikwand houdt nog. Dit is nog te hechten.", 3.5)
				_medisch("SNEE OVER DE BUIK\nhuid en onderhuids vet open, spier heel")
			else: _open(v_, a, b, p, i.dir)
func _snij_romp(v_, a: Vector2, b: Vector2, breed: float, diep: float) -> Array:
	var za := Vector3(a.x, a.y, v_.huid_z(a.x, a.y)); var zb := Vector3(b.x, b.y, v_.huid_z(b.x, b.y)); v_.snijd(za, zb, breed, diep); v_.verwond((za + zb) * .5 + Vector3(0, -.012, 0), .022 + a.distance_to(b) * .12, 0, 0, .6); return [za, zb]
func _wond(v_, a: Vector3, b: Vector3, lang: bool) -> void:
	if wonden.has(v_): wonden[v_].verleng(a, b); wonden[v_].t = 0.0; return
	var w := Buikwond.new(); add_child(w); w.begin(v_, main, a, b, lang); wonden[v_] = w
	if not lang: _medisch("STEEKWOND BUIK\nvetschort (omentum) komt naar buiten")
func _medisch(t: String) -> void:
	main.hud.medisch.text = t; med_t = 3.4
var med_t := 0.0
func _open(v_, a: Vector2, b: Vector2, p: Vector3, dir: Vector3) -> void:
	## de buikwand gaat open, gewoon midden in het gevecht
	var za := Vector3(a.x, a.y, v_.huid_z(a.x, a.y)); var zb := Vector3(b.x, b.y, v_.huid_z(b.x, b.y)); v_.snijd(za, zb, .021, 1.0, 0); var eerst: bool = not (wonden.has(v_) and wonden[v_].lang)
	if not eerst: wonden[v_].doel = minf(28, wonden[v_].doel + 6); main.wereld.bloed(p, dir, .6); return
	_wond(v_, za, zb, true); v_.verwond((za + zb) * .5 + Vector3(0, -.05, 0), .075, 0, 0, 1.1); v_.verwond(Vector3(.03, .86, -.10), .06, 0, 0, .8); main.wereld.bloed(p, dir, 1.0); main.sfx.speel("glij", p, 3); v_.set_meta("mesbloed", v_.get_meta("mesbloed", 0.0) + 2.2); v_.set_meta("open", true)
	main.slowmo = .55; main.stats.buik = main.stats.get("buik", 0) + 1; main.kop.plus(.10); _medisch("BUIKWAND OPEN\nvetschort en lussen dunne darm buiten de buik"); _houdt_vast(v_, false)
	v_.lef *= .5; get_tree().create_timer(.9).timeout.connect(func(): if is_instance_valid(v_) and not v_.uitgeschakeld: main.hud.zeg(v_.naam, ["Wat... wat is dat? Is dat van mij?", "Nee. Nee nee nee. Dat moet terug.", "Mama."][randi() % 3], 3.5))
	for e in main.vijanden:
		if e == v_ or not main.actief(e): continue
		e.lef *= .55
		if randf() > e.lef + .15: e.weg = true; e.lot = "gegaan"; e.los(); main.sfx.speel("kots", e.jp[4], -4); get_tree().create_timer(2.0).timeout.connect(func(): if is_instance_valid(e): main.hud.zeg(e.naam, "Zijn- zijn darmen- ik ben weg. Ik ben WEG.", 3))
func _houdt_vast(v_, mij: bool) -> void:
	if mij: return
	v_.garde = main.M.BUIKVAST; v_.mank = .48 if v_.has_meta("open") else .75
	if v_.mes: val(v_)

func _slachtoffers(dt: float) -> void:
	med_t -= dt
	if med_t <= 0 and med_t > -.5 and main.xr_t < 0: main.hud.medisch.text = ""; med_t = -1.0
	for f in main.iedereen:
		var mb: float = f.get_meta("mesbloed", 0.0)
		if mb <= 0: continue
		var w = wonden.get(f)
		if w and not main.arm.bezig() and not f.dood:      # handen op de wond zolang hij bij is
			var twee: bool = f.state in [6, 8] or f.weg or f.has_meta("open") and f.state != 1
			if f.state != 6 or f.hp > 0: f.hand_w = move_toward(f.hand_w, 1.0, dt * 4); f.hand_doel[0] = w.hand(0); f.hand_doel[1] = w.hand(1) if twee and not f.mes else Vector3.ZERO
		if f == main.jebbe or main.fase != main.F.GEVECHT or f.uitgeschakeld: continue
		f.hp -= dt * mb * .55; f.adem = minf(f.adem, 100.0 - mb * 12.0)
		if f.hp <= 0:      # bloeddruk weg: door de knieen, geen klap nodig
			f.hp = 0; f.uitgeschakeld = true; f.stijf_kans = 0.0; f.los(); var d := -Basis(Vector3.UP, f.yaw).z; f.val(-d * .8, -d * .5); main.hud.zeg("", "%s gaat zitten, alsof hij even moet nadenken. Dan ligt hij." % f.naam, 3.5); main._ko(f)
func bloedt(f) -> bool: return f.get_meta("mesbloed", 0.0) >= 3.0 and not f.has_meta("geholpen")
func help(f) -> void:
	## 112 en je jas erop. Dit is precies wat hem redt.
	f.set_meta("geholpen", true)
	if wonden.has(f): wonden[f].druk_dicht()
	main.stats.gered = main.stats.get("gered", 0) + 1; sirene_t = 0.0; main.sfx.lus.sirene.play()
var sirene_t := -1.0
func geluid(dt: float) -> void:
	if sirene_t >= 0: sirene_t += dt; main.sfx.zet("sirene", clampf((sirene_t - 2.0) / 18.0, 0, .35), dt); main.gsm.light_color = Color(.15, .35, 1); main.gsm.omni_range = 30; main.gsm.position = Vector3(0, 4, -12); main.gsm.light_energy = clampf((sirene_t - 6.0) * .5, 0, 5) * (1.0 if fmod(sirene_t * 2.2, 1.0) < .3 else .05)
func uitslag(f) -> void:
	## wat er van hem wordt als jij weg bent
	if f.dood or f.get_meta("mesbloed", 0.0) <= 0: return
	if bloedt(f) and f.get_meta("steken", 0) >= 3: f.dood = true; f.lot = "dood"
