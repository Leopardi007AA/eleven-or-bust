extends Node2D

const ARENA := Rect2(48, 112, 864, 360)
const PLAYER_RADIUS := 14.0
const ROUND_SECONDS := 25.0
const CASHOUT_TIME := 1.5
const ROUND_START_SAFE_SECONDS := 2.0
const MIN_DIE_START_DISTANCE := 360.0
const MAX_ROUNDS := 11
const COIN_VALUE := 5
const FONT_SIZE := 20
const PLAYER_IDLE_TEX = preload("res://assets/art/player_idle.png")
const COIN_TEX = preload("res://assets/art/coin.png")
const DIE_TEX = preload("res://assets/art/die.png")
const CASHOUT_TEX = preload("res://assets/art/cashout_pad.png")
const DIAL_TEX = preload("res://assets/art/dial_base.png")
const NEEDLE_TEX = preload("res://assets/art/dial_needle.png")
const FLOOR_TEX = preload("res://assets/art/floor.png")
const CASHOUT_BAR_TEX = preload("res://assets/art/cashout_bar.png")
const HIT_FULL_TEX = preload("res://assets/art/hit_full.png")
const HIT_EMPTY_TEX = preload("res://assets/art/hit_empty.png")
const BEZEL_0 = preload("res://assets/art/bezel_0.png")
const BEZEL_1 = preload("res://assets/art/bezel_1.png")
const BEZEL_2 = preload("res://assets/art/bezel_2.png")
const BEZEL_3 = preload("res://assets/art/bezel_3.png")
const MUSIC_CALM = preload("res://assets/audio/music/music_calm.ogg")
const MUSIC_MID = preload("res://assets/audio/music/music_mid.ogg")
const MUSIC_LOUD = preload("res://assets/audio/music/music_loud.ogg")
const PLAYER_RUN_TEX = preload("res://assets/art/player_run.png")
const PLAYER_HURT_TEX = preload("res://assets/art/player_hurt.png")
const BG_WIN_TEX = preload("res://assets/art/bg_win.png")
const BG_LOSE_TEX = preload("res://assets/art/bg_lose.png")
const CONFETTI_TEX = preload("res://assets/art/confetti.png")
const SHARDS_TEX = preload("res://assets/art/shards.png")
const LOGO_TEX = preload("res://assets/art/logo.png")
const WALL_TEX = preload("res://assets/art/wall.png")
const PIXEL_FONT = preload("res://assets/fonts/PressStart2P-Regular.ttf")

var game_state := "menu"
var round_number := 0
var knob := 1
var round_knob := 1
var round_time := ROUND_SECONDS
var pocket := 0
var bank := 0
var hits := 0
var cashout_progress := 0.0
var cashout_pad := Rect2(760, 388, 112, 56)
var player := Vector2(180, 290)
var dash_time := 0.0
var dash_cooldown := 0.0
var muted := false
var paused := false
var reduce_shake := false
var shake_amount := 0.0
var hit_flash := 0.0
var hit_stop := 0.0
var floating_texts: Array[Dictionary] = []
var high_scores: Array[int] = []
var status_text := ""
var status_time := 0.0
var coins: Array[Vector2] = []
var dice: Array[Dictionary] = []
var rng := RandomNumberGenerator.new()
var sfx_players: Array[AudioStreamPlayer] = []
var sfx_index := 0
var music_started := false
var music_player := AudioStreamPlayer.new()
var cashout_player := AudioStreamPlayer.new()
var text_lines: Dictionary = {}
var balance_rows: Array[Dictionary] = []
var music_volume := 0.65
var sfx_volume := 0.80
var option_cursor := 0
var dial_dragging := false
var anim_time := 0.0
var particles: Array[Dictionary] = []
var explosion_time := 0.0
var cashout_looping := false
var round_start_safe_time := 0.0

func _ready() -> void:
    rng.randomize()
    text_lines = _load_texts()
    balance_rows = _load_balance()
    _load_settings()
    high_scores = _load_scores()
    for i in 6:
        var p := AudioStreamPlayer.new()
        add_child(p)
        sfx_players.append(p)
    add_child(music_player)
    add_child(cashout_player)
    for m in [MUSIC_CALM, MUSIC_MID, MUSIC_LOUD]:
        m.loop = true
    music_player.stream = MUSIC_CALM
    _apply_volumes()
    # Music starts on the first key press or click (browsers block autoplay).
    queue_redraw()

