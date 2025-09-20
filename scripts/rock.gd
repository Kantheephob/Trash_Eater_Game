extends Area2D

func _ready():
	# Set collision layers for obstacles
	collision_layer = 8  # Obstacle layer
	collision_mask = 2   # Player layer
	
	# Enable monitoring
	monitoring = true
	monitorable = true
	
	# Connect signals
	area_entered.connect(_on_area_entered)
	body_entered.connect(_on_body_entered)
	
	print("Obstacle setup complete: ", name)

func _on_area_entered(area: Area2D):
	print("Obstacle detected area: ", area.name)
	# Check if it's the player's detection area
	if area.name == "PlayerArea":
		var parent = area.get_parent()
		if parent and parent.name == "Player":
			print("Player hit obstacle!")
			parent.die()

func _on_body_entered(body):
	print("Obstacle detected body: ", body.name)
	if body.name == "Player":
		body.die()
