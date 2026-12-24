extends Node2D

const BAND := 84.0
const SEGMENTS := 48
var area: Rect2
var toward_enemy := -1.0
var progress := 0.0:
 set(value):
  progress=value
  queue_redraw()

func configure(bounds: Rect2,side: int) -> void:
 area=bounds
 toward_enemy=-1.0 if side==0 else 1.0

func crossing(y: float) -> float:
 var distance: float=area.end.y-y if toward_enemy<0.0 else y-area.position.y
 return clampf((distance+BAND)/(area.size.y+BAND*2.0),0.0,1.0)

func _draw() -> void:
 var opacity:=smoothstep(0.0,0.11,progress)*(1.0-smoothstep(0.83,1.0,progress))
 if opacity<=0.0:return
 var start: float=area.end.y+BAND if toward_enemy<0.0 else area.position.y-BAND
 var crest_y:=start+toward_enemy*(area.size.y+BAND*2.0)*progress
 var crest:=PackedVector2Array()
 var trail:=PackedVector2Array()
 for segment in range(SEGMENTS+1):
  var fraction:=float(segment)/SEGMENTS
  var x:=area.position.x+area.size.x*fraction
  var crest_offset:=sin(fraction*TAU*2.0-progress*9.0)*17.0+sin(fraction*TAU*4.0+progress*8.0)*9.0
  var point:=Vector2(x,crest_y+crest_offset)
  crest.append(point)
  trail.append(point-Vector2(0.0,toward_enemy*(BAND+sin(fraction*TAU*3.0)*15.0)))
 var bright:=Color(0.15,0.78,0.54,0.39*opacity)
 var dusk:=Color(0.10,0.05,0.19,0.0)
 var colors:=PackedColorArray([bright,bright,dusk,dusk])
 for index in range(SEGMENTS):
  draw_polygon(PackedVector2Array([crest[index],crest[index+1],trail[index+1],trail[index]]),colors)
 draw_polyline(crest,Color(0.23,0.84,0.61,0.19*opacity),34.0,true)
 draw_polyline(crest,Color(0.32,0.95,0.72,0.42*opacity),12.0,true)
 draw_polyline(crest,Color(0.73,1.0,0.87,0.80*opacity),3.0,true)
 for index in range(1,SEGMENTS,2):
  var drift:=fposmod(progress*2.2+float(index)*0.137,1.0)
  var mote:=crest[index].lerp(trail[index],drift)
  mote.x+=sin(progress*11.0+float(index))*18.0*drift
  draw_circle(mote,2.0+float(index%4)*0.8,Color(0.50,1.0,0.72,opacity*(1.0-drift)*0.78),true,-1.0,true)
