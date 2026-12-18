extends Node

# ======== TABLE OF CONTENTS ============
## 1: OVERVIEW
## 2: USAGE
## 3: CONFIG
## 4: AUDIO CHANNELS
## 5: INITIALIZATION
## 6: GLOBAL AUDIO PLAYBACK
## 7: CHANNEL CONTROL
## 8: AUDIO BUS MANAGEMENT
## 9: UTILITIES
# =======================================

# ========= USAGE ============
## USAGE:
## - Audio playback is managed through predefined Audio Groups, each containing
## a configurable number of audio channels.
##
## - Each Audio Group is defined through the system's configuration Dictionary,
## specifying the maximum number of audio channels it should contain.
##
## - By default, the Audio System initializes with two Audio Groups:
##   1. music: Contains 3 audio channels.
##   2. sfx: Contains 10 audio channels.
##
## - Audio channels are initialized automatically when the system enters
## the scene tree.
##
## - Audio Groups can be accessed globally through the Toolkit Audio autoload,
## allowing any game system to play and manipulate audio without manually
## managing individual AudioStreamPlayer nodes.
##
## - To play audio, provide an audio source, the target Audio Group,
## and optionally the desired channel index and pitch level.
##
## - If no channel index is specified, the Audio System automatically
## searches for an available channel within the requested Audio Group.
##
## - The automatic selection process skips channels that are currently
## playing audio and selects the first available channel.
##
## - If every channel within the requested Audio Group is occupied,
## playback is rejected and a warning is issued.
##
## - Alternatively, a specific channel can be selected by providing
## its index directly.
##
## - Audio channels are indexed starting from 0. For example, an Audio Group
## containing 3 channels has indices ranging from 0 to 2.
##
## - Passing `-1` as the channel index enables automatic channel selection.
## This behavior is only supported by `play_on_channel()`.
##
## BASIC EXAMPLE:
## - Play an audio source through the first music channel:
# ToolkitAudio.play_on_channel(preload("res://audio/theme.ogg"), "music", 0)
##
## - Play an audio source using automatic channel selection:
# ToolkitAudio.play_on_channel(preload("res://audio/theme.ogg"), "music")
##
## - Play an audio source with a pitch level of 2.0:
# ToolkitAudio.play_on_channel(preload("res://audio/theme.ogg"), "music", 0, false, 2.0)
##
## - Play an audio source that overrides the audio playback of the first music channel
# ToolkitAudio.play_on_channel(preload("res://audio/theme.ogg"), "music", true)
##
## - Stop playback from the first music channel:
# ToolkitAudio.stop_channel_playback("music", 0)
##
## - Pause or resume playback from the first music channel:
# ToolkitAudio.toggle_channel_playback("music", 0)
##
## - Change the volume of the first music channel:
# ToolkitAudio.change_channel_volume("music", 0, 0.5)
##
## - Retrieve the playback progress of the first music channel:
# var progress = ToolkitAudio.get_playback_progress("music", 0)
##
## - Change the playback position to 50% of the audio's duration:
# ToolkitAudio.change_playback_progress("music", 0, 0.5)
##
## - Toggle the looping behavior of the first music channel:
# ToolkitAudio.toggle_channel_loop("music", 0)
##
## - Connect an audio channel's `finished` signal:
# ToolkitAudio.connect_channel_signal("music", 0, "finished", _on_music_finished)
##
## IMPORTANT:
## - Audio Groups and their channel counts are defined through the system's
## configuration before initialization. Changing the configuration after
## initialization does not automatically recreate or resize existing channels.
##
## - Audio Group names are normalized to lowercase, allowing case-insensitive
## group selection when using the Audio System's channel management functions.
##
## - Each Audio Group is assigned a corresponding Audio Bus, which is
## automatically created if it does not already exist.
##
## - Audio Bus names are case-sensitive when accessing them through the
## Audio Bus Management functions.
##
## - A channel cannot play another audio source while it is already playing.
## Explicitly selecting a busy channel rejects the playback request rather
## than interrupting its current audio.
##
## - Automatic channel selection skips busy channels and attempts to find
## another available channel before rejecting the playback request.
##
## - Audio sources are duplicated before being assigned to audio channels,
## preventing playback-specific modifications from directly affecting
## the original AudioStream resource.
##
## - The override playback parameter determines whether to override the current 
## audio playback of the specified audio channel.
##
## - The pitch parameter determines the playback pitch of the assigned
## audio source. Its default value is 1.0, representing normal pitch.
##
## - Channel volume is controlled through linear volume values ranging
## from 0.0 (silent) to 1.0 (maximum linear volume).
##
## - Playback progress is represented as a normalized value ranging
## from 0.0 to 1.0, rather than a playback position in seconds.
##
## - `get_playback_progress()` returns -1.0 if the requested channel
## does not exist or is not actively playing audio.
##
## - `toggle_channel_playback()` returns the channel's resulting pause
## state. It returns null if the requested channel cannot be toggled.
##
## - The looping behavior of WAV audio sources is managed through
## their dedicated loop mode and loop boundary properties.
## Other supported audio stream types use their standard `loop` property.
##
## - WAV loop boundaries are specified in seconds and converted into
## audio sample positions internally.
##
## - Failing to retrieve the volume level of an audio bus will always return 
## a null value regardless if it's a linear or decibel.
##
## - Audio effects can be added to and retrieved from Audio Buses
## through the Audio Bus Management functions.
##
## - Audio effect retrieval returns the runtime AudioEffectInstance,
## rather than the original AudioEffect resource.
##
## - Signal connections are validated to prevent invalid signal names
## and duplicate connections.
##
## - Adding or retrieving an effect from an Audio Bus requires its
## exact bus name and a valid effect index.
##
## - is_channel_busy() normally returns a boolean value, but will return a null 
## value if it encounters an invalid channel idx or audio group.
# ============================