func _process(delta: float) -> void:
    if status_time > 0.0:
        status_time -= delta
    var effect_delta := delta if hit_stop <= 0.0 else 0.0
    hit_stop = maxf(0.0, hit_stop - delta)
    hit_flash = maxf(0.0, hit_flash - delta * 3.0)
    shake_amount = maxf(0.0, shake_amount - delta * 24.0)
    anim_time += delta
    _update_floating_texts(delta)
    _update_particles(delta)
    explosion_time = maxf(0.0, explosion_time - delta)
    if game_state == "round" and not paused:
        _update_round(effect_delta)
    elif game_state == "result":
        pass
    queue_redraw()

func _apply_volumes() -> void:
    var sfx_db := -80.0 if muted else linear_to_db(sfx_volume)
    for p in sfx_players:
        p.volume_db = sfx_db
    cashout_player.volume_db = sfx_db
    music_player.volume_db = -80.0 if muted else linear_to_db(music_volume)

func _start_music_once() -> void:
    if music_started:
        return
    music_started = true
    music_player.play()

func _unhandled_input(event: InputEvent) -> void:
    if (event is InputEventKey and event.pressed) or (event is InputEventMouseButton and event.pressed):
        _start_music_once()
    if event is InputEventMouseButton and game_state == "bet":
        if event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
            _change_knob(1)
        elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
            _change_knob(-1)
        elif event.button_index == MOUSE_BUTTON_LEFT:
            dial_dragging = event.pressed
            if event.pressed:
                _set_knob_from_mouse(event.position)
        return
    if event is InputEventMouseMotion and game_state == "bet" and dial_dragging:
        _set_knob_from_mouse(event.position)
        return
    if event is InputEventKey and event.pressed and not event.echo:
        if game_state == "options":
            _handle_options_key(event.keycode)
            return
        match event.keycode:
            KEY_ENTER, KEY_KP_ENTER:
                if game_state == "menu":
                    _play_sfx("res://assets/audio/sfx/ui_select.wav")
                    _start_game()
                elif game_state == "bet":
                    _play_sfx("res://assets/audio/sfx/ui_select.wav")
                    _confirm_bet()
                elif game_state == "result":
                    _next_round_or_finish()
            KEY_SPACE:
                if game_state == "menu":
                    _start_game()
                elif game_state == "round":
                    _dash()
            KEY_LEFT, KEY_A:
                if game_state == "bet": _change_knob(-1)
            KEY_RIGHT, KEY_D:
                if game_state == "bet": _change_knob(1)
            KEY_UP, KEY_W:
                if game_state == "bet": _change_knob(1)
            KEY_DOWN, KEY_S:
                if game_state == "bet": _change_knob(-1)
            KEY_O:
                if game_state == "menu": game_state = "options"
            KEY_R:
                if paused or game_state == "victory" or game_state == "defeat" or game_state == "result":
                    _reset_to_menu()
            KEY_M:
                muted = not muted
                _apply_volumes()
                _save_settings()
            KEY_ESCAPE:
                if game_state == "round":
                    paused = not paused
                elif game_state == "options":
                    game_state = "menu"
            KEY_F1:
                reduce_shake = not reduce_shake
                _save_settings()

func _change_knob(amount: int) -> void:
    var old := knob
    knob = clampi(knob + amount, 1, 11)
    if knob != old:
        _play_sfx("res://assets/audio/sfx/dial_tick.wav")

func _set_knob_from_mouse(pos: Vector2) -> void:
    var center := Vector2(480, 285)
    var angle := clampf(atan2(pos.y - center.y, pos.x - center.x), -PI * 0.75, PI * 0.75)
    _change_knob(roundi((angle + PI * 0.75) / (PI * 1.5) * 10.0 + 1.0) - knob)

func _handle_options_key(keycode: Key) -> void:
    if keycode == KEY_ESCAPE or keycode == KEY_O:
        game_state = "menu"
    elif keycode == KEY_UP or keycode == KEY_W:
        option_cursor = wrapi(option_cursor - 1, 0, 3)
    elif keycode == KEY_DOWN or keycode == KEY_S:
        option_cursor = wrapi(option_cursor + 1, 0, 3)
    elif keycode == KEY_LEFT or keycode == KEY_A:
        _adjust_option(-0.05)
    elif keycode == KEY_RIGHT or keycode == KEY_D:
        _adjust_option(0.05)
    elif keycode == KEY_M:
        muted = not muted
        _apply_volumes()
    _save_settings()

