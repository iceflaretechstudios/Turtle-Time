extends Node2D

# TURTLE TIME — UNLOCKABLE IDLE STATIONS, TAP SPEEDUPS + SHELLS
# Compatible with Godot 4.x / Godot 4.7.2 (GDScript; no C# build required).
# Background 1 and all character sprite sheets remain separate, unchanged assets.
# Each wheel rotates once per payout cycle. Each wooden sign is a clickable
# TextureButton with separate normal / pressed / disabled textures.

const BACKGROUND: Texture2D = preload("res://assets/background_1.png")
const UI_CLICK_SFX: AudioStream = preload("res://assets/audio/ui_click.wav")
const UPGRADE_SFX: AudioStream = preload("res://assets/audio/upgrade_chime.wav")
const CHARACTER_SHEETS: Array[Texture2D] = [
    preload("res://assets/sprites/turtle_1_scout_9frames.png"),
    preload("res://assets/sprites/turtle_2_cool_9frames.png"),
    preload("res://assets/sprites/turtle_3_flower_9frames.png"),
    preload("res://assets/sprites/turtle_4_bucket_9frames.png"),
    preload("res://assets/sprites/turtle_5_bandana_9frames.png")
]
const WHEEL_SHEETS: Array[Texture2D] = [
    preload("res://assets/ui/scout_wheel_24frames.png"),
    preload("res://assets/ui/cool_wheel_24frames.png"),
    preload("res://assets/ui/flower_wheel_24frames.png"),
    preload("res://assets/ui/bucket_wheel_24frames.png"),
    preload("res://assets/ui/bandana_wheel_24frames.png")
]
const SIGN_NORMAL: Array[Texture2D] = [
    preload("res://assets/ui/scout_sign_normal.png"),
    preload("res://assets/ui/cool_sign_normal.png"),
    preload("res://assets/ui/flower_sign_normal.png"),
    preload("res://assets/ui/bucket_sign_normal.png"),
    preload("res://assets/ui/bandana_sign_normal.png")
]
const SIGN_PRESSED: Array[Texture2D] = [
    preload("res://assets/ui/scout_sign_pressed.png"),
    preload("res://assets/ui/cool_sign_pressed.png"),
    preload("res://assets/ui/flower_sign_pressed.png"),
    preload("res://assets/ui/bucket_sign_pressed.png"),
    preload("res://assets/ui/bandana_sign_pressed.png")
]
const SIGN_DISABLED: Array[Texture2D] = [
    preload("res://assets/ui/scout_sign_disabled.png"),
    preload("res://assets/ui/cool_sign_disabled.png"),
    preload("res://assets/ui/flower_sign_disabled.png"),
    preload("res://assets/ui/bucket_sign_disabled.png"),
    preload("res://assets/ui/bandana_sign_disabled.png")
]

const NAMES: Array[String] = ["SCOUT", "COOL", "FLOWER", "BUCKET", "BANDANA"]
const STATION_X: Array[float] = [169.0, 500.0, 833.0, 1166.0, 1497.0]
const CYCLE_SECONDS: Array[float] = [10.0, 15.0, 20.0, 25.0, 30.0]
const BASE_REWARDS: Array[int] = [1, 3, 6, 12, 25]
const BASE_COSTS: Array[int] = [15, 35, 90, 200, 500]
const UNLOCK_COSTS: Array[int] = [0, 10, 45, 140, 400]
const TAP_SPEEDUP_SECONDS: float = 1.5
const OFFLINE_CAP_SECONDS: int = 7200
const CHARACTER_FRAME_SIZE := 256
const WHEEL_FRAME_WIDTH := 160
const WHEEL_FRAME_HEIGHT := 164
const WHEEL_COLUMNS := 6
const WHEEL_FRAME_COUNT := 24
const SAVE_FILE := "user://turtle_time_stations.cfg"

var shells: int = 0
var gems: int = 0
var volume: float = 0.75
var levels: Array[int] = [1, 1, 1, 1, 1]
var unlocked: Array[bool] = [true, false, false, false, false]
var turtles: Array[AnimatedSprite2D] = []
var tap_areas: Array[Button] = []
var lock_labels: Array[Panel] = []
var offline_reward: int = 0
var offline_notification: Label
var tutorial_panel: Panel
var tap_count: int = 0
var elapsed: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0]
var wheels: Array[AnimatedSprite2D] = []
var wheel_labels: Array[Label] = []
var signs: Array[TextureButton] = []
var sign_texts: Array = []
var balance_label: Label
var gems_label: Label
var ui_audio: AudioStreamPlayer
var upgrade_audio: AudioStreamPlayer
var settings_overlay: ColorRect
var volume_slider: HSlider
var volume_value_label: Label
var currency_popup: Panel
var currency_popup_label: Label
var autosave_seconds := 0.0


