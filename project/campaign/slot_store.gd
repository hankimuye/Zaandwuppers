extends RefCounted
## Only the application accepts world identity, content locks and domain state.
## The store orders intact envelopes and never substitutes an older compatible world.

const ROOT := "user://adventures/"
const SLOTS := ["save_a.json", "save_b.json"]
const MAX_BYTES := 32 * 1024 * 1024
const MAX_GENERATION := 9223372036854775807
const SCHEMA := 1
static var _writer := Mutex.new()

static func valid_id(id: String) -> bool:
	if id.length() != 32:
		return false
	for c in id:
		if not c in "0123456789abcdef":
			return false
	return true

func list_ids() -> PackedStringArray:
	var ids := PackedStringArray()
	var parent := DirAccess.open("user://")
	if parent == null or parent.is_link("adventures"):
		return ids
	var root := DirAccess.open(ROOT)
	if root != null:
		for id in root.get_directories():
			if not valid_id(id) or root.is_link(id):
				continue
			# A failed first write can leave just the staging file.
			var folder := DirAccess.open(ROOT + id)
			if folder != null:
				var files := folder.get_files()
				if SLOTS[0] in files or SLOTS[1] in files:
					ids.append(id)
	ids.sort()
	return ids

func read_save(id: String) -> Dictionary:
	var error := _directory_error(id, false)
	if error != "":
		return _failure(error)
	var result := _select(id)
	result.erase("target")
	return result

func delete_save(id: String, generation: int, digest: String) -> String:
	if not _writer.try_lock():
		return "SAVE_BUSY"
	var error := _delete(id, generation, digest)
	_writer.unlock()
	return error

func _delete(id: String, generation: int, digest: String) -> String:
	var error := _directory_error(id, false)
	if error != "":
		return error
	var current := _select(id)
	if current.error != "":
		return current.error
	if generation != current.generation or digest != current.digest:
		return "SAVE_STALE"
	# Delete the backup first so failure leaves the newest checkpoint intact.
	# Only the two owned files are eligible. Never recurse into this directory.
	var path := ROOT + id + "/"
	var folder := DirAccess.open(path)
	if not folder:
		return "SAVE_DIRECTORY"
	var backup: String = current.target
	for name in [backup, SLOTS[1 - SLOTS.find(backup)]]:
		if folder.file_exists(name) and folder.remove(name) != OK:
			return "SAVE_DELETE"
	if folder.get_files().is_empty() and folder.get_directories().is_empty():
		DirAccess.remove_absolute(path)
	return ""

func write_save(id: String, payload: Dictionary, expected_generation: int = 0,
		expected_digest: String = "") -> Dictionary:
	if not valid_id(id) or payload.get("adventure_id") != id:
		return _failure("SAVE_ID")
	if payload.has("generation") or payload.has("schema_version"):
		return _failure("SAVE_RESERVED_FIELD")
	if not _writer.try_lock():
		return _failure("SAVE_BUSY")
	var result := _write(id, payload, expected_generation, expected_digest)
	_writer.unlock()
	return result

func _write(id: String, payload: Dictionary, expected: int, digest: String) -> Dictionary:
	var error := _directory_error(id, true)
	if error != "":
		return _failure(error)
	var prior := _select(id)
	if not prior.error in ["", "SAVE_MISSING"]:
		return prior
	if prior.generation != expected or (digest != "" and prior.digest != digest):
		return _failure("SAVE_STALE")
	if expected == MAX_GENERATION:
		return _failure("SAVE_GENERATION_LIMIT")

	var body := payload.duplicate()
	body.schema_version = SCHEMA
	body.generation = str(expected + 1)
	var content := JSON.stringify(body, "", true, true)
	var bytes := JSON.stringify({
		"schema_version": SCHEMA, "generation": body.generation,
		"payload": content, "sha256": content.sha256_text()
	}).to_utf8_buffer()
	if bytes.size() > MAX_BYTES:
		return _failure("SAVE_SIZE")

	var target: String = ROOT + id + "/" + prior.target
	var temp := target + "." + Crypto.new().generate_random_bytes(8).hex_encode() + ".tmp"
	error = _stage(temp, bytes)
	if error == "":
		var staged := _read(temp, id, bytes)
		if staged.error != "" or staged.payload != payload:
			error = "SAVE_STAGE_VERIFY"
	if error == "" and DirAccess.rename_absolute(temp, target) != OK:
		error = "SAVE_RENAME"
	if error != "":
		# A handled retry must not accumulate partial files. Never remove
		# another attempt's temporary file, including crash evidence.
		if FileAccess.file_exists(temp):
			DirAccess.remove_absolute(temp)
		return _failure(error)
	var committed := _read(target, id, bytes)
	if committed.error != "":
		return _failure("SAVE_FINAL_VERIFY")
	committed.recovered = prior.recovered
	return committed

