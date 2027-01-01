extends RefCounted
var facing=Vector3.BACK
var speed=Vector3.ZERO

func step(body,delta,rate):
	var v=Vector3(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),0,int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W))).normalized()
	speed=speed.move_toward(v*rate,delta*45)
	body.position=(body.position+speed*delta).limit_length(27)
	if v.length()>0:
		facing=v
		body.rotation.y=atan2(v.x,v.z)
