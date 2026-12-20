extends Node

# =========== OVERVIEW ===============
## STAGE REGISTRY:
## - The Stage Registry serves as Project.Mania's centralized source for scenes, interfaces, 
## and shared components. It maintains references to these resources and handles their initialization, 
## configuration, and management. Allowing other parts of the game to access them 
## without having to worry about managing them.
# ====================================

# ======== STAGE REGISTRY ============
var stage_registry: Dictionary = {
	# INTERFACES:
	"mainmenu": {
		"resource": load("res://mania/files/scenes/interfaces/mainmenu/mainmenu.tscn"),
		"z_index": ManiaConfig.Z_MAIN_MENU,
		"init_methods": [],
	},
	"profilemenu": {
		"resource": null,
		"z_index": ManiaConfig.Z_PROFILE_MENU,
		"init_methods": [],
	},
	"editormenu": {
		"resource": null,
		"z_index": ManiaConfig.Z_EDITOR_MENU,
		"init_methods": [],
	},
	"settings": {
		"resource": null,
		"z_index": ManiaConfig.Z_SETTINGS,
		"init_methods": [],
	},
	"mapselect": {
		"resource": load("res://mania/files/scenes/interfaces/mapselect/mapselect.tscn"),
		"z_index": ManiaConfig.Z_MAP_SELECT,
		"init_methods": [],
	},
	"titlescreen": {
		"resource": load("res://mania/files/scenes/interfaces/titlescreen/titlescreen.tscn"),
		"z_index": ManiaConfig.Z_TITLESCREEN,
		"init_methods": [],
	},
	
	# SHARED:
	"jukebox": {
		"resource": load("res://mania/files/scenes/shared/jukebox.tscn"),
		"z_index": ManiaConfig.Z_JUKEBOX,
		"init_methods": [],
	},
	"musicvisualizer": {
		"resource": load("res://mania/files/scenes/shared/musicvisualizer.tscn"),
		"z_index": ManiaConfig.Z_MUSIC_VISUALIZER,
		"init_methods": [],
	},
	"background": {
		"resource": load("res://mania/files/scenes/shared/background.tscn"),
		"z_index": ManiaConfig.Z_BACKGROUND,
		"init_methods": [&"set_random_background", &"fit_background_to_screen"],
	},
	"globaloverlay": {
		"resource": load("res://mania/files/scenes/shared/globaloverlay.tscn"),
		"z_index": ManiaConfig.Z_GLOBALOVERLAY,
		"init_methods": []
	},
	"navigationbar": {
		"resource": load("res://mania/files/scenes/shared/navigationbar.tscn"),
		"z_index": ManiaConfig.Z_NAVIGATIONBAR,
		"init_methods": []
	},
	
	# MAJOR GAME SCENES:
	"maniahub": {
		"resource": load("res://mania/files/scenes/maniahub.tscn"),
		"z_index": 0,
		"init_methods": [],
	},
	"charteditor": {
		"resource": null,
		"z_index": 0,
		"init_methods": [],
	},
	"skineditor": {
		"resource": null,
		"z_index": 0,
		"init_methods": [],
	},
	"gamescene": {
		"resource": null,
		"z_index": 0,
		"init_methods": [],
	}
}
# ===================================

# =========== FUNCTIONS ===============
## SCENE LOADING:
## Instantiates or loads the specified scene from the Stage Registry, applies its
## registered configuration settings, adds it as a child of the designated parent,
## and calls its configured initialization methods to ensure it is properly set up and ready for use.
## (It also returns the instance of the specified scene)
## (Operation Function)
func load_scene(parent: Node, scene_id: String) -> Node:
	# Validate whether the specified scene exists in the stage registry
	if stage_registry.has(scene_id):
		# Validate whether the assigned scene resource for it is valid
		if stage_registry[scene_id]["resource"] == null:
			push_error(("[Project.Mania]: Failed to load the '%s' scene! It contains an invalid scene resource " +
			"in the stage registry.") % scene_id)
			return null
	else:
		push_error(("[Project.Mania]: Failed to load the '%s' scene! " +
		"It appears to be nonexistent in the stage registry!") % scene_id)
		return null
	
	# After validation, create a new instance of the specified scene
	var scene_instance = stage_registry[scene_id]["resource"].instantiate()
	# Apply the assigned, configured rendering order to the new instance
	scene_instance.z_index = stage_registry[scene_id]["z_index"]
	# Add it as a child of the specified designated parent
	parent.add_child(scene_instance)
	
	# Execute the scene's registered initialization methods to complete its setup
	for method_name in stage_registry[scene_id]["init_methods"]:
		# Retrieve the callable for the initialization method
		var init_method = Callable(scene_instance, method_name)
		
		# Ensure the initialization method is actually valid
		if init_method.is_valid():
			init_method.call()
		else:
			push_error(("[Project.Mania]: The registered initialization method '%s' for the scene '%s' " +
			"could not be found! Please ensure that the method exists in the scene's script " +
			"and is correctly registered in the stage registry.")
			% [method_name, scene_id])
	
	# Return the newly instantiated scene so it can be referenced and managed by the caller
	return scene_instance
# =========================================
