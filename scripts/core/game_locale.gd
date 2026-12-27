class_name GameLocale
extends Node

const PORTUGUESE = preload("res://localization/pt_BR.tres")
const SETTINGS_PATH := "user://language.cfg"
const AUTO := "auto"
const SUPPORTED := [AUTO, "en", "pt_BR"]

static func for_system_locale(locale: String) -> String:
	var system_locale := locale.replace("-", "_").get_slice(".", 0).get_slice("@", 0).to_lower().split("_")
	return "pt_BR" if system_locale.size() >= 2 and system_locale[0] == "pt" and system_locale[1] == "br" else "en"

static var _pt_registered := false

func _enter_tree() -> void:
	apply_preference(preference())

static func preference() -> String:
	var settings := ConfigFile.new()
	if settings.load(SETTINGS_PATH) != OK:
		return AUTO
	var value := String(settings.get_value("language", "locale", AUTO))
	return value if value in SUPPORTED else AUTO

static func set_preference(value: String) -> Error:
	if value not in SUPPORTED:
		return ERR_INVALID_PARAMETER
	var settings := ConfigFile.new()
	settings.set_value("language", "locale", value)
	var result := settings.save(SETTINGS_PATH)
	if result == OK:
		apply_preference(value)
	return result

static func apply_preference(value: String) -> void:
	var target: String = for_system_locale(OS.get_locale()) if value == AUTO else value
	TranslationServer.set_locale(target)
	if target == "pt_BR" and not _pt_registered:
		TranslationServer.add_translation(PORTUGUESE)
		_pt_registered = true
	elif target != "pt_BR" and _pt_registered:
		TranslationServer.remove_translation(PORTUGUESE)
		_pt_registered = false

static func text(source: String) -> String:
	return String(TranslationServer.translate(source)) if TranslationServer.get_locale() == "pt_BR" else source

static func manual() -> String:
	var path := "res://MANUAL.txt" if TranslationServer.get_locale() == "pt_BR" else "res://localization/manual_en.txt"
	return FileAccess.get_file_as_string(path)
