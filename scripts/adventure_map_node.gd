extends Button

var caption: Control

func _has_point(point: Vector2) -> bool:
 return point.distance_to(size*0.5)<=size.x*0.5 or (caption!=null and caption.get_rect().has_point(point))
