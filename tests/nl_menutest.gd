extends SceneTree
## Menu: waarden zetten, toepassen, bewaren, opnieuw laden, annuleren, standaard. Gebruikt een eigen instellingenbestand
var g; var f := 0; var fout := 0; var n := 0; const I := preload("res://scripts/instellingen.gd")
func zeg(ok: bool, t: String) -> void: n += 1; fout += 0 if ok else 1; print("GOED  " if ok else "FOUT  ", t)
func _initialize() -> void: I.pad = "user://proef_instellingen.cfg"; DirAccess.remove_absolute(ProjectSettings.globalize_path(I.pad)); g = load(OS.get_environment("SCENE")).instantiate(); root.add_child(g)
func kies(k: String, i: int) -> void: var x = g.menu.velden[k]; x.selected = i; x.item_selected.emit(i)
func _process(_d: float) -> bool:
	if not g.is_node_ready(): return false
	f += 1
	if f < 5: return false
	var m = g.menu; var v: Dictionary = m.velden; var hd: bool = m.hd()
	zeg(I.D.kwal == 2 and I.D.geluid.Master == 90, "eerste start: standaardwaarden"); var e := InputEventKey.new(); e.physical_keycode = KEY_ESCAPE; e.keycode = KEY_ESCAPE; e.pressed = true; g._input(e); zeg(m.open_ and paused, "Esc opent het menu en zet het spel stil")
	kies("kwal", 0); m._toepassen(); zeg(g.kwal == 0 and (not hd or g.o.msaa == 0), "stand Laag wordt toegepast"); kies("kwal", 3); zeg(g.kwal == 0, "zonder Toepassen verandert er niets"); m.W = I.D.duplicate(true); m._vul(); zeg(v.kwal.selected == 0, "Annuleren zet de keuze terug")
	if hd: kies("kwal", 2); kies("schaduw", 0); zeg(v.kwal.selected == 4, "een los onderdeel wijzigen maakt er Aangepast van"); v.ver.value = 2.0; m._toepassen(); zeg(g.o.schaduw == 0 and is_equal_approx(g.o.ver, 2.0) and g.o.ssil, "Aangepast: alleen dat onderdeel verandert")
	kies("fps", 3); m._toepassen(); zeg(I.D.fps == 120, "hoogste beeldsnelheid 120")
	v.v_Voertuigen.value = 40; v.m_Stemmen.button_pressed = true; var b := AudioServer.get_bus_index("Voertuigen"); zeg(is_equal_approx(AudioServer.get_bus_volume_db(b), linear_to_db(.16)), "volume voertuigen werkt direct"); zeg(AudioServer.is_bus_mute(AudioServer.get_bus_index("Stemmen")), "stil-knop werkt")
	for q in I.BUSSEN: zeg(AudioServer.get_bus_index(q[0]) >= 0, "geluidsgroep %s bestaat" % q[0])
	m.dicht(); zeg(not paused, "sluiten zet het spel weer aan"); var oud := I.D.duplicate(true); I.D = {}; I.lees(); zeg(I.D.hash() == oud.hash() and I.D.geluid.Voertuigen == 40 and I.D.fps == 120, "na opnieuw laden staat alles er nog")
	var c := FileAccess.open(I.pad, FileAccess.WRITE); c.store_string("[spel]\nkwal=99\nhelder=\"kapot\"\nfps=-4\n"); c.close(); I.lees(); zeg(I.D.kwal == 4 and I.D.helder == 1.0 and I.D.fps == 0, "kapot instellingenbestand doet geen kwaad")
	print("KLAAR  %d onderdelen, %d fout" % [n, fout]); DirAccess.remove_absolute(ProjectSettings.globalize_path(I.pad)); return true
