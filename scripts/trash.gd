extends Area2D

signal trash_collected(points: int)
@export var points: int = 100
var collected: bool = false

func _ready():
	print("\n=== ENHANCED TRASH SETUP ===")
	print("Trash created: ", name)
	print("Position: ", global_position)
	print("Points: ", points)
	
	# Check if we have a collision shape
	var collision_shape = get_node_or_null("CollisionShape2D")
	if collision_shape:
		print("✓ CollisionShape2D found: ", collision_shape.name)
		if collision_shape.shape:
			print("✓ Shape assigned: ", collision_shape.shape.get_class())
		else:
			print("✗ NO SHAPE ASSIGNED TO COLLISION!")
	else:
		print("✗ NO CollisionShape2D FOUND!")
		# Create a default collision shape if missing
		create_default_collision()
	
	# Set collision layers
	collision_layer = 4  # Trash layer
	collision_mask = 2   # Player layer
	
	print("Collision setup - Layer: ", collision_layer, " Mask: ", collision_mask)
	
	# Enable monitoring
	monitoring = true
	monitorable = true
	print("Monitoring: ", monitoring, " Monitorable: ", monitorable)
	
	# Connect signals with error checking
	if not area_entered.is_connected(_on_area_entered):
		area_entered.connect(_on_area_entered)
		print("✓ area_entered signal connected")
	
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
		print("✓ body_entered signal connected")
	
	# Add to trash group for easy identification
	add_to_group("trash")
	
	print("=== TRASH SETUP COMPLETE ===\n")

func create_default_collision():
	print("Creating default collision shape...")
	var collision_shape = CollisionShape2D.new()
	var circle_shape = CircleShape2D.new()
	circle_shape.radius = 32  # Default radius
	collision_shape.shape = circle_shape
	collision_shape.name = "CollisionShape2D"
	add_child(collision_shape)
	print("✓ Default collision shape created")

func _on_area_entered(area: Area2D):
	print("\n--- TRASH: Area entered ---")
	print("Area name: ", area.name)
	print("Area position: ", area.global_position)
	print("Trash position: ", global_position)
	print("Distance: ", global_position.distance_to(area.global_position))
	print("Area parent: ", area.get_parent().name if area.get_parent() else "No parent")
	print("Area collision layer: ", area.collision_layer)
	print("Area collision mask: ", area.collision_mask)
	
	# Check if it's the player's detection area
	if area.name == "PlayerArea":
		var parent = area.get_parent()
		if parent and parent.name == "Player":
			print("CONFIRMED: Player area detected!")
			collect_trash()
		else:
			print("PlayerArea found but parent is not Player")
	else:
		print("Not PlayerArea, ignoring")
	print("--- End trash area detection ---\n")

func _on_body_entered(body):
	print("\n--- TRASH: Body entered ---")
	print("Body name: ", body.name)
	print("Body type: ", body.get_class())
	print("Body position: ", body.global_position)
	print("Trash position: ", global_position)
	print("Distance: ", global_position.distance_to(body.global_position))
	
	if body.name == "Player":
		print("CONFIRMED: Player body detected!")
		collect_trash()
	else:
		print("Not Player, ignoring")
	print("--- End trash body detection ---\n")

func collect_trash():
	if collected:
		print("Trash already collected, ignoring")
		return
		
	collected = true
	print("\n!!! COLLECTING TRASH !!!")
	print("Trash name: ", name)
	print("Points to award: ", points)
	
	# Disable collision immediately
	monitoring = false
	monitorable = false
	
	# Emit signal
	print("Emitting trash_collected signal with points: ", points)
	trash_collected.emit(points)
	print("Signal emitted!")
	
	# Visual feedback
	var original_scale = scale
	var tween = create_tween()
	tween.parallel().tween_property(self, "scale", original_scale * 1.5, 0.1)
	tween.parallel().tween_property(self, "modulate", Color.YELLOW, 0.1)
	tween.tween_property(self, "scale", Vector2.ZERO, 0.2)
	tween.tween_callback(queue_free)
	
	print("Trash collection complete!")

# Test method to verify collision detection
func _input(event):
	if event.is_action_pressed("ui_select"):  # Space key
		print("\n=== TRASH STATUS DEBUG ===")
		print("Name: ", name)
		print("Position: ", global_position)
		print("Collision Layer: ", collision_layer)
		print("Collision Mask: ", collision_mask)
		print("Monitoring: ", monitoring)
		print("Monitorable: ", monitorable)
		print("Has CollisionShape2D: ", has_node("CollisionShape2D"))
		if has_node("CollisionShape2D"):
			var shape = $CollisionShape2D
			print("Shape: ", shape.shape.get_class() if shape.shape else "NO SHAPE")
		print("=== END STATUS DEBUG ===\n")

# Additional method for manual collection
func force_collect():
	collect_trash()
