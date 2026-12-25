extends SceneTree
# 把 make_voxel.py 算好的形狀收成一個檔 models.res (網頁版也帶得走)。用法見 make_voxel.py 開頭
# models.res 的 meta: 模型名字 -> {at: 圖左上角 (方塊), size: 一格多大, meshes: [每格動作一個]}, "wheels": 每一級戰車的輪子在哪

const DIR := "res://assets/voxel/"


func _init() -> void:
	var from := OS.get_cmdline_user_args()[0] + "/"
	var out := Resource.new()
	for file in DirAccess.get_files_at(from):
		if file == "wheels.json":
			out.set_meta("wheels", JSON.parse_string(FileAccess.get_file_as_string(from + file)))
		elif file.ends_with(".json"):
			var info: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(from + file))
			var bytes := FileAccess.get_file_as_bytes(from + file.get_basename() + ".v").to_float32_array()
			var meshes := []
			var at := 0
			for n: float in info.quads:
				meshes.append(mesh(bytes.slice(at, at + int(n) * 12)))
				at += int(n) * 12
			out.set_meta(file.get_basename(), {"at": Vector2(info.at[0], info.at[1]), "size": Vector2(info.size[0], info.size[1]), "meshes": meshes})
	print("存檔: ", ResourceSaver.save(out, DIR + "models.res", ResourceSaver.FLAG_COMPRESS), " ", out.get_meta_list())
	quit()


static func mesh(v: PackedFloat32Array) -> ArrayMesh:
	var points := PackedVector3Array()
	var normals := PackedVector3Array()
	var corners := PackedInt32Array()
	for q in v.size() / 12:
		var c: Array[Vector3] = []
		for k in 4:
			var o := q * 12 + k * 3
			c.append(Vector3(v[o], v[o + 1], v[o + 2]))
		var n := (c[2] - c[0]).cross(c[1] - c[0]).normalized()
		points.append_array(c)
		normals.append_array([n, n, n, n])
		var i := q * 4
		corners.append_array([i, i + 1, i + 2, i, i + 2, i + 3])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_INDEX] = corners
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return out
