extends Node2D
## Shadow Paws - kucing bayangan mengumpulkan tulang ikan di kuburan,
## sambil menghindari hantu berjubah merah.
## Kontrol: Panah / WASD, atau tahan klik / sentuh layar untuk bergerak.

const W := 480.0
const H := 900.0
const HUD_H := 60.0

# --- Ukuran frame pada spritesheet ---
const PLAYER_FRAME := Vector2(96, 93)    # 4 kolom x 8 baris
const ENEMY_FRAME := Vector2(106, 144)   # 4 kolom x 4 baris
const PLAYER_SCALE := 0.95
const ENEMY_SCALE := 0.42
const COIN_W := 44.0

# --- Baris animasi pada spritesheet ---
const P_ROW_DOWN := 4
const P_ROW_UP := 5
const P_ROW_RIGHT := 1
const P_ROW_LEFT := 3
const E_ROW_DOWN := 0
const E_ROW_LEFT := 1
const E_ROW_RIGHT := 2
const E_ROW_UP := 3

# --- Gameplay ---
const PLAYER_R := 15.0
const COIN_R := 20.0
const ENEMY_R := 17.0
const SPEED := 230.0
const START_ENEMIES := 3
const MAX_ENEMIES := 10
const START_COINS := 4

enum State { TITLE, PLAY, OVER }

var tex_bg: Texture2D = preload("res://assets/background.png")
var tex_player: Texture2D = preload("res://assets/player_sheet.png")
var tex_enemy: Texture2D = preload("res://assets/entity_sheet.png")
var tex_coin: Texture2D = preload("res://assets/fish_bone.png")

var state := State.TITLE
var player_pos := Vector2(W / 2.0, H * 0.7)
var player_row := P_ROW_DOWN
## Shadow Paws 2.0
## Kucing bayangan mengumpulkan tulang ikan di 10 level, menghindari musuh.
## Menu utama, pengaturan suara, kredit, level 1-10, musik, dan efek suara.
##
## Kontrol: Panah / WASD, atau tahan klik / sentuh di area permainan.
## Esc / P = jeda.

const VW := 1280.0
const VH := 720.0
const FIELD := Rect2(390.0, 0.0, 500.0, 720.0)   # area permainan (potret) di tengah layar
const MS := 1280.0 / 1672.0                      # skala gambar menu (1672 px) -> layar (1280 px)

const MAX_LEVEL := 10
const MAX_LIVES := 3
const LEVEL_TARGETS := [10, 20, 30, 40, 50, 60, 70, 80, 90, 100]   # poin untuk lolos tiap level

const SPEED := 235.0
const PLAYER_R := 13.0
const PICK_R := 26.0
const P_SCALE := 1.3
const E_SCALE := 1.1
const P_FRAME := Vector2(96.0, 93.0)
const CELL := 56.0
const HEART_CELL := Vector2(69.0, 63.0)
const HEART_FRAMES := 9

# Baris animasi spritesheet kucing
const ROW_DOWN := 4
const ROW_UP := 5
const ROW_RIGHT := 1
const ROW_LEFT := 3
# Baris animasi spritesheet musuh
const E_DOWN := 0
const E_LEFT := 1
const E_RIGHT := 2
const E_UP := 3

const K_FISH := 0
const K_GOLD := 1
const K_HEART := 2

const SAVE_PATH := "user://shadow_paws.cfg"

# Musuh tiap pasangan level: 0 = lv 1-2, 1 = lv 3-4, 2 = lv 5-6, 3 = lv 7-8, 4 = lv 9-10
const ENEMY_PATHS := {
	0: ["res://assets/entities/e12_a.png", "res://assets/entities/e12_b.png", "res://assets/entities/e12_c.png", "res://assets/entities/e12_d.png"],
	1: ["res://assets/entities/e34_a.png", "res://assets/entities/e34_b.png", "res://assets/entities/e34_c.png"],
	2: ["res://assets/entities/e56_a.png", "res://assets/entities/e56_b.png", "res://assets/entities/e56_c.png"],
	3: ["res://assets/entities/e78_a.png", "res://assets/entities/e78_b.png", "res://assets/entities/e78_c.png"],
	4: ["res://assets/entities/e910_a.png", "res://assets/entities/e910_b.png", "res://assets/entities/e910_c.png", "res://assets/entities/e910_d.png", "res://assets/entities/e910_e.png"],
}
const GROUP_NAMES := ["Hantu Berkerudung", "Penjaga Bayangan", "Kelelawar Mata Satu", "Kelelawar & Hantu Salju", "Iblis & Beruang Buas"]
const BG_PATHS := [
	"res://assets/backgrounds/bg_1_2.jpg", "res://assets/backgrounds/bg_3_4.jpg", "res://assets/backgrounds/bg_5_6.jpg",
	"res://assets/backgrounds/bg_7_8.jpg", "res://assets/backgrounds/bg_9_10.jpg",
]
const MENU_PATHS := [
	"res://assets/menu/main_menu.png", "res://assets/menu/settings_menu.png", "res://assets/menu/credits_menu.png",
]

enum State { MENU, SETTINGS, CREDITS, PLAY, PAUSE, CLEAR, OVER, WIN }


class Enemy:
	var pos := Vector2.ZERO
	var vel := Vector2.ZERO
	var wdir := Vector2.RIGHT
	var turn := 0.0
	var anim := 0.0
	var skin := 0


class Pickup:
	var kind := 0
	var pos := Vector2.ZERO
	var life := -1.0
	var phase := 0.0


class FloatText:
	var pos := Vector2.ZERO
	var text := ""
	var age := 0.0
	var col := Color.WHITE


# ---------------------------------------------------------------- state
var state: State = State.MENU
var sel := 0
var t := 0.0
var font: Font
var last_mouse := Vector2(-1.0, -1.0)
var drag_slider := -1
var pointer_down := false

