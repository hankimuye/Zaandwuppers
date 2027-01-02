extends RefCounted
## A self-contained update fits in one ENet packet even with eight players.
## Write IDs as integers so the high bits of a random peer ID survive.
const BYTES := [&"hero", &"colour", &"slot", &"owned", &"water", &"soak"]
const FLOATS := [&"eye", &"protection", &"respawn", &"dip"]


static func encode(players: Dictionary) -> PackedByteArray:
	var stream := StreamPeerBuffer.new()
	stream.put_u8(players.size())
	for id: int in players:
		var p: Dictionary = players[id]
		stream.put_u32(id)
		stream.put_utf8_string(p.name)
		stream.put_u32(p.life)
		stream.put_u32(p.score)
		stream.put_u16(p.outfit)
		for field in BYTES:
			stream.put_u8(p[field])
		stream.put_u8(int(p.submerged))
		for field in FLOATS:
			stream.put_float(p[field])
		for value in [p.pos.x, p.pos.y, p.pos.z, p.aim.x, p.aim.y, p.tip.x, p.tip.y, p.tip.z]:
			stream.put_float(value)
	return stream.data_array


static func decode(buffer: PackedByteArray) -> Dictionary:
	var players := {}
	var stream := StreamPeerBuffer.new()
	stream.data_array = buffer
	for i in stream.get_u8():
		var id := stream.get_u32()
		var p := {"name": stream.get_utf8_string(), "life": stream.get_u32(), "score": stream.get_u32()}
		p.outfit = stream.get_u16()
		for field in BYTES:
			p[field] = stream.get_u8()
		p.submerged = stream.get_u8() == 1
		for field in FLOATS:
			p[field] = stream.get_float()
		p.pos = Vector3(stream.get_float(), stream.get_float(), stream.get_float())
		p.aim = Vector2(stream.get_float(), stream.get_float())
		p.tip = Vector3(stream.get_float(), stream.get_float(), stream.get_float())
		players[id] = p
	return players
