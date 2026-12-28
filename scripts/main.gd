extends Node3D
## JUST A MAN WITH GLASSES. Verloop van het verhaal, besturing, camera en alles wat een klap doet voelen.
const Fighter := preload("res://scripts/fighter.gd")
const Vijand := preload("res://scripts/vijand.gd")
const M := preload("res://scripts/moves.gd")
enum F { TITEL, THUIS, INTRO, STEEG, GEVECHT, NA, EINDE, VERLOREN, PROLOOG, DAG, KRANT }
const Thuis := preload("res://scripts/thuis.gd")
const Nachten := preload("res://scripts/nachten.gd")

var wereld: Node3D; var sfx: Node; var hud: CanvasLayer; var cam: Camera3D
var dag: Node3D; var kop: Node; var arm: Node; var mes: Node; var daad := {}; var jebbe: Fighter; var vijanden: Array = []; var iedereen: Array = []
var nacht: Dictionary; var golf := 0; var golf_t := -1.0; var melding := ""
var fase: int = F.TITEL; var ft := 0.0
var cy := 0.0; var cp := -.10; var cpos := Vector3.ZERO; var ckijk := Vector3.ZERO; var cafst := 2.5
var schud := 0.0; var fov_stoot := 0.0; var slowmo := 0.0; var klok := 0.0
var beurt: Vijand; var beurt_t := 0.0
var plank_n: Node3D; var plank_vrij := true; var plank_v := Vector3.ZERO; var plank_los := false
var kwal := 2; var kleurloos := 0.0; var stil_t := 0.0
var slaat: Vijand; var regel := 0; var regel_t := 2.0
var gehad := {}; var gsm: OmniLight3D; var vul: OmniLight3D; var gsm_t := -1.0
var stats := {"uitgedeeld": 0, "geincasseerd": 0, "geld": 0, "eerste": false}
var bot: RefCounted; var geduwd := false; var gepauzeerd := false; var klaar := false
var tekst_i := 0


func _ready() -> void:
	if "--wijk" in OS.get_cmdline_user_args(): get_tree().change_scene_to_file.call_deferred("res://scenes/open_wereld.tscn"); set_process(false); set_physics_process(false); set_process_input(false); set_process_unhandled_input(false); return      # testlocatie, voor de Windows-versie
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--bot") or a == "--invoer": Thuis.opslaan = false
		if a.begins_with("--nacht=") and Thuis.D.is_empty(): Thuis.nieuw(); Thuis.D.nacht = int(a.get_slice("=", 1)); Thuis.D.luiers = 3; Thuis.begin = "nacht" if Thuis.begin == "titel" else Thuis.begin
		if a.begins_with("--dag=") and not Thuis.D.has("dagtest"): load("res://tests/dagproef.gd").zet(Thuis, a.get_slice("=", 1))
	if Thuis.D.is_empty(): Thuis.laad()
	var is_dag: bool = Thuis.begin == "dag" and not Thuis.D.gisteren.is_empty()
	nacht = Nachten.nacht(int(Thuis.D.gisteren.nacht if is_dag else Thuis.D.nacht), Thuis.D.lots)
	wereld = preload("res://scripts/wereld.gd").new(); wereld.dag = is_dag; wereld.plek = nacht.plek; add_child(wereld)
	sfx = preload("res://scripts/sfx.gd").new(); add_child(sfx)
	hud = preload("res://scripts/hud.gd").new(); add_child(hud)
	kop = preload("res://scripts/kop.gd").new(); kop.main = self; kop.p = Thuis.D.prikkel; add_child(kop)
	for q in ["armbreuk", "vingers", "keel"]: daad[q] = load("res://scripts/%s.gd" % q).new(); daad[q].main = self; add_child(daad[q])
	arm = daad.armbreuk
	cam = Camera3D.new(); cam.fov = 58; cam.near = .06; cam.far = 80; add_child(cam); cam.current = true
	var ca := CameraAttributesPractical.new(); ca.dof_blur_far_enabled = true; ca.dof_blur_far_distance = 11; ca.dof_blur_far_transition = 9; ca.dof_blur_amount = .045; cam.attributes = ca
	jebbe = Fighter.new(); add_child(jebbe); if Thuis.rust() == "muziek": kop.kop_max = 24.0
	if Thuis.rust() == "gamen": jebbe.parry = .30
	jebbe.setup(load("res://assets/mens/jebbe.res"), self, {"wallen": .85, "rood": .45}); jebbe.speler = true; jebbe.naam = "Jebbe"
	jebbe.snelheid = 2.55; jebbe.hp_max = Thuis.hp_max(); jebbe.hp = clampf(Thuis.D.hp, 45, jebbe.hp_max); jebbe.luiers = Thuis.D.luiers; jebbe.kracht_f = 1.2 if Thuis.D.lood else 1.0; jebbe.bescherm = (.82 if Thuis.D.bitje else 1.0) * maxf(.5, pow(.86, Thuis.verlies))
	jebbe.plaats(Vector3(.2, 0, 9.5), 0.0); iedereen = [jebbe]
	for g in (0 if is_dag else nacht.golven.size()):
		for i in nacht.golven[g].size(): _maak(nacht.golven[g][i], g, i, nacht.golven[g].size())
	for v in iedereen: v.geraakt.connect(_geraakt); v.klap_muur.connect(_muur)
	plank_n = MeshInstance3D.new(); var b := BoxMesh.new(); b.size = Vector3(.028, .95, .085); plank_n.mesh = b; var pm := StandardMaterial3D.new(); pm.albedo_color = Color(.30, .20, .12); pm.roughness = .7; plank_n.material_override = pm; add_child(plank_n)
	plank_n.position = Vector3(1.75, .02, 3.6); plank_n.rotation = Vector3(PI / 2, .7, 0)
	mes = load("res://scripts/mes.gd").new(); add_child(mes); mes.begin(self)
	gsm = OmniLight3D.new(); gsm.light_color = Color(.55, .75, 1); gsm.omni_range = 1.6; gsm.light_energy = 0; add_child(gsm)
	vul = OmniLight3D.new(); vul.light_color = Color(.80, .86, 1.0); vul.omni_range = 8.0; vul.light_energy = 2.2; vul.light_specular = .25; vul.light_volumetric_fog_energy = 0.0; add_child(vul)
	luier_n = Node3D.new(); add_child(luier_n); luier_n.visible = false; var lm := MeshInstance3D.new(); var lme: ArrayMesh = load("res://assets/luier.res"); lm.mesh = lme; luier_n.add_child(lm)
	for i in 2: var m := StandardMaterial3D.new(); m.vertex_color_use_as_albedo = true; m.vertex_color_is_srgb = true; m.roughness = lme.get_meta("rough")[i]; lm.set_surface_override_material(i, m)
	luier_dik = wereld.spatter(Color(.13, .065, .02), .012, 90, 3.6); splinters = wereld.spatter(Color(.62, .66, .64), .0017, 60, .75); splinters.reparent(self); splinters.lifetime = 1.1; (splinters.process_material as ParticleProcessMaterial).gravity = Vector3(0, -.8, 0); (splinters.material_override as StandardMaterial3D).shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	match Thuis.begin if not Thuis.begin == "dag" or is_dag else "thuis":
		"dag": fase = F.DAG; dag = load("res://scripts/dag.gd").new(); add_child(dag); dag.begin(self); if not bot: Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		"thuis": _naar_thuis()
		"proloog": _proloog()
		"nacht": fase = F.INTRO; tekst_i = 0; _intro_tekst()
		_: _titelscherm()
	kwal = clampi(int(Thuis.D.get("kwal", 2)), 0, 3); wereld.kwaliteit(kwal)
	for a in OS.get_cmdline_user_args():
		if a == "--invoer": set_meta("t", load("res://tests/invoer.gd").new()); get_meta("t").start(self, a)
		if a.begins_with("--bot"): bot = load("res://tests/bot.gd").new(); bot.start(self, a)
	_camera(1.0)

func _maak(id: String, g: int, i: int, n: int) -> void:
	var d := Nachten.mens(id, Thuis.D.lots); var v: Vijand = Vijand.new(); add_child(v); v.setup(load("res://assets/mens/%s.res" % d.mesh), self, d.get("stijl", {}))
	v.def = d; v.id = d.id; v.naam = d.naam; v.hp = d.hp; v.hp_max = d.hp; v.snelheid = d.snel; v.wind = d.wind; v.lef = d.lef; v.agressie = d.agr; v.blokkans = d.blok; v.geld = d.geld; v.golf = g; v.hier = g == 0; v.kracht_f = .82 if Thuis.D.nacht >= 3 else .92
	var x := (i - (n - 1) * .5) * 1.35; var z := -2.6 - .3 * i
	if g > 0: z = -9.4 + .5 * i; v.visible = false
	v.plaats(wereld.duw_uit(Vector3(x, 0, z), .35), PI - .25 + .6 * i)
	if d.get("gips", false): v.zet_gips(1); v.kracht_f *= .78
	v.basis_houding = M.TOUGH; v.base = M.TOUGH.duplicate(); v.cur = M.TOUGH.duplicate(); vijanden.append(v); iedereen.append(v)
func wie(id: String) -> Vijand:
	for v in vijanden: if v.id == id.rstrip("23456789") or v.def.id == id: return v
	return vijanden[0]
func hier() -> Array: return vijanden.filter(func(v): return v.hier)

func _titelscherm() -> void:
	fase = F.TITEL; var door: bool = Thuis.D.nacht > 1
	hud.titel.text = "JUST A MAN\nWITH GLASSES"; hud.sub.text = ("Enter: verder met nacht %d\nN: opnieuw beginnen\n\n\n" % int(Thuis.D.nacht) if door else "\n\nklik of druk op Enter\n\n\n") + "18+  extreem geweld, vernedering, dood, depressie en sombere gedachten\nF3: rustiger beeld en geluid (minder trillen, flitsen en piepen)\n\nHerken je iets van Jebbe bij jezelf? Praten helpt: 113.nl of 0800-0113"
func _naar_thuis() -> void:
	fase = F.THUIS; ft = 0; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if Thuis.D.nacht > 5 and not Thuis.D.slot: Thuis.D.slot = true; _slot(); return
	hud.mid.add_theme_font_size_override("font_size", 24); hud.mid.text = Thuis.scherm(melding)
var slot_t := false
func _slot() -> void:
	slot_t = true; var D: Dictionary = Thuis.D; hud.mid.add_theme_font_size_override("font_size", 25)
	var t := "Vijf nachten.\n\nDoden: %d      Gebroken botten: %d      Excuses met volle mond: %d\nGeld: %d euro%s\n\n" % [D.doden, D.breuken, D.sorry, D.geld, "      Snackbar: 1" if D.snackbar else ""]
	if D.weg >= 4: t += "Vijf nachten lang liep je weg.\nOp de zesde stond er niemand meer.\n\nJe moeder heeft soep. Jullie kijken tv.\nHet is de beste avond van het jaar."
	elif D.doden == 0: t += "Niemand is dood. Dat had je bijna niet gered.\n\nJe zus stuurt een bericht: \"Kom je zondag eten?\"\nJe typt: \"Oké. Dankjewel.\"\n\nDit keer meen je het."
	elif D.doden < 6: t += "Mensen gaan voor je opzij. Ze noemen je Jebbe, niet Robert.\n\nJe moeder heeft de foto van je twaalfde verjaardag weggehaald.\nDie met de taart. Waar je nog lachte."
	else: t += "Niemand lacht nog om je. Er is niemand meer.\n\nJe zit in %s. De frituur bromt.\nEr komt een jongen binnen met trillende handen.\n\nJe herkent hem meteen." % ("je eigen snackbar" if D.snackbar else "een lege snackbar")
	hud.mid.text = t + "\n\n\nJe denkt dat het nu klaar is.\nJe hoofd denkt van niet.\n\nEnter: er komt geen einde"