func _adjust_option(amount: float) -> void:
    if option_cursor == 0:
        music_volume = clampf(music_volume + amount, 0.0, 1.0)
        _apply_volumes()
    elif option_cursor == 1:
        sfx_volume = clampf(sfx_volume + amount, 0.0, 1.0)
        _apply_volumes()
    else:
        muted = not muted
        _apply_volumes()

func _load_texts() -> Dictionary:
    var result := {}
    var current := ""
    if not FileAccess.file_exists("res://assets/text.txt"):
        return result
    for line in FileAccess.get_file_as_string("res://assets/text.txt").split("\n"):
        var text := line.strip_edges()
        if text.is_empty(): continue
        if text == text.to_upper() and not text.begins_with("#"):
            current = text
            result[current] = []
        elif not current.is_empty() and not text.begins_with("#"):
            result[current].append(text)
    return result

func _house_line(group: String, fallback: String) -> String:
    var lines: Array = text_lines.get(group, [])
    return str(lines[rng.randi_range(0, lines.size() - 1)]) if not lines.is_empty() else fallback

func _load_balance() -> Array[Dictionary]:
    var rows: Array[Dictionary] = []
    if not FileAccess.file_exists("res://source/balance.csv"): return rows
    var lines := FileAccess.get_file_as_string("res://source/balance.csv").split("\n")
    for i in range(1, lines.size()):
        var parts := lines[i].strip_edges().split(",")
        if parts.size() >= 10 and not parts[0].is_empty():
            rows.append({
                "round": int(parts[0]),
                "knob": int(parts[1]),
                "coin_value": parts[2],
                "dice_count": int(parts[3]),
                "dice_speed_percent": int(parts[4]),
                "shake": parts[5],
                "music_speed": float(parts[6]),
                "cabinet_stage": parts[7],
                "debt": int(parts[8]),
                "playtest_notes": parts[9]
            })
    return rows

func _balance_for_knob(value: int) -> Dictionary:
    for row in balance_rows:
        if int(row.get("knob", 0)) == value:
            return row
    return {}

func _load_settings() -> void:
    if not FileAccess.file_exists("user://settings.json"): return
    var data = JSON.parse_string(FileAccess.get_file_as_string("user://settings.json"))
    if data is Dictionary:
        music_volume = float(data.get("music_volume", music_volume))
        sfx_volume = float(data.get("sfx_volume", sfx_volume))
        muted = bool(data.get("muted", muted))
        reduce_shake = bool(data.get("reduce_shake", reduce_shake))

func _save_settings() -> void:
    var file := FileAccess.open("user://settings.json", FileAccess.WRITE)
    if file: file.store_string(JSON.stringify({"music_volume": music_volume, "sfx_volume": sfx_volume, "muted": muted, "reduce_shake": reduce_shake}))

func _start_game() -> void:
    round_number = 1
    bank = 0
    pocket = 0
    knob = 1
    game_state = "bet"
    status_text = _house_line("HOUSE_ROUND_LOW", "Choose your dial and confirm.")
    status_time = 3.0

func _reset_to_menu() -> void:
    paused = false
    game_state = "menu"
    round_number = 0
    bank = 0
    pocket = 0
    status_text = ""
    status_time = 0.0

