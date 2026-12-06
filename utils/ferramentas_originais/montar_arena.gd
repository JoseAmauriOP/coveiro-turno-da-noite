extends Node
## Monta cenas/arena.tscn a partir do MAPA abaixo, pintando os TileMapLayers
## com set_cells_terrain_connect() (o mesmo que o pincel de terreno do editor).
## ATENÇÃO: sobrescreve cenas/arena.tscn. Depois de montada, edite no editor.
## Uso: ./ferramentas/construir.sh --refazer-arena
##
## Legenda:  # muro   . grama   = caminho   P jogador   L lápide   T árvore seca

const MAPA := [
	"############################################",
	"####...............######...............####",
	"####....................................####",
	"#...........L..L..L..==..L..L..L...........#",
	"#.....T..............==....................#",
	"#....................==................T...#",
	"#........==========================........#",
	"#........=...........==...........=........#",
	"#........=...........==...........=..L..L..#",
	"#...##...=...###.....==.....###...=........#",
	"#...##...=...###.....==.....###...=........#",
	"#...##...=...###.....==.....###...=..L..L..#",
	"#........=.......T...==...........=........#",
	"#........=...........==...........=........#",
	"#..======================================..#",
	"#..======================================..#",
	"#........=...........P=...........=........#",
	"#....L.L.=...........==...T.......=........#",
	"#........=...###.....==.....###...=...##...#",
	"#........=...###.....==.....###...=...##...#",
	"#....L.L.=...###.....==.....###...=...##...#",
	"#........=...........==...........=........#",
	"#........=...........==...........=........#",
	"#........==========================........#",
	"#...T................==....................#",
	"#....................==..............T.....#",
	"#...........L..L..L..==..L..L..L...........#",
	"####....................................####",
	"####...............######...............####",
	"############################################",
]

const CENAS := {
	"P": "res://cenas/jogador.tscn",
	"L": "res://cenas/lapide.tscn",
	"T": "res://cenas/arvore.tscn",
}


func _ready() -> void:
	var tileset: TileSet = load("res://tileset/tileset.tres")
	var largura: int = MAPA[0].length()
	for linha in MAPA:
		assert(linha.length() == largura, "linha com tamanho errado: " + linha)

	var raiz := Node2D.new()
	raiz.name = "Arena"
	raiz.set_script(load("res://scripts/arena.gd"))

	var noite := CanvasModulate.new()
	noite.name = "Noite"
	noite.color = Color(0.5, 0.5, 0.72)
	_add(raiz, noite)

	var chao := _camada(raiz, "Chao", tileset)
	var caminho := _camada(raiz, "Caminho", tileset)
	var muro := _camada(raiz, "Muro", tileset)

	var celulas_muro: Array[Vector2i] = []
	var celulas_caminho: Array[Vector2i] = []
	# Uma volta extra de muro fora do mapa, pra borda não ficar "aberta".
	for y in range(-1, MAPA.size() + 1):
		for x in range(-1, largura + 1):
			var ch := "#"
			if y >= 0 and y < MAPA.size() and x >= 0 and x < largura:
				ch = MAPA[y][x]
				chao.set_cell(Vector2i(x, y), 0, Vector2i(posmod(x, 4), posmod(y, 4)))
			if ch == "#": celulas_muro.append(Vector2i(x, y))
			elif ch == "=" or ch == "P": celulas_caminho.append(Vector2i(x, y))
	muro.set_cells_terrain_connect(celulas_muro, 0, 0)
	caminho.set_cells_terrain_connect(celulas_caminho, 0, 1)

	var entidades := Node2D.new()
	entidades.name = "Entidades"
	entidades.y_sort_enabled = true
	_add(raiz, entidades)
	var contagem := {}
	for y in MAPA.size():
		for x in largura:
			var ch: String = MAPA[y][x]
			if not CENAS.has(ch):
				continue
			var no := (load(CENAS[ch]) as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
			contagem[no.name] = contagem.get(no.name, 0) + 1
			if ch != "P":
				no.name = "%s%d" % [no.name, contagem[no.name]]
			no.position = Vector2(x * 32 + 16, y * 32 + 24)
			_add(entidades, no, raiz)
	entidades.move_child(entidades.get_node("Jogador"), 0)

	var diretor := Node.new()
	diretor.name = "Diretor"
	diretor.set_script(load("res://scripts/diretor.gd"))
	diretor.zumbi = load("res://cenas/inimigos/zumbi.tscn")
	diretor.morcego = load("res://cenas/inimigos/morcego.tscn")
	diretor.esqueleto = load("res://cenas/inimigos/esqueleto.tscn")
	diretor.zumbi_grande = load("res://cenas/inimigos/zumbi_grande.tscn")
	diretor.ceifador = load("res://cenas/inimigos/ceifador.tscn")
	diretor.marcador = load("res://arte/marcador.png")
	diretor.muro = muro
	_add(raiz, diretor)

	var musica := AudioStreamPlayer.new()
	musica.name = "Musica"
	musica.stream = load("res://audio/musica.wav")
	musica.volume_db = -8.0
	_add(raiz, musica)

	_add(raiz, (load("res://cenas/hud.tscn") as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE))
	_add(raiz, (load("res://cenas/tela_nivel.tscn") as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE))

	var pacote := PackedScene.new()
	print("pack: ", error_string(pacote.pack(raiz)))
	print("save: ", error_string(ResourceSaver.save(pacote, "res://cenas/arena.tscn")))
	print("muro: %d células, caminho: %d, objetos: %s" % [muro.get_used_cells().size(), caminho.get_used_cells().size(), contagem])
	raiz.free()
	get_tree().quit()


func _camada(raiz: Node, nome: String, tileset: TileSet) -> TileMapLayer:
	var c := TileMapLayer.new()
	c.name = nome
	c.tile_set = tileset
	_add(raiz, c)
	return c


func _add(pai: Node, filho: Node, dono: Node = null) -> void:
	pai.add_child(filho)
	filho.owner = dono if dono else pai