var pro_i := 0; var pro_k := -1; var pro_t := 0.0
func _proloog() -> void:
	## de weken ervoor: laten voelen hoe het zich opstapelt
	fase = F.PROLOOG; ft = 0; var q: Dictionary = Nachten.PROLOOG[pro_i]; hud.mid.add_theme_font_size_override("font_size", 28); pro_t = maxf(0, q.p + kop.get_meta("af", 0.0)); kop.p = clampf(pro_t, .05, .8)
	var t: String = q.t
	if q.has("k") and pro_k < 0:
		t += "\n\n"
		for i in q.k.size(): t += "\n%d   %s" % [i + 1, q.k[i][0]]
	elif q.has("k"):
		t = q.k[pro_k][1]
	hud.mid.text = t
	if q.has("g") and pro_k < 0 and q.g.begins_with("gerommel"): sfx.speel(q.g, cam.position, 6)
func _pro_kies(n: int) -> void:
	var q: Dictionary = Nachten.PROLOOG[pro_i]
	if not q.has("k") or pro_k >= 0 or n >= q.k.size() or ft < .4: return
	pro_k = n; var k: Array = q.k[n]
	kop.set_meta("af", kop.get_meta("af", 0.0) + k[2]); kop.buik = clampf(kop.buik + k[3], .05, .6); kop.blaas = clampf(kop.blaas + k[4], .05, .6)
	_proloog()
func _pro_verder() -> void:
	if Nachten.PROLOOG[pro_i].has("k") and pro_k < 0: return
	pro_k = -1; pro_i += 1
	if pro_i < Nachten.PROLOOG.size(): _proloog(); return
	Thuis.D.prikkel = clampf(kop.p, .2, .7); fase = F.INTRO; tekst_i = 0; _intro_tekst()

func _intro_tekst() -> void:
	ft = 0; hud.mid.add_theme_font_size_override("font_size", 30); hud.mid.text = ("%s\n%s\n\n\n" % [nacht.titel, nacht.naam] if tekst_i == 0 else "") + nacht.intro[tekst_i]
func _naar_steeg() -> void:
	fase = F.STEEG; ft = 0; hud.titel.text = ""; hud.sub.text = ""; hud.mid.text = ""
	if not bot: Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	hud.tip("Lopen: W A S D     Kijken: muis\nVooruit staan zij. Achter je is de weg naar huis." if Thuis.D.nacht == 1 else "Q: volle luier gooien (%d)\nVooruit staan zij. Achter je is de weg naar huis." % jebbe.luiers, 9)

func _input(e: InputEvent) -> void:
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		cy -= e.relative.x * .0026; cp = clampf(cp - e.relative.y * .0022, -.75, .45)
	var druk: bool = (e is InputEventKey or e is InputEventMouseButton or e is InputEventJoypadButton) and e.pressed and not e.is_echo()
	if not druk: return
	if e is InputEventKey:
		match e.physical_keycode:
			KEY_ESCAPE:
				gepauzeerd = not gepauzeerd
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if gepauzeerd else Input.MOUSE_MODE_CAPTURED
				hud.mid.text = "PAUZE\n\nEsc: verder     R: deze nacht opnieuw     N: helemaal opnieuw     F10: afsluiten\nF1: grafische kwaliteit     F2: bloed aan/uit     F3: rustiger beeld en geluid     F11: volledig scherm\n\nLinkermuis  snelle klap (3x = combo)\nRechtermuis  zware klap, na 2 rake klappen een opstoot\nShift  blokken (net op tijd = pareren)\nSpatie  ontwijken     E  vastgrijpen / oprapen     F  wegschoppen / mes neerleggen     Q  volle luier gooien\nIn een greep: links = knietje, rechts = gooien\nC (vasthouden)  ademen     H  koptelefoon" if gepauzeerd else ""
				return
			KEY_F1: kwal = (kwal + 3) % 4; Thuis.D.kwal = kwal; Thuis.bewaar(); wereld.kwaliteit(kwal); hud.tip("Grafische kwaliteit: " + ["laag", "midden", "hoog", "ultra"][kwal], 2); return
			KEY_F2: _bloed_knop(); return
			KEY_F3: Thuis.D.zacht = not Thuis.D.zacht; Thuis.bewaar(); hud.tip("Overprikkeling: " + ("rustiger beeld en geluid" if Thuis.D.zacht else "volledig"), 3); return
			KEY_F11:
				var w := DisplayServer.window_get_mode(); DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if w == DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN); return
			KEY_F10: get_tree().quit(); return
			KEY_R:
				if gepauzeerd or fase == F.VERLOREN: _opnieuw()
				return
			KEY_N:
				if fase == F.TITEL or fase == F.THUIS and klaar or gepauzeerd: Thuis.nieuw(); Thuis.bewaar(); Thuis.begin = "proloog"; _herlaad()
				return
	if gepauzeerd:
		if e is InputEventMouseButton: gepauzeerd = false; hud.mid.text = ""; Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		return
	if e is InputEventMouseButton and not e.button_index in [1, 2]: return
	if fase == F.TITEL and ft > .4: verder(); return
	if fase == F.INTRO and ft > .5: verder(); return
	if fase == F.PROLOOG:
		if e is InputEventKey and e.physical_keycode >= KEY_1 and e.physical_keycode <= KEY_3: _pro_kies(e.physical_keycode - KEY_1)
		elif e is InputEventKey and e.physical_keycode >= KEY_KP_1 and e.physical_keycode <= KEY_KP_3: _pro_kies(e.physical_keycode - KEY_KP_1)
		elif e is InputEventJoypadButton and Nachten.PROLOOG[pro_i].has("k") and pro_k < 0: _pro_kies({JOY_BUTTON_DPAD_LEFT: 0, JOY_BUTTON_DPAD_UP: 1, JOY_BUTTON_DPAD_RIGHT: 2}.get(e.button_index, 9))
		elif ft > .5: _pro_verder()
		return
	if fase == F.EINDE:
		if klaar and ft > 3.4: Thuis.begin = "dag"; _herlaad()
		return
	if fase == F.KRANT:
		if ft > 1.2: Thuis.begin = "thuis"; Thuis.bewaar(); _herlaad()
		return
	if fase == F.DAG:
		if e is InputEventKey:
			match e.physical_keycode:
				KEY_E: dag.e()
				KEY_F: dag.fkey()
				KEY_ENTER, KEY_KP_ENTER: if ft > .6: dag.naar_krant()
		elif e is InputEventJoypadButton:
			match e.button_index:
				JOY_BUTTON_B, JOY_BUTTON_X: dag.e()
				JOY_BUTTON_Y: dag.fkey()
				JOY_BUTTON_START: dag.naar_krant()
		return
	if fase == F.THUIS:
		if slot_t:
			if e is InputEventKey and e.physical_keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE] and ft > 1.0: slot_t = false; Thuis.bewaar(); _naar_thuis()
			return
		if e is InputEventKey and not klaar:
			var n: int = e.physical_keycode - KEY_1
			if e.physical_keycode >= KEY_KP_1 and e.physical_keycode <= KEY_KP_9: n = e.physical_keycode - KEY_KP_1
			if e.physical_keycode in [KEY_0, KEY_KP_0]: n = 9
			if n >= 0 and n < Thuis.WINKEL.size():
				var kon: bool = Thuis.kan(n); melding = Thuis.koop(n); sfx.speel("kassa" if kon else "blok", cam.position, -4 if kon else -10); hud.mid.text = Thuis.scherm(melding)
			elif e.physical_keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE] and ft > .4: Thuis.begin = "nacht"; _herlaad()
		elif e is InputEventJoypadButton and e.button_index == JOY_BUTTON_A and not klaar and ft > .4: Thuis.begin = "nacht"; _herlaad()
		return
	if xr_t >= 0: return
	if e is InputEventMouseButton:
		if e.button_index == 1: jebbe.wil.licht = true
		else: jebbe.wil.zwaar = true
	elif e is InputEventKey:
		match e.physical_keycode:
			KEY_SPACE: jebbe.wil.ontwijk = true
			KEY_E: _e_toets()
			KEY_Q: gooi_luier()
			KEY_F: _f_toets()
			KEY_H: kop.koptelefoon()
			KEY_1, KEY_KP_1: kies(1)
			KEY_2, KEY_KP_2: kies(2)
			KEY_3, KEY_KP_3: kies(3)
			KEY_4, KEY_KP_4: verneder("plas")
			KEY_5, KEY_KP_5: verneder("kots")
			KEY_6, KEY_KP_6: verneder("poep")
			KEY_7, KEY_KP_7: sorry()
			KEY_8, KEY_KP_8: doe("armbreuk")
			KEY_9, KEY_KP_9: doe("vingers")
			KEY_0, KEY_KP_0: doe("keel")
	elif e is InputEventJoypadButton:
		match e.button_index:
			JOY_BUTTON_X: jebbe.wil.licht = true
			JOY_BUTTON_Y: jebbe.wil.zwaar = true
			JOY_BUTTON_A: jebbe.wil.ontwijk = true
			JOY_BUTTON_B: _e_toets()
			JOY_BUTTON_LEFT_STICK: _f_toets()
			JOY_BUTTON_BACK: kop.koptelefoon()
			JOY_BUTTON_RIGHT_STICK: doe("vingers" if Input.get_joy_axis(0, JOY_AXIS_TRIGGER_LEFT) > .4 else ("keel" if Input.get_joy_axis(0, JOY_AXIS_TRIGGER_RIGHT) > .4 else "armbreuk"))
			JOY_BUTTON_DPAD_LEFT: kies(1)
			JOY_BUTTON_DPAD_UP: kies(2)
			JOY_BUTTON_DPAD_RIGHT: kies(3)
			JOY_BUTTON_DPAD_DOWN: verneder("plas")
			JOY_BUTTON_LEFT_SHOULDER: verneder("kots")
			JOY_BUTTON_RIGHT_SHOULDER:
				if fase == F.GEVECHT or fase == F.STEEG: gooi_luier()
				else: verneder("poep")

func _bloed_knop() -> void:
	wereld.bloed_aan = not wereld.bloed_aan
	for v in iedereen: for m in v.huid_m: m.set_shader_parameter("aan", 1.0 if wereld.bloed_aan else 0.0)
	hud.tip("Bloed en verwondingen: " + ("aan" if wereld.bloed_aan else "uit"), 2)
func _opnieuw() -> void:
	if fase == F.VERLOREN: Thuis.verlies += 1
	Thuis.D.hp = maxf(Thuis.D.hp, 90); Thuis.begin = "nacht"; _herlaad()
func _herlaad() -> void:
	Engine.time_scale = 1.0; get_tree().reload_current_scene()

func verder() -> void:
	ft = 0
	if fase == F.TITEL:
		if Thuis.D.nacht > 1: hud.titel.text = ""; hud.sub.text = ""; _naar_thuis(); return
		hud.titel.text = ""; hud.sub.text = ""; pro_i = 0; pro_k = -1; _proloog()
	elif fase == F.INTRO:
		tekst_i += 1
		if tekst_i < nacht.intro.size(): _intro_tekst()
		else: _naar_steeg()

