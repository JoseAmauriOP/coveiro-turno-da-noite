extends CharacterBody2D
## O Coveiro. Anda com WASD, dá dash com Espaço. As armas atiram sozinhas.

signal vida_mudou(vida: int, vida_max: int)
signal xp_mudou(xp: int, necessario: int, nivel: int)
signal subiu_nivel
signal dash_mudou(pronto: float)
signal morreu

@export var velocidade: float = 90.0
@export var aceleracao: float = 1000.0
@export var vida_max: int = 5
@export_group("Dash")
@export var velocidade_dash: float = 340.0
@export var duracao_dash: float = 0.16
@export var recarga_dash: float = 1.2

var vida: int
var xp: int = 0
var nivel: int = 1
var raio_ima: float = 56.0
## Nível atual de cada melhoria escolhida (id -> nível).
var melhorias: Dictionary = {}

var _dashando: bool = false
var _recarga: float = 0.0
var _direcao_dash: Vector2 = Vector2.RIGHT
var _ultima_direcao: Vector2 = Vector2.RIGHT
var _empurrao: Vector2 = Vector2.ZERO
## Velocidade só do andar (sem o empurrão). Fica separada porque, se o
## empurrão fosse somado em "velocity", ele se acumularia a cada quadro.
var _velocidade_andar: Vector2 = Vector2.ZERO
var _tremor: float = 0.0
var _morto: bool = false

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var hurtbox: HurtBox = $HurtBox
@onready var camera: Camera2D = $Camera2D
@onready var forma_ima: CollisionShape2D = $Coletor/Forma
@onready var sal = $Armas/Sal
@onready var velas = $Armas/Velas
@onready var agua = $Armas/AguaBenta


func _ready() -> void:
	vida = vida_max
	sprite.sprite_frames = Jogo.personagem.quadros  # Francisco ou Maria (escolhido antes da partida)
	sprite.play("parado")
	sprite.offset.y = -sprite.sprite_frames.get_frame_texture("parado", 0).get_height() / 2.0
	hurtbox.recebeu_dano.connect(_on_recebeu_dano)
	$Coletor.area_entered.connect(_on_coletor_area_entered)
	Jogo.tremer.connect(func(i): _tremor = maxf(_tremor, i))
	_atualizar_ima()


func _physics_process(delta: float) -> void:
	if _morto:
		return
	var direcao := Input.get_vector("mover_esquerda", "mover_direita", "mover_cima", "mover_baixo")
	if direcao != Vector2.ZERO:
		_ultima_direcao = direcao

	_recarga = maxf(_recarga - delta, 0.0)
	dash_mudou.emit(1.0 - _recarga / recarga_dash)
	if Input.is_action_just_pressed("dash") and _recarga <= 0.0 and not _dashando:
		_dash()

	if _dashando:
		_velocidade_andar = _direcao_dash * velocidade_dash
		velocity = _velocidade_andar
	else:
		_velocidade_andar = _velocidade_andar.move_toward(direcao * velocidade, aceleracao * delta)
		velocity = _velocidade_andar + _empurrao
	_empurrao = _empurrao.move_toward(Vector2.ZERO, 800.0 * delta)
	move_and_slide()

	if absf(velocity.x) > 5.0:
		sprite.flip_h = velocity.x < 0.0
	_animar(delta, direcao)


func _process(delta: float) -> void:
	_tremor = move_toward(_tremor, 0.0, 25.0 * delta)
	camera.offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * _tremor


## Troca a animação de quadros: "andar" quando se move, "parado" quando não.
func _animar(_delta: float, direcao: Vector2) -> void:
	sprite.play("andar" if direcao != Vector2.ZERO else "parado")
	sprite.scale = sprite.scale.move_toward(Vector2.ONE, _delta * 4.0)  # volta do "squash" do dash


