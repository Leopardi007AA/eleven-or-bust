extends Node2D

const ARENA := Rect2(48, 112, 864, 360)
const PLAYER_RADIUS := 14.0
const ROUND_SECONDS := 25.0
const CASHOUT_TIME := 1.5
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
const MUSIC_CALM = preload("res://assets/audio/music/music_calm.wav")
const MUSIC_MID = preload("res://assets/audio/music/music_mid.wav")
const MUSIC_LOUD = preload("res://assets/audio/music/music_loud.wav")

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
var sfx_player := AudioStreamPlayer.new()
var music_player := AudioStreamPlayer.new()

func _ready() -> void:
    rng.randomize()
    high_scores = _load_scores()
    add_child(sfx_player)
    add_child(music_player)
    music_player.stream = MUSIC_CALM
    music_player.volume_db = -10.0
    music_player.play()
    queue_redraw()

func _process(delta: float) -> void:
    if status_time > 0.0:
        status_time -= delta
    var effect_delta := delta if hit_stop <= 0.0 else 0.0
    hit_stop = maxf(0.0, hit_stop - delta)
    hit_flash = maxf(0.0, hit_flash - delta * 3.0)
    shake_amount = maxf(0.0, shake_amount - delta * 24.0)
    _update_floating_texts(delta)
    if game_state == "round" and not paused:
        _update_round(effect_delta)
    elif game_state == "result":
        pass
    queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo:
        match event.keycode:
            KEY_ENTER, KEY_KP_ENTER:
                if game_state == "menu":
                    _start_game()
                elif game_state == "bet":
                    _confirm_bet()
                elif game_state == "result":
                    _next_round_or_finish()
            KEY_SPACE:
                if game_state == "menu":
                    _start_game()
                elif game_state == "round":
                    _dash()
            KEY_LEFT, KEY_A:
                if game_state == "bet":
                    knob = clampi(knob - 1, 1, 11)
            KEY_RIGHT, KEY_D:
                if game_state == "bet":
                    knob = clampi(knob + 1, 1, 11)
            KEY_UP, KEY_W:
                if game_state == "bet":
                    knob = clampi(knob + 1, 1, 11)
            KEY_DOWN, KEY_S:
                if game_state == "bet":
                    knob = clampi(knob - 1, 1, 11)
            KEY_R:
                _reset_to_menu()
            KEY_M:
                muted = not muted
                sfx_player.volume_db = -80.0 if muted else 0.0
                music_player.volume_db = -80.0 if muted else -10.0
            KEY_ESCAPE:
                if game_state == "round":
                    paused = not paused
            KEY_F1:
                reduce_shake = not reduce_shake

func _start_game() -> void:
    round_number = 1
    bank = 0
    pocket = 0
    knob = 1
    game_state = "bet"
    status_text = "Scegli la manopola e conferma"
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
    dash_time = 0.0
    dash_cooldown = 0.0
    coins.clear()
    dice.clear()
    for i in range(4 + round_knob / 3):
        coins.append(_random_arena_position())
    for i in range(1 + round_knob / 2):
        var angle := rng.randf_range(0.0, TAU)
        var speed := 90.0 + round_knob * 8.0
        dice.append({"position": _random_arena_position(), "velocity": Vector2.from_angle(angle) * speed, "radius": 15.0})
    game_state = "round"
    music_player.stream = MUSIC_CALM if round_knob <= 3 else (MUSIC_MID if round_knob <= 7 else MUSIC_LOUD)
    music_player.play()
    _play_sfx("res://assets/audio/sfx/round_start.wav")
    status_text = "Raccogli monete, incassa sulla pedana CASH-OUT"
    status_time = 3.0

func _update_round(delta: float) -> void:
    round_time = maxf(0.0, round_time - delta)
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
    status_text = "SCATTO!"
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
        if player.distance_to(coins[i]) < PLAYER_RADIUS + 10.0:
            coins.remove_at(i)
            pocket += COIN_VALUE * round_knob
            _add_floating_text(player, "+%d" % (COIN_VALUE * round_knob), Color("fbbf24"))
            _play_sfx("res://assets/audio/sfx/coin.wav")
            status_text = "+%d nella tasca" % (COIN_VALUE * round_knob)
            status_time = 0.5

func _check_dice_hits() -> void:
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
            _add_floating_text(player, "- TASCA", Color("fb7185"))
            status_text = "COLPITO! Tasca persa (%d/3)" % hits
            status_time = 1.0
            if hits >= 3:
                _finish_round(true)
            return