var game_vol := 80      # slider "Sound In The Game"
var menu_vol := 60      # slider "Sound In The Main Menu"
var best_score := 0

var level := 1
var level_pts := 0
var total_score := 0
var lives := MAX_LIVES
var player_pos := Vector2.ZERO
var player_row := ROW_DOWN
var player_moving := false
var player_anim := 0.0
var invuln := 0.0
var intro := 0.0
var clear_timer := 0.0
var heart_timer := 0.0
var enemies: Array[Enemy] = []
var pickups: Array[Pickup] = []
var popups: Array[FloatText] = []
var stars: Array[Vector3] = []

# ---------------------------------------------------------------- aset
var tex_menu: Array[Texture2D] = []
var tex_bg: Array[Texture2D] = []
var enemy_tex: Array = []
var tex_player: Texture2D
var tex_fish: Texture2D
var tex_gold: Texture2D
var tex_heart: Texture2D
var tex_dead: Texture2D

var layer_bg: Node2D
var layer_world: Node2D
var layer_ui: Node2D

var menu_music: AudioStreamPlayer
var game_music: AudioStreamPlayer
var sfx_players: Array[AudioStreamPlayer] = []
var sfx: Dictionary = {}


# ================================================================ setup
func _ready() -> void:
	randomize()
	font = ThemeDB.fallback_font
	load_data()
	load_assets()
	build_audio()
	for i in 70:
		var x := randf_range(0.0, VW)
		if x > FIELD.position.x - 6.0 and x < FIELD.end.x + 6.0:
			x = randf_range(0.0, FIELD.position.x - 10.0)
		stars.append(Vector3(x, randf_range(0.0, VH), randf() * TAU))
	layer_bg = make_layer(CanvasItem.TEXTURE_FILTER_LINEAR, _draw_bg)
	layer_world = make_layer(CanvasItem.TEXTURE_FILTER_NEAREST, _draw_world)
	layer_ui = make_layer(CanvasItem.TEXTURE_FILTER_LINEAR, _draw_ui)
	set_state(State.MENU, 0)


func make_layer(filter: CanvasItem.TextureFilter, cb: Callable) -> Node2D:
	var n := Node2D.new()
	n.texture_filter = filter
	add_child(n)
	n.draw.connect(cb)
	return n


func load_assets() -> void:
	for p in MENU_PATHS:
		tex_menu.append(load(p))
	for p in BG_PATHS:
		tex_bg.append(load(p))
	for g in 5:
		var arr: Array = []
		var paths: Array = ENEMY_PATHS[g]
		for p in paths:
			arr.append(load(p))
		enemy_tex.append(arr)
	tex_player = load("res://assets/player/cat_sheet.png")
	tex_fish = load("res://assets/objects/fish_bone.png")
	tex_gold = load("res://assets/objects/gold_bone.png")
	tex_heart = load("res://assets/objects/heart_strip.png")
	tex_dead = load("res://assets/player/dead.jpg")


func load_music(path: String) -> AudioStream:
	var s := load(path) as AudioStreamMP3
	if s != null:
		s.loop = true
	return s


func build_audio() -> void:
	menu_music = AudioStreamPlayer.new()
	menu_music.stream = load_music("res://assets/music/menu.mp3")
	add_child(menu_music)
	game_music = AudioStreamPlayer.new()
	game_music.stream = load_music("res://assets/music/game.mp3")
	add_child(game_music)
	# cadangan kalau loop tidak aktif: putar ulang saat selesai
	menu_music.finished.connect(func() -> void: menu_music.play())
	game_music.finished.connect(func() -> void: game_music.play())
	for i in 6:
		var p := AudioStreamPlayer.new()
		add_child(p)
		sfx_players.append(p)
	sfx["coin"] = make_tone(PackedFloat32Array([880.0, 1320.0]), 0.06, 0.5)
	sfx["gold"] = make_tone(PackedFloat32Array([660.0, 880.0, 1100.0, 1760.0]), 0.07, 0.5)
	sfx["heart"] = make_tone(PackedFloat32Array([523.0, 659.0, 784.0, 1046.0]), 0.09, 0.5)
	sfx["hit"] = make_tone(PackedFloat32Array([260.0, 200.0, 150.0, 110.0]), 0.07, 0.7)
	sfx["clear"] = make_tone(PackedFloat32Array([523.0, 659.0, 784.0, 1046.0, 1318.0]), 0.12, 0.5)
	sfx["win"] = make_tone(PackedFloat32Array([523.0, 659.0, 784.0, 1046.0, 784.0, 1046.0, 1318.0, 1568.0]), 0.14, 0.5)
	sfx["over"] = make_tone(PackedFloat32Array([392.0, 330.0, 262.0, 196.0]), 0.2, 0.6)
	sfx["click"] = make_tone(PackedFloat32Array([740.0]), 0.05, 0.4)
	apply_volumes()


func make_tone(freqs: PackedFloat32Array, note_len: float, vol: float) -> AudioStreamWAV:
	var rate := 22050
	var per: int = int(rate * note_len)
	var data := PackedByteArray()
	data.resize(per * freqs.size() * 2)
	var idx := 0
	var phase := 0.0
	for fi in freqs.size():
		var f: float = freqs[fi]
		for i in per:
			var env: float = 1.0 - float(i) / float(per)
			env = env * env
			phase += TAU * f / float(rate)
			var s: float = (sin(phase) * 0.7 + sin(phase * 2.0) * 0.2) * env * vol
			data.encode_s16(idx * 2, int(clampf(s, -1.0, 1.0) * 32000.0))
			idx += 1
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = rate
	w.stereo = false
	w.data = data
	return w


func vol_db(v: int) -> float:
	if v <= 0:
		return -80.0
	return linear_to_db(float(v) / 100.0)


func apply_volumes() -> void:
	if menu_music != null:
		menu_music.volume_db = vol_db(menu_vol)
	if game_music != null:
		game_music.volume_db = vol_db(game_vol)


