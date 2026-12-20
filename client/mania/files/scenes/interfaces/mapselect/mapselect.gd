extends Control

# ======== CHILD NODES ============
@onready var maps_container: CenterContainer = $MapsContainer
# =================================

# =========== STATE =============
## Tracks the index of the currently selected map
var current_selected_map_idx: int = 0
## Tracks the registered data of the currently selected map
var current_selected_map_data: Dictionary = {}
## Accumulates vertical touch movement to determine how frequent map selection happens
var select_scroll_accumulator: float = 0.0
# ===============================

# ========= RESOURCES =============
var map_entry_template: PackedScene = load("res://mania/files/scenes/interfaces/mapselect/mapentry.tscn")
# =================================

# ========= FUNCTIONS ==============
# GENERAL FUNCTIONS:
func _ready():
	_populate_maps_container()
func _unhandled_input(event):
	# ============ DESKTOP SUPPORT ============
	if event is InputEventMouseButton and event.pressed:
		match event.button_index:
			# Navigate to the previous or next map entry depending on scroll direction
			MOUSE_BUTTON_WHEEL_UP:
				_change_map_selection(-1)
			MOUSE_BUTTON_WHEEL_DOWN:
				_change_map_selection(1)
	
	# ========= MOBILE SUPPORT ================
	elif event is InputEventScreenTouch:
		if event.pressed:
			# Reset accumulated movement when starting a new touch gesture
			select_scroll_accumulator = 0.0
	elif event is InputEventScreenDrag:
		# Accumulate vertical finger movement to determine when another map selection should occur
		select_scroll_accumulator += event.relative.y
		
		# Only trigger another selection after the player has dragged far enough.
		# This is to prevent excessively fast scrolling.
		if abs(select_scroll_accumulator) >= ManiaConstant.SELECT_SCROLL_THRESHOLD:
			# Finger moved upward
			if select_scroll_accumulator < 0:
				_change_map_selection(-1)
			# Finger moved downwards
			else:
				_change_map_selection(1)
			
			# Reset the accumulated movement after a selection has made.
			# Preventing excessively fast scrolling.
			select_scroll_accumulator = 0.0
func _process(_delta):
	# Ensure that while the player is at the main menu
	# the map select screen is always off screen
	ensure_mapselect_offscreen()

# CUSTOM FUNCTIONS:
#region INITIALIZATION
## INITIALIZATION:
## Dynamically create and populate the maps container with entries
## for every map registered in the map registry
## (Operation Function)
func _populate_maps_container():
	# Wait for the map registry to be ready before proceeding
	if not MapManager.is_map_registry_ready:
		await MapManager.map_registry_ready
	
	# Loop through every single map registered in the map registry
	for map in MapManager.map_registry:
		# Create and instantiate a new map entry node
		var new_map_entry = map_entry_template.instantiate()
		
		# Add it inside the maps container so it could be automatically 
		# arranged in the center
		maps_container.add_child(new_map_entry)
		
		# Retrieve the map's registered data
		var map_data = MapManager.map_registry[map]
		
		# Initialize the map entry with its corresponding display information
		new_map_entry.map_data = map_data
		new_map_entry._initialize_map_entry()
	
	# After creation, update the visual layout of the map entries
	_update_map_selection_layout(true)
#endregion
#region SELECTION
## SELECTION
## Updates the currently selected map based on the provided direction
## (Operation Function)
func _change_map_selection(direction: int):
	# Prevent map selection if the player isn't actually on the map select screen
	if ManiaCore.current_hub_screen != "mapselect":
		return
	
	# Retrieve all the map entry nodes inside the maps container
	var map_entries = maps_container.get_children()
	
	# Exit early if no map entries are available
	if map_entries.is_empty():
		return
	
	# Calculate the updated selected map index based on the navigation direction
	var updated_selected_map_idx = current_selected_map_idx + direction
	
	# Prevent navigation beyond the first or last map entry
	if updated_selected_map_idx < 0 or updated_selected_map_idx >= map_entries.size():
		return
	
	# Synchronize the current map selection index with the updated index
	current_selected_map_idx = updated_selected_map_idx
	
	# Synchronize the selected map data with the updated selection index
	current_selected_map_data = map_entries[current_selected_map_idx].map_data
	
	# Refresh the map selection layout to reflect the newly selected map entry
	_update_map_selection_layout()
	
	# Play a UI hover sfx
	ManiaCore.play_hover_sfx()
