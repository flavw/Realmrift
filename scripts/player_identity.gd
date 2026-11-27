extends RefCounted

const DEFAULT_AVATAR := "cavaleiro"
const AVATARS=[
 DEFAULT_AVATAR,"rastreador","anubita","alquimista","ferreiro","pirata",
 "feiticeira","arqueira","mercenaria","cleriga","ladina","druida",
 "duelista","espadachim","batedor","artifice","invocador","curandeira",
]
static var selected := DEFAULT_AVATAR
static var loaded := false
static var storage_path := "user://player_identity.json"
static var last_error := ""

static func avatar() -> String:
 if not loaded:
  loaded=true
  selected=DEFAULT_AVATAR
  if FileAccess.file_exists(storage_path):
   var data=JSON.parse_string(FileAccess.get_file_as_string(storage_path))
   if data is Dictionary and data.get("avatar","") in AVATARS:selected=data.avatar
 return selected

static func portrait(key: String) -> Texture2D:
 var avatar_key := key if key in AVATARS else DEFAULT_AVATAR
 return load("res://assets/ui/avatars/%s.webp" % avatar_key) as Texture2D

static func choose(key: String) -> bool:
 if key not in AVATARS:return false
 selected=key;loaded=true;last_error=""
 var file:=FileAccess.open(storage_path,FileAccess.WRITE)
 if file==null:last_error=GameLocale.text("Não foi possível salvar seu avatar.");return false
 file.store_string(JSON.stringify({"version":1,"avatar":selected}))
 return true
