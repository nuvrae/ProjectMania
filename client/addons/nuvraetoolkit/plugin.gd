@tool
extends EditorPlugin

# ========== SCRIPT REGISTRY =============
## SCRIPT REGISTRY:
## Stores the toolkit's registered autoload scripts, using their singleton names as keys
## and their script references as values
var script_registry: Dictionary = {
	"ToolkitAudio": "res://addons/nuvraetoolkit/scripts/toolkitaudio.gd",
	"ToolkitAnimator": "res://addons/nuvraetoolkit/scripts/toolkitanimator.gd",
	"ToolkitUtilities": "res://addons/nuvraetoolkit/scripts/toolkitutilities.gd",
}
# =================================

# ========== FUNCTIONS ============
# CUSTOM FUNCTIONS:
## PLUGIN:
## Registers the toolkit's scripts as autoload singletons when the plugin is enabled
## (Core Function)
func _enable_plugin():
	for script_idx in script_registry:
		# Get the path leading to the script file in storage
		var script_path = script_registry[script_idx]
		
		# Validate whether the script has been registered being registering it
		if not ProjectSettings.has_setting("autoload/" + script_idx):
			add_autoload_singleton(script_idx, script_path)
		# Otherwise push an error about the issue
		else:
			push_error(
				"Nuvrae Toolkit: It appears that there's already an existing script with the name %s 
				and is conflicting with a registered script in Nuvrae's Toolkit. 
				Please rename the existing script before enabling the plugin again!"
				% script_idx
			)
## PLUGIN:
## Removes the toolkit's registered autoload singletons when the plugin is disabled
## (Core Function)
func _disable_plugin():
	for script_id in script_registry:
		# Get the path leading to the script file in storage
		var script_path = script_registry[script_id]
		
		# Validate whether the script has been registered before removing it
		if ProjectSettings.has_setting("autoload/" + script_id):
			# Retrieve the registered autoload path
			var registered_path: String = ProjectSettings.get_setting("autoload/" + script_id)
			
			# Verify that the registered path matches the script's expected path
			if registered_path == "*" + script_path:
				# Rmemove the registered autoload singleton
				remove_autoload_singleton(script_id)
# =================================
