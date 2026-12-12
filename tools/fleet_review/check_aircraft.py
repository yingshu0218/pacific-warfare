"""Audit exported Godot display layers with Blender's triangle BVH in background mode.

blender --background --factory-startup --python-exit-code 1 --python \
    tools/fleet_review/check_aircraft.py -- /path/to/aircraft_glbs
Only accepts the untransformed mesh format from export_studies.gd.
"""
from itertools import combinations
import json
from pathlib import Path
import struct
import sys

from mathutils.bvhtree import BVHTree


def geometry(path):
    raw = memoryview(path.read_bytes())
    magic, version, length, size, kind = struct.unpack_from("<4sIII4s", raw)
    if (magic, version, length, kind) != (b"glTF", 2, len(raw), b"JSON"):
        raise ValueError(f"{path} is not a binary glTF 2.0 study")
    doc = json.loads(raw[20:20+size].tobytes())
    data = raw[28+size:]

    def values(index):
        accessor = doc["accessors"][index]
        view = doc["bufferViews"][accessor["bufferView"]]
        start = view.get("byteOffset", 0) + accessor.get("byteOffset", 0)
        fmt = {(5126, "VEC3"): "<3f", (5121, "SCALAR"): "<B", (5123, "SCALAR"): "<H", (5125, "SCALAR"): "<I"}[
            accessor["componentType"], accessor["type"]]
        stride = view.get("byteStride", struct.calcsize(fmt))
        if view["buffer"] != 0 or stride != struct.calcsize(fmt) or "sparse" in accessor:
            raise ValueError("Expected tightly packed Godot export")
        return struct.iter_unpack(fmt, data[start:start+stride*accessor["count"]])

    for node in doc["nodes"]:
        if {"matrix", "translation", "rotation", "scale"} & node.keys():
            raise ValueError("Unexpected transform on " + node["name"])
        if "mesh" not in node:
            continue
        name = node["name"]
        if name.startswith("Livery - ") or "DynamicAirframeNumber" in name:
            continue  # Decals have a deliberate offset to prevent z-fighting.
        primitive, = doc["meshes"][node["mesh"]]["primitives"]
        if primitive.get("mode", 4) != 4:
            raise ValueError("Expected triangles")
        points = list(values(primitive["attributes"]["POSITION"]))
        ids = [row[0] for row in values(primitive["indices"])]
        faces = [(ids[i], ids[i+1], ids[i+2]) for i in range(0, len(ids), 3)]
        yield name, (points, BVHTree.FromPolygons(points, faces, all_triangles=True))


def audit(path):
    layers = dict(geometry(path))
    skin = "Airframe - Painted skin"
    contacts = {name: set() for name in layers}
    for a, b in combinations(layers, 2):
        if layers[a][1].overlap(layers[b][1]):
            contacts[a].add(b)
            contacts[b].add(a)
    reached = set()
    queue = [skin]
    while queue:
        item = queue.pop()
        reached.add(item)
        queue.extend(contacts[item] - reached)
    errors = ["disconnected layer " + name for name in sorted(layers.keys() - reached)]
    for side in ("Port", "Starboard"):
        wing = "Airframe - " + side + " wing"
        trim = "Surface trim - " + side + " cover"
        gear = "Silhouette - " + side + " gear"
        tree = layers[wing][1]
        if wing not in contacts[trim]:
            errors.append(trim + " detached from its wing")
        other = contacts[trim] - {wing, wing+" panels"}
        if other:
            errors.append(trim + " intersects " + str(sorted(other)))
        for name in (trim, gear, "Silhouette - Fairing fillets"):
            if name not in layers:
                continue
            # A downward ray must reach the top skin before the detail.
            for x, y, z in layers[name][0]:
                hit, _, _, _ = tree.ray_cast((x, 20.0, z), (0, -1, 0))
                if hit is None and name == trim:
                    errors.append(name + " extends beyond the wing outline")
                    break
                if hit is not None and hit.y < y - .001:
                    errors.append(name + " visible through the top skin")
                    break
    for name in layers:
        if name.startswith("Propulsion - Propeller "):
            housing = name.replace("Propeller", "Cowling")
            if housing not in contacts[name] or contacts[name] - {housing, skin}:
                errors.append(name + " invalid contact " + str(sorted(contacts[name])))
        if name == "Silhouette - Side contours" and contacts[name] != {skin}:
            errors.append(name + " must only intersect the body")
        if name.startswith("Surface trim - Dorsal"):
            if skin not in contacts[name]:
                errors.append(name + " detached from the body")
            if contacts[name] - {skin, "Airframe - Shell joints"}:
                errors.append(name + " unexpected intersection " + str(sorted(contacts[name])))
    count = sum(key.startswith("Surface trim - ") for key in layers)
    print(path.stem, len(layers), "layers,", count, "trim,", errors or "OK", flush=True)
    return errors, len(layers), count


if __name__ == "__main__":
    folder = Path(sys.argv[sys.argv.index("--")+1])
    paths = sorted(folder.glob("DE-A??-*.glb"))
    if [p.name[:6] for p in paths] != [f"DE-A{i:02d}" for i in range(1, 13)]:
        raise ValueError("Expected precisely one export for each of DE-A01 through DE-A12")
    results = [audit(p) for p in paths]
    print("AIR_CONTACTS", sum(r[1] for r in results), "layers,", sum(r[2] for r in results), "trim")
    if any(r[0] for r in results):
        raise ValueError("Review the disconnected or intersecting mesh layers listed above")
