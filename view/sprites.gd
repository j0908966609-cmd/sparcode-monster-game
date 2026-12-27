extends RefCounted
# 素材圖對照表: 遊戲裡的名字 -> 哪張圖的哪一格。view/ 底下畫東西的程式查得到就畫圖, 查不到就照舊畫色塊。
# (地面用哪幾格寫在 view/ground.gd 的 LOOKS)
# 換素材包只要改這個檔案: 在 SHEETS 加新的圖, 再把下面各表的 sheet 和 cell 改掉 (來源與授權記在 docs/素材來源.md)。
#
# 每一筆的欄位:
#   sheet   用 SHEETS 裡的哪張圖
#   cell    第幾欄、第幾列 (從 0 算, 一格 CELL 像素)
#   scale   放大幾倍 (整數; 16 像素的圖放大 2 倍就是畫面上 32)。怪的大小要蓋得住 data.gd 的 size (半徑)
#   tint    染色 (可省略)
#   offset  畫的位置往哪邊移幾個畫面像素 (可省略)
#   faces_left  原圖朝左就寫 true (可省略; 沒寫當作朝右或正面)
#   frame   一格多大 (像素, 可以不是正方形)。有寫就是「一張圖一個角色, 動畫格由左往右排」的 V2 素材, cell 不用
#   frames  有幾格動畫 (配 frame)。12/15 八格版 (#255): 英雄 10 格: 站、走 8 格、倒地; 人物、怪、頭目 8 格 (走路)

