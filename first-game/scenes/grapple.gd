extends Node2D


# Assign these values in inspector, else they will be null
@onready var grapple_anchor: StaticBody2D = $GrappleAnchor
@onready var player_anchor: RigidBody2D = $PlayerAnchor
@onready var rope: Line2D = $Rope
func _ready():
	add_to_group("grappling-hook-system")

# Process to handle player input and swinging
func _process(_delta):
	rope.points[0] = $GrappleAnchor.global_position * rope.global_transform
	rope.points[1] = player_anchor.global_position * rope.global_transform
	
