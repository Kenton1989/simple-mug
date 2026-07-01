extends Node

func load_chart_json(chart_file_json: JSON) -> ChartModel:
	var json_obj = chart_file_json.data

	if json_obj == null:
		return null
	
	var json_dict := json_obj as Dictionary
	if json_dict == null:
		return null

	var res := ChartModel.new()

	res.audio_filename = json_dict["audio_filename"]
	res.title = json_dict["title"]
	res.artist = json_dict["artist"]
	res.background_file = json_dict["background_file"]
	res.bpm = json_dict["bpm"]
	res.col_count = json_dict["col_count"]
	res.hit_notes = []
	for n in json_dict["hit_notes"]:
		var note := _load_note(n)
		if note != null:
			res.hit_notes.append(note)

	return res

func _load_note(value: Variant) -> NoteModel:
	var dict := value as Dictionary
	if dict == null:
		return null
	var res := NoteModel.new()
	res.ts = dict["ts"]
	res.col = dict["col"]
	return res
