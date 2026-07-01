extends Node2D
class_name NoteTrack

const FALLING_NOTE = preload("uid://bv7sopruik5gs")

@export var notes_to_play: Array[NoteModel] = []
@export var note_speed: float = 200
@export var playing: bool = false
@export var note_lifetime_buffer_ms: int = 1000

@onready var judge_area_collision_shape: CollisionShape2D = $JudgeArea/JudgeAreaCollisionShape
@onready var note_container: Node2D = $NoteContainer

var _start_y: float = 0
var _final_y: float = 1
var _timestamp: float = 0
var _note_lifetime_ms: int = 1
var _sorted_notes: Array[NoteModel] = []
var _last_created_note_i: int = -1

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var judge_area_shape = judge_area_collision_shape.shape as RectangleShape2D

	_final_y = judge_area_collision_shape.position.y - judge_area_shape.size.y / 2
	_note_lifetime_ms = int((_final_y - _start_y) / note_speed * 1000) + note_lifetime_buffer_ms

	set_notes_to_play(notes_to_play)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if not playing:
		return

	_timestamp += delta
	var notes = _get_notes_to_create(_timestamp)
	for n in notes:
		_create_note(n)

func set_notes_to_play(notes: Array[NoteModel]):
	if notes_to_play == notes and _sorted_notes.size() == notes_to_play.size():
		return

	notes_to_play = notes
	_sorted_notes = notes_to_play.duplicate()
	_sorted_notes.sort_custom(_compare_ts)

func play():
	playing = true
	_last_created_note_i = -1
	_timestamp = 0

func _compare_ts(a: NoteModel, b: NoteModel) -> bool:
	return a.ts < b.ts

func _get_notes_to_create(timestamp: float) -> Array[NoteModel]:
	var res: Array[NoteModel] = []
	var note_birth_time_ms_max := int(timestamp * 1000)
	var note_finish_time_ms_max := note_birth_time_ms_max + _note_lifetime_ms
	for i in range(_last_created_note_i + 1, _sorted_notes.size()):
		var note = _sorted_notes[i]
		if note.ts < note_finish_time_ms_max:
			res.append(note)
			_last_created_note_i = i
	return res
	

func _create_note(note: NoteModel):
	var child = FALLING_NOTE.instantiate() as FallingNote
	if child == null:
		return false
	
	var init_y = _final_y - note_speed * (note.ts/1000.0 - _timestamp)
	child.position.y = init_y
	child.speed = note_speed
	child.final_y = _final_y
	note_container.add_child(child)
