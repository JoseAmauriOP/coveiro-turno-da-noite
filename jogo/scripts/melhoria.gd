class_name Melhoria
extends Resource
## Dados de uma melhoria do level up (padrão "orientado a dados":
## para criar uma nova, basta duplicar um .tres em dados/melhorias/).

@export var id: String
@export var nome: String
@export_multiline var descricao: String
@export var nivel_max: int = 5
## Chance relativa de aparecer no sorteio.
@export var peso: int = 10
@export var cor: Color = Color.WHITE