func _f_toets() -> void:
	if not jebbe.kan_iets(): return
	if jebbe.mes: mes.laat_los()
	elif mes.afstand(jebbe) < 1.2: jebbe.draai(mes.n.position - jebbe.position, .8); jebbe._start("schop")
func _e_toets() -> void:
	if jebbe.state == Fighter.S.VAST: jebbe.worstel += .22
	elif jebbe.kan_iets() and jebbe.plank == 0 and mes.afstand(jebbe) < 1.2: jebbe.draai(mes.n.position - jebbe.position, .6); jebbe._start("oprapen")
	elif plank_vrij and not jebbe.mes and jebbe.kan_iets() and jebbe.position.distance_to(Vector3(plank_n.position.x, 0, plank_n.position.z)) < 1.1: jebbe._start("oprapen")
	else: jebbe.wil.grijp = true

# ------------------------------------------------------------------ hoofdlus
func _process(d: float) -> void:
	if gepauzeerd: return
	var echt := minf(d / maxf(.01, Engine.time_scale), .05)
	slowmo -= echt if xr_t < 0 else 0.0; Engine.time_scale = .35 if slowmo > 0 else move_toward(Engine.time_scale, 1.0, echt * 4)
	var dt := minf(d, .04); klok += dt; ft += dt
	if bot: bot.tick(self, dt)
	elif fase >= F.STEEG and fase != F.PROLOOG and kwal > 0: _tempo(d / maxf(.01, Engine.time_scale))
	if fase == F.DAG:
		if not bot: _besturing()
		dag.tick(dt)
	elif fase == F.KRANT: dag.krant_tick(dt)
	elif fase >= F.STEEG and fase != F.PROLOOG:
		if fase < F.EINDE and not bot: _besturing()
		elif fase >= F.EINDE: jebbe.wil.move = Vector3.ZERO
		_verloop(dt)
		_richt()
		for v in vijanden: v.denk(dt, jebbe, v == beurt or v == beurt2)
		var fdt := dt * _rontgen(echt)
		for v in iedereen:
			if v == jebbe or v.hier: v.tick(fdt)
		_uit_elkaar(); _plank(fdt); mes.tick(fdt); _vies(fdt); _bloedplas(dt); _luier(fdt); _tanden(dt)
	else:
		for v in hier(): v.tick(dt)
		jebbe.tick(dt)
	if xr_t < 0 or fase < F.STEEG: kop.tick(dt, fase in [F.STEEG, F.GEVECHT, F.NA])
	if arm.bezig(): arm.tick(minf(echt, .04))
	_camera(echt); wereld.tick(dt, cam.position); _geluid(echt); _scherm(echt)

var tempo_t := 0.0; var tempo_n := 0
func _tempo(d: float) -> void:
	## loopt het niet soepel op deze computer? dan gaat de kwaliteit vanzelf een stap omlaag
	tempo_t += d; tempo_n += 1
	if tempo_t < 4.0: return
	if tempo_n / tempo_t < 42.0: kwal -= 1; wereld.kwaliteit(kwal); hud.tip("Grafische kwaliteit verlaagd voor soepel beeld (F1: wijzigen)", 4)
	tempo_t = 0; tempo_n = 0

func _besturing() -> void:
	var x := float(Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT)) - float(Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT))
	var z := float(Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN)) - float(Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP))
	var j := Vector2(Input.get_joy_axis(0, JOY_AXIS_LEFT_X), Input.get_joy_axis(0, JOY_AXIS_LEFT_Y))
	if j.length() > .22: x += j.x; z += j.y
	var k := Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y))
	if k.length() > .18: cy -= k.x * .045; cp = clampf(cp - k.y * .03, -.75, .45)
	jebbe.wil.move = (Basis(Vector3.UP, cy) * Vector3(x, 0, z)).limit_length(1.0)
	jebbe.wil.blok = Input.is_physical_key_pressed(KEY_SHIFT) or Input.get_joy_axis(0, JOY_AXIS_TRIGGER_LEFT) > .4

var beurt2: Vijand = null
func actief(v: Vijand) -> bool: return v.hier and not v.uitgeschakeld and v.lot == "" and v.state != Fighter.S.SMEEKT and not v.weg

func _richt() -> void:
	## doel van de speler: wie het dichtst bij je blik of looprichting staat
	var best: Vijand = null; var bs := 99.0
	var kijk: Vector3 = jebbe.wil.move if jebbe.wil.move.length() > .3 else -Basis(Vector3.UP, cy).z
	for v in vijanden:
		if not v.hier or v.uitgeschakeld or v.weg or v.ligt() and v.hp <= 0: continue
		var d: Vector3 = v.position - jebbe.position; d.y = 0; var L := d.length()
		if L > 5.5: continue
		var s := L + kijk.angle_to(d) * 1.1 + (-.5 if v == jebbe.target else 0.0) + (2.5 if v.ligt() or v.state == Fighter.S.SMEEKT else 0.0)
		if s < bs: bs = s; best = v
	if jebbe.state != Fighter.S.AANVAL: jebbe.target = best
	if jebbe.state == Fighter.S.DOET: jebbe.look_point = Vector3.ZERO
	elif jebbe.state == Fighter.S.KNIEL and slaat: jebbe.look_point = slaat.hoofd()
	elif best: jebbe.look_point = best.hoofd()
	else: jebbe.look_point = jebbe.position + Vector3(0, 1.5, 0) - Basis(Vector3.UP, cy).z * 5

func _uit_elkaar() -> void:
	var a := iedereen.filter(func(f): return f.visible and not f.ligt() and f.state != Fighter.S.KNIEL)
	for i in a.size():
		for j in range(i + 1, a.size()):
			var p: Fighter = a[i]; var q: Fighter = a[j]
			if p.partner == q: continue
			var d := q.position - p.position; d.y = 0; var L := d.length()
			if L < .52 and L > .001:
				d *= (.52 - L) / L * .5; p.position = wereld.duw_uit(p.position - d, .3); q.position = wereld.duw_uit(q.position + d, .3)

# ------------------------------------------------------------------ verhaal

func _verloop(dt: float) -> void:
	beurt_t -= dt; stil_t -= dt
	var een: Vijand = vijanden[0]; var dk := 99.0
	for v in hier(): dk = minf(dk, jebbe.position.distance_to(v.position))
	match fase:
		F.STEEG:
			if dk < 9.0:
				regel_t -= dt
				if regel_t <= 0 and regel < nacht.pest.size(): hud.zeg(wie(nacht.pest[regel][0]).naam, nacht.pest[regel][1], 3.4); regel += 1; kop.plus(.045); regel_t = 4.6
			if dk < 5.0 and not gehad.has("t"): gehad.t = 1; hud.tip("Linkermuis: slaan.   Of draai je om en loop weg.", 8)
			for v in hier():
				var d: Vector3 = jebbe.position - v.position
				if d.length() < 9: v.draai(d, .04)
				if v.look_point == Vector3.ZERO: v.look_point = jebbe.hoofd()
			if jebbe.position.distance_to(een.position) < 1.25 and not geduwd and een.state == Fighter.S.VRIJ:
				geduwd = true; een.speel("duw"); var d := (jebbe.position - een.position).normalized(); jebbe.vel += d * 3.4; jebbe.stoot(d, .6, false); jebbe.speel("geraakt"); jebbe.zet(Fighter.S.GERAAKT); jebbe.stun = .45
				sfx.speel("blok", jebbe.borst(), -3, .8); schud = .35; hud.zeg(een.naam, "Opzouten.", 2)
			if jebbe.position.z > 14.2: _weggelopen()
		F.GEVECHT:
			if beurt == null or not actief(beurt) or beurt_t <= 0:
				var c := vijanden.filter(func(v): return actief(v) and not v.ligt()); c.shuffle()
				beurt = c[0] if c.size() > 0 else null; beurt2 = c[1] if c.size() > 2 and Thuis.D.nacht >= 5 else null
				beurt_t = randf_range(3.0, 5.5)
			if jebbe.ligt() and not jebbe.uitgeschakeld and jebbe.st > 1.35: jebbe.sta_op()
			if jebbe.state == Fighter.S.VAST:
				if not gehad.has("los"): gehad.los = 1; hud.tip("Druk snel op E om los te komen!", 3)
				if jebbe.wil.licht: jebbe.worstel += .2
				if jebbe.worstel > 1.0: jebbe.breek_los()
			if jebbe.uitgeschakeld and jebbe.st > 2.2: fase = F.VERLOREN; ft = 0
			elif not vijanden.any(func(v): return actief(v)) and not jebbe.uitgeschakeld:
				if golf + 1 < nacht.golven.size():
					golf_t = 3.6 if golf_t < 0 else golf_t - dt
					if golf_t < 2.2 and not gehad.has("g%d" % golf): gehad["g%d" % golf] = 1; hud.zeg(wie(nacht.tussen[0]).naam, nacht.tussen[1], 3.4)
					if golf_t <= 0: _golf()
				else:
					fase = F.NA; ft = 0; stil_t = 0; hud.hint_t = 0; jebbe.in_gevecht = false; jebbe.basis_houding = M.RELAX
			_uitleg()
		F.NA: _na(dt)
		F.VERLOREN:
			if ft > 1.2 and hud.mid.text == "": hud.mid.add_theme_font_size_override("font_size", 28); hud.mid.text = ["Ze laten je liggen in de regen.\n\nHet nieuwe filmpje is langer dan het vorige.", "Je wordt wakker met een vreemde schoen in je mond.\n\nHij is niet van jou.", "Iemand heeft LOSER op je voorhoofd geschreven.\n\nMet watervaste stift. In jouw handschrift."][randi() % 3] + "\n\n\nR: sta op en probeer het opnieuw"
		F.EINDE: _einde()
	if gsm_t >= 0:
		gsm_t += dt; var aan := gsm_t < 13 and fmod(gsm_t, 3.0) < 1.5
		gsm.light_energy = .9 if aan else 0.0
		if fmod(gsm_t, 3.0) < dt and gsm_t < 13: sfx.speel("tril", gsm.position, 5, 1)

func _golf() -> void:
	## de volgende groep komt aanlopen
	golf += 1; golf_t = -1.0; jebbe.hp = minf(jebbe.hp_max, jebbe.hp + 28); beurt = null
	for v in vijanden:
		if v.golf != golf: continue
		v.hier = true; v.visible = true; v.in_gevecht = true; v.basis_houding = M.GUARD; v.geduld = randf_range(.6, 1.6)
	hud.tip("Er komen er meer.", 3)

func _uitleg() -> void:
	var u := [[1.0, "Linkermuis: snel    Rechtermuis: zwaar    Shift: blokken    Spatie: ontwijken"], [11.0, "Twee rake klappen, dan rechtermuis: opstoot"], [20.0, "E: vastgrijpen.  Daarna links: knietje, rechts + richting: tegen de muur gooien"], [30.0, "Uitgeput? Houd afstand. Moeie armen slaan langzaam."], [40.0, "Q: gooi een volle luier in zijn gezicht"]]
	if Thuis.D.nacht > 1: return
	for i in u.size():
		if ft > u[i][0] and not gehad.has("u%d" % i): gehad["u%d" % i] = 1; hud.tip(u[i][1], 7)

func begin_gevecht() -> void:
	if fase != F.STEEG: return
	fase = F.GEVECHT; ft = 0; jebbe.in_gevecht = true; jebbe.basis_houding = M.GUARD
	for v in hier(): v.in_gevecht = true; v.basis_houding = M.GUARD; v.geduld = randf_range(.8, 1.8)
	beurt = vijanden[0]; beurt_t = 5; hud.hint_t = 0; stil_t = 0
	hud.zeg(wie(nacht.start[0]).naam, nacht.start[1], 2)

