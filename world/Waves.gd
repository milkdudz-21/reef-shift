extends RefCounted
var pool=[]
var credit=6.0
var next_boss=300
var final_dead=false
func _init(game):
	for i in 156:
		var e=preload("res://world/Enemy.gd").new()
		game.world.add_child(e)
		e.lock_rotation=true
		e.can_sleep=false
		game.art.collider(e,0.49)
		e.hull=game.art.drone(e,i)
		e.retire()
		pool.append(e)
func rate(minute):
	return 1.1+minute*0.28
func health(minute,tier):
	return (19+minute*4)*(1+0.26*tier)
func step(g,dt):
	var minute=mini(19,int(g.elapsed/60))
	if g.elapsed<1200: credit=minf(credit+rate(minute)*dt,8)
	else: credit=0
	var touch=0
	for e in pool:
		if e.visible:
			if e.position.y < -3:
				e.position=Vector3.UP*3
				e.linear_velocity=Vector3.ZERO
			if e.chase(g.hero.position,dt,2.25+minute*0.09+g.tier*0.12):
				touch=maxi(touch,1+e.boss)
		elif g.elapsed>=next_boss or (credit>=1 and e!=pool.back()):
			var kind=0
			if g.elapsed>=next_boss:
				kind=2 if next_boss==1200 else 1
				next_boss=999999 if kind==2 else next_boss+300
			else: credit-=1
			var at=g.hero.position+Vector3.BACK.rotated(Vector3.UP,randf()*TAU)*15
			if at.length()>30: at=g.hero.position-g.hero.position.normalized()*15+Vector3.RIGHT*randf_range(-5,5)
			e.spawn(at+Vector3.UP*2,health(minute,g.tier),kind)
	return touch
