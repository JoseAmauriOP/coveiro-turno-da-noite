extends "res://scripts/telas/voltar_ao_inicio.gd"
## Tela de configurações: volume de cada canal e tela cheia.
## Herda do script de voltar (botão Voltar e tecla Esc).

# Mesma ordem das opções da lista "Duração da partida".
const DURACOES := [180.0, 300.0]


func _ready() -> void:
	super._ready()  # faz o que o script "pai" já fazia
	# As linhas da tela têm o mesmo nome dos canais: Master, Musica e SFX.
	for canal in Jogo.CANAIS:
		var controle: HSlider = get_node("Caixa/%s/Controle" % canal)
		controle.value = Jogo.volumes[canal]
		_mostrar_porcentagem(canal)
		controle.value_changed.connect(_mudar_volume.bind(canal))
	$Caixa/TelaCheia/Controle.button_pressed = Jogo.tela_cheia
	$Caixa/TelaCheia/Controle.toggled.connect(_mudar_tela_cheia)
	$Caixa/Duracao/Controle.selected = maxi(DURACOES.find(Jogo.duracao), 0)
	$Caixa/Duracao/Controle.item_selected.connect(_mudar_duracao)


func _mudar_volume(valor: float, canal: String) -> void:
	Jogo.volumes[canal] = valor
	Jogo.aplicar_configuracoes()
	_mostrar_porcentagem(canal)
	if canal == "SFX":
		Jogo.tocar(load("res://audio/escolha.wav"))  # amostra do volume dos efeitos


func _mudar_tela_cheia(ligada: bool) -> void:
	Jogo.tela_cheia = ligada
	Jogo.aplicar_configuracoes()


func _mudar_duracao(indice: int) -> void:
	Jogo.duracao = DURACOES[indice]


func _mostrar_porcentagem(canal: String) -> void:
	get_node("Caixa/%s/Valor" % canal).text = "%d%%" % roundi(Jogo.volumes[canal] * 100.0)


## Salva antes de sair da tela.
func voltar() -> void:
	Jogo.salvar_configuracoes()
	super.voltar()
