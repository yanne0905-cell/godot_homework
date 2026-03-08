extends Area2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	print("硬幣") # Replace d # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.



func _on_body_entered(body: Node2D) -> void:
	print("硬幣") # Replace 
	queue_free()

func _on_property_list_changed() -> void:
	pass # Replace with function body.
