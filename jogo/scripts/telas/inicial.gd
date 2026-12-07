extends Control
## Tela inicial: a primeira cena do jogo.

const CENA_ESCOLHA := "res://cenas/telas/escolha_personagem.tscn"
const CENA_COMANDOS := "res://cenas/telas/comandos.tscn"
const CENA_CREDITOS := "res://cenas/telas/creditos.tscn"
const CENA_CONFIGURACOES := "res://cenas/telas/configuracoes.tscn"


func _ready() -> void:
	$Botoes/Jogar.pressed.connect(_ir_para.bind(CENA_ESCOLHA))
	$Botoes/Comandos.pressed.connect(_ir_para.bind(CENA_COMANDOS))
	$Botoes/Configuracoes.pressed.connect(_ir_para.bind(CENA_CONFIGURACOES))
	$Botoes/Creditos.pressed.connect(_ir_para.bind(CENA_CREDITOS))
	$Botoes/Sair.pressed.connect(get_tree().quit)
	$Botoes/Sair.visible = not OS.has_feature("web")  # no navegador não dá para fechar a página
	if Jogo.recorde_abates > 0:
		$Recorde.text = "Recorde: %d abates" % Jogo.recorde_abates
	$Botoes/Jogar.grab_focus()  # permite jogar só com o teclado


## Toca o som de escolha e troca de cena.
func _ir_para(cena: String) -> void:
	Jogo.tocar(load("res://audio/escolha.wav"))
	get_tree().change_scene_to_file(cena)
