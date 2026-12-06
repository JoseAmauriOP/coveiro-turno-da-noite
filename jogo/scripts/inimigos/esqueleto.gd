extends Inimigo
## Esqueleto: mantém distância e arremessa ossos.
## Avisa antes de atacar (telegraph): para, treme e fica vermelho.

enum Estado { POSICIONANDO, MIRANDO, RECARREGANDO }

@export var cena_osso: PackedScene
@export var distancia_ideal: float = 130.0
@export var tempo_mira: float = 0.6
@export var tempo_recarga: float = 2.0

var estado: Estado = Estado.POSICIONANDO
var _timer: float = 1.0


func _velocidade_desejada(delta: float) -> Vector2:
	if alvo == null:
		return Vector2.ZERO
	var ate := alvo.global_position - global_position
	_timer -= delta
	match estado:
		Estado.POSICIONANDO:
			if _timer <= 0.0 and ate.length() < distancia_ideal + 60.0:
				estado = Estado.MIRANDO
				_timer = tempo_mira
				sprite.self_modulate = Color(1.6, 0.5, 0.5)
				return Vector2.ZERO
			# Chega perto, mas não demais; gira em volta do jogador.
			var radial := ate.normalized() * signf(ate.length() - distancia_ideal)
			return (radial + ate.normalized().orthogonal() * 0.5).normalized() * velocidade
		Estado.MIRANDO:
			sprite.position.x = randf_range(-1.5, 1.5)
			if _timer <= 0.0:
				_atirar(ate.normalized())
				estado = Estado.RECARREGANDO
				_timer = tempo_recarga
			return Vector2.ZERO
		Estado.RECARREGANDO:
			if _timer <= 0.0:
				estado = Estado.POSICIONANDO
	return ate.normalized().orthogonal() * velocidade * 0.5


func _atirar(direcao: Vector2) -> void:
	sprite.self_modulate = Color.WHITE
	sprite.position.x = 0.0
	var osso: Projetil = cena_osso.instantiate()
	osso.direcao = direcao
	osso.global_position = global_position + Vector2(0, -14)
	get_tree().current_scene.add_child(osso)
	Jogo.tocar(preload("res://audio/arremesso.wav"), -6.0)
