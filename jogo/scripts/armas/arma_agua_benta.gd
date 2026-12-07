extends Node2D
## Água benta: arremessa um frasco num inimigo; ele vira uma poça que machuca.

@export var cena_poca: PackedScene
@export var frasco: Texture2D
@export var intervalo: float = 3.0
@export var dano: float = 2.0
@export var escala_poca: float = 1.0

var nivel: int = 0
var _espera: float = 0.0


func subir_nivel() -> void:
	nivel += 1
	if nivel > 1:
		dano += 1.0
		escala_poca += 0.2
		intervalo *= 0.85


func _physics_process(delta: float) -> void:
	if nivel == 0:
		return
	_espera -= delta
	if _espera > 0.0:
		return
	_espera = intervalo
	var alvo := Jogo.inimigo_mais_proximo(global_position, 260.0)
	var destino := alvo.global_position if alvo else global_position + Vector2.from_angle(randf() * TAU) * 80.0
	_arremessar(destino)


func _arremessar(destino: Vector2) -> void:
	var origem := global_position
	var f := Sprite2D.new()
	f.texture = frasco
	f.global_position = origem
	f.z_index = 10
	get_tree().current_scene.add_child(f)
	Jogo.tocar(preload("res://audio/arremesso.wav"), -8.0)  # som do frasco saindo da mão
	# Arco: anda até o destino enquanto sobe e desce.
	var tw := f.create_tween().set_parallel()
	tw.tween_property(f, "global_position:x", destino.x, 0.5)
	tw.tween_method(func(t: float):
		f.global_position.y = lerpf(origem.y, destino.y, t) - sin(t * PI) * 40.0
		f.rotation = t * TAU, 0.0, 1.0, 0.5)
	tw.chain().tween_callback(func():
		var p: HitBox = cena_poca.instantiate()
		p.dano = dano
		p.scale = Vector2.ONE * escala_poca
		p.global_position = destino
		get_tree().current_scene.add_child(p)
		Jogo.tocar(preload("res://audio/vidro.wav"), -6.0)
		f.queue_free())