func _update_cashout(delta: float) -> void:
    var inside := cashout_pad.grow(8.0).has_point(player)
    var holding := Input.is_key_pressed(KEY_E)
    if inside and holding and player.length() > 0.0 and pocket > 0:
        cashout_progress = minf(CASHOUT_TIME, cashout_progress + delta)
        if cashout_progress >= CASHOUT_TIME:
            bank += pocket
            _add_floating_text(cashout_pad.position + Vector2(20, 0), "+%d BANCA" % pocket, Color("86efac"))
            shake_amount = 5.0 if not reduce_shake else 1.0
            _play_sfx("res://assets/audio/sfx/cashout_ok.wav")
            status_text = "INCASSATO! Banca: %d" % bank
            status_time = 1.2
            pocket = 0
            cashout_progress = 0.0
    else:
        cashout_progress = maxf(0.0, cashout_progress - delta * 2.0)

func _finish_round(bust: bool) -> void:
    if game_state != "round":
        return
    pocket = 0
    game_state = "result"
    if bust:
        _play_sfx("res://assets/audio/sfx/bust.wav")
        status_text = "BUST! Round %d perso" % round_number
    else:
        status_text = "Tempo! Round %d concluso" % round_number
    status_time = 3.0

func _next_round_or_finish() -> void:
    if round_number >= MAX_ROUNDS:
        game_state = "victory" if bank >= _required_bank() else "defeat"
        _play_sfx("res://assets/audio/sfx/win_jingle.wav" if game_state == "victory" else "res://assets/audio/sfx/explosion.wav")
        _save_score(bank)
        status_text = ""
        return
    round_number += 1
    game_state = "bet"
    knob = 11 if round_number == MAX_ROUNDS else clampi(knob, 1, 11)
    status_text = "Round %d: scegli la puntata" % round_number
    status_time = 3.0

func _required_bank() -> int:
    return 250

func _play_sfx(path: String) -> void:
    var stream = load(path)
    if stream:
        sfx_player.stream = stream
        sfx_player.play()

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
        _draw_center_panel(status_text, "Premi ENTER per continuare")
    elif game_state == "victory":
        _draw_center_panel("ELEVEN!", "Banca finale: %d   Premi R per ricominciare" % bank)
    elif game_state == "defeat":
        _draw_center_panel("BUST", "Servivano %d in banca, hai %d   Premi R per ricominciare" % [_required_bank(), bank])
    for item in floating_texts:
        _draw_text(item["position"], item["text"], 16, item["color"])
    draw_set_transform(Vector2.ZERO)
    if hit_flash > 0.0:
        draw_rect(Rect2(0, 0, 960, 540), Color(1.0, 0.2, 0.25, hit_flash * 0.18), true)

func _draw_menu() -> void:
    draw_texture_rect(PLAYER_IDLE_TEX, Rect2(218, 145, 32, 32), false)
    _draw_text(Vector2(250, 170), "ELEVEN OR BUST", 42, Color("ffd166"))
    _draw_text(Vector2(280, 225), "La tua difficoltà è la tua scommessa", 20, Color("e5e7eb"))
    _draw_text(Vector2(300, 310), "ENTER / SPAZIO  Inizia", 24, Color("7dd3fc"))
    _draw_text(Vector2(290, 365), "WASD / FRECCE per muovere", 16, Color("94a3b8"))
    _draw_text(Vector2(290, 405), "F1: riduci tremolio   M: muto", 16, Color("94a3b8"))
    if high_scores.size() > 0:
        var score_text := ""
        for score in high_scores:
            score_text += str(score) + "  "
        _draw_text(Vector2(48, 470), "MIGLIORI BANCHE: " + score_text, 16, Color("86efac"))

