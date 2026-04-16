extends Node2D

@onready var grapple_anchor: StaticBody2D = $GrappleAnchor
@onready var player_anchor: RigidBody2D = $PlayerAnchor
@onready var rope: Line2D = $Rope
@export var max_range: float = 300.0
@onready var pin_joint: PinJoint2D = $PinJoint2D

@export var rope_change_speed: float = 20.0
@export var min_rope_length: float = 50.0
@export var max_rope_length: float = 300.0

var is_grappling: bool = false
var anchor_world_pos: Vector2 = Vector2.ZERO

func _ready():
	rope.points = [Vector2.ZERO, Vector2.ZERO]
	print("player anchor: ", player_anchor)
	is_grappling = false
	rope.visible = false
	player_anchor.lock_rotation = false

func try_fire_grapple():
	print("2")
	player_anchor.rotation = 0.0
	player_anchor.global_position = get_parent().global_position
	player_anchor.linear_velocity = get_parent().velocity
	# rope.visible = true
	
	var space_state = get_world_2d().direct_space_state
	var mouse_pos = get_viewport().get_mouse_position()
	var mouse_world = get_canvas_transform().affine_inverse() * mouse_pos
	var to_mouse = mouse_world - player_anchor.global_position
	var target = player_anchor.global_position + to_mouse.normalized() * min(to_mouse.length(), max_range)
	
	var query = PhysicsRayQueryParameters2D.create(
		player_anchor.global_position,
		target,
		4
	)
	query.exclude = [player_anchor]
	
	var result = space_state.intersect_ray(query)
	
	if result:
		anchor_world_pos = result.position
		is_grappling = true
		rope.visible = true
		pin_joint.node_a = grapple_anchor.get_path()
		pin_joint.node_b = player_anchor.get_path()
		get_parent().current_state = get_parent().State.SWINGING

func _process(_delta):
	if is_grappling:
		player_anchor.get_node("CollisionShape2D").disabled = false
		grapple_anchor.global_position = anchor_world_pos
	else:
		player_anchor.get_node("CollisionShape2D").disabled = true
		player_anchor.rotation = 0.0
		player_anchor.global_position = get_parent().global_position
		player_anchor.linear_velocity = get_parent().velocity

	rope.points[0] = rope.to_local(grapple_anchor.global_position)
	rope.points[1] = rope.to_local(player_anchor.global_position)

func detach():
	is_grappling = false
	pin_joint.node_a = ""
	pin_joint.node_b = ""
	rope.visible = false
