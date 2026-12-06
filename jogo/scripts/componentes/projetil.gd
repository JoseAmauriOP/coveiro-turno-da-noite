class_name Projetil
extends HitBox
## Projétil reto. Serve pro jogador (sal) e pros inimigos (osso, foice):
## o que muda são as camadas de colisão na cena.

@export var velocidade: float = 300.0
@export var alcance: float = 320.0
@export var girar: float = 0.0

var direcao: Vector2 = Vector2.RIGHT
var perfuracoes: int = 0
var _percorrido: float = 0.0
var _acabou: bool = false


func _ready() -> void:
	rotation = direcao.angle()
	acertou.connect(_on_acertou)
	body_entered.connect(func(_corpo): _sumir())


func _physics_process(delta: float) -> void:
	var passo := direcao * velocidade * delta
	global_position += passo
	_percorrido += passo.length()
	if girar != 0.0:
		$Sprite.rotation += girar * delta
	if _percorrido >= alcance:
		_sumir()


func _on_acertou(_alvo: Area2D) -> void:
	if perfuracoes > 0:
		perfuracoes -= 1
	else:
		_sumir()


## Impede que um projétil já "gasto" acerte outro inimigo no mesmo quadro.
func pode_acertar(alvo: Area2D) -> bool:
	return not _acabou and super.pode_acertar(alvo)


func _sumir() -> void:
	if _acabou:
		return
	_acabou = true
	set_deferred("monitorable", false)
	set_physics_process(false)
	queue_free()
