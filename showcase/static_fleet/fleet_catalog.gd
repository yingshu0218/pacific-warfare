extends RefCounted
## Presentation-only inventory and geometric audit. All positions and lengths are metres.

const CATALOG := "res://data/visual_catalogs/all_exteriors.json"
const TYPES: Array[String] = ["carrier", "battleship", "cruiser", "escort", "other"]
const COUNTRIES: Array[String] = ["us", "jp", "de", "other"]
const TYPE_NAMES := {
	"carrier": "航空母舰", "battleship": "战列舰",
	"cruiser": "巡洋舰", "escort": "驱逐舰 / 护航舰", "other": "待分类"
}
const COUNTRY_NAMES := {"us": "美国舰艇", "jp": "日本舰艇", "de": "德国舰艇", "other": "其他舰艇"}
const COUNTRY_EN := {"us": "UNITED STATES", "jp": "JAPAN", "de": "GERMANY", "other": "OTHER"}
const JP_IDS: Array[String] = ["akagi", "zuiho", "taiyo", "takao", "kongo", "agano"]
const KNOWN_US_IDS: Array[String] = [
	"enterprise", "independence", "casablanca", "cleveland", "south_dakota",
	"baltimore", "alaska", "bb38", "sandiego", "saratoga", "de413", "hornet",
]
const CARRIER_IDS: Array[String] = [
	"jp_shokaku_1941_08_23", "us_essex_cv9_1944_04_15", "enterprise", "independence",
	"casablanca", "akagi", "zuiho", "taiyo", "saratoga", "hornet",
	"usfleet_yorktown", "usfleet_lexington", "usfleet_wasp", "jpnew_kaga", "jpnew_hiryu"
]
const CAPITAL_IDS: Array[String] = [
	"de_gneisenau_1939_1940",
	"de_scharnhorst_1939_autumn",
	"de_bismarck_1940", "de_tirpitz_1941",
	"jp_yamato_1944_04", "jp_yamato_1945_04", "us_iowa_bb61_1944_12_28", "south_dakota", "kongo", "bb38",
	"usfleet_north_carolina", "usfleet_west_virginia", "jpnew_nagato", "jpnew_musashi"
]
const CRUISER_IDS: Array[String] = [
	"de_koeln_1939_03_02",
	"de_nuernberg_copenhagen_1945_04",
	"de_prinz_eugen_kiel_1941",
	"de_hipper_norway_archive",
	"de_graf_spee_1939",
	"cleveland", "takao", "baltimore", "agano", "alaska", "sandiego",
	"usfleet_san_francisco", "usfleet_honolulu", "jpnew_tone"
]
const ESCORT_IDS: Array[String] = [
	"de_t35_boston_1945_09_14",
	"de_z33_wilhelmshaven_1946_01",
	"de_z3_max_schultz_1937_1940",
	"jp_yukikaze_1945_study", "jp_yukikaze_1942_06", "us_fletcher_dd445_1942_07_18", "de413",
	"usfleet_sims", "usfleet_sumner", "jpnew_akizuki"
]
# Older exhibits record reference-backed lengths or study estimates in
# their delivery notes rather than the gallery catalog. Keep the bases separate.
const LEGACY_LENGTHS := {
	"enterprise": [246.7356,"res://docs/deliveries/A03-carrier-gallery-expansion.md","documented source-backed length"],
	"independence": [185.928,"res://docs/deliveries/A03-carrier-gallery-expansion.md","documented source-backed length"],
	"casablanca": [156.1338,"res://docs/references/ships/casablanca_cve55_1944_08_15/modeling-brief.md","documented source-backed length"],
	"akagi": [260.67,"res://docs/deliveries/A03-carrier-gallery-expansion.md","documented source-backed length"],
	"zuiho": [205.50,"res://docs/deliveries/A03-carrier-gallery-expansion.md","study estimate only"],
	"taiyo": [180.20,"res://docs/deliveries/taiyo-1943-static-exterior.md","study estimate only"],
	"cleveland": [185.9534,"res://docs/deliveries/A04-cl55-visual.md","documented source-backed length"],
	"takao": [203.76,"res://docs/deliveries/A04-takao-visual.md","study estimate only"],
	"south_dakota": [207.264,"res://docs/deliveries/second-batch-bb57-visual.md","documented source-backed length"],
	"kongo": [222.0,"res://docs/deliveries/A09-kongo-visual.md","study estimate only"],
	"baltimore": [205.2574,"res://docs/deliveries/A04-baltimore-visual.md","documented source-backed length"],
	"agano": [174.10,"res://docs/deliveries/A04-agano-visual.md","study estimate only"],
}

