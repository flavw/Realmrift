extends Control
signal route_selected(at: int,index: int)
const Match=preload("res://scripts/core/match.gd")
const MapTexture=preload("res://assets/ui/adventure-world-map-expanded.webp")
const MAP_SIZE=Vector2(3240,1080)
const START_POINT=Vector2(0.053,0.39)
const WASTES_START=Vector2(0.039,0.53)
const WASTES_POINTS=[Vector2(0.09,0.66),Vector2(0.147,0.39),Vector2(0.19,0.27),Vector2(0.235,0.53),Vector2(0.273,0.33),Vector2(0.318,0.56),Vector2(0.415,0.66),Vector2(0.495,0.66),Vector2(0.555,0.46),Vector2(0.605,0.58),Vector2(0.640,0.29),Vector2(0.688,0.57),Vector2(0.742,0.66),Vector2(0.802,0.5),Vector2(0.875,0.58),Vector2(0.949,0.32)]
const WASTES_BRANCH_POINTS={1:[Vector2(0.148,0.77)],2:[Vector2(0.19,0.73)],5:[Vector2(0.318,0.25)],6:[Vector2(0.415,0.26)],7:[Vector2(0.495,0.26)],11:[Vector2(0.688,0.25)],14:[Vector2(0.868,0.28)]}
const TRAVELED_PATH=Color("f5d266")
const FUTURE_PATH=Color("83dba3")
const CLOSED_PATH=Color(0.62,0.69,0.64,0.35)
const STAGE_X=[0.096,0.132,0.195,0.315,0.375,0.46,0.55,0.635,0.705,0.765,0.83,0.9,0.925]
const STAGE_Y=[[0.37],[0.21,0.60],[0.44,0.79,0.35],[0.65,0.35],[0.26,0.75],[0.44,0.21,0.65,0.88,0.76],[0.32,0.65],[0.84,0.56,0.28],[0.44,0.62],[0.45,0.77],[0.46],[0.23,0.67],[0.50]]
const Names=preload("res://scripts/core/faction_names.gd")
const State=preload("res://scripts/adventure/adventure_state.gd")
var run
func configure(state) -> void:
	run=state
	run.ensure_routes()
	custom_minimum_size=MAP_SIZE
	var backdrop:=TextureRect.new()
	backdrop.name="AdventureMapBackdrop"
	backdrop.texture=load("res://assets/ui/adventure-wastes-map.webp") if run.is_wastes() else MapTexture
	backdrop.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	backdrop.stretch_mode=TextureRect.STRETCH_SCALE
	backdrop.mouse_filter=Control.MOUSE_FILTER_IGNORE
	backdrop.show_behind_parent=true
	var reveal:=ShaderMaterial.new()
	reveal.shader=preload("res://scripts/shaders/adventure_map_reveal.gdshader")
	reveal.set_shader_parameter("revealed_until",reveal_progress())
	backdrop.material=reveal
	add_child(backdrop)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var start:=TextureRect.new()
	start.name="AdventureStart"
	start.texture=preload("res://assets/ui/adventure-start-icon.svg")
	start.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	start.size=Vector2(74,74)
	start.position=start_point()-start.size*0.5
	start.mouse_filter=Control.MOUSE_FILTER_PASS
	start.tooltip_text=GameLocale.text("Wastes Camp · starting point") if run.is_wastes() else GameLocale.text("Vale Village · starting point")
	add_child(start)
	for at in range(run.route_rows.size()):
		for branch in range(run.route_rows[at].size()):
			var data: Dictionary=run.route_rows[at][branch]
			var b:=preload("res://scripts/adventure/adventure_map_node.gd").new()
			b.name="Route_%d_%d" % [at,branch]
			b.position=node_center(at,branch)-Vector2(50,50);b.size=Vector2(100,100)
			for style in ["normal","hover","pressed","disabled","focus"]:b.add_theme_stylebox_override(style,StyleBoxEmpty.new())
			var shop_reopen: bool=data.kind=="shop" and run.can_reopen_shop(at,branch)
			var available: bool=at==run.step and run.route_available(branch)
			b.disabled=not (available or shop_reopen)
			b.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND if not b.disabled else Control.CURSOR_ARROW
			b.pressed.connect(func():
				if not get_parent().get("drag_moved"):route_selected.emit(at,branch))
			add_child(b)
			var art:=TextureRect.new();art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;art.mouse_filter=Control.MOUSE_FILTER_IGNORE
			var special: String={"bridge":"res://assets/ui/adventure-bridge.webp","fortune":"res://assets/ui/fortune-icon.svg","treasure":"res://assets/ui/adventure-treasure-icon.svg","healer":"res://assets/ui/adventure-healer-icon.svg","power_event":"res://assets/ui/adventure-power-sanctuary.webp","chest":"res://assets/ui/adventure-chest.webp","item":"res://assets/ui/adventure-items.webp"}.get(data.kind,"")
			if data.kind=="shop":special=run.expedition_merchant(at).art
			if run.is_wastes() and data.kind=="healer":special=run.expedition_healer(at).art
			if run.is_wastes() and data.kind=="power_event":special=""
			if data.kind=="wastes_salvage":special="res://assets/ui/adventure-wastes-salvage.webp"
			if data.kind=="chinjorin":special="res://assets/ui/adventure-wastes-gambler.webp"
			if data.kind=="sandstorm":special="res://assets/ui/adventure-wastes-sandstorm.webp"
			if data.kind=="sun_altar":special="res://assets/ui/adventure-wastes-altar.webp"
			art.texture=load(special) if not special.is_empty() else Match.CARD_DATA[data.portrait].artwork
			var material:=ShaderMaterial.new();material.shader=preload("res://scripts/shaders/adventure_node.gdshader")
			if not special.is_empty():material.set_shader_parameter("crop",Vector2.ONE);material.set_shader_parameter("focus",Vector2(0.5,0.5))
			if data.kind=="chest":material.set_shader_parameter("crop",Vector2(0.42,0.58));material.set_shader_parameter("focus",Vector2(0.40,0.49))
			if data.kind=="bridge":material.set_shader_parameter("crop",Vector2(0.5,0.75));material.set_shader_parameter("focus",Vector2(0.69,0.5))
			if data.kind=="river":material.set_shader_parameter("crop",Vector2(0.50,0.32));material.set_shader_parameter("focus",Vector2(0.65,0.27))
			if data.kind=="raiders":material.set_shader_parameter("crop",Vector2(0.50,0.42));material.set_shader_parameter("focus",Vector2(0.5,0.28))
			if data.kind=="shop":
				var merchant_info: Dictionary=run.expedition_merchant(at)
				material.set_shader_parameter("crop",merchant_info.get("crop",Vector2(0.34,0.51)));material.set_shader_parameter("focus",merchant_info.get("focus",Vector2(0.50,0.33)))
			if run.is_wastes() and data.kind=="healer":
				var healer_info: Dictionary=run.expedition_healer(at)
				material.set_shader_parameter("crop",healer_info.crop);material.set_shader_parameter("focus",healer_info.focus)
			if data.kind=="wastes_salvage":material.set_shader_parameter("crop",Vector2(0.32,0.54))
			if data.kind=="chinjorin":material.set_shader_parameter("crop",Vector2(0.30,0.53));material.set_shader_parameter("focus",Vector2(0.5,0.36))
			if data.kind=="sandstorm":material.set_shader_parameter("crop",Vector2(0.68,0.95));material.set_shader_parameter("focus",Vector2(0.55,0.5))
			if data.kind=="sun_altar":material.set_shader_parameter("crop",Vector2(0.75,0.95));material.set_shader_parameter("focus",Vector2(0.5,0.5))
			material.set_shader_parameter("rim",Color("f5ca68") if not b.disabled else Color("bd6558") if data.kind=="boss" else Color("76b89b") if data.kind not in ["combat","boss"] else Color("8e9aa4"))
			art.material=material;b.add_child(art)
			if at!=run.step:art.modulate=Color(0.8,0.82,0.85) if at>run.step else Color(0.65,0.65,0.65)
			if at<run.step and run.chosen_routes.get(at,-1)==branch:art.modulate=Color.WHITE
			if not b.disabled:
				b.mouse_entered.connect(func():material.set_shader_parameter("highlight",true))
				b.mouse_exited.connect(func():material.set_shader_parameter("highlight",b.has_focus()))
				b.focus_entered.connect(func():material.set_shader_parameter("highlight",true))
				b.focus_exited.connect(func():material.set_shader_parameter("highlight",b.get_local_mouse_position().distance_to(b.size*0.5)<b.size.x*0.5))
			var label:=Label.new();label.position=Vector2(-32,104);label.size=Vector2(164,52);label.mouse_filter=Control.MOUSE_FILTER_IGNORE;label.add_theme_font_size_override("font_size",18);label.max_lines_visible=2;label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS;label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
			var title: String={"farm":GameLocale.text("Farm"),"item":"Item","bridge":GameLocale.text("Bandit Bridge"),"river":GameLocale.text("River Ford"),"spell_clearing":GameLocale.text("Glade of Whispers"),"fortune":GameLocale.text("Fortune or Setback"),"chest":GameLocale.text("Mysterious Chest"),"healer":GameLocale.text("Healer"),"treasure":GameLocale.text("Treasure"),"power_event":GameLocale.text("Power")}.get(data.kind,"")
			if data.kind in ["combat","boss"]:title=GameLocale.text("Black Dragon · final boss") if data.kind=="boss" else GameLocale.text("Duel · ")+Names.name_for(data.faction)
			if data.kind=="shop":title=GameLocale.text("Merchant · ")+GameLocale.text(run.expedition_merchant(at).name)
			if run.is_wastes() and data.kind=="healer":title=GameLocale.text(run.expedition_healer(at).name)
			title=GameLocale.text(data.get("title",title))
			if data.get("preparation",false):title=GameLocale.text("Reinforcement · ")+title
			label.add_theme_color_override("font_color",Color("fff4de"));label.add_theme_color_override("font_shadow_color",Color.BLACK);label.add_theme_constant_override("shadow_offset_x",1);label.add_theme_constant_override("shadow_offset_y",2);label.add_theme_constant_override("outline_size",3);label.add_theme_color_override("font_outline_color",Color("172028"))
			label.text=title
			if data.kind=="shop":
				var caption_column:=VBoxContainer.new()
				caption_column.position=Vector2(-58,104)
				caption_column.size.x=216
				caption_column.mouse_filter=Control.MOUSE_FILTER_IGNORE
				caption_column.add_theme_constant_override("separation",2)
				b.add_child(caption_column)
				b.caption=caption_column
				var name_row:=HBoxContainer.new()
				name_row.alignment=BoxContainer.ALIGNMENT_CENTER
				name_row.mouse_filter=Control.MOUSE_FILTER_IGNORE
				caption_column.add_child(name_row)
				var icon:=TextureRect.new()
				icon.texture=preload("res://assets/ui/adventure-merchant-icon.svg")
				icon.custom_minimum_size=Vector2(20,20)
				icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
				icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				icon.mouse_filter=Control.MOUSE_FILTER_IGNORE
				name_row.add_child(icon)
				var role:=label.duplicate() as Label
				role.text=GameLocale.text("Merchant")
				role.autowrap_mode=TextServer.AUTOWRAP_OFF
				role.text_overrun_behavior=TextServer.OVERRUN_NO_TRIMMING
				name_row.add_child(role)
				label.text=GameLocale.text(run.expedition_merchant(at).name)
				label.autowrap_mode=TextServer.AUTOWRAP_OFF
				caption_column.add_child(label)
			else:
				b.add_child(label)
				b.caption=label
			b.caption.name="RouteCaption"
			b.tooltip_text=title
			if shop_reopen:b.tooltip_text+=GameLocale.text(" · return to the shop")
			elif at<run.step:
				if run.chosen_routes.get(at,branch)==branch:b.tooltip_text+=GameLocale.text(" · completed")
				else:b.tooltip_text+=GameLocale.text(" · another route was chosen at this stage")
			elif at>run.step:b.tooltip_text+=GameLocale.text(" · upcoming route")
			elif b.disabled:b.tooltip_text+=GameLocale.text(" · route unavailable")
			if data.kind=="spell_clearing":b.tooltip_text=title+(GameLocale.text(" · spell collected") if run.clearing_spell_claimed else GameLocale.text(" · accessible through Bandit Bridge"))
			var elite: bool=data.get("encounter","")=="wastes_elite"
			if not b.disabled and data.kind=="combat":b.tooltip_text+=GameLocale.text("\n%d cards · %d castle life") % [data.deck.size(),18 if elite else run.enemy_castle_life()]
			if elite:b.tooltip_text+=GameLocale.text("\nVictory: +2 gold and an item in addition to normal rewards")
			if at==run.stages().rfind("combat"):b.tooltip_text+=GameLocale.text("\nVictory: full heal and a choice of item or power")
			if not b.disabled and data.kind=="fortune":b.tooltip_text+=GameLocale.text("\nOffer 1 gold · 50% fortune and 50% setback")
	queue_redraw()
