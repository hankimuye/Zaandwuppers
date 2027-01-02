extends RefCounted
## Four three-bit choices travel as one unsigned 16-bit value. Keep the
## indices stable across the menu, saved preferences and LAN protocol.
enum { HAT, SKIN, SHIRT, LOWER }
const SKINS := [Color("ffdbb9"), Color("efb083"), Color("d98c5d"), Color("ad663f"),
		Color("7d462d"), Color("502d24"), Color("589be9"), Color("37bcb3")]
const OPTIONS := [
	["No hat", "Viltjen", "Zuidwester", "Tasselled cap", "Lace bonnet"],
	["Pearl", "Peach", "Amber", "Copper", "Umber", "Walnut", "Sea blue", "Turquoise"],
	["Red stripe", "Blue stripe", "Teal stripe", "Fisherman’s knit", "Sunday jacket",
			"Blue brocade", "Berry brocade", "Green brocade"],
	["Navy breeches", "Sand breeches", "Blue boezel", "Red boezel", "Checked boezel"],
]


static func defaults(hero: int) -> int:
	return pack(2, 1, 0, 0) if hero == 0 else pack(4, 0, 5, 2)


static func pack(hat: int, skin: int, shirt: int, lower: int) -> int:
	return hat | (skin << 3) | (shirt << 6) | (lower << 9)


static func choice(code: int, part: int) -> int:
	return (code >> (3 * part)) & 7


static func valid(code: int) -> bool:
	if code < 0 or code >= 4096:
		return false
	for part in OPTIONS.size():
		if choice(code, part) >= OPTIONS[part].size():
			return false
	return true


static func cycle(code: int, part: int, step: int) -> int:
	var value := wrapi(choice(code, part) + step, 0, OPTIONS[part].size())
	var shift := 3 * part
	return (code & ~(7 << shift)) | (value << shift)
