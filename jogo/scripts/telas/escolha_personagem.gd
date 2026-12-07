extends Control
## Tela de escolha de personagem: um cartão para cada item de Jogo.PERSONAGENS.

const CENA_JOGO := "res://cenas/arena.tscn"
const CENA_INICIAL := "res://cenas/telas/inicial.tscn"
const TAMANHO_CARTAO := Vector2(170, 224)
const TAMANHO_RETRATO := Vector2(150, 120)


func _ready() -> void:
	# Os cartões nascem aqui: um personagem novo aparece sem mexer na cena.
	for personagem in Jogo.PERSONAGENS:
		var cartao := _criar_cartao(personagem)
		$Cartoes.add_child(cartao)
		# O foco começa em quem já está escolhido.
		if personagem == Jogo.personagem:
			cartao.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):  # tecla Esc
		get_tree().change_scene_to_file(CENA_INICIAL)


## Monta o botão com retrato animado, nome e descrição.
func _criar_cartao(personagem: Personagem) -> Button:
	var cartao := Button.new()
	cartao.custom_minimum_size = TAMANHO_CARTAO

	var coluna := VBoxContainer.new()
	coluna.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 10)
	coluna.mouse_filter = Control.MOUSE_FILTER_IGNORE  # o clique passa direto para o botão
	cartao.add_child(coluna)

	var retrato := Control.new()
	retrato.custom_minimum_size = TAMANHO_RETRATO
	retrato.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	retrato.mouse_filter = Control.MOUSE_FILTER_IGNORE
	coluna.add_child(retrato)

	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = personagem.quadros
	sprite.scale = Vector2(3, 3)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST  # pixel art sem borrar
	sprite.position = TAMANHO_RETRATO / 2.0
	sprite.play("parado")
	retrato.add_child(sprite)

	coluna.add_child(_criar_texto(personagem.nome, 16))
	coluna.add_child(_criar_texto(personagem.descricao, 10))

	# Quem está selecionado anda; os outros ficam parados.
	cartao.focus_entered.connect(sprite.play.bind("andar"))
	cartao.focus_exited.connect(sprite.play.bind("parado"))
	cartao.pressed.connect(_escolher.bind(personagem))
	return cartao


func _criar_texto(texto: String, tamanho_fonte: int) -> Label:
	var rotulo := Label.new()
	rotulo.text = texto
	rotulo.add_theme_font_size_override("font_size", tamanho_fonte)
	rotulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rotulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rotulo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rotulo


## Guarda a escolha no autoload (o jogador lê quando nasce) e começa a partida.
func _escolher(personagem: Personagem) -> void:
	Jogo.personagem = personagem
	Jogo.salvar_configuracoes()  # lembra a escolha na próxima vez
	Jogo.tocar(load("res://audio/escolha.wav"))
	get_tree().change_scene_to_file(CENA_JOGO)
