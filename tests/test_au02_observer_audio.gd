extends SceneTree

const MIX: Script = preload("res://scripts/presentation/effects/observer_audio_mix.gd")
const SCENE: PackedScene = preload("res://showcase/carrier_harbor.tscn")
var passed: int = 0
var failed: int = 0
const PATH: String = "user://observer_au02_test.cfg"

func _initialize() -> void:
	call_deferred("run")

func check(value: bool, message: String) -> void:
	if value: passed+=1
	else:
		failed+=1
		push_error("AU02: "+message)

func run() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))
	var mix: MIX = MIX.new(PATH)
	check(mix.values.size()==5 and mix.preset=="standard","Five settings start with the standard preset")
	for key: String in MIX.KEYS:
		var i: int = AudioServer.get_bus_index(MIX.bus_name(key))
		check(i>0 and (key=="Master" or AudioServer.get_bus_send(i)==MIX.bus_name("Master")),"Expected observer bus "+key)
	mix.set_preset("night")
	var night_threshold: float=mix.compressor.threshold
	mix.set_level("Combat",.37)
	mix.set_level("Interface",0.)
	check(mix.preset=="custom" and mix.night_dynamics and is_equal_approx(night_threshold,mix.compressor.threshold),"Custom sliders retain night dynamics")
	check(mix.save()==OK,"Settings file persists")
	var restored: MIX = MIX.new(PATH)
	check(is_equal_approx(restored.values.Combat,.37) and restored.night_dynamics and AudioServer.is_bus_mute(AudioServer.get_bus_index(MIX.bus_name("Interface"))),"Restored volumes, night style, and zero-volume mute")
	restored.set_preset("standard")
	check(restored.compressor.threshold>night_threshold,"Standard has wider dynamics")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))
	var game: FirstPlayableGame = SCENE.instantiate()
	game.scenario_path="res://data/scenarios/s14_fire.json"
	root.add_child(game)
	game.set_process(false)
	check(game.running and not game.effects.sound_enabled,"Actual scenario starts muted")
	check(game.audio_dialog.sliders.size()==5,"Real settings dialog builds five sliders")
	if not game.running: quit(1);return
	check(game.effects.streams.main != game.effects.streams.secondary and game.effects.streams.metal != game.effects.streams.water and game.effects.streams.aa.get_length()>0.,"Distinct streams loaded for main, secondary, AA, and contact surfaces")
	game._action("sound",null)
	check(game.effects.sound_enabled and game.effects._ambient.size()==2,"Sound action starts both environment loops")
	game.effects.play_interface()
	check(game.effects.get_node("InterfaceAudio").bus==MIX.bus_name("Interface"),"Interface is independently routed")
	game.effects.set_audio_observer(Vector3.ZERO,.033)
	game.effects.set_audio_paused(true)
	game.effects._play(Vector3.ZERO,"main",0.)
	check(game.effects._audio_requests.is_empty() and game.effects._ambient[0].stream_paused,"Pause silences loop and admits no new cues")
	game.effects.set_audio_paused(false)
	check(not game.effects._ambient[0].stream_paused,"Resume unpauses the existing loop")
	game.effects._play(Vector3(1,0,0),"secondary",0.)
	game.effects._play(Vector3(2,0,0),"secondary",0.)
	game.effects._play(Vector3.ZERO,"main",0.)
	game.effects._flush_audio_requests()
	check(game.effects.audio_routes.get("secondary",0)==1 and game.effects.audio_routes.get("main",0)==1,"Same category batches coalesce but distinct categories play independently")
	check(game.effects.sounds[0].bus==MIX.bus_name("Combat"),"Cue is routed to the combat bus")
	game._action("sound",null)
	var ringing: bool=false
	for player: AudioStreamPlayer3D in game.effects.sounds: ringing=ringing or player.playing
	check(not ringing and not game.effects._ambient[0].playing,"Mute stops combat tails and ambience immediately")
	game.free()
	print("AU02: ",passed," checks, ",failed," failures")
	quit(0 if failed==0 else 1)
