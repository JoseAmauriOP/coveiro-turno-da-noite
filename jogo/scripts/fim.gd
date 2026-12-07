extends Control


func _ready() -> void:
	var t := int(Jogo.tempo)
	if Jogo.venceu:
		$Caixa/Titulo.text = "AMANHECEU!"
		$Caixa/Titulo.add_theme_color_override("font_color", Color(1.0, 0.85, 0.4))
	else:
		$Caixa/Titulo.text = "VOCÊ FOI ENTERRADO"
		$Caixa/Titulo.add_theme_color_override("font_color", Color(0.9, 0.25, 0.25))
	var texto := "Tempo: %02d:%02d     Nível: %d     Abates: %d" % [t / 60, t % 60, Jogo.nivel, Jogo.abates]
	if Jogo.recorde_novo:
		texto += "\n\nNOVO RECORDE!"
	else:
		texto += "\n\nRecorde: %d abates" % Jogo.recorde_abates
	$Caixa/Texto.text = texto
	$Caixa/Botoes/Novamente.pressed.connect(func(): get_tree().change_scene_to_file("res://cenas/arena.tscn"))
	$Caixa/Botoes/Menu.pressed.connect(func(): get_tree().change_scene_to_file("res://cenas/telas/inicial.tscn"))
	$Caixa/Botoes/Novamente.grab_focus()