# ========= CONFIG ==============
## The primary configuration reference for the Audio System
var config: Dictionary = {
	"music": {
		"max_channels": 3
	},
	"sfx": {
		"max_channels": 10
	}
}
# ===============================

# ========== AUDIO CHANNELS ================
## Acts as the centralized reference point for audio channels separated by dedicated Audio Groups
var audio_channels: Dictionary = {}
# ==========================================

# ============= FUNCTIONS ================
# GENERAL FUNCTIONS:
func _ready():
	_initialize_system()

# CUSTOM FUNCTIONS:
#region INITIALIZATION
## INITIALIZATION:
## Executes the initialization process, preparing the system for global audio playback,
## channel control, and audio bus management.
## (Main Function)
func _initialize_system():
	# Loop through every single defined audio group in config
	for audio_group in config:
		# Normalize the audio group name to lowercase to ensure case-insensitive matching
		audio_group = audio_group.to_lower()
		# Create the audio group dynamically
		audio_channels[audio_group] = {}
		# Ensures the required audio bus exists for this audio group
		_ensure_bus_exists(audio_group)
		# Create the required audio channels for this audio group
		_initialize_channels(audio_group)
## INITIALIZATION:
## Creates and prepares all required audio channels for runtime audio playback
## (Core Function)
func _initialize_channels(audio_group: String):
	# Retrieve the maximum amount of channels for this audio group defined inside the system's config
	var max_channel_count = config[audio_group]["max_channels"]
	
	# Populate the audio group with channels up to its specified limit
	for channel_idx in range(max_channel_count):
		# Create a new audio channel for this audio group
		var new_channel = AudioStreamPlayer.new()
		
		# Add the newly created channel to the channel list of this audio group and store its reference
		audio_channels[audio_group][channel_idx] = new_channel
		
		# Assign the audio group's bus to the newly created channel
		new_channel.bus = audio_group
		
		# Add the newly created channel to our scene tree
		add_child(new_channel)
