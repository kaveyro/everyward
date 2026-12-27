# Kontrollbild einer Gruppe: blender -b blender/szenen/X.blend --python blender/schau.py -- X
import bpy, sys, math, os
from mathutils import Vector
g = sys.argv[-1]; sc = bpy.context.scene
obs = [o for o in sc.objects if o.type == "MESH"]; keep = [o for o in obs if not o.name[-2:] in ("_1", "_2")]
x = 0
for o in obs:
    o.hide_render = o not in keep
for i, o in enumerate(keep):
    b = [Vector(v) for v in o.bound_box]; lo = Vector(map(min, zip(*b))); hi = Vector(map(max, zip(*b))); s = max(hi - lo); o.scale = [1/s]*3; c = (lo + hi) / 2 / s
    if g[:4] == "tier": o.rotation_euler = (0, 0, -1.1); c = o.rotation_euler.to_matrix() @ c
    o.location = Vector(((i % 4) * 1.1, 0, -(i // 4) * 1.1)) - c
    if hasattr(o.data, "materials"): pass
n = (len(keep) - 1) // 4
cam = bpy.data.objects.new("c", bpy.data.cameras.new("c")); sc.collection.objects.link(cam); sc.camera = cam; cam.data.type = "ORTHO"; cam.data.ortho_scale = 4.4
cam.location = (1.65, -8, 2.2 - n * .55); cam.rotation_euler = (math.radians(75), 0, 0)
su = bpy.data.objects.new("s", bpy.data.lights.new("s", "SUN")); su.data.energy = 4; su.rotation_euler = (.7, .5, 0); sc.collection.objects.link(su)
sc.world.use_nodes = True; sc.world.node_tree.nodes["Background"].inputs[0].default_value = (.35, .4, .5, 1)
sc.render.resolution_x = 1800; sc.render.resolution_y = 460 * (n + 1); sc.cycles.samples = 32
sc.render.filepath = os.path.join(os.path.dirname(bpy.data.filepath), "..", "..", "shots", "netz_" + g + ".png"); bpy.ops.render.render(write_still=True)
