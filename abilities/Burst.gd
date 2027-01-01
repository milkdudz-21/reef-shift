extends "res://abilities/Ability.gd"
func cast(game,direction,amount):
	for i in 16:
		game.shoot(direction.rotated(Vector3.UP,i*TAU/16),amount,3)
