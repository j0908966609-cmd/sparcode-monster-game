extends SceneTree
# 不變量測試: godot --headless --path . -s tests/test_invariants.gd
# (草稿: 內容在下一個提交補上)

var failed := 0


func _initialize() -> void:
	print("failed: ", failed)
	quit(1 if failed else 0)
