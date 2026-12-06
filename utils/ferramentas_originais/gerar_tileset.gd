extends SceneTree
## Gera o TileSet com TERRENOS (o "Auto TileSet" do Godot 4).
##
## Fase 1 (--atlas): monta as imagens dos atlas a partir das texturas
##   arte/textura_muro.png e arte/textura_caminho.png -> 47 peças "blob"
##   (todas as combinações de bordas e cantos), e copia textura_chao.png.
## Fase 2 (--tres): cria tileset/tileset.tres com física, oclusão de luz
##   e os bits de terreno de cada peça. Precisa rodar DEPOIS do --import.

const T := 32          # tamanho do tile
const MARGEM := 5      # quanto a borda do muro "recua" quando não tem vizinho
const COLUNAS := 8

# Bits: N, NE, L, SE, S, SO, O, NO
const N := 1; const NE := 2; const L := 4; const SE := 8
const S := 16; const SO := 32; const O := 64; const NO := 128


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if "--atlas" in args:
		_gerar_atlas("textura_muro.png", "muro_atlas.png", true)
		_gerar_atlas("textura_caminho.png", "caminho_atlas.png", false)
		var chao := Image.load_from_file(ProjectSettings.globalize_path("res://arte/textura_chao.png"))
		chao.resize(128, 128, Image.INTERPOLATE_NEAREST)
		chao.save_png(ProjectSettings.globalize_path("res://arte/tiles/chao_atlas.png"))
		print("Atlas gerados.")
	if "--tres" in args:
		_gerar_tres()
	quit()


## As 47 máscaras válidas: um canto só conta se os dois lados vizinhos existem.
static func mascaras() -> Array[int]:
	var lista: Array[int] = []
	for m in 256:
		if m & NE and not (m & N and m & L): continue
		if m & SE and not (m & S and m & L): continue
		if m & SO and not (m & S and m & O): continue
		if m & NO and not (m & N and m & O): continue
		lista.append(m)
	return lista


## O pixel (x, y) da peça com máscara m está "dentro" do terreno?
func _dentro(m: int, x: int, y: int) -> bool:
	var a := MARGEM; var b := T - MARGEM
	var cx := 0 if x < a else (2 if x >= b else 1)
	var cy := 0 if y < a else (2 if y >= b else 1)
	match [cx, cy]:
		[1, 1]:
			# arredonda cantos externos
			var r := 4
			for canto in [[N | O, a + r, a + r, x < a + r and y < a + r], [N | L, b - r, a + r, x >= b - r and y < a + r],
					[S | O, a + r, b - r, x < a + r and y >= b - r], [S | L, b - r, b - r, x >= b - r and y >= b - r]]:
				if canto[3] and (m & canto[0]) == 0:
					if Vector2(x + 0.5 - canto[1], y + 0.5 - canto[2]).length() > r:
						return false
			return true
		[1, 0]: return m & N != 0
		[1, 2]: return m & S != 0
		[0, 1]: return m & O != 0
		[2, 1]: return m & L != 0
		[2, 0]: return m & NE != 0
		[0, 0]: return m & NO != 0
		[2, 2]: return m & SE != 0
		[0, 2]: return m & SO != 0
	return false


func _dentro_ext(m: int, x: int, y: int) -> bool:
	# Fora da peça: considera "dentro" se aquele lado está conectado.
	if x < 0: return m & O != 0
	if x >= T: return m & L != 0
	if y < 0: return m & N != 0
	if y >= T: return m & S != 0
	return _dentro(m, x, y)


func _gerar_atlas(textura: String, saida: String, com_sombra: bool) -> void:
	var tex := Image.load_from_file(ProjectSettings.globalize_path("res://arte/" + textura))
	tex.convert(Image.FORMAT_RGBA8)
	tex.resize(T, T, Image.INTERPOLATE_LANCZOS)
	var lista := mascaras()
	var linhas := ceili(lista.size() / float(COLUNAS))
	var img := Image.create_empty(COLUNAS * T, linhas * T, false, Image.FORMAT_RGBA8)
	for i in lista.size():
		var m: int = lista[i]
		var ox := (i % COLUNAS) * T; var oy := (i / COLUNAS) * T
		for y in T:
			for x in T:
				var cor := Color(0, 0, 0, 0)
				if _dentro(m, x, y):
					cor = tex.get_pixel(x, y)
					# contorno escuro de 2px nas bordas abertas
					var borda := 99
					for d in [1, 2]:
						for v in [Vector2i(d, 0), Vector2i(-d, 0), Vector2i(0, d), Vector2i(0, -d)]:
							if not _dentro_ext(m, x + v.x, y + v.y):
								borda = mini(borda, d)
					if borda == 1: cor = cor.darkened(0.55 if com_sombra else 0.25)
					elif borda == 2: cor = cor.darkened(0.25 if com_sombra else 0.1)
					elif com_sombra and not _dentro_ext(m, x, y - 3):
						cor = cor.lightened(0.15)  # luz no topo da moita
				elif com_sombra and _dentro_ext(m, x, y - 3):
					cor = Color(0, 0, 0, 0.35)  # sombra no chão
				img.set_pixel(ox + x, oy + y, cor)
	img.save_png(ProjectSettings.globalize_path("res://arte/tiles/" + saida))


