extends SceneTree
## Rebakes the dungeon navmesh after room-kit edits.
## godot --headless -s tools/bake_dungeon_navmesh.gd

const DUNGEON_PATH: String = "res://scenes/Dungeon.tscn"
const LEVEL_PATH: NodePath = ^"%Level"


func _initialize() -> void:
	var dungeon: Node = (load(DUNGEON_PATH) as PackedScene).instantiate()
	var level: NavigationRegion3D = dungeon.get_node(LEVEL_PATH) as NavigationRegion3D
	level.get_parent().remove_child(level)
	level.owner = null
	root.add_child.call_deferred(level)
	await process_frame
	level.bake_navigation_mesh(false)
	var mesh: NavigationMesh = level.navigation_mesh
	var polygons: int = mesh.get_polygon_count()
	var error: Error = ResourceSaver.save(mesh, mesh.resource_path)
	print("Baked %d navmesh polygons into %s" % [polygons, mesh.resource_path])
	level.free()
	dungeon.free()
	quit(0 if error == OK and polygons > 0 else 1)
