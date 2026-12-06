class_name HitBox
extends Area2D
## Área que CAUSA dano. Quem detecta o contato é a HurtBox do alvo.

signal acertou(hurtbox: Area2D)

@export var dano: float = 1.0
@export var forca_empurrao: float = 120.0
## Tempo até esta HitBox poder acertar o MESMO alvo de novo.
## Importante para órbitas e poças, que ficam encostadas no inimigo.
@export var intervalo_mesmo_alvo: float = 0.5

var _ultimo_acerto: Dictionary = {}


func pode_acertar(alvo: Area2D) -> bool:
	var agora := Time.get_ticks_msec() / 1000.0
	var id := alvo.get_instance_id()
	if _ultimo_acerto.has(id) and agora - _ultimo_acerto[id] < intervalo_mesmo_alvo:
		return false
	_ultimo_acerto[id] = agora
	return true