func _draw_bet() -> void:
    _draw_text(Vector2(48, 48), "ROUND %d / %d" % [round_number, MAX_ROUNDS], 22, Color("e5e7eb"))
    _draw_text(Vector2(48, 88), "Scegli la manopola: %02d" % knob, 30, Color("ffd166"))
    var center := Vector2(480, 285)
    draw_texture_rect(DIAL_TEX, Rect2(center - Vector2(108,108), Vector2(216,216)), false)
    var angle := lerpf(-PI * 0.75, PI * 0.75, float(knob - 1) / 10.0)
    draw_set_transform(center, angle, Vector2.ONE)
    draw_texture_rect(NEEDLE_TEX, Rect2(-16, -4, 32, 8), false)
    draw_set_transform(Vector2.ZERO)
    draw_circle(center, 18, Color("ffd166"))
    _draw_text(center + Vector2(-18, 8), str(knob), 28, Color("111322"))
    _draw_text(Vector2(310, 455), "A/D o frecce   ENTER conferma", 20, Color("7dd3fc"))
    if round_number == MAX_ROUNDS:
        _draw_text(Vector2(360, 130), "ROUND 11: manopola bloccata su 11", 18, Color("fb7185"))

func _draw_round() -> void:
    var bezel = BEZEL_0 if round_knob <= 5 else (BEZEL_1 if round_knob <= 7 else (BEZEL_2 if round_knob <= 9 else BEZEL_3))
    draw_texture_rect(bezel, Rect2(0, 0, 960, 540), false)
    _draw_text(Vector2(32, 34), "ROUND %d/%d" % [round_number, MAX_ROUNDS], 22, Color("e5e7eb"))
    _draw_text(Vector2(190, 34), "MANOPOLA %d" % round_knob, 22, Color("ffd166"))
    _draw_text(Vector2(380, 34), "TEMPO %02d" % ceili(round_time), 22, Color("7dd3fc"))
    _draw_text(Vector2(580, 34), "TASCA %d" % pocket, 22, Color("fbbf24"))
    _draw_text(Vector2(760, 34), "BANCA %d" % bank, 22, Color("86efac"))
    for i in range(3):
        draw_texture_rect(HIT_FULL_TEX if i < hits else HIT_EMPTY_TEX, Rect2(700 + i * 12, 52, 8, 8), false)
    draw_rect(ARENA, Color("1f2937"), true)
    for tx in range(int(ARENA.position.x), int(ARENA.end.x), 16):
        for ty in range(int(ARENA.position.y), int(ARENA.end.y), 16):
            draw_texture_rect(FLOOR_TEX, Rect2(tx, ty, 16, 16), false)
    draw_rect(ARENA, Color("64748b"), false, 4.0)
    draw_texture_rect(CASHOUT_TEX, cashout_pad, false)
    _draw_text(cashout_pad.position + Vector2(8, 24), "CASH-OUT", 16, Color("bbf7d0"))
    if cashout_progress > 0.0:
        draw_texture_rect(CASHOUT_BAR_TEX, Rect2(cashout_pad.position + Vector2(8, 34), Vector2(96 * cashout_progress / CASHOUT_TIME, 6)), false)
    for coin in coins:
        draw_texture_rect_region(COIN_TEX, Rect2(coin - Vector2(4,4), Vector2(8,8)), Rect2(0,0,8,8))
    for die in dice:
        var pos: Vector2 = die["position"]
        draw_texture_rect(DIE_TEX, Rect2(pos - Vector2(12,12), Vector2(24,24)), false)
    draw_texture_rect(PLAYER_IDLE_TEX, Rect2(player - Vector2(16,16), Vector2(32,32)), false)
    _draw_text(Vector2(52, 510), "WASD/Frecce muovi   SPAZIO scatto   tieni E per incassare   ESC pausa   R ricomincia   M muto", 15, Color("94a3b8"))
    if status_time > 0.0:
        _draw_text(Vector2(250, 88), status_text, 18, Color("fef08a"))
    if paused:
        draw_rect(Rect2(250, 185, 460, 150), Color(0.06, 0.08, 0.14, 0.94), true)
        draw_rect(Rect2(250, 185, 460, 150), Color("fbbf24"), false, 3.0)
        _draw_text(Vector2(405, 250), "PAUSA", 36, Color("ffd166"))
        _draw_text(Vector2(300, 295), "Premi ESC per riprendere", 18, Color("e2e8f0"))

func _draw_center_panel(title: String, subtitle: String) -> void:
    draw_rect(Rect2(160, 135, 640, 270), Color("1e293b"), true)
    draw_rect(Rect2(160, 135, 640, 270), Color("fbbf24"), false, 4.0)
    _draw_text(Vector2(310, 245), title, 42, Color("ffd166"))
    _draw_text(Vector2(235, 305), subtitle, 18, Color("e2e8f0"))

func _draw_text(position: Vector2, text: String, size: int, color: Color) -> void:
    draw_string(ThemeDB.fallback_font, position, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)
