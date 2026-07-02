class_name RoomBuilder
extends RefCounted

## Generador de sala rectangular (piso + paredes con colisión, tiles de
## Kenney "Tiny Dungeon") reutilizado por WorldMap y CastleGrounds. Métodos
## estáticos — no requiere instanciarse.

const TILE_SIZE := 16
const TILE_SCALE := 2.0
const EFFECTIVE_TILE := TILE_SIZE * TILE_SCALE

const FLOOR_TEXTURE := preload("res://assets/tiles/tiny_dungeon/floor.png")
const WALL_TEXTURE := preload("res://assets/tiles/tiny_dungeon/wall.png")


## Construye la sala como hijos de `parent` (Node2D). `vegetation` (0-1)
## controla cuántos tiles de pared se dispersan como obstáculos dentro del
## piso; `exclude_cell` (en coordenadas de celda) evita obstáculos cerca de
## ahí, típicamente el punto de aparición del jugador.
static func build(parent: Node2D, cols: int, rows: int, vegetation: float,
		exclude_cell: Vector2, rng: RandomNumberGenerator) -> Dictionary:
	var floor_layer := Node2D.new()
	floor_layer.name = "FloorTiles"
	parent.add_child(floor_layer)
	parent.move_child(floor_layer, 0)

	var wall_layer := Node2D.new()
	wall_layer.name = "WallTiles"
	parent.add_child(wall_layer)
	parent.move_child(wall_layer, 1)

	var obstacle_layer := Node2D.new()
	obstacle_layer.name = "ObstacleTiles"
	parent.add_child(obstacle_layer)
	parent.move_child(obstacle_layer, 2)

	for row in range(rows):
		for col in range(cols):
			var pos := Vector2(col * EFFECTIVE_TILE, row * EFFECTIVE_TILE)
			var is_border := row == 0 or row == rows - 1 or col == 0 or col == cols - 1
			if is_border:
				wall_layer.add_child(make_wall_tile(pos))
				continue

			floor_layer.add_child(make_floor_tile(pos))

			var near_spawn := Vector2(col, row).distance_to(exclude_cell) < 3.0
			if not near_spawn and rng.randf() < vegetation * 0.3:
				obstacle_layer.add_child(make_wall_tile(pos))

	return {"floor": floor_layer, "walls": wall_layer, "obstacles": obstacle_layer}


static func make_floor_tile(pos: Vector2) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = FLOOR_TEXTURE
	sprite.centered = false
	sprite.scale = Vector2(TILE_SCALE, TILE_SCALE)
	sprite.position = pos
	return sprite


static func make_wall_tile(pos: Vector2) -> StaticBody2D:
	var body := StaticBody2D.new()
	body.position = pos
	body.collision_layer = 1
	body.collision_mask = 0

	var sprite := Sprite2D.new()
	sprite.texture = WALL_TEXTURE
	sprite.centered = false
	sprite.scale = Vector2(TILE_SCALE, TILE_SCALE)
	body.add_child(sprite)

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(EFFECTIVE_TILE, EFFECTIVE_TILE)
	shape.shape = rect
	shape.position = Vector2(EFFECTIVE_TILE / 2.0, EFFECTIVE_TILE / 2.0)
	body.add_child(shape)

	return body


static func configure_camera_limits(camera: Camera2D, cols: int, rows: int) -> void:
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = int(cols * EFFECTIVE_TILE)
	camera.limit_bottom = int(rows * EFFECTIVE_TILE)