func play_sfx(sfx_name: String) -> void:
	if not sfx.has(sfx_name):
		return
	for p in sfx_players:
		if not p.playing:
			p.stream = sfx[sfx_name]
			p.volume_db = vol_db(game_vol)
			p.play()
			return


func play_music(which: AudioStreamPlayer) -> void:
	var other: AudioStreamPlayer = game_music if which == menu_music else menu_music
	if other.playing:
		other.stop()
	if not which.playing:
		which.play()


func load_data() -> void:
	var cf := ConfigFile.new()
	if cf.load(SAVE_PATH) == OK:
		game_vol = clampi(int(cf.get_value("audio", "game_vol", 80)), 0, 100)
		menu_vol = clampi(int(cf.get_value("audio", "menu_vol", 60)), 0, 100)
		best_score = int(cf.get_value("progress", "best_score", 0))


func save_data() -> void:
	var cf := ConfigFile.new()
	cf.set_value("audio", "game_vol", game_vol)
	cf.set_value("audio", "menu_vol", menu_vol)
	cf.set_value("progress", "best_score", best_score)
	cf.save(SAVE_PATH)


# ================================================================ state & menu logic
func in_menu() -> bool:
	return state == State.MENU or state == State.SETTINGS or state == State.CREDITS


func set_state(s: State, new_sel: int = 0) -> void:
	state = s
	sel = new_sel
	drag_slider = -1
	pointer_down = false
	if in_menu():
		play_music(menu_music)


func orig_rect(x0: float, y0: float, x1: float, y1: float) -> Rect2:
	return Rect2(x0 * MS, y0 * MS, (x1 - x0) * MS, (y1 - y0) * MS)


func slider_rect(i: int) -> Rect2:
	var cy := 395.0 if i == 0 else 558.0
	return orig_rect(574.0, cy - 22.0, 1160.0, cy + 22.0)


func ov_labels() -> PackedStringArray:
	if state == State.PAUSE:
		return PackedStringArray(["Lanjutkan", "Mulai Ulang", "Menu Utama"])
	return PackedStringArray(["Main Lagi", "Menu Utama"])


func ov_rects() -> Array:
	var n := ov_labels().size()
	var y0 := 300.0 if state == State.PAUSE else 470.0
	var out: Array = []
	for i in n:
		out.append(Rect2(490.0, y0 + 76.0 * float(i), 300.0, 60.0))
	return out


func pause_button_rect() -> Rect2:
	return Rect2(940.0, 610.0, 290.0, 56.0)


func current_rects() -> Array:
	match state:
		State.MENU:
			return [
				orig_rect(1108.0, 451.0, 1599.0, 547.0),
				orig_rect(1113.0, 564.0, 1596.0, 643.0),
				orig_rect(1113.0, 660.0, 1596.0, 738.0),
				orig_rect(1113.0, 753.0, 1596.0, 832.0),
			]
		State.SETTINGS:
			return [
				slider_rect(0).grow_individual(20.0, 26.0, 20.0, 26.0),
				slider_rect(1).grow_individual(20.0, 26.0, 20.0, 26.0),
				orig_rect(434.0, 649.0, 810.0, 749.0),
				orig_rect(861.0, 649.0, 1240.0, 749.0),
			]
		State.CREDITS:
			return [orig_rect(669.0, 790.0, 1005.0, 884.0)]
		State.PAUSE, State.OVER, State.WIN:
			return ov_rects()
		State.PLAY:
			return [pause_button_rect()]
	return []


func activate(i: int) -> void:
	play_sfx("click")
	match state:
		State.MENU:
			match i:
				0: start_game()
				1: set_state(State.SETTINGS, 2)
				2: set_state(State.CREDITS, 0)
				3: get_tree().quit()
		State.SETTINGS:
			if i == 2:
				save_data()
				set_state(State.MENU, 1)
			elif i == 3:
				game_vol = 80
				menu_vol = 60
				apply_volumes()
				save_data()
		State.CREDITS:
			set_state(State.MENU, 2)
		State.PAUSE:
			match i:
				0: set_state(State.PLAY)
				1: start_game()
				2: set_state(State.MENU, 0)
		State.OVER, State.WIN:
			if i == 0:
				start_game()
			else:
				set_state(State.MENU, 0)
		State.PLAY:
			set_state(State.PAUSE, 0)


func set_slider_from_x(i: int, x: float) -> void:
	var tr := slider_rect(i)
	var v := int(round(clampf((x - tr.position.x) / tr.size.x, 0.0, 1.0) * 100.0))
	set_volume(i, v)


func set_volume(i: int, v: int) -> void:
	v = clampi(v, 0, 100)
	if i == 0:
		game_vol = v
	else:
		menu_vol = v
	apply_volumes()


func update_hover() -> void:
	var mp := get_global_mouse_position()
	if mp == last_mouse:
		return
	last_mouse = mp
	if state == State.PLAY or state == State.CLEAR:
		return
	var rs := current_rects()
	for i in rs.size():
		var r: Rect2 = rs[i]
		if r.has_point(mp):
			sel = i


func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		var k := event as InputEventKey
		if k.pressed and not k.echo:
			on_key(k.keycode)
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				on_press()
			else:
				on_release()
	elif event is InputEventMouseMotion:
		if drag_slider >= 0:
			set_slider_from_x(drag_slider, get_global_mouse_position().x)


func on_press() -> void:
	var mp := get_global_mouse_position()
	if state == State.CLEAR:
		return
	var rs := current_rects()
	for i in rs.size():
		var r: Rect2 = rs[i]
		if r.has_point(mp):
			sel = i
			if state == State.SETTINGS and i < 2:
				drag_slider = i
				set_slider_from_x(i, mp.x)
			else:
				activate(i)
			return
	if state == State.PLAY and FIELD.has_point(mp):
		pointer_down = true


