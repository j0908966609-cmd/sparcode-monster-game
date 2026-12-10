extends RefCounted
# 存檔資料夾 (D-030 提議中)：遊戲改名《暗潮紀元》時，project.godot 把存檔資料夾固定成「暗潮紀元」，
# 之後再改名 (例如英文名稱) 存檔也不會跑掉。
# 改名前 Godot 照舊名稱把存檔放在「資料夾/godot 或 Godot/app_userdata/巨獸背上（原型）」，
# 這裡在新資料夾還沒有存檔時把舊的複製過來 (舊檔留著不刪)。網頁版存檔不在這種資料夾，不受影響。

const OLD_NAME := "巨獸背上（原型）"
const FILES := ["meta.cfg"]  # 要搬的檔案: 進度、設定、新手提示都在這一個


# 舊存檔可能在的資料夾 (Linux 是小寫 godot，Mac、Windows 是 Godot)
static func old_dirs(data_dir: String) -> Array:
	return [data_dir.path_join("Godot/app_userdata").path_join(OLD_NAME), data_dir.path_join("godot/app_userdata").path_join(OLD_NAME)]


# 新資料夾沒有的檔案，從第一個找得到的舊資料夾複製過來；回傳複製了幾個
static func adopt(olds: Array, new_dir: String, files := FILES) -> int:
	var copied := 0
	for f: String in files:
		var to := new_dir.path_join(f)
		if FileAccess.file_exists(to):
			continue
		for d: String in olds:
			var from := d.path_join(f)
			if d != new_dir and FileAccess.file_exists(from):
				DirAccess.make_dir_recursive_absolute(new_dir)
				if DirAccess.copy_absolute(from, to) == OK:
					copied += 1
				break
	return copied
