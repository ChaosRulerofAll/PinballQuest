extends Node
## AudioManager (Godot 4)
##
## Add as an Autoload (Project > Project Settings > Globals > Autoload)
## with the name "AudioManager".
##
## Music: two players are swapped to crossfade between tracks.
## SFX:   a pool of AudioStreamPlayers is reused; play_sfx() returns the
##        player so callers can `await player.finished`.

const MUSIC_BUS := "Music"
const SFX_BUS := "SFX"
const SILENT_DB := -80.0

var initial_pool_size := 8
var max_pool_size := 32

var _music_players: Array[AudioStreamPlayer] = []
var _active_music_index := 0
var _music_tween: Tween

var _sfx_pool: Array[AudioStreamPlayer] = []


func _ready() -> void:
	# Keep audio (and fades) running while the game is paused.
	process_mode = Node.PROCESS_MODE_ALWAYS

	for i in 2:
		var p := AudioStreamPlayer.new()
		p.bus = _resolve_bus(MUSIC_BUS)
		p.volume_db = SILENT_DB
		add_child(p)
		_music_players.append(p)

	for i in initial_pool_size:
		_create_sfx_player()


# ---------------------------------------------------------------------------
# Music
# ---------------------------------------------------------------------------

## Starts a track, crossfading from whatever is currently playing.
## Does nothing if the requested stream is already the active track.
## For seamless looping, enable loop on the stream's import settings.
func play_music(stream: AudioStream, fade_time := 1.0, volume_db := 0.0) -> void:
	if stream == null:
		return

	var old_player := _music_players[_active_music_index]
	if old_player.playing and old_player.stream == stream:
		return

	_active_music_index = 1 - _active_music_index
	var new_player := _music_players[_active_music_index]

	if _music_tween:
		_music_tween.kill()

	# new_player may still be fading out from a previous swap; reuse it.
	new_player.stop()
	new_player.stream = stream
	new_player.volume_db = SILENT_DB if fade_time > 0.0 else volume_db
	new_player.play()

	if fade_time <= 0.0:
		old_player.stop()
		return

	_music_tween = create_tween()
	_music_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_music_tween.set_parallel(true)
	_music_tween.tween_property(new_player, "volume_db", volume_db, fade_time)
	if old_player.playing:
		_music_tween.tween_property(old_player, "volume_db", SILENT_DB, fade_time)
	_music_tween.chain().tween_callback(old_player.stop)


## Fades out and stops the current track.
func stop_music(fade_time := 1.0) -> void:
	var player := _music_players[_active_music_index]
	if not player.playing:
		return

	if _music_tween:
		_music_tween.kill()

	if fade_time <= 0.0:
		player.stop()
		return

	_music_tween = create_tween()
	_music_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_music_tween.tween_property(player, "volume_db", SILENT_DB, fade_time)
	_music_tween.tween_callback(player.stop)


func is_music_playing() -> bool:
	return _music_players[_active_music_index].playing


func get_current_music() -> AudioStream:
	return _music_players[_active_music_index].stream


# ---------------------------------------------------------------------------
# Sound effects
# ---------------------------------------------------------------------------

## Plays a sound effect on a pooled player and returns that player.
## Returns null only if `stream` is null.
##
## Usage:
##   AudioManager.play_sfx(hit_sound)
##   await AudioManager.play_sfx(door_sound).finished
##
## Note: looping streams never emit `finished`.
func play_sfx(
	stream: AudioStream,
	volume_db := 0.0,
	pitch_scale := 1.0,
	bus := SFX_BUS
) -> AudioStreamPlayer:
	if stream == null:
		push_error("AudioManager.play_sfx() called with a null stream.")
		return null

	var player := _acquire_sfx_player()
	player.stream = stream
	player.volume_db = volume_db
	player.pitch_scale = pitch_scale
	player.bus = _resolve_bus(bus)
	player.set_meta("start_msec", Time.get_ticks_msec())
	player.play()
	return player


## Stops every active sound effect. Awaiting callers are released.
func stop_all_sfx() -> void:
	for player in _sfx_pool:
		if player.playing:
			_force_stop(player)


func _acquire_sfx_player() -> AudioStreamPlayer:
	# 1. Prefer an idle player.
	for player in _sfx_pool:
		if not player.playing:
			return player

	# 2. Grow the pool if allowed.
	if _sfx_pool.size() < max_pool_size:
		return _create_sfx_player()

	# 3. Pool exhausted: steal the oldest playing sound.
	var oldest := _sfx_pool[0]
	for player in _sfx_pool:
		if player.get_meta("start_msec", 0) < oldest.get_meta("start_msec", 0):
			oldest = player
	_force_stop(oldest)
	return oldest


func _create_sfx_player() -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.bus = _resolve_bus(SFX_BUS)
	add_child(p)
	_sfx_pool.append(p)
	return p


## stop() does not emit `finished`, so emit it manually. Otherwise anything
## awaiting a stolen/stopped player would wait forever.
func _force_stop(player: AudioStreamPlayer) -> void:
	player.stop()
	player.finished.emit()


# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

## Falls back to Master if the named bus doesn't exist in the bus layout.
func _resolve_bus(bus_name: StringName) -> StringName:
	if AudioServer.get_bus_index(bus_name) != -1:
		return bus_name
	return &"Master"