func _gerar_tres() -> void:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(T, T)
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(0, 1)   # camada "mundo"
	ts.set_physics_layer_collision_mask(0, 0)
	ts.add_occlusion_layer()                     # muro bloqueia a luz
	ts.add_terrain_set()
	ts.set_terrain_set_mode(0, TileSet.TERRAIN_MODE_MATCH_CORNERS_AND_SIDES)
	ts.add_terrain(0); ts.set_terrain_name(0, 0, "Muro"); ts.set_terrain_color(0, 0, Color(0.5, 0.5, 0.6))
	ts.add_terrain(0); ts.set_terrain_name(0, 1, "Caminho"); ts.set_terrain_color(0, 1, Color(0.8, 0.6, 0.3))

	# Fonte 0: chão (4x4 peças cortadas de uma textura contínua)
	var chao := TileSetAtlasSource.new()
	chao.resource_name = "Chao"
	chao.texture = load("res://arte/tiles/chao_atlas.png")
	chao.texture_region_size = Vector2i(T, T)
	ts.add_source(chao, 0)
	for y in 4:
		for x in 4:
			chao.create_tile(Vector2i(x, y))

	_fonte_terreno(ts, 1, "Muro", "res://arte/tiles/muro_atlas.png", 0, true)
	_fonte_terreno(ts, 2, "Caminho", "res://arte/tiles/caminho_atlas.png", 1, false)
	var erro := ResourceSaver.save(ts, "res://tileset/tileset.tres")
	print("tileset.tres salvo: ", error_string(erro))


func _fonte_terreno(ts: TileSet, id: int, nome: String, textura: String, terreno: int, solido: bool) -> void:
	var fonte := TileSetAtlasSource.new()
	fonte.resource_name = nome
	fonte.texture = load(textura)
	fonte.texture_region_size = Vector2i(T, T)
	ts.add_source(fonte, id)
	var bits := {
		N: TileSet.CELL_NEIGHBOR_TOP_SIDE, NE: TileSet.CELL_NEIGHBOR_TOP_RIGHT_CORNER,
		L: TileSet.CELL_NEIGHBOR_RIGHT_SIDE, SE: TileSet.CELL_NEIGHBOR_BOTTOM_RIGHT_CORNER,
		S: TileSet.CELL_NEIGHBOR_BOTTOM_SIDE, SO: TileSet.CELL_NEIGHBOR_BOTTOM_LEFT_CORNER,
		O: TileSet.CELL_NEIGHBOR_LEFT_SIDE, NO: TileSet.CELL_NEIGHBOR_TOP_LEFT_CORNER,
	}
	var lista := mascaras()
	for i in lista.size():
		var m: int = lista[i]
		var coords := Vector2i(i % COLUNAS, i / COLUNAS)
		fonte.create_tile(coords)
		var td := fonte.get_tile_data(coords, 0)
		td.terrain_set = 0
		td.terrain = terreno
		for bit in bits:
			if m & bit:
				td.set_terrain_peering_bit(bits[bit], terreno)
		if solido:
			var h := T / 2.0; var r := float(MARGEM)
			var esq := -h if m & O else -h + r
			var dir := h if m & L else h - r
			var cima := -h if m & N else -h + r
			var baixo := h if m & S else h - r
			td.add_collision_polygon(0)
			td.set_collision_polygon_points(0, 0, PackedVector2Array([
				Vector2(esq, cima), Vector2(dir, cima), Vector2(dir, baixo), Vector2(esq, baixo)]))
			# Oclusor menor que a peça: a borda da moita ainda recebe luz.
			var oc := OccluderPolygon2D.new()
			var e := 8.0
			oc.polygon = PackedVector2Array([Vector2(esq + e, cima + e), Vector2(dir - e, cima + e),
				Vector2(dir - e, baixo - e), Vector2(esq + e, baixo - e)])
			td.add_occluder_polygon(0)
			td.set_occluder_polygon(0, 0, oc)
