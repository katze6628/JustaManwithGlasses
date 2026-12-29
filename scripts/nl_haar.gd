extends RefCounted
## Losse haren bovenop de kapmodellen: een ketting van dunne laagjes. "lagen" hangt af van de beeldkwaliteit, 0 = uit
static var lagen := 0
static func erop(m: ShaderMaterial, kl: Vector3, o: Dictionary) -> void:
	if lagen == 0 or not o.has("kap"): return
	var t := str(o.tex); var lang := "bob" in t or "long" in t or "pony" in t; var krul := "afro" in t
	var v: Material = m
	for i in lagen:
		var x := ShaderMaterial.new(); x.shader = load("res://shaders/haar_lok.gdshader"); x.set_shader_parameter("laag", (i + 1.0) / lagen); x.set_shader_parameter("kl", kl); x.set_shader_parameter("kap", 1.0); x.set_shader_parameter("lang", float(lang)); x.set_shader_parameter("kleur", m.get_shader_parameter("kleur")); x.set_shader_parameter("krul", float(krul)); x.set_shader_parameter("lengte", .008 if lang else (.024 if krul else (.009 if "03" in t else .011))); v.next_pass = x; v = x
