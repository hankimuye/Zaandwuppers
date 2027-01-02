extends RefCounted
## Small, repeating cloth tiles. All players and the preview share the same
## filtered materials. One U spans the torso or the front of the boezel.
const IVORY := Color("fff5e4")
const ROYAL := Color("30458a")
const SCARLET := Color("c31b39")
const INK := Color("142440")
const SHIRTS := [Color("c60f36"), IVORY, Color("086060"), Color("183158"),
		Color("111c35"), Color("2256b7"), Color("c30662"), Color("0d513e")]
static var _shirts := {}
static var _aprons := {}


static func swatch(index: int) -> Color:
	return SHIRTS[index]


static func shirt(index: int) -> StandardMaterial3D:
	if not _shirts.has(index):
		var base := swatch(index)
		match index:
			0, 1, 2:
				var band := ROYAL if index == 1 else IVORY
				_shirts[index] = _cloth(_stripes(base, band, INK, false), 28, 26)
			3:
				_shirts[index] = _cloth(_cables(base), 18, 4)
			4:
				_shirts[index] = _cloth(_plain(base), 64, 15)
			5, 6, 7:
				var silk: Color = [Color("bbcffa"), Color("ffdca0"), Color("dbb974")][index - 5]
				var repeats: int = [14, 8, 10][index - 5]
				_shirts[index] = _cloth(_damask(base, silk), repeats, repeats * 0.23)
	return _shirts[index]


static func apron(index: int) -> StandardMaterial3D:
	if not _aprons.has(index):
		match index:
			2, 3:
				var main := ROYAL if index == 2 else SCARLET
				var fine := SCARLET if index == 2 else ROYAL
				_aprons[index] = _cloth(_stripes(IVORY, main, fine, true), 18, 48)
			4:
				_aprons[index] = _cloth(_gingham(), 20, 13)
	return _aprons[index]


static func _cloth(tile: Image, across: float, down: float) -> StandardMaterial3D:
	# A faint diagonal twill disappears into the mip levels at distance.
	for y in tile.get_height():
		for x in range(y % 4, tile.get_width(), 4):
			tile.set_pixel(x, y, tile.get_pixel(x, y).darkened(0.084))
	tile.generate_mipmaps()
	var cloth := StandardMaterial3D.new()
	cloth.albedo_texture = ImageTexture.create_from_image(tile)
	cloth.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	cloth.uv1_scale = Vector3(across, down, 1)
	cloth.roughness = 0.94
	return cloth


static func _plain(dye: Color) -> Image:
	var tile := Image.create_empty(16, 16, false, Image.FORMAT_RGB8)
	tile.fill(dye)
	return tile


static func _stripes(base: Color, band: Color, fine: Color, boezel: bool) -> Image:
	var tile := Image.create_empty(64, 16, false, Image.FORMAT_RGB8)
	tile.fill(base)
	# Broad stripe alternating with two pinstripes. The shirt has a navy
	# core in the broad stripe. The boezel edges each fine stripe in ink.
	tile.fill_rect(Rect2i(8, 0, 16, 16), band)
	if boezel:
		for x in [41, 50]:
			tile.fill_rect(Rect2i(x, 0, 5, 16), INK)
			tile.fill_rect(Rect2i(x + 1, 0, 3, 16), fine)
	else:
		tile.fill_rect(Rect2i(14, 0, 4, 16), fine)
		for x in [45, 50]:
			tile.fill_rect(Rect2i(x, 0, 2, 16), band)
	return tile


static func _gingham() -> Image:
	var tile := _plain(IVORY)
	for y in 16:
		for x in 16:
			tile.set_pixel(x, y, IVORY.lerp(ROYAL, 0.5 * (int(x < 8) + int(y < 8))))
	return tile


static func _cables(base: Color) -> Image:
	var tile := Image.create_empty(64, 64, false, Image.FORMAT_RGB8)
	for y in 64:
		var twist := TAU * y / 64
		for x in 64:
			var u := x - 31.5
			var shade := 0.82 + 0.18 * cos(PI * (absf(u) - 25.0) / 4.0)
			# Pass one strand over the other at each crossing.
			for side in [-1, 1]:
				var offset: float = (u - side * signf(cos(twist)) * sin(twist) * 11.0) / 9.0
				if absf(offset) < 1:
					var stitch := cos((y + absf(offset) * 3.0) * PI / 4)
					shade = 0.56 + 0.81 * sqrt(1.0 - offset * offset) + 0.11 * stitch
			tile.set_pixel(x, y, base * shade)
	return tile


# Pointed petals and leaves double as tapered thread strokes. Wrap both
# coordinates so the scrolling branches continue across tile boundaries.
static func _petal(tile: Image, start: Vector2, axis: Vector2, width: float, dye: Color) -> void:
	var normal := axis.orthogonal().normalized()
	var steps := ceili(axis.length() * 1.5)
	for i in steps:
		var t := float(i) / steps
		var radius := roundi(width * sin(t * PI))
		for j in range(-radius, radius + 1):
			var p := (start + t * axis + normal * j).round()
			tile.set_pixel(posmod(int(p.x), 128), posmod(int(p.y), 128), dye)


static func _damask(base: Color, silk: Color) -> Image:
	var tile := Image.create_empty(128, 128, false, Image.FORMAT_RGB8)
	tile.fill(base)
	var shadow := base.lerp(silk, 0.55)
	for centre in [Vector2(32, 32), Vector2(96, 96)]:
		for side in [-1, 1]:
			var stem: Vector2 = centre
			for i in 16:
				var angle := i * PI / 8.0
				var next: Vector2 = centre + Vector2(side * (32 - 24 * cos(angle)), -21 * sin(angle))
				_petal(tile, stem, next - stem, 1.1, shadow)
				stem = next
				if i in [3, 5, 7, 9, 11, 13]:
					var leaf := Vector2(side * 16, -10).rotated(side * (angle - 1.2))
					_petal(tile, stem, leaf, 4.1, silk)
					_petal(tile, stem, leaf * 0.79, 0.65, shadow)
			var bud: Vector2 = centre + Vector2(22 * side, 22)
			_petal(tile, centre, bud - centre, 1.0, shadow)
			for angle in [0.2, 0.9, 1.6]:
				_petal(tile, bud, Vector2(side * 12, 0).rotated(side * angle), 2.7, silk)
		for i in 10:
			var petal := Vector2.UP.rotated(i * TAU / 10)
			_petal(tile, centre, petal * (18 if i % 2 else 23), 3.1, silk)
			_petal(tile, centre, petal * 12, 1.6, shadow)
			_petal(tile, centre, petal * 5, 1.0, IVORY)
	return tile
