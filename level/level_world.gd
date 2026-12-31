@tool
class_name LevelWorld
extends Resource
# A tab of the level select: a set of levels, in the order they are played.

@export var title := ""
## Goes before a level's number: C3 is Classic's third.
@export var tag := ""
@export var levels: Array[LevelEntry] = []
## Instead of listing them: takes every level scene in this folder, in the order of their file names, each called what
## its file is after the number. 02_over_the_edge.tscn is "Over the edge".
@export_dir var folder := "":
	set(v):
		folder = v
		if folder:
			_fill()
		notify_property_list_changed()
## Left off the level select, levels and all; still there to open and play from the editor.
@export var hidden := false


func _fill() -> void:
	var files := Array(ResourceLoader.list_directory(folder)).filter(func(f: String) -> bool: return f.get_extension() == "tscn")
	files.sort()
	levels = []
	for file: String in files:
		var entry := LevelEntry.new()
		var name := file.get_basename()
		name = name.substr(name.find("_") + 1).replace("_", " ")
		entry.title = name[0].to_upper() + name.substr(1)
		entry.scene = folder.path_join(file)
		levels.append(entry)


# What a folder fills in is not kept with the catalog.
func _validate_property(property: Dictionary) -> void:
	if property.name == "levels" and folder:
		property.usage = PROPERTY_USAGE_NONE


func shown() -> Array[LevelEntry]:
	return levels.filter(func(l: LevelEntry) -> bool: return not l.hidden)