## INITIALIZATION:
## Acceps a bus name and ensures that specified audio bus exists at runtime
## (Core Function)
func _ensure_bus_exists(bus_name: String):
	# Validate whether the specified audio bus already exists 
	if AudioServer.get_bus_index(bus_name) == -1:
		# Otherwise create it dynamically at runtime
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, bus_name)
#endregion
#region GLOBAL AUDIO PLAYBACK
## GLOBAL AUDIO PLAYBACK:
## Accepts an audio source and plays it through the specified audio channel
## (Operation Function)
func play_on_channel(
	audio: AudioStream, # The provided audio source
	audio_group: String, # The audio group containing the requested channel
	channel_idx: int = -1, # The index used to locate the requested audio channel
	override_playback: bool = false, # Whether to override the target channel's current audio playback
	pitch: float = 1.0 # An additional pitch value to apply to the audio playback
):
	# Normalize the audio group name to lowercase to ensure case-insensitive matching
	audio_group = audio_group.to_lower()
	
	# Exit early if the channel cannot be found in its designated audio group
	if not channel_exists(audio_group, channel_idx):
		return
	
	# Store the audio channel that will be used for playback
	var target_channel: AudioStreamPlayer
	
	# Play the audio through a non-busy channel if no channel idx was specified
	if channel_idx == -1:
		for channel in audio_channels[audio_group]:
			# Retrieve the audio channel
			var audio_channel = audio_channels[audio_group][channel]
			
			# Check whether the current audio channel isn't busy
			if not audio_channel.is_playing() or audio_channel.stream == null:
				target_channel = audio_channel
				channel_idx = channel # Update the channel idx for debugging messages
				break
		
		 # Ensure that a available channel was found
		if target_channel == null:
			push_warning(("[Toolkit]: It seems that we couldn't find an available audio channel in '%s' " +
			"to play your requested audio in! Please ensure that" +
			"there's an available channel before trying again.")
			% audio_group)
			return
	# Otherwise use the specified channel idx
	else:
		target_channel = audio_channels[audio_group][channel_idx]
	
	# Exit early if the target channel is already active or busy
	if not override_playback:
		if is_channel_busy(audio_group, channel_idx):
			push_error(("[Toolkit]: Channel %d inside the %s audio group is already playing an audio! " +
			"Stop the current playback first before assigning a new audio source")
			% [channel_idx, audio_group])
			return
	
	# Exit early if the provided audio source isn't valid
	if audio == null:
		push_error(("[Toolkit]: The audio source provided on channel %d inside the %s audio group appears to not exist! " +
		"Please assign a valid audio source!")
		% [channel_idx, audio_group])
		return
	
	# Apply the specified pitch value, defaulting to 1.0 (normal pitch)
	target_channel.pitch_scale = pitch
	
	# Assign a unique AudioStream instance to the channel to prevent shared resource modifications
	target_channel.stream = audio.duplicate() as AudioStream
	# Start playback on the target channel
	target_channel.play()
## GLOBAL AUDIO PLAYBACK:
## Stops the audio playback from a requested channel
## (Operation Function)
func stop_channel_playback(
	audio_group: String, # The audio group containing the requested channel
	channel_idx: int # The index used to locate the requested audio channel
):
	# Normalize the audio group name to lowercase to ensure case-insensitive matching
	audio_group = audio_group.to_lower()
	
	# Exit early if the channel cannot be found in its designated audio group
	if not channel_exists(audio_group, channel_idx):
		return
	
	# Retrieve the reference to the channel
	var target_channel = audio_channels[audio_group][channel_idx]
	
	# Exit early if the channel isn't actually active or playing anything
	if not is_channel_busy(audio_group, channel_idx):
		push_warning(("[Toolkit]: Channel %s: You tried stopping a channel that's actually inactive! " +
		"Skipping operation.")
		% channel_idx)
		return
	
	# Stop the channel's current playback
	target_channel.stop()
	# Clear the audio source assigned to the channel
	target_channel.stream = null
## GLOBAL AUDIO PLAYBACK:
## Toggles the audio playback from a requested channel
## (Operation Function)
func toggle_channel_playback(
	audio_group: String, # The audio group containing the requested channel
	channel_idx: int # The index used to locate the requested audio channel
) -> Variant:
	# Normalize the audio group name to lowercase to ensure case-insensitive matching
	audio_group = audio_group.to_lower()
	
	# Exit early if the channel cannot be found in its designated audio group
	if not channel_exists(audio_group, channel_idx):
		return null
	
	# Retrieve the reference to the channel
	var target_channel = audio_channels[audio_group][channel_idx]
	
	# Exit early if the channel isn't actually active or playing anything
	if not is_channel_busy(audio_group, channel_idx):
		push_warning(("[Toolkit]: Channel %s: You tried toggling the playback of a channel that isn't actually active!" +
		"Skipping operation.")
		% channel_idx)
		return null
	
	# Toggle the playback pause state of the target channel
	target_channel.stream_paused = !target_channel.stream_paused
	
	# Return the target channel's current pause state
	return target_channel.stream_paused
