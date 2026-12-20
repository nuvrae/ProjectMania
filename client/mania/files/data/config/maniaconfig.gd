extends Node

# ========= OVERVIEW ==============
## MANIACONFIG:
## - Mania Config is Project.Mania's centralized configuration manager that's responsible
## for defining and storing shared assignments, configuration, and settings throughout the game.
# =================================

# ========== DISPLAY =============
## The maximum limit the game could ever scale up to.
const MAXIMUM_GUI_SCALE: float = 1.0
## The minimum limit the game could ever scale down to.
const MINIMUM_GUI_SCALE: float = 0.9
# ================================

# ======= AUDIO ROUTING ==========
## AUDIO ROUTING:
## - Defines the audio channel assignments for different parts of the game,
## ensuring consistent and organized audio routing across Project.Mania.
# MUSIC:
const JUKEBOX_CHANNEL: int = 0
const GAMEPLAY_MUSIC_CHANNEL: int = 1
# SFX:
const UI_SFX_CHANNEL: int = 0
const UI_HOVER_CHANNEL: int = 1
const UI_CONFIRM_CHANNEL: int = 2
const UI_ERROR_CHANNEL: int = 3
# ================================

# ======= Z_INDEX ROUTING =========
## Z_INDEX ROUTING:
## - Defines the z_index assignments for different parts of the game,
## ensuring consistent and organized z_index routing across Project.Mania.
# SHARED:
const Z_JUKEBOX: int = 100
const Z_MUSIC_VISUALIZER: int = 20
const Z_BACKGROUND: int = 0
const Z_GLOBALOVERLAY: int = 2
const Z_NAVIGATIONBAR: int = 99
# INTERFACES:
const Z_MAIN_MENU: int = 10
const Z_PROFILE_MENU: int = 15
const Z_EDITOR_MENU: int = 15
const Z_SETTINGS: int = 200
const Z_MAP_SELECT: int = 15
const Z_TITLESCREEN: int = 5
# ====================================

# ========== JUKEBOX ==============
## The maximum number of songs that can be added to the jukebox playlist
## when it is initialized at runtime.
const MAX_JUKEBOX_PLAYLIST_SIZE: int = 10
# =================================

# ========== MUSIC VISUALIZER ===============
## The configuration settings for the music visualizer
# BARS:
const BAR_WIDTH: float = 12.0 # The default width of a single bar
const BAR_MIN_HEIGHT: float = 3.0 # The minimum height of a single bar at its lowest
const BAR_MAX_HEIGHT: float = 120 # The maximum height of a bar at its peakest
const BAR_COUNT: int = 64 # The number of bars created upon runtime
const BARS_ROTATION_SPEED: float = 0.2 # How fast the visualizer rotates
const BAR_INTENSITY: float = 0.7 # How intense each bars react to audio frequencies
const BAR_SMOOTH: float = 0.5 # How smooth each bars react to audio frequencies
# AUDIO FREQUENCY:
const VISUALIZER_MIN_FREQ: float = 20.0 # The minimum frequency the visualizer covers
const VISUALIZER_MAX_FREQ: float = 20000.0 # The maximum frequency the visualizer covers
const VISUALIZER_MAGNITUDE_SCALE: float = 1000.0 # Makes movement on the visualizer more visible
# VISUALIZER:
const VISUALIZER_SIZE: float = 181.5 # Defines the visualizer's size, affecting only the generated bars
const VISUALIZER_EFFECT_IDX: int = 0 # Defines where the spectrum analyzer effect is inside the music audio bus
# BOP:
const BOP_MIN_FREQ: float = 20.0 # The minimum frequency the visualizer bop covers
const BOP_MAX_FREQ: float = 250.0 # The maximum frequency the visualizer bop covers
const BOP_THRESHOLD: float = 0.1 # The minimum bop threshold for the bop to happen
const BOP_MAX_MAGNITUDE: float = 1.0 # The magnitude at which the visualizer reaches maximum response
const BOP_INTENSITY: float = 8.0 # How strongly the bop responds to magnitude levels
const BOP_MIN_SCALE_MULTIPLIER: float = 1.08 # The minimum scale multiplier applied during a bop
const BOP_MAX_SCALE_MULTIPLIER: float = 1.1 # The maximum scale multiplier applied during a bop
# ===========================================

# ============ LOOKUP TABLES ================
## LOOKUP TABLES:
## - Predefined lookup tables containing configuration values and property mappings.
# SELECTION FALLOFF:
const SELECTION_FALLOFF: Dictionary = {
	"0_distance": {
		"opacity": 1.0,
		"horizontal_offset": 0.0,
		"vertical_offset": 0.0,
		"scale": Vector2(1.2, 1.2)
	},
	"1_distance": {
		"opacity": 0.9,
		"horizontal_offset": 46.8,
		"vertical_offset": 211.3,
		"scale": Vector2.ONE
	},
	"2_distance": {
		"opacity": 0.64,
		"horizontal_offset": 178.6,
		"vertical_offset": 383.0,
		"scale": Vector2.ONE
	},
	"3_distance": {
		"opacity": 0.0,
		"horizontal_offset": 370.6,
		"vertical_offset": 483.0,
		"scale": Vector2.ONE
	},
	"far_distance": {
		"opacity": 0.0,
		"horizontal_offset": 586.8,
		"vertical_offset": 492.4,
		"scale": Vector2.ZERO
	},
}
# ===========================================
