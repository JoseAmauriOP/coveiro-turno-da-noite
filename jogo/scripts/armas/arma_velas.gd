extends Node2D
## Velas benzidas que giram em volta do Coveiro.

@export var cena_vela: PackedScene
@export var raio: float = 42.0
@export var giro: float = 3.2
@export var dano: float = 3.0

var nivel: int = 0


func subir_nivel() -> void:
	nivel += 1
	if nivel > 1:
		dano += 1.5
	_recriar(nivel + 1)  # nível 1 = 2 velas, nível 2 = 3...


func _recriar(quantidade: int) -> void:
	for filho in get_children():
		filho.queue_free()
	for i in quantidade:
		var v: HitBox = cena_vela.instantiate()
		v.dano = dano
		v.position = Vector2.from_angle(TAU * i / quantidade) * raio
		add_child(v)


func _physics_process(delta: float) -> void:
	rotation += giro * delta
	for v in get_children():
		v.rotation = -rotation  # a chama sempre pra cima
