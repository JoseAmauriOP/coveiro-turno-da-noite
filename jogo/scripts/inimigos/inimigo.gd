class_name Inimigo
extends CharacterBody2D
## Base de todos os inimigos. Comportamento padrão: andar até o jogador.
## Filhos (morcego, ceifador) sobrescrevem _velocidade_desejada().

@export var vida_max: float = 6.0
@export var velocidade: float = 40.0
@export var xp: int = 1
## Chance de soltar um coração (cura).
@export_range(0.0, 1.0) var chance_coracao: float = 0.01
## 0 = não é empurrado, 1 = normal.
@export var peso_empurrao: float = 1.0
@export var cor_sangue: Color = Color(0.4, 0.6, 0.3)
@export var escala_vida_com_tempo: bool = true

const GEMA := preload("res://cenas/gema.tscn")

var vida: float
var vida_total: float  ## vida no momento em que nasceu
var alvo: Node2D
var morto: bool = false
var _empurrao: Vector2 = Vector2.ZERO
var _tempo_anim: float = 0.0

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var hurtbox: HurtBox = $HurtBox
@onready var hitbox: HitBox = $HitBox


func _ready() -> void:
	add_to_group("inimigos")
	vida = vida_max * (Jogo.multiplicador_vida() if escala_vida_com_tempo else 1.0)
	vida_total = vida
	sprite.offset.y = -altura_sprite() / 2.0
	_tempo_anim = randf() * TAU
	hurtbox.recebeu_dano.connect(receber_dano)
	alvo = get_tree().get_first_node_in_group("jogador")
	# Surge do chão.
	sprite.scale = Vector2(1.4, 0.2)
	create_tween().tween_property(sprite, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _physics_process(delta: float) -> void:
	if morto:
		return
	velocity = _velocidade_desejada(delta) + _empurrao
	_empurrao = _empurrao.move_toward(Vector2.ZERO, 700.0 * delta)
	move_and_slide()
	if absf(velocity.x) > 3.0:
		sprite.flip_h = velocity.x < 0.0
	_animar(delta)


## Sobrescreva nos filhos para mudar o jeito de andar.
func _velocidade_desejada(_delta: float) -> Vector2:
	if alvo == null:
		return Vector2.ZERO
	return global_position.direction_to(alvo.global_position) * velocidade


## A animação de quadros (AnimatedSprite2D) toca sozinha; aqui só um balanço leve.
func _animar(delta: float) -> void:
	_tempo_anim += delta * 10.0
	sprite.rotation = sin(_tempo_anim) * 0.05


func altura_sprite() -> float:
	return sprite.sprite_frames.get_frame_texture(sprite.animation, 0).get_height()


func receber_dano(dano: float, origem: HitBox) -> void:
	if morto:
		return
	vida -= dano
	Jogo.numero_dano(dano, global_position + Vector2(0, -altura_sprite()))
	Jogo.tocar(preload("res://audio/acerto.wav"), -8.0)
	_empurrao = origem.global_position.direction_to(global_position) * origem.forca_empurrao * peso_empurrao
	# Flash branco: modulate acima de 1 "estoura" a cor do sprite.
	sprite.modulate = Color(4, 4, 4)
	create_tween().tween_property(sprite, "modulate", Color.WHITE, 0.12)
	if vida <= 0.0:
		morrer()


func morrer() -> void:
	morto = true
	remove_from_group("inimigos")
	Jogo.abates += 1
	hitbox.set_deferred("monitorable", false)
	hurtbox.set_deferred("monitoring", false)
	$Colisao.set_deferred("disabled", true)
	Jogo.particulas(global_position + Vector2(0, -8), cor_sangue, 10)
	Jogo.tocar(preload("res://audio/morte.wav"), -6.0, 0.2)
	_soltar_itens()
	var tw := create_tween().set_parallel()
	tw.tween_property(sprite, "scale", Vector2(1.5, 0.1), 0.15)
	tw.tween_property(sprite, "modulate:a", 0.0, 0.15)
	tw.chain().tween_callback(queue_free)


func _soltar_itens() -> void:
	var restante := xp
	while restante > 0:
		var valor := 10 if restante >= 10 else (5 if restante >= 5 else 1)
		restante -= valor
		_soltar(valor, false)
	if randf() < chance_coracao:
		_soltar(0, true)


func _soltar(valor: int, coracao: bool) -> void:
	var g := GEMA.instantiate()
	g.valor = valor
	g.coracao = coracao
	g.global_position = global_position + Vector2(randf_range(-6, 6), randf_range(-10, 0))
	get_tree().current_scene.add_child.call_deferred(g)
