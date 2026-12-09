extends Node

const SFX_VOICES: int = 8

var _music: AudioStreamPlayer
var _voices: Array[AudioStreamPlayer] = []


func _ready() -> void:
	_music = AudioStreamPlayer.new()
	_music.bus = &"Music"
	add_child(_music)
	for index: int in SFX_VOICES:
		var voice: AudioStreamPlayer = AudioStreamPlayer.new()
		voice.bus = &"SFX"
		add_child(voice)
		_voices.append(voice)


func play_music(stream: AudioStream) -> void:
	_music.stream = stream
	_music.play()


func play_sfx(stream: AudioStream) -> void:
	for voice: AudioStreamPlayer in _voices:
		if not voice.playing:
			voice.stream = stream
			voice.play()
			return
