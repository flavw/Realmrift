extends Control

const SKULL=preload("res://assets/ui/necrotic-icon.svg")

var kind := "cone"
var origin := Vector2.ZERO
var destination := Vector2.ZERO
var half_width := 100.0
var edge_left := Vector2.ZERO
var edge_right := Vector2.ZERO
var palette := "fire"
var progress := 0.0:
 set(value):
  progress=value
  queue_redraw()

func configure_cone(source: Vector2,targets: Array,style: String) -> void:
 kind="cone";origin=source;palette=style
 destination=Vector2.ZERO
 for rect: Rect2 in targets:destination+=rect.get_center()
 destination/=maxi(1,targets.size())
 var bounds: Rect2=targets[0]
 for rect: Rect2 in targets:bounds=bounds.merge(rect)
 var end_y: float=bounds.end.y if destination.y>=origin.y else bounds.position.y
 var left:=INF
 var right:=-INF
 for rect: Rect2 in targets:
  var offset_y: float=rect.get_center().y-origin.y
  var ratio: float=(end_y-origin.y)/offset_y if absf(offset_y)>20.0 else 1.0
  left=minf(left,origin.x+(rect.get_center().x-rect.size.x*0.4-origin.x)*ratio)
  right=maxf(right,origin.x+(rect.get_center().x+rect.size.x*0.4-origin.x)*ratio)
 edge_left=Vector2(left,end_y);edge_right=Vector2(right,end_y)
 destination=(edge_left+edge_right)*0.5
 half_width=edge_left.distance_to(edge_right)*0.5
 mouse_filter=Control.MOUSE_FILTER_IGNORE

func configure_arrow(source: Vector2,target: Vector2) -> void:
 kind="arrow";origin=source;destination=target
 mouse_filter=Control.MOUSE_FILTER_IGNORE

func configure_bolt(source: Vector2,target: Vector2,style: String) -> void:
 kind="bolt";origin=source;destination=target;palette=style
 mouse_filter=Control.MOUSE_FILTER_IGNORE

func _draw() -> void:
 if kind=="arrow":draw_arrow();return
 if kind=="bolt":draw_bolt();return
 if origin.is_equal_approx(destination):return
 var color:=Color("ff6b20") if palette=="fire" else Color("a5f239") if palette=="acid" else Color("58c887")
 var core:=Color("fff1aa") if palette=="fire" else Color("e3ff9b") if palette=="acid" else Color("bd86ed")
 var fade: float=sin(progress*PI)
 var reach:=minf(1.0,progress/0.48)
 if reach<0.01 or fade<0.001:return
 var direction: Vector2=(destination-origin).normalized()
 var normal:=direction.orthogonal()
 for layer in range(5):
  var scale: float=1.0-float(layer)*0.14
  var left: Vector2=origin.lerp(destination.lerp(edge_left,scale),reach)
  var right: Vector2=origin.lerp(destination.lerp(edge_right,scale),reach)
  var points:=PackedVector2Array([origin,left,right])
  var tint: Color=color.lerp(core,float(layer)/5.0)
  var alpha: float=fade*(0.08+layer*0.025)
  draw_polygon(points,PackedColorArray([Color(tint,alpha*0.25),Color(tint,alpha),Color(tint,alpha)]))
 for i in range(46):
  var travel: float=fmod(progress*1.75+i*0.137,1.0)*reach
  var lane: float=sin(i*12.9898)
  var center:=origin.lerp(edge_left.lerp(edge_right,(lane+1.0)*0.5),travel)
  var radius: float=(5.0+float(i%5)*3.0)*(0.4+travel)*fade
  if palette=="fire":
   draw_colored_polygon(PackedVector2Array([center-normal*radius,center+direction*radius*3,center+normal*radius,center-direction*radius]),Color(color.lerp(core,float(i%3)*0.3),fade*0.7))
  else:
   draw_circle(center,radius,Color(color,fade*0.25))
   draw_arc(center,radius,0,TAU,12,Color(core if i%3==0 else color,fade*0.65),1.5,true)

func draw_bolt() -> void:
 var radiant: bool=palette=="radiant"
 var aura:=Color("fff0bf") if radiant else Color("64ed70")
 var core:=Color.WHITE if radiant else Color("c5ffaf")
 var travel:=clampf(progress/0.74,0.0,1.0)
 var head:=origin.lerp(destination,travel*travel)
 if progress>=0.74:
  var burst: float=(progress-0.74)/0.26
  var fade:=1.0-burst
  draw_circle(destination,42.0*fade+5.0,Color(aura,fade*0.16))
  draw_arc(destination,12.0+65.0*burst,0.0,TAU,40,Color(core,fade*0.83),3.0,true)
  for index in range(8):
   var ray:=Vector2.from_angle(TAU*index/8.0)
   draw_line(destination+ray*(18.0+25.0*burst),destination+ray*(34.0+50.0*burst),Color(aura,fade*0.73),2.0,true)
  return
 for index in range(7,0,-1):
  var time:=maxf(0.0,travel-float(index)*0.036)
  var position:=origin.lerp(destination,time*time)
  draw_circle(position,9.0+float(7-index)*2.0,Color(aura,0.045+float(7-index)*0.025))
 for radius in [38.0,28.0,21.0]:
  draw_circle(head,radius,Color(aura,0.09))
 if radiant:
  var direction: Vector2=(destination-origin).normalized()
  if direction.is_zero_approx():direction=Vector2.RIGHT
  var normal:=direction.orthogonal()
  draw_colored_polygon(PackedVector2Array([head+direction*27.0,head+normal*11.0,head-direction*30.0,head-normal*11.0]),core)
  draw_circle(head,9.0,core,true,-1.0,true)
 else:
  draw_circle(head,23.0,Color("0b2818"),true,-1.0,true)
  draw_texture_rect(SKULL,Rect2(head-Vector2(36,39),Vector2(72,72)),false,Color(0.48,1.0,0.46))

func draw_arrow() -> void:
 if origin.is_equal_approx(destination):return
 var direction: Vector2=(destination-origin).normalized()
 var normal:=direction.orthogonal()
 var travel:=minf(1.0,progress/0.76)
 var head:=origin.lerp(destination,travel)
 var fade:=1.0 if progress<0.76 else (1.0-progress)/0.24
 draw_line(head-direction*125,head,Color(0.85,0.73,0.5,fade*0.18),8,true)
 draw_line(head-direction*68,head-direction*12,Color(0.16,0.11,0.08,fade),7,true)
 draw_line(head-direction*68,head-direction*12,Color(0.81,0.66,0.39,fade),3,true)
 draw_colored_polygon(PackedVector2Array([head,head-direction*21+normal*7,head-direction*16,head-direction*21-normal*7]),Color(0.86,0.94,1.0,fade))
 for sign_value in [-1,1]:
  draw_colored_polygon(PackedVector2Array([head-direction*57,head-direction*72+normal*sign_value*9,head-direction*80+normal*sign_value*7,head-direction*69]),Color(0.68,0.44,0.76,fade))
 if progress>=0.76:
  var burst: float=(progress-0.76)/0.24
  for i in range(10):
   var ray:=Vector2.from_angle(TAU*i/10.0)
   draw_line(destination+ray*burst*12,destination+ray*burst*40,Color(1,0.86,0.57,1.0-burst),3,true)
