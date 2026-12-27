extends SceneTree
## Filmstrip: een fietser vertrekt, trapt, neemt de bocht en stopt.
var U; var w; var f := 0; var n := 0; var cam: Camera3D; var t := 0.0; const Beeld := [0.0, .5, 1.0, 1.6, 2.4, 3.2, 4.2, 4.6, 5.0, 5.4, 5.8, 6.2, 7.2, 8.2, 8.8, 9.6]
class Leeg extends RefCounted: var avond := 0.0; var vakken := {}; var wagens := []; var nevel_mat; var position := Vector3(999, 0, 0); var last_v := Vector3.ZERO
func _initialize() -> void:
	load("res://tests/nl_kijk.gd").toneel(self)
	U = load("res://scripts/nl_buurt.gd").new(); root.add_child(U); var l := Leeg.new(); U.wereld = l; U.verkeer = l; U.jebbe = l; U.g_tik = load("res://assets/geluid/ratel.res")
	w = U.Fietser.new(); w.x = load("res://scripts/nl_fiets.gd").new(); U.add_child(w.x); w.x.maak("sanne", 4); w.v0 = 4.6; w.tik = AudioStreamPlayer3D.new(); w.x.add_child(w.tik); cam = Camera3D.new(); cam.fov = 26; root.add_child(cam)
	var k := Vector2i(1, 0); w.pad = U.baan(k + Vector2i(-1, 0), 1); w.plan = [U.kruising(k, 1, 2), U.baan(k, 2)]; U._verder(w); w.s = w.pad.L - 14.5; w.fwd = Vector2(1, 0); w.c = w.pad.p[int(w.s / w.pad.st)]; w.f = w.c; w.r = w.f - w.fwd * 1.12; w.zit = 0.0; w.sta = 1.0; w.leun = -.115; w.x.trap = .85; w.uitrol_t = 99; w.af = 3.0; w.beleefd = true
func _process(_d: float) -> bool:
	f += 1
	if n >= Beeld.size(): return true
	if f % 4 == 1:
		while t < Beeld[n]:
			t += 1 / 60.0; U.teller = 0; w.denk = 0; w.af = 3.0; var a := .8 if w.v < 1.6 else minf(.85, 1.9 / w.v); a *= 1.0 - pow(w.v / 4.4, 6.0)
			var s0: float = -w.s if w.pad.knoop else w.pad.L - w.s
			if (w.pad.knoop or s0 < 9.0) and w.v > 2.55 and w.pad.d == 1: a = -1.0
			if t > 7.0: a = -1.3
			w.a_doel = 0.0 if t < .25 else a; U._rij_fiets(w, 1 / 60.0); U._zet_fiets(w, 1 / 60.0)
		var c := Vector3(w.c.x, .85, w.c.y); var m: float = Beeld[n]; var o := Vector3(.0, .5, 6.2).rotated(Vector3.UP, 0.0) if m < 4.0 or m > 7.0 and false else Vector3(4.2, .6, 4.4); cam.position = c + o; cam.look_at(c); print("t %.1f v %.2f leun %.1f stuur %.1f trap %.0f zit %.2f" % [t, w.v, rad_to_deg(w.leun), rad_to_deg(w.stuur), rad_to_deg(w.x.trap), w.zit])
	if f % 4 == 0: root.get_texture().get_image().save_png("/tmp/kf/%02d.png" % n); n += 1
	return false
