class_name Techniques
extends RefCounted
## Teknik kimliğinden strateji kurar (FishingSession). Kurulamayan (henüz yazılmamış ya da
## bilinmeyen) kimlik şamandıra olur.

## Kurulabilen teknikler (Dalga 3'te sırayla eklenir; buz tekniği Buz Gölü'nde).
const KNOWN: Array[String] = ["float", "spin", "bottom", "fly", "ice"]


## Bu kimlikle kurulacak tekniğin kimliği.
static func resolve(id: String) -> String:
	return id if id in KNOWN else "float"


static func make(id: String, rules: FishingRules) -> Technique:
	match resolve(id):
		"spin":
			return SpinTechnique.new(rules)
		"bottom":
			return BottomTechnique.new(rules)
		"fly":
			return FlyTechnique.new(rules)
		"ice":
			return IceTechnique.new(rules)
		_:
			return FloatTechnique.new(rules)
