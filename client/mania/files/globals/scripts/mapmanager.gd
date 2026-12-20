extends Node

# ========== OVERVIEW ==============
## MAP MANAGER:
## - Map Manager is Project.Mania's centralized system for managing built-in and imported maps.
## It handles and manages the map registry, map extraction, and chart loading for gameplay.
## It does everything map-related here.
# ==================================

# ======== MAP REGISTRY ===========
## The map registry is a centralized collection of bundled and imported maps
## designed to reduce loading times and provide easy accessibility and lookup for maps.
var map_registry: Dictionary = {}
# =================================

# =========== STATES ==============
## Tracks whether the map registry is ready for runtime use
var is_map_registry_ready: bool = false
# =================================

# ========== SIGNALS ==============
## A notifier that runs whenever the map registry is ready for runtime use
signal map_registry_ready
# =================================

# ========== FUNCTIONS =============
# GENERAL FUNCTIONS:
func _init():
	_initialize_map_registry()

# CUSTOM FUNCTIONS:
#region INITIALIZATION
## INITIALIZATION:
## Initializes and loads the map registry for runtime use.
## (Main Function)
func _initialize_map_registry():
	# Check if a map registry file already exists in storage
	if FileAccess.file_exists(PathRegistry.MAP_REGISTRY):
		# If it does simply load the one in storage
		map_registry = ToolkitUtilities.load_json(PathRegistry.MAP_REGISTRY, TYPE_DICTIONARY)
		# Ensure each map in the registry is still valid
		_ensure_map_registry()
		# Return early
		return
	# Otherwise create a new map registry from scratch
	
	# Gather all the bundled and imported maps in storage
	var bundled_maps_files = ToolkitUtilities.get_files_on_dir_recursive(PathRegistry.BUNDLED_MAPS)
	var imported_maps_files = ToolkitUtilities.get_files_on_dir_recursive(PathRegistry.IMPORTED_MAPS)
	# Combine the two in one massive collection
	var map_files = bundled_maps_files + imported_maps_files
	
	# Scan through the massive map collection and register each map to the to the map registry
	for file_path in map_files:
		# Filter out files that doesn't contain a map's manifest file
		if file_path.get_file() != "manifest.json":
			continue
		
		# Retrieve the map ID from the name of the map's folder
		var map_id = file_path.get_base_dir().get_file()
		
		# Convert the IDs of bundled maps into integer values for easy differentiation
		if file_path.begins_with(PathRegistry.BUNDLED_MAPS):
			map_id = int(map_id)
		
		# Register map to the map registry
		register_map(map_id)
	
	# Sort the map registry
	_sort_map_registry()
	
	# Notify the entire game that the map registry is now ready
	map_registry_ready.emit()
	is_map_registry_ready = true
## INITIALIZATION:
## Ensures all maps registered in the map registry are valid and isn't outdated.
## (Core Function)
func _ensure_map_registry():
	# Iterate through all the registered maps in the registry
	for map_id in map_registry.keys():
		# Construct the path to the map's folder
		var map_path: String = ""
		if map_registry[map_id]["type"] == &"bundled":
			map_path = PathRegistry.BUNDLED_MAPS.path_join( str(map_id) )
			
			# Convert and normalize the map ID into an integer value
			var bundled_map_id = int(map_id)
			# Reassign the original registry entry to the new converted map ID
			map_registry[bundled_map_id] = map_registry[map_id]
			# Remove the original registry entry
			map_registry.erase(map_id)
			# And update the map ID to match the converted map ID
			map_id = bundled_map_id
		else:
			map_path = PathRegistry.IMPORTED_MAPS.path_join(map_id)
		
		# Check whether the map still exists in storage 
		if not DirAccess.dir_exists_absolute(map_path):
			# Remove it from the registry if it doesn't exist anymore
			unregister_map(map_id)
			continue
		
		# Retrieve the manifest hashes recorded in the registry and stored on disk
		var registered_hash = map_registry[map_id]["manifest_hash"]
		var storage_hash = FileAccess.get_sha256( map_path.path_join("manifest.json") )
		
		# Check whether the stored manifest has changed since registration
		if storage_hash != registered_hash:
			# Refresh the map's registry entry to reflect the updated manifest
			unregister_map(map_id)
			register_map(map_id)
	
	# Retrieve all bundled map files in storage
	var bundled_maps_files = ToolkitUtilities.get_files_on_dir_recursive(PathRegistry.BUNDLED_MAPS)
	
	# Scan through each bundled map files to ensure new content gets put in the map registry
	for file_path in bundled_maps_files:
		# Filter out files that doesn't contain a map's manifest file
		if file_path.get_file() != "manifest.json":
			continue
		
		# Retrieve the map ID from the name of the map's folder and convert it to an integer value
		var map_id = int(file_path.get_base_dir().get_file())
		
		# Check whether this map is registered in the map registry
		if map_registry.has(map_id):
			continue
		# Otherwise add the map to the map registry
		else:
			register_map(map_id)
	
	# Sort the map registry
	_sort_map_registry()
	
	# Notify the entire game that the map registry is now ready
	map_registry_ready.emit()
	is_map_registry_ready = true