const CELL := 16
const SHEETS := {
	"dungeon": "res://assets/kenney_tiny_dungeon/tilemap_packed.png",
	"town": "res://assets/kenney_tiny_town/tilemap_packed.png",
	"creatures": "res://assets/tiny_creatures/tilemap_packed.png",
	"beast": "res://assets/beast/beast.png",  # 巨獸: 自己畫的 (assets/beast/make_beast.py); 格子的用法在 view/beast.gd
	"cart": "res://assets/beast/cart.png",  # D-029 提議中: 戰車前面的馬車
	"farm_0": "res://assets/field/farm_0.png",  # 出城那段路旁的廢棄農田 (assets/field/make_farm.py)
	"farm_1": "res://assets/field/farm_1.png",
	"farm_2": "res://assets/field/farm_2.png",
	"farm_grass_tall": "res://assets/field/farm_grass_tall.png",
	"farm_grass_s": "res://assets/field/farm_grass_s.png",
	"field": "res://assets/field/field.png",  # 野外的石頭、車上堆的木頭和石塊: 自己畫的 (assets/field/make_field.py)
	"wagon": "res://assets/beast/wagon.png",  # D-027 提議中: 取代巨獸的戰車, 用 Tiny Town／Tiny Dungeon 圖塊拼的 (assets/beast/make_wagon.gd); 下面 Lv 圖不見時才用
	"wagon1": "res://assets/beast/wagon_lv1.png",  # 戰車 Lv1～Lv5 (D-032 提議中): 和 2.5D 同一個模型 (assets/voxel/make_voxel.py)
	"wagon2": "res://assets/beast/wagon_lv2.png",
	"wagon3": "res://assets/beast/wagon_lv3.png",
	"wagon4": "res://assets/beast/wagon_lv4.png",
	"wagon5": "res://assets/beast/wagon_lv5.png",
	# V2 像素素材 (art_drafts/codex_v2_2026-12-11, 來源見 docs/素材來源.md): 一張圖一個角色, 動畫格橫排, 原尺寸畫 (scale 1)
	"v2_hero_hunter": "res://assets/v2/hero_hunter.png",
	"v2_hero_hunter_gather": "res://assets/v2/hero_hunter_gather.png",
	"v2_hero_warrior_gather": "res://assets/v2/hero_warrior_gather.png",
	"v2_hero_warlock_gather": "res://assets/v2/hero_warlock_gather.png",
	"v2_hero_engineer_gather": "res://assets/v2/hero_engineer_gather.png",
	"v2_hero_hunter_throw": "res://assets/v2/hero_hunter_throw.png",
	"v2_hero_warrior_throw": "res://assets/v2/hero_warrior_throw.png",
	"v2_hero_warlock_throw": "res://assets/v2/hero_warlock_throw.png",
	"v2_hero_engineer_throw": "res://assets/v2/hero_engineer_throw.png",
	"v2_hero_hunter_spell": "res://assets/v2/hero_hunter_spell.png",
	"v2_hero_warrior_spell": "res://assets/v2/hero_warrior_spell.png",
	"v2_hero_warlock_spell": "res://assets/v2/hero_warlock_spell.png",
	"v2_hero_engineer_spell": "res://assets/v2/hero_engineer_spell.png",
	"v2_hero_hunter_slam": "res://assets/v2/hero_hunter_slam.png",
	"v2_hero_warrior_slam": "res://assets/v2/hero_warrior_slam.png",
	"v2_hero_warlock_slam": "res://assets/v2/hero_warlock_slam.png",
	"v2_hero_engineer_slam": "res://assets/v2/hero_engineer_slam.png",
	"v2_fx_wood_chips": "res://assets/v2/fx_wood_chips.png",
	"v2_fx_stone_chips": "res://assets/v2/fx_stone_chips.png",
	"v2_tree_pine_fall": "res://assets/v2/tree_pine_fall.png",
	"v2_stone_node_break": "res://assets/v2/stone_node_break.png",
	"v2_hero_warrior": "res://assets/v2/hero_warrior.png",
	"v2_hero_warlock": "res://assets/v2/hero_warlock.png",
	"v2_hero_engineer": "res://assets/v2/hero_engineer.png",
	"v2_npc_trapper": "res://assets/v2/npc_trapper.png",
	"v2_worker_farmer": "res://assets/v2/worker_farmer.png",
	"v2_worker_miner": "res://assets/v2/worker_miner.png",
	"v2_worker_craftsman": "res://assets/v2/worker_craftsman.png",
	"v2_worker_lumberjack": "res://assets/v2/worker_lumberjack.png",
	"v2_worker_quarryman": "res://assets/v2/worker_quarryman.png",
	"v2_npc_herbalist": "res://assets/v2/npc_herbalist.png",
	"v2_npc_veteran": "res://assets/v2/npc_veteran.png",
	"v2_npc_wanderer": "res://assets/v2/npc_wanderer.png",
	"v2_npc_soldier": "res://assets/v2/npc_soldier.png",
	"v2_npc_villager": "res://assets/v2/npc_villager.png",
	"v2_npc_sit": "res://assets/v2/npc_sit.png",  # 坐著的六種人 (assets/v2/make_sit.py)
	"v2_enemy_crawler": "res://assets/v2/enemy_crawler.png",
	"v2_enemy_armored": "res://assets/v2/enemy_armored.png",
	"v2_enemy_charger": "res://assets/v2/enemy_charger.png",
	"v2_enemy_spitter": "res://assets/v2/enemy_spitter.png",
	"v2_enemy_splitter": "res://assets/v2/enemy_splitter.png",
	"v2_enemy_bomber": "res://assets/v2/enemy_bomber.png",
	"v2_enemy_healer": "res://assets/v2/enemy_healer.png",
	"v2_enemy_bat": "res://assets/v2/enemy_bat.png",
	"v2_enemy_burrower": "res://assets/v2/enemy_burrower.png",
	"v2_enemy_siege": "res://assets/v2/enemy_siege.png",
	"v2_enemy_horned": "res://assets/v2/enemy_horned.png",
	"v2_enemy_thief": "res://assets/v2/enemy_thief.png",
	"v2_enemy_pod": "res://assets/v2/enemy_pod.png",
	"v2_enemy_shell": "res://assets/v2/enemy_shell.png",
	"v2_enemy_kidnapper": "res://assets/v2/enemy_kidnapper.png",
	"v2_boss_hornking": "res://assets/v2/boss_hornking.png",
	"v2_boss_broodmother": "res://assets/v2/boss_broodmother.png",
	"v2_boss_acidqueen": "res://assets/v2/boss_acidqueen.png",
	"v2_boss_hollowking": "res://assets/v2/boss_hollowking.png",
	"v2_boss_hollowking_charge": "res://assets/v2/boss_hollowking_charge.png",
	"v2_boss_hollowking_summon": "res://assets/v2/boss_hollowking_summon.png",
	"v2_boss_hollowking_acid": "res://assets/v2/boss_hollowking_acid.png",
	"v2_boss_hollowking_fall": "res://assets/v2/boss_hollowking_fall.png",
	"v2_boss_hornking_charge": "res://assets/v2/boss_hornking_charge.png",
	"v2_boss_hornking_fall": "res://assets/v2/boss_hornking_fall.png",
	"v2_boss_broodmother_birth": "res://assets/v2/boss_broodmother_birth.png",
	"v2_boss_broodmother_fall": "res://assets/v2/boss_broodmother_fall.png",
	"v2_boss_acidqueen_ring": "res://assets/v2/boss_acidqueen_ring.png",
	"v2_boss_acidqueen_fall": "res://assets/v2/boss_acidqueen_fall.png",
	"v2_hand_lantern": "res://assets/v2/hand_lantern.png",  # 12/15 晚上英雄手提的油燈, 4 格火焰
	"v2_tower_arrow": "res://assets/v2/tower_arrow.png",
	"v2_tower_arrow_evo": "res://assets/v2/tower_arrow_evo.png",
	"v2_tower_cannon": "res://assets/v2/tower_cannon.png",
	"v2_tower_cannon_evo": "res://assets/v2/tower_cannon_evo.png",
	"v2_tower_frost": "res://assets/v2/tower_frost.png",
	"v2_tower_frost_evo": "res://assets/v2/tower_frost_evo.png",
	"v2_tower_lightning": "res://assets/v2/tower_lightning.png",
	"v2_tower_lightning_evo": "res://assets/v2/tower_lightning_evo.png",
	"v2_tower_poison": "res://assets/v2/tower_poison.png",
	"v2_tower_poison_evo": "res://assets/v2/tower_poison_evo.png",
	"v2_tower_repair": "res://assets/v2/tower_repair.png",
	"v2_tower_repair_evo": "res://assets/v2/tower_repair_evo.png",
	"v2_icon_knife": "res://assets/v2/icon_knife.png",
	"v2_icon_knife_evo": "res://assets/v2/icon_knife_evo.png",
	"v2_icon_axe": "res://assets/v2/icon_axe.png",
	"v2_icon_axe_evo": "res://assets/v2/icon_axe_evo.png",
	"v2_icon_thunder": "res://assets/v2/icon_thunder.png",
	"v2_icon_thunder_evo": "res://assets/v2/icon_thunder_evo.png",
	"v2_icon_firering": "res://assets/v2/icon_firering.png",
	"v2_icon_firering_evo": "res://assets/v2/icon_firering_evo.png",
	"v2_icon_spear": "res://assets/v2/icon_spear.png",
	"v2_icon_spear_evo": "res://assets/v2/icon_spear_evo.png",
	"v2_icon_chain": "res://assets/v2/icon_chain.png",
	"v2_icon_chain_evo": "res://assets/v2/icon_chain_evo.png",
	"v2_icon_poison": "res://assets/v2/icon_poison.png",
	"v2_icon_poison_evo": "res://assets/v2/icon_poison_evo.png",
	"v2_icon_frost": "res://assets/v2/icon_frost.png",
	"v2_icon_frost_evo": "res://assets/v2/icon_frost_evo.png",
	"v2_icon_boomerang": "res://assets/v2/icon_boomerang.png",
	"v2_icon_boomerang_evo": "res://assets/v2/icon_boomerang_evo.png",
	"v2_icon_scythe": "res://assets/v2/icon_scythe.png",
	"v2_icon_scythe_evo": "res://assets/v2/icon_scythe_evo.png",
	"v2_icon_meteor": "res://assets/v2/icon_meteor.png",
	"v2_icon_meteor_evo": "res://assets/v2/icon_meteor_evo.png",
	"v2_icon_holy": "res://assets/v2/icon_holy.png",
	"v2_icon_holy_evo": "res://assets/v2/icon_holy_evo.png",
	"v2_icon_crossbow": "res://assets/v2/icon_crossbow.png",
	"v2_icon_crossbow_evo": "res://assets/v2/icon_crossbow_evo.png",
	"v2_icon_hammer": "res://assets/v2/icon_hammer.png",
	"v2_icon_hammer_evo": "res://assets/v2/icon_hammer_evo.png",
	"v2_icon_whirlwind": "res://assets/v2/icon_whirlwind.png",
	"v2_icon_whirlwind_evo": "res://assets/v2/icon_whirlwind_evo.png",
	"v2_pickup_meat": "res://assets/v2/pickup_meat.png",
	"v2_pickup_magnet": "res://assets/v2/pickup_magnet.png",
	"v2_pickup_shockwave": "res://assets/v2/pickup_shockwave.png",
	"v2_pickup_hourglass": "res://assets/v2/pickup_hourglass.png",
	"v2_orb_nutrient": "res://assets/v2/orb_nutrient.png",
	"v2_orb_xp": "res://assets/v2/orb_xp.png",
	"v2_icon_nutrient_pack": "res://assets/v2/icon_nutrient_pack.png",
	"v2_chest": "res://assets/v2/chest.png",
	"v2_cage": "res://assets/v2/cage.png",
	"v2_crystal_node": "res://assets/v2/crystal_node.png",
	# 野外: 地面 (view/ground.gd 拼)、樹和石頭、破屋、路邊裝飾
	"v2_ground_plains": "res://assets/v2/ground_plains.png",
	"v2_ground_swamp": "res://assets/v2/ground_swamp.png",
	"v2_ground_ash": "res://assets/v2/ground_ash.png",
	"v2_mud_pool": "res://assets/v2/mud_pool.png",
	"v2_ash_vent": "res://assets/v2/ash_vent.png",
	"v2_ruin_hut": "res://assets/v2/ruin_hut.png",
	"v2_tree_pine": "res://assets/v2/tree_pine.png",
	"v2_tree_tall": "res://assets/v2/tree_tall.png",
	"v2_tree_s": "res://assets/v2/tree_s.png",
	"v2_tree_m": "res://assets/v2/tree_m.png",
	"v2_tree_dead": "res://assets/v2/tree_dead.png",
	"v2_corrupt_tree": "res://assets/v2/corrupt_tree.png",
	"v2_stone_node": "res://assets/v2/stone_node.png",
	"v2_corrupt_rock": "res://assets/v2/corrupt_rock.png",
	"v2_bush_round": "res://assets/v2/bush_round.png",
	"v2_bush_leafy": "res://assets/v2/bush_leafy.png",
	"v2_bush_big": "res://assets/v2/bush_big.png",
	"v2_bush_wide": "res://assets/v2/bush_wide.png",
	"v2_grass_tuft": "res://assets/v2/grass_tuft.png",
	"v2_grass_tall": "res://assets/v2/grass_tall.png",
	"v2_grass_big": "res://assets/v2/grass_big.png",
	"v2_flowers_red": "res://assets/v2/flowers_red.png",
	"v2_flowers_yellow": "res://assets/v2/flowers_yellow.png",
	"v2_daisies": "res://assets/v2/daisies.png",
	"v2_wildflowers": "res://assets/v2/wildflowers.png",
	"v2_mushrooms": "res://assets/v2/mushrooms.png",
	"v2_clover": "res://assets/v2/clover.png",
	"v2_lavender": "res://assets/v2/lavender.png",
	"v2_stones_s": "res://assets/v2/stones_s.png",
	"v2_stones_m": "res://assets/v2/stones_m.png",
	"v2_rocks_small": "res://assets/v2/rocks_small.png",
	"v2_mossy_rock": "res://assets/v2/mossy_rock.png",
	"v2_reeds": "res://assets/v2/reeds.png",
	"v2_lilypad": "res://assets/v2/lilypad.png",
	"v2_corrupt_bush": "res://assets/v2/corrupt_bush.png",
	"v2_corrupt_crystal": "res://assets/v2/corrupt_crystal.png",
	"v2_corrupt_totem": "res://assets/v2/corrupt_totem.png",
	"bet_totem": "res://assets/v2/corrupt_totem.png",  # D-056 提議中: 加碼的圖騰, 原圖放大 2 倍 (一格剛好 2×2), 不粗化
	"v2_stump": "res://assets/v2/stump.png",
	"v2_stump_tree_pine": "res://assets/v2/stump_tree_pine.png",  # 凱昀 12/15: 每種樹自己的樹樁 (Codex 生成)
	"v2_stump_tree_tall": "res://assets/v2/stump_tree_tall.png",
	"v2_stump_tree_s": "res://assets/v2/stump_tree_s.png",
	"v2_stump_tree_m": "res://assets/v2/stump_tree_m.png",
	"v2_stump_tree_l": "res://assets/v2/stump_tree_l.png",
	"v2_stump_tree_round": "res://assets/v2/stump_tree_round.png",
	"v2_stump_tree_dead": "res://assets/v2/stump_tree_dead.png",
	"v2_stump_corrupt_tree": "res://assets/v2/stump_corrupt_tree.png",
	"v2_log_fallen": "res://assets/v2/log_fallen.png",
	# 介面的資源小圖、更多野外裝飾、野外地標 (只是畫面)
	"v2_icon_wood": "res://assets/v2/icon_wood.png",
	"v2_icon_stone": "res://assets/v2/icon_stone.png",
	"v2_icon_bone": "res://assets/v2/icon_bone.png",
	"v2_grass_flower": "res://assets/v2/grass_flower.png",
	"v2_grass_low": "res://assets/v2/grass_low.png",
	"v2_grass_patch": "res://assets/v2/grass_patch.png",
	"v2_grass_s": "res://assets/v2/grass_s.png",
	"v2_grass_weeds": "res://assets/v2/grass_weeds.png",
	"v2_bush_berry": "res://assets/v2/bush_berry.png",
	"v2_rock_big": "res://assets/v2/rock_big.png",
	"v2_barrels": "res://assets/v2/barrels.png",
	"v2_crates": "res://assets/v2/crates.png",
	"v2_signpost": "res://assets/v2/signpost.png",
	"v2_cart_broken": "res://assets/v2/cart_broken.png",
	"v2_fence_broken": "res://assets/v2/fence_broken.png",
	"v2_haystack": "res://assets/v2/haystack.png",
	"v2_scarecrow": "res://assets/v2/scarecrow.png",
	"v2_woodpile": "res://assets/v2/woodpile.png",
	"v2_well": "res://assets/v2/well.png",
	"v2_berry_basket": "res://assets/v2/berry_basket.png",
	"v2_brazier": "res://assets/v2/brazier.png",
	"camp_fire": "res://assets/camp/campfire.png",
	"camp_tent": "res://assets/camp/tent.png",
	"v2_campfire_lit": "res://assets/v2/campfire_lit.png",
	"v2_candles": "res://assets/v2/candles.png",
	"v2_gold_node": "res://assets/v2/gold_node.png",
	"v2_herb": "res://assets/v2/herb.png",
	"v2_house_small": "res://assets/v2/house_small.png",
	"v2_house_stone": "res://assets/v2/house_stone.png",
	"v2_lantern_post": "res://assets/v2/lantern_post.png",
	"v2_ore_node": "res://assets/v2/ore_node.png",
	"v2_torch_stand": "res://assets/v2/torch_stand.png",
	"torch": "res://assets/voxel/torch.png",  # 2.5D 停車時插的火把, 6 格火焰 (assets/voxel/make_torch.py)
	"v2_tree_l": "res://assets/v2/tree_l.png",
	"v2_tree_round": "res://assets/v2/tree_round.png",
	"v2_shrine": "res://assets/v2/shrine.png",
	"v2_statue_broken": "res://assets/v2/statue_broken.png",
	"v2_pillar_broken": "res://assets/v2/pillar_broken.png",
	"v2_amphora_broken": "res://assets/v2/amphora_broken.png",
	"v2_camp_abandoned": "res://assets/v2/camp_abandoned.png",
	"v2_campfire_out": "res://assets/v2/campfire_out.png",
	"v2_graves": "res://assets/v2/graves.png",
	"v2_beast_bones": "res://assets/v2/beast_bones.png",
	"v2_corrupt_pool": "res://assets/v2/corrupt_pool.png",
	"v2_ruin_barn": "res://assets/v2/ruin_barn.png",
	"v2_ruin_windmill": "res://assets/v2/ruin_windmill.png",
	"v2_ruin_chapel": "res://assets/v2/ruin_chapel.png",
	"v2_ruin_wall_arch": "res://assets/v2/ruin_wall_arch.png",
	"v2_ruin_wall_window": "res://assets/v2/ruin_wall_window.png",
	"v2_ruin_wall_barrels": "res://assets/v2/ruin_wall_barrels.png",
	"v2_ruin_twostory": "res://assets/v2/ruin_twostory.png",
	"v2_ruin_manor": "res://assets/v2/ruin_manor.png",
	"v2_ruin_gatehouse": "res://assets/v2/ruin_gatehouse.png",
	"v2_ruin_burnt": "res://assets/v2/ruin_burnt.png",
	"v2_ruin_forge": "res://assets/v2/ruin_forge.png",
	# 武器特效 (view/fx.gd 的 art() 照原尺寸或拉成要的大小畫, 不是一格一格的表)
	"v2_fx_knife": "res://assets/v2/fx_knife.png",
	"v2_fx_knife_evo": "res://assets/v2/fx_knife_evo.png",
	"v2_fx_axe": "res://assets/v2/fx_axe.png",
	"v2_fx_axe_evo": "res://assets/v2/fx_axe_evo.png",
	"v2_fx_thunder": "res://assets/v2/fx_thunder.png",
	"v2_fx_thunder_evo": "res://assets/v2/fx_thunder_evo.png",
	"v2_fx_firering": "res://assets/v2/fx_firering.png",
	"v2_fx_firering_evo": "res://assets/v2/fx_firering_evo.png",
	"v2_fx_spear": "res://assets/v2/fx_spear.png",
	"v2_fx_spear_evo": "res://assets/v2/fx_spear_evo.png",
	"v2_fx_chain": "res://assets/v2/fx_chain.png",
	"v2_fx_chain_evo": "res://assets/v2/fx_chain_evo.png",
	"v2_fx_poison": "res://assets/v2/fx_poison.png",
	"v2_fx_poison_evo": "res://assets/v2/fx_poison_evo.png",
	"v2_fx_frost": "res://assets/v2/fx_frost.png",
	"v2_fx_frost_evo": "res://assets/v2/fx_frost_evo.png",
	"v2_fx_boomerang": "res://assets/v2/fx_boomerang.png",
	"v2_fx_boomerang_evo": "res://assets/v2/fx_boomerang_evo.png",
	"v2_fx_scythe": "res://assets/v2/fx_scythe.png",
	"v2_fx_scythe_evo": "res://assets/v2/fx_scythe_evo.png",
	"v2_fx_meteor": "res://assets/v2/fx_meteor.png",
	"v2_fx_meteor_evo": "res://assets/v2/fx_meteor_evo.png",
	"v2_fx_holy": "res://assets/v2/fx_holy.png",
	"v2_fx_holy_evo": "res://assets/v2/fx_holy_evo.png",
	"v2_fx_crossbow": "res://assets/v2/fx_crossbow.png",
	# 沙子軒 #246 的補充圖 (凱昀 12/15 導入): 被動、局外強化的圖示, 塔射出去的東西
	"v2_passive_power": "res://assets/v2/passive_power.png",
	"v2_passive_speed": "res://assets/v2/passive_speed.png",
	"v2_passive_magnet": "res://assets/v2/passive_magnet.png",
	"v2_passive_armor": "res://assets/v2/passive_armor.png",
	"v2_passive_haste": "res://assets/v2/passive_haste.png",
	"v2_passive_regen": "res://assets/v2/passive_regen.png",
	"v2_passive_vigor": "res://assets/v2/passive_vigor.png",
	"v2_passive_focus": "res://assets/v2/passive_focus.png",
	"v2_passive_tower": "res://assets/v2/passive_tower.png",
	"v2_passive_guard": "res://assets/v2/passive_guard.png",
	"v2_meta_tough": "res://assets/v2/meta_tough.png",
	"v2_meta_claw": "res://assets/v2/meta_claw.png",
	"v2_meta_plate": "res://assets/v2/meta_plate.png",
	"v2_meta_store": "res://assets/v2/meta_store.png",
	"v2_meta_scent": "res://assets/v2/meta_scent.png",
	"v2_meta_reroll": "res://assets/v2/meta_reroll.png",
	"v2_shot_arrow": "res://assets/v2/shot_arrow.png",
	"v2_shot_cannon": "res://assets/v2/shot_cannon.png",
	"v2_shot_frost": "res://assets/v2/shot_frost.png",
	"v2_shot_lightning": "res://assets/v2/shot_lightning.png",
	"v2_shot_poison": "res://assets/v2/shot_poison.png",
	"v2_shot_heal": "res://assets/v2/shot_heal.png",
	"v2_fx_crossbow_evo": "res://assets/v2/fx_crossbow_evo.png",
	"v2_fx_hammer": "res://assets/v2/fx_hammer.png",
	"v2_fx_hammer_evo": "res://assets/v2/fx_hammer_evo.png",
	"v2_fx_whirlwind": "res://assets/v2/fx_whirlwind.png",
	"v2_fx_whirlwind_evo": "res://assets/v2/fx_whirlwind_evo.png",
	# 王國平原的 Gemini 美術 (示範地圖那套, assets/field/make_plains.py 烤好影子; 腳底在圖的正中間)
	"g_amphora": "res://assets/field/wild/amphora.png",
	"g_barrels": "res://assets/field/wild/barrels.png",
	"g_beast_bones": "res://assets/field/wild/beast_bones.png",
	"g_berry_basket": "res://assets/field/wild/berry_basket.png",
	"g_bush_berry": "res://assets/field/wild/bush_berry.png",
	"g_bush_big": "res://assets/field/wild/bush_big.png",
	"g_bush_leafy": "res://assets/field/wild/bush_leafy.png",
	"g_bush_round": "res://assets/field/wild/bush_round.png",
	"g_bush_wide": "res://assets/field/wild/bush_wide.png",
	"g_buttercups": "res://assets/field/wild/buttercups.png",
	"g_camp_abandoned": "res://assets/field/wild/camp_abandoned.png",
	"g_campfire_out": "res://assets/field/wild/campfire_out.png",
	"g_cart_broken": "res://assets/field/wild/cart_broken.png",
	"g_clover": "res://assets/field/wild/clover.png",
	"g_crates": "res://assets/field/wild/crates.png",
	"g_daisies": "res://assets/field/wild/daisies.png",
	"g_fence_broken": "res://assets/field/wild/fence_broken.png",
	"g_grass_big": "res://assets/field/wild/grass_big.png",
	"g_grass_flower": "res://assets/field/wild/grass_flower.png",
	"g_grass_low": "res://assets/field/wild/grass_low.png",
	"g_grass_patch": "res://assets/field/wild/grass_patch.png",
	"g_grass_s": "res://assets/field/wild/grass_s.png",
	"g_grass_tall": "res://assets/field/wild/grass_tall.png",
	"g_grass_weeds": "res://assets/field/wild/grass_weeds.png",
	"g_graves": "res://assets/field/wild/graves.png",
	"g_haystack": "res://assets/field/wild/haystack.png",
	"g_herb": "res://assets/field/wild/herb.png",
	"g_lavender": "res://assets/field/wild/lavender.png",
	"g_log_fallen": "res://assets/field/wild/log_fallen.png",
	"g_mossy_rock": "res://assets/field/wild/mossy_rock.png",
	"g_mushrooms": "res://assets/field/wild/mushrooms.png",
	"g_pillar_broken": "res://assets/field/wild/pillar_broken.png",
	"g_poppies": "res://assets/field/wild/poppies.png",
	"g_rocks_small": "res://assets/field/wild/rocks_small.png",
	"g_scarecrow": "res://assets/field/wild/scarecrow.png",
	"g_shrine": "res://assets/field/wild/shrine.png",
	"g_signpost": "res://assets/field/wild/signpost.png",
	"g_statue_broken": "res://assets/field/wild/statue_broken.png",
	"g_stones_m": "res://assets/field/wild/stones_m.png",
	"g_stones_s": "res://assets/field/wild/stones_s.png",
	"g_stump": "res://assets/field/wild/stump.png",
	"g_tree_dead": "res://assets/field/wild/tree_dead.png",
	"g_tree_l": "res://assets/field/wild/tree_l.png",
	"g_tree_m": "res://assets/field/wild/tree_m.png",
	"g_tree_pine": "res://assets/field/wild/tree_pine.png",
	"g_tree_s": "res://assets/field/wild/tree_s.png",
	"g_tree_tall": "res://assets/field/wild/tree_tall.png",
	"g_well": "res://assets/field/wild/well.png",
	"g_wildflowers": "res://assets/field/wild/wildflowers.png",
	"g_woodpile": "res://assets/field/wild/woodpile.png",
}
const WAGON_AT := Vector2(-216, -86)  # 舊戰車圖左上角離巨獸位置多遠 (放大 3 倍後): 甲板中心 (圖上 72, 24) 對齊 data.gd 的 SLOTS 中心 (0, -14)
const WAGON_SCALE := 3  # 舊戰車圖和馬車圖放大幾倍
# Lv1～Lv5 戰車圖左上角離巨獸位置多遠: make_voxel.py 印的「平面圖左上角」乘 2, 再往下 Actor.GROUND。車頭都對到同一處, 小車往後短
const WAGON_LV_AT: Array[Vector2] = [Vector2(76, -104), Vector2(12, -106), Vector2(-48, -108), Vector2(-116, -110), Vector2(-208, -112)]
const WAGON_LV_SCALE := 2.0