func dichtbij() -> Vijand:
	var b: Vijand = null; var m := 2.0
	for v in vijanden:
		if not v.hier or v.lot != "" or v.weg or not (v.uitgeschakeld or v.state == Fighter.S.SMEEKT): continue
		var L: float = Vector2(jebbe.position.x - v.position.x, jebbe.position.z - v.position.z).length()
		if L < m: m = L; b = v
	return b

func _na(_dt: float) -> void:
	if arm.bezig(): return
	hud.keuze.text = ""
	if jebbe.state == Fighter.S.DOET: return
	if slaat:
		if jebbe.state != Fighter.S.KNIEL and not (jebbe.state == Fighter.S.AANVAL): slaat = null; return
		jebbe.target_punt = slaat.hoofd() if jebbe.clip_name == "grond" and not jebbe.clip.is_empty() else Vector3.ZERO
		if jebbe.state == Fighter.S.AANVAL and jebbe.clip_t >= jebbe.clip.duur - .03: jebbe.clip = {}; jebbe.zet(Fighter.S.KNIEL)
		if jebbe.state == Fighter.S.KNIEL:
			if jebbe.wil.licht and jebbe.st > .15 and not slaat.dood: jebbe.zet(Fighter.S.AANVAL); jebbe.speel("grond", 1.0 if slaat.klappen_na < 2 else .8); sfx.speel("pers%d" % (randi() % 3), jebbe.jp[4], -6, .8)
			elif jebbe.wil.move.length() > .3 and jebbe.st > .4:
				jebbe.zet(Fighter.S.VRIJ); jebbe.basis_houding = M.RELAX
				if not slaat.dood: slaat.lot = "geslagen"
				slaat = null
		if slaat and not slaat.dood: hud.keuze.text = "klik: slaan          loop weg: stoppen"
		return
	if jebbe.state == Fighter.S.VRIJ and jebbe.wil.blok == false: jebbe.basis_houding = M.RELAX
	if Thuis.D.nacht == 1 and not gehad.has("gsm") and dichtbij() == wie("kevin") and wie("kevin").uitgeschakeld:
		gehad.gsm = 1; hud.zeg("", "Je telefoon steekt uit zijn jaszak. Het filmpje staat op 391.", 5)
	var v := dichtbij()
	if v and v.st > 1.2:
		if v.uitgeschakeld:
			var a := ("1  112 bellen en je jas op de wond drukken " if v.get_meta("mesbloed", 0.0) >= 1.0 else "1  overeind helpen ") + "      2  portemonnee pakken       loop weg: laat hem liggen"; var b := "3  blijf slaan       4  plassen       5  kotsen       6  poepen" + ("       7  sorry laten zeggen" if drollen.any(func(d): return d[1] == v) and not v.dood else ""); var c := []
			for q in [["armbreuk", "8  arm breken"], ["vingers", "9  vingers breken"], ["keel", "0  keel dichtdrukken"]]: if daad[q[0]].kan(v): c.append(q[1])
			hud.keuze.text = "%s\n\n%s\n%s\n%s" % [v.naam + ("  bloedt leeg" if mes.bloedt(v) else ""), a, b, "       ".join(c)]
		else: hud.keuze.text = "%s\n\n1  laten gaan       2  portemonnee pakken       of sla hem" % v.naam
	elif ft > 4 and not gehad.has("naar"): gehad.naar = 1; hud.tip("Het is stil. Loop naar hem toe, of loop naar huis.", 7)
	if jebbe.position.z > 14.2: _epiloog()

func doe(wat: String) -> void:
	## geweld is altijd een keuze: niets hiervan levert iets op, en stoppen kan tot het laatst
	var v := dichtbij()
	if fase == F.NA and not slaat and not arm.bezig() and jebbe.kan_iets() and v and v.st >= 1.2 and daad[wat].kan(v): arm = daad[wat]; mes.val(jebbe); arm.begin(v)
func kies(n: int) -> void:
	var v := dichtbij()
	if fase != F.NA or slaat or v == null or v.st < 1.2 or not jebbe.kan_iets(): return
	if jebbe.mes: mes.val(jebbe)
	if v.uitgeschakeld and n == 1 and v.get_meta("mesbloed", 0.0) >= 1.0:
		v.lot = "hulp"; kop.plus(-.10); mes.help(v); jebbe._start("oprapen"); jebbe.draai(v.position - jebbe.position, 1); hud.zeg("", "\"112, wie wilt u spreken?\"\nJe noemt de straat. Je drukt je jas op zijn buik.\nNiets terugduwen. Alleen drukken. Je blijft tot je de sirene hoort.", 7); return
	if v.uitgeschakeld:
		match n:
			1:
				v.lot = "hulp"; kop.plus(-.15); jebbe._start("oprapen"); jebbe.draai(v.position - jebbe.position, 1); v.uitgeschakeld = false; v.hp = 12; v.in_gevecht = false; v.sta_op(); v.basis_houding = M.RELAX
				hud.zeg(v.naam, Nachten.zin(v.def, "hulp"), 4); get_tree().create_timer(3.4).timeout.connect(func(): if is_instance_valid(v): v.weg = true)
			2:
				v.lot = "geld"; jebbe._start("oprapen"); jebbe.draai(v.position - jebbe.position, 1); stats.geld += v.geld
				hud.zeg("", Nachten.zin(v.def, "buit") % v.geld, 5)
			3:
				slaat = v; var k: Vector3 = v.P[2]; var a := (v.P[1] - v.P[0]); a.y = 0
				var zij := Vector3(-a.z, 0, a.x).normalized()
				if zij.dot(jebbe.position - k) < 0: zij = -zij
				var plek: Vector3 = wereld.duw_uit(Vector3(k.x, 0, k.z) + zij * .58, .3)
				var kd: Vector3 = k - plek; jebbe.tegen = v; v.tegen = jebbe; jebbe.verplaats(plek, atan2(-kd.x, -kd.z)); jebbe.zet(Fighter.S.KNIEL); jebbe.basis_houding = M.KNEEL; jebbe.clip = {}
				hud.zeg(v.naam, "Nee... nee, wacht, wacht-", 3)
	elif n == 1: v.lot = "gegaan"; v.zet(Fighter.S.VRIJ); v.basis_houding = M.RELAX; v.weg = true; hud.zeg(v.naam, "Dankje. Dankje. Ik zeg niks, echt niet.", 3)
	elif n == 2: v.lot = "geld"; stats.geld += v.geld; v.zet(Fighter.S.VRIJ); v.basis_houding = M.RELAX; v.weg = true; hud.zeg("", "Hij geeft alles. Ook zijn schoenen, als je het vraagt.", 4)

var bplas := {}
func _bloedplas(dt: float) -> void:
	for v in iedereen:
		if not v.ligt() or v.bloedverlies < .03 or v.rag_t < 1.4 or not wereld.bloed_aan: bplas.erase(v); continue
		if not bplas.has(v): bplas[v] = wereld.plasje(v.P[2], Color(.32, .02, .02, .95))
		var q: MeshInstance3D = bplas[v]; var doel := clampf(.10 + v.bloedverlies * 1.1 + (.08 if v.dood else 0.0), .08, .34); var s := move_toward(q.scale.x, doel, dt * .035); q.scale = Vector3(s, 1, s * .85)

# ------------------------------------------------------------------ rontgen
var xr_t := -1.0; var xr_v: Fighter; var xr_d: Fighter; var xr_wat := ""; var xr_kant := 1.0; var xr_cd := 0.0; var xr_r := Vector3.RIGHT; var xr_mist := []
const XR_DUUR := 1.75; const XR_KRAK := .42
func _probeer_rontgen(v: Fighter, dader: Fighter, n: String, zeker: bool) -> void:
	if klok < xr_cd or xr_t >= 0 or not wereld.bloed_aan or not (zeker or randf() < .7): return
	var kant := -1.0 if n in ["cross", "zwaai", "plank"] else 1.0      # welke kant van ZIJN gezicht geraakt is
	# kansen volgen de verhoudingen bij mishandeling: kaak het vaakst, dan oogkas/jukbeen, dan neus
	var pot: Array = {"opstoot": ["kaak", "kaak", "neus"], "knie": ["ribL", "ribR"], "jab": ["neus"]}.get(n, ["kaak", "kaak", "kaak", "kaak", "jukL" if kant < 0 else "jukR", "jukL" if kant < 0 else "jukR", "jukL" if kant < 0 else "jukR", "neus", "neus"])
	pot = pot.filter(func(w): return not v.gebroken.has(w))
	if n == "grond" and pot.is_empty(): pot = ["kaak", "jukL", "jukR", "neus"].filter(func(w): return not v.gebroken.has(w))
	if pot.is_empty(): return
	xr_wat = pot[randi() % pot.size()]; xr_v = v; xr_d = dader; xr_kant = -kant; xr_t = 0.0
	var d := v.position - dader.position; d.y = 0; d = d.normalized() if d.length() > .05 else Vector3.FORWARD; var zij := Vector3(-d.z, 0, d.x)
	xr_r = (zij * (1.0 if kant < 0 else -1.0) * .95 - d * .42 + Vector3(0, .10, 0)).normalized()
	if v.ligt():      # op de grond: schuin van boven op zijn gezicht, nooit door zijn lijf heen
		var lijf: Vector3 = (v.P[1] - v.P[0]).normalized(); var gez: Vector3 = -(v.global_basis * v.B[4]).z
		xr_r = (gez * .9 + Vector3(0, .75, 0) + lijf.cross(Vector3.UP) * .35).slide(lijf).normalized() + lijf * .25
		xr_r.y = maxf(xr_r.y, .30); xr_r = xr_r.normalized()
	_xr_open({"kaak": 1.0, "jukL": 2.0, "jukR": 6.0, "neus": 3.0}.get(xr_wat, 4.0))
func _xr_open(groep: float) -> void:
	var v := xr_v; var dader := xr_d
	xr_mist = [wereld.env.volumetric_fog_enabled, wereld.env.fog_enabled, wereld.env.background_color, wereld.env.ssr_enabled]
	wereld.visible = false; wereld.env.volumetric_fog_enabled = false; wereld.env.fog_enabled = false; wereld.env.ssr_enabled = false; wereld.env.background_color = Color(.004, .010, .020)
	for f in iedereen: f.set_meta("zicht", f.visible); f.visible = f == v or (f == dader and (not v.ligt() or xr_wat in ["arm", "vinger"]))
	plank_n.visible = plank_n.visible and dader.plank > 0
	for t in tand_l: t[0].visible = false
	v.rontgen(true, groep); dader.rontgen(true); hud.balken.visible = false; hud.hint.visible = false; hud.keuze.visible = false; sfx.speel("hart", v.hoofd(), 6, .7)
