class_name FieldGeometry
extends RefCounted
## Una malla compartida por lote para conservar el instanciado del escenario.


static func chamfered_box() -> ArrayMesh:
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var indices := PackedInt32Array()
	var inset := .481
	var coords := [-.5,-inset,inset,.5]
	for axis in 3:
		for s: float in [-1.,1.]:
			var start := vertices.size()
			for row in 4:
				for col in 4:
					var p := Vector3.ZERO
					p[axis] = s*.5
					p[(axis+1)%3] = coords[col] * s
					p[(axis+2)%3] = coords[row]
					var center := p.clampf(-inset,inset)
					var normal := (p-center).normalized()
					vertices.append(center + normal*(.5-inset))
					normals.append(normal)
					if row < 3 and col < 3:
						var k := start + row*4+col
						indices.append_array([k,k+4,k+1,k+1,k+4,k+5])
	var data := []
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX] = vertices
	data[Mesh.ARRAY_NORMAL] = normals
	data[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	return mesh


## Anillo continuo de lomas. El primer borde queda debajo del plano jugable
## y la última hilera cae por detrás de las cumbres.
static func ridges(stage_seed: int, stone: Color, snow: bool) -> ArrayMesh:
	var relief := FastNoiseLite.new()
	relief.seed = stage_seed
	relief.frequency = .028
	relief.fractal_octaves = 5
	relief.fractal_gain = .57
	var terrain := SurfaceTool.new()
	terrain.begin(Mesh.PRIMITIVE_TRIANGLES)
	const SLICES := 256
	const ROWS := 14
	for row in ROWS:
		var t := float(row) / (ROWS - 1)
		var envelope := pow(sin(PI*t), 1.15)
		for i in SLICES:
			var yaw := TAU*i/SLICES
			var dir := Vector2(sin(yaw),cos(yaw))
			var foot := dir*(53.+t*73.)
			var ridge := relief.get_noise_2dv(foot)
			var spur := absf(relief.get_noise_2dv(foot*2.3))
			var height := -6.+envelope*(37.+ridge*34.-spur*9.)
			var tint := stone.lightened(clampf(.1+ridge*.2-spur*.09,0.,.35))
			if snow:
				tint = tint.lerp(Color("#8797a6"),smoothstep(25.,34.,height+spur*10.))
			terrain.set_color(tint)
			terrain.add_vertex(Vector3(foot.x,height,foot.y))
			if row > 0:
				var k := (row-1)*SLICES+i
				var next := (row-1)*SLICES+(i+1)%SLICES
				for vertex: int in [k,next,k+SLICES,next,next+SLICES,k+SLICES]:
					terrain.add_index(vertex)
	terrain.generate_normals()
	return terrain.commit()


## Cada corona está formada por ramas radiales curvadas, con un extremo caído.
static func boughs() -> ArrayMesh:
	var tree := SurfaceTool.new()
	tree.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 17:
		var angle := i*TAU/17.
		var outward := Vector3(sin(angle),0,cos(angle))
		var across := Vector3(outward.z,0,-outward.x)
		var tip := outward*(.76+.22*sin(7.*i)) - Vector3.UP*(.33+.15*cos(i*3.))
		var mid := outward*.51 - Vector3.UP*.067
		var start := Vector3.UP*.47
		var left := mid - across*.26 - Vector3.UP*.14
		var right := mid + across*.26 - Vector3.UP*.14
		for face: Array in [[start,mid,left], [mid,tip,left], [start,right,mid], [mid,right,tip]]:
			for point: Vector3 in face:
				tree.add_vertex(point)
			face.reverse()
			for point: Vector3 in face:
				tree.add_vertex(point)
	tree.generate_normals()
	return tree.commit()


## Una máscara por escenario en vez de calcular distancias por píxel y por cuadro.
static func contact_shade(stage: ArchiveStageMap) -> ImageTexture:
	const SIZE := 256
	const STEP := 64.0/SIZE
	var mask := Image.create_empty(SIZE,SIZE,false,Image.FORMAT_L8)
	mask.fill(Color.WHITE)
	for i in stage.cover.size():
		var block := stage.cover[i]
		var center := Vector2(block.x,block.z) + Vector2(32,32)
		var extent := stage.spans[i]*.5
		var reach := clampf(block.y*.35,.45,1.45)
		var margin := extent + Vector2.ONE*reach
		var first := Vector2i((center-margin)/STEP).max(Vector2i.ZERO)
		var end := Vector2i(((center+margin)/STEP).ceil()).min(Vector2i(SIZE,SIZE))
		for y in range(first.y,end.y):
			for x in range(first.x,end.x):
				var at := (Vector2(x,y)+Vector2(.5,.5))*STEP
				var gap := ((at-center).abs()-extent).max(Vector2.ZERO)
				var occlusion := lerpf(.46,1.,smoothstep(0.,reach,gap.length()))
				mask.set_pixel(x,y,Color.WHITE*minf(occlusion,mask.get_pixel(x,y).r))
	return ImageTexture.create_from_image(mask)