const HEROES := {  # V2: 6 格 (站、走 4 格、倒地), 每格 32×48
	"獵人": {"sheet": "v2_hero_hunter", "frame": Vector2i(32, 48), "frames": 10, "scale": 1},
	"鬥士": {"sheet": "v2_hero_warrior", "frame": Vector2i(32, 48), "frames": 10, "scale": 1},
	"術士": {"sheet": "v2_hero_warlock", "frame": Vector2i(32, 48), "frames": 10, "scale": 1},
	"工兵": {"sheet": "v2_hero_engineer", "frame": Vector2i(32, 48), "frames": 10, "scale": 1},
}

# 採集時的樣子 (Codex 生成, assets/v2/make_gather.py): 前 6 格砍樹、後 6 格挖石頭
const HERO_GATHER := {
	"獵人": {"sheet": "v2_hero_hunter_gather", "frame": Vector2i(64, 64), "frames": 12, "scale": 1},
	"鬥士": {"sheet": "v2_hero_warrior_gather", "frame": Vector2i(64, 64), "frames": 12, "scale": 1},
	"術士": {"sheet": "v2_hero_warlock_gather", "frame": Vector2i(64, 64), "frames": 12, "scale": 1},
	"工兵": {"sheet": "v2_hero_engineer_gather", "frame": Vector2i(64, 64), "frames": 12, "scale": 1},
}
# 放招的動作 (Codex 生成, assets/v2/make_cast.py): 4 個動作 × 9 種腳 (站、走 1～8), 見 view/cast.gd
const HERO_CAST := {
	"throw": {
		"獵人": {"sheet": "v2_hero_hunter_throw", "frame": Vector2i(80, 64), "frames": 36, "scale": 1},
		"鬥士": {"sheet": "v2_hero_warrior_throw", "frame": Vector2i(80, 64), "frames": 36, "scale": 1},
		"術士": {"sheet": "v2_hero_warlock_throw", "frame": Vector2i(80, 64), "frames": 36, "scale": 1},
		"工兵": {"sheet": "v2_hero_engineer_throw", "frame": Vector2i(80, 64), "frames": 36, "scale": 1},
	},
	"spell": {
		"獵人": {"sheet": "v2_hero_hunter_spell", "frame": Vector2i(80, 64), "frames": 36, "scale": 1},
		"鬥士": {"sheet": "v2_hero_warrior_spell", "frame": Vector2i(80, 64), "frames": 36, "scale": 1},
		"術士": {"sheet": "v2_hero_warlock_spell", "frame": Vector2i(80, 64), "frames": 36, "scale": 1},
		"工兵": {"sheet": "v2_hero_engineer_spell", "frame": Vector2i(80, 64), "frames": 36, "scale": 1},
	},
	"slam": {
		"獵人": {"sheet": "v2_hero_hunter_slam", "frame": Vector2i(80, 64), "frames": 36, "scale": 1},
		"鬥士": {"sheet": "v2_hero_warrior_slam", "frame": Vector2i(80, 64), "frames": 36, "scale": 1},
		"術士": {"sheet": "v2_hero_warlock_slam", "frame": Vector2i(80, 64), "frames": 36, "scale": 1},
		"工兵": {"sheet": "v2_hero_engineer_slam", "frame": Vector2i(80, 64), "frames": 36, "scale": 1},
	},
}
const CHIPS := {
	"樹": {"sheet": "v2_fx_wood_chips", "frame": Vector2i(16, 16), "frames": 6, "scale": 2},
	"石": {"sheet": "v2_fx_stone_chips", "frame": Vector2i(16, 16), "frames": 6, "scale": 2},
}
# 樹倒下、石頭碎掉 (位置和原本那張圖一樣): 原本的圖 -> 動畫。只有松樹和大石頭有, 其他的樹直接變樹樁
const FELL := {
	"v2_tree_pine": {"sheet": "v2_tree_pine_fall", "frame": Vector2i(96, 112), "frames": 8, "scale": 1, "offset": Vector2(0, -38)},
	"v2_stone_node": {"sheet": "v2_stone_node_break", "frame": Vector2i(80, 64), "frames": 8, "scale": 1, "offset": Vector2(0, -12)},
}

const ENEMIES := {  # V2: 4 格走路動畫, 原尺寸 (32、48、64; 頭目 96、128)
	"爬行者": {"sheet": "v2_enemy_crawler", "frame": Vector2i(32, 32), "frames": 8, "scale": 1},
	"重甲": {"sheet": "v2_enemy_armored", "frame": Vector2i(64, 64), "frames": 8, "scale": 1},
	"衝鋒者": {"sheet": "v2_enemy_charger", "frame": Vector2i(32, 32), "frames": 8, "scale": 1},
	"吐酸者": {"sheet": "v2_enemy_spitter", "frame": Vector2i(32, 32), "frames": 8, "scale": 1},
	"分裂者": {"sheet": "v2_enemy_splitter", "frame": Vector2i(48, 48), "frames": 8, "scale": 1},
	"自爆蟲": {"sheet": "v2_enemy_bomber", "frame": Vector2i(32, 32), "frames": 8, "scale": 1},
	"治療者": {"sheet": "v2_enemy_healer", "frame": Vector2i(32, 32), "frames": 8, "scale": 1},
	"角獸": {"sheet": "v2_enemy_horned", "frame": Vector2i(48, 48), "frames": 8, "scale": 1},
	"角獸王": {"sheet": "v2_boss_hornking", "frame": Vector2i(96, 96), "frames": 8, "scale": 1},
	"飛蝠": {"sheet": "v2_enemy_bat", "frame": Vector2i(32, 32), "frames": 8, "scale": 1},
	"鑽地蟲": {"sheet": "v2_enemy_burrower", "frame": Vector2i(48, 48), "frames": 8, "scale": 1},
	"攻城蟲": {"sheet": "v2_enemy_siege", "frame": Vector2i(48, 48), "frames": 8, "scale": 1},
	"空王": {"sheet": "v2_boss_hollowking", "frame": Vector2i(92, 122), "frames": 8, "scale": 1},
	"深淵母巢": {"sheet": "v2_boss_broodmother", "frame": Vector2i(128, 128), "frames": 8, "scale": 1},
	"酸霧女王": {"sheet": "v2_boss_acidqueen", "frame": Vector2i(96, 96), "frames": 8, "scale": 1},
	"擄人怪": {"sheet": "v2_enemy_kidnapper", "frame": Vector2i(64, 64), "frames": 8, "scale": 1},
	"竊食蟲": {"sheet": "v2_enemy_thief", "frame": Vector2i(32, 32), "frames": 8, "scale": 1},
	"爆囊蟲": {"sheet": "v2_enemy_pod", "frame": Vector2i(32, 32), "frames": 8, "scale": 1},
	"鐵殼蟲": {"sheet": "v2_enemy_shell", "frame": Vector2i(48, 48), "frames": 8, "scale": 1},
}

# 頭目的動作 (沙子軒 #420 的圖, assets/coarse/make_story.py 轉的)。rush: 預告兩格、衝、撞暈; skill 加階段: 蓄力兩格、出手、收招;
# fall: 倒下。drop: 圖的下緣比腳底低幾點 (掉在前面的王冠)
const BOSS_ACTS := {
	"角獸王": {"rush": {"sheet": "v2_boss_hornking_charge", "frame": Vector2i(132, 104), "frames": 4, "scale": 1}, "fall": {"sheet": "v2_boss_hornking_fall", "frame": Vector2i(116, 108), "frames": 5, "scale": 1, "drop": 6}},
	"深淵母巢": {"skill0": {"sheet": "v2_boss_broodmother_birth", "frame": Vector2i(132, 142), "frames": 4, "scale": 1}, "fall": {"sheet": "v2_boss_broodmother_fall", "frame": Vector2i(132, 150), "frames": 5, "scale": 1, "drop": 18}},
	"酸霧女王": {"skill0": {"sheet": "v2_boss_acidqueen_ring", "frame": Vector2i(96, 124), "frames": 4, "scale": 1}, "fall": {"sheet": "v2_boss_acidqueen_fall", "frame": Vector2i(96, 100), "frames": 5, "scale": 1, "drop": 2}},
	"空王": {"rush": {"sheet": "v2_boss_hollowking_charge", "frame": Vector2i(180, 120), "frames": 4, "scale": 1}, "skill1": {"sheet": "v2_boss_hollowking_summon", "frame": Vector2i(156, 116), "frames": 4, "scale": 1}, "skill2": {"sheet": "v2_boss_hollowking_acid", "frame": Vector2i(156, 126), "frames": 4, "scale": 1}, "fall": {"sheet": "v2_boss_hollowking_fall", "frame": Vector2i(100, 114), "frames": 6, "scale": 1, "drop": 2}},
}

# 射出去的東西: 武器或塔射擊時, 這張圖沿著射出去的線飛過去 (名字 = 誰射的)。沒列的只畫線
const SHOTS := {
	"砲塔": {"sheet": "v2_shot_cannon", "frame": Vector2i(16, 16), "scale": 2},  # 沙子軒 #246 的砲彈 (16 像素, 放大 2 倍和以前一樣大)
	"冰霜塔": {"sheet": "v2_shot_frost", "frame": Vector2i(16, 16), "scale": 2},  # 冰錐 (朝右)
	"毒霧塔": {"sheet": "dungeon", "cell": Vector2i(6, 10), "scale": 2},  # 綠色小瓶
}