func on_release() -> void:
	pointer_down = false
	if drag_slider >= 0:
		var was := drag_slider
		drag_slider = -1
		save_data()
		if was == 0:
			play_sfx("coin")


func on_key(code: Key) -> void:
	var up := code == KEY_UP or code == KEY_W
	var down := code == KEY_DOWN or code == KEY_S
	var ok := code == KEY_ENTER or code == KEY_KP_ENTER or code == KEY_SPACE
	var esc := code == KEY_ESCAPE or code == KEY_BACKSPACE
	var n := current_rects().size()
	match state:
		State.PLAY:
			if code == KEY_ESCAPE or code == KEY_P:
				set_state(State.PAUSE, 0)
		State.CLEAR:
			pass
		State.PAUSE:
			if code == KEY_ESCAPE or code == KEY_P:
				set_state(State.PLAY)
			elif up:
				sel = wrapi(sel - 1, 0, n)
			elif down:
				sel = wrapi(sel + 1, 0, n)
			elif ok:
				activate(sel)
		State.MENU:
			if up:
				sel = wrapi(sel - 1, 0, n)
			elif down:
				sel = wrapi(sel + 1, 0, n)
			elif ok:
				activate(sel)
		State.SETTINGS:
			if esc:
				activate(2)
			elif up:
				sel = wrapi(sel - 1, 0, n)
			elif down:
				sel = wrapi(sel + 1, 0, n)
			elif (code == KEY_LEFT or code == KEY_A) and sel < 2:
				set_volume(sel, (game_vol if sel == 0 else menu_vol) - 5)
				save_data()
			elif (code == KEY_RIGHT or code == KEY_D) and sel < 2:
				set_volume(sel, (game_vol if sel == 0 else menu_vol) + 5)
				save_data()
			elif ok:
				activate(sel)
		State.CREDITS:
			if esc or ok:
				activate(0)
		State.OVER, State.WIN:
			if esc:
				set_state(State.MENU, 0)
			elif up:
				sel = wrapi(sel - 1, 0, n)
			elif down:
				sel = wrapi(sel + 1, 0, n)
			elif ok:
				activate(sel)


# ================================================================ gameplay
func start_game() -> void:
	total_score = 0
	lives = MAX_LIVES
	play_music(game_music)
	begin_level(1)


func enemy_group() -> int:
	return clampi((level - 1) >> 1, 0, 4)


func level_target() -> int:
	var v: int = LEVEL_TARGETS[level - 1]
	return v


func begin_level(n: int) -> void:
	level = n
	level_pts = 0
	player_pos = Vector2(FIELD.position.x + FIELD.size.x * 0.5, VH * 0.75)
	player_row = ROW_DOWN
	player_moving = false
	invuln = 2.0
	intro = 2.2
	heart_timer = 4.0
	enemies.clear()
	pickups.clear()
	popups.clear()
	var count := 2 + ((level + 1) >> 1)
	var tex_list: Array = enemy_tex[enemy_group()]
	for i in count:
		var e := Enemy.new()
		e.pos = far_pos(player_pos, 240.0, 40.0)
		e.wdir = Vector2.from_angle(randf() * TAU)
		e.vel = e.wdir * enemy_speed()
		e.turn = randf_range(0.5, 2.0)
		e.skin = randi() % tex_list.size()
		enemies.append(e)
	refill_pickups()
	set_state(State.PLAY)


func enemy_speed() -> float:
	return 60.0 + 10.0 * float(level)


func rand_field_pos(margin: float) -> Vector2:
	return Vector2(
		randf_range(FIELD.position.x + margin, FIELD.end.x - margin),
		randf_range(margin, VH - margin))


func far_pos(from: Vector2, min_d: float, margin: float) -> Vector2:
	var p := rand_field_pos(margin)
	for _i in 25:
		if p.distance_to(from) >= min_d:
			return p
		p = rand_field_pos(margin)
	return p


func spawn_pickup(kind: int) -> void:
	var p := Pickup.new()
	p.kind = kind
	p.pos = far_pos(player_pos, 90.0, 34.0)
	p.phase = randf() * TAU
	if kind == K_GOLD:
		p.life = 9.0
	elif kind == K_HEART:
		p.life = 12.0
	pickups.append(p)


func refill_pickups() -> void:
	var want := 4 + (level >> 1)
	var have := 0
	var golds := 0
	for p in pickups:
		if p.kind == K_FISH:
			have += 1
		elif p.kind == K_GOLD:
			have += 1
			golds += 1
	while have < want:
		if golds < 2 and randf() < 0.14 + 0.012 * float(level):
			spawn_pickup(K_GOLD)
			golds += 1
		else:
			spawn_pickup(K_FISH)
		have += 1


func has_heart() -> bool:
	for p in pickups:
		if p.kind == K_HEART:
			return true
	return false


func add_popup(pos: Vector2, text: String, col: Color) -> void:
	var p := FloatText.new()
	p.pos = pos
	p.text = text
	p.col = col
	popups.append(p)


func add_points(n: int, pos: Vector2) -> void:
	level_pts += n
	total_score += n
	if total_score > best_score:
		best_score = total_score
	add_popup(pos, "+%d" % n, Color(1.0, 0.86, 0.3) if n > 1 else Color(1.0, 1.0, 1.0))
	if level_pts >= level_target():
		complete_level()


func complete_level() -> void:
	pickups.clear()
	enemies.clear()
	save_data()
	if level >= MAX_LEVEL:
		play_sfx("win")
		set_state(State.WIN, 0)
	else:
		play_sfx("clear")
		clear_timer = 2.6
		set_state(State.CLEAR)


func hit_player(from: Vector2) -> void:
	lives -= 1
	invuln = 1.8
	play_sfx("hit")
	player_pos += (player_pos - from).normalized() * 50.0
	clamp_player()
	if lives <= 0:
		lives = 0
		save_data()
		play_sfx("over")
		set_state(State.OVER, 0)


