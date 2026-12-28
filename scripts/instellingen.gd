extends RefCounted
## Instellingen van het spel: lezen, bewaren en toepassen. Bestand: user://instellingen.cfg
const PAD := "user://instellingen.cfg"
const BUSSEN := [["Master", "Alles", 90], ["Muziek", "Muziek en spanning", 80], ["Omgeving", "Omgeving", 80], ["Voertuigen", "Voertuigen", 85], ["Stemmen", "Mensen en stemmen", 90], ["Interface", "Menu en meldingen", 80]]
const STANDAARD := {"scherm": 0, "maat": Vector2i(1600, 900), "vsync": 1, "fps": 0, "kwal": 2, "helder": 1.0, "eigen": {}, "geluid": {}, "stil": {}, "muis": 1.0}
static var D: Dictionary = {}; static var pad := PAD
static func lees() -> void:
	D = STANDAARD.duplicate(true); var c := ConfigFile.new()
	if c.load(pad) == OK:
		for k in STANDAARD:
			var v = c.get_value("spel", k, STANDAARD[k])
			if c.has_section_key("spel", k) and typeof(v) == typeof(STANDAARD[k]): D[k] = v      # een kapot of oud bestand kan nooit iets onmogelijks instellen
	for b in BUSSEN: D.geluid[b[0]] = clampi(int(D.geluid.get(b[0], b[2])), 0, 100); D.stil[b[0]] = bool(D.stil.get(b[0], false))
	D.kwal = clampi(D.kwal, 0, 4); D.scherm = clampi(D.scherm, 0, 2); D.vsync = clampi(D.vsync, 0, 2); D.fps = clampi(D.fps, 0, 500); D.helder = clampf(D.helder, .7, 1.4); D.muis = clampf(D.muis, .2, 3.0); D.maat = D.maat.clamp(Vector2i(800, 450), Vector2i(7680, 4320))
static func bewaar() -> void:
	var c := ConfigFile.new(); for k in STANDAARD: c.set_value("spel", k, D[k])
	c.save(pad)
static func bussen() -> void:
	## aparte geluidsgroepen. Straat, auto's en stemmen lopen door "Buiten": alles wat door Jebbes hoofd gaat
	for b in BUSSEN:
		if AudioServer.get_bus_index(b[0]) >= 0: continue
		AudioServer.add_bus(); var i := AudioServer.bus_count - 1; AudioServer.set_bus_name(i, b[0]); AudioServer.set_bus_send(i, "Buiten" if b[0] in ["Omgeving", "Voertuigen", "Stemmen"] else "Master")
static func geluid() -> void:
	if D.is_empty(): lees()
	for b in BUSSEN:
		var i := AudioServer.get_bus_index(b[0]); if i < 0: continue
		var v: float = D.geluid[b[0]] / 100.0; AudioServer.set_bus_volume_db(i, linear_to_db(maxf(.0001, v * v))); AudioServer.set_bus_mute(i, D.stil[b[0]] or v <= 0.0)
static func scherm() -> void:
	if DisplayServer.get_name() == "headless": return
	var m: int = [DisplayServer.WINDOW_MODE_WINDOWED, DisplayServer.WINDOW_MODE_FULLSCREEN, DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN][D.scherm]
	if DisplayServer.window_get_mode() != m: DisplayServer.window_set_mode(m)
	if D.scherm == 0 and DisplayServer.window_get_size() != D.maat: var s := DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen()); var w: Vector2i = D.maat.min(s.size); DisplayServer.window_set_size(w); DisplayServer.window_set_position(s.position + (s.size - w) / 2)
	DisplayServer.window_set_vsync_mode([DisplayServer.VSYNC_DISABLED, DisplayServer.VSYNC_ENABLED, DisplayServer.VSYNC_ADAPTIVE][D.vsync]); Engine.max_fps = D.fps
static func beeld(g) -> void:
	## kwaliteit van de wereld. In de HD-scene kunnen de onderdelen ook los
	if OS.has_environment("KWAL"): return
	g.kwal = mini(D.kwal, 3); g._kwaliteit()
	if D.kwal == 4 and g.get("o") != null and D.eigen.size(): g.o.merge(D.eigen, true); g.toepassen()
	g.env.adjustment_brightness = D.helder
