extends RefCounted

## Observer-only mix. Volume preferences are independent of game simulation.
const KEYS: Array[String] = ["Master","Combat","Machinery","Environment","Interface"]
const LABELS: Array[String] = ["总音量","战斗","引擎与机械","海浪与风","界面"]
const STANDARD: Array[float] = [0.82,0.86,0.67,0.57,0.55]
const NIGHT: Array[float] = [0.82,0.67,0.72,0.65,0.43]
const DEFAULT_PATH: String = "user://observer_audio.cfg"
var values: Dictionary = {}
var preset: String = "standard"
var night_dynamics: bool = false
var path: String
var compressor: AudioEffectCompressor

func _init(save_path: String = DEFAULT_PATH) -> void:
	path = save_path
	var config: ConfigFile = ConfigFile.new()
	config.load(path)
	preset = str(config.get_value("audio","preset","standard"))
	if preset not in ["standard","night","custom"]: preset = "standard"
	night_dynamics = preset=="night" or (preset=="custom" and config.get_value("audio","night_dynamics",false)==true)
	for i: int in KEYS.size():
		var key: String = KEYS[i]
		var reset: float = NIGHT[i] if preset=="night" else STANDARD[i]
		var stored: Variant = config.get_value("audio",key,reset)
		values[key] = clampf(float(stored),0.,1.) if (stored is float or stored is int) and is_finite(float(stored)) else reset
	_install()
	_apply()

static func bus_name(key: String) -> StringName:
	return StringName("Observer"+key)

func _install() -> void:
	for key: String in KEYS:
		if AudioServer.get_bus_index(bus_name(key))>=0: continue
		AudioServer.add_bus()
		var index: int = AudioServer.bus_count-1
		AudioServer.set_bus_name(index,bus_name(key))
		AudioServer.set_bus_send(index,"Master" if key=="Master" else bus_name("Master"))
	var observer: int = AudioServer.get_bus_index(bus_name("Master"))
	for index: int in AudioServer.get_bus_effect_count(observer):
		var e: AudioEffect = AudioServer.get_bus_effect(observer,index)
		if e is AudioEffectCompressor:
			compressor = e
			break
	if compressor==null:
		compressor = AudioEffectCompressor.new()
		compressor.mix = 1.
		compressor.attack_us = 35.
		compressor.release_ms = 145.
		AudioServer.add_bus_effect(observer,compressor,0)
		var limiter: AudioEffectLimiter = AudioEffectLimiter.new()
		limiter.ceiling_db = -2.
		limiter.threshold_db = -4.
		AudioServer.add_bus_effect(observer,limiter,1)

func set_level(key: String, value: float) -> void:
	if not values.has(key) or not is_finite(value): return
	values[key] = clampf(value,0.,1.)
	preset = "custom"
	_apply()

func set_preset(value: String) -> void:
	if value not in ["standard","night"]: return
	preset = value
	night_dynamics = value=="night"
	for index: int in KEYS.size():
		values[KEYS[index]] = NIGHT[index] if value=="night" else STANDARD[index]
	_apply()

func save() -> Error:
	var config: ConfigFile = ConfigFile.new()
	config.set_value("audio","preset",preset)
	config.set_value("audio","night_dynamics",night_dynamics)
	for key: String in KEYS: config.set_value("audio",key,values[key])
	return config.save(path)

func _apply() -> void:
	for key: String in KEYS:
		var i: int = AudioServer.get_bus_index(bus_name(key))
		var level: float = values[key]
		AudioServer.set_bus_mute(i,level<=0.)
		AudioServer.set_bus_volume_db(i,linear_to_db(maxf(.001,level)))
	compressor.threshold = -26. if night_dynamics else -12.
	compressor.ratio = 5. if night_dynamics else 2.5
