extends CanvasLayer

var artwork: TextureRect
var lore_text: RichTextLabel
var event_mode := false
var event_caption: Label

static func is_open(owner: Node) -> bool:
	var tree_root := owner.get_tree().root
	return tree_root.has_meta("card_art_viewer") and is_instance_valid(tree_root.get_meta("card_art_viewer"))

static func open(owner: Node, data: CardData) -> void:
	if data == null:return
	var viewer = open_artwork(owner,data.artwork,false)
	if viewer == null:return
	var lore := data.display_lore()
	viewer.lore_text.text = lore if not lore.is_empty() else ""

static func open_event(owner: Node, texture: Texture2D, caption: String) -> void:
	var viewer = open_artwork(owner,texture,true)
	if viewer != null:viewer.event_caption.text = caption

static func open_artwork(owner: Node, texture: Texture2D, for_event: bool):
	if texture == null or is_open(owner):return null
	var viewer = load("res://scripts/ui/art_viewer.gd").new()
	viewer.event_mode = for_event
	owner.get_tree().root.add_child(viewer)
	viewer.artwork.texture = texture
	owner.get_tree().root.set_meta("card_art_viewer",viewer)
	return viewer

func _ready() -> void:
	layer = 90
	var backdrop := ColorRect.new()
	backdrop.color = Color(0.008,0.012,0.02,1.0)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(backdrop)
	artwork = TextureRect.new()
	artwork.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	artwork.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	artwork.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if event_mode:
		layout_event(backdrop)
		return
	artwork.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.add_child(artwork)
	lore_text = RichTextLabel.new()
	lore_text.name = "LoreText"
	lore_text.bbcode_enabled = false
	lore_text.fit_content = true
	lore_text.scroll_active = false
	lore_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	lore_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lore_text.add_theme_font_size_override("normal_font_size",22)
	lore_text.add_theme_color_override("default_color",Color.WHITE)
	lore_text.add_theme_color_override("font_shadow_color",Color(0.0,0.0,0.0,0.92))
	lore_text.add_theme_constant_override("shadow_offset_x",1)
	lore_text.add_theme_constant_override("shadow_offset_y",2)
	lore_text.add_theme_constant_override("shadow_outline_size",6)
	lore_text.anchor_left = 1.0
	lore_text.anchor_right = 1.0
	lore_text.anchor_top = 1.0
	lore_text.anchor_bottom = 1.0
	lore_text.offset_left = -460
	lore_text.offset_right = -36
	lore_text.offset_top = -180
	lore_text.offset_bottom = -36
	lore_text.grow_vertical = Control.GROW_DIRECTION_BEGIN
	backdrop.add_child(lore_text)

func layout_event(backdrop: Control) -> void:
	var layout := VBoxContainer.new()
	layout.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layout.add_theme_constant_override("separation",6)
	backdrop.add_child(layout)
	layout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layout.offset_left = 0
	layout.offset_right = 0
	layout.offset_top = 0
	layout.offset_bottom = -12
	artwork.size_flags_vertical = Control.SIZE_EXPAND_FILL
	artwork.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layout.add_child(artwork)

	event_caption = Label.new()
	event_caption.name = "EventArtCaption"
	event_caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	event_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	event_caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	event_caption.add_theme_font_override("font",preload("res://assets/fonts/card_title_font.tres"))
	event_caption.add_theme_font_size_override("font_size",22)
	event_caption.add_theme_color_override("font_color",Color("e8d3ab"))
	layout.add_child(event_caption)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		close()
	elif event is InputEventKey and event.pressed and event.keycode==KEY_ESCAPE:
		close()
	get_viewport().set_input_as_handled()

func close() -> void:
	if get_tree().root.get_meta("card_art_viewer",null)==self:
		get_tree().root.remove_meta("card_art_viewer")
	queue_free()
