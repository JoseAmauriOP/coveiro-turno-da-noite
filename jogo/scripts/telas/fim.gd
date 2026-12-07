extends Control
## Usado pelas telas de vitória e de derrota: mostra o resumo da partida.

const CENA_JOGO := "res://cenas/arena.tscn"
const CENA_INICIAL := "res://cenas/telas/inicial.tscn"


func _ready() -> void:
	var t := int(Jogo.tempo)
	var texto := "%s  |  Tempo: %02d:%02d   Nível: %d   Abates: %d" % [Jogo.personagem.nome, t / 60, t % 60, Jogo.nivel, Jogo.abates]
	if Jogo.recorde_novo:
		texto += "\n\nNOVO RECORDE!"
	else:
		texto += "\n\nRecorde: %d abates" % Jogo.recorde_abates
	$Caixa/Texto.text = texto
	$Caixa/Botoes/Novamente.pressed.connect(func(): get_tree().change_scene_to_file(CENA_JOGO))
	$Caixa/Botoes/Inicio.pressed.connect(func(): get_tree().change_scene_to_file(CENA_INICIAL))
	$Caixa/Botoes/Novamente.grab_focus()
