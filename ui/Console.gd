extends CanvasLayer
const MINT="66ffdb"
const LIGHT="e7f5ff"
const MUTED="9cb5d0"
const GOLD="ffcb60"
var game
var p
var group=0
var page=0
var status
var meter
var bar
var hud_info
func _ready(): process_mode=Node.PROCESS_MODE_ALWAYS
func clear():
	for c in get_children():
		remove_child(c)
		c.queue_free()
func style(color,border="27405c"):
	var s=StyleBoxFlat.new()
	s.bg_color=Color(color)
	s.border_color=Color(border)
	s.set_border_width_all(1)
	s.set_corner_radius_all(10)
	return s
func box(x,y,w,h,color="101f36",edge="28405b"):
	var n=Panel.new()
	add_child(n)
	n.position=Vector2(x,y)
	n.size=Vector2(w,h)
	n.add_theme_stylebox_override("panel",style(color,edge))
	return n
func label(title,x,y,size=18,color=LIGHT,w=0):
	var l=Label.new()
	add_child(l)
	l.text=title
	l.position=Vector2(x,y)
	l.add_theme_font_size_override("font_size",size)
	l.add_theme_color_override("font_color",Color(color))
	if w:
		l.size.x=w
		l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	return l
func btn(title,x,y,w,h,action,hot=false):
	var b=Button.new()
	add_child(b)
	b.text=title
	b.position=Vector2(x,y)
	b.size=Vector2(w,h)
	b.focus_mode=Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size",17)
	b.add_theme_stylebox_override("normal",style(MINT,MINT) if hot else style("182e49","345370"))
	b.add_theme_stylebox_override("disabled",style("142239","2a415b"))
	b.add_theme_color_override("font_disabled_color",Color("9cadc1"))
	b.add_theme_stylebox_override("hover",style("236373",MINT))
	b.add_theme_color_override("font_color",Color("092535" if hot else LIGHT))
	b.pressed.connect(action)
	return b
func header(title):
	clear()
	p=game.p
	if title!="Dock": box(-6,-6,1292,732,"09152a")
	label("R E E F   /   S H I F T",48,28,20,MINT)
	label("    /    "+title,263,28,20,MUTED)
	label("%d  GOLD       %d  PERK POINTS       %d  RED GEMS"%[p.d.gold,p.d.points,p.d.gems],710,29,17,GOLD,526)
	if title!="Dock": btn("Back to dock",48,636,200,50,home)
	if game.save_failed: label("Save failed. Check disk access.",450,670,17,"ff6868")
func home():
	header("Dock")
	label("NOVA + ASTRO",48,109,39)
	label("CYBORG    /    GECKO",50,169,16,MINT)
	for i in 4:
		btn(["01     Skill rings","02     Loadout & perks","03     Enhancements","04     Run history"][i],48,245+i*72,303,57,[skills,perks,enhance,history][i])
	btn("Dye   /   "+["Solar","Tide","Bloom"][int(p.d.dye)],48,548,303,50,dye)
	box(913,111,322,469)
	label("EXPEDITION",938,138,17,MINT)
	btn(game.WORLDS[game.planet]+"    >",936,188,275,54,cycle_world)
	btn("Tier   %d / 6    >"%(game.tier+1),936,252,275,54,cycle_tier)
	label("Red perimeter active" if game.tier>=2 else "20 min  +  final boss",937,320,16,GOLD)
	for i in 3: label(["NOVA","ASTRO","CLASS"][i]+"     /     "+p.item(i),939,365+i*33,17)
	btn("Launch run    >",936,489,275,62,game.start,true)
	label("WASD    Move         LMB    Swing         RMB    Fire         Q    Auto-aim         F    Auto-fire         ESC    Pause",0,650,17,MUTED,1280)
func cycle_world():
	game.planet=(game.planet+1)%5
	home()
func cycle_tier():
	game.tier=(game.tier+1)%6
	home()
func dye():
	p.d.dye=(int(p.d.dye)+1)%(1+mini(2,int(p.d.kills/50)))
	if p.d.kills<50: label("First dye unlocks at 50 career KOs.",48,606,15,GOLD)
	else:
		game.persist()
		game.hub()
func skills():
	header("Skill rings")
	label("Permanent stats",48,125,37)
	label("Buy two ranks in an inner skill\nto open its outer partner.\nEach skill holds 60 ranks.",50,204,20,MUTED)
	label("PER RANK",50,350,17,MINT)
	label("Blade & cannon     +4% damage\nHull     +4 HP        Critical     +1%\nImpact     +4% crit damage\nReload     +1.2% attack speed\nMagnet     +0.12 m pickup range\nStride     +0.05 m/s",50,393,18)
	var center=Vector2(817,372)
	for r in [137,254]:
		var ring=Line2D.new()
		add_child(ring)
		ring.width=3
		ring.default_color=Color("28506a")
		for j in 129: ring.add_point(center+Vector2.RIGHT.rotated(j*TAU/128)*r)
	label("CORE",771,359,18,MINT,92)
	for i in 8:
		var at=center+Vector2.UP.rotated(i*PI/2)*(137 if i<4 else 254)
		var locked=i>=4 and p.rank(i-4)<2
		var price="Locked" if locked else ("MAX" if p.rank(i)==60 else str(p.cost(i))+" gold")
		btn(p.STATS[i]+"  "+str(p.rank(i))+"\n"+price,at.x-54,at.y-37,108,74,buy.bind(i),not locked and p.d.gold>=p.cost(i)).disabled=locked or p.rank(i)==60 or p.d.gold<p.cost(i)
func buy(i):
	if p.upgrade(i): game.persist()
	skills()
