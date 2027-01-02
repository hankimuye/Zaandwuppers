extends RefCounted
## A self-contained update fits in one ENet packet even with eight players.
## Write IDs as integers so the high bits of a random peer ID survive.
const Outfit := preload("outfit.gd")
const RELOAD_HZ := 60.0
const BYTES := [&"slot", &"owned", &"water"]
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
		# The top byte holds the remaining rifle cycle in 60 Hz ticks, even
		# while the shooter carries another gun. Each update stands alone.
		var ticks := clampi(roundi(p.rifle_reload * RELOAD_HZ), 0, 255)
		stream.put_u32(p.outfit | (p.hero << 19) | (p.colour << 20)
				| (int(p.grounded) << 23) | (ticks << 24))
		for field in BYTES:
			stream.put_u8(p[field])
		# Soak (3 bits), shield (2) and three distinct water flags share one byte.
		# The timers count whole seconds, each in the range 0–15.
		stream.put_u8(p.soak | p.shield << 3 | int(p.swimming) << 5 |
				int(p.underwater) << 6 | int(p.submerged) << 7)
		stream.put_u8(p.air | p.double_time << 4)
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
		var look := stream.get_u32()
		p.outfit = look & Outfit.CODE_MASK
		p.hero = (look >> 19) & 1
		p.colour = (look >> 20) & 7
		p.grounded = (look & (1 << 23)) != 0
		p.rifle_reload = (look >> 24) / RELOAD_HZ
		for field in BYTES:
			p[field] = stream.get_u8()
		var status := stream.get_u8()
		p.soak = status & 7
		p.shield = (status >> 3) & 3
		p.swimming = (status & 32) != 0
		p.underwater = (status & 64) != 0
		p.submerged = (status & 128) != 0
		var timers := stream.get_u8()
		p.air = timers & 15
		p.double_time = timers >> 4
		for field in FLOATS:
			p[field] = stream.get_float()
		p.pos = Vector3(stream.get_float(), stream.get_float(), stream.get_float())
		p.aim = Vector2(stream.get_float(), stream.get_float())
		p.tip = Vector3(stream.get_float(), stream.get_float(), stream.get_float())
		players[id] = p
	return players
