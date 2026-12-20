extends Node

# ========== OVERVIEW ==============
## ASSET MANAGER:
## The Asset Manager is responsible for loading, storing, and managing Project.Mania's
## assets, including textures, fonts, audio, and other resources used throughout the game.
# ==================================

# ========= ASSET REGISTRY ===========
var asset_registry: Dictionary = {}
# ====================================

# ========== LIBRARIES ==============
var sfx_library: Dictionary = {}
# ===================================

# ========== FUNCTIONS =============
# GENERAL FUNCTIONS:
func _enter_tree():
	_load_assets()

# CUSTOM FUNCTIONS:
#region LOADING
## LOADING:
## Recursively scans through Project.Mania's asset folder, loads all supported files, and organizes them
## into the asset registry according to their respective directory structure.
## (Operation Function)
func _load_assets():
	# Clear the existing asset registry
	asset_registry.clear()
	
	# Retrieve all supported asset files within the asset folder and its subfolders
	var asset_file_paths: Array = ToolkitUtilities.get_files_on_dir_recursive(
		PathRegistry.ASSET_FOLDER,
		ManiaConstant.SUPPORTED_ASSET_FORMATS
	)
	
	# Iterate through all the support asset files found within the asset folder
	for file_path in asset_file_paths:
		# Remove the asset directory prefix to obtain the asset's relative path
		var relative_file_path = file_path.replace(PathRegistry.ASSET_FOLDER + "/", "")
		
		# Split the asset path to construct its corresponding dictionary path
		var asset_path_levels = relative_file_path.split("/")
		var current_dictionary = asset_registry
		
		# Process each path to construct the asset's dictionary hierarchy
		for level_idx in asset_path_levels.size():
			# Retrieve the name of the current hierarchy level
			var level_name = asset_path_levels[level_idx]
			
			# Handle directories before reaching the target asset
			if level_idx < asset_path_levels.size() - 1:
				# Create the directory entry if it doesn't already exist
				if not current_dictionary.has(level_name):
					current_dictionary[level_name] = {}
				
				# Navigate into the newly created or existing directory entry
				current_dictionary = current_dictionary[level_name]
			
			# Handle the target asset file
			else:
				# Parse JSON files into dictionaries instead of loading them as Godot resources
				if level_name.get_extension() == "json":
					current_dictionary[level_name] = ToolkitUtilities.load_json(file_path)
				
				# Load supported Godot resources and store them in the asset hierarchy
				else:
					current_dictionary[level_name.get_basename()] = load(file_path)
	
	# Populate the asset libraries for runtime use
	_load_sfx_library()
## LOADING:
## Loads all registered sound effects into the SFX library
## (Operation Function)
func _load_sfx_library():
	# Ensure the sound asset registry exists before proceeding
	if not asset_registry.has("sounds"):
		push_warning("[Project.Mania]: Uh-oh! It appears that we've failed to locate the 'sounds' " +
		"folder in the asset registry! This could be because the folder doesn't " +
		"exist or simply doesn't contain any audio files.")
		return
	
	# Register each loaded sound effect in the SFX library
	for sfx_id in asset_registry["sounds"]:
		var audio_stream = asset_registry["sounds"][sfx_id]
		sfx_library[sfx_id] = audio_stream
#endregion
#region APPLICATION

## APPLICATION:
## Applies a registered font from the asset registry to the specified Control node.
## (NOTE: RichTextLabel nodes use the "normal_font" theme override instead of "font".)
## (Helper Function)
func apply_font(target_node: Control, font_id: String) -> void:
	var theme_font_override := "font"
	
	# RichTextLabel uses "normal_font" instead of the standard "font" override.
	if target_node is RichTextLabel:
		# Automatically use the "normal_font" them override instead of "font"
		var search_result = FuzzySearch.new().search_all(
			theme_font_override,
			["normal_font"]
		)
		# Only proceed if the search isn't empty
		if not search_result.is_empty():
			theme_font_override = search_result[0].target
		else:
			push_warning("[Project.Mania]: It appears that we failed to resolve the " + 
			"'normal_font' override for the specified RichTextLabel node! This may be caused by the " +
			"experimental nature of Godot's FuzzySearch API :(")
			return
	
	# Retrieve and apply the registered font.
	var registered_font: Font = asset_registry.get("fonts", {}).get(font_id)
	target_node.add_theme_font_override(theme_font_override, registered_font)
## APPLICATION:
## Applies a texture and its corresponding atlas region to the specified AtlasTexture
## (Helper Function)
func apply_atlas_region(
	target_atlas: AtlasTexture, # The AtlasTexture resource to modify
	texture_id: String, # The AssetManager identifier of the texture spritesheet
	metadata_id: String, # The AssetManager identifier of the spritesheet's JSON metadata
	region_id: String # The identifier of the specific region to apply
):
	# Applying the texture spritesheet to the target atlas
	target_atlas.atlas = asset_registry["textures"][texture_id]
	
	# Applying the region to the target atlas
	target_atlas.region = Rect2(
		asset_registry.get("textures", {}).get(metadata_id, {}).get(
			region_id, [0, 0, 0, 0])[0], # X position
		asset_registry.get("textures", {}).get(metadata_id, {}).get(
			region_id, [0, 0, 0, 0])[1], # Y position
		asset_registry.get("textures", {}).get(metadata_id, {}).get(
			region_id, [0, 0, 0, 0])[2], # X size
		asset_registry.get("textures", {}).get(metadata_id, {}).get(
			region_id, [0, 0, 0, 0])[3], # Y size
	)
# ==================================