# 路邊被困的人 (D-018 提議中) 和籠子
const PEOPLE := {  # V2 人物: 8 格走路 (12/15 八格版), 每格 32×48; 籠子還是舊圖
	"獵戶": {"sheet": "v2_npc_trapper", "frame": Vector2i(32, 48), "frames": 8, "scale": 1},
	"國民": {"sheet": "v2_npc_villager", "frame": Vector2i(32, 48), "frames": 8, "scale": 1},
	"遊民": {"sheet": "v2_npc_wanderer", "frame": Vector2i(32, 48), "frames": 8, "scale": 1},
	"士兵": {"sheet": "v2_npc_soldier", "frame": Vector2i(32, 48), "frames": 8, "scale": 1},
	"老兵": {"sheet": "v2_npc_veteran", "frame": Vector2i(32, 48), "frames": 8, "scale": 1},
	"藥師": {"sheet": "v2_npc_herbalist", "frame": Vector2i(32, 48), "frames": 8, "scale": 1},
	"農夫": {"sheet": "v2_worker_farmer", "frame": Vector2i(32, 48), "frames": 4, "scale": 1},
	"礦工": {"sheet": "v2_worker_miner", "frame": Vector2i(32, 48), "frames": 4, "scale": 1},
	"工匠": {"sheet": "v2_worker_craftsman", "frame": Vector2i(32, 48), "frames": 4, "scale": 1},
	"伐木工": {"sheet": "v2_worker_lumberjack", "frame": Vector2i(32, 48), "frames": 4, "scale": 1},
	"採石工": {"sheet": "v2_worker_quarryman", "frame": Vector2i(32, 48), "frames": 4, "scale": 1},
	"籠子": {"sheet": "v2_cage", "frame": Vector2i(48, 64), "scale": 1, "offset": Vector2(0, -8)},  # 鐵柵
}

# D-029 提議中: 野外的破屋 (V2 一張圖; 底對齊在人站的位置下面)。圖不見時才用下面的 Tiny Town 格子拼
const RUIN_V2 := {"sheet": "v2_ruin_hut", "frame": Vector2i(112, 96), "scale": 1, "offset": Vector2(0, -24)}
# D-058 提議中: 可以用的神龕和破石像 (和野外擺設同一張圖, 腳下多一圈才分得出來)
const ODD_SITES := {
	"神龕": {"sheet": "v2_shrine", "frame": Vector2i(32, 48), "scale": 1, "offset": Vector2(0, -24)},
	"破石像": {"sheet": "v2_statue_broken", "frame": Vector2i(32, 48), "scale": 1, "offset": Vector2(0, -24)},
}
# 舊的拼法 (Tiny Town 的屋頂只剩一半、牆上破洞, 整間調暗) [格子, 相對位置]
const RUIN := [
	[Vector2i(1, 6), Vector2(-24, 0)],  # 木牆
	[Vector2i(2, 6), Vector2(24, 0)],  # 破掉的門洞
	[Vector2i(1, 5), Vector2(-24, -48)],  # 剩一半的灰屋頂
	[Vector2i(3, 5), Vector2(24, -48)],  # 山牆
]
const RUIN_TINT := Color(0.78, 0.72, 0.68)
const RUIN_DEBRIS := {"sheet": "town", "cell": Vector2i(10, 8), "scale": 2}  # 倒在旁邊的木頭

# D-029 提議中: 戰車前面的馬車 (assets/beast/cart.png, 由 make_wagon.gd 一起拼) 和拉車的馬
const CART_AT := Vector2(236, -26)  # 馬車圖左上角離巨獸位置多遠 (放大 3 倍後): 輪子底和戰車的輪子對齊
const CART_SEATS := [Vector2(350, 24), Vector2(378, 28), Vector2(406, 24), Vector2(432, 30), Vector2(364, 8), Vector2(392, 10)]  # 坐上馬車的人畫在哪 (前 6 位)
const CART_WOOD := Vector2(268, 36)  # 有馬車時, 木頭、石頭堆 (view/beast.gd 的 cargo) 改堆在馬車後段
const CART_STONE := Vector2(316, 36)
const HORSE := {"sheet": "creatures", "cell": Vector2i(0, 5), "scale": 3}  # 棕色的馬 (換不成一格 2 時才用這個, 見 REGRID)
const HORSE_FINE := {"sheet": "horse", "frame": Vector2i(24, 24), "scale": 2}  # 同一隻馬換成一格 2 的圖, 畫面上一樣大 (48)
const HORSE_AT := Vector2(515, 92)

# 野外的裝飾 (只是畫面, 不擋路、不能採): 每 DECOR_GAP 見方一格, 照位置決定放不放、放哪一個, 每次都一樣
const DECOR := [
	{"sheet": "town", "cell": Vector2i(5, 0), "scale": 3},  # 灌木
	{"sheet": "town", "cell": Vector2i(5, 1), "scale": 2},  # 小芽
]
# V2 野外裝飾: 每張地圖一組, 照位置挑 (view/draw.gd 的 decor); 沒列的地圖用上面的 DECOR
const DECOR_BY_MAP := {
	"王國平原": [
		{"sheet": "v2_bush_round", "frame": Vector2i(64, 56), "scale": 1},
		{"sheet": "v2_herb", "frame": Vector2i(32, 32), "scale": 1},  # 12/12 補接
		{"sheet": "v2_berry_basket", "frame": Vector2i(16, 16), "scale": 1},
		{"sheet": "v2_bush_leafy", "frame": Vector2i(48, 48), "scale": 1},
		{"sheet": "v2_bush_big", "frame": Vector2i(48, 48), "scale": 1},
		{"sheet": "v2_bush_wide", "frame": Vector2i(64, 48), "scale": 1},
		{"sheet": "v2_grass_tuft", "frame": Vector2i(32, 32), "scale": 1},
		{"sheet": "v2_grass_tall", "frame": Vector2i(48, 48), "scale": 1},
		{"sheet": "v2_grass_big", "frame": Vector2i(48, 48), "scale": 1},
		{"sheet": "v2_flowers_red", "frame": Vector2i(32, 32), "scale": 1},
		{"sheet": "v2_flowers_yellow", "frame": Vector2i(32, 32), "scale": 1},
		{"sheet": "v2_daisies", "frame": Vector2i(32, 32), "scale": 1},
		{"sheet": "v2_wildflowers", "frame": Vector2i(32, 32), "scale": 1},
		{"sheet": "v2_mushrooms", "frame": Vector2i(32, 32), "scale": 1},
		{"sheet": "v2_clover", "frame": Vector2i(32, 32), "scale": 1},
		{"sheet": "v2_lavender", "frame": Vector2i(32, 32), "scale": 1},
		{"sheet": "v2_stones_s", "frame": Vector2i(32, 32), "scale": 1},
		{"sheet": "v2_stones_m", "frame": Vector2i(32, 32), "scale": 1},
		{"sheet": "v2_rocks_small", "frame": Vector2i(32, 32), "scale": 1},
		{"sheet": "v2_mossy_rock", "frame": Vector2i(48, 32), "scale": 1},
		{"sheet": "v2_stump", "frame": Vector2i(48, 48), "scale": 1},
		{"sheet": "v2_log_fallen", "frame": Vector2i(80, 48), "scale": 1},
		{"sheet": "v2_grass_flower", "frame": Vector2i(32, 32), "scale": 1},
		{"sheet": "v2_grass_low", "frame": Vector2i(32, 32), "scale": 1},
		{"sheet": "v2_grass_patch", "frame": Vector2i(48, 48), "scale": 1},
		{"sheet": "v2_grass_s", "frame": Vector2i(32, 32), "scale": 1},
		{"sheet": "v2_grass_weeds", "frame": Vector2i(48, 48), "scale": 1},
		{"sheet": "v2_bush_berry", "frame": Vector2i(64, 56), "scale": 1},
		{"sheet": "v2_rock_big", "frame": Vector2i(64, 56), "scale": 1},
	],
	"黑潮沼澤": [
		{"sheet": "v2_reeds", "frame": Vector2i(32, 48), "scale": 1},
		{"sheet": "v2_lilypad", "frame": Vector2i(32, 32), "scale": 1},
		{"sheet": "v2_grass_tall", "frame": Vector2i(48, 48), "scale": 1},
		{"sheet": "v2_mossy_rock", "frame": Vector2i(48, 32), "scale": 1},
		{"sheet": "v2_corrupt_bush", "frame": Vector2i(32, 32), "scale": 1},
		{"sheet": "v2_corrupt_totem", "frame": Vector2i(16, 32), "scale": 1},
		{"sheet": "v2_mushrooms", "frame": Vector2i(32, 32), "scale": 1},
		{"sheet": "v2_bush_leafy", "frame": Vector2i(48, 48), "scale": 1},
		{"sheet": "v2_log_fallen", "frame": Vector2i(80, 48), "scale": 1},
		{"sheet": "v2_stones_s", "frame": Vector2i(32, 32), "scale": 1},
		{"sheet": "v2_grass_low", "frame": Vector2i(32, 32), "scale": 1},
		{"sheet": "v2_grass_patch", "frame": Vector2i(48, 48), "scale": 1},
		{"sheet": "v2_grass_weeds", "frame": Vector2i(48, 48), "scale": 1},
	],
	"灰燼荒原": [
		{"sheet": "v2_stones_s", "frame": Vector2i(32, 32), "scale": 1},
		{"sheet": "v2_stones_m", "frame": Vector2i(32, 32), "scale": 1},
		{"sheet": "v2_rocks_small", "frame": Vector2i(32, 32), "scale": 1},
		{"sheet": "v2_corrupt_rock", "frame": Vector2i(48, 32), "scale": 1},
		{"sheet": "v2_corrupt_crystal", "frame": Vector2i(32, 32), "scale": 1},
		{"sheet": "v2_stump", "frame": Vector2i(48, 48), "scale": 1},
		{"sheet": "v2_log_fallen", "frame": Vector2i(80, 48), "scale": 1},
		{"sheet": "v2_grass_tuft", "frame": Vector2i(32, 32), "scale": 1},
		{"sheet": "v2_rock_big", "frame": Vector2i(64, 56), "scale": 1},
		{"sheet": "v2_grass_s", "frame": Vector2i(32, 32), "scale": 1},
	],
}
# 野外地標: 比裝飾大、少很多 (每 LANDMARK_GAP 見方最多一個), 離路遠, 只是畫面 (不擋路、不能採)。腳對齊在位置上
const LANDMARKS := {
	"王國平原": [
		{"sheet": "v2_barrels", "frame": Vector2i(48, 48), "scale": 1, "offset": Vector2(0, -24)},
		{"sheet": "v2_crates", "frame": Vector2i(48, 48), "scale": 1, "offset": Vector2(0, -24)},
		{"sheet": "v2_campfire_lit", "frame": Vector2i(48, 48), "scale": 1, "offset": Vector2(0, -24)},  # 12/12 補接: 光源、礦、房子
		{"sheet": "v2_brazier", "frame": Vector2i(32, 48), "scale": 1, "offset": Vector2(0, -24)},
		{"sheet": "v2_torch_stand", "frame": Vector2i(16, 48), "scale": 1, "offset": Vector2(0, -24)},
		{"sheet": "v2_lantern_post", "frame": Vector2i(32, 64), "scale": 1, "offset": Vector2(0, -32)},
		{"sheet": "v2_candles", "frame": Vector2i(32, 32), "scale": 1, "offset": Vector2(0, -16)},
		{"sheet": "v2_ore_node", "frame": Vector2i(48, 40), "scale": 1, "offset": Vector2(0, -20)},
		{"sheet": "v2_gold_node", "frame": Vector2i(48, 32), "scale": 1, "offset": Vector2(0, -16)},
		{"sheet": "v2_house_small", "frame": Vector2i(112, 96), "scale": 1, "offset": Vector2(0, -48)},
		{"sheet": "v2_house_stone", "frame": Vector2i(128, 112), "scale": 1, "offset": Vector2(0, -56)},
		{"sheet": "v2_cart_broken", "frame": Vector2i(80, 56), "scale": 1, "offset": Vector2(0, -28)},
		{"sheet": "v2_fence_broken", "frame": Vector2i(64, 40), "scale": 1, "offset": Vector2(0, -20)},
		{"sheet": "v2_haystack", "frame": Vector2i(48, 48), "scale": 1, "offset": Vector2(0, -24)},
		{"sheet": "v2_scarecrow", "frame": Vector2i(32, 48), "scale": 1, "offset": Vector2(0, -24)},
		{"sheet": "v2_woodpile", "frame": Vector2i(48, 32), "scale": 1, "offset": Vector2(0, -16)},
		{"sheet": "v2_well", "frame": Vector2i(64, 80), "scale": 1, "offset": Vector2(0, -40)},
		{"sheet": "v2_shrine", "frame": Vector2i(32, 48), "scale": 1, "offset": Vector2(0, -24)},
		{"sheet": "v2_statue_broken", "frame": Vector2i(32, 48), "scale": 1, "offset": Vector2(0, -24)},
		{"sheet": "v2_pillar_broken", "frame": Vector2i(64, 40), "scale": 1, "offset": Vector2(0, -20)},
		{"sheet": "v2_amphora_broken", "frame": Vector2i(32, 32), "scale": 1, "offset": Vector2(0, -16)},
		{"sheet": "v2_camp_abandoned", "frame": Vector2i(64, 64), "scale": 1, "offset": Vector2(0, -32)},
		{"sheet": "v2_campfire_out", "frame": Vector2i(48, 48), "scale": 1, "offset": Vector2(0, -24)},
		{"sheet": "v2_graves", "frame": Vector2i(64, 48), "scale": 1, "offset": Vector2(0, -24)},
		{"sheet": "v2_beast_bones", "frame": Vector2i(112, 80), "scale": 1, "offset": Vector2(0, -40)},
		{"sheet": "v2_ruin_barn", "frame": Vector2i(128, 112), "scale": 1, "offset": Vector2(0, -56)},
		{"sheet": "v2_ruin_windmill", "frame": Vector2i(112, 144), "scale": 1, "offset": Vector2(0, -72)},
		{"sheet": "v2_ruin_chapel", "frame": Vector2i(128, 144), "scale": 1, "offset": Vector2(0, -72)},
		{"sheet": "v2_ruin_wall_arch", "frame": Vector2i(96, 80), "scale": 1, "offset": Vector2(0, -40)},
		{"sheet": "v2_ruin_wall_window", "frame": Vector2i(96, 80), "scale": 1, "offset": Vector2(0, -40)},
		{"sheet": "v2_ruin_wall_barrels", "frame": Vector2i(96, 64), "scale": 1, "offset": Vector2(0, -32)},
		{"sheet": "v2_ruin_twostory", "frame": Vector2i(112, 144), "scale": 1, "offset": Vector2(0, -72)},
		{"sheet": "v2_ruin_manor", "frame": Vector2i(144, 128), "scale": 1, "offset": Vector2(0, -64)},
		{"sheet": "v2_ruin_gatehouse", "frame": Vector2i(128, 144), "scale": 1, "offset": Vector2(0, -72)},
		{"sheet": "v2_signpost", "frame": Vector2i(32, 48), "scale": 1, "offset": Vector2(0, -24)},
	],
	"黑潮沼澤": [
		{"sheet": "v2_corrupt_pool", "frame": Vector2i(48, 32), "scale": 1, "offset": Vector2(0, -16)},
		{"sheet": "v2_graves", "frame": Vector2i(64, 48), "scale": 1, "offset": Vector2(0, -24)},
		{"sheet": "v2_beast_bones", "frame": Vector2i(112, 80), "scale": 1, "offset": Vector2(0, -40)},
		{"sheet": "v2_statue_broken", "frame": Vector2i(32, 48), "scale": 1, "offset": Vector2(0, -24)},
		{"sheet": "v2_pillar_broken", "frame": Vector2i(64, 40), "scale": 1, "offset": Vector2(0, -20)},
		{"sheet": "v2_shrine", "frame": Vector2i(32, 48), "scale": 1, "offset": Vector2(0, -24)},
		{"sheet": "v2_ruin_wall_arch", "frame": Vector2i(96, 80), "scale": 1, "offset": Vector2(0, -40)},
		{"sheet": "v2_ruin_chapel", "frame": Vector2i(128, 144), "scale": 1, "offset": Vector2(0, -72)},
		{"sheet": "v2_cart_broken", "frame": Vector2i(80, 56), "scale": 1, "offset": Vector2(0, -28)},
		{"sheet": "v2_fence_broken", "frame": Vector2i(64, 40), "scale": 1, "offset": Vector2(0, -20)},
		{"sheet": "v2_amphora_broken", "frame": Vector2i(32, 32), "scale": 1, "offset": Vector2(0, -16)},
		{"sheet": "v2_ruin_wall_window", "frame": Vector2i(96, 80), "scale": 1, "offset": Vector2(0, -40)},
	],
	"灰燼荒原": [
		{"sheet": "v2_ruin_burnt", "frame": Vector2i(128, 112), "scale": 1, "offset": Vector2(0, -56)},
		{"sheet": "v2_ruin_forge", "frame": Vector2i(128, 112), "scale": 1, "offset": Vector2(0, -56)},
		{"sheet": "v2_beast_bones", "frame": Vector2i(112, 80), "scale": 1, "offset": Vector2(0, -40)},
		{"sheet": "v2_pillar_broken", "frame": Vector2i(64, 40), "scale": 1, "offset": Vector2(0, -20)},
		{"sheet": "v2_statue_broken", "frame": Vector2i(32, 48), "scale": 1, "offset": Vector2(0, -24)},
		{"sheet": "v2_amphora_broken", "frame": Vector2i(32, 32), "scale": 1, "offset": Vector2(0, -16)},
		{"sheet": "v2_cart_broken", "frame": Vector2i(80, 56), "scale": 1, "offset": Vector2(0, -28)},
		{"sheet": "v2_campfire_out", "frame": Vector2i(48, 48), "scale": 1, "offset": Vector2(0, -24)},
		{"sheet": "v2_ruin_wall_window", "frame": Vector2i(96, 80), "scale": 1, "offset": Vector2(0, -40)},
		{"sheet": "v2_ruin_wall_arch", "frame": Vector2i(96, 80), "scale": 1, "offset": Vector2(0, -40)},
	],
}
const LANDMARK_GAP := 760.0
const LANDMARK_CHANCE := 45  # 每格幾 % 放一個
const LANDMARK_ROAD := 330.0  # 離路至少這麼遠 (不和戰車、塔位搶)

