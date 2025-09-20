extends CharacterBody2D

@export var move_speed: float = 300.0
@export var acceleration: float = 1500.0
@export var friction: float = 1200.0

signal player_died

# Collision detection area
var player_area: Area2D

func _ready():
	position = Vector2(320, 320)
	name = "Player"
	
	print("=== ENHANCED PLAYER DEBUG START ===")
	print("Player position: ", position)
	print("Player name: ", name)
	
	# Add to player group for easy finding
	add_to_group("player")
	
	# Create collision area for trash/obstacle detection
	setup_collision_detection()
	
	print("=== PLAYER DEBUG END ===")

func setup_collision_detection():
	print("Setting up collision detection...")
	
	# Create Area2D for detection
	player_area = Area2D.new()
	player_area.name = "PlayerArea"
	add_child(player_area)
	
	# Copy collision shape from CharacterBody2D
	if has_node("CollisionShape2D"):
		var body_collision = $CollisionShape2D
		var area_collision = CollisionShape2D.new()
		area_collision.shape = body_collision.shape.duplicate()
		
		# Make detection area slightly larger
		if area_collision.shape is CircleShape2D:
			var original_radius = area_collision.shape.radius
			area_collision.shape.radius *= 1.2
			print("Circle collision - Original: ", original_radius, " New: ", area_collision.shape.radius)
		elif area_collision.shape is RectangleShape2D:
			var original_size = area_collision.shape.size
			area_collision.shape.size *= 1.2
			print("Rectangle collision - Original: ", original_size, " New: ", area_collision.shape.size)
		
		player_area.add_child(area_collision)
		print("✓ Copied collision shape to detection area")
	else:
		print("✗ No CollisionShape2D found on player!")
		# Create default collision for player area
		create_default_player_collision()
	
	# Set collision layers
	player_area.collision_layer = 2   # Player layer
	player_area.collision_mask = 12   # Detect trash (4) + obstacles (8) = 12
	
	# Enable monitoring
	player_area.monitoring = true
	player_area.monitorable = true
	
	print("Player area collision - Layer: ", player_area.collision_layer, " Mask: ", player_area.collision_mask)
	print("Player area monitoring: ", player_area.monitoring, " monitorable: ", player_area.monitorable)
	
	# Connect detection signals
	player_area.area_entered.connect(_on_area_entered)
	player_area.body_entered.connect(_on_body_entered)
	
	print("✓ Connected detection signals")

func create_default_player_collision():
	print("Creating default player collision...")
	var area_collision = CollisionShape2D.new()
	var circle_shape = CircleShape2D.new()
	circle_shape.radius = 40  # Slightly larger than typical player
	area_collision.shape = circle_shape
	player_area.add_child(area_collision)
	print("✓ Default player collision created")

func _physics_process(delta):
	handle_movement(delta)
	move_and_slide()
	
	# Update detection area position
	if player_area:
		player_area.global_position = global_position

func handle_movement(delta):
	# Get input direction from both arrow keys and WASD
	var input_direction = 0.0
	
	# Check arrow keys
	if Input.is_action_pressed("ui_left"):
		input_direction -= 1.0
	if Input.is_action_pressed("ui_right"):
		input_direction += 1.0
	
	# Check A and D keys
	if Input.is_action_pressed("move_left"):  # A key
		input_direction -= 1.0
	if Input.is_action_pressed("move_right"):  # D key
		input_direction += 1.0
	
	# Clamp to prevent over-speed when multiple keys are pressed
	input_direction = clamp(input_direction, -1.0, 1.0)
	
	if input_direction != 0:
		velocity.x = move_toward(velocity.x, input_direction * move_speed, acceleration * delta)
	else:
		velocity.x = move_toward(velocity.x, 0, friction * delta)
	
	# Keep player within screen bounds with smooth movement
	var screen_size = get_viewport().get_visible_rect().size
	var margin = 50
	global_position.x = clamp(global_position.x, margin, screen_size.x - margin)
	
	# Keep player at fixed Y position
	global_position.y = get_viewport().get_visible_rect().size.y * 0.8

func _on_area_entered(area: Area2D):
	print("\n=== ENHANCED AREA DETECTION ===")
	print("Player detected area: ", area.name)
	print("Area position: ", area.global_position)
	print("Player position: ", global_position)
	print("Distance: ", global_position.distance_to(area.global_position))
	print("Area collision layer: ", area.collision_layer)
	print("Area collision mask: ", area.collision_mask)
	print("Area monitoring: ", area.monitoring)
	print("Area monitorable: ", area.monitorable)
	print("Area parent: ", area.get_parent().name if area.get_parent() else "No parent")
	print("Area groups: ", area.get_groups())
	
	# Check collision shape
	if area.has_node("CollisionShape2D"):
		var shape_node = area.get_node("CollisionShape2D")
		print("Area has collision shape: ", shape_node.shape.get_class() if shape_node.shape else "NO SHAPE")
	else:
		print("Area has NO collision shape!")
	
	# Check if it's trash (collision layer 4)
	if area.collision_layer == 4:
		print(">>> DETECTED TRASH! <<<")
		if area.has_signal("trash_collected"):
			print("✓ Area has trash_collected signal")
			# Let the trash handle its own collection
			if area.has_method("collect_trash"):
				print("Calling collect_trash method...")
				area.collect_trash()
			elif area.has_method("_on_body_entered"):
				print("Calling _on_body_entered method...")
				area._on_body_entered(self)
			else:
				print("No collection method found!")
		else:
			print("✗ Area does NOT have trash_collected signal")
	
	# Check if it's obstacle (collision layer 8)
	elif area.collision_layer == 8:
		print(">>> DETECTED OBSTACLE! <<<")
		die()
	
	else:
		print("Unknown collision layer: ", area.collision_layer)
	
	print("=== END ENHANCED AREA DETECTION ===\n")

func _on_body_entered(body):
	print("\n=== BODY DETECTION ===")
	print("Player detected body: ", body.name)
	print("Body type: ", body.get_class())
	print("Body position: ", body.global_position)
	print("Player position: ", global_position)
	print("Distance: ", global_position.distance_to(body.global_position))
	print("=== END BODY DETECTION ===\n")

# Debug method
func _input(event):
	if event.is_action_pressed("ui_cancel"):  # ESC key
		print("\n=== PLAYER STATUS DEBUG ===")
		print("Player position: ", global_position)
		print("Player area position: ", player_area.global_position if player_area else "NO AREA")
		print("Player area monitoring: ", player_area.monitoring if player_area else "NO AREA")
		print("Player area monitorable: ", player_area.monitorable if player_area else "NO AREA")
		print("Nearby trash objects:")
		var trash_objects = get_tree().get_nodes_in_group("trash")
		for trash in trash_objects:
			if is_instance_valid(trash):
				var distance = global_position.distance_to(trash.global_position)
				print("  - ", trash.name, " at distance: ", distance)
		print("=== END PLAYER STATUS DEBUG ===\n")

func die():
	print("\n!!! PLAYER DYING !!!")
	print("Emitting player_died signal...")
	player_died.emit()
	set_physics_process(false)
	
	# Add death effect
	var tween = create_tween()
	tween.tween_property(self, "modulate", Color.RED, 0.5)
	print("Player death sequence started")