func clamp_player() -> void:
	player_pos.x = clampf(player_pos.x, FIELD.position.x + 22.0, FIELD.end.x - 22.0)
	player_pos.y = clampf(player_pos.y, 26.0, VH - 22.0)


func update_play(dt: float) -> void:
	if invuln > 0.0:
		invuln -= dt
	if intro > 0.0:
		intro -= dt

	# --- gerak kucing
	var dir := Vector2.ZERO
	if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A):
		dir.x -= 1.0
	if Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D):
		dir.x += 1.0
	if Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_W):
		dir.y -= 1.0
	if Input.is_key_pressed(KEY_DOWN) or Input.is_key_pressed(KEY_S):
		dir.y += 1.0
	if dir == Vector2.ZERO and pointer_down:
		var delta_v := get_global_mouse_position() - player_pos
		if delta_v.length() > 8.0:
			dir = delta_v.normalized()
	player_moving = dir != Vector2.ZERO
	if player_moving:
		dir = dir.normalized()
		player_pos += dir * SPEED * dt
		player_anim += dt
		if absf(dir.x) > absf(dir.y):
			player_row = ROW_RIGHT if dir.x > 0.0 else ROW_LEFT
		else:
			player_row = ROW_DOWN if dir.y > 0.0 else ROW_UP
	else:
		player_anim = 0.0
	clamp_player()

	# --- musuh
	var spd := enemy_speed()
	var homing := minf(0.2 + 0.06 * float(level), 0.7)
	for e in enemies:
		e.turn -= dt
		if e.turn <= 0.0:
			e.turn = randf_range(1.0, 2.2)
			e.wdir = Vector2.from_angle(randf() * TAU)
		var to_p := (player_pos - e.pos).normalized()
		var d := (e.wdir * (1.0 - homing) + to_p * homing).normalized()
		e.vel = e.vel.lerp(d * spd, minf(4.0 * dt, 1.0))
		e.pos += e.vel * dt
		e.anim += dt
		var lo_x := FIELD.position.x + 24.0
		var hi_x := FIELD.end.x - 24.0
		if e.pos.x < lo_x:
			e.pos.x = lo_x
			e.vel.x = absf(e.vel.x)
			e.wdir.x = absf(e.wdir.x)
		elif e.pos.x > hi_x:
			e.pos.x = hi_x
			e.vel.x = -absf(e.vel.x)
			e.wdir.x = -absf(e.wdir.x)
		if e.pos.y < 30.0:
			e.pos.y = 30.0
			e.vel.y = absf(e.vel.y)
			e.wdir.y = absf(e.wdir.y)
		elif e.pos.y > VH - 26.0:
			e.pos.y = VH - 26.0
			e.vel.y = -absf(e.vel.y)
			e.wdir.y = -absf(e.wdir.y)
		if invuln <= 0.0 and e.pos.distance_to(player_pos) < PLAYER_R + 16.0 * E_SCALE:
			hit_player(e.pos)
			if state != State.PLAY:
				return

	# --- item
	var i := pickups.size() - 1
	while i >= 0:
		var p := pickups[i]
		if p.life > 0.0:
			p.life -= dt
			if p.life <= 0.0:
				pickups.remove_at(i)
				i -= 1
				continue
		if p.pos.distance_to(player_pos) < PICK_R + PLAYER_R:
			var at := p.pos
			var kind := p.kind
			pickups.remove_at(i)
			if kind == K_FISH:
				play_sfx("coin")
				add_points(1, at)
			elif kind == K_GOLD:
				play_sfx("gold")
				add_points(5, at)
			else:
				play_sfx("heart")
				if lives < MAX_LIVES:
					lives += 1
				add_popup(at, "+1 nyawa", Color(1.0, 0.45, 0.55))
			if state != State.PLAY:
				return
		i -= 1
	refill_pickups()

	# --- heart muncul hanya saat nyawa tinggal 1
	if lives == 1:
		if not has_heart():
			heart_timer -= dt
			if heart_timer <= 0.0:
				spawn_pickup(K_HEART)
				heart_timer = 7.0
	else:
		heart_timer = 4.0


func _process(delta: float) -> void:
	t += delta
	update_hover()
	if state == State.PLAY:
		update_play(delta)
	elif state == State.CLEAR:
		clear_timer -= delta
		if clear_timer <= 0.0:
			begin_level(level + 1)
	var i := popups.size() - 1
	while i >= 0:
		popups[i].age += delta
		popups[i].pos.y -= 40.0 * delta
		if popups[i].age > 0.9:
			popups.remove_at(i)
		i -= 1
	layer_bg.queue_redraw()
	layer_world.queue_redraw()
	layer_ui.queue_redraw()


# ================================================================ drawing helpers
func txt(L: CanvasItem, s: String, pos: Vector2, size: int, col: Color, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT, w: float = -1.0) -> void:
	L.draw_string(font, pos + Vector2(2.0, 2.0), s, align, w, size, Color(0.0, 0.0, 0.0, 0.65))
	L.draw_string(font, pos, s, align, w, size, col)