func _confirm_bet() -> void:
    round_knob = 11 if round_number == MAX_ROUNDS else knob
    round_time = ROUND_SECONDS
    pocket = 0
    hits = 0
    cashout_progress = 0.0
    player = Vector2(180, 290)
    round_start_safe_time = ROUND_START_SAFE_SECONDS
    dash_time = 0.0
    dash_cooldown = 0.0
    coins.clear()
    dice.clear()
    var tuning := _balance_for_knob(round_knob)
    var dice_count := int(tuning.get("dice_count", 1 + round_knob / 2))
    var dice_speed := 90.0 + round_knob * 8.0
    dice_speed *= float(tuning.get("dice_speed_percent", 100)) / 100.0
    for i in range(4 + round_knob / 3):
        coins.append(_random_arena_position())
    for i in range(dice_count):
        var angle := rng.randf_range(0.0, TAU)
        dice.append({"position": _random_die_start_position(), "velocity": Vector2.from_angle(angle) * dice_speed, "radius": 15.0})
    game_state = "round"
    music_player.stream = MUSIC_CALM if round_knob <= 3 else (MUSIC_MID if round_knob <= 7 else MUSIC_LOUD)
    music_player.pitch_scale = float(tuning.get("music_speed", 1.0 + float(round_knob - 1) * 0.03))
    music_player.play()
    _play_sfx("res://assets/audio/sfx/round_start.wav")
    status_text = _house_line("HOUSE_ROUND_LOW" if round_knob <= 3 else ("HOUSE_ROUND_MID" if round_knob <= 7 else "HOUSE_ROUND_HIGH"), "Collect coins and cash out.")
    status_time = 3.0

func _update_round(delta: float) -> void:
    round_time = maxf(0.0, round_time - delta)
    round_start_safe_time = maxf(0.0, round_start_safe_time - delta)
    dash_cooldown = maxf(0.0, dash_cooldown - delta)
    dash_time = maxf(0.0, dash_time - delta)
    _move_player(delta)
    _move_dice(delta)
    _collect_coins()
    _check_dice_hits()
    _update_cashout(delta)
    if round_time <= 0.0:
        _finish_round(false)

func _move_player(delta: float) -> void:
    var direction := Vector2.ZERO
    if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A):
        direction.x -= 1.0
    if Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D):
        direction.x += 1.0
    if Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_W):
        direction.y -= 1.0
    if Input.is_key_pressed(KEY_DOWN) or Input.is_key_pressed(KEY_S):
        direction.y += 1.0
    if direction.length_squared() > 0.0:
        direction = direction.normalized()
        var speed := 180.0 if dash_time <= 0.0 else 460.0
        player += direction * speed * delta
    player.x = clampf(player.x, ARENA.position.x + PLAYER_RADIUS, ARENA.end.x - PLAYER_RADIUS)
    player.y = clampf(player.y, ARENA.position.y + PLAYER_RADIUS, ARENA.end.y - PLAYER_RADIUS)

func _dash() -> void:
    if game_state != "round" or dash_cooldown > 0.0:
        return
    dash_time = 0.16
    dash_cooldown = 1.2
    _play_sfx("res://assets/audio/sfx/dash.wav")
    status_text = "DASH!"
    status_time = 0.35

func _move_dice(delta: float) -> void:
    for die in dice:
        var p: Vector2 = die["position"]
        var v: Vector2 = die["velocity"]
        p += v * delta
        if p.x < ARENA.position.x + 15.0 or p.x > ARENA.end.x - 15.0:
            v.x *= -1.0
            p.x = clampf(p.x, ARENA.position.x + 15.0, ARENA.end.x - 15.0)
        if p.y < ARENA.position.y + 15.0 or p.y > ARENA.end.y - 15.0:
            v.y *= -1.0
            p.y = clampf(p.y, ARENA.position.y + 15.0, ARENA.end.y - 15.0)
        die["position"] = p
        die["velocity"] = v

func _collect_coins() -> void:
    for i in range(coins.size() - 1, -1, -1):
        if player.distance_to(coins[i]) < PLAYER_RADIUS + 18.0:
            coins.remove_at(i)
            pocket += COIN_VALUE * round_knob
            _add_floating_text(player, "+%d" % (COIN_VALUE * round_knob), Color("fbbf24"))
            _play_sfx("res://assets/audio/sfx/coin.wav")
            status_text = "+%d" % (COIN_VALUE * round_knob)
            status_time = 0.5

func _check_dice_hits() -> void:
    if round_start_safe_time > 0.0:
        return
    if dash_time > 0.0:
        return
    for die in dice:
        if player.distance_to(die["position"]) < PLAYER_RADIUS + float(die["radius"]):
            hits += 1
            pocket = 0
            player = Vector2(180, 290)
            hit_flash = 1.0
            hit_stop = 0.10
            shake_amount = 12.0 if not reduce_shake else 3.0
            _play_sfx("res://assets/audio/sfx/hit.wav")
            _spawn_particles(SHARDS_TEX, 8, player)
            _add_floating_text(player, "- POCKET", Color("fb7185"))
            status_text = _house_line("HOUSE_HIT", "Hit! Pocket lost.")
            status_time = 1.0
            if hits >= 3:
                _finish_round(true)
            return

