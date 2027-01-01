extends Node3D
const WORLDS=["Lagoon","Ember","Orchid","Canopy","Midnight"]
var p=preload("res://core/Profile.gd").new()
var art=preload("res://world/Art.gd").new()
var ui=preload("res://ui/Console.gd").new()
var world
var cam
var hero
var astro
var motor
var melee
var turret
var rack
var waves
var elapsed=0.0
var hp
var maximum
var immune=0.0
var kills=0
var level=1
var xp=0
var damage=[]
var bonuses={}
var planet=0
var tier=0
var assist=false
var auto_fire=false
var running=false
var pickups=[]
var candles=[]
var gems=0
var gold=0
var next_drop=40
var save_failed=false

func _ready():
	if "--gallery" in OS.get_cmdline_user_args(): p.path="user://gallery.json"
	else: p.restore()
	add_child(ui)
	ui.game=self
	hub()
	if "--gallery" in OS.get_cmdline_user_args(): gallery()

func scene():
	if world: world.queue_free()
	world=Node3D.new()
	add_child(world)
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("09152a")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("b8d4ff")
	env.ambient_light_energy=0.5
	cam=Camera3D.new()
	world.add_child(cam)
	cam.environment=env
	cam.current=true
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	var light=DirectionalLight3D.new()
	world.add_child(light)
	light.rotation_degrees=Vector3(-52,-35,0)
	light.shadow_enabled=true
	light.light_energy=0.98
	hero=art.pivot(world)
	hero.name="NOVA"
	astro=art.duo(hero,int(p.d.dye))

func hub():
	running=false
	scene()
	cam.size=7.4
	cam.position=Vector3(4,3.6,8)
	cam.look_at(Vector3(0,1.35,0))
	for i in 3:
		var disc=MeshInstance3D.new()
		world.add_child(disc)
		disc.mesh=CylinderMesh.new()
		disc.scale=Vector3(1.85-i*0.12,0.07,1.85-i*0.12)
		disc.position.y=-0.34+i*0.13
		disc.material_override=art.mesh(disc,Vector3.ZERO,Vector3.ONE*0.01,"24dcca" if i==1 else "243857").material_override
	ui.home()

func start():
	scene()
	art.terrain(world,planet)
	cam.size=29
	motor=preload("res://combat/Movement.gd").new()
	melee=preload("res://combat/Melee.gd").new()
	turret=preload("res://combat/Turret.gd").new()
	rack=preload("res://abilities/Rack.gd").new()
	waves=preload("res://world/Waves.gd").new(self)
	elapsed=0
	kills=0
	immune=0
	maximum=130+p.rank(2)*4+60*int(job()==4)
	hp=maximum
	level=1
	xp=0
	damage=[0,0,0,0]
	bonuses={}
	gold=0
	gems=0
	next_drop=40
	pickups=[]
	candles=[]
	for i in 3:
		var at=Vector3.BACK.rotated(Vector3.UP,i*TAU/3+randf())*randf_range(7,23)
		candles.append(art.mesh(world,at,Vector3(0.45,3.4,0.45),"ffe045",false,true))
	if tier>=2:
		for i in 120:
			var a=i*TAU/120
			art.mesh(world,Vector3.BACK.rotated(Vector3.UP,a)*21,Vector3(1,0.09,0.14),"ff4360",false,true).rotation.y=a
	running=true
	follow()
	ui.hud()

func job(): return p.d.gear[2]
func factor(key): return 1+0.12*p.d.power.get(key,0)+0.24*bonuses.get(key,0)
func perk(g,i): return p.has_perk(g,i)+p.has_perk(2,i)
func tempo(g): return 1+0.2*perk(g,1)+0.012*p.rank(5)
func follow():
	cam.position=hero.position+Vector3(0,20,15)
	cam.look_at(hero.position)

func hit(e,base,src,push):
	if not running or not e.visible: return
	var value=base
	var blast=false
	if src<2:
		value*=factor(p.STATS[src])*(1+0.04*p.rank(src)+0.15*perk(src,0)+0.5*int(job()==7 and src==0))
		if randf()<0.05+0.01*p.rank(3)+0.1*perk(src,2)+0.2*int(job()==6):
			value*=2+0.04*p.rank(4)
			blast=perk(src,4)>0
	e.knock(push)
	hurt(e,roundi(value),src)
	if blast:
		for other in waves.pool:
			if other.visible and other!=e and other.position.distance_to(e.position)<3:
				hurt(other,roundi(value*0.5),src)

func hurt(e,amount,src):
	damage[src]+=mini(ceili(e.hp),amount)
	e.hp-=amount
	var label=Label3D.new()
	world.add_child(label)
	label.position=e.position+Vector3.UP
	label.text=str(amount)
	label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	label.pixel_size=0.012
	label.modulate=Color("ffda62") if src%2==0 else Color("68faff")
	var t=label.create_tween()
	t.tween_property(label,"position:y",label.position.y+1,0.37)
	t.tween_callback(label.queue_free)
	if e.hp>0: return
	kills+=1
	xp+=1
	gold+=1+e.boss*30
	if e.boss==2: waves.final_dead=true
	if e.boss or randf()<0.04: drop(e.position)
	hp=minf(maximum,hp+perk(src%2,3)+int(job()==0 and kills%5==0)*5)
	e.retire()

