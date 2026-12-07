extends Node
## "Diretor" de spawn: decide quem nasce, quando e onde.
## A dificuldade sobe ao longo de 5 minutos, com hordas em momentos fixos
## e o chefe no final. Cada inimigo é avisado por uma marca no chão.

@export var zumbi: PackedScene
@export var morcego: PackedScene
@export var zumbi_grande: PackedScene
@export var ceifador: PackedScene
@export var marcador: Texture2D
@export var max_inimigos: int = 130
@export var muro: TileMapLayer

## Eventos programados: segundo -> ação.
var _eventos := {
	15.0: "primeiro_cerco", 20.0: "primeiros_morcegos",
	45.0: "horda_zumbi", 90.0: "elite", 120.0: "horda_morcego",
	165.0: "elite", 200.0: "horda_zumbi", 240.0: "elite", 260.0: "horda_morcego",
	300.0: "chefe",
}
var _acumulado: float = 0.0
var _chefe_vivo: bool = false
var _jogador: Node2D
var _area: Rect2


func _ready() -> void:
	_jogador = get_tree().get_first_node_in_group("jogador")
	var r := muro.get_used_rect()
	var t := muro.tile_set.tile_size
	_area = Rect2(Vector2(r.position * t), Vector2(r.size * t)).grow(-48.0)
	# Começa com ação: um grupo já vindo na direção do jogador.
	_cerco.call_deferred(zumbi, 8, 170.0)


func _physics_process(delta: float) -> void:
	var t := Jogo.tempo_jogo()
	for momento in _eventos.keys():
		if t >= momento:
			_evento(_eventos[momento])
			_eventos.erase(momento)
	# Spawns contínuos: o intervalo cai de 1.0s para 0.18s.
	var intervalo := lerpf(1.0, 0.18, clampf(t / 270.0, 0.0, 1.0))
	if _chefe_vivo:
		intervalo = 1.5
	_acumulado += delta
	while _acumulado >= intervalo:
		_acumulado -= intervalo
		_spawnar(_sortear(t), _ponto_fora_da_tela())


func _sortear(t: float) -> PackedScene:
	var tabela := [[zumbi, 10.0]]
	if t > 20.0: tabela.append([morcego, minf(2.0 + t / 20.0, 8.0)])
	var total := 0.0
	for linha in tabela: total += linha[1]
	var r := randf() * total
	for linha in tabela:
		r -= linha[1]
		if r <= 0.0:
			return linha[0]
	return zumbi


func _evento(nome: String) -> void:
	match nome:
		# Os dois primeiros eventos ensinam o jogo: o anel fechado obriga a usar
		# o dash, e os morcegos mostram que ficar parado não é seguro.
		"primeiro_cerco":
			Jogo.mensagem.emit("Estão cercando você! Aperte ESPAÇO para dar dash.")
			_cerco(zumbi, 10, 150.0)
		"primeiros_morcegos":
			Jogo.mensagem.emit("Morcegos! Eles são rápidos.")
			var ponto := _ponto_fora_da_tela()
			for i in 4:
				_spawnar(morcego, _ponto_valido(ponto + Vector2(randf_range(-30, 30), randf_range(-30, 30))), true)
		"horda_zumbi":
			Jogo.mensagem.emit("Uma horda está cercando você!")
			_cerco(zumbi, 18)
		"horda_morcego":
			Jogo.mensagem.emit("Morcegos!")
			_cerco(morcego, 22)
		"elite":
			_spawnar(zumbi_grande, _ponto_fora_da_tela())
		"chefe":
			Jogo.mensagem.emit("O CEIFADOR CHEGOU")
			_chefe_vivo = true
			_spawnar(ceifador, _ponto_valido(_jogador.global_position + Vector2(0, -150)), true)


## Anel de inimigos em volta do jogador.
func _cerco(cena: PackedScene, quantidade: int, raio: float = 230.0) -> void:
	for i in quantidade:
		var p := _jogador.global_position + Vector2.from_angle(TAU * i / quantidade) * raio
		_spawnar(cena, _ponto_valido(p), true)


func _ponto_fora_da_tela() -> Vector2:
	return _ponto_valido(_jogador.global_position + Vector2.from_angle(randf() * TAU) * randf_range(250.0, 330.0))


## Garante que o ponto está dentro da arena e fora do muro.
func _ponto_valido(p: Vector2) -> Vector2:
	for tentativa in 10:
		var q := p.clamp(_area.position, _area.end)
		if muro.get_cell_source_id(muro.local_to_map(muro.to_local(q))) == -1:
			return q
		p = _jogador.global_position + Vector2.from_angle(randf() * TAU) * randf_range(200.0, 400.0)
	return _jogador.global_position + Vector2(0, -120)


func _spawnar(cena: PackedScene, pos: Vector2, forcar: bool = false) -> void:
	if not forcar and get_tree().get_nodes_in_group("inimigos").size() >= max_inimigos:
		return
	# Aviso no chão antes de nascer (o jogador não toma dano "do nada").
	var m := Sprite2D.new()
	m.texture = marcador
	m.global_position = pos
	m.z_index = -1
	get_parent().add_child(m)
	var tw := m.create_tween()
	m.scale = Vector2(0.2, 0.2)
	tw.tween_property(m, "scale", Vector2.ONE, 0.5)
	tw.tween_callback(func():
		var e: Node2D = cena.instantiate()
		e.global_position = pos
		get_parent().get_node("Entidades").add_child(e)
		Jogo.particulas(pos, Color(0.35, 0.28, 0.2), 6, 60)
		m.queue_free())
