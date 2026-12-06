extends Control


func _ready() -> void:
	$Controles.hide()
	$Botoes/Jogar.pressed.connect(func(): get_tree().change_scene_to_file("res://cenas/arena.tscn"))
	$Botoes/Controles.pressed.connect($Controles.show)
	$Botoes/Sair.pressed.connect(get_tree().quit)
	$Botoes/Sair.visible = not OS.has_feature("web")  # no navegador não dá pra fechar a página
	$Controles/Caixa/Voltar.pressed.connect($Controles.hide)
	$Recorde.text = "Recorde: %d abates" % Jogo.recorde_abates if Jogo.recorde_abates > 0 else ""
	$Botoes/Jogar.grab_focus()
	# Título "respirando".
	var tw := create_tween().set_loops()
	tw.tween_property($Titulo, "scale", Vector2(1.04, 1.04), 1.2).set_trans(Tween.TRANS_SINE)
	tw.tween_property($Titulo, "scale", Vector2.ONE, 1.2).set_trans(Tween.TRANS_SINE)