func drop(at):
	at.y=0.48
	var gem=art.mesh(world,at,Vector3.ONE*0.45,"ff284f",false,true)
	gem.rotation.z=0.78
	pickups.append(gem)

func shoot(dir,amount,src):
	var b=preload("res://combat/Shot.gd").new()
	world.add_child(b)
	b.position=hero.position+Vector3.UP*1.95+dir*0.65
	b.direction=dir
	b.game=self
	b.damage=amount
	b.source=src
	b.rotation.y=atan2(dir.x,dir.z)
	art.mesh(b,Vector3.ZERO,Vector3(0.15,0.15,0.71),"fff16b" if src==1 else "76faff",true,true)

func slash(dir,radius,angle):
	var blade=hero.get_node("Blade")
	blade.rotation.y=-angle
	var t=blade.create_tween()
	t.tween_property(blade,"rotation:y",angle,0.14)
	t.tween_property(blade,"rotation:y",0.0,0.12)
	var arc=art.pivot(world,hero.position+Vector3.UP*0.6)
	for i in 28:
		var a=angle*(i/13.5-1)
		art.mesh(arc,dir.rotated(Vector3.UP,a)*radius,Vector3(radius*angle/13,0.08,0.15),"43ffee",false,true).rotation.y=hero.rotation.y+a
	var fade=arc.create_tween()
	fade.tween_property(arc,"scale",Vector3.ONE*1.1,0.14)
	fade.tween_callback(arc.queue_free)

func _physics_process(dt):
	if not running: return
	elapsed+=dt
	immune-=dt
	motor.step(hero,dt,(6+p.rank(7)*0.05)*(1.25 if job()==5 else 1.0))
	follow()
	var touch=waves.step(self,dt)
	if tier>=2 and hero.position.length()>21: touch=maxi(1,touch)
	if touch and immune<=0:
		immune=0.6
		if job()!=1 or randf()>0.15: hp-=touch*(8+tier)
	hero.visible=immune<0.4 or int(immune*30)%2==0
	melee.step(self,dt,Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or auto_fire)
	turret.step(self,dt,Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) or auto_fire)
	if elapsed>=next_drop:
		next_drop+=randi_range(35,75)
		for i in 4: drop(hero.position+Vector3.RIGHT.rotated(Vector3.UP,randf()*TAU)*5)
	for list in [pickups,candles]:
		for obj in list.duplicate():
			if obj.position.distance_to(hero.position)<1.7+p.rank(6)*0.12:
				if obj in pickups: gems+=1
				obj.queue_free()
				list.erase(obj)
	ui.refresh()
	if hp<=0 or waves.final_dead: finish(hp>0)
	elif xp>=8+level*4:
		xp-=8+level*4
		level+=1
		get_tree().paused=true
		ui.cards()

func choose(key):
	bonuses[key]=bonuses.get(key,0)+1
	if key=="Repair": hp=minf(maximum,hp+40*factor(key))
	resume()

func resume():
	get_tree().paused=false
	ui.hud()

func persist(): save_failed=not p.save()
func finish(win):
	if not running: return
	get_tree().paused=false
	running=false
	var key=WORLDS[planet]+" T"+str(tier+1)
	var points=int(candles.is_empty())+int(kills>=100)+floori((p.d.kills+kills)/250.0)-floori(p.d.kills/250.0)
	if win and not key in p.d.wins:
		p.d.wins.append(key)
		points+=2
	p.d.kills+=kills
	p.d.points+=points
	p.d.gold+=gold
	p.d.gems+=gems
	p.d.history.push_front([key,"Clear" if win else "Return",int(elapsed),kills,p.item(0),p.item(1),damage,gold,gems,points])
	persist()
	hub()
	ui.page=0
	ui.history()

func _unhandled_key_input(event):
	if not running or not event.pressed or event.echo: return
	if event.keycode==KEY_Q: assist=not assist
	if event.keycode==KEY_F: auto_fire=not auto_fire
	if event.keycode==KEY_ESCAPE:
		get_tree().paused=true
		ui.pause_menu()

func snap(id):
	for i in 4: await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://screens/"+id+".png")
func gallery():
	await snap("hub")
	p.upgrade(0)
	p.upgrade(0)
	p.perk("Cutlass",0)
	p.perk("Cutlass",0)
	for fn in ["skills","perks","enhance"]:
		ui.call(fn)
		await snap(fn)
	start()
	assist=true
	auto_fire=true
	waves.credit=8
	for i in 24:
		waves.pool[i].spawn(Vector3.BACK.rotated(Vector3.UP,i*TAU/24)*randf_range(4,9)+Vector3.UP,68,0)
	await get_tree().create_timer(0.36).timeout
	await snap("arena")
	get_tree().paused=true
	ui.pause_menu()
	await snap("pause")
	ui.cards()
	await snap("draft")
	finish(false)
	await snap("history")
	get_tree().quit()

