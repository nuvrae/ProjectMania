extends Control

# ========== CHILD NODES ==============
@onready var bars_container: Control = $Logo/Bars
@onready var logo: TextureRect = $Logo
# =====================================

# ========= REFERENCES ==============
## This is the analyzer the visualizer uses to access frequency data from songs playing through
## the Music audio bus
var spectrum_analyzer: AudioEffectInstance
# ===================================

# ========= RUNTIME DATA ==============
## A lookup table that tells each visualizer bar their frequency range
var frequency_mapping: Dictionary = {}
## A switch that tells the visualizer whether to bop or not
var bop_enabled: bool = true
# =====================================

# =========== FUNCTIONS ==============
# GENERAL FUNCTIONS:
func _ready():
	# Create the spectrum analyzer effect required for the visualizer to actually function
	ToolkitAudio.add_effect_on_bus("music", AudioEffectSpectrumAnalyzer.new(), ManiaConfig.VISUALIZER_EFFECT_IDX)
	# Get the analyzer's runtime instance
	spectrum_analyzer = ToolkitAudio.get_effect_on_bus("music", ManiaConfig.VISUALIZER_EFFECT_IDX)
	
	_create_bars()
	_start_bopping()
func _process(delta):
	# Rotate the visualizer
	bars_container.rotation += ManiaConfig.BARS_ROTATION_SPEED * delta
	_animate_bars()
	# Ensure that while the player is at the map select screen
	# the visualizer is always off screen
	ensure_visualizer_offscreen()

# CUSTOM FUNCTIONS:
#region MUSIC VISUALIZER
## MUSIC VISUALIZER:
## Dynamically generates the visualizer bars, each representing a specific frequency band
## (Core Function)
func _create_bars():
	for bar in range(ManiaConfig.BAR_COUNT):
		# Create a new visualizer bar
		var new_bar = ColorRect.new()
		
		# Arranging and distributing each created visualizer bar in a circle around a center point
		var center_point = Vector2(0.0, 0.0) # Define the center point relative to its parent
		# Calculate the assigned angular spacing for each bar to get to their distributed position
		var angular_spacing = 360.0 / ManiaConfig.BAR_COUNT 
		# Determines the current bar's rotation based on its index
		var bar_rotation = deg_to_rad(bar * angular_spacing)
		# Calculate the growh direction for each bar (which is away from the center)
		var grow_direction = Vector2.DOWN.rotated(bar_rotation)
		
		# Initializing the properties of the newly created visualizer bar
		new_bar.size.x = ManiaConfig.BAR_WIDTH
		new_bar.custom_minimum_size.y = ManiaConfig.BAR_MIN_HEIGHT # Prevents the bar from completely disappearing
		new_bar.rotation = bar_rotation # Apply the calculated bar rotation
		# And then place each bar to their distributed position
		new_bar.position = center_point + grow_direction * ManiaConfig.VISUALIZER_SIZE
		
		# Add the generated bars to our scene tree
		bars_container.add_child(new_bar)
	
	# Assign each visualizer bar to a frequency range
	_assign_bar_frequency_range()
## MUSIC VISUALIZER:
## Responsible for assigning each visualizer bar to a specific frequency range
## (Core Function)
func _assign_bar_frequency_range():
	for bar_idx in bars_container.get_child_count():
		# Calculate each bar's position along the frequency range
		var start_normalized = float(bar_idx) / float(ManiaConfig.BAR_COUNT)
		var end_normalized = float(bar_idx + 1) / float(ManiaConfig.BAR_COUNT)
		
		# Use that position to determine the start/end frequencies the bar covers logarithmically
		var start_band = ManiaConfig.VISUALIZER_MIN_FREQ * pow(
			ManiaConfig.VISUALIZER_MAX_FREQ / ManiaConfig.VISUALIZER_MIN_FREQ, start_normalized)
		var end_band = ManiaConfig.VISUALIZER_MIN_FREQ * pow(
			ManiaConfig.VISUALIZER_MAX_FREQ / ManiaConfig.VISUALIZER_MIN_FREQ, end_normalized)
		
		# Store the calculated frequency range to our frequency map
		frequency_mapping[bar_idx] = {
			"start": start_band,
			"end": end_band
		}