## GLOBAL AUDIO PLAYBACK:
## Toggles the looping behavior from a requested channel
## (Operation Function)
func toggle_channel_loop(
	audio_group: String, # The audio group containing the requested channel
	channel_idx: int, # The index used to locate the requested audio channel
	# Arguments specific to WAV audio sources
	loop_method: AudioStreamWAV.LoopMode = 1, # Determines the looping mode used during WAV audio playback
	loop_start: float = -1.0, # Specifies the playback position (in seconds) at which the loop begins
	loop_end: float = -1.0 # Specifies the playback position (in seconds) at which the loop ends
):
	# Normalize the audio group name to lowercase to ensure case-insensitive matching
	audio_group = audio_group.to_lower()
	
	# Exit early if the channel cannot be found in its designated audio group
	if not channel_exists(audio_group, channel_idx):
		return
	
	# Retrieve the reference to the channel
	var target_channel = audio_channels[audio_group][channel_idx]
	
	# Exit early if the target channel has no assigned audio source
	if target_channel.stream == null:
		push_warning(("[Toolkit]: You tried chaning the loop behavior of channel %s inside the %s audio group, " +
		"but it doesn't have an assigned audio source. Skipping operation.")
		% [channel_idx, audio_group])
		return
	
	# Retrieve the audio source assigned to the channel
	var audio_source = target_channel.stream
	
	# Apply WAV-specific looping configuration when the audio source is a .wav file
	if audio_source is AudioStreamWAV:
		# Disable looping if the audio source already has an active loop mode
		if audio_source.loop_mode != AudioStreamWAV.LOOP_DISABLED:
			audio_source.loop_mode = AudioStreamWAV.LOOP_DISABLED
		# Otherwise, enable looping using the provided loop mode and loop playback range
		else:
			# Set the loop mode of the audio source
			audio_source.loop_mode = loop_method
			
			# Retrieve the playback length of the channel's assigned audio source
			var playback_length = audio_source.get_length()
			
			# Ensure loop start and end stay within the track's duration, preventing end from preceding start
			loop_start = clamp(loop_start, 0.0, playback_length)
			loop_end = (
				# Default to the audio's full playback length if the loop's end is unspecified
				playback_length if loop_end < 0.0 else clamp(
					loop_end, loop_start, playback_length
				)
			)
			
			# Convert the loop boundaries from seconds into audio sample positions
			var start_position = int(loop_start * audio_source.mix_rate)
			var end_position = int(loop_end * audio_source.mix_rate)
			
			# Set the loop's starting position
			audio_source.loop_begin = start_position
			
			# Set the loop's ending position
			audio_source.loop_end = end_position
	# Fall back to the standard looping toggle for all other audio stream types
	else:
		audio_source.loop = !audio_source.loop
#endregion
#region CHANNEL CONTROL
## CHANNEL CONTROL:
## Changes the volume of an audio channel
## (Operation Function)
func change_channel_volume(
	audio_group: String, # The audio group containing the requested channel
	channel_idx: int, # The index used to locate the requested audio channel
	volume: float # The target volume level
):
	# Normalize the audio group name to lowercase to ensure case-insensitive matching
	audio_group = audio_group.to_lower()
	
	# Exit early if the channel cannot be found in its designated audio group
	if not channel_exists(audio_group, channel_idx):
		return
	
	# Retrieve the reference to the channel
	var target_channel = audio_channels[audio_group][channel_idx]
	
	# Apply the specified volume level to the target audio channel
	target_channel.volume_linear = clamp(volume, 0.0, 1.0)
## CHANNEL CONTROL:
## Connects a specified audio channel signal to a target callable function
## (Operation Function)
func connect_channel_signal(
	audio_group: String, # The audio group containing the requested channel
	channel_idx: int, # The index used to locate the requested audio channel
	signal_name: String, # The name of the signal to connect
	target_callable: Callable # The function or method that will receive the signal
):
	# Normalize the audio group name to lowercase to ensure case-insensitive matching
	audio_group = audio_group.to_lower()
	
	# Exit early if the channel cannot be found in its designated audio group
	if not channel_exists(audio_group, channel_idx):
		return
	
	# Retrieve the reference to the channel
	var target_channel = audio_channels[audio_group][channel_idx]
	
	# Check whether the specified signal is actually valid
	if not target_channel.has_signal(signal_name):
		push_error(("[Toolkit]: You're trying to connect a signal from channel %s that isn't valid! " +
		"Verify the signal name and check for any typos!")
		% channel_idx)
		return
	
	# Connect the specified signal to the target callable function
	if not target_channel.is_connected(signal_name, target_callable):
		target_channel.connect(signal_name, target_callable)
	else:
		push_warning(("[Toolkit]: You're trying to connect a signal from channel %s that's already connected! " +
		"Skipping operation.")
		% channel_idx)
