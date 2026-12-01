extends Camera3D


func _ready() -> void:
	shake_ready()
	move_ready()

# Shake stuff starts here ---------------------------------------------------------

@export var noise_speed: float = 30.0   # how fast the shake "wiggles"
@export var onset_curve: float = 1.0    # 1.0 = linear ramp, higher = slower start

var _noise := FastNoiseLite.new()
var _noise_time: float = 0.0
var _elapsed: float = 0.0
var _duration: float = 0.5
var _strength: float = 0.1


func shake_ready() -> void:
	_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_noise.frequency = 1.0       # we control speed via _noise_time instead
	_noise.seed = randi()
	set_process(false)

func shake(strength: float = 1, duration: float = 1.2) -> void:
	_strength = strength
	_duration = duration
	_elapsed = 0.0
	set_process(true)

func _process(delta: float) -> void:
	if _elapsed <= _duration:
		_elapsed += delta

	_noise_time += delta * noise_speed

	# 0 -> 1 over the duration, shaped so the start is gentle
	var intensity := (pow(_elapsed / _duration, onset_curve) * _strength)

	# Different y-values give each axis its own independent noise stream
	h_offset = _noise.get_noise_2d(_noise_time, 0.0) * intensity
	v_offset = _noise.get_noise_2d(_noise_time, 100.0) * intensity

func _stop_shake() -> void:
	h_offset = 0.0
	v_offset = 0.0
	set_process(false)

# Shake stuff ends here ---------------------------------------------------------


# Move stuff starts here ---------------------------------------------------------

## Code to Move the Camera
#
#
# It's to be called like this:
# From any script with a reference to the camera:
#   camera.focus_on($CloseUpMarkers/TreasureChest)
#    ...later:
#   camera.reset_view()
#
#


@export var default_duration := 0.6

var _home_transform: Transform3D
var _home_fov: float
var _tween: Tween

func move_ready() -> void:
	_home_transform = global_transform
	_home_fov = fov

## Smoothly fly to a Marker3D (optionally with a different FOV).
func focus_on(target: Node3D, duration := default_duration, target_fov := -1.0) -> void:
	_go_to(target.global_transform, target_fov if target_fov > 0.0 else fov, duration)

## Smoothly fly back to the original view.
func reset_view(duration := default_duration) -> void:
	_go_to(_home_transform, _home_fov, duration)

func _go_to(target_xform: Transform3D, target_fov: float, duration: float) -> void:
	# Cancel any transition already in progress so they don't fight
	if _tween and _tween.is_valid():
		_tween.kill()

	var from_xform := global_transform

	_tween = create_tween()
	_tween.set_parallel(true)
	_tween.set_trans(Tween.TRANS_CUBIC)
	_tween.set_ease(Tween.EASE_IN_OUT)

	# Interpolate position and rotation together (rotation is slerped)
	_tween.tween_method(
		func(t: float) -> void:
			global_transform = from_xform.interpolate_with(target_xform, t), 0.0, 1.0, duration)

	# Optional FOV change for extra zoom feel
	_tween.tween_property(self, "fov", target_fov, duration)

# Move stuff ends here ---------------------------------------------------------