func _update_cashout(delta: float) -> void:
    var inside := cashout_pad.grow(8.0).has_point(player)
    var holding := Input.is_key_pressed(KEY_E)
    if inside and holding and pocket > 0:
        if not cashout_looping:
            cashout_player.stream = load("res://assets/audio/sfx/cashout_loop.wav")
            cashout_player.play()
            cashout_looping = true
        cashout_progress = minf(CASHOUT_TIME, cashout_progress + delta)
        if cashout_progress >= CASHOUT_TIME:
            bank += pocket
            _add_floating_text(cashout_pad.position + Vector2(20, 0), "+%d BANKED" % pocket, Color("86efac"))
            shake_amount = 5.0 if not reduce_shake else 1.0
            _play_sfx("res://assets/audio/sfx/cashout_ok.wav")
            cashout_looping = false
            cashout_player.stop()
            status_text = _house_line("HOUSE_CASHOUT", "Safe in the bank.")
            status_time = 1.2
            pocket = 0
            cashout_progress = 0.0
    else:
        if cashout_looping:
            cashout_looping = false
            cashout_player.stop()
        cashout_progress = maxf(0.0, cashout_progress - delta * 2.0)

func _finish_round(bust: bool) -> void:
    if game_state != "round":
        return
    if cashout_looping:
        cashout_looping = false
        cashout_player.stop()
    pocket = 0
    game_state = "result"
    if bust:
        _play_sfx("res://assets/audio/sfx/bust.wav")
        status_text = "BUST! Round %d lost" % round_number
    else:
        status_text = "Time! Round %d complete" % round_number
    status_time = 3.0

func _next_round_or_finish() -> void:
    if round_number >= MAX_ROUNDS:
        game_state = "victory" if bank >= _required_bank() else "defeat"
        explosion_time = 1.5
        _spawn_particles(CONFETTI_TEX if game_state == "victory" else SHARDS_TEX, 28, Vector2(480, 270))
        _play_sfx("res://assets/audio/sfx/win_jingle.wav" if game_state == "victory" else "res://assets/audio/sfx/explosion.wav")
        _save_score(bank)
        status_text = ""
        return
    round_number += 1
    game_state = "bet"
    knob = 11 if round_number == MAX_ROUNDS else clampi(knob, 1, 11)
    status_text = "Round %d: choose your dial" % round_number
    status_time = 3.0

func _required_bank() -> int:
    for row in balance_rows:
        if int(row.get("round", 0)) == MAX_ROUNDS:
            return int(row.get("debt", 250))
    return 250

func _play_sfx(path: String) -> void:
    var stream = load(path)
    if stream:
        var p := sfx_players[sfx_index]
        sfx_index = (sfx_index + 1) % sfx_players.size()
        p.stream = stream
        p.play()

func _add_floating_text(position: Vector2, text: String, color: Color) -> void:
    floating_texts.append({"position": position, "text": text, "color": color, "time": 1.0})

func _update_floating_texts(delta: float) -> void:
    for i in range(floating_texts.size() - 1, -1, -1):
        var item: Dictionary = floating_texts[i]
        item["time"] = float(item["time"]) - delta
        item["position"] = item["position"] + Vector2(0, -24.0 * delta)
        floating_texts[i] = item
        if float(item["time"]) <= 0.0:
            floating_texts.remove_at(i)

func _save_score(score: int) -> void:
    high_scores.append(score)
    high_scores.sort()
    high_scores.reverse()
    if high_scores.size() > 5:
        high_scores.resize(5)
    var file := FileAccess.open("user://scores.json", FileAccess.WRITE)
    if file:
        file.store_string(JSON.stringify(high_scores))

func _load_scores() -> Array[int]:
    if not FileAccess.file_exists("user://scores.json"):
        return []
    var file := FileAccess.open("user://scores.json", FileAccess.READ)
    if not file:
        return []
    var parsed = JSON.parse_string(file.get_as_text())
    var result: Array[int] = []
    if parsed is Array:
        for value in parsed:
            result.append(int(value))
    return result