func _rontgen(dt: float) -> float:
	## geeft terug hoe snel de lichamen bewegen: bevroren tot het kraakt, daarna heel traag
	if xr_t < 0: return 1.0
	var voor := xr_t; xr_t += dt; Engine.time_scale = 1.0
	if voor < XR_KRAK and xr_t >= XR_KRAK:
		if xr_wat in ["arm", "vinger"]: arm.krak()
		else: xr_v.breek(xr_wat, xr_kant); sfx.speel("krak", xr_v.hoofd(), 9, .92); sfx.speel("dreun2", xr_v.hoofd(), 3, .7)
		schud = .9; hud.medisch.text = arm.xr_naam() if xr_wat in ["arm", "vinger"] else xr_v.BREUKNAAM[xr_wat]
		var p: Vector3 = xr_v.hoofd() if not xr_wat.begins_with("rib") else xr_v.borst()
		if xr_wat in ["arm", "vinger"]: p = arm.xr_punt()
		splinters.global_position = p + xr_r * .05; splinters.visible = true; splinters.restart()
		if xr_wat == "kaak": _sla_tand(xr_v, 2 + randi() % 2, xr_v.position - xr_d.position)
		elif xr_wat.begins_with("rib"): xr_v.adem *= .4; xr_v.snelheid *= .85
	xr_v.bot_m.set_shader_parameter("gloed", smoothstep(XR_KRAK, XR_KRAK + .05, xr_t) * (1.0 - .45 * smoothstep(XR_KRAK + .3, XR_DUUR, xr_t)))
	if xr_t >= XR_DUUR:
		xr_t = -1.0; xr_cd = klok + 6.5; splinters.visible = false; splinters.emitting = false; wereld.visible = true; wereld.env.volumetric_fog_enabled = xr_mist[0]; wereld.env.fog_enabled = xr_mist[1]; wereld.env.background_color = xr_mist[2]; wereld.env.ssr_enabled = xr_mist[3]
		for f in iedereen: f.visible = f.get_meta("zicht")
		for t in tand_l: t[0].visible = true
		plank_n.visible = plank_vrij or jebbe.plank > 0 or plank_los; xr_v.rontgen(false); xr_d.rontgen(false); hud.medisch.text = ""; hud.balken.visible = true; hud.hint.visible = true; hud.keuze.visible = true; xr_v.stop = .02; xr_d.stop = .02
		return 1.0
	if xr_t < XR_KRAK: return 0.0
	# tijdens de breuk bevriest de hitstop, maar de botdelen schuiven door
	for f in [xr_v, xr_d]: f.stop = minf(f.stop, .0)
	return .10
func _rontgen_cam(dt: float) -> void:
	schud = maxf(0, schud - dt * 1.6); var c: Vector3 = xr_v.hoofd() + Vector3(0, -.03, 0)
	if xr_wat.begins_with("rib"): c = xr_v.borst() + Vector3(0, -.06, 0)
	if xr_wat in ["arm", "vinger"]: c = arm.xr_punt() + Vector3(0, .03 if xr_wat == "arm" else .012, 0)
	var in_ := 1.0 - exp(-xr_t * 5.0); var af := lerpf(1.25, .66, in_) + .05 * xr_t; var s := schud * schud; var t := xr_t * 60.0
	cam.position = c + xr_r * af + Vector3(sin(t * 1.3), sin(t * 1.7 + 1), 0) * .012 * s; cam.look_at(c + Vector3(sin(t) * .01, cos(t * 1.2) * .01, 0) * s); cam.fov = {"arm": 34, "vinger": 15}.get(xr_wat, 44)
	cam.position.y = maxf(cam.position.y, .12)

# ------------------------------------------------------------------ tanden
var tand_l: Array = []; var tand_m: ArrayMesh; var splinters: GPUParticles3D
func _sla_tand(v: Fighter, n: int, dir: Vector3) -> void:
	dir.y = 0
	for i in mini(n, v.tanden):
		v.tanden -= 1; var t := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = Vector3(.011, .020, .009); t.mesh = b
		var m := StandardMaterial3D.new(); m.albedo_color = Color(.88, .83, .70); m.roughness = .2; m.emission_enabled = true; m.emission = Color(.35, .32, .26); m.emission_energy_multiplier = .5; t.material_override = m; add_child(t); t.global_position = v.kin(); t.visible = xr_t < 0
		tand_l.append([t, dir.normalized() * randf_range(.8, 2.4) + Vector3(randf() - .5, randf_range(1.0, 2.4), randf() - .5), false, randf() * 6])
func _tanden(dt: float) -> void:
	for i in range(tand_l.size() - 1, -1, -1):
		var q: Array = tand_l[i]; var t: MeshInstance3D = q[0]
		if not q[2]:
			q[1].y -= 9.8 * dt; t.position += q[1] * dt; t.rotation += Vector3(9, 13, 5) * dt; var w: Vector3 = wereld.duw_uit(t.position, .03)
			if w != t.position: t.position = w; q[1] *= Vector3(-.3, 1, -.3)
			if t.position.y < .012:
				t.position.y = .012
				if q[1].y < -.8: sfx.speel("tik", t.position, -8, randf_range(.9, 1.3)); q[1] = Vector3(q[1].x * .5, -q[1].y * .35, q[1].z * .5)
				else: q[2] = true
		elif Vector2(t.position.x - jebbe.position.x, t.position.z - jebbe.position.z).length() < .75 and jebbe.state in [Fighter.S.VRIJ, Fighter.S.KNIEL] and fase in [F.GEVECHT, F.NA]:
			stats["tanden"] = stats.get("tanden", 0) + 1; sfx.speel("tik", t.position, 0, 1.5); hud.tip("Tand opgeraapt (%d)" % stats.tanden, 1.6); t.queue_free(); tand_l.remove_at(i)

# ------------------------------------------------------------------ luier
var luier_n: Node3D; var luier_v := Vector3.ZERO; var luier_doel: Vijand; var luier_t := -1.0; var luier_dik: GPUParticles3D
func gooi_luier() -> void:
	if jebbe.luiers <= 0: hud.tip("Geen luiers meer. Oma heeft er thuis nog wel.", 2); return
	if jebbe.kan_iets() and fase in [F.STEEG, F.GEVECHT] and jebbe.target and luier_t < 0: jebbe.wil.gooi = true
func _luier(dt: float) -> void:
	if jebbe.clip_name == "werp" and not jebbe.clip.is_empty() and jebbe.state == Fighter.S.AANVAL and not jebbe.clip_hit:
		luier_n.visible = true; luier_n.position = jebbe.jp[10] + jebbe.global_basis * jebbe.B[10] * Vector3(.06, -.07, 0); luier_n.rotation = Vector3(klok * 2, 0, .4)
	elif luier_t >= 0:
		luier_t += dt; luier_v.y -= 9.8 * dt; luier_n.position += luier_v * dt; luier_n.rotation += Vector3(11, 3, 6) * dt
		var v := luier_doel
		if is_instance_valid(v) and v.visible and not v.ligt() and luier_n.position.distance_to(v.hoofd()) < .30 and v.state != Fighter.S.ONTWIJK: _luier_raak(v)
		elif luier_n.position.y < .05 or absf(luier_n.position.x) > wereld.B: sfx.speel("splat", luier_n.position, -3, .9); _smeer(luier_n.position); luier_t = -1.0; luier_n.position.y = maxf(.05, luier_n.position.y)
	elif luier_n.visible and jebbe.clip_name != "werp" and luier_n.position.y > .3: luier_n.visible = false
func _luier_los() -> void:
	var v: Vijand = jebbe.target; jebbe.luiers -= 1; luier_doel = v; luier_t = 0.0; var d: Vector3 = v.hoofd() - luier_n.position; var t := clampf(d.length() / 9.5, .12, .7)
	luier_v = d / t + Vector3(0, 4.9 * t, 0) + v.last_v * .7; sfx.speel("zwiep2", luier_n.position, 0, .8); hud.zeg("Jebbe", ["Vangen!", "Bezorging!", "Van oma."][randi() % 3], 1.4)
	if fase == F.STEEG: begin_gevecht()
func _smeer(p: Vector3) -> void: luier_dik.global_position = p; luier_dik.restart(); plasje = null; _groei(p, Color(.09, .045, .015, .95), .22)
func _luier_raak(v: Vijand) -> void:
	luier_t = -1.0; luier_n.visible = false; v.luier_raak(); sfx.speel("splat", v.hoofd(), 7); schud = .35; fov_stoot = 5; _smeer(v.hoofd()); stats["luier"] = stats.get("luier", 0) + 1
	hud.zeg(v.naam, Nachten.zin(v.def, "luier"), 2.6); ziek.append([v, 0])
	for q in hier(): if q != v and actief(q) and q.position.distance_to(v.position) < 3 and randf() < .5: q.denk_t = 2.0; q.plan = "cirkel"
var ziek: Array = []
func _ziek(dt: float) -> void:
	## wie een luier in zijn gezicht kreeg: twee golven, dan omvallen
	for q in ziek.duplicate():
		var v: Vijand = q[0]; var k := "ziek_" + v.naam
		if v.clip_name != "kotsziek" or v.state != Fighter.S.DOET: ziek.erase(q); continue
		if not bron.has(k): bron[k] = wereld.smurrie_bron(Color(.42, .36, .16), .013, 170, 9.0)
		for i in 2:
			var s: float = [.92, 2.10][i]; var mond: Vector3 = v.jp[4] + v.global_basis * v.B[4] * Vector3(0, .045, -.11)
			if v.clip_t > s - .28 and q[1] == i: q[1] += 1; sfx.speel("kots", mond, 5, .95 - i * .1); plasje = null
			if v.clip_t > s and v.clip_t < s + .6: _straal(bron[k], mond, v.to_w(Vector3(0, .02, -.75)), .32); _groei(v.to_w(Vector3(0, 0, -.75)), Color(.24, .21, .10, .92), .55 * dt)

# ------------------------------------------------------------------ vernedering
var doel_v: Vijand; var doet := ""; var bron := {}; var plasje: MeshInstance3D; var gedaan := {}; var drollen: Array = []; var kots_n := 0
func verneder(wat: String) -> void:
	var v := dichtbij()
	if fase != F.NA or slaat or v == null or not v.uitgeschakeld or not v.ligt() or v.st < 1.2 or not jebbe.kan_iets(): return
	if gedaan.has(v.naam + wat): hud.zeg("", "Er zit niets meer in.", 2); return
	gedaan[v.naam + wat] = 1; doel_v = v; doet = wat; kots_n = 0
	# naast zijn borst gaan staan; bij poepen met de rug naar hem toe
	var k: Vector3 = v.P[1]; var a := v.P[1] - v.P[0]; a.y = 0
	var zij := Vector3(-a.z, 0, a.x).normalized()
	if zij.dot(jebbe.position - k) < 0: zij = -zij
	var af: float = {"plas": .72, "kots": .62, "poep": .30}[wat]
	var plek: Vector3 = wereld.duw_uit(Vector3(k.x, 0, k.z) + zij * af, .3)
	var kijk := (k - plek) * (-1.0 if wat == "poep" else 1.0); jebbe.tegen = v; v.tegen = jebbe; jebbe.verplaats(plek, atan2(-kijk.x, -kijk.z)); jebbe.clip = {}; jebbe.zet(Fighter.S.DOET); jebbe.speel(wat); jebbe.last_dt = .016
	if wat == "plas": sfx.speel("plas", k, -2)
	match wat:      # alles eruit: even is er ruimte in zijn lijf en zijn hoofd
		"plas": kop.blaas = 0.0; kop.plus(-.08)
		"poep": kop.buik = 0.0; kop.plus(-.08)
		"kots": kop.plus(-.04)
	stats["verneder"] = stats.get("verneder", 0) + 1; plasje = null
	var ik := {"plas": "Ik ga je in je bek pissen. En je bed straks ook!", "kots": "Ik ga even heel je bek volkotsen. Smakelijk eten!", "poep": "Moet ik je even compleet onderschijten? Vind je lekker, hè!"}
	hud.zeg("Jebbe", ik[wat], 2.6); straks_zeg = [[2.7, v.naam, Nachten.zin(v.def, wat), 2.4]]

