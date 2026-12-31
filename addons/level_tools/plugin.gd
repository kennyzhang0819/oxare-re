@tool
extends EditorPlugin
# What building levels in Godot's editor needs on top of it: handles to size pieces by and, under Project > Tools, a new
# level and fresh pictures for the level select.

const _NEW := "New Level"
const _PICTURES := "Take Level Pictures"
const _CATALOG := "res://levels/catalog.tres"

var _handles := preload("res://addons/level_tools/size_handles.gd").new()


func _enter_tree() -> void:
	_handles.undo = get_undo_redo()
	add_node_3d_gizmo_plugin(_handles)
	add_tool_menu_item(_NEW, _new_level)
	add_tool_menu_item(_PICTURES, func() -> void: EditorInterface.play_custom_scene("res://tools/take_level_pictures.tscn"))


func _exit_tree() -> void:
	remove_node_3d_gizmo_plugin(_handles)
	remove_tool_menu_item(_NEW)
	remove_tool_menu_item(_PICTURES)


# Goes at the end of the catalog's first world, which lists whatever is in its folder.
func _new_level() -> void:
	var catalog: LevelCatalog = load(_CATALOG)
	var world: LevelWorld = catalog.worlds[0]
	var n := 1
	for entry in world.levels:
		n = maxi(n, entry.scene.get_file().get_slice("_", 0).to_int() + 1)
	var path := "%s/%02d_level_%d.tscn" % [world.folder, n, n]
	var template: PackedScene = load("res://level/new_level.tscn")
	ResourceSaver.save(template.duplicate(), path)
	EditorInterface.get_resource_filesystem().scan()
	world.folder = world.folder
	EditorInterface.open_scene_from_path(path)
