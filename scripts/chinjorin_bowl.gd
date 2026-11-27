extends Control

const PIPS := {
 1:[Vector2.ZERO],
 2:[Vector2(-1,-1),Vector2(1,1)],
 3:[Vector2(-1,-1),Vector2.ZERO,Vector2(1,1)],
 4:[Vector2(-1,-1),Vector2(1,-1),Vector2(-1,1),Vector2(1,1)],
 5:[Vector2(-1,-1),Vector2(1,-1),Vector2.ZERO,Vector2(-1,1),Vector2(1,1)],
 6:[Vector2(-1,-1),Vector2(-1,0),Vector2(-1,1),Vector2(1,-1),Vector2(1,0),Vector2(1,1)]
}
const LANDING := [Vector2(-0.23,0.05),Vector2(0.01,-0.10),Vector2(0.22,0.07)]
const ANGLES := [-0.23,0.16,-0.11]
var bowl: Texture2D
var die_face: StyleBoxFlat
var dice: Array=[]
var progress := 1.0

func _ready() -> void:
 bowl=load("res://assets/ui/chinjorin-red-bowl.webp")
 custom_minimum_size=Vector2(0,520)
 mouse_filter=MOUSE_FILTER_IGNORE
 die_face=StyleBoxFlat.new()
 die_face.bg_color=Color("f2dec0")
 die_face.border_color=Color("b39367")
 die_face.set_border_width_all(2)
 die_face.set_corner_radius_all(7)
 die_face.shadow_color=Color(0.12,0.035,0.025,0.7)
 die_face.shadow_size=4
 die_face.shadow_offset=Vector2(2,4)

func throw_dice(values: Array) -> void:
 dice=values
 update_progress(0.0)
 var tween:=create_tween()
 tween.tween_method(update_progress,0.0,1.0,0.62)
 await tween.finished

func update_progress(value: float) -> void:
 progress=value
 queue_redraw()

func _draw() -> void:
 if bowl==null:return
 var texture_size:=bowl.get_size()
 var art_size:=texture_size*minf(size.x/texture_size.x,size.y/texture_size.y)
 var center:=size*0.5
 draw_texture_rect(bowl,Rect2(center-art_size*0.5,art_size),false)
 var unit:=minf(art_size.x,art_size.y)*0.15
 var approach:=1.0-pow(1.0-progress,3.0)
 for i in range(dice.size()):
  var landing: Vector2=center+LANDING[i]*art_size
  var launch: Vector2=center+Vector2((i-1.0)*0.20,-0.57)*art_size
  var drift:=Vector2(sin(progress*TAU*2.0+i)*24.0,-absf(sin(progress*TAU*1.5))*84.0)*(1.0-progress)
  var pos:=launch.lerp(landing,approach)+drift
  draw_set_transform(pos,ANGLES[i]+(1.0-approach)*(TAU+1.6*i),Vector2.ONE)
  draw_style_box(die_face,Rect2(Vector2.ONE*(-unit*0.5),Vector2.ONE*unit))
  var face: int=dice[i] if progress>=0.88 else 1+(int(progress*28)+i*3)%6
  for pip in PIPS[face]:
   draw_circle(pip*unit*0.235,unit*0.065,Color("47241c"),true,-1.0,true)
 draw_set_transform(Vector2.ZERO)
