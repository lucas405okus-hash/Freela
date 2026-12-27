extends Node

# CI-only screenshot capture. It is inert during normal gameplay unless
# the process is launched with: -- --capture /path/to/image.png [frames]
func _ready() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var capture_index: int = args.find("--capture")
	if capture_index == -1:
		return

	if capture_index + 1 >= args.size():
		push_error("VisualCapture: --capture requires an output PNG path.")
		get_tree().quit(2)
		return

	var output_path: String = args[capture_index + 1]
	var frames_to_wait: int = 90
	if capture_index + 2 < args.size():
		frames_to_wait = maxi(1, int(args[capture_index + 2]))

	_capture_after_frames(output_path, frames_to_wait)


func _capture_after_frames(output_path: String, frames_to_wait: int) -> void:
	for frame_index: int in range(frames_to_wait):
		await get_tree().process_frame
		if frame_index % 15 == 0:
			await get_tree().physics_frame

	await RenderingServer.frame_post_draw
	var viewport_texture: ViewportTexture = get_viewport().get_texture()
	var screenshot: Image = viewport_texture.get_image()
	if screenshot == null or screenshot.is_empty():
		push_error("VisualCapture: rendered image is empty.")
		get_tree().quit(3)
		return

	var error: Error = screenshot.save_png(output_path)
	if error != OK:
		push_error("VisualCapture: could not save PNG. Error: %s" % error)
		get_tree().quit(4)
		return

	print("VISUAL_CAPTURE_SAVED: %s (%dx%d)" % [output_path, screenshot.get_width(), screenshot.get_height()])
	get_tree().quit(0)