func _ready() -> void:
    _load_game()
    _apply_offline_earnings()
    _add_audio_players()
    _add_background()
    for i in range(5):
        _add_turtle(i)
    for i in range(5):
        _add_time_wheel(i)
    for i in range(5):
        _add_locked_marker(i)
        _add_upgrade_sign(i)
    _add_tutorial_tip()
    _add_top_hud()
    _add_settings_menu()
    _apply_master_volume()
    _refresh_ui()
    if offline_reward > 0:
        _show_offline_reward()


func _add_audio_players() -> void:
    ui_audio = AudioStreamPlayer.new()
    ui_audio.name = "UIClickSound"
    ui_audio.stream = UI_CLICK_SFX
    add_child(ui_audio)
    upgrade_audio = AudioStreamPlayer.new()
    upgrade_audio.name = "UpgradeChimeSound"
    upgrade_audio.stream = UPGRADE_SFX
    add_child(upgrade_audio)


func _add_background() -> void:
    var bg := Sprite2D.new()
    bg.name = "Background1_Original_Unchanged"
    bg.texture = BACKGROUND
    bg.centered = false
    add_child(bg)


func _add_turtle(i: int) -> void:
    var frame_set := SpriteFrames.new()
    frame_set.add_animation("idle")
    frame_set.set_animation_speed("idle", 3.0)
    frame_set.set_animation_loop("idle", true)
    for row in range(3):
        for col in range(3):
            var frame := AtlasTexture.new()
            frame.atlas = CHARACTER_SHEETS[i]
            frame.region = Rect2(
                col * CHARACTER_FRAME_SIZE,
                row * CHARACTER_FRAME_SIZE,
                CHARACTER_FRAME_SIZE,
                CHARACTER_FRAME_SIZE
            )
            frame_set.add_frame("idle", frame)
    var turtle := AnimatedSprite2D.new()
    turtle.name = "%sTurtle" % NAMES[i].capitalize()
    turtle.sprite_frames = frame_set
    turtle.position = Vector2(STATION_X[i], 661.0)
    turtle.offset = Vector2(0.0, -120.0)
    turtle.scale = Vector2(0.91, 0.91)
    turtle.visible = unlocked[i]
    add_child(turtle)
    turtles.append(turtle)
    turtle.play("idle")
    _add_tap_area(i)


func _add_tap_area(i: int) -> void:
    # Invisible clickable hitbox over the turtle character, separate from the wheel and sign.
    var tap := Button.new()
    tap.name = "%sTapArea" % NAMES[i].capitalize()
    tap.position = Vector2(STATION_X[i] - 108.0, 489.0)
    tap.size = Vector2(216.0, 188.0)
    tap.focus_mode = Control.FOCUS_NONE
    tap.flat = true
    tap.visible = unlocked[i]
    tap.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
    tap.tooltip_text = "Tap %s to cut %.1f seconds off the timer!" % [NAMES[i].capitalize(), TAP_SPEEDUP_SECONDS]
    for state in ["normal", "hover", "pressed", "focus", "disabled"]:
        tap.add_theme_stylebox_override(state, StyleBoxEmpty.new())
    add_child(tap)
    tap.pressed.connect(_tap_turtle.bind(i))
    tap_areas.append(tap)


