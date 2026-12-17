extends Resource
class_name AnimatorData

# ========== OVERVIEW ==============
## Defines an animation's complete timeline within a single .tres resource.
## (Saved .tres animation resources cannot store a target node reference.
## However, a target node can still be assigned at runtime when the
## animation resource is created through another script)
# ==================================

# ========== PROPERTIES =============
## Stores the complete sequence of keyframes that make up an animation
@export var timeline: Array = []
# ===================================