# 王國平原 (凱昀 12/12): 示範地圖那套 Gemini 的草、花、樹、小東西和 V2 混著放。建築、廢墟只用 V2,
# 而且另外一層放得很開 (BUILDING_GAP), 房子才不會擠在一起; 樹另外長成一片一片的森林 (view/draw.gd 的 forests)
const MIX_MAP := "王國平原"
const BUILDING_GAP := 1500.0  # 沿著路每這麼長最多一棟
# D-068 提議中 (凱昀 12/26): 剛出城的路旁有廢棄農田和農舍, 越往外越少, FARM_END 以後就沒有房子了; 走到「遺跡」那一站才有城池的廢墟
const FARM_END := 4300.0  # 離王城這麼遠以後沒有農田 (一個白天大約走 3800)
const FARM_GAP := 620.0  # 沿著路每這麼長, 路的上下各最多一塊田
const FARM_ROW := 34.0  # 田埂隔多遠 (make_farm.py 的 GAP 乘 2)
const FARM_CROPS := [{"sheet": "farm_grass_tall", "frame": Vector2i(48, 48), "scale": 1}, {"sheet": "farm_grass_s", "frame": Vector2i(32, 32), "scale": 1}]  # 枯稻
const FARM_HOUSES := ["v2_house_small", "v2_house_stone", "v2_ruin_barn", "v2_ruin_windmill"]
const FARM_THINGS := ["v2_scarecrow", "v2_haystack", "v2_fence_broken", "v2_cart_broken", "v2_well", "v2_woodpile"]
const CITY_HOUSES := ["v2_ruin_gatehouse", "v2_ruin_manor", "v2_ruin_chapel", "v2_ruin_twostory"]
const CITY_WALLS := ["v2_ruin_wall_arch", "v2_ruin_wall_window", "v2_ruin_wall_barrels", "v2_pillar_broken", "v2_statue_broken"]
const FOREST_GAP := 1000.0  # 沿著路每這麼長, 路的上下各最多一片森林
const FOREST_CHANCE := 75
const MIX_DECOR_CHANCE := 70  # 王國平原的路邊裝飾比別張地圖密 (凱昀 12/12: 畫面豐富一點)
const MIX_DECOR_GAP := 105.0
const GRASS_GAP := 46.0  # 王國平原的小草一格多大 (view/draw.gd 的 grass)
# 王國平原地上的小草 (前 5 種是最小、最不搶眼的, 樹腳下用)
const GRASS_V2 := [
	{"sheet": "v2_grass_tuft", "frame": Vector2i(32, 32), "scale": 1},
	{"sheet": "v2_grass_low", "frame": Vector2i(32, 32), "scale": 1},
	{"sheet": "v2_grass_s", "frame": Vector2i(32, 32), "scale": 1},
	{"sheet": "v2_clover", "frame": Vector2i(32, 32), "scale": 1},
	{"sheet": "v2_grass_flower", "frame": Vector2i(32, 32), "scale": 1},
	{"sheet": "v2_grass_patch", "frame": Vector2i(48, 48), "scale": 1},
	{"sheet": "v2_grass_weeds", "frame": Vector2i(48, 48), "scale": 1},
	{"sheet": "v2_grass_big", "frame": Vector2i(48, 48), "scale": 1},
	{"sheet": "v2_wildflowers", "frame": Vector2i(32, 32), "scale": 1},
	{"sheet": "v2_flowers_yellow", "frame": Vector2i(32, 32), "scale": 1},
	{"sheet": "v2_grass_tuft", "frame": Vector2i(32, 32), "scale": 1},
	{"sheet": "v2_grass_low", "frame": Vector2i(32, 32), "scale": 1},
]
const MIX_LANDMARK_GAP := 540.0
const MIX_LANDMARK_ROAD := 200.0  # 王國平原的地標可以離路近一點, 鏡頭才看得到
const G_DECOR := [
	{"sheet": "g_grass_s", "frame": Vector2i(54, 46), "scale": 1, "baked": true},
	{"sheet": "g_grass_big", "frame": Vector2i(82, 68), "scale": 1, "baked": true},
	{"sheet": "g_grass_tall", "frame": Vector2i(82, 68), "scale": 1, "baked": true},
	{"sheet": "g_grass_weeds", "frame": Vector2i(82, 62), "scale": 1, "baked": true},
	{"sheet": "g_grass_flower", "frame": Vector2i(52, 44), "scale": 1, "baked": true},
	{"sheet": "g_grass_low", "frame": Vector2i(56, 42), "scale": 1, "baked": true},
	{"sheet": "g_grass_patch", "frame": Vector2i(86, 62), "scale": 1, "baked": true},
	{"sheet": "g_bush_round", "frame": Vector2i(88, 78), "scale": 1, "baked": true},
	{"sheet": "g_bush_leafy", "frame": Vector2i(72, 62), "scale": 1, "baked": true},
	{"sheet": "g_bush_berry", "frame": Vector2i(72, 66), "scale": 1, "baked": true},
	{"sheet": "g_bush_big", "frame": Vector2i(94, 80), "scale": 1, "baked": true},
	{"sheet": "g_bush_wide", "frame": Vector2i(88, 66), "scale": 1, "baked": true},
	{"sheet": "g_daisies", "frame": Vector2i(60, 52), "scale": 1, "baked": true},
	{"sheet": "g_poppies", "frame": Vector2i(60, 52), "scale": 1, "baked": true},
	{"sheet": "g_buttercups", "frame": Vector2i(58, 50), "scale": 1, "baked": true},
	{"sheet": "g_wildflowers", "frame": Vector2i(64, 56), "scale": 1, "baked": true},
	{"sheet": "g_clover", "frame": Vector2i(60, 46), "scale": 1, "baked": true},
	{"sheet": "g_lavender", "frame": Vector2i(58, 52), "scale": 1, "baked": true},
	{"sheet": "g_herb", "frame": Vector2i(36, 34), "scale": 1, "baked": true},
	{"sheet": "g_stones_s", "frame": Vector2i(48, 38), "scale": 1, "baked": true},
	{"sheet": "g_stones_m", "frame": Vector2i(58, 46), "scale": 1, "baked": true},
	{"sheet": "g_mossy_rock", "frame": Vector2i(66, 54), "scale": 1, "baked": true},
	{"sheet": "g_stump", "frame": Vector2i(48, 44), "scale": 1, "baked": true},
	{"sheet": "g_log_fallen", "frame": Vector2i(76, 50), "scale": 1, "baked": true},
	{"sheet": "g_mushrooms", "frame": Vector2i(36, 36), "scale": 1, "baked": true},
	{"sheet": "g_rocks_small", "frame": Vector2i(50, 42), "scale": 1, "baked": true},
]
const G_LANDMARKS := [
	{"sheet": "g_amphora", "frame": Vector2i(46, 44), "scale": 1, "baked": true},
	{"sheet": "g_barrels", "frame": Vector2i(64, 62), "scale": 1, "baked": true},
	{"sheet": "g_beast_bones", "frame": Vector2i(204, 164), "scale": 1, "baked": true},
	{"sheet": "g_berry_basket", "frame": Vector2i(42, 44), "scale": 1, "baked": true},
	{"sheet": "g_camp_abandoned", "frame": Vector2i(134, 118), "scale": 1, "baked": true},
	{"sheet": "g_campfire_out", "frame": Vector2i(56, 48), "scale": 1, "baked": true},
	{"sheet": "g_cart_broken", "frame": Vector2i(116, 100), "scale": 1, "baked": true},
	{"sheet": "g_crates", "frame": Vector2i(68, 66), "scale": 1, "baked": true},
	{"sheet": "g_fence_broken", "frame": Vector2i(84, 58), "scale": 1, "baked": true},
	{"sheet": "g_graves", "frame": Vector2i(106, 92), "scale": 1, "baked": true},
	{"sheet": "g_haystack", "frame": Vector2i(92, 86), "scale": 1, "baked": true},
	{"sheet": "g_pillar_broken", "frame": Vector2i(54, 50), "scale": 1, "baked": true},
	{"sheet": "g_scarecrow", "frame": Vector2i(92, 96), "scale": 1, "baked": true},
	{"sheet": "g_shrine", "frame": Vector2i(94, 108), "scale": 1, "baked": true},
	{"sheet": "g_signpost", "frame": Vector2i(62, 70), "scale": 1, "baked": true},
	{"sheet": "g_statue_broken", "frame": Vector2i(102, 130), "scale": 1, "baked": true},
	{"sheet": "g_well", "frame": Vector2i(90, 94), "scale": 1, "baked": true},
	{"sheet": "g_woodpile", "frame": Vector2i(82, 72), "scale": 1, "baked": true},
]
# 沒在用 (凱昀 12/12: 樹只用 Codex V2 的); 留著圖, 之後風格對得上再加回來
const G_TREES := [
	{"sheet": "g_tree_m", "frame": Vector2i(256, 246), "scale": 1, "baked": true},
	{"sheet": "g_tree_l", "frame": Vector2i(302, 276), "scale": 1, "baked": true},
	{"sheet": "g_tree_tall", "frame": Vector2i(174, 208), "scale": 1, "baked": true},
	{"sheet": "g_tree_s", "frame": Vector2i(144, 152), "scale": 1, "baked": true},
	{"sheet": "g_tree_pine", "frame": Vector2i(160, 180), "scale": 1, "baked": true},
]

