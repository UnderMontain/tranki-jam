extends Node

var _audioplayers_sfx: Array[AudioStreamPlayer]
var _audioplayer_soundtrack: AudioStreamPlayer

var pool_size: int = 3
var _current_sfx = -1

func _ready() -> void:
	var audioplayer: AudioStreamPlayer = AudioStreamPlayer.new()
	audioplayer.bus = &"Soundtrack"
	_audioplayer_soundtrack = audioplayer
	add_child(audioplayer)
	
	for p in pool_size:
		var audiostreamplayer = AudioStreamPlayer.new()
		audiostreamplayer.bus = &"SFX"
		_audioplayers_sfx.append(audiostreamplayer)
		add_child(audiostreamplayer)

func play_soundtrack(audio: AudioStream):
	_audioplayer_soundtrack.stream = audio
	_audioplayer_soundtrack.play()

func play_sfx(audio: AudioStream):
	_current_sfx += 1
	if _current_sfx >= pool_size: _current_sfx = 0
	_audioplayers_sfx[_current_sfx].stream = audio
	_audioplayers_sfx[_current_sfx].play()
