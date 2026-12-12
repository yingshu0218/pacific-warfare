extends RefCounted
## One game palette per country. All values are sRGB, including the colours
## used to bake static GLB textures. Geometry builders own the paint boundaries.
const WATERLINE := Color("242f37")
const BOTTOM := Color("824338")
const US := {
	"hull": Color("415e7b"), "steel": Color("718ba3"), "upper": Color("96abbd"),
	"cap": Color("334b61"), "deck": Color("4a6279"),
	"top": Color("304f70"), "underside": Color("a3b6c4"), "frame": Color("253e55"),
}
const JP := {
	"hull": Color("505457"), "steel": Color("757979"), "upper": Color("969995"),
	"cap": Color("3b4145"), "deck": Color("b18f62"),
	"top": Color("315345"), "underside": Color("bbbdae"), "frame": Color("263d35"),
}
const DE := {
	"hull": Color("748b90"), "steel": Color("9baeb0"), "upper": Color("afbfbd"),
	"cap": Color("42565d"), "deck": Color("918874"),
	"top": Color("78867a"), "shade": Color("465859"), "underside": Color("abbec4"),
	"frame": Color("384844"),
}
const BY_COUNTRY := {"us": US, "jp": JP, "de": DE}
