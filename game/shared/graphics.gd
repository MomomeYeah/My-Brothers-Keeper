class_name Graphics
## The graphics presets. Low is the original look with cheaper shadows and edges; High is the realistic one.
## A preset decides what gets built, so it must be known before a world loads: the menu asks the first time.
const ABOUT := {"low": "Simpler scenery, for laptops and older PCs.", "high": "Realistic, for powerful graphics cards."}

## --look=old and --look=new win over whatever was chosen.
static func forced() -> bool: return "--look=old" in OS.get_cmdline_user_args() or "--look=new" in OS.get_cmdline_user_args()

static func high() -> bool:
	if forced(): return "--look=new" in OS.get_cmdline_user_args()
	return Save.opts.preset != "low"

## Low unless there is a separate graphics card. Nothing here can tell how powerful that card is.
static func suggested() -> String:
	return "high" if RenderingServer.get_video_adapter_type() == RenderingDevice.DEVICE_TYPE_DISCRETE_GPU else "low"

static func choose(preset: String) -> void:
	Save.opts.preset = preset
	Save.crashed = false
	Save.store_opts()

## The part both acts share. The looks themselves do the rest.
static func apply(on: bool, e: Environment, w: Window) -> void:
	RenderingServer.directional_shadow_atlas_set_size(8192 if on else 2048, true)
	RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM if on else RenderingServer.SHADOW_QUALITY_SOFT_VERY_LOW)
	w.msaa_3d = Viewport.MSAA_4X if on else Viewport.MSAA_DISABLED
	w.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED if on else Viewport.SCREEN_SPACE_AA_FXAA
	w.scaling_3d_scale = 1.0 if on else clampf(1080.0 / maxf(w.size.y, 1.0), 0.5, 1.0)      # never more than 1080 lines, whatever the screen
	e.ssao_enabled = on

## Every band of the sun's shadow draws the land again. Low has two short ones in place of four that reach right across the valley.
static func shade(on: bool, sun: DirectionalLight3D) -> void:
	var far := 640.0 if on else 160.0
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS if on else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_max_distance = far
	sun.directional_shadow_split_1 = (60.0 if on else 45.0) / far