func _stage(path: String, bytes: PackedByteArray) -> String:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return "SAVE_OPEN"
	var complete := file.store_buffer(bytes)
	file.flush()
	var error := file.get_error()
	file.close()
	return "" if complete and error == OK else "SAVE_WRITE"

func _directory_error(id: String, create: bool) -> String:
	if not valid_id(id):
		return "SAVE_ID"
	var parent := DirAccess.open("user://")
	for folder in ["adventures", id]:
		if parent == null or parent.is_link(folder) or parent.file_exists(folder):
			return "SAVE_DIRECTORY"
		if not parent.dir_exists(folder):
			if not create:
				return "SAVE_MISSING"
			if parent.make_dir(folder) != OK:
				return "SAVE_DIRECTORY"
		if parent.change_dir(folder) != OK:
			return "SAVE_DIRECTORY"
	return ""

func _select(id: String) -> Dictionary:
	var path := ROOT + id + "/"
	var folder := DirAccess.open(path)
	if folder == null:
		return _failure("SAVE_DIRECTORY")
	var best := _failure("SAVE_MISSING")
	var damaged := false
	var files := folder.get_files()
	for i in SLOTS.size():
		var name: String = SLOTS[i]
		if folder.is_link(name) or folder.dir_exists(name):
			return _failure("SAVE_SLOT_PATH")
		if not name in files and not folder.file_exists(name):
			continue
		var candidate := _read(path + name, id)
		if candidate.error == "SAVE_DAMAGED":
			damaged = true
			continue
		if candidate.error != "":
			return candidate
		if candidate.generation == best.generation and candidate.digest != best.digest:
			return _failure("SAVE_CONFLICT")
		if candidate.generation > best.generation:
			best = candidate
			best.target = SLOTS[1 - i]
	if best.error == "SAVE_MISSING":
		if damaged:
			return _failure("SAVE_DAMAGED")
		best.target = SLOTS[0]
	best.recovered = damaged
	return best

func _read(path: String, id: String, expected: PackedByteArray = []) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return _failure("SAVE_READ")
	var size := file.get_length()
	if size > MAX_BYTES:
		file.close()
		return _failure("SAVE_SIZE")
	var bytes := file.get_buffer(size)
	file.close()
	if bytes.size() != size or (not expected.is_empty() and expected != bytes):
		return _failure("SAVE_READ")
	var source := bytes.get_string_from_utf8()
	if source.to_utf8_buffer() != bytes:
		return _failure("SAVE_DAMAGED")
	var envelope := _object(source)
	if not envelope.get("payload") is String or not envelope.get("sha256") is String:
		return _failure("SAVE_DAMAGED")
	if envelope.payload.sha256_text() != envelope.sha256:
		return _failure("SAVE_DAMAGED")
	var body := _object(envelope.payload)
	# Godot's JSON parser represents numbers as floats. Generations stay strings
	# until their canonical spelling and signed 64-bit range have been checked.
	# A damaged outer version must never make an intact newer payload replaceable.
	if body.get("schema_version") is float and body.schema_version != SCHEMA:
		return _failure("SAVE_UNSUPPORTED")
	if not envelope.get("schema_version") is float or not envelope.get("generation") is String:
		return _failure("SAVE_DAMAGED")
	if not body.get("schema_version") is float:
		return _failure("SAVE_UNSUPPORTED" if envelope.schema_version > SCHEMA else "SAVE_DAMAGED")
	if envelope.schema_version != body.schema_version:
		return _failure("SAVE_DAMAGED")
	var counter: String = envelope.generation
	if envelope.size() != 4 or not body.get("generation") is String or counter != body.generation or not counter.is_valid_int():
		return _failure("SAVE_DAMAGED")
	if counter.length() > 19 or (counter.length() == 19 and counter > str(MAX_GENERATION)):
		return _failure("SAVE_DAMAGED")
	var generation := counter.to_int()
	if generation < 1 or str(generation) != counter:
		return _failure("SAVE_DAMAGED")
	if not body.get("adventure_id") is String or body.adventure_id != id:
		return _failure("SAVE_ID")
	body.erase("generation")
	body.erase("schema_version")
	# Keep the time with its validated copy. Generation alone decides which
	# copy wins, even if an older file was touched more recently.
	return {"error": "", "generation": generation, "digest": envelope.sha256,
			"payload": body, "recovered": false, "modified_time": FileAccess.get_modified_time(path)}

static func _object(source: String) -> Dictionary:
	var parser := JSON.new()
	if parser.parse(source) == OK and parser.data is Dictionary:
		return parser.data
	return {}

static func _failure(error: String) -> Dictionary:
	return {"error": error, "generation": 0, "digest": "", "payload": {}, "recovered": false, "modified_time": 0}
