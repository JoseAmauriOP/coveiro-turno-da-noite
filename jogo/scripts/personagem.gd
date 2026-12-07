class_name Personagem
extends Resource
## Dados de um personagem jogável (mesmo padrão das melhorias: um .tres por
## personagem em dados/personagens/). Os personagens só mudam o visual.

## Identificador usado para salvar a escolha ("francisco", "maria").
@export var id: String
## Nome mostrado na tela de escolha.
@export var nome: String
## Texto curto mostrado na tela de escolha.
@export_multiline var descricao: String
## Animações de quadros do personagem: precisa ter "parado" e "andar".
@export var quadros: SpriteFrames
