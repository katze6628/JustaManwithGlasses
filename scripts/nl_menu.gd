extends CanvasLayer
## Het menu van de open wereld (Esc): verder, beeld, geluid, besturing. Wijzigingen in beeld gaan pas in na Toepassen; geluid hoor je meteen.
const I := preload("res://scripts/instellingen.gd")
var g; var vak: Control; var tabs: TabContainer; var W: Dictionary; var velden := {}; var open_ := false; var bezig := false; var proef: AudioStreamPlayer; var proef_t := 0.0; var was_muis := Input.MOUSE_MODE_CAPTURED; var zeker: ConfirmationDialog; var terug := {}; var terug_t := 0.0; var knopen := {}
const VOORBEELD := {"Master": "deur", "Muziek": "spanning", "Omgeving": "stap0", "Voertuigen": "toeter", "Stemmen": "pers0", "Interface": "tik"}
func start(m) -> void:
	g = m; layer = 40; process_mode = Node.PROCESS_MODE_ALWAYS; proef = AudioStreamPlayer.new(); add_child(proef); _bouw(); visible = false
func hd() -> bool: return g.get("o") != null
func open(tab := 0) -> void:
	if open_: tabs.current_tab = tab; return
	open_ = true; visible = true; W = I.D.duplicate(true); was_muis = Input.mouse_mode; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; tabs.current_tab = tab; _vul(); knopen.verder.grab_focus()
	if not g.net.aan(): get_tree().paused = true      # samen spelen kun je niet stilzetten
func dicht() -> void:
	if not open_: return
	open_ = false; visible = false; I.lees(); I.geluid(); get_tree().paused = false; if g.tour == "": Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
func _input(e: InputEvent) -> void:
	if not open_: return
	if e.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if terug_t > 0.0: _terugdraaien()
		else: dicht()
func _process(d: float) -> void:
	proef_t -= d
	if terug_t > 0.0:
		terug_t -= d; zeker.dialog_text = "Is het beeld goed?\nAnders gaat het over %d seconden vanzelf terug." % ceili(terug_t)
		if terug_t <= 0.0: _terugdraaien()