func _random_arena_position() -> Vector2:
    return Vector2(rng.randf_range(ARENA.position.x + 30.0, ARENA.end.x - 30.0), rng.randf_range(ARENA.position.y + 30.0, ARENA.end.y - 30.0))

func _random_die_start_position() -> Vector2:
    var candidate := _random_arena_position()
    for attempt in range(40):
        candidate = _random_arena_position()
        if candidate.distance_to(player) >= MIN_DIE_START_DISTANCE:
            return candidate
    return Vector2(ARENA.end.x - 48.0, ARENA.position.y + 48.0)

func _spawn_particles(texture: Texture2D, count: int, center: Vector2) -> void:
    for i in range(count):
        particles.append({"position": center, "velocity": Vector2.from_angle(rng.randf_range(0.0, TAU)) * rng.randf_range(40.0, 160.0), "life": rng.randf_range(0.5, 1.2), "texture": texture})

func _update_particles(delta: float) -> void:
    for i in range(particles.size() - 1, -1, -1):
        var item: Dictionary = particles[i]
        item["position"] = item["position"] + item["velocity"] * delta
        item["velocity"] = item["velocity"] * 0.96
        item["life"] = float(item["life"]) - delta
        particles[i] = item
        if float(item["life"]) <= 0.0: particles.remove_at(i)

func _draw() -> void:
    draw_rect(Rect2(0, 0, 960, 540), Color("111322"))
    var visual_shake := Vector2.ZERO
    if shake_amount > 0.0:
        visual_shake = Vector2(rng.randf_range(-shake_amount, shake_amount), rng.randf_range(-shake_amount, shake_amount))
    draw_set_transform(visual_shake)
    if game_state == "menu":
        _draw_menu()
    elif game_state == "bet":
        _draw_bet()
    elif game_state == "round":
        _draw_round()
    elif game_state == "result":
        _draw_round()
        _draw_center_panel(status_text, "Press ENTER to continue")
    elif game_state == "defeat":
        draw_texture_rect(BG_LOSE_TEX, Rect2(0, 0, 960, 540), false)
        _draw_center_panel("BUST", "Debt: %d   Bank: %d   Press R" % [_required_bank(), bank])
    elif game_state == "victory":
        draw_texture_rect(BG_WIN_TEX, Rect2(0, 0, 960, 540), false)
        _draw_center_panel("ELEVEN!", "Bank: %d   Press R" % bank)
    elif game_state == "options":
        _draw_options()
    for particle in particles:
        draw_texture_rect(particle["texture"], Rect2(particle["position"] - Vector2(4,4), Vector2(8,8)), false)
    for item in floating_texts:
        _draw_text(item["position"], item["text"], 16, item["color"])
    draw_set_transform(Vector2.ZERO)
    if hit_flash > 0.0:
        draw_rect(Rect2(0, 0, 960, 540), Color(1.0, 0.2, 0.25, hit_flash * 0.18), true)

func _draw_menu() -> void:
    draw_texture_rect(LOGO_TEX, Rect2(280, 125, 400, 80), false)
    draw_texture_rect(PLAYER_IDLE_TEX, Rect2(218, 145, 32, 32), false)
    _draw_centered_text(Rect2(160, 215, 640, 34), "Your difficulty is your bet", 18, Color("e5e7eb"))
    _draw_centered_text(Rect2(160, 290, 640, 36), "ENTER / SPACE  START", 20, Color("7dd3fc"))
    _draw_centered_text(Rect2(160, 350, 640, 28), "WASD / ARROWS to move", 13, Color("94a3b8"))
    _draw_centered_text(Rect2(160, 382, 640, 28), "O: OPTIONS   F1: SHAKE   M: MUTE", 13, Color("94a3b8"))
    var tutorial: Array = text_lines.get("TUTORIAL", [])
    for i in range(mini(tutorial.size(), 3)):
        _draw_centered_text(Rect2(120, 425 + i * 18, 720, 20), str(tutorial[i]), 10, Color("cbd5e1"))
    if high_scores.size() > 0:
        var score_text := ""
        for score in high_scores:
            score_text += str(score) + "  "
        _draw_text(Vector2(48, 500), "TOP BANKS: " + score_text, 11, Color("86efac"), 860.0)

