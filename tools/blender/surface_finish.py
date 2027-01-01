"""Model-space machining, soft normals, metric texture projection and contact shading."""
import bmesh
from math import radians, tau, cos, sin, sqrt
from mathutils import Vector
from mathutils.bvhtree import BVHTree


def machine(mesh, rounded=False):
    bm = bmesh.new()
    bm.from_mesh(mesh)
    bm.normal_update()
    # Keep fine teeth, hydraulics and the original cutting edges intact.
    edges = [e for e in bm.edges if e.is_manifold and e.calc_length() > .038
             and e.calc_face_angle() > radians(38)
             and all(a.calc_length() > .009 for v in e.verts for a in v.link_edges)]
    if edges and not rounded:
        bmesh.ops.bevel(bm, geom=edges, offset=.0032, segments=2, profile=.54,
                        affect='EDGES', clamp_overlap=True, loop_slide=False)
    bm.normal_update()
    for face in bm.faces:
        face.smooth = True
    for edge in bm.edges:
        edge.smooth = edge.is_manifold and edge.calc_face_angle() < radians(54)
    bm.to_mesh(mesh)
    bm.free()
    mesh.update()


def finish(objects, organic=False, rounded=False):
    # Bake short-range occlusion in bind space. No extra shadow lights or runtime passes.
    coords, faces = [], []
    for obj in objects:
        mesh = obj.data
        if organic:
            for face in mesh.polygons:
                face.use_smooth = len(face.vertices) == 4
        elif obj.name != 'Optics':
            machine(mesh, rounded)
        offset = len(coords)
        coords.extend(v.co.copy() for v in mesh.vertices)
        faces.extend(tuple(i + offset for i in p.vertices) for p in mesh.polygons)
    tree = BVHTree.FromPolygons(coords, faces)
    rays = [(cos(i*tau/7)*.82, sin(i*tau/7)*.82) for i in range(7)]
    for obj in objects:
        if obj.name == 'Optics':
            continue
        mesh = obj.data
        distance = .16 if organic else .095
        occlusion = []
        for v in mesh.vertices:
            n = v.normal
            u = n.orthogonal().normalized()
            w = n.cross(u)
            start = v.co + n*.002
            blocked = 0.
            for a,b in rays:
                hit = tree.ray_cast(start, n*.57 + u*a + w*b, distance)[3]
                if hit is not None:
                    blocked += 1. - hit/distance
            occlusion.append(1. - blocked*.082)
        color = mesh.color_attributes['Tint' if organic else 'Enamel']
        for i, point in enumerate(color.data):
            k = occlusion[i if organic else mesh.loops[i].vertex_index]
            r,g,b,a = point.color
            point.color = (r*k,g*k,b*k,a)
        # Per-face dominant projection in rest coordinates avoids sliding during animation.
        uv = mesh.uv_layers[0]
        uv.name = 'Wear in metres'
        for face in mesh.polygons:
            axis = max(range(3),key=lambda i:abs(face.normal[i]))
            a, b = (axis+1)%3, (axis+2)%3
            for index in face.loop_indices:
                v = mesh.vertices[mesh.loops[index].vertex_index].co
                uv.data[index].uv = (v[a]*1.6,v[b]*1.6)
        mesh.update()
