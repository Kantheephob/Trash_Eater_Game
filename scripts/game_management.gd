extends Node2D

@export var scroll_speed: float = 200.0
@export var scroll_acceleration: float = 2.0
@export var max_scroll_speed: float = 350.0
@export var chunk_spawn_distance: float = 800.0

# Pre-made chunk scenes
@export var chunk_scenes: Array[PackedScene] = []

# Background tilemap reference
@onready var background_tilemap: TileMap = $GameTilemap

var score: int = 0
var game_over: bool = false
var spawn_position_y: float = -800.0
var distance_traveled: float = 0.0
var background_offset: float = 0.0
var last_spawn_position: float = 0.0

# UI References - will be created dynamically
var ui_layer: CanvasLayer
var score_label: Label
var game_over_label: Label
var player: CharacterBody2D

func _ready():
	print("Game Manager starting...")
	
	# Find player
	player = find_child("Player")
	if not player:
		player = get_node_or_null("Player")
	
	if player:
		player.player_died.connect(_on_player_died)
		print("Found player and connected signal")
	else:
		print("Warning: Player not found!")
	
	# Setup UI
	setup_ui()
	
	# Validate chunk scenes
	if chunk_scenes.size() == 0:
		print("Warning: No chunk scenes assigned!")
	
	spawn_initial_chunks()
	print("Game setup complete")

func setup_ui():
	# Create UI layer
	ui_layer = CanvasLayer.new()
	ui_layer.name = "UI"
	add_child(ui_layer)
	
	# Create score label
	score_label = Label.new()
	score_label.name = "ScoreLabel"
	score_label.text = "Score: 0"
	score_label.position = Vector2(20, 20)
	score_label.add_theme_font_size_override("font_size", 24)
	score_label.add_theme_color_override("font_color", Color.WHITE)
	ui_layer.add_child(score_label)
	
	# Create game over label
	game_over_label = Label.new()
	game_over_label.name = "GameOverLabel"
	game_over_label.text = "GAME OVER\nPress R to Restart"
	game_over_label.position = Vector2(300, 200)
	game_over_label.add_theme_font_size_override("font_size", 32)
	game_over_label.add_theme_color_override("font_color", Color.RED)
	game_over_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	game_over_label.visible = false
	ui_layer.add_child(game_over_label)
	
	print("UI created successfully")

func _physics_process(delta):
	if game_over:
		if Input.is_action_just_pressed("ui_cancel") or Input.is_key_pressed(KEY_R):
			restart_game()
		return
	
	# Increase scroll speed over time
	scroll_speed = min(scroll_speed + scroll_acceleration * delta, max_scroll_speed)
	
	# Track distance traveled
	distance_traveled += scroll_speed * delta
	
	# Move background tilemap
	move_background(delta)
	
	# Move all game objects downward
	move_world_objects(delta)
	
	# Remove objects that are too far down
	cleanup_objects()
	
	# Spawn new chunks continuously
	check_and_spawn_chunks()

func move_background(delta):
	if background_tilemap:
		background_offset += scroll_speed * delta
		background_tilemap.global_position.y = background_offset
		
		var tilemap_height = 1200.0
		if background_offset > tilemap_height:
			background_offset -= tilemap_height

func move_world_objects(delta):
	var objects = get_tree().get_nodes_in_group("game_objects")
	for obj in objects:
		if is_instance_valid(obj):
			obj.global_position.y += scroll_speed * delta

func cleanup_objects():
	var screen_height = get_viewport().get_visible_rect().size.y
	var objects = get_tree().get_nodes_in_group("game_objects")
	for obj in objects:
		if is_instance_valid(obj) and obj.global_position.y > screen_height + 100:
			obj.queue_free()

func spawn_initial_chunks():
	last_spawn_position = spawn_position_y
	for i in range(3):
		var chunk_y = spawn_position_y - (i * chunk_spawn_distance)
		spawn_random_chunk(chunk_y)
		last_spawn_position = chunk_y

func check_and_spawn_chunks():
	var screen_height = get_viewport().get_visible_rect().size.y
	var spawn_threshold = last_spawn_position + chunk_spawn_distance
	
	if distance_traveled > abs(spawn_threshold) - screen_height:
		spawn_position_y = last_spawn_position - chunk_spawn_distance
		spawn_random_chunk(spawn_position_y)
		last_spawn_position = spawn_position_y
		print("New chunk spawned at: ", spawn_position_y)

func spawn_random_chunk(y_position: float):
	if chunk_scenes.size() == 0:
		print("No chunk scenes available!")
		return
	
	var random_index = randi() % chunk_scenes.size()
	var selected_chunk_scene = chunk_scenes[random_index]
	
	if selected_chunk_scene == null:
		print("Warning: Chunk scene at index ", random_index, " is null!")
		return
	
	var temp_chunk = selected_chunk_scene.instantiate()
	extract_objects_from_chunk(temp_chunk, y_position)
	temp_chunk.queue_free()
	
	print("Spawned objects from chunk ", random_index, " at position ", y_position)

func extract_objects_from_chunk(chunk_node: Node, base_y_position: float):
	extract_objects_recursive(chunk_node, base_y_position)

func extract_objects_recursive(node: Node, base_y_position: float):
	# Check if this is a game object
	if node is Area2D or node is RigidBody2D or node is CharacterBody2D or node is StaticBody2D:
		var duplicated_object = node.duplicate()
		var relative_pos = node.position
		
		duplicated_object.global_position = Vector2(
			relative_pos.x,
			base_y_position + relative_pos.y
		)
		
		# Add to game objects group
		duplicated_object.add_to_group("game_objects")
		
		# Connect trash signals with better error handling
		if duplicated_object.has_signal("trash_collected"):
			if not duplicated_object.trash_collected.is_connected(_on_trash_collected):
				duplicated_object.trash_collected.connect(_on_trash_collected)
				print("Connected trash signal for: ", duplicated_object.name)
			# Add to trash group for easy identification
			duplicated_object.add_to_group("trash")
		
		add_child(duplicated_object)
		
		print("Extracted object: ", duplicated_object.name, " at position: ", duplicated_object.global_position)
	
	for child in node.get_children():
		extract_objects_recursive(child, base_y_position)

func _on_trash_collected(points: int):
	score += points
	update_score_display()
	print("Trash collected! Points: ", points, " Total Score: ", score)

func update_score_display():
	if score_label:
		score_label.text = "Score: " + str(score)

func _on_player_died():
	print("Player died - Game Over!")
	game_over = true
	if game_over_label:
		game_over_label.visible = true

func restart_game():
	print("Restarting game...")
	get_tree().reload_current_scene()
