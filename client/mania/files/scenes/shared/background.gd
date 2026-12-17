extends Control

# ========= CHILD NODES ===========
@onready var bg: TextureRect = $BG
@onready var bg_particles: CPUParticles2D = $BackgroundParticles
# =================================

# ========== FUNCTIONS =============
# GENERAL FUNCTIONS:
func _ready():
	# Listen for any changes in the window/screen size
	get_viewport().connect("size_changed", _on_window_size_changed)
	# Listen for any changes in the user settings
	ManiaUser.settings_updated.connect(_on_user_settings_updated)
func _on_window_size_changed():
	fit_background_to_screen()

# CUSTOM FUNCTIONS
#region BACKGROUND
## BACKGROUND:
## Picks a random background to use in storage
## (Core Function)
func set_random_background():
	# Ensure that at least one background texture is available
	if AssetManager.asset_registry.get("textures", {}).get("backgrounds", {}).size() == 0:
		push_warning("[Project.Mania]: It appears that there isn't an available background to use in storage!")
		return
	
	# Select a random background texture from AssetManager
	var random_background_idx = randi_range(0, AssetManager.asset_registry["textures"]["backgrounds"].size() - 1)
	# Apply the selected background texture
	bg.texture = AssetManager.asset_registry["textures"]["backgrounds"].values()[random_background_idx]
## BACKGROUND:
## Scales the background proportionally to cover the entire screen regardless of any screen resolution or size
## (Core Function)
func fit_background_to_screen():
	# Wait for everything to process first before proceeding
	await get_tree().process_frame
	
	# Return early if a background has not been set yet
	if bg.texture == null:
		push_error("[Project.Mania]: Failed to scale the background to fit the entire screen! " + 
		"It appears that the background texture isn't actually set yet.")
		return
	
	# Calculate the scale factor to apply
	var scale_width = get_viewport_rect().size.x / bg.texture.get_size().x
	var scale_height = get_viewport_rect().size.y / bg.texture.get_size().y
	var scale_factor = max(scale_width, scale_height)
	# Apply the scale factor to our background
	bg.scale = Vector2.ONE * scale_factor
#endregion
#region USER SETTINGS
## USER SETTINGS:
## A collection of settings we're actively observing for changes.
## Used to filter incoming setting updates and ignore irrelevant ones.
var observed_settings: Array = ["gui_scale"]

## USER SETTINGS:
## Called when the user's settings has been modified
## (Signal Function)
func _on_user_settings_updated(updated_setting: String):
	# Check if the updated setting is something we're actively listening for
	# and not a request to synchronize all settings.
	if not updated_setting in observed_settings and updated_setting != "all":
		# Not our setting, not our business
		return 
	
	# Retrieve the settings we're only interested in, don't bring bs
	var bg_dim = ManiaUser.settings.get("visual", {}).get("bg_dim", 1.0)
	# Apply the newly updated settings
	bg.modulate = Color(bg_dim, bg_dim, bg_dim, 1.0)
#endregion
# =================================