## CHANNEL CONTROL:
## Disconnects a specified audio channel signal to a target callable function
## (Operation Function)
func disconnect_channel_signal(
	audio_group: String, # The audio group containing the requested channel
	channel_idx: int, # The index used to locate the requested audio channel
	signal_name: String, # The name of the signal to connect
	target_callable: Callable # The function or method that will receive the signal
):
	# Normalize the audio group name to lowercase to ensure case-insensitive matching
	audio_group = audio_group.to_lower()
	
	# Exit early if the channel cannot be found in its designated audio group
	if not channel_exists(audio_group, channel_idx):
		return
	
	# Retrieve the reference to the channel
	var target_channel = audio_channels[audio_group][channel_idx]
	
	# Check whether the specified signal is actually valid
	if not target_channel.has_signal(signal_name):
		push_error(("[Toolkit]: You're trying to diconnect a signal from channel %s that isn't valid! " +
		"Verify the signal name and check for any typos!")
		% channel_idx)
		return
	
	# Disconnect the specified signal to the target callable function
	if target_channel.is_connected(signal_name, target_callable):
		target_channel.disconnect(signal_name, target_callable)
	else:
		push_warning(("[Toolkit]: You're trying to disconnect a signal from channel %s that isn't actually connected! " +
		"Skipping operation.")
		% channel_idx)
## CHANNEL CONTROL:
## Returns the playback progress of an audio channel
## (Operation Function)
func get_playback_progress(
	audio_group: String, # The audio group containing the requested channel
	channel_idx: int, # The index used to locate the requested audio channel
) -> float: 
	# Normalize the audio group name to lowercase to ensure case-insensitive matching
	audio_group = audio_group.to_lower()
	
	# Exit early if the channel cannot be found in its designated audio group
	if not channel_exists(audio_group, channel_idx):
		return -1.0
	
	# Retrieve the reference to the channel
	var target_channel = audio_channels[audio_group][channel_idx]
	
	# Exit early if the channel isn't actually active or playing anything
	if not is_channel_busy(audio_group, channel_idx):
		push_warning(("[Toolkit]: Channel %s: You tried retrieving the playback progress of a channel that isn't active! " +
		"Skipping operation.")
		% channel_idx)
		return -1.0
	
	# Calculate the playback progress of the target channel
	var playback_position = target_channel.get_playback_position()
	var playback_length = target_channel.stream.get_length()
	var playback_progress = playback_position / playback_length
	
	# Return the calculated playback progress
	return playback_progress
## CHANNEL CONTROL:
## Changes the playback progress of an audio channel
## (Operation Function)
func change_playback_progress(
	audio_group: String, # The audio group containing the requested channel
	channel_idx: int, # The index used to locate the requested audio channel
	target_progress: float # The target playback progress in normalized value
):
	# Normalize the audio group name to lowercase to ensure case-insensitive matching
	audio_group = audio_group.to_lower()
	
	# Exit early if the channel cannot be found in its designated audio group
	if not channel_exists(audio_group, channel_idx):
		return -1.0
	
	# Retrieve the reference to the channel
	var target_channel = audio_channels[audio_group][channel_idx]
	
	# Exit early if the channel isn't actually active or playing anything
	if not is_channel_busy(audio_group, channel_idx):
		push_warning(("[Toolkit]: Channel %s: You tried changing the playback progress of a channel that isn't active! " +
		"Skipping operation.")
		% channel_idx)
		return -1.0
	
	# Calculate the new playback position based off the target progress
	var new_playback_position = target_channel.stream.get_length() * clamp(target_progress, 0.0, 1.0)
	# Apply the new calculated playback position
	target_channel.seek(new_playback_position)
#endregion
#region AUDIO BUS MANAGEMENT
## AUDIO BUS MANAGEMENT:
## Changes an audio bus's volume to a specified linear volume level.
## (Please make sure to use the exact bus name or it won't do anything)
## (Operation Function)
func set_bus_volume_linear(
	target_bus: String, # The name of the audio bus that'll receive the volume change
	target_volume: float # The specified volume level (linear value)
):
	# Retrieve the index of the specified audio bus
	var target_bus_idx = AudioServer.get_bus_index(target_bus)
	
	# Check whether the specified audio bus is actually valid
	if target_bus_idx <= -1:
		push_error("[Toolkit]: You're trying to change the linear volume of an audio bus that doesn't actually exist!" +
		"Please check for any typos and assign a valid audio bus!")
		return
	
	# Change the volume level of the specified audio bus
	AudioServer.set_bus_volume_linear(target_bus_idx, target_volume)
