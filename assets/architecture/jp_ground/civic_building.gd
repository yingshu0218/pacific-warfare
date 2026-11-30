@tool
extends "res://assets/architecture/jp_ground/timber_building.gd"
## Decorative shells for fictional civil buildings. No interiors or operations.

@export_enum("house", "clinic", "fire_station", "warehouse") var civic_kind: int = 0

var cream := _paint("c8baa0", .9)
var blue := _paint("4b6a6b", .90)
var brick := _paint("914f43", .96)
var brick_shadow := _paint("743c35", .96)
var oxidized := _paint("753c36", .90)
var iron := _paint("495652", .92)
var copper := _paint("51736a", .91)

func _ready() -> void:
	var outer := Node3D.new()
	outer.name = "Exterior"
	add_child(outer)
	match civic_kind:
		0: _house(outer)
		1: _clinic(outer)
		2: _fire_station(outer)
		3: _brick_warehouse(outer)


func _house(host: Node3D) -> void:
	_block(host, "StoneFooting", Vector3(0, .16, 0), Vector3(7.36, .32, 5.34), stone)
	_block(host, "HouseTimberCore", Vector3(0, 1.41, 0), Vector3(7.12, 2.24, 5.04), faded)
	_block(host, "PaleFrontInfill", Vector3(.90, 1.72, -2.532), Vector3(4.92, 1.47, .095), plaster)
	_block(host, "FrontEarthPlasterPanel", Vector3(-2.33, 1.70, -2.535), Vector3(1.44, 1.54, .095), cream)
	for x: float in [-3.35, -1.47, .56, 2.27, 3.40]:
		_block(host, "FacadePost", Vector3(x, 1.46, -2.607), Vector3(.078, 2.19, .095), timber)
	_block(host, "EntryJamb", Vector3(-.66, 1.29, -2.62), Vector3(1.38, 1.93, .10), timber)
	_block(host, "EntryInset", Vector3(-.66, 1.26, -2.689), Vector3(1.14, 1.73, .10), faded)
	_block(host, "StoneEntryStep", Vector3(-.66, .125, -2.76), Vector3(1.60, .25, .67), stone)
	for x: float in [-2.43, 1.29, 2.60]:
		_window(host, "StreetLattice", Vector3(x, 1.65, -2.621), 1.02, .97)
	for x: float in [-2.34, -.78, 1.8]:
		_window(host, "GardenWindow", Vector3(x, 1.67, 2.55), 1.10, 1.00, 1.)
	_roof(host, "DomesticTileRoof", 0., 0., 2.49, 3.88, 2.90, 1.02, .89, .64)
	_roof(host, "EntryEaves", -.54, -2.65, 2.15, 1.89, .60, .24, .33, .58)
	_block(host, "GardenLeanTo", Vector3(2.46, .93, 3.14), Vector3(2.16, 1.86, 1.44), faded)
	_roof(host, "GardenLeanToCover", 2.46, 3.14, 1.83, 1.26, .89, .29, .34, .52)


func _clinic(host: Node3D) -> void:
	_block(host, "ClinicMasonryFooting", Vector3(0, .25, 0), Vector3(10.50, .50, 6.30), stone)
	_block(host, "ClinicPaleCladding", Vector3(0, 1.78, 0), Vector3(10.16, 2.73, 5.98), cream)
	for y: float in [.67, .90, 1.13, 1.36, 1.59, 1.82, 2.05, 2.28, 2.51, 2.74]:
		_block(host, "ClapboardLapFront", Vector3(0, y, -3.), Vector3(10.10, .023, .028), plaster)
	for x: float in [-3.84, -2.19, 2.19, 3.84]:
		_window(host, "TallWaitingRoomWindow", Vector3(x, 1.95, -3.04), 1.16, 1.37)
		_window(host, "RearLightWindow", Vector3(x, 1.88, 3.04), 1.12, 1.20, 1.)
	for x: float in [-4.97, 4.97]:
		_block(host, "ContrastingCornerTrim", Vector3(x, 1.8, -3.034), Vector3(.16, 2.68, .12), blue)
	_block(host, "EntranceDoor", Vector3(0, 1.50, -3.053), Vector3(1.39, 2.20, .14), blue)
	_block(host, "RaisedEntryPorch", Vector3(0, .245, -3.45), Vector3(2.60, .49, .90), stone)
	_block(host, "ClinicStep", Vector3(0, .106, -4.01), Vector3(2.37, .212, .38), stone)
	for x: float in [-1.19, 1.19]:
		_block(host, "EntryColumn", Vector3(x, 1.69, -3.75), Vector3(.145, 2.41, .145), blue)
	_block(host, "ClinicPlaque", Vector3(0, 2.78, -3.86), Vector3(1.40, .37, .095), blue)
	_block(host, "ClinicNameplateLine", Vector3(0, 2.78, -3.919), Vector3(.69, .062, .036), cream)
	_roof(host, "ClinicHippedMainRoof", 0., 0., 3.10, 5.45, 3.26, .97, 1.0, .72)
	_roof(host, "ClinicEntryCanopy", 0., -3.44, 2.89, 1.47, .62, .31, .40, .60)
	_block(host, "VentPilaster", Vector3(3.51, 3.83, .0), Vector3(.57, .61, .43), brick)
	_block(host, "VentCap", Vector3(3.51, 4.15, 0.), Vector3(.70, .09, .57), iron)


