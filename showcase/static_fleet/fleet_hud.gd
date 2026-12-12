extends Node2D
## Screen-space type remains horizontal while all marks take positions from the
## same orthographic camera; the scale bar is projected from a 100 m world line.
const DATA := preload("res://showcase/static_fleet/fleet_catalog.gd")
const NAVY := Color("#102533")
const ICE := Color("#ecf5f6")
const LIGHT := Color("#b4cdda")
const MUTED := Color("#8eabb9")
const BLUE := Color("#b0dcf2")
const GOLD := Color("#f0cca5")
const TYPE_SHORT := {"carrier":"航母","battleship":"战列舰","cruiser":"巡洋舰","escort":"驱逐 / 护航","other":"待分类"}

var display: Node3D
var _font: Font
var _px_per_m: float = 1.0

func _ready() -> void:
	_font = ThemeDB.fallback_font

func _draw() -> void:
	if display == null or _font == null:
		return
	var vp: Vector2 = get_viewport_rect().size
	_px_per_m = _at(1.0,0.0).distance_to(_at(0.0,0.0))
	draw_rect(Rect2(0,0,vp.x,54),NAVY)
	draw_line(Vector2(0,54),Vector2(vp.x,54),Color("#6f9db0"),1.0)
	var header_px: int = clampi(int(vp.x*.016),16,32)
	draw_string(_font, Vector2(28,35),"太平洋舰队  /  静态舰艇图鉴",HORIZONTAL_ALIGNMENT_LEFT,-1,header_px,ICE)
	var count: int = display.measured.size()
	if display.country_ranges.has(display.side_filter):
		count = display.country_ranges[display.side_filter].count
	var subtitle := "%d 艘舰船   |   正投影 · 同一米制比例" % count
	var mini: int = clampi(int(vp.x*.01),11,19)
	if vp.x >= 740.0:
		var w: float = _font.get_string_size(subtitle,HORIZONTAL_ALIGNMENT_LEFT,-1,mini).x
		draw_string(_font, Vector2(vp.x-w-30.0,34),subtitle,HORIZONTAL_ALIGNMENT_LEFT,-1,mini,LIGHT)
	if not display.built:
		draw_string(_font, vp*.5 + Vector2(-80,0),"正在组装舰艇外观…",HORIZONTAL_ALIGNMENT_LEFT,-1,16,ICE)
		return
	var side: String = display.side_filter
	var left: float = -display.chart_width()*.5+41.
	for country: String in DATA.COUNTRIES:
		if not display.country_ranges.has(country) or (side != "all" and side != country):
			continue
		var span: Dictionary = display.country_ranges[country]
		var z: float = float(span.first)
		var pos: Vector2 = _at(left,z)
		var accent: Color = BLUE if country=="us" else GOLD
		var mark_size: int = clampi(roundi(_px_per_m*17.0),12,27)
		draw_line(_at(left,z+10.0),_at(-left,z+10.0),Color(accent,.53),1.0,true)
		draw_string(_font,pos,"%s   %s   ·   %d 艘" % [DATA.COUNTRY_EN[country],DATA.COUNTRY_NAMES[country],span.count],HORIZONTAL_ALIGNMENT_LEFT,-1,mark_size,accent)
	for row: Dictionary in display.rows:
		if side != "all" and side != row.country:
			continue
		_draw_row(row)
	_draw_scale(vp)

func _draw_row(row: Dictionary) -> void:
	var z: float = float(row.z)
	var stripe: Color = Color("#95b6c7")
	var type_font: int = clampi(roundi(_px_per_m*9.5),8,16)
	var left: float = -display.chart_width()*.5+41.
	if row.first_of_type and _px_per_m>.48:
		draw_string(_font,_at(left,z+3.0),TYPE_SHORT[row.type],HORIZONTAL_ALIGNMENT_LEFT,-1,type_font,stripe)
		draw_line(_at(left,z-30),_at(left,z+25),Color(stripe,.58),1.0,true)
	for item: Dictionary in row.models:
		var m: Dictionary = item.measurement
		var center: float = float(item.x)
		var tag: String = str(m.label)
		var font_size: int = clampi(roundi(_px_per_m*13.0),9,23)
		var limit: float = 285.0*_px_per_m
		while font_size > 8 and _font.get_string_size(tag,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x > limit:
			font_size -= 1
		if _px_per_m<.19: continue
		var anchor := _at(center,z+24.)+Vector2(0,font_size)
		if _font.get_string_size(tag,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x>limit:
			tag = tag.split(" · ")[0]
		_centered(anchor,tag,font_size,ICE)
		if _px_per_m<.46: continue
		var sub: int = clampi(roundi(_px_per_m*9.4),8,15)
		var status: String = " · 待核" if m.status == "review_length" else ""
		_centered(anchor+Vector2(0,sub+3),"%.1f m%s" % [m.hull_length_m,status],sub,LIGHT if status.is_empty() else GOLD)

func _draw_scale(vp: Vector2) -> void:
	var h: float = 53.0
	draw_rect(Rect2(0,vp.y-h,vp.x,h),NAVY)
	draw_line(Vector2(0,vp.y-h),Vector2(vp.x,vp.y-h),Color("#6f9db0"),1.0)
	var origin: Vector2 = Vector2(33,vp.y-21.0)
	var step: float = _px_per_m*50.0
	draw_line(origin,origin+Vector2(step*2.0,0),ICE,2.0,true)
	for j: int in range(3):
		var p: Vector2 = origin+Vector2(j*step,0)
		draw_line(p+Vector2.UP*6,p+Vector2.DOWN*3,ICE,1.0,true)
		var title: String = "100 米" if j==2 else str(j*50)
		draw_string(_font,p+Vector2(0,-9),title,HORIZONTAL_ALIGNMENT_LEFT,-1,11,ICE)
	if vp.x >= 740.0:
		var label: String = "0 全部    1 美国    2 日本    3 德国    V 视角     ·     尺寸为模型舰壳实测值"
		var pix: int = clampi(int(vp.x*.009),10,17)
		var offset: float = _font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,pix).x
		draw_string(_font,Vector2(vp.x-offset-30.0,vp.y-19.0),label,HORIZONTAL_ALIGNMENT_LEFT,-1,pix,LIGHT)

func _at(x: float, z: float) -> Vector2:
	var camera: Camera3D = display.chart_camera()
	return camera.unproject_position(Vector3(x,0,z)) if camera != null else Vector2.ZERO

func _centered(anchor: Vector2, value: String, px: int, tint: Color) -> void:
	var size: float = _font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
	draw_string(_font,anchor-Vector2(size*.5,0),value,HORIZONTAL_ALIGNMENT_LEFT,-1,px,tint)