func _draw_bet() -> void:
    _draw_text(Vector2(48, 42), "ROUND %d / %d" % [round_number, MAX_ROUNDS], 14, Color("e5e7eb"), 250.0)
    _draw_text(Vector2(48, 75), "DIAL: %02d" % knob, 20, Color("ffd166"), 250.0)
    var center := Vector2(480, 285)
    draw_texture_rect(DIAL_TEX, Rect2(center - Vector2(108,108), Vector2(216,216)), false)
    var angle := lerpf(-PI * 0.75, PI * 0.75, float(knob - 1) / 10.0)
    draw_set_transform(center, angle, Vector2.ONE)
    draw_texture_rect(NEEDLE_TEX, Rect2(-16, -4, 32, 8), false)
    draw_set_transform(Vector2.ZERO)
    draw_circle(center, 18, Color("ffd166"))
    _draw_centered_text(Rect2(160, 455, 640, 28), "A/D or ARROWS   ENTER to confirm", 13, Color("7dd3fc"))
    if round_number == MAX_ROUNDS:
        _draw_centered_text(Rect2(160, 120, 640, 28), "ROUND 11: DIAL LOCKED TO 11", 12, Color("fb7185"))

func _draw_round() -> void:
    var bezel = BEZEL_0 if round_knob <= 5 else (BEZEL_1 if round_knob <= 7 else (BEZEL_2 if round_knob <= 9 else BEZEL_3))
    draw_texture_rect(bezel, Rect2(0, 0, 960, 540), false)
    _draw_text(Vector2(32, 30), "ROUND %d/%d" % [round_number, MAX_ROUNDS], 12, Color("e5e7eb"), 150.0)
    _draw_text(Vector2(190, 30), "DIAL %d" % round_knob, 12, Color("ffd166"), 120.0)
    _draw_text(Vector2(330, 30), "TIME %02d" % ceili(round_time), 12, Color("7dd3fc"), 130.0)
    _draw_text(Vector2(480, 30), "POCKET %d" % pocket, 12, Color("fbbf24"), 150.0)
    _draw_text(Vector2(650, 30), "BANK %d" % bank, 12, Color("86efac"), 150.0)
    for i in range(3):
        draw_texture_rect(HIT_FULL_TEX if i < hits else HIT_EMPTY_TEX, Rect2(700 + i * 12, 52, 8, 8), false)
    draw_rect(ARENA, Color("1f2937"), true)
    for tx in range(int(ARENA.position.x), int(ARENA.end.x), 16):
        draw_texture_rect(WALL_TEX, Rect2(tx, ARENA.position.y - 16, 16, 16), false)
        draw_texture_rect(WALL_TEX, Rect2(tx, ARENA.end.y, 16, 16), false)
    for ty in range(int(ARENA.position.y), int(ARENA.end.y), 16):
        draw_texture_rect(WALL_TEX, Rect2(ARENA.position.x - 16, ty, 16, 16), false)
        draw_texture_rect(WALL_TEX, Rect2(ARENA.end.x, ty, 16, 16), false)
    for tx in range(int(ARENA.position.x), int(ARENA.end.x), 16):
        for ty in range(int(ARENA.position.y), int(ARENA.end.y), 16):
            draw_texture_rect(FLOOR_TEX, Rect2(tx, ty, 16, 16), false)
    draw_rect(ARENA, Color("64748b"), false, 4.0)
    draw_texture_rect(CASHOUT_TEX, cashout_pad, false)
    _draw_text(cashout_pad.position + Vector2(8, 24), "CASH-OUT", 10, Color("bbf7d0"), 100.0)
    if cashout_progress > 0.0:
        draw_texture_rect(CASHOUT_BAR_TEX, Rect2(cashout_pad.position + Vector2(8, 34), Vector2(96 * cashout_progress / CASHOUT_TIME, 6)), false)
    for coin in coins:
        draw_texture_rect_region(COIN_TEX, Rect2(coin - Vector2(16,16), Vector2(32,32)), Rect2(0,0,8,8))
    for die in dice:
        var pos: Vector2 = die["position"]
        draw_texture_rect(DIE_TEX, Rect2(pos - Vector2(12,12), Vector2(24,24)), false)
    var moving := Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_DOWN) or Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_S)
    if hit_flash > 0.0:
        draw_texture_rect(PLAYER_HURT_TEX, Rect2(player - Vector2(16,16), Vector2(32,32)), false)
    elif moving:
        var frame := int(anim_time * 8.0) % 4
        draw_texture_rect_region(PLAYER_RUN_TEX, Rect2(player - Vector2(16,16), Vector2(32,32)), Rect2(frame * 16, 0, 16, 16))
    else:
        draw_texture_rect(PLAYER_IDLE_TEX, Rect2(player - Vector2(16,16), Vector2(32,32)), false)
    _draw_centered_text(Rect2(24, 495, 912, 32), "WASD/ARROWS MOVE   SPACE DASH   HOLD E CASH-OUT   ESC PAUSE   R RESTART PAUSE/RESULT   M MUTE", 9, Color("94a3b8"))
    if status_time > 0.0:
        _draw_wrapped_text(Rect2(240, 72, 480, 32), status_text, 12, Color("fef08a"), HORIZONTAL_ALIGNMENT_CENTER)
    if round_start_safe_time > 0.0:
        _draw_centered_text(Rect2(350, 102, 260, 24), "SAFE START %.1f" % round_start_safe_time, 10, Color("86efac"))
    if paused:
        draw_rect(Rect2(250, 185, 460, 150), Color(0.06, 0.08, 0.14, 0.94), true)
        draw_rect(Rect2(250, 185, 460, 150), Color("fbbf24"), false, 3.0)
        _draw_centered_text(Rect2(270, 220, 420, 44), "PAUSED", 24, Color("ffd166"))
        _draw_centered_text(Rect2(270, 278, 420, 28), "Press ESC to resume", 12, Color("e2e8f0"))

