extends Control

# Original full-screen loading splash for Turtle Time.
# This introductory screen stays visible for at least 3.4 seconds.
const MIN_LOADING_SECONDS: float = 3.4
const GAME_SCENE := "res://main.tscn"
const LOADING_ART: Texture2D = preload("res://assets/loading_screen.png")

var elapsed_seconds: float = 0.0
var started_game: bool = false
var bar: ProgressBar
var percentage: Label


func _ready() -> void:
    var image := TextureRect.new()
    image.name = "IslandLoadingArt"
    image.texture = LOADING_ART
    image.position = Vector2.ZERO
    image.size = Vector2(1672.0, 941.0)
    image.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(image)

    bar = ProgressBar.new()
    bar.name = "LoadingProgress"
    bar.position = Vector2(667.0, 687.0)
    bar.size = Vector2(550.0, 39.0)
    bar.min_value = 0.0
    bar.max_value = 100.0
    bar.value = 0.0
    bar.show_percentage = false
    bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
    var track := StyleBoxFlat.new()
    track.bg_color = Color("#184135")
    track.border_color = Color("#E7B86E")
    track.set_border_width_all(4)
    track.set_corner_radius_all(13)
    track.content_margin_top = 8.0
    track.content_margin_bottom = 8.0
    bar.add_theme_stylebox_override("background", track)

    var progress := StyleBoxFlat.new()
    progress.bg_color = Color("#8BDC64")
    progress.border_color = Color("#B9FF87")
    progress.set_border_width_all(2)
    progress.set_corner_radius_all(11)
    progress.content_margin_top = 8.0
    progress.content_margin_bottom = 8.0
    bar.add_theme_stylebox_override("fill", progress)
    add_child(bar)

    percentage = Label.new()
    percentage.position = Vector2(1226.0, 687.0)
    percentage.size = Vector2(91.0, 39.0)
    percentage.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    percentage.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    percentage.add_theme_font_size_override("font_size", 20)
    percentage.add_theme_color_override("font_color", Color("#FFF7D7"))
    percentage.add_theme_color_override("font_outline_color", Color("#4C331E"))
    percentage.add_theme_constant_override("outline_size", 2)
    percentage.text = "0%"
    add_child(percentage)


func _process(delta: float) -> void:
    if started_game:
        return
    elapsed_seconds += delta
    var fraction := clampf(elapsed_seconds / MIN_LOADING_SECONDS, 0.0, 1.0)
    bar.value = fraction * 100.0
    percentage.text = "%d%%" % int(round(fraction * 100.0))
    if elapsed_seconds >= MIN_LOADING_SECONDS:
        started_game = true
        get_tree().change_scene_to_file(GAME_SCENE)
