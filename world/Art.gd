extends RefCounted
var materials={}
func mesh(parent,at,size,color,round_shape=false,glow=false):
	var m=MeshInstance3D.new()
	parent.add_child(m)
	m.mesh=SphereMesh.new() if round_shape else BoxMesh.new()
	if round_shape:
		m.mesh.radial_segments=12
		m.mesh.rings=6
		m.mesh.height=1
	m.scale=size
	m.position=at
	var key=color+str(glow)
	if not materials.has(key):
		var mat=StandardMaterial3D.new()
		mat.albedo_color=Color(color)
		mat.roughness=0.38
		mat.emission_enabled=glow
		mat.emission=Color(color)
		mat.emission_energy_multiplier=0.8
		materials[key]=mat
	m.material_override=materials[key]
	return m
func collider(parent,r):
	var c=CollisionShape3D.new()
	c.shape=SphereShape3D.new()
	c.shape.radius=r
	parent.add_child(c)
func pivot(parent,at=Vector3.ZERO):
	var n=Node3D.new()
	parent.add_child(n)
	n.position=at
	return n
func drone(parent,i):
	var n=pivot(parent)
	mesh(n,Vector3.ZERO,Vector3(2,1.8,2),["a02260","7034bc","d95042"][i%3],true)
	mesh(n,Vector3(0,0.38,0.69),Vector3(1.4,0.65,0.65),"271537",true)
	mesh(n,Vector3(0,0.45,0.96),Vector3(0.81,0.25,0.24),"ffda70",false,true)
	for s in [-1,1]:
		mesh(n,Vector3(s*0.82,0.56,-0.1),Vector3(0.34,1.15,0.46),"fa5977").rotation.z=-s*0.55
	return n
func duo(n,dye):
	var armor=["ff682e","14ced0","fa418c"][dye]
	for s in [-1,1]:
		mesh(n,Vector3(s*0.36,0.48,0),Vector3(0.46,0.85,0.5),"202542")
		mesh(n,Vector3(s*0.36,0.2,0.12),Vector3(0.55,0.4,0.8),armor)
		mesh(n,Vector3(s*0.85,1.36,0),Vector3(0.62,0.74,0.85),armor).rotation.z=s*0.23
		mesh(n,Vector3(s*0.94,0.98,0.24),Vector3(0.51,0.63,0.61),"344467")
	mesh(n,Vector3(0,1.15,0),Vector3(1.3,1,0.88),"f4e7ce")
	mesh(n,Vector3(0,1.54,0.34),Vector3(0.87,0.76,0.78),"964b37",true)
	mesh(n,Vector3(0,1.61,0.65),Vector3(0.9,0.27,0.23),"112345")
	mesh(n,Vector3(-0.2,1.62,0.78),Vector3(0.29,0.1,0.06),"49fff7",false,true)
	var arm=pivot(n,Vector3(-0.95,1,0.45))
	arm.name="Blade"
	mesh(arm,Vector3(0,0,1.14),Vector3(0.22,0.18,2.35),"62fffa",false,true)
	mesh(arm,Vector3(0,0,0.2),Vector3(0.68,0.25,0.16),"ffbc42")
	var a=pivot(n,Vector3(0,1.93,-0.14))
	a.name="Astro"
	mesh(a,Vector3.ZERO,Vector3(0.68,0.87,0.65),"3848a1",true)
	for i in 9:
		mesh(a,Vector3(sin(i*0.55)*0.42,-0.09-i*0.04,-0.24-i*0.14),Vector3.ONE*(0.36-i*0.026),"7cd641" if i%2 else "1ca673",true)
	mesh(a,Vector3(0,0.44,0.16),Vector3(1,0.67,1.04),"a7ee47",true)
	mesh(a,Vector3(0,0.34,0.55),Vector3(0.76,0.27,0.53),"f9f7ac",true)
	for s in [-1,1]:
		mesh(a,Vector3(s*0.35,0.6,0.38),Vector3.ONE*0.37,"ffbf32",true)
		mesh(a,Vector3(s*0.37,0.64,0.51),Vector3(0.1,0.27,0.12),"10152a",true)
		mesh(a,Vector3(s*0.46,0,0.28),Vector3(0.23,0.25,0.52),"94ea42",true)
	mesh(a,Vector3(0.44,0.1,0.85),Vector3(0.32,0.32,1.2),"202648")
	mesh(a,Vector3(0.44,0.1,1.39),Vector3(0.36,0.38,0.23),"ffe955",false,true)
	return a
func terrain(world,planet):
	var floor_body=StaticBody3D.new()
	world.add_child(floor_body)
	var c=CollisionShape3D.new()
	floor_body.add_child(c)
	c.shape=BoxShape3D.new()
	c.shape.size=Vector3(100,1,100)
	c.position.y=-0.5
	var shades=[["114356","15495c"],["50253f","572942"],["352762","392c68"],["245440","285944"],["263150","293555"]][planet]
	for x in range(-10,11):
		for z in range(-10,11):
			mesh(world,Vector3(x*4,-0.12,z*4),Vector3(3.99,0.22,3.99),shades[(x+z)&1])
	for i in 144:
		var angle=i*TAU/144
		var dir=Vector3.BACK.rotated(Vector3.UP,angle)
		mesh(world,dir*27,Vector3(1,0.05,0.12),"4cf6d3",false,true).rotation.y=angle
		var h=randf_range(1,6)
		mesh(world,dir*randf_range(31,36),Vector3(1.5,h,1.5),shades[0]).rotation.z=0.3
		var pos=dir*randf_range(2,29)
		for j in 3:
			mesh(world,pos+Vector3.RIGHT*j*0.16,Vector3(0.1,randf_range(0.2,0.83),0.12),"28aaad" if i%3 else "d16ab2").rotation.z=j*0.5-0.5
