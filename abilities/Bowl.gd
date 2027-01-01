extends "res://abilities/Ability.gd"
func cast(game,direction,amount):
	var ball=preload("res://abilities/Ball.gd").new()
	game.world.add_child(ball)
	ball.game=game
	ball.damage=amount
	ball.mass=16
	ball.collision_layer=4
	ball.collision_mask=3
	ball.contact_monitor=true
	ball.max_contacts_reported=32
	ball.continuous_cd=true
	ball.position=game.hero.position+direction*1.6+Vector3.UP*1.32
	game.art.collider(ball,1.3)
	game.art.mesh(ball,Vector3.ZERO,Vector3.ONE*2.6,"8855fa",true)
	for offset in [Vector3(-0.27,1.22,0),Vector3(0.27,1.22,0),Vector3(0,1.1,0.55)]:
		game.art.mesh(ball,offset,Vector3.ONE*0.35,"161039",true)
	ball.linear_velocity=direction*20
	ball.angular_velocity=Vector3.UP.cross(direction)*15
	ball.body_entered.connect(ball.contact)
