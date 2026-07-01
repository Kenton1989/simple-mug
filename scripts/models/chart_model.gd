extends Resource
class_name ChartModel

@export var audio_filename: String
@export var title: String
@export var artist: String
@export var background_file: String
@export var bpm: float = 120
@export var col_count: int = 4
@export var hit_notes: Array[NoteModel] = []
