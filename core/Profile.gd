extends RefCounted
const PATH="user://pilot.json"
const STATS=["Blade","Cannon","Hull","Critical","Impact","Reload","Magnet","Stride"]
const GROUPS=[
 ["Cutlass","Pike","Anchor","Twin fins","Breaker","Orbit"],
 ["Pulse","Scatter","Needler","Rail","Comet","Swarm"],
 ["Medic","Ghost","Fleet","Prism","Bastion","Runner","Hunter","Smith"]]
const TRAITS=["Heal every 5 KOs","15% evasion","Extra shot","Faster abilities","+60 hull","+25% speed","+20% crit","+50% blade"]
const PERKS=["Power +15%","Tempo +20%","Crit +10%","Repair on KO","Blast on crit"]
const PARENT=[-1,0,0,1,2]
const CARDS=["Bowling ball","Starburst","Blade","Cannon","Repair"]
var d={"version":1,"gold":180,"points":4,"gems":3,"stats":{},"owned":{},"active":{},"gear":[0,0,0],"power":{},"weight":{},"history":[],"kills":0,"wins":[],"dye":0}
var path=PATH

func restore():
	for file in [path,path+".bak"]:
		if FileAccess.file_exists(file):
			var v=JSON.parse_string(FileAccess.get_file_as_string(file))
			if v is Dictionary and v.get("version")==1 and typeof(v.get("gear"))==TYPE_ARRAY and v.gear.size()==3:
				d.merge(v,true)
				for i in 3:
					d.gear[i]=clampi(int(d.gear[i]),0,GROUPS[i].size()-1)
				return

func save():
	var f=FileAccess.open(path+".tmp",FileAccess.WRITE)
	if not f: return false
	f.store_string(JSON.stringify(d,"  "))
	f.close()
	var dir=DirAccess.open("user://")
	if FileAccess.file_exists(path) and dir.rename(path,path+".bak")!=OK: return false
	return dir.rename(path+".tmp",path)==OK

func rank(i):
	return int(d.stats.get(STATS[i],0))

func cost(i):
	return 10+rank(i)*5

func upgrade(i):
	if rank(i)>=60 or d.gold<cost(i) or (i>=4 and rank(i-4)<2): return false
	d.gold-=cost(i)
	d.stats[STATS[i]]=rank(i)+1
	return true

func item(g):
	return GROUPS[g][d.gear[g]]

func perk(key,i):
	var id=str(i)
	var owned=d.owned.get(key,[])
	var active=d.active.get(key,[])
	if not owned.has(id):
		if d.points<1 or (i>0 and not owned.has(str(PARENT[i]))): return false
		d.points-=1
		owned.append(id)
		d.owned[key]=owned
	elif active.has(id): active.erase(id)
	elif active.size()<3: active.append(id)
	else: return false
	d.active[key]=active
	return true

func has_perk(g,i):
	return int(d.active.get(item(g),[]).has(str(i)))

func enhance(key,field):
	if d.gems<1 or d[field].get(key,0)>=10: return
	d.gems-=1
	d[field][key]=d[field].get(key,0)+1

func draw():
	var pool=CARDS.duplicate()
	var result=[]
	for i in 3:
		var weights=PackedFloat32Array()
		for k in pool: weights.append(1+d.weight.get(k,0)*0.5)
		result.append(pool.pop_at(RandomNumberGenerator.new().rand_weighted(weights)))
	return result
