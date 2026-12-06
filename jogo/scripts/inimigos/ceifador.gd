extends Inimigo
## Chefe: o Ceifador. Ciclo de ataques com aviso antes de cada um:
##   PERSEGUIR -> AVISO_INVESTIDA -> INVESTIDA -> PERSEGUIR -> AVISO_RAJADA -> RAJADA
##   -> PERSEGUIR -> INVOCAR ...   Abaixo de 50% de vida, fica mais rápido e agressivo.

enum Estado { PERSEGUIR, AVISO_INVESTIDA, INVESTIDA, AVISO_RAJADA, RAJADA, INVOCAR }

@export var cena_foice: PackedScene
@export var cena_lacaio: PackedScene

var estado: Estado = Estado.PERSEGUIR
var _timer: float = 2.5
var _proximo: int = 0
var _direcao_investida: Vector2
var _furioso: bool = false

@onready var linha_aviso: Line2D = $LinhaAviso


func _ready() -> void:
	super._ready()
	Jogo.chefe_apareceu.emit(self)
	Jogo.tremer.emit(8.0)
	Jogo.tocar(preload("res://audio/rugido.wav"), 2.0, 0.0)


func _velocidade_desejada(delta: float) -> Vector2:
	if alvo == null:
		return Vector2.ZERO
	_timer -= delta
	var ate := alvo.global_position - global_position
	match estado:
		Estado.PERSEGUIR:
			if _timer <= 0.0:
				_escolher_ataque()
			return ate.normalized() * velocidade
		Estado.AVISO_INVESTIDA:
			_direcao_investida = ate.normalized()
			linha_aviso.points = [Vector2(0, -20), _direcao_investida * 260.0 + Vector2(0, -20)]
			linha_aviso.default_color.a = 0.3 + 0.4 * absf(sin(_timer * 25.0))
			if _timer <= 0.0:
				linha_aviso.visible = false
				estado = Estado.INVESTIDA
				_timer = 0.45
				Jogo.tocar(preload("res://audio/dash.wav"), 0.0, 0.0, 0.6)
			return Vector2.ZERO
		Estado.INVESTIDA:
			if _timer <= 0.0:
				_voltar_a_perseguir()
			return _direcao_investida * 480.0
		Estado.AVISO_RAJADA:
			sprite.self_modulate = Color(1, 1, 1).lerp(Color(2, 0.6, 2), 1.0 - _timer / 0.7)
			if _timer <= 0.0:
				sprite.self_modulate = Color.WHITE
				_rajada()
				_voltar_a_perseguir()
			return Vector2.ZERO
	return Vector2.ZERO


func _escolher_ataque() -> void:
	var ataques := [Estado.AVISO_INVESTIDA, Estado.AVISO_RAJADA, Estado.AVISO_INVESTIDA, Estado.INVOCAR]
	estado = ataques[_proximo % ataques.size()]
	_proximo += 1
	match estado:
		Estado.AVISO_INVESTIDA:
			_timer = 0.55 if _furioso else 0.8
			linha_aviso.visible = true
			Jogo.tocar(preload("res://audio/aviso.wav"), -2.0, 0.0)
		Estado.AVISO_RAJADA:
			_timer = 0.7
			Jogo.tocar(preload("res://audio/aviso.wav"), -2.0, 0.0, 0.7)
		Estado.INVOCAR:
			_invocar()
			_voltar_a_perseguir()


func _voltar_a_perseguir() -> void:
	estado = Estado.PERSEGUIR
	_timer = 1.2 if _furioso else 2.2


func _rajada() -> void:
	var quantidade := 16 if _furioso else 10
	var giro := randf() * TAU
	for i in quantidade:
		var f: Projetil = cena_foice.instantiate()
		f.direcao = Vector2.from_angle(giro + TAU * i / quantidade)
		f.global_position = global_position + Vector2(0, -24)
		get_tree().current_scene.add_child(f)
	Jogo.tremer.emit(4.0)


func _invocar() -> void:
	for i in 6:
		var l: Node2D = cena_lacaio.instantiate()
		l.global_position = global_position + Vector2.from_angle(TAU * i / 6.0) * 50.0
		get_parent().add_child(l)
	Jogo.tocar(preload("res://audio/rugido.wav"), -4.0, 0.0, 1.4)


func receber_dano(dano: float, origem: HitBox) -> void:
	super.receber_dano(dano, origem)
	if not _furioso and vida < vida_total * 0.5:
		_furioso = true
		velocidade *= 1.4
		Jogo.mensagem.emit("O Ceifador ficou furioso!")
		Jogo.tremer.emit(6.0)


func _animar(delta: float) -> void:
	_tempo_anim += delta * 4.0
	sprite.position.y = sin(_tempo_anim) * 3.0 - 4.0


func morrer() -> void:
	linha_aviso.visible = false
	for i in 4:
		Jogo.particulas(global_position + Vector2(randf_range(-20, 20), randf_range(-40, 0)), Color(0.5, 0.2, 0.7), 20, 160)
	Jogo.tremer.emit(14.0)
	Jogo.hitstop(0.3)
	super.morrer()
	Jogo.terminar(true)