func perks():
	header("Loadout & perks")
	for i in 3: btn(["NOVA","ASTRO","Class"][i],48+i*158,99,148,49,select_group.bind(i),group==i)
	for i in p.GROUPS[group].size():
		btn(p.GROUPS[group][i],48,173+i*55,298,45,equip.bind(i),i==p.d.gear[group])
	var key=p.item(group)
	var active=p.d.active.get(key,[])
	label(key+"    /    "+str(active.size())+" of 3 equipped",555,104,29)
	label(p.TRAITS[p.d.gear[2]] if group==2 else "Each weapon stores its own perk selection.",555,157,18,MUTED)
	var coords=[[838,251],[680,389],[997,389],[680,523],[997,523]]
	for i in range(1,5):
		var line=Line2D.new()
		add_child(line)
		line.width=3
		line.default_color=Color("38748a")
		for j in [i,p.PARENT[i]]: line.add_point(Vector2(coords[j][0],coords[j][1]))
	for i in 5:
		var on=active.has(str(i))
		var owned=p.d.owned.get(key,[])
		var locked=i>0 and not owned.has(str(p.PARENT[i]))
		var title="Unequip" if on else ("Equip" if owned.has(str(i)) else ("Locked" if locked else "Unlock   /   1 point"))
		btn(p.PERKS[i]+"\n"+title,coords[i][0]-124,coords[i][1]-39,248,78,toggle.bind(key,i),on).disabled=locked or (not on and owned.has(str(i)) and active.size()==3) or (not owned.has(str(i)) and p.d.points<1)
	label("Unlock a parent to open both branches. Click an unlocked perk to equip it.",503,637,17,MUTED)
func select_group(i):
	group=i
	perks()
func equip(i):
	p.d.gear[group]=i
	game.persist()
	perks()
func toggle(key,i):
	if p.perk(key,i): game.persist()
	perks()
func enhance():
	header("Enhancements")
	label("Tune your draft",60,102,38)
	label("Each purchase costs one red gem. Weight increases the odds of drawing a card.",60,169,18,MUTED)
	for i in 5:
		var key=p.CARDS[i]
		var y=230+76*i
		label(key,64,y+10,23)
		for j in 2:
			var field=["power","weight"][j]
			var val=p.d[field].get(key,0)
			btn(["Power","Draw weight"][j]+"   +%d%%     /     %d of 10"%[val*[12,50][j],val],375+j*409,y,383,56,boost.bind(key,field)).disabled=val>=10 or p.d.gems<1
func boost(key,field):
	p.enhance(key,field)
	game.persist()
	enhance()
func history():
	header("Run history")
	label("Flight log    /    %d career KOs"%p.d.kills,48,102,35)
	if p.d.history.is_empty(): label("Launch a run to record your first flight.",48,195,20,MUTED)
	for i in mini(5,p.d.history.size()-page*5):
		var a=p.d.history[i+page*5]
		var y=178+i*86
		box(48,y,1180,77)
		label("%s    /    %s     %ds      %d KOs       +%d gold    +%d gems    +%d points"%[a[0],a[1],a[2],a[3],a[7],a[8],a[9]],70,y+9,18,MINT)
		label("Damage      %s   %d       %s   %d       Bowling ball   %d       Starburst   %d"%[a[4],a[6][0],a[5],a[6][1],a[6][2],a[6][3]],70,y+40,17)
	if page>0: btn("Newer",861,636,165,50,scroll.bind(-1))
	if p.d.history.size()>(page+1)*5: btn("Older",1041,636,165,50,scroll.bind(1))
func scroll(n):
	page+=n
	history()
func hud():
	clear()
	box(25,22,1230,64,"09152ae8")
	status=label("",47,39,20)
	meter=box(45,73,1,5,MINT,MINT)
	bar=box(45,80,1,4,GOLD,GOLD)
	box(176,644,928,53,"09152ae8")
	hud_info=label("",178,659,16,MINT,924)
	refresh()
func refresh():
	var g=game
	status.text="%s  /  T%d       %02d:%02d       HP %d / %d       LV %d      %d KOs       %d gold    %d gems     %d / 3 beacons"%[g.WORLDS[g.planet],g.tier+1,int(g.elapsed/60),int(g.elapsed)%60,g.hp,g.maximum,g.level,g.kills,g.gold,g.gems,3-g.candles.size()]
	meter.size.x=maxf(1,1188.0*g.hp/g.maximum)
	bar.size.x=1188.0*g.xp/(8+g.level*4)
	hud_info.text="LMB   NOVA   /   Ball %.1fs        RMB   ASTRO   /   Burst %.1fs        Q   Aim %s       F   Fire %s       Esc   Pause"%[maxf(0,g.rack.timers.get("0Bowling ball",0)-g.elapsed),maxf(0,g.rack.timers.get("1Starburst",0)-g.elapsed),"auto" if g.assist else "manual","auto" if g.auto_fire else "manual"]
func cards():
	clear()
	box(-8,-8,1300,740,"051128dc")
	label("Choose an upgrade",0,132,44,LIGHT,1280)
	var options=p.draw()
	for i in 3:
		var k=options[i]
		var x=125+i*350
		box(x,264,320,245)
		label("0"+str(i+1),x+26,289,17,GOLD)
		label(k,x+26,332,27)
		label("Restore hull" if k=="Repair" else "+24% base damage",x+26,380,18,MUTED)
		btn("Select",x+24,432,272,51,game.choose.bind(k),true)
func pause_menu():
	clear()
	box(399,175,482,350)
	label("Paused",400,222,37,LIGHT,480)
	btn("Resume",450,315,380,58,game.resume,true)
	btn("Bank rewards & return",450,392,380,58,game.finish.bind(false))

