extends Node

const SFX_VOICES: int = 8
const CUE_PATH: String = "res://assets/audio/sfx/sprint1/"

var _music: AudioStreamPlayer
var _voices: Array[AudioStreamPlayer] = []
var _impact: AudioStreamPlayer
var _progress: AudioStreamPlayer
var _spinner_tick: AudioStreamPlayer
var _spinner_cue: AudioStreamPlayer
var _next_impact: int = 0
var _next_tick: int = 0
var _hits: Array[AudioStreamWAV]
var _ticks: Array[AudioStreamWAV]
var _tonic: AudioStreamWAV
var _extraction: AudioStreamWAV
var _release: AudioStreamWAV
var _success: AudioStreamWAV
var _fail: AudioStreamWAV


func _ready() -> void:
	_hits = [_load_cue("combat_hit_01"), _load_cue("combat_hit_02"), _load_cue("combat_hit_03")]
	_ticks = [_load_cue("spinner_tick_01"), _load_cue("spinner_tick_02")]
	_tonic = _load_cue("tonic_use")
	_extraction = _load_cue("dungeon_extraction")
	_release = _load_cue("spinner_release")
	_success = _load_cue("spinner_success")
	_fail = _load_cue("spinner_fail")
	_music = _make_player(&"Music", "Music")
	for index: int in SFX_VOICES:
		_voices.append(_make_player(&"SFX", "SFX%d" % index))
	_impact = _make_player(&"SFX", "CombatImpact")
	_progress = _make_player(&"SFX", "RunProgress")
	_spinner_tick = _make_player(&"UI", "SpinnerTick")
	_spinner_cue = _make_player(&"UI", "SpinnerCue")
	EventBus.dungeon_exited.connect(_on_dungeon_exited)


func play_music(stream: AudioStream) -> void:
	_play(_music, stream)


func play_sfx(stream: AudioStream) -> void:
	for voice: AudioStreamPlayer in _voices:
		if not voice.playing:
			_play(voice, stream)
			return


func play_combat_hit() -> void:
	if not _impact.playing:
		_play(_impact, _hits[_next_impact])
		_next_impact = (_next_impact + 1) % _hits.size()


func play_tonic_use() -> void:
	play_sfx(_tonic)


func play_spinner_release() -> void:
	_play(_spinner_cue, _release)


func play_spinner_tick() -> void:
	if not _spinner_tick.playing:
		_play(_spinner_tick, _ticks[_next_tick])
		_next_tick = (_next_tick + 1) % _ticks.size()


func play_spinner_result(success: bool) -> void:
	_spinner_tick.stop()
	_play(_spinner_cue, _success if success else _fail)


func _on_dungeon_exited(survived: bool) -> void:
	if survived:
		_play(_progress, _extraction)


func _load_cue(cue_name: String) -> AudioStreamWAV:
	return load(CUE_PATH + cue_name + ".wav") as AudioStreamWAV


func _make_player(bus: StringName, player_name: String) -> AudioStreamPlayer:
	var player: AudioStreamPlayer = AudioStreamPlayer.new()
	player.name = player_name
	player.bus = bus
	add_child(player)
	return player


func _play(player: AudioStreamPlayer, stream: AudioStream) -> void:
	player.stream = stream
	player.play()
