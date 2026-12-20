extends Node

# ========== OVERVIEW ==============
## SKIN MANAGER:
## - Skin Manager is Project.Mania's centralized system for managing built-in and imported skins.
## It handles and manages the skin registry, skin extraction, and skin loading for runtime use.
## It does everything skin-related here.
# ==================================

# ======== SKIN REGISTRY ===========
## The skin registry is a centralized collection of bundled and imported skins
## designed to reduce loading times and provide easy accessibility and lookup for skins.
var skin_registry: Dictionary = {}
# =================================

# =========== STATES ==============
## Tracks whether the skin registry is ready for runtime use
var is_skin_registry_ready: bool = false
# =================================

# ========== SIGNALS ==============
## A notifier that runs whenever the skin registry is ready for runtime use
signal skin_registry_ready
# =================================

# ========== FUNCTIONS =============
# GENERAL FUNCTIONS:
func _init():
	_initialize_skin_registry()

# CUSTOM FUNCTIONS:
#region INITIALIZATION
## INITIALIZATION:
## Initializes and loads the skin registry for runtime use.
## (Main Function)
func _initialize_skin_registry():
	# Check if a skin registry file already exists in storage
	if FileAccess.file_exists(PathRegistry.SKIN_REGISTRY):
		# If it does simply load the one in storage
		skin_registry = ToolkitUtilities.load_json(PathRegistry.SKIN_REGISTRY, TYPE_DICTIONARY)
		# Ensure each skin in the registry is still valid
		_ensure_skin_registry()
		# Return early
		return
	# Otherwise create a new skin registry from scratch
	
	# Gather all the bundled and imported skins in storage
	var bundled_skins_files = ToolkitUtilities.get_files_on_dir_recursive(PathRegistry.BUNDLED_SKINS)
	var imported_skins_files = ToolkitUtilities.get_files_on_dir_recursive(PathRegistry.IMPORTED_SKINS)
	# Combine the two in one massive collection
	var skin_files = bundled_skins_files + imported_skins_files
	
	# Scan through the massive skin collection and register each skin to the to the skin registry
	for file_path in skin_files:
		# Filter out files that doesn't contain a skin's manifest file
		if file_path.get_file() != "manifest.json":
			continue
		
		# Retrieve the skin ID from the name of the skin's folder
		var skin_id = file_path.get_base_dir().get_file()
		
		# Convert the IDs of bundled skins into integer values for easy differentiation
		if file_path.begins_with(PathRegistry.BUNDLED_SKINS):
			skin_id = int(skin_id)
		
		# Register skin to the skin registry
		register_skin(skin_id)
	
	# Sort the skin registry
	_sort_skin_registry()
	
	# Notify the entire game that the skin registry is now ready
	skin_registry_ready.emit()
	is_skin_registry_ready = true
## INITIALIZATION:
## Ensures all skins registered in the skin registry are valid and isn't outdated.
## (Core Function)
func _ensure_skin_registry():
	# Iterate through all the registered skins in the registry
	for skin_id in skin_registry.keys():
		# Construct the path to the skin's folder
		var skin_path: String = ""
		if skin_registry[skin_id]["type"] == &"bundled":
			skin_path = PathRegistry.BUNDLED_SKINS.path_join( str(skin_id) )
			
			# Convert and normalize the skin ID into an integer value
			var bundled_skin_id = int(skin_id)
			# Reassign the original registry entry to the new converted skin ID
			skin_registry[bundled_skin_id] = skin_registry[skin_id]
			# Remove the original registry entry
			skin_registry.erase(skin_id)
			# And update the skin ID to match the converted skin ID
			skin_id = bundled_skin_id
		else:
			skin_path = PathRegistry.IMPORTED_SKINS.path_join(skin_id)
		
		# Check whether the skin still exists in storage 
		if not DirAccess.dir_exists_absolute(skin_path):
			# Remove it from the registry if it doesn't exist anymore
			unregister_skin(skin_id)
			continue
		
		# Retrieve the manifest hashes recorded in the registry and stored on disk
		var registered_hash = skin_registry[skin_id]["manifest_hash"]
		var storage_hash = FileAccess.get_sha256( skin_path.path_join("manifest.json") )
		
		# Check whether the stored manifest has changed since registration
		if storage_hash != registered_hash:
			# Refresh the skin's registry entry to reflect the updated manifest
			unregister_skin(skin_id)
			register_skin(skin_id)
	
	# Retrieve all bundled skin files in storage
	var bundled_skins_files = ToolkitUtilities.get_files_on_dir_recursive(PathRegistry.BUNDLED_SKINS)
	
	# Scan through each bundled skin files to ensure new content gets put in the skin registry
	for file_path in bundled_skins_files:
		# Filter out files that doesn't contain a skin's manifest file
		if file_path.get_file() != "manifest.json":
			continue
		
		# Retrieve the skin ID from the name of the skin's folder and convert it to an integer value
		var skin_id = int(file_path.get_base_dir().get_file())
		
		# Check whether this skin is registered in the skin registry
		if skin_registry.has(skin_id):
			continue
		# Otherwise add the skin to the skin registry
		else:
			register_skin(skin_id)
	
	# Sort the skin registry
	_sort_skin_registry()
	
	# Notify the entire game that the skin registry is now ready
	skin_registry_ready.emit()
	is_skin_registry_ready = true
#endregion