#endregion
#region UI
## UI:
## Ensures that the map select screen is positioned off screen regardless 
## of any screen size while the player is in the main menu.
## (Operation Function)
func ensure_mapselect_offscreen():
	# Only proceed if the player is at the main menu
	if not ManiaCore.current_hub_screen == "mainmenu":
		return
	# Only proceed once the transition is done playing
	if ToolkitAnimator.is_animation_active("transition_exit_mapselect"):
		return
	
	# Retrieve the value of the player's gui scale setting
	var gui_scale = ManiaUser.get_user_setting("visual/gui_scale")
	# Retrieve the current screen size of the player to 
	# ensure the map select screen will be fully off screen
	var offscreen_position = get_viewport().get_visible_rect().size.x / gui_scale
	
	# Now apply the calculated offscreen position
	position.x = offscreen_position
## UI:
## Updates the visual arrangement of every map entry inside the maps container
## based on their distance from the currently selected map
## (Operation Function)
func _update_map_selection_layout(
	instant_update: bool = false # Whether the changes are applied immediately or animated
):
	# Retrieve all the map entries inside the maps container
	var map_entries = maps_container.get_children()
	
	# Loop through every single map entry inside the maps container
	for map_entry in map_entries:
		# Find the index of this map entry
		var map_entry_idx = map_entries.find(map_entry)
		
		# Disable the map entry from being pressed if isn't the current selected map
		if map_entry_idx != current_selected_map_idx:
			map_entry.disabled = true
		else:
			map_entry.disabled = false
		
		# Calculate the distance of this map entry from the current selected map entry
		var scroll_distance = map_entry_idx - current_selected_map_idx
		
		# Retrieve the selection falloff profile based on the calculated scroll distance
		# (Falls back to the far-distance profile when no matching distance is found)
		var falloff_profile = ManiaConfig.SELECTION_FALLOFF.get(
			"%s_distance" % abs(scroll_distance), ManiaConfig.SELECTION_FALLOFF["far_distance"]
		)
		
		# Retrieve the falloff values for this map entry from the retrieved falloff profile
		var target_opacity = falloff_profile["opacity"]
		var horizontal_offset = falloff_profile["horizontal_offset"]
		var vertical_offset = sign(scroll_distance) * falloff_profile["vertical_offset"]
		var target_scale = falloff_profile["scale"]
		
		# Apply the changes immediately if instant update is turned on
		# or if the scroll distance is way above four
		if instant_update or abs(scroll_distance) > 4:
			map_entry.modulate.a = target_opacity
			map_entry.offset_transform_position = Vector2(horizontal_offset, vertical_offset)
			map_entry.offset_transform_scale = target_scale
		# Otherwise animate it over time
		else:
			# Define the animation
			var animation: Array = [
				# OPACITY:
				ToolkitAnimator.Builder.fade("sequential", 0.4, map_entry, target_opacity,
				Tween.TRANS_QUAD, Tween.EASE_OUT),
				# POSITIONAL OFFSET:
				ToolkitAnimator.Builder.change_property("parallel", 0.4, "offset_transform_position",
				map_entry, Vector2(horizontal_offset, vertical_offset), 
				Tween.TRANS_QUAD, Tween.EASE_OUT),
				# SCALE:
				ToolkitAnimator.Builder.change_property("parallel", 0.4, "offset_transform_scale",
				map_entry, target_scale, Tween.TRANS_QUAD, Tween.EASE_OUT)
			]
			
			# Play the animation
			ToolkitAnimator.play_animation(animation)
#endregion
# ==================================
