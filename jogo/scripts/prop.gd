extends StaticBody2D
## Objeto de cenário (lápide, árvore): a origem fica na base, pro Y-Sort funcionar.

func _ready() -> void:
	$Sprite.centered = true
	$Sprite.offset = Vector2(0, -$Sprite.texture.get_height() / 2.0)
