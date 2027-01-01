extends RefCounted
var sets=[[],[]]
var timers={}
func _init():
	add(0,preload("res://abilities/Bowl.tres"))
	add(1,preload("res://abilities/Burst.tres"))
func add(side,ability):
	if sets[side].size()>=4 or ability in sets[side]: return false
	sets[side].append(ability)
	return true
func trigger(side,game,dir):
	for a in sets[side]:
		var key=str(side)+a.title
		if timers.get(key,0)>game.elapsed: continue
		timers[key]=game.elapsed+a.cooldown*(0.72 if game.job()==3 else 1.0)
		a.cast(game,dir,a.power*game.factor(a.title))