var straks_zeg: Array = []; var eet_drol: Node3D = null
func sorry() -> void:
	## hij moet het opeten. Als excuus.
	var v := dichtbij()
	if fase != F.NA or slaat or v == null or not v.uitgeschakeld or not v.ligt() or v.dood or not jebbe.kan_iets() or gedaan.has(v.naam + "sorry"): return
	var mijn := drollen.filter(func(d): return d[1] == v)
	if mijn.is_empty(): return
	gedaan[v.naam + "sorry"] = 1; v.set_meta("sorry", true); eet_drol = mijn[0][0]; drollen.erase(mijn[0]); doel_v = v; doet = "sorry"; kots_n = 0; plasje = null
	stats["verneder"] = stats.get("verneder", 0) + 1
	var k := Vector3(v.P[0].x, 0, v.P[0].z); var r := jebbe.position - k; r.y = 0; var midden := Vector3(-signf(k.x) if absf(k.x) > wereld.B - 2.0 else 0.0, 0, 0); r = (r.normalized() + midden).normalized()
	k = wereld.duw_uit(k, .42); var np: Vector3 = wereld.duw_uit(k + r * .95, .3); var kd: Vector3 = k - np; jebbe.tegen = v; v.tegen = jebbe; jebbe.verplaats(np, atan2(-kd.x, -kd.z)); v.op_knieen(jebbe.position, k)
	jebbe.clip = {}; jebbe.zet(Fighter.S.DOET); jebbe.speel("geeft"); jebbe.last_dt = .016
	hud.zeg("Jebbe", "Zeg maar sorry. Met volle mond.", 1.9)
	straks_zeg = [[2.0, v.naam, "Sorry... sorry, Jebbe. Ik doe het. Ik doe het al.", 2.2], [4.4, "Jebbe", "Eet.", 1.2], [6.6, v.naam, "...sorry... sorry...", 2.0]]

func _vies(dt: float) -> void:
	if jebbe.state == Fighter.S.DOET:
		for q in straks_zeg.duplicate():
			if jebbe.st >= q[0]: hud.zeg(q[1], q[2], q[3]); straks_zeg.erase(q)
	for d in drollen: d[0].position = d[1].P[1] + Vector3(0, .10, 0)
	for n in bron: bron[n].emitting = false
	_ziek(dt)
	if jebbe.state != Fighter.S.DOET or doel_v == null: return
	var t: float = jebbe.clip_t; var b := jebbe.global_basis; var borst_: Vector3 = (doel_v.P[1] if doel_v.ligt() else doel_v.jp[2]) + Vector3(0, .06, 0); var gez: Vector3 = doel_v.hoofd()
	match doet:
		"plas":
			if not bron.has("plas"): bron.plas = wereld.smurrie_bron(Color(.85, .74, .30, .55), .007, 150, .8)
			if t > .75 and t < 4.6:
				var kr := clampf((4.7 - t) / 1.0, .25, 1.0)
				_straal(bron.plas, jebbe.jp[0] + b * Vector3(0, -.05, -.19), gez.lerp(borst_, .5 + .5 * sin(t * 1.1)) + Vector3(sin(t * 2.3) * .04, 0, 0) * kr, .42)
				_groei(borst_, Color(.16, .14, .05, .5), .16 * dt)
		"kots":
			if not bron.has("kots"): bron.kots = wereld.smurrie_bron(Color(.42, .36, .16), .013, 170, 9.0)
			for i in 2:
				var s: float = [.90, 2.10][i]
				if t > s and t < s + .55:
					_straal(bron.kots, jebbe.jp[4] + b * jebbe.B[4] * Vector3(0, .045, -.11), gez, .30); _groei(borst_, Color(.24, .21, .10, .92), .45 * dt)
				if t > s - .30 and kots_n == i: kots_n += 1; sfx.speel("kots", jebbe.jp[4], 2, 1.0 - i * .08); jebbe.sv[4] += Vector3(140, 0, 0); schud = .12
		"sorry":
			var v := doel_v; var hand: Vector3 = v.jp[10] + v.global_basis * v.B[10] * Vector3(.045, -.045, -.02); var mond: Vector3 = v.jp[4] + v.global_basis * v.B[4] * Vector3(0, .045, -.11)
			if is_instance_valid(eet_drol):
				var voor := v.to_w(Vector3(.10, .0, -.52))
				if t < 1.95: eet_drol.position = eet_drol.position.lerp(voor, 1 - exp(-dt * 6))
				elif t < 4.5: eet_drol.position = hand; eet_drol.scale = Vector3.ONE * .85
				elif t < 5.1: eet_drol.position = hand; eet_drol.scale = Vector3.ONE * lerpf(.85, .35, clampf((t - 4.5) / .5, 0, 1))
				else: eet_drol.queue_free(); eet_drol = null
			if t > 4.4 and kots_n == 0: kots_n = 1; sfx.speel("pers0", mond, -4, .7); v.verwond(Vector3(0, 1.572, -.10), .001, 0, 0, 0); schud = .1
			if t > 5.75 and kots_n == 1: kots_n = 2; sfx.speel("kots", mond, 3, .92)
			if not bron.has("kots"): bron.kots = wereld.smurrie_bron(Color(.42, .36, .16), .013, 170, 9.0)
			if t > 6.05 and t < 6.7: _straal(bron.kots, mond, v.to_w(Vector3(0, .02, -.62)), .24); _groei(v.to_w(Vector3(0, 0, -.62)), Color(.20, .16, .08, .92), .5 * dt)
			if t > 7.7 and not v.ligt(): v.val(Basis(Vector3.UP, v.yaw) * Vector3(1.0, .2, 0), Vector3.ZERO); v.uitgeschakeld = true
		"poep":
			if t > 1.4 and kots_n == 0: kots_n = 1; sfx.speel("poep", jebbe.jp[0], 0)
			if t > 2.3 and kots_n == 1: kots_n = 2; sfx.speel("plof", borst_, -2); drollen.append([wereld.drol(borst_), doel_v]); doel_v.rag_impuls(Vector3(0, .8, 0))
	if t > 4.0 and stats.verneder == 1 and not gehad.has("raam"): gehad.raam = 1; hud.zeg("", "Boven gaat een raam open. Iemand houdt een telefoon omhoog.", 4)

func _straal(g: GPUParticles3D, van: Vector3, naar: Vector3, duur: float) -> void:
	## werpboog: precies de snelheid waarmee een druppel na `duur` seconden op het doel landt
	var sn := (naar - van) / duur + Vector3(0, 4.9 * duur, 0); var m: ParticleProcessMaterial = g.process_material
	g.global_position = van; g.lifetime = duur; m.direction = sn.normalized(); m.initial_velocity_min = sn.length() * .98; m.initial_velocity_max = sn.length() * 1.02; g.emitting = true
func _groei(p: Vector3, k: Color, d: float) -> void:
	if plasje == null: plasje = wereld.plasje(p, k)
	var s := minf(plasje.scale.x + d, .95); plasje.scale = Vector3(s, 1, s * .8)

func contact_speciaal(f: Fighter, n: String) -> void:
	if n == "werp": _luier_los(); return
	if n == "schop": mes.schop(f); return
	if n == "oprapen":
		if fase != F.NA and f.plank == 0 and mes.afstand(f) < f.position.distance_to(Vector3(plank_n.position.x, 0, plank_n.position.z)) and mes.pak(f): return
		if plank_vrij and f.position.distance_to(Vector3(plank_n.position.x, 0, plank_n.position.z)) < 1.4 and fase != F.NA: plank_vrij = false; f.plank = 4; sfx.speel("hout", f.jp[10], -14, .8)
		return
	if not slaat: return
	var v := slaat; v.klappen_na += 1; stats.uitgedeeld += 1
	v.rag_impuls(Vector3(randf_range(-1, 1), -2.2, 0) + Basis(Vector3.UP, f.yaw) * Vector3(-1.6, 0, -.6))
	f.stop = .16; schud = .55; fov_stoot = 5; hud.klap = .5; f.stoot(Vector3.UP, .25, false)
	sfx.speel("dreun%d" % (randi() % 3), v.hoofd(), 2 - v.klappen_na, .95 - v.klappen_na * .05); sfx.speel("val", v.hoofd(), -6, .8)
	if v.klappen_na in [1, 3]: xr_cd = 0.0; _probeer_rontgen(v, f, "grond", true)
	_sla_tand(v, 1 + randi() % 2, Vector3(randf() - .5, .8, randf() - .5))
	for q in 2: v.gezicht(-1.0 if randf() < .5 else 1.0, 1.7, "alles")
	f.verwond(f.J[10] + Vector3(.066, -.052, 0), .034, .1, .15, .5); f.verwond(Vector3(randf_range(.05, .3), randf_range(1.2, 1.4), -.10), .02, 0, 0, .8); f.verwond(Vector3(randf_range(-.05, .05), randf_range(1.57, 1.69), -.09), .008, 0, 0, .9)
	wereld.bloed(v.hoofd(), Vector3(randf() - .5, .9, randf() - .5), 1.6); wereld.bloed(v.hoofd(), Vector3(randf() - .5, .3, randf() - .5), 1.0)
	kleurloos = minf(1, kleurloos + .25)
	match v.klappen_na:
		1: hud.zeg(v.naam, Nachten.zin(v.def, "na1"), 2.4)
		2: hud.zeg(v.naam, "...", 1.6)
		3: hud.zeg("", "Hij zegt niets meer. Je arm gaat vanzelf omhoog.", 2.6)
		4:
			hud.onder_t = 0; sterft(v)
func sterft(v: Fighter) -> void:
	v.dood = true; v.lot = "dood"; stil_t = 6; sfx.piep(.10); gsm.position = v.borst() + Vector3(.25, .1, .1)
	get_tree().create_timer(4.0).timeout.connect(func(): if is_instance_valid(self): gsm_t = 0.0; hud.zeg("", "Zijn telefoon trilt.\n" + Nachten.zin(v.def, "bel"), 6))

func _weggelopen() -> void:
	fase = F.EINDE; ft = 0; gehad.weg = 1; Thuis.D.weg += 1; Thuis.D.hp = minf(Thuis.hp_max(), jebbe.hp + 40); _nacht_om(0)
func _nacht_om(pot: int) -> void:
	var D: Dictionary = Thuis.D; var weg_: bool = gehad.has("weg"); D.gisteren = {"nacht": int(D.nacht), "plek": nacht.plek, "weg": weg_, "klappen": stats.uitgedeeld, "tanden": stats.get("tanden", 0), "verneder": stats.get("verneder", 0), "gered": stats.get("gered", 0), "mesneer": stats.get("mesneer", 0), "messchop": stats.get("messchop", 0), "mensen": []}
	if not weg_:
		for v in vijanden:
			var st: Dictionary = {}
			for k in v.def.get("stijl", {}): var w = v.def.stijl[k]; st[k] = [w.x, w.y, w.z] if w is Vector3 else w
			var p: Vector3 = v.P[0] if v.ligt() else v.position
			D.gisteren.mensen.append({"naam": v.naam, "vol": v.def.vol, "lot": D.lots.get(v.id, v.lot), "open": v.has_meta("open"), "x": p.x, "z": p.z, "bloed": v.bloedverlies if v.ligt() else minf(.05, v.bloedverlies), "mesh": v.def.mesh, "stijl": st})
	D.geld += int(stats.geld) + pot + (45 if D.snackbar else 0); D.tanden += stats.get("tanden", 0); D.luiers = jebbe.luiers; D.verneder += stats.get("verneder", 0); D.klappen += stats.uitgedeeld; D.prikkel = clampf(kop.p * .55 + .10 + .03 * vijanden.filter(func(v): return v.dood).size() - (.12 if gehad.has("weg") else 0.0), .12, .62); D.nacht += 1; Thuis.verlies = 0; Thuis.bewaar()

