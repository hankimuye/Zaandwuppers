extends RefCounted
## Keep the original four 3-bit fields intact for existing outfit files.
## The jacket bit extends the shirt field without moving the lower garment.
enum { HAT, HAIR, COLOUR, SKIN, SHIRT, LOWER }
const SHIFTS := [0, 13, 15, 3, 6, 9]
const MASKS := [7, 3, 15, 7, 7, 7]
const JACKET_BIT := 1 << 12
const CODE_MASK := (1 << 19) - 1
const SKINS := [Color("ffdbb9"), Color("efb083"), Color("d98c5d"), Color("ad663f"),
		Color("7d462d"), Color("502d24"), Color("f4c9ac"), Color("39211c")]
const HAIR_COLOURS := [Color.TRANSPARENT, Color("211924"), Color("853b24"), Color("efb954"),
		Color("dd5927"), Color("c5c6cf"), Color("fa499d"), Color("1cb66c"), Color("513025")]
const OPTIONS := [
	["No hat", "Viltjen", "Zuidwester", "Tasselled cap", "Lace bonnet"],
	["Classic", "Short", "Long", "Twin plaits"],
	["Original", "Black", "Chestnut", "Blond", "Copper", "Silver", "Pink", "Green", "Brown"],
	["Pearl", "Peach", "Amber", "Copper", "Umber", "Walnut", "Sand", "Espresso"],
	["Red stripe", "Blue stripe", "Teal stripe", "Fisherman’s knit", "Sunday jacket",
			"Blue brocade", "Berry brocade", "Green brocade", "Orange oilskin", "Yellow oilskin"],
	["Navy breeches", "Sand breeches", "Blue boezel", "Red boezel", "Checked boezel",
			"Orange bibs", "Yellow bibs"],
]


static func defaults(hero: int) -> int:
	return pack(2, 1, 0, 0) if hero == 0 else pack(4, 0, 5, 2)


static func pack(hat: int, skin: int, shirt: int, lower: int, hair := 0, colour := 0) -> int:
	return hat | (skin << 3) | ((shirt & 7) << 6) | (lower << 9) | ((shirt >> 3) << 12) \
			| (hair << 13) | (colour << 15)


static func choice(code: int, part: int) -> int:
	var value: int = (code >> SHIFTS[part]) & MASKS[part]
	return value + 8 if part == SHIRT and code & JACKET_BIT else value


static func valid(code: int) -> bool:
	if code < 0 or code > CODE_MASK:
		return false
	for part in OPTIONS.size():
		if choice(code, part) >= OPTIONS[part].size():
			return false
	return true


static func cycle(code: int, part: int, step: int) -> int:
	var value := wrapi(choice(code, part) + step, 0, OPTIONS[part].size())
	if part == SHIRT:
		code = (code & ~JACKET_BIT) | ((value >> 3) << 12)
		value &= 7
	var shift: int = SHIFTS[part]
	return (code & ~(MASKS[part] << shift)) | (value << shift)
