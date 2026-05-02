extends Area2D

@onready var animation_player = $AnimationPlayer

func _ready():
	add_to_group("apples")

func _on_body_entered(_body: Node2D) -> void:
	if _body.has_method("apple_collected"):
		_body.apple_collected()
	animation_player.play("pickup")