func _epiloog() -> void:
	fase = F.EINDE; ft = 0; hud.keuze.text = ""; var D: Dictionary = Thuis.D
	for v in vijanden:
		mes.uitslag(v)
		D.lots[v.id] = "sorry" if v.has_meta("sorry") and v.lot != "dood" else v.lot
		if v.lot != "dood": D.lots[v.id] = "arm" if v.gebroken.has("arm") else ("vingers" if v.gebroken.has("vingers") else ("keel" if v.has_meta("keel") and v.get_meta("keel") > .3 and v.lot != "sorry" else D.lots[v.id]))
		if v.lot != "dood" and v.has_meta("open"): D.lots[v.id] = "buik"
		elif v.lot != "dood" and v.get_meta("mesbloed", 0.0) > 0: D.lots[v.id] = "mes"
		if v.dood: D.doden += 1
		if v.has_meta("sorry"): D.sorry += 1
		D.breuken += v.gebroken.size()
	D.hp = minf(Thuis.hp_max(), jebbe.hp + 30); _nacht_om(nacht.pot)

func _einde() -> void:
	if klaar or ft < 2.6: return
	klaar = true; hud.mid.add_theme_font_size_override("font_size", 24)
	if gehad.has("weg"):
		hud.mid.text = ["Je loopt weg. Achter je lachen ze nog even door.\n\nThuis vraagt je moeder hoe het was.\n\"Goed,\" zeg je.\n\nNiemand zal ooit weten dat dit het moeilijkste was\nwat je in jaren hebt gedaan.", "Je loopt weg. Alweer.\n\nHet voelt niet meer als verliezen.\nHet voelt als een jas die eindelijk past."][mini(Thuis.D.weg - 1, 1)] + "\n\n\nEnter: verder"; return
	var r := "%s: kosten en opbrengsten\n\nOpbrengst: %d euro%s%s\nTanden: %d     Klappen uitgedeeld: %d     Klappen gekregen: %d\n\n" % [nacht.titel, stats.geld, "  +  %d euro van de grond" % nacht.pot if nacht.pot > 0 else "", "  +  45 euro snackbar" if Thuis.D.snackbar else "", stats.get("tanden", 0), stats.uitgedeeld, stats.geincasseerd]
	if stats.get("ongeluk", 0) > 0: r += "Broeken: %d\n\n" % stats.ongeluk
	for v in vijanden:
		var bot_: Array = v.gebroken.keys().map(func(k): return {"kaak": "kaak", "jukL": "jukbeen", "jukR": "jukbeen", "neus": "neus", "ribL": "ribben", "ribR": "ribben", "arm": "onderarm, open breuk", "vingers": "vingers"}[k])
		var uniek := []
		for q in bot_: if not uniek.has(q): uniek.append(q)
		bot_ = uniek
		r += "%s.  %s%s\n" % [v.def.vol, Nachten.afloop(v.def, Thuis.D.lots[v.id]), "  (%s)" % ", ".join(bot_) if bot_.size() > 0 else ""]
	if stats.get("los", 0) > 0: r += "\nJe had door kunnen gaan. Je liet los.\n"
	if stats.get("verneder", 0) > 0 and Thuis.D.nacht <= 3: r += "\nIemand filmde vanuit het raam. 214.000 weergaven.\nDeze keer ben jij degene die lacht.\n"
	var doden := vijanden.filter(func(v): return v.dood).size()
	r += "\nJe slaapt beter dan in jaren.\nDat is het ergste." if doden > 0 else ("\nJe handen trillen nog. Je weet niet of het angst is.\nJe wilt het nog een keer voelen." if vijanden.any(func(v): return v.lot in ["geslagen", ""]) else "\nJe won. Het voelt niet zoals je dacht.")
	hud.mid.text = r + "\n\nEnter: naar huis"

# ------------------------------------------------------------------ hoe een klap voelt
func _geraakt(v: Fighter, dader: Fighter, i: Dictionary) -> void:
	if fase == F.STEEG and dader == jebbe: begin_gevecht()
	var k: float = i.kracht; var p: Vector3 = i.punt
	var mij: bool = v == jebbe; var ik: bool = dader == jebbe
	match i.soort:
		"parry":
			if dader.mes: mes.val(dader); hud.zeg("", "Zijn pols slaat dubbel. Het mes klettert op de grond." if mij else "Hij slaat je pols weg. Het mes is los.", 2.5)
			sfx.speel("blok", p, 5, 1.35); sfx.speel("metaal", p, -10, 1.7); schud = .35; fov_stoot = 5; slowmo = .22 if mij else 0.0
			if mij and not gehad.has("parry"): gehad.parry = 1; hud.tip("Gepareerd! Nu is hij open.", 3)
			return
		"blok" when i.get("mes", "") != "": mes.raak(v, dader, i); schud = maxf(schud, .2); return
		"blok": sfx.speel("blok", p, 1); schud = maxf(schud, .18 + k * .08); wereld.spetter(p, i.dir); return
	if ik: stats.uitgedeeld += 1
	if mij: stats.geincasseerd += 1; kop.plus(.018 + k * .014); kop.buik = minf(1.0, kop.buik + (.07 if i.get("doel", "") == "buik" else 0.0))
	elif ik: kop.plus(.006 * k)
	if i.get("mes", "") != "":
		mes.raak(v, dader, i)
		if mij: hud.klap = clampf(k * .6, .3, 1.0)
		if i.soort == "ko":
			slowmo = maxf(slowmo, .22)
			if not mij: _ko(v)
		elif not mij and v.hp < v.hp_max * .45 and v.state != Fighter.S.NEER: _twijfel(v)
		return
	if dader.mes == false and v.mes and k > 1.2: mes.val(v)
	_letsel(v, dader, i)
	wereld.spetter(p, i.dir)
	if k > 1.6: wereld.spetter(p + Vector3(0, .1, 0), i.dir)
	sfx.speel(("dreun%d" if k > 1.3 else "klap%d") % (randi() % 3), p, 2 + k * 2, 1.0)
	if i.get("doel", "") == "buik": sfx.speel("pers%d" % (randi() % 3), v.jp[4], 0, .8)
	elif randf() < .6: sfx.speel("pers%d" % (randi() % 3), v.jp[4], -5, .9 if mij else .8)
	schud = maxf(schud, (.22 + k * .24) * (1.35 if mij else 1.0)); fov_stoot = maxf(fov_stoot, k * 3.0)
	if mij:
		hud.klap = clampf(k * .5, .2, 1.0)
		if k > 1.5: sfx.piep(.16)
	elif k > 1.6: hud.klap = .22
	var wil_xr: bool = k > 1.55 or i.soort == "ko"
	if wil_xr and not mij and ik: _probeer_rontgen(v, dader, dader.clip_name, i.soort == "ko")
	if i.soort == "ko":
		slowmo = .22; schud = .8; fov_stoot = 9
		if not mij: _ko(v)
		else: sfx.piep(.25)
	elif not mij and v.hp < v.hp_max * .3 and v.state != Fighter.S.NEER: _twijfel(v)

func _letsel(v: Fighter, dader: Fighter, i: Dictionary) -> void:
	var k: float = i.kracht; var n: String = dader.clip_name; var plek: Vector3 = i.punt
	if i.get("doel", "") == "buik":
		if v.wond_n > 1 or randf() < .3: v.verwond(v.PLEK.lip, .02, .05, 0, .35); wereld.bloed(v.kin(), Vector3(i.dir.x, -.3, i.dir.z), .5)   # hoest bloed
		return
	var kant := -1.0 if n in ["cross", "zwaai", "plank"] else 1.0      # zijn rechtervuist raakt jouw linkerkant
	var soort: String = {"opstoot": "kin", "plank": "plank", "jab": "recht", "cross": "recht"}.get(n, "")
	var open: bool = v.gezicht(kant, k * (1.25 if n == "plank" else 1.0), soort)
	if k > 1.6: open = v.gezicht(kant, k * .8, soort) or open
	if open or v.bloedverlies > .02:
		wereld.bloed(plek, i.dir + Vector3(0, .25, 0), k)
		v.verwond(Vector3(randf_range(-.10, .10), randf_range(1.22, 1.38), -.115), randf_range(.012, .035), 0, 0, randf_range(.3, .8))    # op zijn eigen shirt
		dader.verwond(Vector3(randf_range(-.13, .13), randf_range(1.15, 1.40), -.115), randf_range(.007, .018), 0, 0, .7)                  # en op het jouwe
		if randf() < .4: dader.verwond(Vector3(randf_range(-.05, .05), randf_range(1.56, 1.69), -.09), .006, 0, 0, .8)
	if n != "plank" and k > .7:   # knokkels gaan ook stuk
		var h := 7 if n in ["jab", "hoek"] else 10; var r: Vector3 = dader.J[h] + Vector3((-1.0 if h == 7 else 1.0) * .066, -.052, randf_range(-.03, .03)); dader.verwond(r, .020, .05 * k, .0, .22 if open else .06)

func _ko(v: Fighter) -> void:
	var over := vijanden.filter(func(q): return actief(q) and q != v)
	if over.is_empty(): return
	var ander: Vijand = over[randi() % over.size()]; var z: String = Nachten.ALG.ko[randi() % 3]
	hud.zeg(ander.naam, z % v.naam if z.count("%s") == 1 else z % [v.naam, v.naam], 3)
	ander.agressie = clampf(ander.agressie * (.8 if ander.lef < .5 else 1.25), .2, .95); ander.denk_t = 1.6; ander.plan = "cirkel"
	if over.size() == 1 and golf + 1 >= nacht.golven.size() and ander.hp < ander.hp_max * (.9 - ander.lef): _smeek(ander)

func drup(v: Fighter) -> void:
	## een spoor van bloed achter wie zwaar gewond is
	if xr_t < 0 and not arm.bezig() and wereld.bloed_aan and fase in [F.GEVECHT, F.NA]: wereld.bloed(v.kin(), Vector3(randf() - .5, -.6, randf() - .5), .05)
func _twijfel(v: Vijand) -> void:
	if v.lot == "" and v.state != Fighter.S.SMEEKT and golf + 1 >= nacht.golven.size() and not vijanden.any(func(q): return q != v and actief(q)) and randf() > v.lef: _smeek(v)

func _smeek(v: Vijand) -> void:
	if v.ligt(): return
	v.los(); v.clip = {}; v.zet(Fighter.S.SMEEKT); v.in_gevecht = false
	hud.zeg(v.naam, Nachten.zin(v.def, "smeek"), 4)

func _muur(v: Fighter, kracht: float) -> void:
	sfx.speel("metaal" if absf(v.position.x) < 2.2 or v.position.z < -8 else "muur", v.borst(), 2, randf_range(.85, 1.1)); sfx.speel("dreun1", v.borst(), -2, .8)
	schud = maxf(schud, clampf(kracht * .11, .2, .8)); wereld.spetter(v.borst(), Vector3(1, 0, 0))
	if v.ligt() and v.hp > 0 and v.rag_t < 1.0:
		v.hp -= 10
		if v.hp <= 0:
			v.hp = 1.0 if v == jebbe else 0.0
			if v != jebbe: v.uitgeschakeld = true; slowmo = .2; _ko(v)

