extends Node
## Autoload "Jogo": estado da partida + "event bus" (sinais globais)
## + serviços de game feel (som, hitstop, tremor, números de dano, partículas)
## + configurações do jogador (volumes e tela cheia).

signal tremer(intensidade: float)
signal chefe_apareceu(chefe: Node2D)
signal mensagem(texto: String)

const DURACAO_BASE := 300.0  # roteiro das ondas: 5 minutos
const ARQUIVO_RECORDE := "user://recorde.cfg"
const ARQUIVO_CONFIG := "user://configuracoes.cfg"
const CANAIS := ["Master", "Musica", "SFX"]

var volumes: Dictionary = {"Master": 0.8, "Musica": 0.7, "SFX": 0.8}  # de 0.0 a 1.0
var tela_cheia: bool = false
var duracao: float = 300.0  # duração escolhida: 180 ou 300 segundos

## Personagens jogáveis, na ordem em que aparecem na tela de escolha.
const PERSONAGENS := [preload("res://dados/personagens/francisco.tres"), preload("res://dados/personagens/maria.tres")]
## Personagem escolhido para a próxima partida.
var personagem: Personagem = PERSONAGENS[0]

var tempo: float = 0.0
var abates: int = 0
var nivel: int = 1
var venceu: bool = false
var recorde_abates: int = 0
var recorde_novo: bool = false
var _terminando: bool = false
var _sons_tocando: Dictionary = {}
var _musica: AudioStreamPlayer
var _tween_musica: Tween

## Músicas em OGG com loop ligado na importação (arquivo .import).
const MUSICA_NORMAL := preload("res://audio/musica.ogg")
const MUSICA_CHEFE := preload("res://audio/chefe.ogg")
const VOLUME_MUSICA := -8.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # a música não para quando o jogo pausa
	var cfg := ConfigFile.new()
	if cfg.load(ARQUIVO_RECORDE) == OK:
		recorde_abates = cfg.get_value("recorde", "abates", 0)
	carregar_configuracoes()
	_tocar_musica()


## Trilha sonora: fica no autoload para não reiniciar quando a cena muda.
## Quando o Ceifador aparece, troca para a música do chefe.
func _tocar_musica() -> void:
	_musica = AudioStreamPlayer.new()
	_musica.bus = "Musica"
	_musica.volume_db = VOLUME_MUSICA
	add_child(_musica)
	_musica.stream = MUSICA_NORMAL
	_musica.play()
	chefe_apareceu.connect(func(_chefe): trocar_musica(MUSICA_CHEFE))


## Troca a música com fade: a atual abaixa, a nova começa e sobe.
## O tween ignora o time_scale para não travar durante o hitstop.
func trocar_musica(nova: AudioStream, segundos: float = 1.0) -> void:
	if _musica.stream == nova and _musica.playing:
		return
	if _tween_musica:
		_tween_musica.kill()
	_tween_musica = create_tween().set_ignore_time_scale(true)
	_tween_musica.tween_property(_musica, "volume_db", -40.0, segundos / 2)
	_tween_musica.tween_callback(func():
		_musica.stream = nova
		if nova:
			_musica.play())
	_tween_musica.tween_property(_musica, "volume_db", VOLUME_MUSICA, segundos / 2)


## Lê o que o jogador salvou. Sem arquivo (primeira vez), ficam os valores padrão.
func carregar_configuracoes() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(ARQUIVO_CONFIG) == OK:
		for canal in CANAIS:
			volumes[canal] = cfg.get_value("audio", canal, volumes[canal])
		tela_cheia = cfg.get_value("video", "tela_cheia", tela_cheia)
		duracao = cfg.get_value("jogo", "duracao", duracao)
		# Procura o personagem pelo id salvo; se não achar, fica o padrão.
		var id_salvo: String = cfg.get_value("jogo", "personagem", "francisco")
		for p in PERSONAGENS:
			if p.id == id_salvo:
				personagem = p
	aplicar_configuracoes()


## Grava as configurações atuais no computador do jogador.
func salvar_configuracoes() -> void:
	var cfg := ConfigFile.new()
	for canal in CANAIS:
		cfg.set_value("audio", canal, volumes[canal])
	cfg.set_value("video", "tela_cheia", tela_cheia)
	cfg.set_value("jogo", "duracao", duracao)
	cfg.set_value("jogo", "personagem", personagem.id)
	cfg.save(ARQUIVO_CONFIG)


## Faz os valores valerem: volume de cada canal e modo da janela.
func aplicar_configuracoes() -> void:
	for canal in CANAIS:
		var indice := AudioServer.get_bus_index(canal)
		# O volume vai de 0 a 1, mas o Godot trabalha em decibéis.
		AudioServer.set_bus_volume_db(indice, linear_to_db(volumes[canal]))
		AudioServer.set_bus_mute(indice, volumes[canal] <= 0.0)
	var modo := DisplayServer.WINDOW_MODE_WINDOWED
	if tela_cheia:
		modo = DisplayServer.WINDOW_MODE_FULLSCREEN
	if DisplayServer.window_get_mode() != modo:
		DisplayServer.window_set_mode(modo)


func nova_partida() -> void:
	tempo = 0.0
	abates = 0
	nivel = 1
	venceu = false
	recorde_novo = false
	_terminando = false
	Engine.time_scale = 1.0
	get_tree().paused = false
	trocar_musica(MUSICA_NORMAL)  # se saiu no meio da luta com o chefe


## "Relógio do diretor": na partida curta ele corre mais rápido, então
## os mesmos eventos de 5 minutos cabem em 3.
func tempo_jogo() -> float:
	return tempo * DURACAO_BASE / duracao


## Vida dos inimigos cresce em degraus a cada minuto (curva de dificuldade).
func multiplicador_vida() -> float:
	return 1.0 + floorf(tempo_jogo() / 60.0) * 0.6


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
	trocar_musica(null, 0.6)  # silencia a trilha para o jingle de fim aparecer
	tocar(load("res://audio/vitoria.wav" if vitoria else "res://audio/derrota.wav"), 0.0, 0.0)
	await get_tree().create_timer(2.0, true, false, true).timeout
	trocar_musica(MUSICA_NORMAL, 2.0)
	Engine.time_scale = 1.0
	# Se a tela de nível (ou a pausa) abriu nesses 2 segundos, o jogo ficaria
	# pausado e os botões da tela de fim não responderiam.
	get_tree().paused = false
	get_tree().change_scene_to_file("res://cenas/telas/vitoria.tscn" if vitoria else "res://cenas/telas/derrota.tscn")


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
	p.bus = "SFX"
	add_child(p)
	p.play()
	p.finished.connect(func():
		_sons_tocando[chave] -= 1
		p.queue_free())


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