func _add_time_wheel(i: int) -> void:
    var frame_set := SpriteFrames.new()
    frame_set.add_animation("spin")
    frame_set.set_animation_loop("spin", true)
    frame_set.set_animation_speed("spin", float(WHEEL_FRAME_COUNT) / CYCLE_SECONDS[i])
    for index in range(WHEEL_FRAME_COUNT):
        var frame := AtlasTexture.new()
        frame.atlas = WHEEL_SHEETS[i]
        frame.region = Rect2(
            (index % WHEEL_COLUMNS) * WHEEL_FRAME_WIDTH,
            int(index / WHEEL_COLUMNS) * WHEEL_FRAME_HEIGHT,
            WHEEL_FRAME_WIDTH,
            WHEEL_FRAME_HEIGHT
        )
        frame_set.add_frame("spin", frame)
    var dial := AnimatedSprite2D.new()
    dial.name = "%sTimeWheel" % NAMES[i].capitalize()
    dial.sprite_frames = frame_set
    dial.position = Vector2(STATION_X[i], 432.0)
    dial.visible = unlocked[i]
    add_child(dial)
    wheels.append(dial)
    var label := _make_label(
        dial, Vector2(-56.0, -18.0), Vector2(112.0, 36.0),
        "4.0s", 22, Color("#FFF8E5"), Color("#073844"), 2
    )
    wheel_labels.append(label)
    # Timer drives the frame; tapping visibly advances wheel progress.
    dial.stop()
    dial.frame = 0


func _add_locked_marker(i: int) -> void:
    var marker := Panel.new()
    marker.name = "%sLockedMarker" % NAMES[i].capitalize()
    marker.position = Vector2(STATION_X[i] - 86.0, 579.0)
    marker.size = Vector2(172.0, 64.0)
    marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
    var wood := StyleBoxFlat.new()
    wood.bg_color = Color("#744421")
    wood.border_color = Color("#F0C46B")
    wood.set_border_width_all(4)
    wood.set_corner_radius_all(12)
    marker.add_theme_stylebox_override("panel", wood)
    add_child(marker)
    _make_label(marker, Vector2(5.0, 5.0), Vector2(162.0, 53.0),
        "LOCKED", 23, Color("#FFF5CE"), Color("#49301A"), 2)
    marker.visible = not unlocked[i]
    lock_labels.append(marker)


func _add_upgrade_sign(i: int) -> void:
    var sign := TextureButton.new()
    sign.name = "%sUpgradeButton" % NAMES[i].capitalize()
    sign.texture_normal = SIGN_NORMAL[i]
    sign.texture_pressed = SIGN_PRESSED[i]
    sign.texture_disabled = SIGN_DISABLED[i]
    sign.texture_hover = SIGN_NORMAL[i]
    sign.size = Vector2(290.0, 146.0)
    sign.position = Vector2(STATION_X[i] - 145.0, 712.0)
    sign.pivot_offset = sign.size * 0.5
    sign.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
    add_child(sign)
    signs.append(sign)

    var title := _make_label(
        sign, Vector2(14.0, 8.0), Vector2(262.0, 29.0),
        NAMES[i], 20, Color("#56351F"), Color("#FFE6B1"), 1
    )
    var mult := _make_label(
        sign, Vector2(229.0, 14.0), Vector2(52.0, 29.0),
        "x1", 22, Color("#56331B"), Color("#FFF0B3"), 1
    )
    var action := _make_label(
        sign, Vector2(126.0, 53.0), Vector2(119.0, 35.0),
        "UPGRADE", 18, Color("#FFF8D7"), Color("#573A25"), 2
    )
    var cost := _make_label(
        sign, Vector2(154.0, 89.0), Vector2(125.0, 30.0),
        "COST 25", 18, Color("#FFF8D9"), Color("#4F3020"), 2
    )
    sign_texts.append({"name": title, "mult": mult, "action": action, "cost": cost})
    sign.button_down.connect(_on_sign_down.bind(i))
    sign.button_up.connect(_on_sign_up.bind(i))
    sign.pressed.connect(_on_sign_pressed.bind(i))


func _make_label(parent: Node, top_left: Vector2, dimensions: Vector2, words: String,
        font_size: int, foreground: Color, outline: Color, outline_size: int) -> Label:
    var label := Label.new()
    label.position = top_left
    label.size = dimensions
    label.text = words
    label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    label.mouse_filter = Control.MOUSE_FILTER_IGNORE
    label.add_theme_font_size_override("font_size", font_size)
    label.add_theme_color_override("font_color", foreground)
    label.add_theme_color_override("font_outline_color", outline)
    label.add_theme_constant_override("outline_size", outline_size)
    parent.add_child(label)
    return label


