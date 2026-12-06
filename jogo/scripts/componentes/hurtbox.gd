class_name HurtBox
extends Area2D
## Área que RECEBE dano: procura HitBoxes encostadas nela a cada quadro.

signal recebeu_dano(dano: float, origem: HitBox)

## Invencibilidade depois de levar dano (i-frames). 0 = nenhuma.
@export var tempo_invencivel: float = 0.0
var invencivel: bool = false
## Desliga a HurtBox temporariamente (ex.: durante o dash).
var desligada: bool = false


func _physics_process(_delta: float) -> void:
	if invencivel or desligada or not monitoring:
		return
	for area in get_overlapping_areas():
		if area is HitBox and area.monitorable and area.pode_acertar(self):
			recebeu_dano.emit(area.dano, area)
			area.acertou.emit(self)
			if tempo_invencivel > 0.0:
				_ficar_invencivel()
				return


func _ficar_invencivel() -> void:
	invencivel = true
	await get_tree().create_timer(tempo_invencivel, false).timeout
	invencivel = false
