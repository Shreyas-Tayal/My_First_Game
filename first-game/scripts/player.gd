extends CharacterBody2D

const SPEED = 170.0
const JUMP_VELOCITY = -300.0

const GRAVITY = 18

const WALL_SLIDE_SPEED = 30
const WALL_JUMP_FORCE = 100
var wall_contact_coyote: float = 0.0
const WALL_CONTACT_COYOTE_TIME: float = 0.1
var wall_jump_lock: float = 0.0
const WALL_JUMP_LOCK_TIME: float = 0.1

var look_dir_x:int = 0

enum State { NORMAL, SWINGING }
var current_state = State.NORMAL
@onready var grapple_system = $GrapplingHookSystem

func _ready():
	print("grapple system: ", grapple_system)

func _physics_process(delta: float):
	if (current_state == State.SWINGING):
		_process_swinging()
		return
	_process_normal(delta)

func _process_normal(delta):
	# Handle jump.
	if is_on_floor() or (wall_contact_coyote > 0.0 and look_dir_x != 0):
		if Input.is_action_just_pressed("jump"):
			velocity.y = JUMP_VELOCITY
			if wall_contact_coyote > 0.0:
				velocity.x = - look_dir_x * WALL_JUMP_FORCE
				wall_jump_lock = WALL_JUMP_LOCK_TIME
				wall_contact_coyote = 0.0
				
	if wall_jump_lock > 0.0:
		wall_jump_lock -= delta
	else:
		# Get the input direction and handle the movement/deceleration.
		var direction := Input.get_axis("move_left", "move_right")
		if direction:
			velocity.x = direction * SPEED
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED)

	# Wall slide
	if not is_on_floor() and velocity.y>0 and is_on_wall():
		if look_dir_x == 0:
			look_dir_x = sign(velocity.x)
		wall_contact_coyote = WALL_CONTACT_COYOTE_TIME
		velocity.y = WALL_SLIDE_SPEED
	else:
		wall_contact_coyote -= delta
		velocity.y += GRAVITY
		look_dir_x = 0

	if Input.is_action_just_pressed("shoot_grapple"):
		print("1")
		grapple_system.try_fire_grapple()
		
	move_and_slide()

func _process_swinging():
	# alredy swinging
	# only listen for release input

	if Input.is_action_just_pressed("jump"):
		current_state = State.NORMAL
		grapple_system.detach()