# Polished clickable top-right currency counters and settings gear.
# Every texture is original and separate from Background 1.
func _add_tutorial_tip() -> void:
    tutorial_panel = Panel.new()
    tutorial_panel.name = "TapTutorial"
    tutorial_panel.position = Vector2(555.0, 79.0)
    tutorial_panel.size = Vector2(486.0, 58.0)
    tutorial_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
    var wood := StyleBoxFlat.new()
    wood.bg_color = Color("#295735")
    wood.border_color = Color("#F9DA78")
    wood.set_border_width_all(4)
    wood.set_corner_radius_all(18)
    tutorial_panel.add_theme_stylebox_override("panel", wood)
    add_child(tutorial_panel)
    _make_label(tutorial_panel, Vector2(5.0, 4.0), Vector2(476.0, 48.0),
        "TAP SCOUT  -  1.5 SECONDS", 23, Color("#FFF0B3"), Color("#1C3826"), 2)


func _add_top_hud() -> void:
    var hud_layer := CanvasLayer.new()
    hud_layer.name = "TopBarAndSettings"
    hud_layer.layer = 20
    add_child(hud_layer)

    var ui_root := Control.new()
    ui_root.name = "TopBarUI"
    ui_root.size = Vector2(1672.0, 941.0)
    ui_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    hud_layer.add_child(ui_root)

    var shell_btn := _textured_button(
        ui_root, "ShellsButton", "shells_normal", "shells_pressed", Vector2(1080.0, 9.0)
    )
    balance_label = _make_label(
        shell_btn, Vector2(68.0, 35.0), Vector2(128.0, 29.0),
        "0", 25, Color("#FFF8E6"), Color("#3B221A"), 2
    )
    shell_btn.pressed.connect(_show_currency_message.bind("shells"))

    var gem_btn := _textured_button(
        ui_root, "GemsButton", "gems_normal", "gems_pressed", Vector2(1300.0, 9.0)
    )
    gems_label = _make_label(
        gem_btn, Vector2(68.0, 35.0), Vector2(128.0, 29.0),
        "0", 25, Color("#FFF8E6"), Color("#3B221A"), 2
    )
    gem_btn.pressed.connect(_show_currency_message.bind("gems"))

    var settings_btn := _textured_button(
        ui_root, "OpenSettingsButton", "settings_gear_normal",
        "settings_gear_pressed", Vector2(1565.0, 5.0)
    )
    settings_btn.pressed.connect(_open_settings)

    currency_popup = Panel.new()
    currency_popup.name = "CurrencyExplanation"
    currency_popup.position = Vector2(1110.0, 92.0)
    currency_popup.size = Vector2(386.0, 84.0)
    currency_popup.mouse_filter = Control.MOUSE_FILTER_IGNORE
    var popup_style := StyleBoxFlat.new()
    popup_style.bg_color = Color("#F9E3B1")
    popup_style.border_color = Color("#8A562B")
    popup_style.set_border_width_all(4)
    popup_style.set_corner_radius_all(14)
    currency_popup.add_theme_stylebox_override("panel", popup_style)
    ui_root.add_child(currency_popup)
    currency_popup_label = _make_label(
        currency_popup, Vector2(14.0, 10.0), Vector2(358.0, 64.0),
        "", 16, Color("#70471D"), Color("#FFF3D6"), 0
    )
    currency_popup_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    currency_popup.visible = false

    # Keep overlay after the top counters so it blocks all gameplay clicks while open.
    settings_overlay = ColorRect.new()
    settings_overlay.name = "SettingsOverlay"
    settings_overlay.color = Color(0.07, 0.12, 0.10, 0.62)
    settings_overlay.position = Vector2.ZERO
    settings_overlay.size = Vector2(1672.0, 941.0)
    settings_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
    settings_overlay.visible = false
    ui_root.add_child(settings_overlay)


func _ui_texture(asset_name: String) -> Texture2D:
    return load("res://assets/ui/top_bar/%s.png" % asset_name) as Texture2D


func _textured_button(parent: Node, button_name: String, normal_name: String,
        pressed_name: String, where: Vector2) -> TextureButton:
    var btn := TextureButton.new()
    btn.name = button_name
    btn.texture_normal = _ui_texture(normal_name)
    btn.texture_pressed = _ui_texture(pressed_name)
    btn.texture_hover = _ui_texture(pressed_name)
    btn.position = where
    btn.size = btn.texture_normal.get_size()
    btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
    btn.pivot_offset = btn.size * 0.5
    parent.add_child(btn)
    btn.button_down.connect(_top_button_down.bind(btn))
    btn.button_up.connect(_top_button_up.bind(btn))
    return btn


