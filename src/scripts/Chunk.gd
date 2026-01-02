extends StaticBody3D

const CHUNK_SIZE = 16
const CHUNK_HEIGHT = 64

var noise = FastNoiseLite.new()
var chunk_position = Vector2i()

func _ready():
	var mesh_instance = MeshInstance3D.new()
	mesh_instance.name = "MeshInstance3D"
	add_child(mesh_instance)
	
	noise.seed = 1337
	noise.frequency = 0.02
	noise.noise_type = FastNoiseLite.TYPE_PERLIN

func init(pos: Vector2i):
	chunk_position = pos
	position = Vector3(chunk_position.x * CHUNK_SIZE, 0, chunk_position.y * CHUNK_SIZE)
	generate_chunk()

func generate_chunk():
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	
	# Basic material
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0.2, 0.8, 0.2) # Grass green
	mat.roughness = 1.0
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	st.set_material(mat)
	
	for x in range(CHUNK_SIZE):
		for y in range(CHUNK_HEIGHT):
			for z in range(CHUNK_SIZE):
				if should_place_block(x, y, z):
					create_block(x, y, z, st)
	
	st.generate_normals()
	var mesh = st.commit()
	$MeshInstance3D.mesh = mesh
	
	# Create collision shape
	var shape = mesh.create_trimesh_shape()
	var collision_shape = CollisionShape3D.new()
	collision_shape.shape = shape
	add_child(collision_shape)

func should_place_block(x, y, z):
	var global_x = (chunk_position.x * CHUNK_SIZE) + x
	var global_z = (chunk_position.y * CHUNK_SIZE) + z
	
	var height = int((noise.get_noise_2d(global_x, global_z) + 1.0) * 0.5 * (CHUNK_HEIGHT / 2)) + 10
	
	return y <= height

func create_block(x, y, z, st):
	var offset = Vector3(x, y, z)
	
	# Top
	if not should_place_block_local(x, y + 1, z):
		st.set_uv(Vector2(0, 0))
		st.add_vertex(Vector3(0, 1, 0) + offset)
		st.set_uv(Vector2(0, 1))
		st.add_vertex(Vector3(0, 1, 1) + offset)
		st.set_uv(Vector2(1, 1))
		st.add_vertex(Vector3(1, 1, 1) + offset)
		
		st.set_uv(Vector2(0, 0))
		st.add_vertex(Vector3(0, 1, 0) + offset)
		st.set_uv(Vector2(1, 1))
		st.add_vertex(Vector3(1, 1, 1) + offset)
		st.set_uv(Vector2(1, 0))
		st.add_vertex(Vector3(1, 1, 0) + offset)

	# Bottom
	if not should_place_block_local(x, y - 1, z):
		st.set_uv(Vector2(0, 0))
		st.add_vertex(Vector3(0, 0, 1) + offset)
		st.set_uv(Vector2(0, 1))
		st.add_vertex(Vector3(1, 0, 0) + offset)
		st.set_uv(Vector2(1, 1))
		st.add_vertex(Vector3(0, 0, 0) + offset)
		
		st.set_uv(Vector2(0, 0))
		st.add_vertex(Vector3(0, 0, 1) + offset)
		st.set_uv(Vector2(1, 1))
		st.add_vertex(Vector3(1, 0, 1) + offset)
		st.set_uv(Vector2(1, 0))
		st.add_vertex(Vector3(1, 0, 0) + offset)

	# Left
	if not should_place_block_local(x - 1, y, z):
		st.set_uv(Vector2(0, 0))
		st.add_vertex(Vector3(0, 1, 0) + offset)
		st.set_uv(Vector2(0, 1))
		st.add_vertex(Vector3(0, 0, 0) + offset)
		st.set_uv(Vector2(1, 1))
		st.add_vertex(Vector3(0, 0, 1) + offset)
		
		st.set_uv(Vector2(0, 0))
		st.add_vertex(Vector3(0, 1, 0) + offset)
		st.set_uv(Vector2(1, 1))
		st.add_vertex(Vector3(0, 0, 1) + offset)
		st.set_uv(Vector2(1, 0))
		st.add_vertex(Vector3(0, 1, 1) + offset)

	# Right
	if not should_place_block_local(x + 1, y, z):
		st.set_uv(Vector2(0, 0))
		st.add_vertex(Vector3(1, 1, 1) + offset)
		st.set_uv(Vector2(0, 1))
		st.add_vertex(Vector3(1, 0, 1) + offset)
		st.set_uv(Vector2(1, 1))
		st.add_vertex(Vector3(1, 0, 0) + offset)
		
		st.set_uv(Vector2(0, 0))
		st.add_vertex(Vector3(1, 1, 1) + offset)
		st.set_uv(Vector2(1, 1))
		st.add_vertex(Vector3(1, 0, 0) + offset)
		st.set_uv(Vector2(1, 0))
		st.add_vertex(Vector3(1, 1, 0) + offset)

	# Front (Z+)
	if not should_place_block_local(x, y, z + 1):
		st.set_uv(Vector2(0, 0))
		st.add_vertex(Vector3(0, 1, 1) + offset)
		st.set_uv(Vector2(0, 1))
		st.add_vertex(Vector3(0, 0, 1) + offset)
		st.set_uv(Vector2(1, 1))
		st.add_vertex(Vector3(1, 0, 1) + offset)
		
		st.set_uv(Vector2(0, 0))
		st.add_vertex(Vector3(0, 1, 1) + offset)
		st.set_uv(Vector2(1, 1))
		st.add_vertex(Vector3(1, 0, 1) + offset)
		st.set_uv(Vector2(1, 0))
		st.add_vertex(Vector3(1, 1, 1) + offset)

	# Back (Z-)
	if not should_place_block_local(x, y, z - 1):
		st.set_uv(Vector2(0, 0))
		st.add_vertex(Vector3(1, 1, 0) + offset)
		st.set_uv(Vector2(0, 1))
		st.add_vertex(Vector3(1, 0, 0) + offset)
		st.set_uv(Vector2(1, 1))
		st.add_vertex(Vector3(0, 0, 0) + offset)
		
		st.set_uv(Vector2(0, 0))
		st.add_vertex(Vector3(1, 1, 0) + offset)
		st.set_uv(Vector2(1, 1))
		st.add_vertex(Vector3(0, 0, 0) + offset)
		st.set_uv(Vector2(1, 0))
		st.add_vertex(Vector3(0, 1, 0) + offset)

func should_place_block_local(x, y, z):
	return should_place_block(x, y, z)
