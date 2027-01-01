extends Node3D
var game
var direction
var damage
var source
var life=1.4
func _physics_process(dt):
	life-=dt
	position+=direction*dt*32
	position.y=maxf(0.7,position.y-dt*15)
	for e in game.waves.pool:
		if not e.visible: continue
		var diff=e.position-position
		diff.y=0
		if diff.length()<e.radius+0.24:
			game.hit(e,damage,source,direction*2)
			queue_free()
			return
	if life<=0: queue_free()