func _top_button_down(btn: TextureButton) -> void:
    btn.scale = Vector2(0.95, 0.95)


func _top_button_up(btn: TextureButton) -> void:
    btn.scale = Vector2.ONE


func _show_currency_message(kind: String) -> void:
    ui_audio.play()
    # Information popovers rather than fake shop buttons.
    if currency_popup.visible and currency_popup.get_meta("kind", "") == kind:
        currency_popup.visible = false
        return
    currency_popup.set_meta("kind", kind)
    if kind == "shells":
        currency_popup.position.x = 1057.0
        currency_popup_label.text = "SHELLS: Earn from active turtles or tap to speed them up. Unlock turtles and buy upgrades!"
    else:
        currency_popup.position.x = 1270.0
        currency_popup_label.text = "GEMS: Your saved gem balance. More ways to earn and spend gems are planned."
    currency_popup.position.x = minf(currency_popup.position.x, 1270.0)
    currency_popup.visible = true


func _add_settings_menu() -> void:
    var card := TextureRect.new()
    card.name = "WoodenSettingsPanel"
    card.texture = _ui_texture("settings_panel")
    card.position = Vector2(476.0, 150.0)
    card.size = Vector2(720.0, 498.0)
    card.mouse_filter = Control.MOUSE_FILTER_PASS
    settings_overlay.add_child(card)

    var close_btn := _textured_button(
        settings_overlay, "CloseSettingsButton", "close_normal", "close_pressed",
        Vector2(1135.0, 166.0)
    )
    close_btn.pressed.connect(_close_settings)

    _make_label(settings_overlay, Vector2(684.0, 344.0), Vector2(306.0, 44.0),
        "MASTER VOLUME", 22, Color("#72451F"), Color("#FFEDC4"), 1)

    volume_slider = HSlider.new()
    volume_slider.name = "MasterVolumeSlider"
    volume_slider.position = Vector2(682.0, 398.0)
    volume_slider.size = Vector2(316.0, 52.0)
    volume_slider.min_value = 0.0
    volume_slider.max_value = 100.0
    volume_slider.step = 1.0
    volume_slider.value = volume * 100.0
    volume_slider.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

    var slider_bg := StyleBoxFlat.new()
    slider_bg.bg_color = Color("#6B4525")
    slider_bg.border_color = Color("#D9A260")
    slider_bg.set_border_width_all(2)
    slider_bg.set_corner_radius_all(10)
    slider_bg.content_margin_top = 9.0
    slider_bg.content_margin_bottom = 9.0
    volume_slider.add_theme_stylebox_override("slider", slider_bg)

    var slider_fill := StyleBoxFlat.new()
    slider_fill.bg_color = Color("#56B94F")
    slider_fill.border_color = Color("#377C32")
    slider_fill.set_border_width_all(2)
    slider_fill.set_corner_radius_all(10)
    slider_fill.content_margin_top = 9.0
    slider_fill.content_margin_bottom = 9.0
    volume_slider.add_theme_stylebox_override("grabber_area", slider_fill)
    volume_slider.add_theme_stylebox_override("grabber_area_highlight", slider_fill)
    volume_slider.value_changed.connect(_on_volume_changed)
    volume_slider.drag_ended.connect(_on_volume_drag_ended)
    settings_overlay.add_child(volume_slider)

    volume_value_label = _make_label(
        settings_overlay, Vector2(1005.0, 400.0), Vector2(100.0, 43.0),
        "75%", 23, Color("#72451F"), Color("#FFEDC4"), 1
    )

    var exit_btn := _textured_button(
        settings_overlay, "ExitGameButton", "exit_normal", "exit_pressed",
        Vector2(672.0, 500.0)
    )
    exit_btn.pressed.connect(_quit_game)
    volume_value_label.text = "%d%%" % int(round(volume * 100.0))


func _open_settings() -> void:
    ui_audio.play()
    currency_popup.visible = false
    settings_overlay.visible = true
    volume_slider.grab_focus()


func _close_settings() -> void:
    ui_audio.play()
    settings_overlay.visible = false
    _save_game()


func _on_volume_changed(new_value: float) -> void:
    volume = clampf(new_value / 100.0, 0.0, 1.0)
    if volume_value_label != null:
        volume_value_label.text = "%d%%" % int(round(new_value))
    _apply_master_volume()


func _on_volume_drag_ended(_value_changed: bool) -> void:
    _save_game()


