extends CanvasLayer
## Level up: pausa o jogo e oferece 3 melhorias sorteadas (por peso).
## Se subiu vários níveis de uma vez, mostra uma escolha depois da outra.

@export var melhorias: Array[Melhoria] = []
@export var melhoria_reserva: Melhoria  ## quando tudo estiver no máximo

var jogador: Node
var _pendentes: int = 0
var _opcoes: Array[Melhoria] = []
var _aceitando: bool = false

@onready var cartas: HBoxContainer = $Fundo/Caixa/Cartas


func _ready() -> void:
	hide()
	for i in cartas.get_child_count():
		cartas.get_child(i).pressed.connect(escolher.bind(i))


func enfileirar() -> void:
	_pendentes += 1
	if not visible:
		_abrir()


func _abrir() -> void:
	get_tree().paused = true
	show()
	Jogo.tocar(preload("res://audio/nivel.wav"), 0.0, 0.0)
	_opcoes = _sortear(3)
	for i in cartas.get_child_count():
		var carta: Button = cartas.get_child(i)
		carta.visible = i < _opcoes.size()
		if not carta.visible:
			continue
		var m := _opcoes[i]
		var nv: int = jogador.nivel_da_melhoria(m.id)
		carta.get_node("Margem/Textos/Nome").text = m.nome
		carta.get_node("Margem/Textos/Nome").add_theme_color_override("font_color", m.cor)
		carta.get_node("Margem/Textos/Nivel").text = "NOVO!" if nv == 0 else "Nível %d → %d" % [nv, nv + 1]
		carta.get_node("Margem/Textos/Descricao").text = m.descricao
		carta.get_node("Margem/Textos/Tecla").text = "[%d]" % (i + 1)
		# Cartas entram uma depois da outra.
		carta.modulate.a = 0.0
		carta.position.y = 30
		var tw := create_tween()
		tw.tween_interval(i * 0.08)
		tw.tween_property(carta, "modulate:a", 1.0, 0.15)
	# Pequena espera para o jogador não escolher sem querer
	# (ele estava apertando teclas pra fugir dos inimigos).
	_aceitando = false
	await get_tree().create_timer(0.4, true, false, true).timeout
	_aceitando = true
	cartas.get_child(0).grab_focus()


func _sortear(quantidade: int) -> Array[Melhoria]:
	var disponiveis: Array[Melhoria] = []
	for m in melhorias:
		if jogador.nivel_da_melhoria(m.id) < m.nivel_max:
			disponiveis.append(m)
	var escolhidas: Array[Melhoria] = []
	while escolhidas.size() < quantidade and not disponiveis.is_empty():
		var total := 0
		for m in disponiveis: total += m.peso
		var r := randi() % total
		for m in disponiveis:
			r -= m.peso
			if r < 0:
				escolhidas.append(m)
				disponiveis.erase(m)
				break
	if escolhidas.is_empty() and melhoria_reserva:
		escolhidas.append(melhoria_reserva)
	return escolhidas


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	for i in 3:
		if event.is_action_pressed("escolha_%d" % (i + 1)) and i < _opcoes.size():
			escolher(i)
			get_viewport().set_input_as_handled()


func escolher(i: int) -> void:
	if not _aceitando:
		return
	_aceitando = false
	jogador.aplicar_melhoria(_opcoes[i])
	Jogo.tocar(preload("res://audio/escolha.wav"), 0.0, 0.0)
	_pendentes -= 1
	if _pendentes > 0:
		_abrir()
	else:
		hide()
		get_tree().paused = false