#region REGISTRATION
## REGISTRATION:
## Registers a skin in the skin registry
## (Operation Function)
func register_skin(skin_id: Variant):
	# Return early if the skin has been registered already
	if skin_registry.has(skin_id):
		push_warning(("[Project.Mania]: Failed to register a skin to the skin registy with the ID of '%s'! " +
		"This skin has already been registered!") % skin_id)
		return
	
	# Construct the path to the skin's folder using the specified skin ID
	var skin_path: String = ""
	# Store the skin's category based on its ID type
	var skin_type: StringName = ""
	
	# Integer IDs represent bundled skins, while string IDs represent imported skins
	if skin_id is int:
		skin_path = PathRegistry.BUNDLED_SKINS.path_join( str(skin_id) )
		skin_type = &"bundled"
	elif skin_id is String:
		skin_path = PathRegistry.IMPORTED_SKINS.path_join(skin_id)
		skin_type = &"imported"
	else:
		push_error(("[Project.Mania]: Failed to register a skin to the skin registry with the ID of '%s'! " + 
		"It appears to be unsupported and doesn't belong to bundled or imported skins!") % skin_id)
		return
	
	# Construct the path leading to the skin's manifest file
	var manifest_path = skin_path.path_join("manifest.json")
	
	# Ensure the skin's manifest file actually exists in storage
	if not FileAccess.file_exists(manifest_path):
		push_error(("[Project.Mania]: Failed to register a skin to the skin registry with the ID of '%s'! " + 
		"There appears to be no manifest file found in the skin's folder!") % skin_id)
		return
	
	# Load the skin's manifest file
	var manifest = ToolkitUtilities.load_json(manifest_path, TYPE_DICTIONARY)
	
	# Before proceeding, validate whether the manifest file actually contains the required values
	if not _is_manifest_valid(manifest, ManiaConstant.SKIN_FORMAT):
		push_error(("[Project.Mania]: Failed to register a skin to the skin registry with the ID of '%s'! " + 
		"It contains an invalid manifest file!") % skin_id)
		return
	
	# Construct the skin's registry entry
	var skin_entry: Dictionary = {
		"manifest_hash": FileAccess.get_sha256(manifest_path),
		"manifest": manifest,
		"type": skin_type,
		"skin_path": skin_path
	}
	# Add the skin entry to the registry, indexed by its ID
	skin_registry[skin_id] = skin_entry
	
	# Save and update the skin registry file in storage
	_save_skin_registry()
## REGISTRATION:
## Removes a skin from the skin registry.
## (Operation Function)
func unregister_skin(skin_id: Variant):
	# Ensure the skin is actually registered in the registry
	if not skin_registry.has(skin_id):
		push_error(("[Project.Mania]: You tried removing a nonexistent skin with the ID '%s' from the skin registry! " + 
		"It doesn't quite work that way! Please provide a valid skin!") % skin_id)
		return
	
	# Remove the skin from the registry
	skin_registry.erase(skin_id)
	# Save and update the skin registry file in storage
	_save_skin_registry()
#endregion
#region SORTING
## SORTING:
## Sorts the skin registry by prioritizing numerical IDs before alphabetical IDs.
## (Utility Function)
func _sort_skin_registry():
	# Store the resulting sorted registry
	var sorted_registry: Dictionary
	
	# Retrieve all the registered skin IDs inside the skin registry
	var skin_ids = skin_registry.keys()
	
	# Sort all the skin IDs based on their corresponding skin entries
	skin_ids.sort_custom(
		func(id_a, id_b):
			return _sort_skin_entries(skin_registry[id_a], skin_registry[id_b])
	)
	
	# Now we reconstruct the sorted registry
	for id in skin_ids:
		sorted_registry[id] = skin_registry[id]
	
	# Replace the original registry with the sorted registry
	skin_registry = sorted_registry
## SORTING:
## Sorts skin entries by prioritizing bundled skins before imported skins,
## then alphabetically by their skin titles.
## (Utility Function)
func _sort_skin_entries(skin_a: Dictionary, skin_b: Dictionary) -> bool:
	# Prioritize bundled skins
	if skin_a["type"] != skin_b["type"]:
		return skin_a["type"] == "bundled"
	
	# Sort skins alphabetically by their titles
	return skin_a["manifest"]["title"].nocasecmp_to(skin_b["manifest"]["title"]) < 0
#endregion
# ==================================

# ========== UTILITIES =============
#region UTILITIES
## UTILITIES:
## Validates a skin's manifest file and ensures it has the required contents.
## (Utility Function)
func _is_manifest_valid(manifest: Dictionary, expected_format: Dictionary) -> bool:
	# Validate each key against the expected manifest format
	for key in expected_format:
		# Ensure the manifest contains the required key
		if not manifest.has(key):
			return false
		
		# Recursively validate nested dictionaries
		if expected_format[key] is Dictionary and not expected_format[key].is_empty():
			if not _is_manifest_valid(manifest[key], expected_format[key]):
				return false
	
	# The manifest satisfies the expected format
	return true
## UTILITIES:
## Saves the current skin registry into storage for persistance.
## (Utility Function)
func _save_skin_registry():
	# Ensure the cache directory exists before attempting to save
	ToolkitUtilities.ensure_dir_exists(PathRegistry.CACHE)
	
	# Save the skin registry into storage
	var file = FileAccess.open(PathRegistry.SKIN_REGISTRY, FileAccess.WRITE)
	if file:
		var json_string = JSON.stringify(skin_registry, "\t")
		file.store_string(json_string)
		file.close()
#endregion
# ==================================