## MUSIC VISUALIZER:
## Assign each visualizer bar to a specific frequency band and make them react to it
## (Core Function)
func _animate_bars():
	# Return early if our spectrum analyzer failed to be created
	if spectrum_analyzer == null:
		return
	
	for bar_idx in bars_container.get_child_count():
		# Get the magnitude level of the frequency band each bar is assigned to
		var band_magnitude = spectrum_analyzer.get_magnitude_for_frequency_range(
			frequency_mapping[bar_idx]["start"], 
			frequency_mapping[bar_idx]["end"]
		).length()
		# This tells the function how strong or promiment audio frequencies are within the frequency bands
		# assigned to each bars
		
		# Adjusting the height of each bar to reflect that magnitude level
		var bar_height = (band_magnitude * ManiaConfig.VISUALIZER_MAGNITUDE_SCALE) * ManiaConfig.BAR_INTENSITY
		# Prevent the height from overshooting to the set maximum height
		bar_height = clamp(bar_height, 0.0, ManiaConfig.BAR_MAX_HEIGHT)
		
		# Animating the actual bar node
		var bar = bars_container.get_child(bar_idx)
		bar.size.y = lerp(bar.size.y, bar_height, ManiaConfig.BAR_SMOOTH)
## MUSIC VISUALIZER:
## Continuously bops the visualizer in response to low-mid frequency bands.
## Runs independently through a continuous loop.
## (Core Function)
func _start_bopping():
	# Return early if our spectrum analyzer failed to be created
	if spectrum_analyzer == null:
		return
	
	# Define local variables
	var previous_bop_scale: Vector2 # The scale applied during a bop
	var base_scale: Vector2 # The scale to return to when there is no bop
	
	# Initializing local variables
	previous_bop_scale = logo.scale
	base_scale = logo.scale
	
	# We'll use an independent loop instead of putting it in our _process function
	# This allows the loop to still access our local variables without having to manage it
	# outside of our function
	while bop_enabled:
		# BEFORE ANYTHING, check if the base_scale was modified externally
		# either outside this function or script
		if base_scale != logo.scale and previous_bop_scale != logo.scale:
			# Also check that our previous_bop_scale isn't the same as our current applied scale
			base_scale = logo.scale
		
		# Get the magnitude level of the low-mid frequency bands
		var bop_magnitude = spectrum_analyzer.get_magnitude_for_frequency_range(
			ManiaConfig.BOP_MIN_FREQ,
			ManiaConfig.BOP_MAX_FREQ,
			AudioEffectSpectrumAnalyzerInstance.MAGNITUDE_MAX # Specifically retrieve the maximum magnitude level
		).length()
		
		# Calculate the intensity of the bop based on the magnitude level
		var bop_strength = inverse_lerp(ManiaConfig.BOP_THRESHOLD, ManiaConfig.BOP_MAX_MAGNITUDE, bop_magnitude) * ManiaConfig.BOP_INTENSITY
		# Prevent the strength from overshooting or going into the negatives
		bop_strength = clamp(bop_strength, 0.0, 1.0)
		
		# Create a temporary variable that'll store the newly calculated bop scale
		var new_bop_scale: Vector2
		
		# Once the bop magnitude reaches the minimum threshold, trigger the bop
		if bop_magnitude > ManiaConfig.BOP_THRESHOLD:
			var target_scale: Vector2
			
			# Randomly dampen the target scale of our visualizer if the maximum bop strength is reached
			if bop_strength >= 1.0:
				target_scale = base_scale * randf_range(
					ManiaConfig.BOP_MIN_SCALE_MULTIPLIER, ManiaConfig.BOP_MAX_SCALE_MULTIPLIER)
			# Otherwise use the default bop scale multiplier
			else:
				target_scale = base_scale * ManiaConfig.BOP_MAX_SCALE_MULTIPLIER
			
			new_bop_scale = lerp(logo.scale, target_scale, bop_strength)
			logo.scale = new_bop_scale
		# Otherwise slowly return to our base scale
		else:
			new_bop_scale = lerp(logo.scale, base_scale, 0.1)
			logo.scale = new_bop_scale
		
		# Update our previous bop scale tracker
		previous_bop_scale = new_bop_scale
		
		# Wait for the next frame before running the entire loop again
		await get_tree().process_frame
#endregion
#region UI
## UI:
## Ensures that the music visualizer is positioned off screen regardless of
## any screen size while the player is in the map select screen.
## (Operation Function)
func ensure_visualizer_offscreen():
	return
	
	# Only proceed if the player is at the map select screen
	if not ManiaCore.current_hub_screen == "mapselect":
		return
	# Only proceed once the transition is done playing
	if ToolkitAnimator.is_animation_active("transition_enter_mapselect"):
		return
	
	# Retrieve the value of the player's gui scale setting
	var gui_scale = ManiaUser.get_user_setting("visual/gui_scale")
	# Retrieve the current screen size of the player to 
	# ensure the music visualizer will be fully off screen
	var offscreen_position = -get_viewport().get_visible_rect().size.x / gui_scale
	
	# Now apply the calculated offscreen position
	position.x = offscreen_position
#endregion
# =======================================
