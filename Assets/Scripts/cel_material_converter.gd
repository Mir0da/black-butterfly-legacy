extends RefCounted
#Baut aus einem vorhandenen Material ein Cel-Shader-Material.
#Albedo-Textur, Farbe, Normal- und Roughness-Map bleiben erhalten.

const SHADER_TEXTURED := "res://shaders/cel/cel-shader-textured.gdshader" #Normal + Roughness
const SHADER_BASE := "res://shaders/cel/cel-shader-base.gdshader" #nur Farbe und Albedo
const OUTLINE_MATERIAL := "res://shaders/cel/materials/outline_material.tres"

static func convert_tree(root: Node) -> int:
	var count := 0
	for mesh_instance in find_meshes(root):
		count += convert_mesh(mesh_instance)
	return count

static func convert_mesh(mesh_instance: MeshInstance3D) -> int:
	if mesh_instance.mesh == null:
		return 0
	var count := 0
	for surface in mesh_instance.mesh.get_surface_count():
		var original := mesh_instance.get_surface_override_material(surface)
		if original == null:
			original = mesh_instance.mesh.surface_get_material(surface)
		var cel := build_material(original)
		if cel == null: #Kein Standardmaterial, z.B. schon ein ShaderMaterial
			continue
		mesh_instance.set_surface_override_material(surface, cel)
		count += 1
	return count

static func build_material(source: Material) -> ShaderMaterial:
	if not source is BaseMaterial3D:
		return null
	var std := source as BaseMaterial3D
	if std.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
		#Blaetter und Bilder brauchen Alpha, das kann nur eine Shader-Kopie mit USE_ALPHA
		return null
	var has_normal := std.normal_enabled and std.normal_texture != null
	var cel := ShaderMaterial.new()
	cel.shader = load(SHADER_TEXTURED if has_normal else SHADER_BASE)
	cel.next_pass = load(OUTLINE_MATERIAL)
	cel.set_shader_parameter("color", std.albedo_color) #wird mit der Textur multipliziert
	cel.set_shader_parameter("base_texture", std.albedo_texture)
	cel.set_shader_parameter("specular", Color(0, 0, 0, 0)) #Glanz aus, sonst "nass"
	cel.set_shader_parameter("metallic", std.metallic)
	cel.set_shader_parameter("roughness", std.roughness)
	if std.roughness_texture != null:
		#glTF packt G = Roughness und B = Metallic, der Shader liest den R-Kanal
		cel.set_shader_parameter("texture_surface", std.roughness_texture)
	if has_normal:
		cel.set_shader_parameter("normal_map", std.normal_texture)
		cel.set_shader_parameter("normal_scale", std.normal_scale)
	if std.uv1_scale != Vector3.ONE or std.uv1_offset != Vector3.ZERO:
		cel.set_shader_parameter("uv_scale", Vector2(std.uv1_scale.x, std.uv1_scale.y))
		cel.set_shader_parameter("uv_offset", Vector2(std.uv1_offset.x, std.uv1_offset.y))
	return cel

static func find_meshes(node: Node) -> Array[MeshInstance3D]:
	var found: Array[MeshInstance3D] = []
	if node is MeshInstance3D:
		found.append(node)
	for child in node.get_children():
		found.append_array(find_meshes(child))
	return found