func lijf_valt(v: Fighter, p: Vector3, kracht: float) -> void:
	sfx.speel("val", p, clampf(kracht * 2 - 4, -8, 4)); schud = maxf(schud, clampf(kracht * .07, 0, .35)); wereld.spetter(p, Vector3(randf() - .5, 0, randf() - .5))
func stap(v: Fighter, p: Vector3, sp: float) -> void: sfx.speel("stap%d" % (randi() % 3), p, -15 + sp * 2.0 + (0 if v == jebbe else 1))
func gegrepen(a: Fighter, b: Fighter) -> void:
	if fase == F.STEEG: begin_gevecht()
	if a == jebbe: hud.tip("Links: knietje     Rechts + richting: gooien", 3)
	schud = .2; b.adem = maxf(0, b.adem - 10)
func gegooid(_a: Fighter, b: Fighter) -> void:
	schud = .35
	if b.uitgeschakeld and b != jebbe: _ko(b)

# ------------------------------------------------------------------ plank
func plank_sloeg(f: Fighter, stuk: bool) -> void:
	sfx.speel("hout", f.jp[10], 3)
	if stuk: sfx.speel("breek", f.jp[10], 4); plank_n.visible = false; f.plank = 0; hud.tip("De plank is gebroken.", 2)
func plank_valt(f: Fighter) -> void: f.plank = 0; plank_vrij = plank_n.visible; plank_los = true; plank_v = Vector3(randf() - .5, 1.5, randf() - .5)
func _plank(dt: float) -> void:
	var dr: Fighter = null
	for q in iedereen: if q.plank > 0: dr = q
	if dr:
		var h: Transform3D = dr.skel.global_transform; var b := h.basis * dr.B[10]
		var as_ := (b * Vector3(.42, -.42, -.8)).normalized(); var z := as_.cross(b.x).normalized()
		plank_n.global_transform = Transform3D(Basis(as_.cross(z).normalized() * -1.0, as_, z), dr.jp[10] + b * Vector3(.045, -.045, 0) + as_ * .36)
	elif plank_los:
		plank_v.y -= 9.8 * dt; plank_n.position += plank_v * dt
		plank_n.quaternion = plank_n.quaternion.slerp(Quaternion.from_euler(Vector3(PI / 2, plank_n.rotation.y, 0)), minf(1, dt * 6)).normalized()
		plank_n.position = wereld.duw_uit(plank_n.position, .1)
		if plank_n.position.y < .03: plank_n.position.y = .03; plank_los = false; plank_n.rotation = Vector3(PI / 2, plank_n.rotation.y, 0); sfx.speel("hout", plank_n.position, -8)
	if plank_vrij and fase == F.STEEG and jebbe.position.distance_to(plank_n.position) < 1.2 and not gehad.has("pl"): gehad.pl = 1; hud.tip("E: plank oprapen", 4)

# ------------------------------------------------------------------ camera, geluid, beeld
func _camera(dt: float) -> void:
	schud = maxf(0, schud - dt * 1.9); fov_stoot = lerpf(fov_stoot, 0, 1 - exp(-dt * 7))
	if xr_t >= 0 and xr_v: _rontgen_cam(dt); return
	if arm.bezig(): arm.camera(dt); return
	if fase <= F.INTRO or fase == F.PROLOOG:
		var a := klok * .05; cam.position = Vector3(-1.5 + sin(a) * .3, 1.15, 3.3); cam.look_at(Vector3(.15, 1.25, -3)); cpos = Vector3(0, 1.4, 9.5); return
	var bok: Vector3 = jebbe.jp[2] if jebbe.ligt() else jebbe.position + Vector3(0, 1.42, 0)
	var vecht: bool = fase == F.GEVECHT and jebbe.target != null
	var wens := 2.35 if not vecht else 2.15
	if jebbe.state in [Fighter.S.GRIJPT, Fighter.S.VAST]: wens = 1.7
	if slaat: wens = 1.75; bok = jebbe.position + Vector3(0, .95, 0)
	if jebbe.state == Fighter.S.DOET: wens = 2.5
	if jebbe.ligt(): wens = 2.2; bok.y = maxf(bok.y, .55)
	if vecht and jebbe.target:   # iets naar het gevecht toe schuiven zodat beide lichamen in beeld staan
		var m: Vector3 = jebbe.target.position - jebbe.position; bok += m.limit_length(1.4) * .26
	zijw = lerpf(zijw, .28 if vecht and not jebbe.ligt() else 0.0, 1 - exp(-dt * 3))
	cpos = cpos.lerp(bok, 1 - exp(-dt * 11)); var b := Basis(Vector3.UP, cy) * Basis(Vector3.RIGHT, cp)
	var schouder := cpos + Basis(Vector3.UP, cy) * Vector3(.50 + zijw, .16 + zijw * .25, 0)
	schouder.x = clampf(schouder.x, -wereld.B + .25, wereld.B - .25)
	var doel := schouder + b.z * wens; doel.y = maxf(doel.y, .22)
	var f: float = wereld.straal(schouder, doel); cafst = lerpf(cafst, f, 1 - exp(-dt * (30.0 if f < cafst else 5.0)))
	cam.position = schouder.lerp(doel, minf(cafst, f + .02))
	var onder_: Vijand = slaat if slaat else (doel_v if jebbe.state == Fighter.S.DOET else null)
	film = move_toward(film, 1.0 if onder_ else 0.0, dt * 1.6)
	if onder_: _zoek_hoek(onder_)
	if film > 0:
		var w := film * film * (3 - 2 * film); film_kijk = film_kijk.lerp(film_doel, 1 - exp(-dt * 4)); film_p = film_p.lerp(film_pos, 1 - exp(-dt * 2))
		var q := Basis.looking_at(film_kijk - film_p).get_rotation_quaternion()
		cam.position = cam.position.lerp(film_p, w); b = Basis(b.get_rotation_quaternion().slerp(q, w)).orthonormalized()
	vul.position = (cam.position + Vector3(0, .9, 0) + b.x * .8 - b.z * .6).lerp(film_kijk.lerp(cam.position, .45) + Vector3(0, .75, 0), film); vul.light_energy = lerpf(2.2, 2.1, film)
	var s := schud * schud; var t := klok * 34.0 + Time.get_ticks_msec() * .02
	cam.basis = b * Basis.from_euler(Vector3(sin(t * 1.1) * .035, sin(t * .9 + 2) * .035, sin(t * 1.3 + 4) * .06) * s) * Basis.from_euler(Vector3(sin(klok * .9) * .004, sin(klok * .63) * .005, 0))
	cam.position += b * Vector3(sin(t * 1.2 + 1), sin(t * 1.4 + 3), 0) * .05 * s
	cam.fov = 60 - fov_stoot - (5 if slaat else 0)

var zijw := 0.0
var film := 0.0; var film_pos := Vector3.ZERO; var film_p := Vector3.ZERO; var film_doel := Vector3.ZERO; var film_kijk := Vector3.ZERO; var film_wie: Vijand = null; var film_sl := ""
func _zoek_hoek(v: Vijand) -> void:
	## zoekt een vrije plek schuin opzij waar je allebei ziet
	film_doel = (jebbe.position + (v.P[1] if v.ligt() else v.jp[2])) * .5; film_doel.y = .48 if slaat else (.86 if doet == "plas" else (.68 if doet == "kots" else (.80 if doet == "sorry" else .5)))
	var sleutel := v.naam + (doet if not slaat else "slaat")
	if film_sl == sleutel and film > .02: return
	film_sl = sleutel; film_wie = v; var as_: Vector3 = (v.P[1] if v.ligt() else v.jp[2]) - jebbe.position; as_.y = 0; as_ = as_.normalized(); var best := -9.0
	for i in 24:
		var r := Basis(Vector3.UP, TAU * i / 24.0) * Vector3.BACK
		for af in ([1.75, 1.4] if slaat else ([2.0, 1.7] if doet == "sorry" else [2.2, 1.8])):
			var p: Vector3 = film_doel + r * af; p.y = .85 if slaat else 1.05
			if absf(p.x) > wereld.B - .35: continue
			var vrij: float = minf(wereld.straal(film_doel + Vector3(0, .15, 0), p), wereld.straal(jebbe.position + Vector3(0, .9, 0), p))
			if wereld.duw_uit(p, .2).distance_to(p) > .01: vrij = 0
			var sc: float = vrij * 3.0 - absf(r.dot(as_)) * 2.4 + af * .2 + r.dot((cam.position - film_doel).normalized()) * .3 + r.dot((-(v.global_basis * v.B[4]).z * Vector3(1, 0, 1)).normalized()) * .9
			for a in hier():
				if a != v and a.visible and Geometry3D.get_closest_point_to_segment(a.position + Vector3(0, 1, 0), film_doel, p).distance_to(a.position + Vector3(0, 1, 0)) < .6: sc -= 1.5
			if sc > best: best = sc; film_pos = p
	film_p = film_pos; film_kijk = film_doel
func _geluid(dt: float) -> void:
	if fase in [F.DAG, F.KRANT]:
		sfx.zet("dag", (.55 if wereld.buiten else .15) * (1.0 if fase == F.DAG else .3), dt); sfx.zet("stad", .15, dt); sfx.zet("regen", 0, dt, 9); sfx.zet("gevecht", 0, dt, 9); return
	arm.geluid(dt); mes.geluid(dt)
	if arm.stilte > 0: stil_t = maxf(stil_t, .15); AudioServer.set_bus_volume_db(sfx.bus, -40.0)
	if wereld.donder > 0:
		wereld.donder -= dt
		if wereld.donder <= 0: sfx.speel("donder", cam.position + Vector3(0, 6, -6), 4, randf_range(.8, 1.1))
	var dood_stil := 1.0 if stil_t > 0 else 0.0
	var v := 1.0 if fase == F.GEVECHT and not jebbe.uitgeschakeld else 0.0
	sfx.zet("regen", (.42 if (fase > F.INTRO and fase != F.PROLOOG) else .22) * (1.0 if wereld.buiten else .05), dt); sfx.zet("stad", (.40 if fase != F.NA else .16) * (1 - dood_stil), dt)
	sfx.zet("gevecht", v * .5 * (1 - .5 * float(slowmo > 0)), dt, 1.6 if v < .5 else 3.0)
	sfx.zet("hart", clampf((.5 - jebbe.hp / jebbe.hp_max) * 1.8, 0, .9) if v > 0 else (.55 if slaat else 0.0), dt); sfx.zet("adem", clampf(jebbe.moe() * 1.0 + (.30 if fase == F.NA else 0.0), 0, .8) if (fase > F.INTRO and fase != F.PROLOOG) else 0.0, dt)

func _scherm(dt: float) -> void:
	hud.balken.modulate.a = move_toward(hud.balken.modulate.a, .9 if fase == F.GEVECHT else 0.0, dt * 2)
	var z := .55
	match fase:
		F.DAG: z = 0.0
		F.KRANT: z = .82
		F.INTRO, F.PROLOOG: z = 1.0
		F.THUIS: z = .93
		F.STEEG, F.GEVECHT: z = 0.0
		F.NA: z = 0.0
		F.EINDE: z = 1.0
		F.VERLOREN: z = .93
	hud.zwart.color.a = move_toward(hud.zwart.color.a, z, dt * (.7 if fase >= F.EINDE and fase != F.PROLOOG else .9))
	hud.tick(dt, jebbe.hp / jebbe.hp_max, jebbe.adem / 100.0, kleurloos if fase == F.NA else 0.0)
