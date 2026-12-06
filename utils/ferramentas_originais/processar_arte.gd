extends SceneTree
## Pega as imagens geradas por IA em arte/bruto/, remove o fundo verde
## (chroma key), recorta o espaço vazio e redimensiona para o tamanho do jogo.
## Uso: godot --headless --path . -s ferramentas/processar_arte.gd

# arquivo em arte/bruto -> [altura final em px (0 = textura), remover fundo?]
const ITENS := {
	"jogador.png": [34, true],
	"zumbi.png": [30, true],
	"zumbi_grande.png": [46, true],
	"morcego.png": [14, true],
	"esqueleto.png": [30, true],
	"ceifador.png": [64, true],
	"gema.png": [11, true],
	"vela.png": [12, true],
	"frasco.png": [11, true],
	"osso.png": [6, true],
	"foice.png": [14, true],
	"lapide.png": [22, true],
	"arvore.png": [48, true],
	"textura_chao.png": [128, false],
	"textura_caminho.png": [32, false],
	"textura_muro.png": [32, false],
	"capa.png": [360, false],
}


const EXTENSOES := ["png", "jpg", "jpeg", "webp"]


## Procura o arquivo com qualquer extensão de imagem (o Nano Banana salva .jpeg).
func _achar(nome: String) -> String:
	var base := ProjectSettings.globalize_path("res://arte/bruto/" + nome.get_basename())
	for ext in EXTENSOES:
		for variante in [ext, ext.to_upper()]:
			if FileAccess.file_exists(base + "." + variante):
				return base + "." + variante
	return ""


func _init() -> void:
	var processados := 0
	var faltando: Array[String] = []
	for nome in ITENS:
		var origem := _achar(nome)
		if origem.is_empty():
			faltando.append(nome.get_basename())
			continue
		processados += 1
		var img := Image.load_from_file(origem)
		img.convert(Image.FORMAT_RGBA8)
		var altura: int = ITENS[nome][0]
		if ITENS[nome][1]:
			_remover_verde(img)
			var uso := img.get_used_rect()
			img = img.get_region(uso)
			var largura := maxi(1, roundi(img.get_width() * altura / float(img.get_height())))
			img.resize(largura, altura, Image.INTERPOLATE_LANCZOS)
			_limpar_alfa(img)
		elif nome == "capa.png":
			img.resize(roundi(img.get_width() * altura / float(img.get_height())), altura, Image.INTERPOLATE_LANCZOS)
		else:
			# Recorta um quadrado do centro, reduz e deixa as bordas emendáveis.
			var padrao: bool = nome == "textura_muro.png"  # tijolos: as "faixas" são de propósito
			var lado := mini(img.get_width(), img.get_height())
			if padrao:
				lado = int(lado * 0.3)  # pega um pedaço: tijolos maiores na peça de 32 px
			img = img.get_region(Rect2i((img.get_width() - lado) / 2, (img.get_height() - lado) / 2, lado, lado))
			img.resize(altura, altura, Image.INTERPOLATE_LANCZOS)
			if not padrao:
				img = _tirar_faixas(_nivelar_luz(img))
			img = _tornar_emendavel(img)
		img.save_png(ProjectSettings.globalize_path("res://arte/" + nome))
		print("processado: ", origem.get_file(), " -> arte/", nome, " ", img.get_size())
	print("\n%d imagens processadas." % processados)
	if processados == 0:
		print("NENHUMA imagem encontrada em arte/bruto/. Confira os nomes (ex.: zumbi.jpeg).")
	if not faltando.is_empty():
		print("Usando arte provisória para: ", ", ".join(faltando))
	quit()


## Remove manchas grandes de claro/escuro (ex.: metade da imagem mais clara),
## mantendo só os detalhes pequenos: pixel - média da vizinhança + média geral.
func _nivelar_luz(img: Image) -> Image:
	var w := img.get_width()
	var h := img.get_height()
	var r := maxi(w / 6, 2)
	var media_geral := Color(0, 0, 0)
	for y in h:
		for x in w:
			media_geral += img.get_pixel(x, y)
	media_geral /= float(w * h)
	var out := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	for y in h:
		for x in w:
			var soma := Color(0, 0, 0)
			var n := 0
			for dy in range(-r, r + 1, 2):
				for dx in range(-r, r + 1, 2):
					soma += img.get_pixel(posmod(x + dx, w), posmod(y + dy, h))
					n += 1
			var c := img.get_pixel(x, y) - soma / float(n) + media_geral
			out.set_pixel(x, y, Color(clampf(c.r, 0, 1), clampf(c.g, 0, 1), clampf(c.b, 0, 1), 1.0))
	return out


## Corrige faixas: se uma coluna (ou linha) inteira é mais escura/clara
## que a média, compensa. Imagens de IA às vezes vêm com "emendas" escuras.
func _tirar_faixas(img: Image) -> Image:
	var w := img.get_width()
	var h := img.get_height()
	var out := img.duplicate()
	for passada in 2:
		var horizontal := passada == 0
		var n := w if horizontal else h
		var m := h if horizontal else w
		var medias: Array[Color] = []
		var geral := Color(0, 0, 0)
		for i in n:
			var soma := Color(0, 0, 0)
			for k in m:
				soma += out.get_pixel(i, k) if horizontal else out.get_pixel(k, i)
			medias.append(soma / float(m))
			geral += soma / float(m)
		geral /= float(n)
		for i in n:
			var ajuste := geral - medias[i]
			for k in m:
				var x: int = i if horizontal else k
				var y: int = k if horizontal else i
				var c: Color = out.get_pixel(x, y) + ajuste
				out.set_pixel(x, y, Color(clampf(c.r, 0, 1), clampf(c.g, 0, 1), clampf(c.b, 0, 1), 1.0))
	return out


## Deixa a textura "emendável": perto de cada borda, mistura o pixel com a
## textura deslocada em meia largura (cuja borda é contínua com a do outro lado).
## Uma passada na horizontal e outra na vertical. Assim o chão não fica listrado.
func _tornar_emendavel(img: Image) -> Image:
	return _emendar_eixo(_emendar_eixo(img, true), false)


func _emendar_eixo(img: Image, horizontal: bool) -> Image:
	var w := img.get_width()
	var h := img.get_height()
	var out := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	for y in h:
		for x in w:
			var pos := x if horizontal else y
			var tam := w if horizontal else h
			var deslocado := img.get_pixel((x + w / 2) % w, y) if horizontal else img.get_pixel(x, (y + h / 2) % h)
			# 0 no meio da imagem, 1 na borda.
			var borda := absf(pos + 0.5 - tam / 2.0) / (tam / 2.0)
			out.set_pixel(x, y, img.get_pixel(x, y).lerp(deslocado, smoothstep(0.3, 1.0, borda)))
	return out


func _remover_verde(img: Image) -> void:
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			var verdice := c.g - maxf(c.r, c.b)
			if verdice > 0.25:
				img.set_pixel(x, y, Color(0, 0, 0, 0))
			elif verdice > 0.08:
				# borda: tira o "vazamento" verde
				img.set_pixel(x, y, Color(c.r, maxf(c.r, c.b), c.b, c.a * (1.0 - (verdice - 0.08) / 0.17)))


## Deixa o alfa "duro" pra combinar com o filtro pixelado.
func _limpar_alfa(img: Image) -> void:
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			c.a = 1.0 if c.a > 0.5 else 0.0
			img.set_pixel(x, y, c)
