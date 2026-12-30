extends RefCounted
## Wie je kunt spelen. Nieuw karakter: model in assets/mens/<id>.res en buurt_<id>.res, en een regel hier.
const L := {
	"jebbe": {"naam": "Jebbe", "over": "Moe, brildragend, bedoelt het goed.", "stijl": {"wallen": .85, "rood": .45}},
	"juan": {"naam": "Juan", "over": "Bruine krullen, een sikje, blauwe ogen, altijd net wakker.", "stijl": {"wallen": .30, "rood": .12}},
}
static func ids() -> Array: return L.keys()
static func goed(k) -> String: return str(k) if L.has(str(k)) else "jebbe"
static func model(k: String) -> ArrayMesh: return load("res://assets/mens/%s.res" % goed(k))
