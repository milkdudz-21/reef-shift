extends RefCounted
var wait=0.0
# Reach, minimum forward dot, damage, seconds
const BLADES=[[3.8,-0.32,31,0.55],[6,0.72,40,0.5],[4,-0.5,65,1.1],[3,-0.6,18,0.29],[4.7,0,54,0.85],[3.4,-1,27,0.68]]
func step(game,dt,held):
	wait-=dt
	if not held or wait>0: return
	var spec=BLADES[game.p.d.gear[0]]
	wait=spec[3]/game.tempo(0)
	var dir=game.motor.facing
	for e in game.waves.pool:
		if not e.visible: continue
		var diff=e.position-game.hero.position
		diff.y=0
		if diff.length()<=spec[0]+e.radius and diff.normalized().dot(dir)>=spec[1]:
			game.hit(e,spec[2],0,dir*5)
	game.slash(dir,spec[0],acos(spec[1]))
	game.rack.trigger(0,game,dir)