# ------------------------------------------------------------------ opbouw
func _bouw() -> void:
	var th := Theme.new(); th.default_font_size = 17; var don := ColorRect.new(); don.color = Color(.02, .025, .03, .72); don.set_anchors_preset(Control.PRESET_FULL_RECT); add_child(don); vak = PanelContainer.new(); vak.theme = th; var sb := StyleBoxFlat.new(); sb.bg_color = Color(.075, .085, .095, .97); sb.set_content_margin_all(22); sb.set_corner_radius_all(6); sb.border_color = Color(.78, .60, .28); sb.border_width_top = 3; vak.add_theme_stylebox_override("panel", sb); don.add_child(vak); vak.custom_minimum_size = Vector2(820, 600); vak.set_anchors_and_offsets_preset(Control.PRESET_CENTER); vak.grow_horizontal = Control.GROW_DIRECTION_BOTH; vak.grow_vertical = Control.GROW_DIRECTION_BOTH
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 14); vak.add_child(v); tabs = TabContainer.new(); tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL; v.add_child(tabs)
	var a := _blad("Spel"); knopen["verder"] = _knop(a, "Verder spelen", dicht); _kop(a, "Wereld"); _keus(a, "dagdeel", "Dagdeel", ["Middag", "Schemer", "Avond"]); _vink(a, "regen_aan", "Motregen"); _schuif(a, "muis", "Muisgevoeligheid", .2, 3.0, .05, func(x): return "%d%%" % roundi(x * 100)); _keus(a, "bak", "Versnellingsbak", ["Automaat", "Schakelen zonder koppeling", "Schakelen met koppeling"]); _kop(a, ""); _knop(a, "Samen spelen", func(): dicht(); g.net.open()); _knop(a, "Spel afsluiten", func(): get_tree().quit())
	var b := _blad("Beeld"); _kop(b, "Scherm"); _keus(b, "scherm", "Weergave", ["Venster", "Volledig scherm (randloos)", "Volledig scherm (exclusief)"]); _keus(b, "maat", "Venstergrootte", ["1280 x 720", "1600 x 900", "1920 x 1080", "2560 x 1440", "3840 x 2160"]); _keus(b, "vsync", "V-sync", ["Uit", "Aan", "Adaptief"]); _keus(b, "fps", "Hoogste beeldsnelheid", ["Onbeperkt", "30", "60", "120", "144", "165", "240"]); _schuif(b, "helder", "Helderheid", .7, 1.4, .01, func(x): return "%d%%" % roundi(x * 100))
	_kop(b, "Kwaliteit"); _keus(b, "kwal", "Stand", ["Laag", "Midden", "Hoog", "Ultra", "Aangepast"])
	if hd():
		_kop(b, "Geavanceerd"); _schuif(b, "schaal", "Renderschaal (onder 100% met FSR)", .5, 1.5, .01, func(x): return "%d%%" % roundi(x * 100)); _keus(b, "aa", "Randen gladmaken", ["Uit", "SMAA", "SMAA + MSAA 2x", "SMAA + MSAA 4x"]); _keus(b, "aniso", "Textuurscherpte schuin gezien", ["Uit", "2x", "4x", "8x", "16x"]); _keus(b, "schaduw", "Schaduwen", ["Laag", "Midden", "Hoog", "Ultra"]); _keus(b, "ao", "Schaduw in hoeken en kieren", ["Uit", "SSAO", "SSAO en kaatslicht (SSIL)"]); _keus(b, "spiegel", "Spiegelingen", ["Uit", "Schermspiegeling (SSR)", "SSR en omgeving"]); _vink(b, "sdfgi", "Rondkaatsend licht (SDFGI, zwaar)"); _vink(b, "mist3d", "Mist met diepte"); _schuif(b, "ver", "Zichtafstand van details", .6, 2.5, .1, func(x): return "x %.1f" % x); _schuif(b, "gras", "Gras tot", 15, 70, 1, func(x): return "%d m" % x); _schuif(b, "regen", "Regendruppels", 1000, 10000, 500, func(x): return "%d" % x); _knop(b, "Meten wat elk effect kost op deze videokaart (2 minuten)", func(): dicht(); g._meet())
	var rb := HBoxContainer.new(); rb.alignment = BoxContainer.ALIGNMENT_END; rb.add_theme_constant_override("separation", 10); b.get_parent().get_parent().add_child(rb); knopen["toepassen"] = _knop(rb, "Toepassen", _toepassen); _knop(rb, "Annuleren", func(): W = I.D.duplicate(true); _vul()); _knop(rb, "Standaard", _std_beeld)
	var c := _blad("Geluid")
	for q in I.BUSSEN: _volume(c, q[0], q[1])
	_kop(c, ""); _knop(c, "Standaard geluid", _std_geluid)
	var d := _blad("Besturing")
	for q in [["Lopen", "W A S D, muis    Shift rennen"], ["Instappen, deur, 112", "E of F"], ["Slaan, trappen", "linker- en rechtermuisknop (alleen bij iemand die ligt)"], ["Rijden", "W A S D    spatie handrem    H toeter    C camera    Z vertraagd"], ["Richtingaanwijzer", "-  links      +  rechts      nog een keer is uit"], ["Schakelen", "B  soort bak    Shift en Ctrl, of 1 t/m 5    N vrij    R achteruit"], ["Weer en tijd", "T  dagdeel      R  regen (te voet)"], ["Overig", "Esc menu    F2 samen spelen    F3 beelden per seconde    F11 volledig scherm"]]: var h := HBoxContainer.new(); d.add_child(h); _lab(h, q[0], 210).modulate = Color(1, .85, .55); var t := _lab(h, q[1], 0); t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	zeker = ConfirmationDialog.new(); zeker.title = "Beeld"; zeker.ok_button_text = "Houden"; zeker.cancel_button_text = "Terug"; add_child(zeker); zeker.confirmed.connect(func(): terug_t = 0.0; I.bewaar()); zeker.canceled.connect(_terugdraaien)
func _std_beeld() -> void:
	for k in ["scherm", "maat", "vsync", "fps", "kwal", "helder", "eigen"]: W[k] = {} if I.STANDAARD[k] is Dictionary else I.STANDAARD[k]
	_vul()
func _std_geluid() -> void:
	for q in I.BUSSEN: W.geluid[q[0]] = q[2]; W.stil[q[0]] = false
	_geluid_nu(""); _vul()
func _vol_nu(b: String, v: float, l: Label) -> void:
	l.text = "%d%%" % v
	if not bezig: W.geluid[b] = int(v); _geluid_nu(b)
