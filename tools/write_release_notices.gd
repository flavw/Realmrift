extends SceneTree

func _initialize() -> void:
 var text := "Realmrift — Third-party notices\n\nGodot Engine\nhttps://godotengine.org\n\n"+Engine.get_license_text()+"\n"
 var licenses := Engine.get_license_info()
 var names := licenses.keys()
 names.sort()
 for name in names:
  text+="\n--- "+name+" ---\n"+licenses[name]+"\n"
 text+="\n--- Source Serif 4 ---\n"+FileAccess.get_file_as_string("res://assets/fonts/SourceSerif4-OFL.txt")
 text+="\n--- Realmrift credits ---\n"+FileAccess.get_file_as_string("res://CREDITS.md")
 var path := OS.get_cmdline_user_args()[0]
 var file := FileAccess.open(path,FileAccess.WRITE)
 if file==null:
  quit(1)
  return
 file.store_string(text)
 file.close()
 quit()