func _draw_options() -> void:
    _draw_centered_text(Rect2(200, 80, 560, 42), "OPTIONS", 24, Color("ffd166"))
    var rows := ["MUSIC VOLUME", "SFX VOLUME", "MUTE"]
    var vals := ["%d%%" % roundi(music_volume * 100.0), "%d%%" % roundi(sfx_volume * 100.0), "ON" if muted else "OFF"]
    for i in range(rows.size()):
        var color := Color("ffd166") if i == option_cursor else Color("e5e7eb")
        _draw_text(Vector2(250, 190 + i * 58), ("> " if i == option_cursor else "  ") + rows[i] + "  " + vals[i], 13, color, 460.0)
    _draw_centered_text(Rect2(200, 400, 560, 28), "ARROWS adjust   ESC back   O menu", 11, Color("7dd3fc"))

func _draw_center_panel(title: String, subtitle: String) -> void:
    draw_rect(Rect2(160, 135, 640, 270), Color("1e293b"), true)
    draw_rect(Rect2(160, 135, 640, 270), Color("fbbf24"), false, 4.0)
    _draw_wrapped_text(Rect2(190, 190, 580, 72), title, 24, Color("ffd166"), HORIZONTAL_ALIGNMENT_CENTER)
    _draw_wrapped_text(Rect2(205, 292, 550, 58), subtitle, 12, Color("e2e8f0"), HORIZONTAL_ALIGNMENT_CENTER)

func _draw_text(position: Vector2, text: String, size: int, color: Color, max_width: float = 900.0) -> void:
    var draw_size := size
    while draw_size > 8 and PIXEL_FONT.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, draw_size).x > max_width:
        draw_size -= 1
    draw_string(PIXEL_FONT, position, text, HORIZONTAL_ALIGNMENT_LEFT, -1, draw_size, color)

func _draw_centered_text(rect: Rect2, text: String, size: int, color: Color) -> void:
    _draw_wrapped_text(rect, text, size, color, HORIZONTAL_ALIGNMENT_CENTER)

func _draw_wrapped_text(rect: Rect2, text: String, size: int, color: Color, alignment: HorizontalAlignment) -> void:
    var words := text.split(" ")
    var lines: Array[String] = []
    var current := ""
    for word in words:
        var candidate := word if current.is_empty() else current + " " + word
        if not current.is_empty() and PIXEL_FONT.get_string_size(candidate, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > rect.size.x:
            lines.append(current)
            current = word
        else:
            current = candidate
    if not current.is_empty():
        lines.append(current)
    var line_height := size + 5
    var y := rect.position.y + size
    for line in lines:
        draw_string(PIXEL_FONT, Vector2(rect.position.x, y), line, alignment, rect.size.x, size, color)
        y += line_height
        if y > rect.end.y + line_height:
            break
