extends RigidBody3D
var hp
var radius
var stagger=0.0
var boss=0
var hull
func retire():
	hide()
	freeze=true
	set_deferred("collision_layer",0)
	set_deferred("collision_mask",0)
func spawn(at,health,kind):
	position=at
	boss=kind
	radius=[0.49,1.0,1.6][kind]
	hp=health*[1,18,55][kind]
	hull.scale=Vector3.ONE*radius
	get_child(0).shape.radius=radius
	stagger=0
	freeze=false
	linear_velocity=Vector3.ZERO
	sleeping=false
	collision_layer=2
	collision_mask=7
	show()
func knock(push):
	stagger=0.38
	apply_central_impulse(push/(1+boss*2))
func chase(target,dt,speed):
	stagger-=dt
	var v=target-position
	v.y=0
	if stagger<=0:
		var goal=v.normalized()*speed
		goal.y=linear_velocity.y
		linear_velocity=linear_velocity.move_toward(goal,dt*18)
		hull.rotation.y=atan2(v.x,v.z)
	return v.length()<radius+0.88