func _stil_nu(b: String, s: bool) -> void:
	if not bezig: W.stil[b] = s; _geluid_nu(b)
func _blad(n: String) -> VBoxContainer:
	var o := VBoxContainer.new(); o.name = n; tabs.add_child(o); var s := ScrollContainer.new(); s.size_flags_vertical = Control.SIZE_EXPAND_FILL; s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; s.follow_focus = true; o.add_child(s); var v := VBoxContainer.new(); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; v.add_theme_constant_override("separation", 8); s.add_child(v); return v
func _lab(o: Node, t: String, b: float) -> Label: var l := Label.new(); l.text = t; l.custom_minimum_size.x = b; o.add_child(l); return l
func _kop(o: Node, t: String) -> void: var l := _lab(o, t, 0); l.modulate = Color(1, .80, .45); l.add_theme_font_size_override("font_size", 19)
func _knop(o: Node, t: String, f: Callable) -> Button: var k := Button.new(); k.text = t; k.pressed.connect(func(): _klik(); f.call()); o.add_child(k); return k
func _rij(o: Node, t: String) -> HBoxContainer: var h := HBoxContainer.new(); o.add_child(h); _lab(h, t, 330); return h
func _keus(o: Node, k: String, t: String, l: Array) -> void:
	var x := OptionButton.new()
	for q in l: x.add_item(q)
	x.size_flags_horizontal = Control.SIZE_EXPAND_FILL; _rij(o, t).add_child(x); velden[k] = x; x.item_selected.connect(func(_i): _klik(); _veranderd(k))
func _vink(o: Node, k: String, t: String) -> void: var x := CheckButton.new(); _rij(o, t).add_child(x); velden[k] = x; x.toggled.connect(func(_b): _veranderd(k))
func _schuif(o: Node, k: String, t: String, a: float, b: float, s: float, toon: Callable) -> void: var h := _rij(o, t); var x := HSlider.new(); x.min_value = a; x.max_value = b; x.step = s; x.size_flags_horizontal = Control.SIZE_EXPAND_FILL; x.size_flags_vertical = Control.SIZE_SHRINK_CENTER; h.add_child(x); var l := _lab(h, "", 78); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; velden[k] = x; x.value_changed.connect(func(v): l.text = toon.call(v); _veranderd(k))
func _volume(o: Node, b: String, t: String) -> void:
	var h := _rij(o, t); var x := HSlider.new(); x.max_value = 100; x.size_flags_horizontal = Control.SIZE_EXPAND_FILL; x.size_flags_vertical = Control.SIZE_SHRINK_CENTER; h.add_child(x); var l := _lab(h, "", 60); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; var m := CheckBox.new(); m.text = "stil"; h.add_child(m); velden["v_" + b] = x; velden["m_" + b] = m
	x.value_changed.connect(func(v): _vol_nu(b, v, l)); m.toggled.connect(func(s): _stil_nu(b, s))
# ------------------------------------------------------------------ waarden heen en weer
const MATEN := [Vector2i(1280, 720), Vector2i(1600, 900), Vector2i(1920, 1080), Vector2i(2560, 1440), Vector2i(3840, 2160)]; const FPS := [0, 30, 60, 120, 144, 165, 240]
const LOS := ["schaal", "aa", "aniso", "schaduw", "ao", "spiegel", "sdfgi", "mist3d", "ver", "gras", "regen"]
func _uit_o(o: Dictionary) -> Dictionary: return {"schaal": o.schaal, "aa": 0 if not o.smaa and o.msaa == 0 else mini(o.msaa + 1, 3), "aniso": o.aniso, "schaduw": o.schaduw, "ao": 0 if not o.ssao else (2 if o.ssil else 1), "spiegel": 0 if not o.ssr else (2 if o.probe else 1), "sdfgi": o.sdfgi, "mist3d": o.mist3d, "ver": o.ver, "gras": o.gras, "regen": o.regen}
func _naar_o() -> Dictionary:
	var f := velden; var aa: int = f.aa.selected; return {"schaal": f.schaal.value, "smaa": aa > 0, "msaa": maxi(0, aa - 1), "aniso": f.aniso.selected, "schaduw": f.schaduw.selected, "ssao": f.ao.selected > 0, "ssil": f.ao.selected == 2, "ssr": f.spiegel.selected > 0, "probe": f.spiegel.selected == 2, "sdfgi": f.sdfgi.button_pressed, "mist3d": f.mist3d.button_pressed, "ver": f.ver.value, "gras": f.gras.value, "regen": int(f.regen.value)}
