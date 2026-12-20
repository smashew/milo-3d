extends RefCounted

# A loft connects cross sections along the local Z axis. Each row specifies
# the depth, half width, half height and vertical center of a station.
static func loft(rows:Array,side:=0.0) -> ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var outline:=[Vector2(-.69,1),Vector2(.69,1),Vector2(1,.43),Vector2(1,-.43),Vector2(.69,-1),Vector2(-.69,-1),Vector2(-1,-.43),Vector2(-1,.43)]
	for j in rows.size()-1:
		for i in 8:
			for k in [0,1,2,2,1,3]:
				var p:int=i+k%2
				var q:int=j+(k>>1)
				var a:Vector2=outline[p%8]
				var r:Vector4=rows[q]
				st.set_uv(Vector2(p*.5,float(q)/(rows.size()-1)))
				st.add_vertex(Vector3(r.y*a.x-side*r.w,(r.w if side==0 else 0.)+r.z*a.y,r.x))
	for q in [0,rows.size()-1]:
		var r:Vector4=rows[q]
		for i in 8:
			for k in [0,1,2]:
				var a:Vector2=Vector2.ZERO if k==0 else outline[(i+(k-1 if q else 2-k))%8]
				st.set_uv(a*.5+Vector2.ONE*.5)
				st.add_vertex(Vector3(r.y*a.x-side*r.w,(r.w if side==0 else 0.)+r.z*a.y,r.x))
	st.generate_normals()
	st.index()
	return st.commit()

# Merge rigid parts only. Keep joints, animated pieces and their transforms.
static func weld(parent:Node3D,exclude:Array=[]):
	var groups:={}
	for m in parent.get_children():
		if not m is MeshInstance3D or m in exclude or m.get_child_count() or not m.visible: continue
		var mat=m.material_override
		if not groups.has(mat): groups[mat]=[]
		groups[mat].append(m)
	for mat in groups:
		var items:Array=groups[mat]
		if items.size()<2: continue
		var st:=SurfaceTool.new()
		for m in items:
			st.append_from(m.mesh,0,m.transform)
			parent.remove_child(m)
			m.queue_free()
		var batch:=MeshInstance3D.new()
		batch.mesh=st.commit()
		batch.material_override=mat
		parent.add_child(batch)
