extends Area2D

func _enter_tree() -> void:
	add_to_group("gemas")

## Gema de XP (ou coração). Quando entra no raio do ímã do jogador,
## dá um "pulinho" pra trás e depois voa acelerando até ele.

const CORES := {1: Color(0.4, 0.8, 1.0), 5: Color(0.4, 1.0, 0.5), 10: Color(1.0, 0.4, 0.5)}

var valor: int = 1
var coracao: bool = false
var _alvo: Node2D = null
var _velocidade: float = 0.0


func _ready() -> void:
	if coracao:
		$Sprite.texture = preload("res://arte/coracao.png")
	else:
		$Sprite.modulate = CORES.get(valor, Color.WHITE)
		if valor >= 5:
			$Sprite.scale = Vector2.ONE * 1.3
	# Quica ao cair.
	var tw := create_tween()
	tw.tween_property($Sprite, "position:y", -8.0, 0.12).set_ease(Tween.EASE_OUT)
	tw.tween_property($Sprite, "position:y", 0.0, 0.18).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_BOUNCE)


func atrair(jogador: Node2D) -> void:
	if _alvo == null:
		_alvo = jogador
		_velocidade = -90.0


func _physics_process(delta: float) -> void:
	if _alvo == null:
		return
	_velocidade = minf(_velocidade + 700.0 * delta, 520.0)
	var ate := _alvo.global_position + Vector2(0, -10) - global_position
	if ate.length() < 8.0:
		_coletar()
		return
	global_position += ate.normalized() * _velocidade * delta


func _coletar() -> void:
	if coracao:
		_alvo.curar(1)
		Jogo.tocar(preload("res://audio/cura.wav"), -4.0, 0.0)
	else:
		_alvo.ganhar_xp(valor)
		Jogo.tocar_xp()
	queue_free()