func _fire_station(host: Node3D) -> void:
	_block(host, "StationConcreteFooting", Vector3(0, .19, 0), Vector3(9.16, .38, 6.56), stone)
	_block(host, "StationCladShell", Vector3(0, 1.85, 0), Vector3(8.88, 3.04, 6.21), plaster)
	_block(host, "WainscotFront", Vector3(0, .65, -3.125), Vector3(8.87, .62, .061), brick_shadow)
	_block(host, "ClosedFireBayDoors", Vector3(-1.63, 1.64, -3.189), Vector3(4.45, 2.50, .141), oxidized)
	for x: float in [-3.73, -3.13, -2.51, -1.89, -1.27, -.65, -.03, .52]:
		_block(host, "VerticalDoorRail", Vector3(x, 1.63, -3.273), Vector3(.052, 2.44, .045), brick_shadow)
	_block(host, "BayOverdoorLintel", Vector3(-1.63, 2.93, -3.25), Vector3(4.66, .17, .255), timber)
	_block(host, "FireBayApron", Vector3(-1.63, .072, -3.73), Vector3(4.85, .144, 1.28), stone)
	_window(host, "StationOfficeWindow", Vector3(2.76, 1.90, -3.183), 1.44, 1.22)
	_window(host, "StationBackWindow", Vector3(-2.37, 1.91, 3.14), 1.52, 1.24, 1.)
	_roof(host, "FireStationMainRoof", 0., 0., 3.34, 4.81, 3.42, .94, .96, .71)
	_block(host, "TallBellTower", Vector3(2.78, 3.21, 1.44), Vector3(1.83, 5.72, 1.85), faded)
	_block(host, "BellTowerHorizontalBand", Vector3(2.78, 4.44, 1.44), Vector3(1.94, .16, 1.96), timber)
	_block(host, "BellTowerFaceRecess", Vector3(2.78, 5.45, .482), Vector3(1.23, .82, .055), recess)
	for i: int in 5:
		_block(host, "BelfryLouver", Vector3(2.78, 5.12 + .162 * i, .443), Vector3(1.20, .061, .062), timber)
	_roof(host, "BellTowerCrown", 2.78, 1.44, 6.04, 1.16, 1.17, .63, .82, .43)


func _arch(host: Node3D, label: String, x: float, base: float, z: float,
		radius: float, straight: float, mat: Material) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	_quad(surface, Vector3(x - radius, base, z), Vector3(x + radius, base, z),
			Vector3(x + radius, base + straight, z), Vector3(x - radius, base + straight, z))
	var center := Vector3(x, base + straight, z)
	for i: int in 12:
		var a: float = PI * i / 12.0
		var b: float = PI * (i + 1) / 12.0
		_triangle(surface, center, center + Vector3(cos(a), sin(a), 0.) * radius,
				center + Vector3(cos(b), sin(b), 0.) * radius)
	_surface(host, label, surface, mat)


func _brick_warehouse(host: Node3D) -> void:
	_block(host, "HarbourStonePlinth", Vector3(0, .30, 0), Vector3(29.10, .60, 10.86), stone)
	_block(host, "RedBrickWarehouseShell", Vector3(0, 2.91, 0), Vector3(28.80, 4.76, 10.56), brick)
	for y: float in [.72, 2.91, 5.15]:
		_block(host, "BrickStringCourseFront", Vector3(0, y, -5.301), Vector3(28.96, .14, .14), brick_shadow)
		_block(host, "BrickStringCourseRear", Vector3(0, y, 5.301), Vector3(28.96, .14, .14), brick_shadow)
	for x: float in [-14.20, -11.30, -7.56, -3.78, 0., 3.78, 7.56, 11.30, 14.20]:
		_block(host, "FrontBrickPier", Vector3(x, 2.89, -5.36), Vector3(.26, 4.59, .23), brick_shadow)
		_block(host, "RearBrickPier", Vector3(x, 2.89, 5.36), Vector3(.26, 4.59, .23), brick_shadow)
	for x: float in [-12.75, -9.43, -5.65, -1.91, 1.91, 5.65, 9.43, 12.75]:
		for side: float in [-1., 1.]:
			var z: float = side * 5.45
			_arch(host, "BrickWindowTrim", x, 3.32, z, .59, .60, brick_shadow)
			_arch(host, "DeepWarehouseWindow", x, 3.37, z + .015 * side, .48, .55, glass)
			_block(host, "WarehouseWindowSill", Vector3(x, 3.31, z), Vector3(1.22, .088, .19), stone)
	for x: float in [-9.43, -1.91, 5.65, 12.77]:
		_arch(host, "LoadingDoorBrickArch", x, .58, -5.46, 1.17, 1.32, brick_shadow)
		_arch(host, "ClosedLoadingDoor", x, .62, -5.475, .99, 1.29, iron)
		_block(host, "LoadingStep", Vector3(x, .15, -5.66), Vector3(2.38, .30, .71), stone)
		_block(host, "LoadingDoorJoin", Vector3(x, 1.49, -5.52), Vector3(.095, 1.71, .08), timber)
	for side: float in [-1., 1.]:
		_block(host, "FacingEndBrickPanel", Vector3(side * 14.44, 2.90, 0), Vector3(.17, 4.59, 10.56), brick_shadow)
		for z: float in [-3.85, 0., 3.85]:
			_block(host, "EndBrickRecess", Vector3(side * 14.55, 3.56, z), Vector3(.08, 1.01, 1.12), glass)
	_roof(host, "PortWarehouseLongRoof", 0., 0., 5.25, 15.02, 5.71, 2.50, 1.09, 1.05)
	for x: float in [-8.63, 0., 8.63]:
		_block(host, "RoofVentHousing", Vector3(x, 7.88, 0.), Vector3(2.08, .64, .82), iron)
		_block(host, "RoofVentCopperCap", Vector3(x, 8.21, 0.), Vector3(2.23, .12, .95), copper)
