extends Sprite2D

var active: bool = true 

func _ready() -> void:
	$AnimatedSprite2D.play("idle")

#When Player touchs the dash refill, then give the player another dash, so that they can dash
func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and active:
		if body.can_dash:
			return
			
		body.can_dash = true
		active = false
		
		frame = 53
		$AnimatedSprite2D.play("use")
		
		$ReplenishTimer.start()


func _on_replenish_timer_timeout() -> void:
	active = true
	frame = 52
