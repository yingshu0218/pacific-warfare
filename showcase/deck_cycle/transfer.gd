extends RefCounted
## Single-airframe presentation and safety interlock. Not a battle dispatcher.
const LIFT_ID := "elevator_aft"
const STATES := ["overview","hangar_board","raise","wait_clear","park","parked","return","lower","store","done"]
const DURATIONS := [3.6,4.8,4.4,3.0,4.8,2.4,4.8,4.4,4.8,3.2]
const PARK_Z := 67.0
var phase: String = "overview"
var phase_s := 0.0
var clock_s := 0.0
var lift_y: float
var airplane: Vector3
var deck_y: float
var hangar_y: float
var lift_xz: Vector2
var gate_external := false
var spot_occupied := false
var fits := true

func _init(lift: Dictionary, envelope: Vector2 = Vector2(13.08,10.5)) -> void:
	deck_y = float(lift.upper_height_m)
	hangar_y = float(lift.lower_height_m)
	lift_xz = Vector2(lift.center_xz_m[0],lift.center_xz_m[1])
	fits = envelope.x+.18 <= float(lift.size_xz_m[0]) and envelope.y+.18 <= float(lift.size_xz_m[1])
	_update_pose()

func blocked() -> bool:
	return gate_external or spot_occupied

func step(dt: float) -> void:
	if not fits or phase == "done" or dt <= 0.0:
		return
	var remaining := dt
	while remaining > .000001 and phase != "done":
		var i := STATES.find(phase)
		var end := float(DURATIONS[i])
		var used := minf(remaining,maxf(0.,end-phase_s))
		phase_s += used
		clock_s += used
		remaining -= used
		if phase_s < end:
			break
		if phase == "wait_clear" and blocked():
			clock_s += remaining
			break
		phase = STATES[i+1]
		phase_s = 0.0
	_update_pose()

func _update_pose() -> void:
	var u := clampf(phase_s/float(DURATIONS[STATES.find(phase)]),0.,1.)
	var k := u*u*(3.-2.*u)
	var z := lift_xz.y
	lift_y = deck_y
	var plane_y := deck_y
	match phase:
		"overview":
			lift_y = hangar_y; plane_y = hangar_y; z = PARK_Z
		"hangar_board":
			lift_y = hangar_y; plane_y = hangar_y; z = lerpf(PARK_Z,lift_xz.y,k)
		"raise":
			lift_y = lerpf(hangar_y,deck_y,k); plane_y = lift_y
		"park":
			z = lerpf(lift_xz.y,PARK_Z,k)
		"parked":
			z = PARK_Z
		"return":
			z = lerpf(PARK_Z,lift_xz.y,k)
		"lower":
			lift_y = lerpf(deck_y,hangar_y,k); plane_y = lift_y
		"store":
			lift_y = hangar_y; plane_y = hangar_y; z = lerpf(lift_xz.y,PARK_Z,k)
		"done":
			lift_y = hangar_y; plane_y = hangar_y; z = PARK_Z
	airplane = Vector3(lift_xz.x,plane_y,z)
