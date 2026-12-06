extends HitBox
## Poça de água benta: dano contínuo enquanto o inimigo pisa nela.

@export var duracao: float = 3.0


func _ready() -> void:
	modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 1.0, 0.15)
	tw.tween_interval(duracao)
	tw.tween_property(self, "modulate:a", 0.0, 0.4)
	tw.tween_callback(queue_free)