func fill_ellipse(L: CanvasItem, c: Vector2, rx: float, ry: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 24:
		var a := TAU * float(i) / 24.0
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	L.draw_colored_polygon(pts, col)


func paint_paw(L: CanvasItem, c: Vector2, r: float, col: Color) -> void:
	L.draw_circle(c + Vector2(0.0, r * 0.28), r * 0.42, col)
	L.draw_circle(c + Vector2(-r * 0.55, -r * 0.18), r * 0.2, col)
	L.draw_circle(c + Vector2(-r * 0.2, -r * 0.5), r * 0.2, col)
	L.draw_circle(c + Vector2(r * 0.2, -r * 0.5), r * 0.2, col)
	L.draw_circle(c + Vector2(r * 0.55, -r * 0.18), r * 0.2, col)


func paint_panel(L: CanvasItem, r: Rect2) -> void:
	L.draw_rect(r, Color(0.07, 0.03, 0.16, 0.93), true)
	L.draw_rect(r, Color(0.5, 0.28, 0.95), false, 3.0)
	L.draw_rect(r.grow(-6.0), Color(0.25, 0.12, 0.5), false, 1.5)


func paint_btn(L: CanvasItem, r: Rect2, label: String, hot: bool) -> void:
	L.draw_rect(r, Color(0.32, 0.14, 0.62) if hot else Color(0.16, 0.07, 0.34), true)
	L.draw_rect(r, Color(0.9, 0.75, 1.0) if hot else Color(0.5, 0.28, 0.95), false, 3.0)
	txt(L, label, Vector2(r.position.x, r.position.y + r.size.y * 0.5 + 9.0), 26, Color(0.95, 0.9, 1.0), HORIZONTAL_ALIGNMENT_CENTER, r.size.x)


func paint_highlight(L: CanvasItem, r: Rect2) -> void:
	var pulse := 0.5 + 0.5 * sin(t * 6.0)
	L.draw_rect(r.grow(3.0), Color(0.85, 0.6, 1.0, 0.10 + 0.08 * pulse), true)
	L.draw_rect(r.grow(3.0), Color(1.0, 0.85, 1.0, 0.65 + 0.3 * pulse), false, 3.0)


func cover_src(tex: Texture2D, dest: Rect2) -> Rect2:
	var ts := tex.get_size()
	var sc := maxf(dest.size.x / ts.x, dest.size.y / ts.y)
	var sz := dest.size / sc
	return Rect2((ts - sz) * 0.5, sz)


# ================================================================ drawing: background layer
func _draw_bg() -> void:
	var L := layer_bg
	L.draw_rect(Rect2(0.0, 0.0, VW, VH), Color(0.06, 0.03, 0.13))
	match state:
		State.MENU:
			L.draw_texture_rect(tex_menu[0], Rect2(0.0, 0.0, VW, VH), false)
		State.SETTINGS:
			L.draw_texture_rect(tex_menu[1], Rect2(0.0, 0.0, VW, VH), false)
		State.CREDITS:
			L.draw_texture_rect(tex_menu[2], Rect2(0.0, 0.0, VW, VH), false)
		_:
			draw_field(L)


func draw_field(L: CanvasItem) -> void:
	for s in stars:
		var a := 0.25 + 0.35 * (0.5 + 0.5 * sin(t * 1.6 + s.z))
		L.draw_rect(Rect2(s.x, s.y, 3.0, 3.0), Color(0.8, 0.7, 1.0, a))
	var idx := clampi((level - 1) >> 1, 0, 4)
	var bg := tex_bg[idx]
	L.draw_texture_rect_region(bg, FIELD, cover_src(bg, FIELD))
	L.draw_rect(FIELD, Color(0.0, 0.0, 0.08, 0.12), true)
	for p in pickups:
		var bob := sin(t * 3.0 + p.phase) * 3.0
		var c := p.pos + Vector2(0.0, bob)
		if p.kind == K_HEART and p.life < 3.0 and fmod(t, 0.3) < 0.15:
			continue
		if p.kind == K_GOLD and p.life < 3.0 and fmod(t, 0.3) < 0.15:
			continue
		if p.kind == K_FISH:
			L.draw_circle(c, 22.0, Color(0.8, 0.9, 1.0, 0.10))
			L.draw_texture_rect(tex_fish, Rect2(c - Vector2(27.0, 13.5), Vector2(54.0, 27.0)), false)
		elif p.kind == K_GOLD:
			L.draw_circle(c, 30.0, Color(1.0, 0.8, 0.2, 0.18))
			L.draw_circle(c, 20.0, Color(1.0, 0.85, 0.3, 0.16))
			L.draw_texture_rect(tex_gold, Rect2(c - Vector2(31.0, 15.5), Vector2(62.0, 31.0)), false)
		else:
			L.draw_circle(c, 30.0, Color(1.0, 0.3, 0.45, 0.18))
			var fr := int(t * 10.0 + p.phase) % HEART_FRAMES
			var src := Rect2(float(fr) * HEART_CELL.x, 0.0, HEART_CELL.x, HEART_CELL.y)
			L.draw_texture_rect_region(tex_heart, Rect2(c - Vector2(20.0, 18.0), Vector2(40.0, 36.0)), src)
	L.draw_rect(FIELD.grow(3.0), Color(0.55, 0.3, 1.0), false, 5.0)


# ================================================================ drawing: world layer (pixel art)
func _draw_world() -> void:
	if in_menu():
		return
	var L := layer_world
	var items: Array = []
	for e in enemies:
		items.append([e.pos.y, 0, e])
	items.append([player_pos.y, 1, null])
	items.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	var g := enemy_group()
	var col_seq := [0, 1, 2, 1]
	for it in items:
		if it[1] == 0:
			var e: Enemy = it[2]
			var tex: Texture2D = enemy_tex[g][e.skin]
			var row := E_DOWN
			if absf(e.vel.x) > absf(e.vel.y):
				row = E_RIGHT if e.vel.x > 0.0 else E_LEFT
			else:
				row = E_DOWN if e.vel.y > 0.0 else E_UP
			var col: int = col_seq[int(e.anim * 7.0) % 4]
			var src := Rect2(float(col) * CELL, float(row) * CELL, CELL, CELL)
			var dest := Rect2(e.pos - Vector2(CELL * 0.5, 31.0) * E_SCALE, Vector2(CELL, CELL) * E_SCALE)
			fill_ellipse(L, e.pos + Vector2(0.0, 22.0 * E_SCALE), 15.0, 5.0, Color(0.0, 0.0, 0.0, 0.28))
			L.draw_texture_rect_region(tex, dest, src)
		else:
			draw_player(L)


func draw_player(L: CanvasItem) -> void:
	if state == State.OVER:
		return
	var blink := invuln > 0.0 and fmod(t, 0.16) < 0.08
	var a := 0.35 if blink else 1.0
	fill_ellipse(L, player_pos + Vector2(0.0, 20.0), 19.0, 6.0, Color(0.0, 0.0, 0.0, 0.35 * a))
	L.draw_circle(player_pos + Vector2(0.0, 2.0), 30.0, Color(0.7, 0.5, 1.0, 0.10 * a))
	L.draw_circle(player_pos + Vector2(0.0, 2.0), 20.0, Color(0.8, 0.6, 1.0, 0.10 * a))
	var col := 0
	if player_moving:
		col = int(player_anim * 9.0) % 4
	var src := Rect2(float(col) * P_FRAME.x, float(player_row) * P_FRAME.y, P_FRAME.x, P_FRAME.y)
	var dest := Rect2(player_pos - P_FRAME * 0.5 * P_SCALE, P_FRAME * P_SCALE)
	L.draw_texture_rect_region(tex_player, dest, src, Color(1.0, 1.0, 1.0, a))


# ================================================================ drawing: UI layer
func _draw_ui() -> void:
	var L := layer_ui
	match state:
		State.MENU:
			paint_highlight(L, current_rects()[sel])
		State.SETTINGS:
			draw_settings(L)
		State.CREDITS:
			paint_highlight(L, current_rects()[0])
		_:
			draw_hud(L)
			draw_popups(L)
			draw_overlay(L)


func draw_settings(L: CanvasItem) -> void:
	var cover := Color(16.0 / 255.0, 8.0 / 255.0, 41.0 / 255.0)
	L.draw_rect(orig_rect(560.0, 345.0, 1330.0, 437.0), cover, true)
	L.draw_rect(orig_rect(560.0, 510.0, 1330.0, 605.0), cover, true)
	for i in 2:
		var v := game_vol if i == 0 else menu_vol
		var tr := slider_rect(i)
		L.draw_rect(tr.grow(3.0), Color(0.38, 0.2, 0.8), true)
		L.draw_rect(tr, Color(0.07, 0.03, 0.2), true)
		var fw := tr.size.x * float(v) / 100.0
		if fw > 0.0:
			L.draw_rect(Rect2(tr.position, Vector2(fw, tr.size.y)), Color(0.5, 0.3, 0.95), true)
			L.draw_rect(Rect2(tr.position, Vector2(fw, tr.size.y * 0.35)), Color(0.75, 0.55, 1.0, 0.45), true)
		var kc := Vector2(tr.position.x + fw, tr.get_center().y)
		L.draw_circle(kc, tr.size.y * 0.74, Color(0.1, 0.04, 0.26))
		L.draw_circle(kc, tr.size.y * 0.62, Color(0.55, 0.32, 1.0))
		paint_paw(L, kc, tr.size.y * 0.44, Color.WHITE)
		txt(L, "%d%%" % v, Vector2(1190.0 * MS, tr.get_center().y + 11.0), 32, Color(0.9, 0.82, 1.0))
	paint_highlight(L, current_rects()[sel])


func draw_hud(L: CanvasItem) -> void:
	var lp := Rect2(20.0, 20.0, 350.0, 680.0)
	var rp := Rect2(910.0, 20.0, 350.0, 680.0)
	paint_panel(L, lp)
	paint_panel(L, rp)
	var soft := Color(0.7, 0.6, 0.95)
	var bright := Color(0.97, 0.93, 1.0)
	# ---- panel kiri
	txt(L, "SHADOW PAWS", Vector2(lp.position.x, 70.0), 32, Color(0.78, 0.55, 1.0), HORIZONTAL_ALIGNMENT_CENTER, lp.size.x)
	txt(L, "LEVEL", Vector2(48.0, 135.0), 22, soft)
	txt(L, "%d / %d" % [level, MAX_LEVEL], Vector2(48.0, 205.0), 64, bright)
	txt(L, "TARGET POIN", Vector2(48.0, 270.0), 22, soft)
	txt(L, "%d / %d" % [level_pts, level_target()], Vector2(48.0, 318.0), 42, Color(1.0, 0.86, 0.35))
	var bar := Rect2(48.0, 336.0, 294.0, 26.0)
	L.draw_rect(bar.grow(3.0), Color(0.4, 0.22, 0.85), true)
	L.draw_rect(bar, Color(0.06, 0.02, 0.16), true)
	var frac := clampf(float(level_pts) / float(level_target()), 0.0, 1.0)
	L.draw_rect(Rect2(bar.position, Vector2(bar.size.x * frac, bar.size.y)), Color(0.62, 0.36, 1.0), true)
	txt(L, "NYAWA", Vector2(48.0, 425.0), 22, soft)
	for i in MAX_LIVES:
		var hr := Rect2(48.0 + 70.0 * float(i), 442.0, 56.0, 51.0)
		var hc := Color(1.0, 1.0, 1.0, 1.0) if i < lives else Color(0.15, 0.1, 0.2, 0.7)
		L.draw_texture_rect_region(tex_heart, hr, Rect2(0.0, 0.0, HEART_CELL.x, HEART_CELL.y), hc)
	txt(L, "MUSUH", Vector2(48.0, 550.0), 22, soft)
	txt(L, GROUP_NAMES[enemy_group()], Vector2(48.0, 588.0), 25, bright)
	txt(L, "Level %d-%d" % [enemy_group() * 2 + 1, enemy_group() * 2 + 2], Vector2(48.0, 620.0), 20, soft)
	# ---- panel kanan
	txt(L, "SKOR", Vector2(938.0, 70.0), 22, soft)
	txt(L, "%d" % total_score, Vector2(938.0, 130.0), 56, bright)
	txt(L, "TERBAIK", Vector2(938.0, 185.0), 22, soft)
	txt(L, "%d" % best_score, Vector2(938.0, 228.0), 36, Color(1.0, 0.86, 0.35))
	L.draw_texture_rect(tex_fish, Rect2(938.0, 285.0, 64.0, 32.0), false)
	txt(L, "+1 poin", Vector2(1020.0, 311.0), 24, bright)
	L.draw_texture_rect(tex_gold, Rect2(938.0, 340.0, 64.0, 32.0), false)
	txt(L, "+5 poin", Vector2(1020.0, 366.0), 24, bright)
	L.draw_texture_rect_region(tex_heart, Rect2(950.0, 394.0, 40.0, 36.0), Rect2(0.0, 0.0, HEART_CELL.x, HEART_CELL.y))
	txt(L, "+1 nyawa", Vector2(1020.0, 422.0), 24, bright)
	txt(L, "(muncul saat nyawa tinggal 1)", Vector2(938.0, 452.0), 16, soft)
	txt(L, "Panah / WASD atau tahan klik", Vector2(938.0, 520.0), 18, soft)
	txt(L, "untuk bergerak. Esc / P = jeda", Vector2(938.0, 544.0), 18, soft)
	var pb := pause_button_rect()
	paint_btn(L, pb, "JEDA", state == State.PLAY and pb.has_point(get_global_mouse_position()))


func draw_popups(L: CanvasItem) -> void:
	for p in popups:
		var a := clampf(1.0 - p.age / 0.9, 0.0, 1.0)
		var c: Color = p.col
		c.a = a
		txt(L, p.text, p.pos + Vector2(-40.0, -20.0), 26, c, HORIZONTAL_ALIGNMENT_CENTER, 80.0)
	if state == State.PLAY and intro > 0.0:
		var a2 := clampf(intro, 0.0, 1.0)
		var cx := FIELD.position.x
		txt(L, "LEVEL %d" % level, Vector2(cx, 300.0), 64, Color(1.0, 1.0, 1.0, a2), HORIZONTAL_ALIGNMENT_CENTER, FIELD.size.x)
		txt(L, "Kumpulkan %d poin" % level_target(), Vector2(cx, 345.0), 26, Color(1.0, 0.86, 0.35, a2), HORIZONTAL_ALIGNMENT_CENTER, FIELD.size.x)


func draw_overlay(L: CanvasItem) -> void:
	var full := Rect2(0.0, 0.0, VW, VH)
	match state:
		State.CLEAR:
			var r := Rect2(FIELD.position.x + 30.0, 250.0, FIELD.size.x - 60.0, 200.0)
			paint_panel(L, r)
			txt(L, "LEVEL %d SELESAI!" % level, Vector2(r.position.x, 320.0), 38, Color(1.0, 0.86, 0.35), HORIZONTAL_ALIGNMENT_CENTER, r.size.x)
			var nxt: int = LEVEL_TARGETS[level]
			txt(L, "Berikutnya: Level %d" % (level + 1), Vector2(r.position.x, 372.0), 24, Color(0.95, 0.9, 1.0), HORIZONTAL_ALIGNMENT_CENTER, r.size.x)
			txt(L, "Target %d poin" % nxt, Vector2(r.position.x, 406.0), 22, Color(0.75, 0.65, 0.95), HORIZONTAL_ALIGNMENT_CENTER, r.size.x)
		State.PAUSE:
			L.draw_rect(full, Color(0.0, 0.0, 0.0, 0.62), true)
			paint_panel(L, Rect2(470.0, 190.0, 340.0, 340.0))
			txt(L, "JEDA", Vector2(470.0, 265.0), 52, Color(0.95, 0.9, 1.0), HORIZONTAL_ALIGNMENT_CENTER, 340.0)
			draw_ov_buttons(L)
		State.OVER:
			L.draw_rect(full, Color(0.0, 0.0, 0.0, 0.7), true)
			var card := Rect2(490.0, 36.0, 300.0, 300.0)
			L.draw_rect(card.grow(6.0), Color(0.5, 0.28, 0.95), true)
			L.draw_texture_rect(tex_dead, card, false)
			txt(L, "Skor: %d   |   Level: %d" % [total_score, level], Vector2(0.0, 385.0), 28, Color(0.97, 0.93, 1.0), HORIZONTAL_ALIGNMENT_CENTER, VW)
			txt(L, "Terbaik: %d" % best_score, Vector2(0.0, 424.0), 24, Color(1.0, 0.86, 0.35), HORIZONTAL_ALIGNMENT_CENTER, VW)
			draw_ov_buttons(L)
		State.WIN:
			L.draw_rect(full, Color(0.0, 0.0, 0.0, 0.7), true)
			paint_panel(L, Rect2(380.0, 60.0, 520.0, 570.0))
			txt(L, "SELAMAT!", Vector2(380.0, 150.0), 64, Color(1.0, 0.86, 0.35), HORIZONTAL_ALIGNMENT_CENTER, 520.0)
			txt(L, "Kamu menamatkan semua 10 level", Vector2(380.0, 205.0), 26, Color(0.95, 0.9, 1.0), HORIZONTAL_ALIGNMENT_CENTER, 520.0)
			L.draw_texture_rect(tex_gold, Rect2(590.0, 240.0, 100.0, 50.0), false)
			txt(L, "Skor akhir: %d" % total_score, Vector2(380.0, 340.0), 36, Color(0.97, 0.93, 1.0), HORIZONTAL_ALIGNMENT_CENTER, 520.0)
			txt(L, "Terbaik: %d" % best_score, Vector2(380.0, 385.0), 26, Color(1.0, 0.86, 0.35), HORIZONTAL_ALIGNMENT_CENTER, 520.0)
			draw_ov_buttons(L)


func draw_ov_buttons(L: CanvasItem) -> void:
	var rs := ov_rects()
	var labels := ov_labels()
	for i in rs.size():
		var r: Rect2 = rs[i]
		paint_btn(L, r, labels[i], i == sel)