func _ready() -> void:
	var tree:=get_tree()
	await tree.process_frame
	await tree.process_frame
	if is_inside_tree() and get_parent().has_method("follow_stage"):
		var center:=Vector2.ZERO;var count:=0
		for branch in range(run.route_rows[run.step].size()):
			if run.route_available(branch):center+=node_center(run.step,branch);count+=1
		center/=maxi(1,count)
		get_parent().follow_stage(center.x,center.y+28.0)
func start_point() -> Vector2:
	return (WASTES_START if run.is_wastes() else START_POINT)*MAP_SIZE

func node_center(at: int,branch: int) -> Vector2:
	if run.is_wastes():
		var point: Vector2=WASTES_POINTS[at] if branch==0 else WASTES_BRANCH_POINTS[at][branch-1]
		return point*MAP_SIZE
	if at==run.route_rows.size()-1:return Vector2(0.965,0.24)*MAP_SIZE
	var x: float=STAGE_X[at]
	var y: float=STAGE_Y[at][branch%STAGE_Y[at].size()]
	if at==State.CROSSING_STEP:x=[0.195,0.155,0.27][branch]
	elif at==State.CROSSING_STEP+1 and branch==1:x=0.275
	elif at==State.FIRST_MERCHANT_STEP and branch==4:x=0.435
	elif at==State.SECOND_MERCHANT_STEP and branch==2:x=0.66
	elif run.route_rows[at].size()>1:x+=(-0.008 if branch%2==0 else 0.008)
	return Vector2(x*MAP_SIZE.x,y*MAP_SIZE.y)
