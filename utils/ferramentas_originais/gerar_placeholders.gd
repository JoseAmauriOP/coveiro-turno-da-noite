extends SceneTree
## Gera arte PROVISÓRIA (só se o arquivo ainda não existir) e TODOS os sons.
## Uso: godot --headless --path . -s ferramentas/gerar_placeholders.gd [-- --forcar]

var forcar := false


func _init() -> void:
	forcar = "--forcar" in OS.get_cmdline_user_args()
	seed(1234)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://arte/tiles"))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://audio"))
	_arte()
	_sons()
	print("Placeholders prontos.")
	quit()


# ------------------------------------------------------------------ imagem
func novo(w: int, h: int) -> Image:
	return Image.create_empty(w, h, false, Image.FORMAT_RGBA8)

func ret(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	img.fill_rect(Rect2i(x, y, w, h), c)

func circ(img: Image, cx: float, cy: float, r: float, c: Color, ry: float = -1.0) -> void:
	if ry < 0: ry = r
	for y in range(int(cy - ry - 1), int(cy + ry + 2)):
		for x in range(int(cx - r - 1), int(cx + r + 2)):
			if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
				if Vector2((x + 0.5 - cx) / r, (y + 0.5 - cy) / ry).length() <= 1.0:
					img.set_pixel(x, y, c)

## Contorno escuro de 1px em volta do que não é transparente (cara de sprite).
func contorno(img: Image, c: Color = Color(0.05, 0.04, 0.08)) -> Image:
	var out := img.duplicate()
	for y in img.get_height():
		for x in img.get_width():
			if img.get_pixel(x, y).a > 0.0: continue
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var q: Vector2i = Vector2i(x, y) + d
				if q.x >= 0 and q.y >= 0 and q.x < img.get_width() and q.y < img.get_height() and img.get_pixelv(q).a > 0.0:
					out.set_pixel(x, y, c)
					break
	return out

func salvar(img: Image, nome: String, borda: bool = true) -> void:
	var caminho := "res://arte/" + nome
	if FileAccess.file_exists(caminho) and not forcar:
		return
	(contorno(img) if borda else img).save_png(ProjectSettings.globalize_path(caminho))
	print("  arte: ", nome)

func ruido(c: Color, v: float) -> Color:
	var k := randf_range(-v, v)
	return Color(clampf(c.r + k, 0, 1), clampf(c.g + k, 0, 1), clampf(c.b + k * 0.8, 0, 1), c.a)


func _arte() -> void:
	var pele := Color(0.85, 0.65, 0.5)
	var preto := Color(0.08, 0.06, 0.1)
	# Coveiro 22x30: chapéu, sobretudo, pá
	var i := novo(22, 30)
	ret(i, 17, 4, 2, 22, Color(0.5, 0.35, 0.2)); ret(i, 15, 24, 6, 5, Color(0.6, 0.62, 0.66))
	ret(i, 4, 6, 14, 2, Color(0.2, 0.18, 0.22)); ret(i, 6, 1, 10, 5, Color(0.2, 0.18, 0.22)); ret(i, 6, 5, 10, 1, Color(0.55, 0.2, 0.2))
	ret(i, 7, 8, 8, 6, pele); ret(i, 12, 10, 2, 2, preto); ret(i, 7, 13, 8, 2, Color(0.35, 0.25, 0.18))
	ret(i, 5, 15, 12, 10, Color(0.28, 0.3, 0.4)); ret(i, 10, 15, 2, 10, Color(0.2, 0.2, 0.28)); ret(i, 15, 18, 3, 3, pele)
	ret(i, 6, 25, 4, 4, Color(0.25, 0.2, 0.15)); ret(i, 12, 25, 4, 4, Color(0.25, 0.2, 0.15))
	salvar(i, "jogador.png")
	# Zumbi 18x26
	i = novo(18, 26); var verde := Color(0.45, 0.6, 0.38)
	ret(i, 4, 1, 10, 9, verde); ret(i, 6, 4, 2, 2, Color(1, 0.9, 0.3)); ret(i, 11, 4, 2, 2, Color(1, 0.9, 0.3)); ret(i, 7, 8, 5, 1, preto)
	ret(i, 3, 10, 12, 9, Color(0.4, 0.3, 0.4)); ret(i, 12, 11, 6, 3, verde); ret(i, 12, 15, 6, 2, verde)
	ret(i, 4, 19, 4, 7, Color(0.3, 0.3, 0.45)); ret(i, 10, 19, 4, 7, Color(0.3, 0.3, 0.45))
	salvar(i, "zumbi.png")
	# Zumbi grande 30x40
	i = novo(30, 40)
	ret(i, 7, 1, 16, 13, verde.darkened(0.1)); ret(i, 10, 5, 3, 3, Color(1, 0.3, 0.2)); ret(i, 18, 5, 3, 3, Color(1, 0.3, 0.2)); ret(i, 11, 11, 9, 2, preto)
	ret(i, 3, 14, 24, 15, Color(0.45, 0.35, 0.25)); ret(i, 0, 15, 4, 12, verde); ret(i, 26, 15, 4, 12, verde)
	ret(i, 6, 29, 7, 11, Color(0.3, 0.3, 0.4)); ret(i, 17, 29, 7, 11, Color(0.3, 0.3, 0.4))
	salvar(i, "zumbi_grande.png")
	# Morcego 22x12
	i = novo(22, 12); var roxo := Color(0.38, 0.25, 0.48)
	circ(i, 11, 6, 4, roxo); ret(i, 1, 3, 7, 4, roxo); ret(i, 14, 3, 7, 4, roxo); ret(i, 0, 6, 3, 3, roxo); ret(i, 19, 6, 3, 3, roxo)
	i.set_pixel(9, 5, Color(1, 0.2, 0.2)); i.set_pixel(12, 5, Color(1, 0.2, 0.2))
	salvar(i, "morcego.png")
	# Esqueleto 16x26
	i = novo(16, 26); var osso := Color(0.92, 0.9, 0.82)
	circ(i, 8, 5, 5, osso); ret(i, 5, 4, 2, 2, preto); ret(i, 9, 4, 2, 2, preto); ret(i, 6, 8, 4, 1, preto)
	ret(i, 7, 10, 2, 9, osso); for k in 3: ret(i, 4, 11 + k * 3, 8, 1, osso)
	ret(i, 2, 11, 2, 7, osso); ret(i, 12, 11, 2, 7, osso); ret(i, 5, 19, 2, 7, osso); ret(i, 9, 19, 2, 7, osso)
	salvar(i, "esqueleto.png")
	# Ceifador 40x56
	i = novo(40, 56); var manto := Color(0.15, 0.12, 0.2)
	circ(i, 18, 12, 9, manto); ret(i, 8, 12, 20, 36, manto); for k in 5: circ(i, 10 + k * 4, 48, 2.5, manto)
	ret(i, 13, 9, 10, 8, preto); ret(i, 15, 11, 2, 2, Color(0.8, 0.4, 1)); ret(i, 20, 11, 2, 2, Color(0.8, 0.4, 1))
	ret(i, 31, 4, 2, 50, Color(0.4, 0.3, 0.2)); for k in 12: ret(i, 21 + k, 3 + int(k * k * 0.06), 2, 2, Color(0.8, 0.82, 0.86))
	salvar(i, "ceifador.png")
	# Projéteis e itens
	i = novo(7, 7); circ(i, 3.5, 3.5, 3, Color(0.95, 0.95, 1)); i.set_pixel(2, 2, Color.WHITE)
	salvar(i, "sal.png", false)
	i = novo(12, 5); ret(i, 2, 1, 8, 3, osso); circ(i, 2, 1.5, 1.8, osso); circ(i, 2, 3.5, 1.8, osso); circ(i, 10, 1.5, 1.8, osso); circ(i, 10, 3.5, 1.8, osso)
	salvar(i, "osso.png")
	i = novo(14, 14); for k in 10: ret(i, 2 + k, 2 + int(pow(k - 5, 2) * 0.3), 2, 2, Color(0.8, 0.5, 1))
	salvar(i, "foice.png")
	i = novo(6, 12); ret(i, 1, 4, 4, 8, Color(0.95, 0.92, 0.8)); ret(i, 2, 0, 2, 4, Color(1, 0.75, 0.2)); i.set_pixel(2, 1, Color(1, 1, 0.7))
	salvar(i, "vela.png")
	i = novo(8, 11); ret(i, 3, 0, 2, 3, Color(0.6, 0.45, 0.3)); circ(i, 4, 7, 3.5, Color(0.5, 0.75, 1))
	salvar(i, "frasco.png")
	i = novo(48, 34); circ(i, 24, 17, 23, Color(0.4, 0.7, 1, 0.45), 16); circ(i, 24, 17, 17, Color(0.6, 0.85, 1, 0.5), 11)
	salvar(i, "poca.png", false)
	i = novo(9, 11); circ(i, 4.5, 5.5, 4, Color.WHITE, 5); i.set_pixel(3, 3, Color(1, 1, 1))
	for y in 11:
		for x in 9:
			if i.get_pixel(x, y).a > 0 and absf(x - 4.5) + absf(y - 5.5) * 0.8 > 4.5: i.set_pixel(x, y, Color(0, 0, 0, 0))
	salvar(i, "gema.png")
	i = novo(26, 12); circ(i, 13, 6, 12, Color(0.12, 0.08, 0.05, 0.8), 5.5)
	for k in 6: ret(i, 6 + k * 3, 4 + (k % 2) * 3, 2, 1, Color(0.3, 0.2, 0.1))
	salvar(i, "marcador.png", false)
	for nome in ["coracao.png", "coracao_vazio.png"]:
		var cor := Color(0.9, 0.15, 0.2) if nome == "coracao.png" else Color(0.22, 0.18, 0.25)
		i = novo(11, 10)
		circ(i, 3, 3, 2.8, cor); circ(i, 8, 3, 2.8, cor)
		for y in range(3, 10):
			var lar := 5.4 * (1.0 - float(y - 3) / 6.5)
			for x in 11:
				if absf(x + 0.5 - 5.5) <= lar: i.set_pixel(x, y, cor)
		if nome == "coracao.png": i.set_pixel(2, 2, Color(1, 0.7, 0.7))
		salvar(i, nome)
	# Lápide 16x20 e árvore seca 36x48
	i = novo(16, 20); var pedra := Color(0.55, 0.56, 0.6)
	ret(i, 2, 7, 12, 11, pedra); circ(i, 8, 7, 6, pedra); ret(i, 7, 5, 2, 8, pedra.darkened(0.35)); ret(i, 5, 7, 6, 2, pedra.darkened(0.35))
	ret(i, 0, 17, 16, 3, Color(0.3, 0.25, 0.2))
	salvar(i, "lapide.png")
	i = novo(36, 48); var tronco := Color(0.3, 0.22, 0.17)
	ret(i, 15, 18, 6, 30, tronco); ret(i, 10, 44, 16, 4, tronco)
	for galho in [[17, 20, -1, 10], [19, 22, 1, 12], [16, 14, -1, 8], [20, 12, 1, 9], [18, 6, 0, 8]]:
		for k in galho[3]:
			ret(i, galho[0] + galho[2] * k, galho[1] - k, 2, 2, tronco)
	salvar(i, "arvore.png")
	# Luz
	i = novo(128, 128)
	for y in 128:
		for x in 128:
			var a := clampf(1.0 - Vector2(x - 64 + 0.5, y - 64 + 0.5).length() / 64.0, 0, 1)
			i.set_pixel(x, y, Color(1, 1, 1, a * a))
	salvar(i, "luz_redonda.png", false)
	# Texturas (ruído é naturalmente "seamless")
	i = novo(128, 128)
	for y in 128:
		for x in 128:
			i.set_pixel(x, y, ruido(Color(0.22, 0.32, 0.2), 0.03))
	for k in 220:
		var px := randi() % 128; var py := randi() % 128
		var c := Color(0.28, 0.42, 0.24) if randf() < 0.7 else Color(0.32, 0.3, 0.22)
		i.set_pixel(px, py, c); i.set_pixel(px, (py + 127) % 128, c.lightened(0.1))
	salvar(i, "textura_chao.png", false)
	i = novo(32, 32)
	for y in 32:
		for x in 32:
			i.set_pixel(x, y, ruido(Color(0.42, 0.35, 0.27), 0.04))
	for k in 8: i.set_pixel(randi() % 32, randi() % 32, Color(0.55, 0.52, 0.48))
	salvar(i, "textura_caminho.png", false)
	i = novo(32, 32)
	for y in 32:
		for x in 32:
			var junta := (y % 8 == 0) or ((x + (8 if (y / 8) % 2 else 0)) % 16 == 0)
			i.set_pixel(x, y, Color(0.25, 0.25, 0.3) if junta else ruido(Color(0.45, 0.46, 0.52), 0.04))
	salvar(i, "textura_muro.png", false)
	# Capa
	i = novo(640, 360)
	for y in 360:
		ret(i, 0, y, 640, 1, Color(0.05, 0.05, 0.12).lerp(Color(0.2, 0.12, 0.22), y / 360.0))
	for k in 140: i.set_pixel(randi() % 640, randi() % 230, Color(1, 1, 0.9, randf_range(0.3, 1)))
	circ(i, 520, 80, 38, Color(0.95, 0.93, 0.8))
	ret(i, 0, 290, 640, 70, Color(0.04, 0.03, 0.06))
	for x in range(20, 640, 46):
		var h := randi_range(18, 34)
		ret(i, x, 290 - h, 18, h, Color(0.07, 0.06, 0.1)); circ(i, x + 9, 290 - h, 9, Color(0.07, 0.06, 0.1))
	for p in [Vector2(120, 300), Vector2(470, 310), Vector2(300, 320)]:
		circ(i, p.x, p.y, 2.5, Color(1, 0.85, 0.3)); circ(i, p.x + 9, p.y, 2.5, Color(1, 0.85, 0.3))
	salvar(i, "capa.png", false)


# ------------------------------------------------------------------ áudio
const TAXA := 22050

func onda(fase: float, tipo: String) -> float:
	var f := fmod(fase, 1.0)
	match tipo:
		"quadrada": return 1.0 if f < 0.5 else -1.0
		"serra": return f * 2.0 - 1.0
		"triangulo": return 4.0 * absf(f - 0.5) - 1.0
	return sin(TAU * f)

func gravar(amostras: PackedFloat32Array, nome: String) -> void:
	var dados := PackedByteArray()
	dados.resize(amostras.size() * 2)
	for k in amostras.size():
		dados.encode_s16(k * 2, int(clampf(amostras[k], -1, 1) * 32000))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = TAXA
	wav.data = dados
	wav.save_to_wav(ProjectSettings.globalize_path("res://audio/" + nome))
	print("  som: ", nome)

func tom(f0: float, f1: float, dur: float, tipo := "seno", vol := 0.5, ruido_mix := 0.0) -> PackedFloat32Array:
	var n := int(dur * TAXA)
	var out := PackedFloat32Array(); out.resize(n)
	var fase := 0.0
	for k in n:
		var p := float(k) / n
		fase += lerpf(f0, f1, p) / TAXA
		var env := minf(p * 40.0, 1.0) * pow(1.0 - p, 1.5)
		out[k] = (onda(fase, tipo) * (1.0 - ruido_mix) + randf_range(-1, 1) * ruido_mix) * env * vol
	return out

func juntar(partes: Array) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	for p in partes: out.append_array(p)
	return out

func nota(semitom: int) -> float:
	return 440.0 * pow(2.0, semitom / 12.0)


func _sons() -> void:
	gravar(tom(1400, 200, 0.09, "quadrada", 0.3, 0.55), "tiro.wav")
	gravar(tom(320, 90, 0.07, "quadrada", 0.35, 0.3), "acerto.wav")
	gravar(tom(500, 60, 0.18, "serra", 0.35, 0.45), "morte.wav")
	gravar(tom(1600, 1900, 0.05, "quadrada", 0.18), "xp.wav")
	gravar(juntar([tom(nota(3), nota(3), 0.08, "quadrada", 0.25), tom(nota(7), nota(7), 0.08, "quadrada", 0.25),
		tom(nota(10), nota(10), 0.08, "quadrada", 0.25), tom(nota(15), nota(15), 0.3, "quadrada", 0.25)]), "nivel.wav")
	gravar(tom(600, 1200, 0.12, "triangulo", 0.4), "escolha.wav")
	gravar(tom(300, 900, 0.14, "seno", 0.25, 0.6), "dash.wav")
	gravar(tom(220, 70, 0.28, "quadrada", 0.45, 0.25), "dano.wav")
	gravar(juntar([tom(nota(0), nota(0), 0.1), tom(nota(4), nota(4), 0.1), tom(nota(7), nota(7), 0.25)]), "cura.wav")
	gravar(tom(500, 250, 0.12, "triangulo", 0.3, 0.3), "arremesso.wav")
	gravar(tom(2500, 1800, 0.12, "triangulo", 0.25, 0.5), "vidro.wav")
	gravar(juntar([tom(880, 880, 0.12, "quadrada", 0.3), tom(1, 1, 0.05, "seno", 0.0), tom(880, 880, 0.12, "quadrada", 0.3)]), "aviso.wav")
	gravar(tom(140, 45, 0.9, "serra", 0.5, 0.35), "rugido.wav")
	gravar(juntar([tom(nota(0), nota(0), 0.13, "quadrada", 0.3), tom(nota(4), nota(4), 0.13, "quadrada", 0.3),
		tom(nota(7), nota(7), 0.13, "quadrada", 0.3), tom(nota(12), nota(12), 0.7, "quadrada", 0.3)]), "vitoria.wav")
	gravar(juntar([tom(nota(-2), nota(-2), 0.3, "serra", 0.3), tom(nota(-5), nota(-5), 0.3, "serra", 0.3),
		tom(nota(-9), nota(-14), 1.0, "serra", 0.3)]), "derrota.wav")
	_musica()


## Loop chiptune de 8 s (120 BPM, Lá menor: Am - F - C - G).
func _musica() -> void:
	var batida := 0.5
	var n := int(16 * batida * TAXA)
	var a := PackedFloat32Array(); a.resize(n)
	var acordes := [[-24, -12, -9, -5], [-28, -16, -12, -9], [-21, -9, -5, -2], [-26, -14, -10, -7]]
	var arpejo := [0, 1, 2, 3, 2, 1, 2, 3]
	for k in n:
		var t := float(k) / TAXA
		var compasso := int(t / (batida * 4)) % 4
		var acorde: Array = acordes[compasso]
		var colcheia := fmod(t, batida / 2.0) / (batida / 2.0)
		var baixo := onda(t * nota(acorde[0] - 12), "quadrada") * 0.10 * (1.0 - colcheia * 0.6)
		var semi := int(t / (batida / 4.0))
		var semi_p := fmod(t, batida / 4.0) / (batida / 4.0)
		var arp := onda(t * nota(acorde[arpejo[semi % 8]] + 12), "triangulo") * 0.06 * (1.0 - semi_p)
		var na_batida := fmod(t, batida) / batida
		var bumbo := sin(TAU * (60.0 * t + 80.0 * exp(-na_batida * 30.0) * 0.02)) * exp(-na_batida * 18.0) * 0.35
		var chimbal := randf_range(-1, 1) * 0.05 * exp(-fmod(t + batida / 2.0, batida) / batida * 40.0)
		a[k] = baixo + arp + bumbo + chimbal
	gravar(a, "musica.wav")
