extends RefCounted
## Test de echte toetsen en muisknoppen (zonder testspeler).
var g; var n := 0; var w := 0
func start(m, _a) -> void: g = m; m.get_tree().process_frame.connect(_f)
func _k(c: int, aan := true) -> void:
	var e := InputEventKey.new(); e.physical_keycode = c; e.pressed = aan; Input.parse_input_event(e)
func _m(b: int) -> void:
	var e := InputEventMouseButton.new(); e.button_index = b; e.pressed = true; Input.parse_input_event(e)
func _f() -> void:
	if g.fase in [0, 2, 8]:      # titel, proloog en intro met echte toetsen doorlopen
		w += 1
		if w % 60 == 30: _k(KEY_1); _k(KEY_1, false)
		if w % 60 == 50: _m(1)
		if w > 4000: print("VAST in fase ", g.fase); g.get_tree().quit()
		return
	if n == 0: print("proloog klaar na ", w, " prikkel %.2f" % g.Thuis.D.prikkel); n = 420
	n += 1
	if n == 430: print("fase ", g.fase, " z=", g.jebbe.position.z); _k(KEY_W)
	if n == 640: _k(KEY_W, false); print("gelopen z=", g.jebbe.position.z)
	if n == 645: _k(KEY_SHIFT)
	if n == 660: print("blok ", g.jebbe.wil.blok); _k(KEY_SHIFT, false)
	if n == 680: _m(1)
	if n == 684: print("klap ", g.jebbe.clip_name)
	if n == 760: _m(2)
	if n == 764: print("zwaar ", g.jebbe.clip_name)
	if n == 900: _k(KEY_SPACE)
	if n == 903: print("ontwijk ", g.jebbe.state == 3)
	if n == 960: _k(KEY_ESCAPE)
	if n == 965: print("pauze ", g.gepauzeerd); _k(KEY_ESCAPE)
	if n == 970: print("verder ", not g.gepauzeerd); _k(KEY_F1)
	if n == 972: g.jebbe.adem = 100; g.jebbe.zet(0); g.jebbe.clip = {}; _k(KEY_Q)
	if n == 990: print("luier ", g.jebbe.clip_name)
	if n == 991: _k(KEY_H); g.jebbe.clip = {}; g.jebbe.zet(0); g.jebbe.position = g.mes.n.position + Vector3(0, 0, .6); _k(KEY_E)
	if n == 1060: print("mes vast ", g.jebbe.mes, " ", g.mes.van != null); g.jebbe.clip = {}; g.jebbe.zet(0); _k(KEY_F)
	if n == 1064: print("mes neergelegd ", not g.jebbe.mes)
	if n == 1066: g.get_tree().quit()
	if n == 993: print("koptelefoon ", g.kop.kop_op); _k(KEY_F3)
	if n == 995: print("zacht ", g.Thuis.D.zacht)
	if n == 995: print("kwaliteit ", g.kwal)
