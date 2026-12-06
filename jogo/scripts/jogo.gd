extends Node
## Autoload "Jogo": estado da partida + "event bus" (sinais globais)
## + serviços de game feel (som, hitstop, tremor, números de dano, partículas).

signal tremer(intensidade: float)
signal chefe_apareceu(chefe: Node2D)
signal mensagem(texto: String)

const DURACAO_ATE_CHEFE := 300.0
const ARQUIVO_RECORDE := "user://recorde.cfg"

var tempo: float = 0.0
var abates: int = 0
var nivel: int = 1
var venceu: bool = false
var recorde_abates: int = 0
var recorde_novo: bool = false
var _terminando: bool = false
var _sons_tocando: Dictionary = {}
var _tom_xp: float = 1.0
var _ultimo_xp: float = 0.0


func _ready() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(ARQUIVO_RECORDE) == OK:
		recorde_abates = cfg.get_value("recorde", "abates", 0)


func nova_partida() -> void:
	tempo = 0.0
	abates = 0
	nivel = 1
	venceu = false
	recorde_novo = false
	_terminando = false
	Engine.time_scale = 1.0
	get_tree().paused = false


## Vida dos inimigos cresce em degraus a cada minuto (curva de dificuldade).
func multiplicador_vida() -> float:
	return 1.0 + floorf(tempo / 60.0) * 0.6


func terminar(vitoria: bool) -> void:
	if _terminando:
		return
	_terminando = true
	venceu = vitoria
	if abates > recorde_abates:
		recorde_abates = abates
		recorde_novo = true
		var cfg := ConfigFile.new()
		cfg.set_value("recorde", "abates", abates)
		cfg.save(ARQUIVO_RECORDE)
	tocar(load("res://audio/vitoria.wav" if vitoria else "res://audio/derrota.wav"), 0.0, 0.0)
	await get_tree().create_timer(2.0, true, false, true).timeout
	Engine.time_scale = 1.0
	get_tree().change_scene_to_file("res://cenas/fim.tscn")


func inimigo_mais_proximo(de: Vector2, alcance: float) -> Node2D:
	var melhor: Node2D = null
	var melhor_d := alcance * alcance
	for inimigo in get_tree().get_nodes_in_group("inimigos"):
		var d := de.distance_squared_to(inimigo.global_position)
		if d < melhor_d:
			melhor_d = d
			melhor = inimigo
	return melhor


# ---------------------------------------------------------------- game feel

## Toca um som "solto". Limita cópias simultâneas do mesmo som
## (100 inimigos morrendo juntos não podem estourar o áudio).
func tocar(som: AudioStream, volume_db: float = 0.0, variacao_tom: float = 0.1, tom: float = 1.0) -> void:
	if som == null:
		return
	var chave := som.resource_path
	if _sons_tocando.get(chave, 0) >= 4:
		return
	_sons_tocando[chave] = _sons_tocando.get(chave, 0) + 1
	var p := AudioStreamPlayer.new()
	p.stream = som
	p.volume_db = volume_db
	p.pitch_scale = tom * randf_range(1.0 - variacao_tom, 1.0 + variacao_tom)
	p.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(p)
	p.play()
	p.finished.connect(func():
		_sons_tocando[chave] -= 1
		p.queue_free())


## Som de XP sobe de tom quando você coleta várias em sequência.
func tocar_xp() -> void:
	var agora := Time.get_ticks_msec() / 1000.0
	_tom_xp = minf(_tom_xp + 0.05, 2.0) if agora - _ultimo_xp < 0.4 else 1.0
	_ultimo_xp = agora
	tocar(load("res://audio/xp.wav"), -6.0, 0.0, _tom_xp)


## Congela o jogo por uma fração de segundo: dá "peso" ao impacto.
func hitstop(duracao: float = 0.06) -> void:
	Engine.time_scale = 0.05
	await get_tree().create_timer(duracao, true, false, true).timeout
	if not _terminando or venceu:
		Engine.time_scale = 1.0


func numero_dano(valor: float, pos: Vector2, cor: Color = Color.WHITE) -> void:
	var l := Label.new()
	l.text = str(roundi(valor))
	l.add_theme_font_size_override("font_size", 10)
	l.add_theme_color_override("font_color", cor)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 3)
	l.z_index = 50
	l.position = pos + Vector2(randf_range(-8, 2), -8)
	_adicionar_ao_mundo(l)
	var tw := l.create_tween()
	tw.tween_property(l, "position:y", l.position.y - 14, 0.45).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 0.45).set_delay(0.2)
	tw.tween_callback(l.queue_free)


func particulas(pos: Vector2, cor: Color, quantidade: int = 10, velocidade: float = 90.0) -> void:
	var p := CPUParticles2D.new()
	p.position = pos
	p.emitting = false
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = quantidade
	p.lifetime = 0.45
	p.direction = Vector2.UP
	p.spread = 180.0
	p.initial_velocity_min = velocidade * 0.4
	p.initial_velocity_max = velocidade
	p.gravity = Vector2(0, 220)
	p.scale_amount_min = 2.0
	p.scale_amount_max = 3.5
	p.color = cor
	p.z_index = 20
	p.finished.connect(p.queue_free)
	_adicionar_ao_mundo(p)
	p.emitting = true


func _adicionar_ao_mundo(no: Node) -> void:
	var cena := get_tree().current_scene
	if cena:
		cena.add_child.call_deferred(no)
