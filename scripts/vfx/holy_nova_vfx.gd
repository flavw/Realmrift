extends Node2D

var reach: float
var field_area: Rect2
var progress := 0.0:
 set(value):
  progress=value
  queue_redraw()

func configure(origin: Vector2,viewport_size: Vector2) -> void:
 position=origin
 field_area=Rect2(-origin,viewport_size)
 var far_corner:=Vector2(maxf(origin.x,viewport_size.x-origin.x),maxf(origin.y,viewport_size.y-origin.y))
 reach=far_corner.length()

func _draw() -> void:
 var fade:=1.0-progress
 var radius:=lerpf(12.0,reach,progress)
 var flash:=pow(fade,5.0)
 var glow:=fade*fade
 draw_rect(field_area,Color(1.0,0.86,0.56,0.46*pow(fade,1.55)))
 draw_rect(field_area,Color(1.0,0.98,0.89,0.20*flash))
 for layer in range(4):
  var halo_radius:=lerpf(38.0,92.0,progress)+26.0*layer
  draw_circle(Vector2.ZERO,halo_radius,Color(1.0,0.64+0.035*layer,0.14,glow*0.095),true,-1.0,true)
 draw_circle(Vector2.ZERO,lerpf(14.0,48.0,progress),Color(1.0,0.92,0.60,flash*0.85),true,-1.0,true)
 draw_arc(Vector2.ZERO,radius,0,TAU,128,Color(1.0,0.57,0.12,fade*0.09),60.0,true)
 draw_arc(Vector2.ZERO,radius,0,TAU,128,Color(1.0,0.70,0.20,fade*0.23),34.0,true)
 draw_arc(Vector2.ZERO,radius,0,TAU,128,Color(1.0,0.80,0.30,fade*0.52),13.0,true)
 draw_arc(Vector2.ZERO,radius,0,TAU,128,Color(1.0,0.94,0.63,fade),3.5,true)
 if radius>55.0:
  draw_arc(Vector2.ZERO,radius-43.0,0,TAU,128,Color(1.0,0.87,0.54,fade*0.42),2.0,true)
 for i in range(24):
  var direction:=Vector2.from_angle(TAU*float(i)/24.0+sin(float(i)*2.1)*0.11)
  var spark:=direction*radius*(0.64+0.30*float(i%5)/4.0)
  draw_line(spark-direction*15.0*fade,spark,Color(1.0,0.89,0.58,fade*0.65),2.0,true)
  draw_circle(spark,2.5*fade,Color(1.0,0.97,0.76,fade),true,-1.0,true)
