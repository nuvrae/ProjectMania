extends Control

# ========= LOADED INTERFACES =========
## Stores references to the UI interfaces currently loaded within ManiaHub.
var loaded_interfaces: Dictionary = {}
# ======================================

# ========== FUNCTIONS ================
# GENERAL FUNCTIONS:
func _ready():
	# Register this scene in ManiaTransition's node registry so it can access it at runtime
	ManiaTransition.node_registry["maniahub"] = self
	_initialize_hub()
	ManiaTransition.trigger_transition("enter_hub")
func _input(event):
	# Transitioning from the titlescreen to the mainmenu
	if event is InputEventMouse and event.is_pressed():
		ManiaTransition.trigger_transition("enter_mainmenu")

# CUSTOM FUNCTIONS:
#region INITIALIZATION
## INITIALIZATION:
## Initializes ManiaHub by instantiating its required UI elements,
## components, and interfaces.
## (Main Function)
func _initialize_hub():
	# Load all scenes required by the hub at runtime
	for stage in ManiaConstant.HUB_DEPENDENCIES:
		# While loading, register every single scene dependencies to ManiaTransition's
		# node registry so it can access it
		ManiaTransition.node_registry[stage] = StageRegistry.load_scene(self, stage)
#endregion
# ===========================================
