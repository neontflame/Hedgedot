extends Node

@export var music_player: AudioStreamPlayer
var fade_tween: Tween

enum fade {
	IN,
	OUT
}

#region Start and Stop Music
func play_music(song: AudioStream):
	if music_player.is_playing():
		music_player.stop()
	
	global_commands.kill_tween(fade_tween)
	
	setup_stream(music_player, song)
	music_player.play()
#endregion

#region Stop Music
func stop_music(remove_stream: bool = false):
	music_player.stop()
	if remove_stream:
		music_player.stream = null
#endregion

#region Fade Music
func fade_in_music(time: float = 1.0):
	activate_set_tween(music_player, fade_tween, fade.IN, time)

func fade_out_music(time: float = 1.0):
	activate_set_tween(music_player, fade_tween, fade.OUT, time)
#endregion

#region Pause and Resume
func pause_music():
	music_player.set_stream_paused(true)

func resume_music():
	music_player.set_stream_paused(false)

#region Setups
func setup_stream(player: AudioStreamPlayer, new_stream: AudioStream):
	player.stream = new_stream
	player.volume_linear = 1.0

func activate_set_tween(player: AudioStreamPlayer, tween: Tween, what_fade: fade, time: float = 1.0):
	var new_volume: float
	match what_fade:
		fade.IN:
			new_volume = 1.0
		fade.OUT:
			new_volume = 0.0
	if tween and tween.is_valid():
		tween.kill()
	tween = create_tween()
	tween.tween_property(player, "volume_linear", new_volume, time)
	
	if what_fade == fade.OUT:
		await tween.finished
		stop_music()
#endregion
