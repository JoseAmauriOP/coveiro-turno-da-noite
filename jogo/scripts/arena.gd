extends Node2D
## Cena principal da partida: liga o jogador ao HUD e à tela de level up,
## limita a câmera à arena e conta o tempo.

@onready var jogador: CharacterBody2D = $Entidades/Jogador
@onready var hud: CanvasLayer = $HUD
@onready var tela_nivel: CanvasLayer = $TelaNivel
@onready var chao: TileMapLayer = $Chao


func _ready() -> void:
	Jogo.nova_partida()
	jogador.vida_mudou.connect(hud.atualizar_vida)
	jogador.xp_mudou.connect(hud.atualizar_xp)
	jogador.dash_mudou.connect(hud.atualizar_dash)
	jogador.subiu_nivel.connect(tela_nivel.enfileirar)
	hud.atualizar_vida(jogador.vida, jogador.vida_max)
	hud.atualizar_xp(0, jogador.xp_necessario(), 1)
	tela_nivel.jogador = jogador
	_limitar_camera()
	_tocar_ambiente()
	Jogo.mensagem.emit("Sobreviva até o Ceifador aparecer. WASD anda, ESPAÇO dá dash.")


## Som de fundo do cemitério (vento), por baixo da música.
## Fica na arena, então some sozinho quando a partida acaba.
func _tocar_ambiente() -> void:
	var ambiente := AudioStreamPlayer.new()
	ambiente.stream = preload("res://audio/ambiente.ogg")
	ambiente.bus = "SFX"
	ambiente.volume_db = -10.0
	add_child(ambiente)
	ambiente.play()


func _process(delta: float) -> void:
	Jogo.tempo += delta


func _limitar_camera() -> void:
	var r := chao.get_used_rect()
	var t := chao.tile_set.tile_size
	var cam: Camera2D = jogador.get_node("Camera2D")
	cam.limit_left = r.position.x * t.x
	cam.limit_top = r.position.y * t.y
	cam.limit_right = r.end.x * t.x
	cam.limit_bottom = r.end.y * t.y