## AUDIO BUS MANAGEMENT:
## Retrieves an audio bus's linear volume level.
## (Please make sure to use the exact bus name or it won't do anything)
## (Operation Function)
func get_bus_volume_linear(
	target_bus: String # The name of the audio bus we'll retrieve the volume level of
) -> Variant:
	# Retrieve the index of the specified audio bus
	var target_bus_idx = AudioServer.get_bus_index(target_bus)
	
	# Check whether the specified audio bus is actually valid
	if target_bus_idx <= -1:
		push_error("[Toolkit]: You're trying to retrieve the linear volume of an audio bus that doesn't actually exist!" +
		"Please check for any typos and assign a valid audio bus!")
		return null
	
	# Retrieve the volume level of the specified audio bus
	return AudioServer.get_bus_volume_linear(target_bus_idx)
## AUDIO BUS MANAGEMENT:
## Changes an audio bus's volume to a specified db volume level.
## (Please make sure to use the exact bus name or it won't do anything)
## (Operation Function)
func set_bus_volume_db(
	target_bus: String, # The name of the audio bus that'll receive the volume change
	target_volume: float # The specified volume level (db value)
):
	# Retrieve the index of the specified audio bus
	var target_bus_idx = AudioServer.get_bus_index(target_bus)
	
	# Check whether the specified audio bus is actually valid
	if target_bus_idx <= -1:
		push_error("[Toolkit]: You're trying to change the linear volume of an audio bus that doesn't actually exist!" +
		"Please check for any typos and assign a valid audio bus!")
		return
	
	# Change the volume level of the specified audio bus
	AudioServer.set_bus_volume_db(target_bus_idx, target_volume)
## AUDIO BUS MANAGEMENT:
## Retrieves an audio bus's db volume level.
## (Please make sure to use the exact bus name or it won't do anything)
## (Operation Function)
func get_bus_volume_db(
	target_bus: String # The name of the audio bus we'll retrieve the volume level of
) -> Variant:
	# Retrieve the index of the specified audio bus
	var target_bus_idx = AudioServer.get_bus_index(target_bus)
	
	# Check whether the specified audio bus is actually valid
	if target_bus_idx <= -1:
		push_error("[Toolkit]: You're trying to retrieve the linear volume of an audio bus that doesn't actually exist!" +
		"Please check for any typos and assign a valid audio bus!")
		return null
	
	# Retrieve the volume level of the specified audio bus
	return AudioServer.get_bus_volume_db(target_bus_idx)
## AUDIO BUS MANAGEMENT:
## Applies an audio effect to the specified audio bus by inserting it at a target position.
## (Please make sure to use the exact bus name or it won't do anything)
## (Operation Function)
func add_effect_on_bus(
	target_bus: String, # The name of the audio bus that will receive the effect
	effect: AudioEffect, # The audio effect resource to insert/apply into the target bus
	target_position: int = -1 # The index at which the effect will be inserted
):
	# Retrieve the index of the specified audio bus
	var target_bus_idx = AudioServer.get_bus_index(target_bus)
	
	# Check whether the specified audio bus is actually valid
	if target_bus_idx <= -1:
		push_error("[Toolkit]: You're trying to apply an audio effect to an audio bus that doesn't actually exist!" +
		"Please check for any typos and assign a valid audio bus!")
		return
	
	# Apply the audio effect by inserting it at the target position.
	# If unspecified, simply add it to the very end
	AudioServer.add_bus_effect(target_bus_idx, effect, target_position)