func _apply_master_volume() -> void:
    # Godot's master audio bus; 0% is truly muted.
    AudioServer.set_bus_mute(0, volume <= 0.001)
    AudioServer.set_bus_volume_db(0, linear_to_db(maxf(volume, 0.001)))


func _quit_game() -> void:
    _save_game()
    get_tree().quit()


func _unhandled_key_input(event: InputEvent) -> void:
    # Escape closes Settings instead of exiting unexpectedly.
    if event.is_action_pressed("ui_cancel") and settings_overlay != null and settings_overlay.visible:
        _close_settings()
        get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
    var earned_any := false
    for i in range(5):
        if not unlocked[i]:
            continue
        elapsed[i] += delta
        while elapsed[i] >= CYCLE_SECONDS[i]:
            elapsed[i] -= CYCLE_SECONDS[i]
            _complete_cycle(i)
            earned_any = true
        _update_wheel(i)
    if earned_any:
        _refresh_ui()
    autosave_seconds += delta
    if autosave_seconds >= 10.0:
        autosave_seconds = 0.0
        _save_game()


func _complete_cycle(i: int) -> void:
    shells += BASE_REWARDS[i] * _multiplier(i)
    _pulse_wheel(i)


func _update_wheel(i: int) -> void:
    wheel_labels[i].text = "%.1fs" % maxf(0.0, CYCLE_SECONDS[i] - elapsed[i])
    wheels[i].frame = mini(WHEEL_FRAME_COUNT - 1,
        int(float(WHEEL_FRAME_COUNT) * elapsed[i] / CYCLE_SECONDS[i]))


func _tap_turtle(i: int) -> void:
    if not unlocked[i] or settings_overlay.visible:
        return
    elapsed[i] += TAP_SPEEDUP_SECONDS
    tap_count += 1
    if tap_count >= 3 and tutorial_panel != null:
        tutorial_panel.visible = false
    ui_audio.play()
    var bump := create_tween()
    bump.tween_property(turtles[i], "scale", Vector2(0.97, 0.97), 0.07)
    bump.tween_property(turtles[i], "scale", Vector2(0.91, 0.91), 0.13)
    if elapsed[i] >= CYCLE_SECONDS[i]:
        # A tap can complete a cycle immediately, including the payout.
        elapsed[i] -= CYCLE_SECONDS[i]
        _complete_cycle(i)
        _refresh_ui()
    _update_wheel(i)
    _show_tap_feedback(i)


func _show_tap_feedback(i: int) -> void:
    var feedback := _make_label(self,
        Vector2(STATION_X[i] - 71.0, 460.0), Vector2(142.0, 34.0),
        "-1.5 SEC!", 20, Color("#FFF8B2"), Color("#145A4E"), 3)
    var fx := create_tween()
    fx.tween_property(feedback, "position:y", feedback.position.y - 38.0, 0.5)
    fx.parallel().tween_property(feedback, "modulate:a", 0.0, 0.5)
    fx.tween_callback(feedback.queue_free)


func _multiplier(i: int) -> int:
    return int(pow(2.0, float(levels[i] - 1)))


func _upgrade_cost(i: int) -> int:
    return int(round(float(BASE_COSTS[i]) * pow(1.6, float(levels[i] - 1))))


func _on_sign_down(i: int) -> void:
    signs[i].scale = Vector2(0.96, 0.96)
    signs[i].position = Vector2(STATION_X[i] - 145.0, 715.0)


func _on_sign_up(i: int) -> void:
    signs[i].position = Vector2(STATION_X[i] - 145.0, 712.0)
    signs[i].scale = Vector2.ONE


func _on_sign_pressed(i: int) -> void:
    var cost := _upgrade_cost(i) if unlocked[i] else UNLOCK_COSTS[i]
    if shells < cost:
        _on_sign_up(i)
        return
    shells -= cost
    upgrade_audio.play()
    if not unlocked[i]:
        unlocked[i] = true
        turtles[i].visible = true
        tap_areas[i].visible = true
        wheels[i].visible = true
        lock_labels[i].visible = false
        elapsed[i] = 0.0
        _update_wheel(i)
    else:
        levels[i] += 1
    _on_sign_up(i)
    var bounce := create_tween()
    bounce.tween_property(signs[i], "scale", Vector2(1.045, 1.045), 0.08)
    bounce.tween_property(signs[i], "scale", Vector2.ONE, 0.12)
    _refresh_ui()
    _save_game()