# ------------------------------------------------------------------ dash
func _dash() -> void:
	_dashando = true
	_direcao_dash = _ultima_direcao
	hurtbox.desligada = true
	Jogo.tocar(preload("res://audio/dash.wav"), -4.0)
	sprite.scale = Vector2(1.3, 0.75)  # "squash" no início
	var tempo := 0.0
	while tempo < duracao_dash:
		_rastro()
		await get_tree().create_timer(0.03, false).timeout
		tempo += 0.03
	_dashando = false
	hurtbox.desligada = false
	_recarga = recarga_dash


## Fantasma do sprite que some aos poucos (afterimage).
func _rastro() -> void:
	var f := Sprite2D.new()
	f.texture = sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	f.offset = sprite.offset
	f.flip_h = sprite.flip_h
	f.global_position = sprite.global_position
	f.modulate = Color(0.6, 0.8, 1.0, 0.6)
	f.z_index = -1
	get_parent().add_child(f)
	var tw := f.create_tween()
	tw.tween_property(f, "modulate:a", 0.0, 0.25)
	tw.tween_callback(f.queue_free)


# ---------------------------------------------------------- XP e melhorias
func xp_necessario() -> int:
	return 3 + nivel * 3


func ganhar_xp(quantidade: int) -> void:
	xp += quantidade
	while xp >= xp_necessario():
		xp -= xp_necessario()
		nivel += 1
		Jogo.nivel = nivel
		subiu_nivel.emit()
	xp_mudou.emit(xp, xp_necessario(), nivel)


func nivel_da_melhoria(id: String) -> int:
	return melhorias.get(id, 0)


func aplicar_melhoria(m: Melhoria) -> void:
	melhorias[m.id] = nivel_da_melhoria(m.id) + 1
	match m.id:
		"sal_dano": sal.dano *= 1.25
		"sal_cadencia": sal.intervalo *= 0.85
		"sal_projeteis": sal.projeteis += 1
		"sal_perfura": sal.perfuracao += 1
		"velas": velas.subir_nivel()
		"agua_benta": agua.subir_nivel()
		"velocidade": velocidade *= 1.1
		"vida":
			vida_max += 1
			curar(vida_max)
		"ima":
			raio_ima *= 1.4
			_atualizar_ima()
		"dash": recarga_dash *= 0.8
		"cura": curar(2)


func _atualizar_ima() -> void:
	(forma_ima.shape as CircleShape2D).radius = raio_ima


func _on_coletor_area_entered(area: Area2D) -> void:
	if area.has_method("atrair"):
		area.atrair(self)


# ------------------------------------------------------------------ vida
func curar(quantidade: int) -> void:
	vida = mini(vida + quantidade, vida_max)
	vida_mudou.emit(vida, vida_max)
	Jogo.particulas(global_position + Vector2(0, -12), Color(1, 0.4, 0.4), 8, 50)


func _on_recebeu_dano(dano: float, origem: HitBox) -> void:
	if _morto:
		return
	vida = maxi(vida - int(dano), 0)
	vida_mudou.emit(vida, vida_max)
	_empurrao = (global_position - origem.global_position).normalized() * origem.forca_empurrao
	Jogo.tremer.emit(6.0)
	Jogo.hitstop(0.08)
	Jogo.tocar(preload("res://audio/dano.wav"))
	sprite.modulate = Color(1, 0.3, 0.3)
	var tw := create_tween()
	tw.tween_property(sprite, "modulate", Color.WHITE, 0.15)
	for i in 4:  # pisca durante a invencibilidade
		tw.tween_property(sprite, "modulate:a", 0.3, 0.08)
		tw.tween_property(sprite, "modulate:a", 1.0, 0.08)
	if vida <= 0:
		_morrer()


func _morrer() -> void:
	_morto = true
	hurtbox.set_deferred("monitoring", false)
	Jogo.particulas(global_position + Vector2(0, -12), Color(0.6, 0.1, 0.1), 25, 140)
	var tw := create_tween()
	tw.tween_property(sprite, "rotation", PI / 2.0, 0.3)
	morreu.emit()
	Jogo.terminar(false)
