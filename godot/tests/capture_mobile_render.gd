extends SceneTree

const MAIN_SCENE := "res://scenes/main.tscn"

func _initialize() -> void:
    call_deferred("_capture")

func _capture() -> void:
    var args := OS.get_cmdline_user_args()
    if args.is_empty():
        push_error("Screenshot output path argument is required")
        quit(2)
        return

    var output_path := args[0]
    var packed := load(MAIN_SCENE) as PackedScene
    if packed == null:
        push_error("Could not load main scene for mobile renderer capture")
        quit(3)
        return

    var app := packed.instantiate()
    root.add_child(app)
    await process_frame
    await process_frame
    await create_timer(6.0).timeout
    await process_frame

    var viewport := root.get_viewport()
    var image := viewport.get_texture().get_image()
    if image == null or image.is_empty():
        push_error("Godot mobile renderer returned an empty screenshot")
        quit(4)
        return

    var error := image.save_png(output_path)
    if error != OK:
        push_error("Could not save Godot mobile renderer screenshot: %s" % error)
        quit(5)
        return

    print("NEON_MOBILE_RENDER_CAPTURE=%s SIZE=%sx%s RENDERER=%s" % [
        output_path,
        image.get_width(),
        image.get_height(),
        RenderingServer.get_current_rendering_method()
    ])
    quit(0)
