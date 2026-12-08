extends CanvasLayer

const CORACAO := preload("res://arte/coracao.png")
const CORACAO_VAZIO := preload("res://arte/coracao_vazio.png")

@onready var coracoes: HBoxContainer = $Topo/Coracoes
@onready var barra_xp: ProgressBar = $BarraXP
@onready var label_nivel: Label = $BarraXP/Nivel
@onready var label_tempo: Label = $Tempo
@onready var label_abates: Label = $Abates
@onready var barra_dash: ProgressBar = $Dash
@onready var barra_chefe: ProgressBar = $Chefe
@onready var label_mensagem: Label = $Mensagem
@onready var pausa: Control = $Pausa

var _chefe: Node2D
var _tween_msg: Tween


func _ready() -> void:
	Jogo.mensagem.connect(mostrar_mensagem)
	Jogo.chefe_apareceu.connect(func(c): _chefe = c; barra_chefe.show())
	barra_chefe.hide()
	pausa.hide()
	label_mensagem.modulate.a = 0.0
	$Pausa/Caixa/Continuar.pressed.connect(_alternar_pausa)
	$Pausa/Caixa/Menu.pressed.connect(func():
		get_tree().paused = false
		Jogo.trocar_musica(Jogo.MUSICA_NORMAL)  # se saiu no meio da luta com o chefe
		get_tree().change_scene_to_file("res://cenas/telas/inicial.tscn"))


func _process(_delta: float) -> void:
	var restante := maxf(Jogo.duracao - Jogo.tempo, 0.0)
	label_tempo.text = "%02d:%02d" % [int(restante) / 60, int(restante) % 60] if restante > 0 else "CHEFE!"
	label_abates.text = "Abates: %d" % Jogo.abates
	if _chefe and is_instance_valid(_chefe):
		barra_chefe.max_value = _chefe.vida_total
		barra_chefe.value = _chefe.vida


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pausar"):
		_alternar_pausa()


func atualizar_vida(vida: int, vida_max: int) -> void:
	while coracoes.get_child_count() < vida_max:
		coracoes.add_child(TextureRect.new())
	for i in coracoes.get_child_count():
		coracoes.get_child(i).texture = CORACAO if i < vida else CORACAO_VAZIO


func atualizar_xp(xp: int, necessario: int, nivel: int) -> void:
	barra_xp.max_value = necessario
	barra_xp.value = xp
	label_nivel.text = "NV %d" % nivel


func atualizar_dash(pronto: float) -> void:
	barra_dash.value = pronto
	barra_dash.modulate = Color.WHITE if pronto >= 1.0 else Color(1, 1, 1, 0.5)


func mostrar_mensagem(texto: String) -> void:
	label_mensagem.text = texto
	if _tween_msg:
		_tween_msg.kill()
	label_mensagem.scale = Vector2(1.2, 1.2)
	_tween_msg = create_tween()
	_tween_msg.tween_property(label_mensagem, "modulate:a", 1.0, 0.15)
	_tween_msg.parallel().tween_property(label_mensagem, "scale", Vector2.ONE, 0.2)
	_tween_msg.tween_interval(2.5)
	_tween_msg.tween_property(label_mensagem, "modulate:a", 0.0, 0.6)


func _alternar_pausa() -> void:
	get_tree().paused = not get_tree().paused
	pausa.visible = get_tree().paused
