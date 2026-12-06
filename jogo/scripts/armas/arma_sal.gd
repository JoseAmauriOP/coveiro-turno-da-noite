extends Node2D
## Espingarda de sal grosso: mira sozinha no inimigo mais próximo.

@export var cena_projetil: PackedScene
@export var intervalo: float = 0.6
@export var dano: float = 5.0
@export var alcance_mira: float = 230.0
@export var abertura: float = 0.2

var projeteis: int = 1
var perfuracao: int = 0
var _espera: float = 0.0


func _physics_process(delta: float) -> void:
	_espera -= delta
	if _espera > 0.0:
		return
	var alvo := Jogo.inimigo_mais_proximo(global_position, alcance_mira)
	if alvo == null:
		return
	_espera = intervalo
	var direcao := (alvo.global_position + Vector2(0, -10) - global_position).normalized()
	for i in projeteis:
		var p: Projetil = cena_projetil.instantiate()
		p.direcao = direcao.rotated((i - (projeteis - 1) / 2.0) * abertura)
		p.dano = dano
		p.perfuracoes = perfuracao
		p.global_position = global_position + direcao * 8.0
		get_tree().current_scene.add_child(p)
	Jogo.tocar(preload("res://audio/tiro.wav"), -8.0)
	Jogo.tremer.emit(1.0)
