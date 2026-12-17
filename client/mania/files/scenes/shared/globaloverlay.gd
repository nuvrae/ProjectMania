extends Control

# ========== CHILD NODES =============
# INFORMATION:
@onready var performance_metrics: Label = $PerformanceMetrics
# SOCIALS:
@onready var discord_btn: Button = $Socials/Discord
@onready var twitter_btn: Button = $Socials/Twitter
@onready var youtube_btn: Button = $Socials/Youtube
# ====================================

# =========== FUNCTIONS ==============
# GENERAL FUNCTIONS:
func _ready():
	_initialize_assets()
func _process(delta):
	_display_performance_metrics(delta)

# CUSTOM FUNCTIONS:
#region INITIALIZATION
## INITIALIZATION:
## Prepares and dynamically applies built-in game assets, including
## textures and fonts for runtime presentation.
## (Operation Function)
func _initialize_assets():
	# Applying fonts
	AssetManager.apply_font(performance_metrics, "oxanium_bold")
	## Applying textures
	AssetManager.apply_atlas_region(discord_btn.icon, "gui_icons", "gui_icons.json", "discord")
	AssetManager.apply_atlas_region(twitter_btn.icon, "gui_icons", "gui_icons.json", "twitter")
	AssetManager.apply_atlas_region(youtube_btn.icon, "gui_icons", "gui_icons.json", "youtube")
#endregion
#region INFORMATION
## INFORMATION:
## Display the game's technical performance metric information during runtime
## (Operation Function)
func _display_performance_metrics(delta):
	# Calculate and retrieve the game's current fps, frame time, and process time
	var fps = snappedf(Performance.get_monitor(Performance.TIME_FPS), 0.1)
	var frame_time = snappedf(delta * 1000.0, 0.1)
	var process_time = snappedf(Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, 0.1)
	
	# Display the retrieved and calculated performance metric
	performance_metrics.text = "FPS: %s\nFrame Time: %sms\nProcess Time: %sms" % [
		fps, frame_time, process_time
	]
#endregion
# ======================================
