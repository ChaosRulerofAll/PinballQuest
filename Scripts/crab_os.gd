extends Node3D


# All states
enum BossState {None, Arriving, Active, Defeated, Victorious1, Victorious2}
# Current State
var state : BossState = BossState.None

@export var GLBFile : Node3D
@export var PointValue : int = 10000
var Path : PathFollow3D
var Menagerie : Node3D
var ParticleEmitter : GPUParticles3D

var animation_player: AnimationPlayer = null
var PathActive : bool = false
var AnimationActive : bool = false
var Speed : float = 0.333
var IdleAnimCounter : int = 0


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Menagerie = get_tree().root.find_child("Menagerie", true, false)
	ParticleEmitter = get_tree().root.find_child("BossParticleEmitter", true, false)
	Path = $Path3D/PathFollow3D
	
	for child in GLBFile.get_children():
		if child is AnimationPlayer:
			animation_player = child
	
	if not animation_player:
		push_warning("No AnimationPlayer found in this node's subtree!")
	else:
		# Connect once — no need to disconnect
		animation_player.animation_finished.connect(_on_animation_finished)



# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	# Start of the Boss State
	if (state == BossState.None):
		pass
	
	elif (state == BossState.Arriving):
		if PathActive:
			var Progress = Path.progress_ratio
			Progress += (Speed * delta)
			if Progress > 1:
				Progress = 1
				PathActive = false
			Path.progress_ratio = Progress
		
		elif !AnimationActive:
			state = BossState.Active
			Menagerie.ArrivingAnimationFinished()
			IdleAnimCounter = 0
	
	elif (state == BossState.Active):
		if !AnimationActive:
			IdleAnimCounter += 1
			if IdleAnimCounter == 3:
				play_animation("idle2")
			elif IdleAnimCounter >= 5:
				play_animation("attack")
				IdleAnimCounter = 0
			else:
				play_animation("idle1")
	
	
	elif (state == BossState.Defeated):
		if !AnimationActive:
			Menagerie.AddPoints(PointValue)
			ParticleEmitter.restart()
			ParticleEmitter.emitting = false
			Menagerie.DefeatedAnimationFinished()
			Path.progress_ratio = 0
	
	elif (state == BossState.Victorious1):
		if !AnimationActive:
			play_animation("egress2")
			Path.progress_ratio = 1
			PathActive = true
			state = BossState.Victorious2
	
	elif (state == BossState.Victorious2):
		if PathActive:
			var Progress = Path.progress_ratio
			Progress -= (Speed * delta)
			if Progress < 0:
				Progress = 0
				PathActive = false
			Path.progress_ratio = Progress
		elif !AnimationActive:
			Path.progress_ratio = 0
			Menagerie.VictoriousAnimationFinished()
			state = BossState.None
	

func play_animation(anim_name: String):
	if not animation_player:
		push_error("AnimationPlayer not found!")
		return
	
	if animation_player.has_animation(anim_name):
		animation_player.play(anim_name)
		AnimationActive = true
	else:
		print("Animation '%s' not found!" % anim_name)

func _on_animation_finished(_anim_name: String):
	#print("Animation '%s' has finished playing!" % anim_name)
	AnimationActive = false

## State transitions and callbacks
func StartArrivingAnimation() -> void:
	state = BossState.Arriving
	Path.progress_ratio = 0
	PathActive = true
	play_animation("entrance")
	AnimationActive = true

func StartVictoriousAnimation() -> void:
	state = BossState.Victorious1
	play_animation("egress1")
	AnimationActive = true

func StartDefeatedAnimation() -> void:
	state = BossState.Defeated
	play_animation("defeated")
	AnimationActive = true
	ParticleEmitter.emitting = true
