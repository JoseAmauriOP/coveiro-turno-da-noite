extends Inimigo
## Morcego: rápido, frágil, voa em zigue-zague.

@export var amplitude_zigue: float = 70.0


func _velocidade_desejada(_delta: float) -> Vector2:
	if alvo == null:
		return Vector2.ZERO
	var frente := global_position.direction_to(alvo.global_position)
	var lado := frente.orthogonal() * sin(_tempo_anim * 0.6) * amplitude_zigue
	return frente * velocidade + lado


func _animar(delta: float) -> void:
	_tempo_anim += delta * 10.0
	sprite.scale.y = 0.75 + absf(sin(_tempo_anim * 2.0)) * 0.35  # bater de asas
	sprite.position.y = -6.0 + sin(_tempo_anim) * 3.0