#endregion

#region REGISTRATION
## REGISTRATION:
## Registers a map in the map registry
## (Operation Function)
func register_map(map_id: Variant):
	# Return early if the map has been registered already
	if map_registry.has(map_id):
		push_warning(("[Project.Mania]: Failed to register a map to the map registy with the ID of '%s'! " +
		"This map has already been registered!") % map_id)
		return
	
	# Construct the path to the map's folder using the specified map ID
	var map_path: String = ""
	# Store the map's category based on its ID type
	var map_type: StringName = ""
	
	# Integer IDs represent bundled maps, while string IDs represent imported maps
	if map_id is int:
		map_path = PathRegistry.BUNDLED_MAPS.path_join( str(map_id) )
		map_type = &"bundled"
	elif map_id is String:
		map_path = PathRegistry.IMPORTED_MAPS.path_join(map_id)
		map_type = &"imported"
	else:
		push_error(("[Project.Mania]: Failed to register a map to the map registry with the ID of '%s'! " + 
		"It appears to be unsupported and doesn't belong to bundled or imported maps!") % map_id)
		return
	
	# Construct the path leading to the map's manifest file
	var manifest_path = map_path.path_join("manifest.json")
	
	# Ensure the map's manifest file actually exists in storage
	if not FileAccess.file_exists(manifest_path):
		push_error(("[Project.Mania]: Failed to register a map to the map registry with the ID of '%s'! " + 
		"There appears to be no manifest file found in the map's folder!") % map_id)
		return
	
	# Load the map's manifest file
	var manifest = ToolkitUtilities.load_json(manifest_path, TYPE_DICTIONARY)
	
	# Before proceeding, validate whether the manifest file actually contains the required values
	if not _is_manifest_valid(manifest, ManiaConstant.MAP_FORMAT):
		push_error(("[Project.Mania]: Failed to register a map to the map registry with the ID of '%s'! " + 
		"It contains an invalid manifest file!") % map_id)
		return
	
	# Construct the map's registry entry
	var map_entry: Dictionary = {
		"manifest_hash": FileAccess.get_sha256(manifest_path),
		"manifest": manifest,
		"type": map_type,
		"map_path": map_path
	}
	# Add the map entry to the registry, indexed by its ID
	map_registry[map_id] = map_entry
	
	# Save and update the map registry file in storage
	_save_map_registry()
## REGISTRATION:
## Removes a map from the map registry.
## (Operation Function)
func unregister_map(map_id: Variant):
	# Ensure the map is actually registered in the registry
	if not map_registry.has(map_id):
		push_error(("[Project.Mania]: You tried removing a nonexistent map with the ID '%s' from the map registry! " + 
		"It doesn't quite work that way! Please provide a valid map!") % map_id)
		return
	
	# Remove the map from the registry
	map_registry.erase(map_id)
	# Save and update the map registry file in storage
	_save_map_registry()
#endregion
#region SORTING
## SORTING:
## Sorts the map registry by prioritizing numerical IDs before alphabetical IDs.
## (Utility Function)
func _sort_map_registry():
	# Store the resulting sorted registry
	var sorted_registry: Dictionary
	
	# Retrieve all the registered map IDs inside the map registry
	var map_ids = map_registry.keys()
	
	# Sort all the map IDs based on their corresponding map entries
	map_ids.sort_custom(
		func(id_a, id_b):
			return _sort_map_entries(map_registry[id_a], map_registry[id_b])
	)
	
	# Now we reconstruct the sorted registry
	for id in map_ids:
		sorted_registry[id] = map_registry[id]
	
	# Replace the original registry with the sorted registry
	map_registry = sorted_registry
## SORTING:
## Sorts map entries by prioritizing bundled maps before imported maps,
## then alphabetically by their map titles.
## (Utility Function)
func _sort_map_entries(map_a: Dictionary, map_b: Dictionary) -> bool:
	# Prioritize bundled maps
	if map_a["type"] != map_b["type"]:
		return map_a["type"] == "bundled"
	
	# Sort maps alphabetically by their titles
	return map_a["manifest"]["title"].nocasecmp_to(map_b["manifest"]["title"]) < 0
#endregion
# ==================================

# ========== UTILITIES =============
#region UTILITIES
## UTILITIES:
## Validates a map's manifest file and ensures it has the required contents.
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
## Saves the current map registry into storage for persistance.
## (Utility Function)
func _save_map_registry():
	# Ensure the cache directory exists before attempting to save
	ToolkitUtilities.ensure_dir_exists(PathRegistry.CACHE)
	
	# Save the map registry into storage
	var file = FileAccess.open(PathRegistry.MAP_REGISTRY, FileAccess.WRITE)
	if file:
		var json_string = JSON.stringify(map_registry, "\t")
		file.store_string(json_string)
		file.close()
#endregion
# ==================================
