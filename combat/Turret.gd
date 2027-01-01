extends RefCounted
var wait=0.0
var aim=Vector3.BACK
# Shot count, spread, base damage, delay
const GUNS=[[1,0,13,0.17],[5,0.14,11,0.57],[1,0,7,0.08],[1,0,66,0.7],[2,0.06,30,0.49],[7,0.25,9,0.46]]
func step(game,dt,held):
	var cam=game.cam
	var m=game.get_viewport().get_mouse_position()
	var point=Plane(Vector3.UP,0).intersects_ray(cam.project_ray_origin(m),cam.project_ray_normal(m))
	if game.assist:
		var best=INF
		for e in game.waves.pool:
			if e.visible and e.position.distance_squared_to(game.hero.position)<best:
				best=e.position.distance_squared_to(game.hero.position)
				point=e.position
	point.y=0
	if point.distance_to(game.hero.position)>0.05: aim=(point-game.hero.position).normalized()
	game.astro.global_rotation=Vector3(0,atan2(aim.x,aim.z),0)
	wait-=dt
	if not held or wait>0: return
	var gun=GUNS[game.p.d.gear[1]]
	wait=gun[3]/game.tempo(1)
	var n=gun[0]+int(game.job()==2)
	for i in n:
		game.shoot(aim.rotated(Vector3.UP,(i-(n-1)*0.5)*maxf(0.07,gun[1])),gun[2],1)
	game.rack.trigger(1,game,aim)