# 介面上資源的小圖 (16×16)
const RESOURCE_ICONS := {
	"木頭": {"sheet": "v2_icon_wood", "frame": Vector2i(16, 16), "scale": 1},
	"石頭": {"sheet": "v2_icon_stone", "frame": Vector2i(16, 16), "scale": 1},
	"獸骨": {"sheet": "v2_icon_bone", "frame": Vector2i(16, 16), "scale": 1},
}
# 遠征路線圖上每一站的圖 (頭目用 ENEMIES 裡這局的那一隻)
const ROUTE := {
	"採集地": {"sheet": "v2_signpost", "frame": Vector2i(32, 48), "scale": 1},
	"森林": {"sheet": "v2_tree_s", "frame": Vector2i(64, 80), "scale": 1},
	"山谷": {"sheet": "v2_ore_node", "frame": Vector2i(48, 40), "scale": 1},
	"獵場": {"sheet": "v2_enemy_armored", "frame": Vector2i(64, 64), "frames": 8, "scale": 1},
	"遺跡": {"sheet": "v2_chest", "frame": Vector2i(32, 32), "scale": 1},
}
const DECOR_GAP := 220.0
const DECOR_CHANCE := 16  # 每格有幾 % 放東西 (原本 30, 還有紅蘑菇: 太密, 而且紅色和怪、道具搶)

# 塔: 一張圖就是整座塔 (V2), 腳對齊塔位。滿級進化換成 TOWERS_EVO 的圖、描金邊
const TOWERS := {
	"箭塔": {"sheet": "v2_tower_arrow", "frame": Vector2i(32, 48), "scale": 1, "offset": Vector2(0, -14)},
	"砲塔": {"sheet": "v2_tower_cannon", "frame": Vector2i(32, 48), "scale": 1, "offset": Vector2(0, -14)},
	"冰霜塔": {"sheet": "v2_tower_frost", "frame": Vector2i(32, 48), "scale": 1, "offset": Vector2(0, -14)},
	"雷塔": {"sheet": "v2_tower_lightning", "frame": Vector2i(32, 48), "scale": 1, "offset": Vector2(0, -14)},
	"毒霧塔": {"sheet": "v2_tower_poison", "frame": Vector2i(32, 48), "scale": 1, "offset": Vector2(0, -14)},
	"修補塔": {"sheet": "v2_tower_repair", "frame": Vector2i(32, 48), "scale": 1, "offset": Vector2(0, -14)},
}
const TOWERS_EVO := {
	"箭塔": {"sheet": "v2_tower_arrow_evo", "frame": Vector2i(32, 48), "scale": 1, "offset": Vector2(0, -14)},
	"砲塔": {"sheet": "v2_tower_cannon_evo", "frame": Vector2i(32, 48), "scale": 1, "offset": Vector2(0, -14)},
	"冰霜塔": {"sheet": "v2_tower_frost_evo", "frame": Vector2i(32, 48), "scale": 1, "offset": Vector2(0, -14)},
	"雷塔": {"sheet": "v2_tower_lightning_evo", "frame": Vector2i(32, 48), "scale": 1, "offset": Vector2(0, -14)},
	"毒霧塔": {"sheet": "v2_tower_poison_evo", "frame": Vector2i(32, 48), "scale": 1, "offset": Vector2(0, -14)},
	"修補塔": {"sheet": "v2_tower_repair_evo", "frame": Vector2i(32, 48), "scale": 1, "offset": Vector2(0, -14)},
}

const ITEMS := {
	"晶簇": {"sheet": "v2_crystal_node", "frame": Vector2i(32, 48), "scale": 1, "offset": Vector2(0, -8)},
	"養分": {"sheet": "v2_orb_nutrient", "frame": Vector2i(16, 16), "scale": 2},  # 地上很多顆時 view/items.gd 畫小一半
	"經驗": {"sheet": "v2_orb_xp", "frame": Vector2i(16, 16), "scale": 2},
	"寶箱": {"sheet": "v2_chest", "frame": Vector2i(32, 32), "scale": 1, "offset": Vector2(0, -4)},
	"樹": {"sheet": "v2_tree_pine", "frame": Vector2i(64, 112), "scale": 1, "offset": Vector2(0, -38)},  # D-025 提議中: 可以砍的樹 (每棵長怎樣照地圖和位置挑, 見 TREES)
	"石": {"sheet": "v2_stone_node", "frame": Vector2i(80, 64), "scale": 1, "offset": Vector2(0, -12)},  # 可以敲的大石頭
}

# 可以砍的樹: 每張地圖幾種, 照位置挑一種 (view/items.gd)。腳都對齊在樹的位置下面一點
# 森林的樹砍倒後的樹樁: 樹的圖 -> 它自己的樹樁 (Codex 畫的, 切面在圖中間; 腐化樹的樹幹偏左, 所以往左移)
const STUMPS := {
	"v2_tree_pine": {"sheet": "v2_stump_tree_pine", "frame": Vector2i(24, 20), "scale": 1},
	"v2_tree_tall": {"sheet": "v2_stump_tree_tall", "frame": Vector2i(24, 20), "scale": 1},
	"v2_tree_s": {"sheet": "v2_stump_tree_s", "frame": Vector2i(24, 20), "scale": 1},
	"v2_tree_m": {"sheet": "v2_stump_tree_m", "frame": Vector2i(64, 40), "scale": 1},
	"v2_tree_l": {"sheet": "v2_stump_tree_l", "frame": Vector2i(96, 56), "scale": 1},
	"v2_tree_round": {"sheet": "v2_stump_tree_round", "frame": Vector2i(80, 48), "scale": 1},
	"v2_tree_dead": {"sheet": "v2_stump_tree_dead", "frame": Vector2i(56, 36), "scale": 1},
	"v2_corrupt_tree": {"sheet": "v2_stump_corrupt_tree", "frame": Vector2i(48, 32), "scale": 1, "offset": Vector2(-16, 0)},
}
const TREES := {
	"王國平原": [{"sheet": "v2_tree_pine", "frame": Vector2i(64, 112), "scale": 1, "offset": Vector2(0, -38)}, {"sheet": "v2_tree_tall", "frame": Vector2i(64, 96), "scale": 1, "offset": Vector2(0, -30)}, {"sheet": "v2_tree_s", "frame": Vector2i(64, 80), "scale": 1, "offset": Vector2(0, -22)}, {"sheet": "v2_tree_m", "frame": Vector2i(112, 112), "scale": 1, "offset": Vector2(0, -38)}, {"sheet": "v2_tree_l", "frame": Vector2i(144, 128), "scale": 1, "offset": Vector2(0, -46)}, {"sheet": "v2_tree_round", "frame": Vector2i(112, 128), "scale": 1, "offset": Vector2(0, -46)}],
	"黑潮沼澤": [{"sheet": "v2_corrupt_tree", "frame": Vector2i(64, 80), "scale": 1, "offset": Vector2(0, -22)}, {"sheet": "v2_tree_pine", "frame": Vector2i(64, 112), "scale": 1, "offset": Vector2(0, -38)}, {"sheet": "v2_tree_tall", "frame": Vector2i(64, 96), "scale": 1, "offset": Vector2(0, -30)}],
	"灰燼荒原": [{"sheet": "v2_tree_dead", "frame": Vector2i(80, 112), "scale": 1, "offset": Vector2(0, -38)}, {"sheet": "v2_corrupt_tree", "frame": Vector2i(64, 80), "scale": 1, "offset": Vector2(0, -22)}],
}

# ---- 王城 (D-025 提議中, 範本): 建築用 Tiny Town／Tiny Dungeon 的格子拼, 每一格放大 TOWN_SCALE 倍 ----
# 每棟是由上到下的幾列格子 (欄, 列), 最下面一列貼著地面、以建築位置為中心
const TOWN_SCALE := 3
const TOWN_HOUSES := {
	"城門": [[Vector2i(3, 8), Vector2i(4, 8)], [Vector2i(3, 9), Vector2i(4, 9)], [Vector2i(3, 10), Vector2i(4, 10)]],  # 有城垛的拱門
	"酒館": [[Vector2i(4, 4), Vector2i(5, 4), Vector2i(6, 4)], [Vector2i(4, 5), Vector2i(5, 5), Vector2i(6, 5)], [Vector2i(4, 6), Vector2i(5, 6), Vector2i(6, 6)], [Vector2i(4, 7), Vector2i(5, 7), Vector2i(6, 7)]],  # 紅屋頂石屋
	"鐵匠鋪": [[Vector2i(0, 4), Vector2i(1, 4), Vector2i(2, 4)], [Vector2i(0, 5), Vector2i(1, 5), Vector2i(2, 5)], [Vector2i(0, 6), Vector2i(1, 6), Vector2i(2, 6)], [Vector2i(0, 7), Vector2i(1, 7), Vector2i(2, 7)]],  # 灰屋頂木屋
	"收容所": [[Vector2i(0, 4), Vector2i(1, 4), Vector2i(2, 4)], [Vector2i(0, 5), Vector2i(1, 5), Vector2i(2, 5)], [Vector2i(4, 6), Vector2i(5, 6), Vector2i(6, 6)], [Vector2i(4, 7), Vector2i(5, 7), Vector2i(6, 7)]],  # 灰屋頂石屋
	"伐木場": [[Vector2i(0, 5), Vector2i(2, 5)], [Vector2i(0, 6), Vector2i(2, 6)], [Vector2i(0, 7), Vector2i(1, 7)]],  # 小木屋
	"採石場": [[Vector2i(4, 5), Vector2i(6, 5)], [Vector2i(4, 6), Vector2i(6, 6)], [Vector2i(4, 7), Vector2i(5, 7)]],  # 小石屋
	"戰車工坊": [[Vector2i(4, 4), Vector2i(5, 4), Vector2i(6, 4)], [Vector2i(0, 6), Vector2i(1, 6), Vector2i(2, 6)], [Vector2i(0, 7), Vector2i(1, 7), Vector2i(2, 7)]],  # 紅屋頂木屋
}
const TOWN_PROPS := {
	"鐵砧": {"sheet": "dungeon", "cell": Vector2i(2, 6), "scale": 3},  # 鐵匠鋪門口
	"木頭": {"sheet": "town", "cell": Vector2i(10, 8), "scale": 3},  # 伐木場旁的木頭堆
	"石頭": {"sheet": "town", "cell": Vector2i(7, 3), "scale": 3},  # 採石場旁的石頭堆
	"斧頭": {"sheet": "town", "cell": Vector2i(7, 10), "scale": 3},
	"鎬": {"sheet": "town", "cell": Vector2i(7, 9), "scale": 3},
	"國王": {"sheet": "dungeon", "cell": Vector2i(4, 8), "scale": 4},  # 白髮長者 (頭上的王冠是程式畫的)
	"大樹": {"sheet": "town", "cell": Vector2i(4, 0), "scale": 4},  # 背景的樹: (4,0) 樹冠 + (4,1) 樹幹
	"大樹幹": {"sheet": "town", "cell": Vector2i(4, 1), "scale": 4},
	"草地": {"sheet": "town", "cell": Vector2i(0, 0), "scale": 3},
	"路": {"sheet": "town", "cell": Vector2i(4, 3), "scale": 3},
	"城垛": {"sheet": "town", "cell": Vector2i(4, 8), "scale": 3},  # 城牆頂
	"牆": {"sheet": "town", "cell": Vector2i(6, 10), "scale": 3},  # 城牆身
	"柵欄左": {"sheet": "town", "cell": Vector2i(8, 6), "scale": 3},  # 空地的圍欄
	"柵欄": {"sheet": "town", "cell": Vector2i(9, 6), "scale": 3},
	"柵欄右": {"sheet": "town", "cell": Vector2i(10, 6), "scale": 3},
	"告示牌": {"sheet": "town", "cell": Vector2i(11, 6), "scale": 3},
}