static func ships(path: String = CATALOG) -> Array[Dictionary]:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	var out: Array[Dictionary] = []
	if not data is Array:
		return out
	for source: Variant in data:
		if not source is Dictionary or source.get("kind", "") != "ship":
			continue
		var item: Dictionary = source.duplicate()
		var id: String = str(item.get("id", ""))
		item["display_country"] = country_of(id)
		item["display_type"] = str(item.get("display_type", type_of(id)))
		out.append(item)
	return out

static func country_of(id: String) -> String:
	if id.begins_with("jp") or JP_IDS.has(id):
		return "jp"
	if id.begins_with("us") or KNOWN_US_IDS.has(id):
		return "us"
	if id.begins_with("de_"):
		return "de"
	return "other"

static func type_of(id: String) -> String:
	if CARRIER_IDS.has(id): return "carrier"
	if CAPITAL_IDS.has(id): return "battleship"
	if CRUISER_IDS.has(id): return "cruiser"
	if ESCORT_IDS.has(id): return "escort"
	return "other"

static func known_length(entry: Dictionary) -> Dictionary:
	if float(entry.get("expected_length_m", 0.0)) > 0.0:
		return {"length_m":float(entry.expected_length_m), "source":CATALOG,
			"basis":entry.get("length_basis","catalog reference")}
	var path: String = "res://data/units/%s.json" % str(entry.id)
	if FileAccess.file_exists(path):
		var unit: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if unit is Dictionary:
			var dimensions: Variant = unit.get("dimensions_m")
			if dimensions is Array and dimensions.size() == 3 and float(dimensions[2]) > 0.0:
				return {"length_m":float(dimensions[2]), "source":path, "basis":"project dimension, not a newly verified historical source"}
	var id: String = str(entry.id)
	if LEGACY_LENGTHS.has(id):
		var record: Array = LEGACY_LENGTHS[id]
		return {"length_m":float(record[0]),"source":str(record[1]),"basis":str(record[2])}
	return {"length_m":null, "source":"", "basis":"not documented"}

static func designated_shell(id: String, path: String, length: float) -> bool:
	var name: String = path.get_file().to_lower()
	if name in ["hull plating", "continuous weather deck", "shellandsheer", "uppershell", "continuoushull"]:
		return true
	if name == "hull" and ("/hull/" in path.to_lower() or path.to_lower().begins_with("hull/")):
		return true
	# This older carrier batches its continuous shell under the Hull group.
	if id == "jp_shokaku_1941_08_23":
		return "/hull/staticbatch_" in path.to_lower() and length > 200.0
	return false

static func array_of(v: Vector3) -> Array[float]:
	return [v.x, v.y, v.z]

static func measurement(entry: Dictionary, hull: AABB, outline: AABB, method: String, hull_paths: Array[String], drawn: int) -> Dictionary:
	var known: Dictionary = known_length(entry)
	var length: float = hull.size.z
	var wanted: Variant = known.length_m
	var delta: Variant = null
	var status: String = "reference_missing"
	if wanted != null:
		delta = length-float(wanted)
		status = "matches_reference" if absf(delta) <= maxf(.75, float(wanted)*.01) else "review_length"
	return {
		"id":entry.id, "label":entry.label, "date":entry.date, "scene":entry.scene,
		"display_country":entry.display_country, "display_type":entry.display_type,
		"mesh_nodes":drawn, "method":method, "hull_meshes":hull_paths,
		"hull_length_m":length, "hull_width_m":hull.size.x,
		"visual_extents_m":array_of(outline.size), "declared_length_m":wanted,
		"declared_reference":known.source, "declared_basis":known.get("basis","catalog reference"),
		"length_delta_m":delta, "status":status,
	}
