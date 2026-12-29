extends Node
## Alle geluiden zijn zelf gegenereerd en staan in assets/geluid.
var pool: Array[AudioStreamPlayer3D] = []
var lus := {}
var st := {}
var i := 0
const Inst := preload("res://scripts/instellingen.gd")
const GROEP := {"Voertuigen": ["crash", "blik", "ruit", "deur", "starten", "toeter", "slip", "motor"], "Stemmen": ["pers0", "pers1", "pers2", "gil0", "gil1", "jank", "kots", "fluister", "smoren", "hart", "adem"], "Muziek": ["gevecht", "spanning", "druk"], "Interface": ["tik", "piep"]}
static func groep(n: String) -> String:
	for k in GROEP: if n in GROEP[k]: return k
	return "Omgeving"
var dof_doel := -1.0
var bus := 0; var vervorm: AudioEffectDistortion; var dof: AudioEffectLowPassFilter
func _ready() -> void:
	# alles van buiten gaat door Jebbes hoofd: harder en vervormd bij te veel prikkels, dof onder de koptelefoon
	bus = AudioServer.get_bus_index("Buiten")
	if bus < 0:
		AudioServer.add_bus(); bus = AudioServer.bus_count - 1; AudioServer.set_bus_name(bus, "Buiten"); AudioServer.set_bus_send(bus, "Master")
		var d := AudioEffectDistortion.new(); d.mode = AudioEffectDistortion.MODE_OVERDRIVE; d.drive = 0.0; AudioServer.add_bus_effect(bus, d)
		var l := AudioEffectLowPassFilter.new(); l.cutoff_hz = 20000; AudioServer.add_bus_effect(bus, l); AudioServer.add_bus_effect(0, AudioEffectHardLimiter.new())     # nooit harder dan veilig
	Inst.bussen(); Inst.lees(); Inst.geluid(); vervorm = AudioServer.get_bus_effect(bus, 0); dof = AudioServer.get_bus_effect(bus, 1)
	for n in ["vlucht", "gras0", "gras1", "gras2", "bel_deur", "klap0","klap1","klap2","dreun0","dreun1","dreun2","zwiep0","zwiep1","zwiep2","stap0","stap1","stap2","pers0","pers1","pers2","blok","metaal","muur","val","hout","breek","tril","piep","plas","kots","poep","plof","krak","splat","donder","tik","kassa","hart","adem","regen","stad","gevecht","koelkast","klok","gerommel0","gerommel1","fluister","druk","scheur","spanning","knap0","knap1","gil0","gil1","jank","vinger0","vinger1","smoren","happen","snij0","snij1","steek","glij","mesval","messchuif","mespak","sirene","dag","krant"]:
		st[n] = load("res://assets/geluid/%s.res" % n)
	for k in 20:
		var p := AudioStreamPlayer3D.new()
		p.unit_size = 5.0; p.max_db = 3.0
		p.bus = "Buiten"; add_child(p); pool.append(p)
	for n in ["regen","stad","gevecht","hart","adem","piep","koelkast","klok","fluister","druk","spanning","smoren","sirene","dag"]:
		var p := AudioStreamPlayer.new()
		p.stream = st[n]; p.volume_db = -80; p.bus = groep(n); add_child(p); lus[n] = p
		if not n in ["piep", "sirene"]: p.play()
var door := Callable()      # samen spelen: wat ik doe, hoort de ander ook
func speel(n: String, waar: Vector3, vol := 0.0, toon := 1.0) -> void:
	if door.is_valid(): door.call(n, waar, vol, toon)
	var p := pool[i]; i = (i + 1) % pool.size()
	p.bus = groep(n); p.stream = st[n]; p.global_position = waar; p.volume_db = vol
	p.pitch_scale = toon * randf_range(.93, 1.07); p.play()
func zet(n: String, v: float, dt: float, snel := 2.5) -> void:   # v = 0..1
	var p: AudioStreamPlayer = lus[n]
	p.volume_db = lerpf(p.volume_db, linear_to_db(maxf(.0001, v)), 1.0 - exp(-dt * snel))
func _process(d: float) -> void:
	if dof_doel > 0.0: dof.cutoff_hz = lerpf(dof.cutoff_hz, dof_doel, 1.0 - exp(-d * 5.0))
func piep(v: float) -> void:
	lus.piep.volume_db = linear_to_db(v); lus.piep.play()
func prikkel(v: float, op: bool) -> void:
	vervorm.drive = clampf((v - .35) * .75, 0, .5); vervorm.pre_gain = v * 5.0; vervorm.post_gain = -v * 2.5
	AudioServer.set_bus_volume_db(bus, lerpf(AudioServer.get_bus_volume_db(bus), -17.0 if op else v * 4.0, .1)); dof.cutoff_hz = lerpf(dof.cutoff_hz, 520.0 if op else 20000.0, .12)