# 地上道具 (V2 16×16, 放大 2 倍才看得清楚)
const PICKUPS := {
	"烤肉": {"sheet": "v2_pickup_meat", "frame": Vector2i(16, 16), "scale": 2},
	"磁石": {"sheet": "v2_pickup_magnet", "frame": Vector2i(16, 16), "scale": 2},
	"震波": {"sheet": "v2_pickup_shockwave", "frame": Vector2i(16, 16), "scale": 2},
	"沙漏": {"sheet": "v2_pickup_hourglass", "frame": Vector2i(16, 16), "scale": 2},
}
const BET_TOTEM := {"圖騰": {"sheet": "bet_totem", "frame": Vector2i(16, 32), "scale": 2}}
const NUTRIENT_PACK := {"sheet": "v2_icon_nutrient_pack", "frame": Vector2i(16, 16), "scale": 1}  # 介面上的養分包

# 武器的小圖示 (V2 32×32): 名字 -> 檔名; 進化後的圖示是 檔名_evo。介面上的圖示表在 view/ui.gd
const WEAPON_ICON_FILES := {"飛刀": "knife", "旋斧": "axe", "落雷": "thunder", "火環": "firering", "長矛": "spear", "連鎖閃電": "chain", "毒池": "poison", "寒霜": "frost", "迴旋鏢": "boomerang", "血鐮": "scythe", "隕石": "meteor", "聖光": "holy", "十字弩": "crossbow", "震地錘": "hammer", "旋風": "whirlwind"}

static var on := true  # 設定頁的「素材圖」開關; 關掉時 pick() 一律回傳空的, 畫面就全部是色塊
static var loaded := false
static var textures := {}  # sheet 名字 -> 圖 (最近點取樣)
static var whites := {}  # sheet 名字 -> 同一張圖的全白剪影 (被打到閃白、精英的金邊用)
static var nothing := {}


# 像素圖要用最近點取樣才不會糊。只包在這裡用到的圖上 (CanvasTexture), 不改專案預設值, 所以文字和其他畫面不受影響
static func crisp(tex: Texture2D) -> CanvasTexture:
	var out := CanvasTexture.new()
	out.diffuse_texture = tex
	out.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	return out


# 凱昀 12/12: 畫面太細、看不出是像素 -> 場景的圖 (地面、水、樹、草、石頭、建築) 每 2×2 合成 1 格再放大回原大小,
# 畫面上一格像素變 2 倍大, 範圍和大小都不變。人物、怪、塔、特效、圖示不粗化 (32×48 的人砍半臉和裝備會糊掉);
# 凱昀 12/12: 場景的東西 (含 Gemini 的 g_ 圖、寶箱、牢籠) 和影子都要一樣粗
const CHUNK := 2
# 凱昀 12/13: 人物、塔、圖示、道具也一樣粗, 全部同樣大的像素。例外: 16 像素高的投射物本來就放大 2 倍畫 (一格 = 2×2), 再粗會整支不見
# 12/15 試玩: 地上的經驗、養分、道具 (16×16, 放大 2 倍畫) 再粗就是 4×4 一格, 比背景粗一倍 -> 一樣不再粗, 畫出來剛好 2×2 一格
const KEEP_FINE := ["v2_shot_arrow", "v2_shot_cannon", "v2_shot_frost", "v2_shot_lightning", "v2_hand_lantern",  # 油燈 16 像素高, 一樣不再粗
	"v2_orb_xp", "v2_orb_nutrient", "v2_pickup_meat", "v2_pickup_magnet", "v2_pickup_shockwave", "v2_pickup_hourglass"]
const COARSE_DIR := "res://assets/coarse/%s.png"  # 先算好的粗圖 (保留外框; assets/coarse/make_coarse.py), 沒有才在載入時用最近點粗化


static func coarse(id: String) -> bool:
	return (id.begins_with("v2_") or id.begins_with("g_")) and not KEEP_FINE.any(func(p: String) -> bool: return id.begins_with(p))


# 圖的像素粗 CHUNK 倍 (取樣不混色: 顏色還是原本那幾色, 透明的邊還是一刀切), 大小不變
static func chunky(img: Image) -> Image:
	var out := img.duplicate() as Image
	out.convert(Image.FORMAT_RGBA8)
	var size := out.get_size()
	out.resize(ceili(size.x / float(CHUNK)), ceili(size.y / float(CHUNK)), Image.INTERPOLATE_NEAREST)
	out.resize(size.x, size.y, Image.INTERPOLATE_NEAREST)
	return out


# 先算好粗圖的 Gemini 圖: 軟影子已經拿掉, 不算「烤好影子」, 改畫像素影子
static var unbaked := {}


# 凱昀 12/23: 畫面上每一格像素要一樣粗 (PIXEL; V2、Gemini、地面都是 2)。戰車 Lv1～Lv5 (PixelLab) 一格只有 1.5,
# 馬車和馬 (素材包放大 3 倍) 一格 3 -> 載入時換成一格 2 的圖, 畫面上的大小不變 (原圖不動, 無頭模式拿不到圖就照原圖畫)
const PIXEL := 2.0
const REGRID := {"cart": 3.0}  # 圖 -> 原本畫的倍數
static var regridded := {}  # 換好的圖 -> 現在畫的倍數 (PIXEL)


# 原本一格 from 的圖換成一格 PIXEL: 1.5 -> 寬高 3/4; 3 -> 先放大 2 倍 (EPX, 斜邊不會變鋸齒) 再 3/4。換不了回傳 null
static func regrid(img: Image, from: float) -> Image:
	if from == 3.0:
		img = epx(img)
	if from not in [1.5, 3.0] or img.get_width() % 4 != 0 or img.get_height() % 4 != 0:
		return null
	return shrink34(img)


# 每 4×4 格縮成 3×3: 新的一格看蓋到哪幾個舊格 (面積權重 COVER), 取權重最大的顏色; 平手取暗的 (1 格的細外框不會不見, 也不會變 2 格)
const COVER := [[[0, 1.0], [1, 1.0 / 3.0]], [[1, 2.0 / 3.0], [2, 2.0 / 3.0]], [[2, 1.0 / 3.0], [3, 1.0]]]
static func shrink34(src: Image) -> Image:
	src = src.duplicate() as Image
	src.convert(Image.FORMAT_RGBA8)
	var sw := src.get_width()
	var data := src.get_data()
	var w := sw / 4 * 3
	var h := src.get_height() / 4 * 3
	var out := PackedByteArray()
	out.resize(w * h * 4)
	for ty in h:
		var rows: Array = COVER[ty % 3]
		for tx in w:
			var cols: Array = COVER[tx % 3]
			var picks: Array[int] = []
			var weights: Array[float] = []
			for r: Array in rows:
				for c: Array in cols:
					var i: int = ((ty / 3 * 4 + r[0]) * sw + tx / 3 * 4 + c[0]) * 4
					var px := data.decode_u32(i) if data[i + 3] >= 128 else 0  # 半透明以下都算透明
					var k := picks.find(px)
					if k < 0:
						picks.append(px)
						weights.append(r[1] * c[1])
					else:
						weights[k] += r[1] * c[1]
			var best := 0
			for k in picks.size():
				if weights[k] > weights[best] + 0.001 or absf(weights[k] - weights[best]) <= 0.001 and darker(picks[k], picks[best]):
					best = k
			out.encode_u32((ty * w + tx) * 4, picks[best])
	return Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, out)


# a 比 b 暗 (透明的最亮: 平手時留下不透明的那格)
static func darker(a: int, b: int) -> bool:
	var lum := func(p: int) -> float: return 1e9 if p == 0 else (p & 255) * 0.3 + (p >> 8 & 255) * 0.59 + (p >> 16 & 255) * 0.11
	return lum.call(a) < lum.call(b)


# 像素圖放大 2 倍 (EPX / Scale2x): 斜的邊放大後還是斜的, 不是一階一階的大方塊
static func epx(src: Image) -> Image:
	src = src.duplicate() as Image
	src.convert(Image.FORMAT_RGBA8)
	var w := src.get_width()
	var h := src.get_height()
	var out := Image.create(w * 2, h * 2, false, Image.FORMAT_RGBA8)
	for y in h:
		for x in w:
			var p := src.get_pixel(x, y)
			var a := src.get_pixel(x, maxi(y - 1, 0))
			var b := src.get_pixel(mini(x + 1, w - 1), y)
			var c := src.get_pixel(maxi(x - 1, 0), y)
			var d := src.get_pixel(x, mini(y + 1, h - 1))
			out.set_pixel(x * 2, y * 2, a if c == a and c != d and a != b else p)
			out.set_pixel(x * 2 + 1, y * 2, b if a == b and a != c and b != d else p)
			out.set_pixel(x * 2, y * 2 + 1, c if d == c and d != b and c != a else p)
			out.set_pixel(x * 2 + 1, y * 2 + 1, d if b == d and b != a and d != c else p)
	return out


static func baked(img: Dictionary) -> bool:
	return img.get("baked", false) and not unbaked.has(img.sheet)


# 所有的圖合成一大張 (開遊戲時做一次): 顯示卡每換一張圖就要多跑一趟, 幾十種怪、樹、人用同一張, 滿場時省很多時間。
# 拿不到圖 (無頭模式) 或放不下的就照原本一張一張
const ATLAS := 2048
static var atlas: CanvasTexture
static var page: Image  # atlas 的像素
static var spots := {}  # 圖 (textures、whites 裡的, 或 Units.oval 的大小) -> 在大圖的哪裡


static func pack(pieces: Dictionary) -> void:  # 圖 -> Image
	var keys := pieces.keys()
	keys.sort_custom(func(a: Variant, b: Variant) -> bool: return pieces[a].get_height() > pieces[b].get_height())
	var sheet := Image.create(ATLAS, ATLAS, false, Image.FORMAT_RGBA8)
	var at := Vector2i.ZERO
	var row := 0
	for key: Variant in keys:
		var img: Image = pieces[key]
		var size := img.get_size()
		if at.x + size.x + 1 > ATLAS:
			at = Vector2i(0, at.y + row)
			row = 0
		if size.x >= ATLAS or at.y + size.y + 1 > ATLAS:
			continue
		var all := Rect2i(Vector2i.ZERO, size)
		for off: Vector2i in [Vector2i.ONE, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.ZERO]:  # 右邊和下面多留一排一樣的: 剛好讀到邊上時和單張的圖一樣, 不會讀到隔壁
			sheet.blit_rect(img, all, at + off)
		spots[key] = Vector2(at)
		at.x += size.x + 1
		row = maxi(row, size.y + 1)
	page = sheet
	atlas = crisp(ImageTexture.create_from_image(sheet))


# 換季 (view/season.gd): 大圖裡 tex 那一塊換成 img; 都換完再 seal 一次
static func repack(tex: Texture2D, img: Image) -> void:
	if spots.has(tex) and page != null:
		var size := img.get_size()
		for off: Vector2i in [Vector2i.ONE, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.ZERO]:
			page.blit_rect(img, Rect2i(Vector2i.ZERO, size), Vector2i(spots[tex]) + off)


static func seal() -> void:
	if page != null:
		(atlas.diffuse_texture as ImageTexture).update(page)


static func setup() -> void:
	loaded = true
	var pieces := {}
	for id in SHEETS:
		if not ResourceLoader.exists(SHEETS[id]):
			continue
		var pre := ResourceLoader.exists(COARSE_DIR % id)  # 細的 (人物、塔、圖示) 也有一份: 只換了棕色外框
		if pre and id.begins_with("g_"):
			unbaked[id] = true
		var tex: Texture2D = load(COARSE_DIR % id) if pre else load(SHEETS[id])
		if OS.get_cmdline_user_args().has("trees=3d") and ResourceLoader.exists("res://assets/trees3d/%s.png" % id):  # 試玩版比較用: 樹和石頭換成 3D 模型拍的圖
			tex = load("res://assets/trees3d/%s.png" % id)
		if tex == null:
			continue
		if coarse(id) and not ResourceLoader.exists(COARSE_DIR % id):
			var raw := tex.get_image()  # 無頭模式拿不到圖, 就照原圖
			if raw != null and not raw.is_empty():
				tex = ImageTexture.create_from_image(chunky(raw))
		if REGRID.has(id):
			var raw := tex.get_image()
			var fine := regrid(raw, REGRID[id]) if raw != null and not raw.is_empty() else null
			if fine != null:
				tex = ImageTexture.create_from_image(fine)
				regridded[id] = PIXEL
		if id == "creatures":  # 拉車的馬 (HORSE 那一格) 也換成一格 2 的圖, 另存成 "horse"
			var raw := tex.get_image()
			if raw != null and not raw.is_empty():
				var cut := Rect2i(Vector2i(HORSE.cell) * CELL, Vector2i(CELL, CELL))
				textures["horse"] = crisp(ImageTexture.create_from_image(regrid(raw.get_region(cut), float(HORSE.scale))))
		textures[id] = crisp(tex)
		if id.begins_with("wagon"):
			continue  # 戰車不用受傷閃白的剪影 (大圖逐點處理會拖慢開遊戲)
		var image := tex.get_image()  # 無頭模式 (測試) 拿不到圖, 就不做剪影
		if image == null or image.is_empty():
			continue
		image.convert(Image.FORMAT_RGBA8)
		pieces[textures[id]] = image.duplicate()
		for y in image.get_height():
			for x in image.get_width():
				image.set_pixel(x, y, Color(1, 1, 1, image.get_pixel(x, y).a))
		whites[id] = crisp(ImageTexture.create_from_image(image))
		alphas[id] = image  # 算像素影子用 (cast)
		if id.begins_with("v2_enemy") or id.begins_with("v2_boss"):
			pieces[whites[id]] = image
	if not pieces.is_empty():
		pieces.merge(load("res://view/units.gd").shadows())
		pack(pieces)