func _vul() -> void:
	bezig = true; var f := velden; f.dagdeel.selected = g.tijd; f.regen_aan.button_pressed = g.nat > .5; f.muis.value = W.muis; f.bak.selected = g.rijder.bakstand; f.scherm.selected = W.scherm; f.maat.selected = maxi(0, MATEN.find(W.maat)); f.vsync.selected = W.vsync; f.fps.selected = maxi(0, FPS.find(W.fps)); f.helder.value = W.helder; f.kwal.selected = W.kwal
	for x in f.values(): if x is HSlider: x.value_changed.emit(x.value)
	if hd(): _vul_los(W.eigen if W.kwal == 4 and W.eigen.size() else g.STANDEN[mini(W.kwal, 3)])
	else: f.kwal.set_item_disabled(4, true)
	for q in I.BUSSEN: f["v_" + q[0]].value = W.geluid[q[0]]; f["v_" + q[0]].value_changed.emit(W.geluid[q[0]]); f["m_" + q[0]].button_pressed = W.stil[q[0]]
	bezig = false
func _vul_los(o: Dictionary) -> void:
	var u := _uit_o(o)
	for k in LOS:
		var x = velden[k]
		if x is OptionButton: x.selected = u[k]
		elif x is CheckButton: x.set_pressed_no_signal(u[k])
		else: x.value = u[k]
func _veranderd(k: String) -> void:
	if bezig: return
	var f := velden
	match k:
		"dagdeel": if not g.net.aan() or g.net.is_host(): g.tijd = f.dagdeel.selected
		"regen_aan": if not g.net.aan() or g.net.is_host(): g.nat = 1.0 if f.regen_aan.button_pressed else 0.0
		"muis": W.muis = f.muis.value; I.D.muis = W.muis; I.bewaar()
		"bak": g.rijder.kies_bak(f.bak.selected)
		"scherm": W.scherm = f.scherm.selected
		"maat": W.maat = MATEN[f.maat.selected]
		"vsync": W.vsync = f.vsync.selected
		"fps": W.fps = FPS[f.fps.selected]
		"helder": W.helder = f.helder.value; g.env.adjustment_brightness = W.helder
		"kwal":
			W.kwal = f.kwal.selected
			if hd() and W.kwal < 4: bezig = true; _vul_los(g.STANDEN[W.kwal]); bezig = false
			elif hd(): W.eigen = _naar_o()
		_: if k in LOS: W.kwal = 4; f.kwal.selected = 4; W.eigen = _naar_o()
func _toepassen() -> void:
	var o := I.D; terug = o.duplicate(true); var ander: bool = o.scherm != W.scherm or (W.scherm == 0 and o.maat != W.maat); I.D = W.duplicate(true); I.scherm(); I.beeld(g); g.env.adjustment_brightness = I.D.helder
	if ander: terug_t = 12.0; zeker.popup_centered(Vector2i(430, 150))      # nieuwe weergave: pas houden als je hem echt ziet
	else: I.bewaar()
func _terugdraaien() -> void:
	if terug.is_empty(): return
	terug_t = 0.0; zeker.hide(); I.D = terug.duplicate(true); terug = {}; W = I.D.duplicate(true); I.scherm(); I.beeld(g); I.bewaar(); _vul()
func _geluid_nu(b: String) -> void:
	I.D.geluid = W.geluid.duplicate(); I.D.stil = W.stil.duplicate(); I.geluid(); I.bewaar()
	if b != "" and proef_t <= 0.0: proef_t = .35; proef.bus = b; proef.stream = g.sfx.st.get(VOORBEELD[b]) if g.sfx.st.has(VOORBEELD[b]) else load("res://assets/geluid/%s.res" % VOORBEELD[b]); proef.play(); get_tree().create_timer(1.2, true).timeout.connect(func(): if proef_t < -.8: proef.stop())
func _klik() -> void:
	if g.sfx.st.has("tik"): proef.bus = "Interface"; proef.stream = g.sfx.st.tik; proef.volume_db = -8; proef.play(); proef.volume_db = 0
