extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var g=load("res://Main.tscn").instantiate()
	root.add_child(g)
	g.p=preload("res://core/Profile.gd").new()
	var p=g.p
	p.path="user://test-reef.json"
	g.ui.home()
	assert(not p.upgrade(4))
	assert(p.upgrade(0) and p.upgrade(0) and p.upgrade(4))
	assert(not p.perk("Pulse",3))
	for i in 4:
		assert(p.perk("Pulse",i))
		assert(p.perk("Pulse",i)==(i<3))
	assert(p.save() and p.save())
	var copy=preload("res://core/Profile.gd").new()
	copy.path=p.path
	copy.restore()
	assert(copy.rank(4)==1 and copy.d.active.Pulse.size()==3)
	assert(copy.draw().size()==3)
	g.start()
	await physics_frame
	await physics_frame
	for i in range(1,20):
		assert(g.waves.rate(i)>g.waves.rate(i-1))
		assert(g.waves.health(i,0)>g.waves.health(i-1,0))
	var enemy=g.waves.pool[80]
	enemy.spawn(Vector3(0,0.6,5),500,0)
	g.melee.step(g,0.016,true)
	assert(g.rack.timers.size()==1)
	var deadline=g.rack.timers.values()[0]
	g.rack.trigger(0,g,Vector3.RIGHT)
	assert(g.rack.timers.values()[0]==deadline)
	for i in 18: await physics_frame
	print("Ball damage ",g.damage[2]," enemy position ",enemy.position)
	assert(g.damage[2]>0 and enemy.position.z>5)
	enemy.retire()
	await physics_frame
	enemy.spawn(Vector3(0,0.55,2),1,0)
	g.melee.wait=0
	g.melee.step(g,0.016,true)
	assert(not enemy.visible and g.kills>0)
	g.auto_fire=true
	g.assist=true
	for i in 45: await physics_frame
	assert(g.damage[1]+g.damage[3]>0)
	g.elapsed=1199.99
	g.waves.next_boss=1200
	await physics_frame
	await physics_frame
	assert(g.waves.pool.any(func(e): return e.visible and e.boss==2))
	g.finish(false)
	assert(p.d.history.size()==1 and p.d.kills>0)
	print("PASS combat, physics, pooling, waves, progression and persistence")
	quit()