# 戰車等級 lv (1～5) 的圖和放在哪、放大幾倍: [圖, 左上角, 倍數]; Lv 圖不見就用舊的戰車圖, 都沒有 (或素材圖關掉) 回傳空陣列
static func wagon(lv: int) -> Array:
	var tex := sheet("wagon%d" % clampi(lv, 1, 5))
	if tex != null:
		return [tex, WAGON_LV_AT[clampi(lv, 1, 5) - 1], WAGON_LV_SCALE]
	tex = sheet("wagon")
	return [tex, WAGON_AT, float(WAGON_SCALE)] if tex != null else []


# 這張圖畫的倍數: 換成一格 2 的用 PIXEL, 沒換的照原本 (REGRID)
static func scale_of(id: String) -> float:
	return regridded.get(id, REGRID.get(id, 1.0))


# 拉車的馬: 換好一格 2 的圖就用那張
static func horse() -> Dictionary:
	return HORSE_FINE if textures.has("horse") else HORSE


# 查對照表: 有圖回傳那一筆, 沒有 (或開關關掉、圖檔不見) 回傳空字典
# 坐在車上、營火旁的人。沒有坐姿圖的當國民
const SITTING := ["獵戶", "國民", "遊民", "士兵", "老兵", "藥師"]


static func seated(who: String) -> Dictionary:
	return pick({"d": {"sheet": "v2_npc_sit", "frame": Vector2i(32, 48), "frames": 6, "f": maxi(SITTING.find(who), 0) if who in SITTING else 1, "scale": 1}}, "d")


static func pick(table: Dictionary, name: String) -> Dictionary:
	if not on:
		return nothing
	if not loaded:
		setup()
	var img: Dictionary = table.get(name, nothing)
	if img.is_empty() or not textures.has(img.sheet):
		return nothing
	return img


# 畫出來的寬高 (畫面像素)。scale > 0: 塞進邊長 CELL × scale 的正方形 (小圖示用; V2 的長方形圖照比例縮)
# 圖畫在 at 時腳底 (圖的下緣) 的 y: 前後順序照這個排
static func foot(img: Dictionary, at: Vector2) -> float:
	return at.y + img.get("offset", Vector2.ZERO).y + dims(img).y / 2.0 if not img.is_empty() else at.y


static func dims(img: Dictionary, scale := 0) -> Vector2:
	if img.has("frame"):
		var raw := Vector2(img.frame)
		if scale > 0:
			return raw * (CELL * scale / maxf(raw.x, raw.y))
		return raw * float(img.scale)
	var px: float = CELL * (scale if scale > 0 else int(img.scale))
	return Vector2(px, px)


# 第 f 格動畫在圖上的範圍 (舊的格子圖只有一格)
static func region(img: Dictionary, f := 0) -> Rect2:
	if img.has("frame"):
		var size := Vector2(img.frame)
		return Rect2(Vector2(size.x * posmod(f + int(img.get("f", 0)), int(img.get("frames", 1))), 0.0), size)
	return Rect2(Vector2(img.cell) * CELL, Vector2(CELL, CELL))


# 不會動的東西站在哪裡: 挪最多 1 單位, 讓圖的左上角落在 2×2 的格子上。整個世界 (地面、樹、草、影子) 才會是同一張像素格子
static func snug(img: Dictionary, at: Vector2) -> Vector2:
	if img.is_empty():  # 沒有素材圖 (畫色塊) 就不挪
		return at
	var corner: Vector2 = (at + img.get("offset", Vector2.ZERO)).round() - (dims(img) / 2.0).round()
	return at + (corner / PIXEL).round() * PIXEL - corner


# 畫一格圖, 中心在 at。flip: 左右翻面; white: 畫全白剪影 (再用 tint 染成想要的顏色); scale: 0 = 照對照表; f: 第幾格動畫
static func put(g: CanvasItem, img: Dictionary, at: Vector2, flip := false, tint := Color.WHITE, white := false, scale := 0, f := 0) -> void:
	if img.is_empty() or not textures.has(img.sheet):
		return
	var size := dims(img, scale)
	var corner: Vector2 = (at + img.get("offset", Vector2.ZERO)).round() - (size / 2.0).round()
	var color: Color = tint if white else tint * img.get("tint", Color.WHITE)
	var tex: Texture2D = whites.get(img.sheet, textures[img.sheet]) if white else textures[img.sheet]
	# 寬度給負的就是左右翻面
	g.draw_texture_rect_region(tex, Rect2(corner, Vector2(-size.x if flip != img.get("faces_left", false) else size.x, size.y)), region(img, f), color)


# 斜斜的影子 (和 Gemini 圖烤好的影子同一個方向: 太陽在左上後方, 每高 1 像素影子往右 SUN.x、往下 SUN.y):
# 像素影子 (凱昀 12/12: 看得出來是像素的影子): 先一格一格算好存起來, 畫的時候對齊像素格子。V2 的樹、建築、裝飾用 (Gemini 的圖影子已經畫在圖上, baked 的不用)
const SUN := Vector2(0.55, 0.28)
const SHADOW := Color(0.05, 0.07, 0.18, 0.45)


static var alphas := {}  # 每張圖的剪影 (只看透明度)
static var back := false  # 2.5D: 小草的影子也往右上倒, 和 view/stage.gd 的太陽同方向
const SUN_BACK := Vector2(0.6, -0.36)
static var shadows := {}  # 算好的像素影子: 圖 -> 哪一種 (翻不翻、往哪倒) -> [圖, 左上角離腳底多遠]。每幀每個東西都要查, 不要組字串當鑰匙


static func cast(g: CanvasItem, img: Dictionary, at: Vector2, flip := false, dark := 0.0, deep := 1.0) -> void:
	if img.is_empty() or baked(img) or not alphas.has(img.sheet) or dark >= 1.0 or img.get("scale", 1) != 1:
		return
	var made: Dictionary = shadows.get_or_add(img.sheet, {})
	var key := int(flip) * 4 + (2 if back else int(overhead))
	if not made.has(key):
		made[key] = (overhead_of if overhead and not back else shadow_of).call(alphas[img.sheet], region(img), flip, coarse(img.sheet))
	var s: Array = made[key]
	var size := dims(img)
	var foot: Vector2 = (at + img.get("offset", Vector2.ZERO)).round() - (size / 2.0).round() + Vector2(0.0, size.y - 2.0)  # 圖的左下角往上 2
	g.draw_texture(s[0], foot + s[1], Color(SHADOW, minf(SHADOW.a * deep, 0.8) * (1.0 - dark)))


# 一格圖的像素影子: 每個不透明的點, 離腳底高 h 就往右移 SUN.x × h、往下 SUN.y × h, 落在整數格子上 (一格一格的, 不是糊的);
# 影子的外緣再隔一格挖掉一格 (棋盤格), 邊邊看起來比較淡。回傳 [白色的圖, 左上角離「圖左邊、腳底那一排」多遠]
static func shadow_of(src: Image, rect: Rect2, flip: bool, big_px := false) -> Array:
	var w := int(rect.size.x)
	var h := int(rect.size.y)
	var foot := h - 2
	for y in range(h - 1, -1, -1):  # 腳底 = 最下面有東西的那一排 (小草的圖下面常常留白, 影子才不會飄起來)
		if range(w).any(func(x: int) -> bool: return src.get_pixel(int(rect.position.x) + x, int(rect.position.y) + y).a > 0.5):
			foot = y
			break
	var sun := SUN_BACK if back else SUN
	var out_w := w + ceili(sun.x * foot) + 1
	var out_h := ceili(absf(sun.y) * foot) + 1
	var top := out_h - 1 if sun.y < 0.0 else 0  # 影子往上倒: 腳底在圖的最下面一排
	if big_px:  # 影子的格子也要對齊: 腳底離左上角偶數排, 寬高都是偶數
		var pad := (foot - top) & 1
		top += pad
		out_h += pad
		out_h += out_h & 1
		out_w += out_w & 1
	var hit := PackedByteArray()
	hit.resize(out_w * out_h)
	for y in h:
		var up := maxi(foot - y, 0)
		var dy := clampi(top + roundi(sun.y * up), 0, out_h - 1)
		var dx := roundi(sun.x * up)
		for x in w:
			if src.get_pixel(int(rect.position.x) + x, int(rect.position.y) + y).a > 0.5:
				var sx := w - 1 - x if flip else x
				hit[dy * out_w + sx + dx] = 1  # 影子往下 (地上離太陽遠的那邊)
	var out := Image.create(out_w, out_h, false, Image.FORMAT_RGBA8)
	for y in out_h:
		for x in out_w:
			if hit[y * out_w + x] == 0:
				continue
			var edge := false
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var q := Vector2i(x, y) + d
				if q.x < 0 or q.y < 0 or q.x >= out_w or q.y >= out_h or hit[q.y * out_w + q.x] == 0:
					edge = true
			out.set_pixel(x, y, Color.WHITE)
	return [crisp(ImageTexture.create_from_image(chunky(out) if big_px else out)), Vector2(0.0, foot - (h - 2) - top)]  # 粗的圖影子也一樣粗


# 凱昀 12/12: 太陽也可以在正上方 -> 影子在東西正下方: 整個剪影上下壓扁成 OVERHEAD 倍, 上下顛倒往腳底下面倒,
# 凱昀 12/13: 影子的樹幹要接著樹幹 (腳底那排貼著腳底), 樹梢在最下面。一塊實心、邊緣一格一格。回傳格式和 shadow_of 一樣
const OVERHEAD := 0.34
static var overhead := true  # false: 用斜的影子 (shadow_of)


static func overhead_of(src: Image, rect: Rect2, flip: bool, big_px := false) -> Array:
	var w := int(rect.size.x)
	var h := int(rect.size.y)
	var rows := []
	for y in h:
		if range(w).any(func(x: int) -> bool: return src.get_pixel(int(rect.position.x) + x, int(rect.position.y) + y).a > 0.5):
			rows.append(y)
	if rows.is_empty():
		return [crisp(ImageTexture.create_from_image(Image.create(1, 1, false, Image.FORMAT_RGBA8))), Vector2.ZERO]
	var top: int = rows[0]
	var foot: int = rows[-1]
	var tall := roundi((foot - top) * OVERHEAD) + 1
	var out := Image.create(w, tall + 1 + (tall + 1 & 1 if big_px else 0), false, Image.FORMAT_RGBA8)
	for y in range(top, foot + 1):
		var ny := roundi((foot - y) * OVERHEAD)  # 顛倒: 腳底那排在影子最上面
		for x in w:
			if src.get_pixel(int(rect.position.x) + x, int(rect.position.y) + y).a > 0.5:
				out.set_pixel(w - 1 - x if flip else x, ny, Color.WHITE)
	return [crisp(ImageTexture.create_from_image(chunky(out) if big_px else out)), Vector2(0.0, foot - 1 - (h - 2))]  # 影子第一排貼著腳底 (往上一格蓋住接縫)


# 沿著圖的外形描一圈邊 (精英的金邊、滿級塔): 把剪影往八個方向各移 thick 畫一次, 再由呼叫的人把圖畫在上面
static func rim(g: CanvasItem, img: Dictionary, at: Vector2, flip: bool, color: Color, thick: float, scale := 0) -> void:
	if img.is_empty() or not whites.has(img.sheet):
		return
	for x in [-thick, 0.0, thick]:
		for y in [-thick, 0.0, thick]:
			if x != 0.0 or y != 0.0:
				put(g, img, at + Vector2(x, y), flip, color, true, scale)


# 整張圖 (巨獸這種不是一格一格的圖用); 開關關著或圖沒載到就回傳 null
static func sheet(id: String) -> Texture2D:
	if not on:
		return null
	if not loaded:
		setup()
	return textures.get(id)


# 這一筆畫出來的邊長 (畫面像素; 長方形的取寬)
static func side(img: Dictionary, scale := 0) -> float:
	return dims(img, scale).x
