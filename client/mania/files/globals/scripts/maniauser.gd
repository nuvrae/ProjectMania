extends Node

# =========== PLAYER DATA ===============
var settings: Dictionary = {
	"version": 0,
	"audio": {
		"jukebox_volume": 0.5,
		"music_volume": 0.7,
		"sound_volume": 1.0,
		"hitsound_volume": 1.0
	},
	"visual": {
		"bg_dim": 0.3,
		"gameplay_scale": 1.0,
		"gui_scale": 1.0,
		"underlay_opacity": 0.7,
		"show_particles": false
	},
	"gameplay": {
		"notespeed_multiplier": 2.0,
		"gameplay_offset_ms": 0.0,
		"receptor_offset_px": 50.0,
		"downscroll": false,
		"blur_bg": false,
		"events_enabled": false
	},
	"keybinds": {
		"modes": {
			"4k": ["D", "F", "J", "K"],
			"5k": ["S", "D", "F", "J", "K"],
			"6k": ["S", "D", "F", "J", "K", "L"],
			"7k": ["S", "D", "F", "SPACE", "J", "K", "L"],
			"8k": ["A", "S", "D", "F", "J", "K", "L", "SEMICOLON"],
			"9k": ["A", "S", "D", "F", "SPACE", "J", "K", "L", "SEMICOLON"]
		}
	},
	"modifiers": {
		"no_fail": false,
		"sudden_death": false,
		"perfect_only": false,
		"autoplay": false,
		"rate": 1.0
	},
	"customization": {
		"applied_skin": {
			"name": "",
			"id": -1
		}
	}
}
# =======================================

# =========== SIGNALS ================
## Broadcasts the changes made in the user's settings
## prompting all systems to synchronize their exposed properties
## with the newly updated settings
signal settings_updated(updated_setting: String)
# ====================================

# ========== FUNCTIONS =============
# GENERAL FUNCTIONS:
func _ready():
	_load_user_settings()

# CUSTOM FUNCTIONS:
#region DATA MANAGEMENT
## DATA MANAGEMENT:
## Responsible for loading the user's settings for runtime use/
## (Core Function)
func _load_user_settings():
	# Check if there's already an existing settings.json in storage
	if FileAccess.file_exists(PathRegistry.USER_SETTINGS):
		# Load the existing user settings
		var loaded_settings = ToolkitUtilities.load_json(PathRegistry.USER_SETTINGS, TYPE_DICTIONARY)
		
		# Check whether the loaded settings are outdated
		if loaded_settings.get("version", -1) < settings["version"]:
			# Migrate the outdated settings to the latest onE
			# NOTE: This feature isn't implemented yet because
			# there's no version to migrate to in the first place lmao
			# TODO: Migration feature for settings
			
			# Also account for settings versions newer than the current version
			# by falling back to the build's default settings at runtime,
			# without modifying or overwriting the existing settings.json file
			return
		else:
			# Apply the loaded settings
			settings = loaded_settings
	# Otherwise start with a new fresh settings.json
	else:
		ToolkitUtilities.save_json(settings, PathRegistry.USER_SETTINGS)
	
	# Broadcast the changes to the rest of the game
	await get_tree().process_frame
	# Everyone sync up. No exceptions >:(
	settings_updated.emit("all")
## DATA MANAGEMENT:
## Updates a user setting through its dictionary path and broadcasts
## the changes to the rest of the game.
## The path is structured and divided with "/"
## Examples are "audio/music_volume", "visual/show_bg"
## (Utility Function)
func change_user_setting(setting_path: String, new_value: Variant):
	# Split the setting path into individual dictionary keys
	var path_keys = setting_path.split("/")
	var target_dictionary = settings
	
	# Traverse the dictionary until we reach the target setting we want to modify
	for key_index in range(path_keys.size() - 1):
		var key = path_keys[key_index]
	
		# Ensure the current dictionary contains the key before going into the next nested dictionary
		if target_dictionary is Dictionary and target_dictionary.has(key):
			target_dictionary = target_dictionary[key]
		else:
			push_error(("[Project.Mania]: Failed to change the user setting from the path '%s'! " + 
			"It appears to be invalid! Check for any typos!") % setting_path)
			return
	
	# Validate the target setting to see if it actually exists 
	if target_dictionary.has(path_keys[-1]):
		# Assign the new value to the target setting after validating the path leading to it
		target_dictionary[path_keys[-1]] = new_value
	# If it doesn't return and push an error
	else:
		push_error(("[Project.Mania]: Failed to change the user setting from the path '%s'! " + 
		"It appears to be nonexistent! Check for any typos!") % path_keys[-1])
		return
	
	# Broadcast the changes to the rest of the game
	await get_tree().process_frame
	settings_updated.emit(path_keys[-1])
	
	# Save the newly updated settings to storage
	ToolkitUtilities.save_json(settings, PathRegistry.USER_SETTINGS)
## DATA MANAGEMENT:
## Returns the value of a specified user setting using its dictionary path.
## The path is structured and divided with "/"
## Examples are "audio/music_volume", "visual/show_bg"
## (Utility Function)
func get_user_setting(setting_path: String) -> Variant:
	# Split the setting path into individual dictionary keys
	var path_keys = setting_path.split("/")
	var target_dictionary = settings
	
	# Traverse the dictionary until we reach the target setting we want to modify
	for key_index in range(path_keys.size() - 1):
		var key = path_keys[key_index]
	
		# Ensure the current dictionary contains the key before going into the next nested dictionary
		if target_dictionary is Dictionary and target_dictionary.has(key):
			target_dictionary = target_dictionary[key]
		else:
			push_error(("[Project.Mania]: Failed to change the user setting from the path '%s'! " + 
			"It appears to be invalid! Check for any typos!") % setting_path)
			return null
	
	# Validate the target setting to see if it actually exists 
	if target_dictionary.has(path_keys[-1]):
		# Return the value of the specified user setting
		return target_dictionary[path_keys[-1]]
	# If it doesn't return and push an error
	else:
		push_error(("[Project.Mania]: Failed to change the user setting from the path '%s'! " + 
		"It appears to be nonexistent! Check for any typos!") % path_keys[-1])
		return null
#endregion
# ==================================
