extends "res://scripts/open_wereld.gd"
## De oude scene, ongewijzigd, met alleen de meting erbij: zo zijn oud en HD eerlijk te vergelijken
var meting = null
func _ready() -> void: super(); meting = load("res://hd/hd_meting.gd").new(); meting.start(self, true)
func _process(d: float) -> void:
	super(d)
	if meting: meting.tik(d)
	elif DisplayServer.get_name() != "headless" and "--sluit" in OS.get_cmdline_user_args(): get_tree().quit()