func _refresh_ui() -> void:
    if balance_label != null:
        balance_label.text = _short_number(shells)
    if gems_label != null:
        gems_label.text = _short_number(gems)
    for i in range(5):
        var cost := _upgrade_cost(i) if unlocked[i] else UNLOCK_COSTS[i]
        var bits: Dictionary = sign_texts[i]
        var mult_label: Label = bits["mult"] as Label
        if unlocked[i]:
            mult_label.text = "x%s" % _short_number(_multiplier(i))
            (bits["action"] as Label).text = "UPGRADE"
        else:
            mult_label.text = "--"
            (bits["action"] as Label).text = "UNLOCK"
        mult_label.add_theme_font_size_override("font_size",
            22 if mult_label.text.length() <= 3 else (17 if mult_label.text.length() <= 5 else 13))
        (bits["cost"] as Label).text = "COST %s" % _short_number(cost)
        signs[i].disabled = shells < cost


func _short_number(value: int) -> String:
    if value >= 1000000000:
        return "%.1fB" % (float(value) / 1000000000.0)
    if value >= 1000000:
        return "%.1fM" % (float(value) / 1000000.0)
    if value >= 10000:
        return "%.1fK" % (float(value) / 1000.0)
    return str(value)


func _pulse_wheel(i: int) -> void:
    var popup := create_tween()
    popup.tween_property(wheels[i], "scale", Vector2(1.09, 1.09), 0.12)
    popup.tween_property(wheels[i], "scale", Vector2.ONE, 0.18)


func _show_offline_reward() -> void:
    offline_notification = _make_label(self, Vector2(345.0, 84.0),
        Vector2(980.0, 65.0), "WELCOME BACK! +%s SHELLS EARNED OFFLINE" % _short_number(offline_reward),
        28, Color("#FFF4A2"), Color("#18483A"), 4)
    var tween := create_tween()
    tween.tween_interval(4.0)
    tween.tween_property(offline_notification, "modulate:a", 0.0, 0.8)
    tween.tween_callback(offline_notification.queue_free)


func _apply_offline_earnings() -> void:
    var file := ConfigFile.new()
    if file.load(SAVE_FILE) != OK:
        return
    var prior_time := int(file.get_value("game", "last_played_unix", 0))
    if prior_time <= 0:
        return
    var seconds := clampi(int(Time.get_unix_time_from_system()) - prior_time, 0,
        OFFLINE_CAP_SECONDS)
    if seconds <= 0:
        return
    for i in range(5):
        if not unlocked[i]:
            continue
        var total := elapsed[i] + float(seconds)
        var cycles := int(floor(total / CYCLE_SECONDS[i]))
        elapsed[i] = total - float(cycles) * CYCLE_SECONDS[i]
        var reward := cycles * BASE_REWARDS[i] * _multiplier(i)
        shells += reward
        offline_reward += reward


func _save_game() -> void:
    var file := ConfigFile.new()
    file.set_value("game", "shells", shells)
    file.set_value("game", "gems", gems)
    file.set_value("game", "save_version", 5)
    file.set_value("game", "last_played_unix", int(Time.get_unix_time_from_system()))
    file.set_value("settings", "master_volume", volume)
    for i in range(5):
        file.set_value("levels", str(i), levels[i])
        file.set_value("unlocked", str(i), unlocked[i])
        file.set_value("timers", str(i), elapsed[i])
    file.save(SAVE_FILE)


func _load_game() -> void:
    var file := ConfigFile.new()
    if file.load(SAVE_FILE) != OK:
        return
    # Migrate previous versions' coin save balance once into shells.
    shells = maxi(0, int(file.get_value("game", "shells", file.get_value("game", "coins", 0))))
    gems = maxi(0, int(file.get_value("game", "gems", 0)))
    volume = clampf(float(file.get_value("settings", "master_volume", 0.75)), 0.0, 1.0)
    for i in range(5):
        levels[i] = clampi(int(file.get_value("levels", str(i), 1)), 1, 20)
        unlocked[i] = true if i == 0 else bool(file.get_value("unlocked", str(i), false))
        elapsed[i] = clampf(float(file.get_value("timers", str(i), 0.0)), 0.0, CYCLE_SECONDS[i] - 0.01)


func _exit_tree() -> void:
    _save_game()
