extends Node3D

const CHUNK_RENDER_DISTANCE = 4

var chunk_script = preload("res://src/scripts/Chunk.gd")
var chunks = {}

func _ready():
	generate_world()

func generate_world():
	for x in range(-CHUNK_RENDER_DISTANCE, CHUNK_RENDER_DISTANCE):
		for z in range(-CHUNK_RENDER_DISTANCE, CHUNK_RENDER_DISTANCE):
			create_chunk(Vector2i(x, z))

func create_chunk(pos: Vector2i):
	if chunks.has(pos):
		return
		
	var chunk = chunk_script.new()
	add_child(chunk)
	chunk.init(pos)
	chunks[pos] = chunk