func _draw() -> void:
	if run==null:return
	var bounds:=Rect2(Vector2.ZERO,MAP_SIZE)
	draw_rect(bounds,Color("a58c5b"),false,2)
	draw_link(start_point(),node_center(0,0),TRAVELED_PATH if run.step>0 else FUTURE_PATH)
	var clearing_step: int=State.CROSSING_STEP+1
	var used_clearing: bool=run.route_rows[clearing_step].size()>1 and run.route_rows[clearing_step][1].kind=="spell_clearing" and run.clearing_spell_claimed
	for at in range(run.route_rows.size()-1):
		for a in range(run.route_rows[at].size()):
			for b in range(run.route_rows[at+1].size()):
				if run.linked(at,a,b):
					var used: bool=run.chosen_routes.get(at,-1)==a and run.chosen_routes.get(at+1,-1)==b
					var next: bool=at==run.step-1 and run.chosen_routes.get(at,a)==a and run.route_available(b)
					var color:=TRAVELED_PATH if used else FUTURE_PATH if next else CLOSED_PATH
					if used_clearing and at+1==clearing_step:
						color=TRAVELED_PATH if b==1 else CLOSED_PATH
					draw_link(node_center(at,a),node_center(at+1,b),color)
	if run.route_rows[clearing_step].size()>1 and run.route_rows[clearing_step][1].kind=="spell_clearing":
		var color:=CLOSED_PATH
		if used_clearing:color=TRAVELED_PATH if run.step>clearing_step else FUTURE_PATH
		draw_link(node_center(clearing_step,1),node_center(clearing_step,0),color)
	if run.step>0 and run.chosen_routes.has(run.step-1):
		var here:=node_center(clearing_step,1) if used_clearing and run.step==clearing_step else node_center(run.step-1,int(run.chosen_routes[run.step-1]))
		draw_arc(here,58,0,TAU,48,Color("f5d38b"),3,true)

func draw_link(from: Vector2,to: Vector2,color: Color) -> void:
	var points:=route_curve(from,to)
	var width:=2.0 if color==CLOSED_PATH else 3.5
	draw_polyline(points,Color(0.04,0.06,0.06,0.7*color.a),width+3.0,true)
	draw_polyline(points,color,width,true)

func route_curve(from: Vector2,to: Vector2) -> PackedVector2Array:
	var points:=PackedVector2Array()
	var bend:=Vector2((to.x-from.x)*0.5,0)
	for i in range(25):points.append(from.bezier_interpolate(from+bend,to-bend,to,float(i)/24.0))
	return points








func reveal_progress() -> float:
	return 1.0 if run.step>=run.route_rows.size()-1 else clampf(node_center(run.step,0).x/MAP_SIZE.x+0.075,0.0,1.0)
