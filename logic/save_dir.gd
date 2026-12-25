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


# 存檔: 先寫到旁邊的 .tmp, 寫好才換掉正式檔。存到一半當掉或斷電, 正式檔還是上一次完整的那份
# (直接覆寫的話, 檔案可能只寫了前半, 讀檔時後半的進度會悄悄變成 0)
static func write(cfg: ConfigFile, path: String) -> Error:
	var tmp := path + ".tmp"
	var err := cfg.save(tmp)
	if err != OK:
		return err
	err = DirAccess.rename_absolute(tmp, path)
	if err != OK:  # 換不過去 (少數平台不能蓋過已經有的檔): 照舊直接寫
		DirAccess.remove_absolute(tmp)
		err = cfg.save(path)
	return err


# 讀存檔: 和 cfg.load 一樣, 但檔頭有 UTF-8 BOM (用 Windows 記事本打開存過會加) 也讀得懂
# (cfg.load 會把 BOM 和第一行黏成一個怪名字, [meta] 整段讀不到, 進度變 0)
static func read(cfg: ConfigFile, path: String) -> Error:
	if not FileAccess.file_exists(path):
		return ERR_FILE_NOT_FOUND
	var text := FileAccess.get_file_as_string(path)
	if text.begins_with(char(0xFEFF)):
		text = text.substr(1)
	return cfg.parse(text)


# 讀得出來但進度那段不見了 (有設定、沒有 [meta]): 檔頭被改壞。照讀檔失敗處理, 先留一份
static func lost_progress(cfg: ConfigFile) -> bool:
	return cfg.has_section("settings") and not cfg.has_section("meta")


# 壞掉的存檔留一份備份: 已經有 .bad 就用 .bad2、.bad3…, 不蓋掉上一次留的; 回傳備份的路徑
static func keep_bad(path: String) -> String:
	var to := path + ".bad"
	var n := 2
	while FileAccess.file_exists(to):
		to = path + ".bad%d" % n
		n += 1
	DirAccess.copy_absolute(path, to)
	return to