## AUDIO BUS MANAGEMENT:
## Retrieves the runtime instance of an audio effect from an audio bus
## (Please make sure to use the exact bus name or it won't do anything)
## (Operation Function)
func get_effect_on_bus(
	target_bus: String, # The name of the audio bus that has the effect
	effect_idx: int # The index used to locate the requested audio effect
) -> AudioEffectInstance:
	# Retrieve the index of the specified audio bus
	var target_bus_idx = AudioServer.get_bus_index(target_bus)
	
	# Check whether the specified audio bus is actually valid
	if target_bus_idx == -1:
		push_error("[Toolkit]: You're trying to retrieve an audio effect to an audio bus that doesn't actually exist! " +
		"Please check for any typos and assign a valid audio bus!")
		return
	
	# Check whether the provided effect index is actually in range
	if effect_idx < 0 or effect_idx >= AudioServer.get_bus_effect_count(target_bus_idx):
		push_error("[Toolkit]: You're trying to retrieve an invalid audio effect from audio an bus! " +
		"Please verify the provided effect index!")
		return
	
	# Retrieve the audio effect from the target audio bus
	var effect_instance = AudioServer.get_bus_effect_instance(target_bus_idx, effect_idx)
	
	# Return the retrieved audio effect instance
	return effect_instance
#endregion
# ========================================

# ============ UTILITIES =================
#region UTILITIES
## UTILITIES:
## Checks whether the specified audio channel exists within its designated audio group
## (Utility Function)
func channel_exists(
	audio_group: String, # The audio group containing the requested channel
	channel_idx: int # The identifier used to locate the requested audio channel
) -> bool:
	# If the supplied channel idx is -1, read that as unspecified and let the upper function handle it
	if channel_idx == -1:
		return true
	# Check whether the specified audio group exists within the audio channel registry
	if not audio_channels.has(audio_group):
		push_error(("[Toolkit]: The audio group %s doesn't seem to exist! " +
		"Make sure there isn't any typos or verify whether this audio group is actually valid")
		% audio_group)
		return false # Inform about the failed validation
	
	# Check whether the specified channel exists within the requested audio group
	if not audio_channels[audio_group].has(channel_idx):
		push_error(("[Toolkit]: Channel %d doesn't seem to exist inside the %s audio group. " +
		"Are you sure you entered the right channel ID?")
		% [channel_idx, audio_group])
		return false # Inform about the failed validation
	
	# Confirm that the specified audio channel exists within the audio channel registry
	return true
## UTILITIES:
## Retrieves all the available channels in an audio group and returns their channel idx inside an array.
## (Utility Function)
func get_available_channels(
	audio_group: String # The specified audio group to look for available channels.
) -> Array:
	# Normalize the audio group name to lowercase to ensure case-insensitive matching
	audio_group = audio_group.to_lower()
	
	# Check whether the specified audio group exists within the audio channel registry
	if not audio_channels.has(audio_group):
		push_error(("[Toolkit]: The audio group %s doesn't seem to exist! " +
		"Make sure there isn't any typos or verify whether this audio group is actually valid")
		% audio_group)
		return [] # Returns an empty array
	
	# Store all the non-busy channels this function finds
	var available_channels: Array = []
	
	# Iterate through all existing audio channels within the specified audio group
	for channel_idx in audio_channels[audio_group]:
		# Retrieve the reference to the channel's stream player
		var audio_channel = audio_channels[audio_group][channel_idx]
		
		# Check whether it's available or busy
		if not audio_channel.is_playing() or audio_channel.stream == null:
			available_channels.append(channel_idx)
	
	# Return all the available non-busy channels we encountered
	return available_channels
## UTILITIES:
## Checks if a specified audio channel within an audio group is currently active or busy
## (NOTE: It returns a null value as an invalid value)
## (Utility Function)
func is_channel_busy(
	audio_group: String, # The audio group containing the requested channel
	channel_idx: int # The identifier used to locate the requested audio channel
) -> Variant:
	# Normalize the audio group name to lowercase to ensure case-insensitive matching
	audio_group = audio_group.to_lower()
	
	# Exit early if the channel cannot be found in its designated audio group
	if not channel_exists(audio_group, channel_idx):
		push_warning(("[Project.Mania]: It appears that the audio channel '%s' inside the " + 
		"audio group '%s' appears to be nonexistent! Please check for any typos and " + 
		"ensure that you've typed the correct channel idx and audio group!") % 
		[channel_idx, audio_group])
		return null
	
	# Retrieve the audio channel from the audio channels registry
	var target_channel = audio_channels[audio_group][channel_idx]
	
	# Check if the specified audio channel is active or playing anything
	if target_channel.playing and target_channel.stream != null:
		return true
	
	# Return false if the channel isn't active or busy
	return false
#endregion
# ========================================

#TODO: Add a way to change values from an actual effect resource instead of the instance
#TODO: Add a way to remove an effect from a bus
