extends Node2D
class_name ChartPlay

@export var chart_file_json: JSON

@onready var start_button: Button = $StartButton
@onready var music_audio: AudioStreamPlayer2D = $MusicAudio
@onready var note_tracks: Node = $NoteTracks

var _chart: ChartModel
var _tracks: Array[NoteTrack] = []
var _track_notes: Array[Array] = []

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	start_button.pressed.connect(_handle_start)

	if chart_file_json != null:
		_chart = DataLoader.load_chart_json(chart_file_json)
		_setup_track_notes(_chart)
	else:
		push_warning('missing chart file')
	

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _handle_start():
	if _chart == null:
		return
	
	if music_audio.playing:
		return

	music_audio.play()
	for t in _tracks:
		t.play()
	
func _setup_track_notes(chart: ChartModel):
	_track_notes = []
	for i in range(chart.col_count):
		_track_notes.append([] as Array[NoteModel])
	
	for n in chart.hit_notes:
		if n.col < _track_notes.size():
			_track_notes[n.col].append(n)
	
	_tracks = []
	for n in note_tracks.get_children():
		if is_instance_of(n, NoteTrack):
			_tracks.append(n)

	for i in range(min(_track_notes.size(), _tracks.size())):
		var notes := _track_notes[i]
		_tracks[i].set_notes_to_play(notes)
