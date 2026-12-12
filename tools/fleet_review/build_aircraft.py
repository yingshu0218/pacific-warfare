"""Extend the existing fleet review theme with six native views per aircraft."""
import argparse
import json
from pathlib import Path
import shutil
import struct

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
ANGLES = ("angle", "side", "top", "front", "belly", "rear")


def read(path):
    return json.loads(path.read_text(encoding="utf-8"))


def extent(path):
    # The scene exporter bakes native, metre-space geometry into the GLB.
    with path.open("rb") as f:
        magic, version, length, size, kind = struct.unpack("<4sIII4s", f.read(20))
        if (magic, version, length, kind) != (b"glTF", 2, path.stat().st_size, b"JSON"):
            raise ValueError(f"Bad GLB header in {path}")
        doc = json.loads(f.read(size))
    if any(set(node) & {"rotation", "matrix", "scale", "translation"} for node in doc["nodes"]):
        raise ValueError(f"Cannot measure transformed geometry in {path}")
    bounds = [doc["accessors"][p["attributes"]["POSITION"]]
              for mesh in doc["meshes"] for p in mesh["primitives"]]
    return [max(b["max"][i] for b in bounds) - min(b["min"][i] for b in bounds) for i in (0, 2)]


def portable_project(dest, catalog):
    # Keep one source of truth. Copy only the display scripts and scenes
    # needed for this standalone inspection, never the main game settings.
    dest.mkdir(parents=True, exist_ok=True)
    if (dest / "project.godot").exists():
        raise FileExistsError("Use an unused output directory for the standalone project")
    scripts = ["scenes/ships/fleet_studies/surfaces.gd", "showcase/aircraft_gallery/viewer.gd",
               "showcase/aircraft_gallery/viewer.tscn"]
    scripts += ["scripts/presentation/models/" + name + ".gd"
                for name in ("aircraft_numbering", "archive_finish", "archive_finish_hook", "national_paint")]
    scripts += ["aircraft/de_archive/" + name + ".gd" for name in ("skin", "details", "exhibit")]
    scripts += [entry["scene"].removeprefix("res://") for entry in catalog]
    for path in scripts:
        target = dest / path
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(ROOT / path, target)
    data = dest / "data/visual_catalogs/all_exteriors.json"
    data.parent.mkdir(parents=True, exist_ok=True)
    data.write_text(json.dumps(catalog, ensure_ascii=False, indent=2), encoding="utf-8")
    (dest / "project.godot").write_text('''config_version=5
[application]
config/name="Pacific Warfare – Aircraft Gallery"
run/main_scene="res://showcase/aircraft_gallery/viewer.tscn"
[display]
window/size/viewport_width=1440
window/size/viewport_height=900
window/stretch/mode="canvas_items"
[rendering]
renderer/rendering_method="gl_compatibility"
anti_aliasing/quality/msaa_3d=2
''', encoding="utf-8")


def build(photos, models, dest, viewer=None, project=None):
    dest.mkdir(exist_ok=True, parents=True)
    records = read(ROOT / "docs/references/aircraft/de_archive/sources.json")["aircraft"]
    catalog = [r for r in read(ROOT / "data/visual_catalogs/all_exteriors.json")
               if r.get("air_key", "").startswith("DE-A") and not r.get("superseded_by")]
    expected = [f"DE-A{n:02}" for n in range(1, 13)]
    if [r["air_key"] for r in records] != expected or [e["air_key"] for e in catalog] != expected:
        raise ValueError("Check airframe order and catalogue coverage")
    for record, entry in zip(records, catalog):
        key = record["air_key"]
        if record["id"] != entry["id"] or record["label"] != entry["label"]:
            raise ValueError(f"Stale source record for {key}")
        model = models / f"{key}-{entry['id']}.glb"
        record["glb"] = model.name
        record["span"], record["length"] = extent(model)
        shutil.copyfile(model, dest / model.name)
        for view in ANGLES:
            path = photos / f"{key}-{view}.webp"
            if path.stat().st_size < 4096:
                raise ValueError(f"Missing native capture for {key} {view}")
            shutil.copyfile(path, dest / path.name)
    if viewer:
        package = read(viewer / "package.json")
        if (package["name"], package["version"]) != ("@google/model-viewer", "4.1.0"):
            raise ValueError("Supply the unpacked @google/model-viewer 4.1.0 package")
        shutil.copyfile(viewer / "dist/model-viewer.min.js", dest / "model-viewer.min.js")
        shutil.copyfile(viewer / "LICENSE", dest / "model-viewer-LICENSE.txt")
    css = (HERE / "review.html").read_text(encoding="utf-8").split("<style>", 1)[1].split("</style>", 1)[0]
    page = (HERE / "aircraft.html").read_text(encoding="utf-8")
    page = page.replace("/* FLEET THEME */", css).replace("/* VIEWER */false", json.dumps(bool(viewer)))
    page = page.replace("/* RECORDS */[]", json.dumps(records, ensure_ascii=False).replace("<", "\\u003c"))
    (dest / "index.html").write_text(page, encoding="utf-8")
    if project:
        portable_project(project, catalog)
    print(f"Built {len(records)} aircraft, {len(records)*len(ANGLES)} views at {dest}")


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("photos", type=Path)
    cli.add_argument("models", type=Path)
    cli.add_argument("destination", type=Path)
    cli.add_argument("--viewer", type=Path, help="Unpacked npm package for optional online 3D view")
    cli.add_argument("--project", type=Path, help="Create a portable Godot gallery here")
    options = cli.parse_args()
    build(options.photos, options.models, options.destination, options.viewer, options.project)
