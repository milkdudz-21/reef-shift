extends RigidBody3D
var game
var damage
var life=4.0
var struck={}
func contact(body):
	if body.has_method("knock") and body.visible and not struck.has(body):
		struck[body]=true
		var dir=(body.position-position).normalized()
		dir.y=0.45
		game.hit(body,damage,2,dir*19)
func _physics_process(dt):
	life-=dt
	if life<=0 or position.length()>42: queue_free()
