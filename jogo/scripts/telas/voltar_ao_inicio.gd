extends Control
## Script reaproveitado pelas telas que têm um botão Voltar para a tela inicial.

const CENA_INICIAL := "res://cenas/telas/inicial.tscn"


func _ready() -> void:
	$Caixa/Voltar.pressed.connect(voltar)
	$Caixa/Voltar.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):  # tecla Esc
		voltar()


func voltar() -> void:
	get_tree().change_scene_to_file(CENA_INICIAL)
