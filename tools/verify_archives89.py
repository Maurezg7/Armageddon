"""Check sources, geometry, skins and the playable links of all Archives '89 entries."""
import argparse
from collections import Counter
import json
from pathlib import Path
import struct

ROOT = Path(__file__).resolve().parents[1]
DOCS = ROOT / "docs/archives89"
WORLD = ROOT / "levels/archives89/world/routes.tres"
COUNTS = {"mecas": 24, "jefes": 9, "subjefes": 27, "tropas": 38, "escenarios": 27}


def link(label, path):
    assert path.is_file() and path.stat().st_size, path
    prefix = "" if path.is_relative_to(DOCS) else "../../"
    return f"[{label}]({prefix}{path.relative_to(DOCS if not prefix else ROOT)})"


def inspect(path, human):
    data = path.read_bytes()
    magic, version, length, size, kind = struct.unpack_from("<4sIII4s", data)
    assert (magic, version, length, kind) == (b"glTF", 2, len(data), b"JSON"), path
    doc = json.loads(data[20:20+size])
    assert len(doc["skins"]) == 1 and not doc.get("cameras"), path
    bones = len(doc["skins"][0]["joints"])
    clips = {a["name"] for a in doc["animations"] if a["channels"]}
    if human:
        assert {"special_1", "special_2", "special_3", "ultimate"} <= clips, path
        if path.stem == "merlin":
            assert {"hover", "glide"} <= clips, path
    assert len(clips) == ((32 if path.stem == "merlin" else 30) if human else 15), path
    assert {"run", "idle", "hurt", "dead", "walk"} <= clips, path
    assert ({"swap_in", "swap_out", "jump"} if human else {"slam", "cleave", "charge"}) <= clips, path
    triangles = 0
    for mesh in doc["meshes"]:
        for prim in mesh["primitives"]:
            assert prim.get("mode", 4) == 4, path
            attrs = prim["attributes"]
            assert {"POSITION", "NORMAL", "TEXCOORD_0", "COLOR_0", "JOINTS_0", "WEIGHTS_0"} <= attrs.keys(), path
            assert len({doc["accessors"][i]["count"] for i in attrs.values()}) == 1, path
            count = doc["accessors"][prim["indices"]]["count"]
            assert count > 0 and count % 3 == 0, path
            triangles += count // 3
    return triangles, bones, len(clips)


def registry():
    rows = []
    unique = set()
    powers = set()
    count = Counter()
    atlas = WORLD.read_text()
    for group in COUNTS:
        for file in sorted((DOCS / "prompts" / group).glob("*.md")):
            uid = file.stem
            assert uid not in unique, uid
            unique.add(uid)
            count[group] += 1
            human = group == "mecas"
            source = ROOT / "data/archives89" / ("skills" if human else "story") / (uid + ".tres")
            links = [link("Ficha", file), link("Datos", source)]
            if group == "escenarios":
                assert f'stage_id = &"{uid}"' in atlas, uid
                links.append(link("Ruta", WORLD))
                stats = ("—", "—", "—")
                status = "Integrado · trazado jugable"
            else:
                if not human:
                    profile = source.read_text().split("[resource]")[0]
                    names = [line[8:] for line in profile.splitlines() if line.startswith("title = ")]
                    assert len(names) == (3 if group == "jefes" else 1), uid
                    assert len(names) == profile.count("travel = Vector4("), uid
                    powers.update(names)
                folder = "mecas" if human else "nephilim"
                glb = ROOT / "art/models/archives89" / ("" if human else "creatures") / (uid + ".glb")
                blend = ROOT / "production/blender/models" / folder / (uid + ".blend")
                links.extend([link("Blender", blend), link("GLB", glb)])
                if group == "jefes":
                    links.append(link("Escena", ROOT / "actors/enemies/archives89" / (uid + ".tscn")))
                stats = inspect(glb, human)
                status = "Integrado · prototipo"
            rows.append("| " + " | ".join([group, f"`{uid}`", " · ".join(links), status, *map(str, stats)]) + " |")
    assert count == COUNTS, count
    assert len(powers) == 92, len(powers)
    print("ARCHIVES89", dict(count), "OK")
    return """# Registro de producción de Archives ’89

Revisión local del 1 de enero de 2027 · Equipo de desarrollo de Armageddon con Codex · Godot 4.8 y Blender 4.5.18. La fuente de identidad es cada ficha del paquete de Mauro.

El conteo corresponde a las primitivas trianguladas, articulaciones de la piel y clips con canales del GLB. Los 27 escenarios se construyen en Godot mediante [ArchiveWorld](../../levels/archives89/world/archive_world.gd). No tienen un archivo Blender individual. Las armaduras se cargan con [ArchiveRoster](../../levels/archives89/roster.gd) y los adversarios con [ArchiveStory](../../levels/archives89/story.gd).

[Poderes de los enemigos](PODERES_ENEMIGOS.md) · [Estado, pruebas y límites](PRODUCTION_STATUS.md) · [Prueba de armaduras](../../tests/battalion_test.gd) · [Recorrido](../../tests/story_test.gd) · [Rutas](../../tests/world_test.gd). El estado integrado describe una versión jugable. Continúan pendientes la revisión artística individual, el ajuste de colisiones y la validación final de LOD.

Para comprobar los archivos usá `python3 tools/verify_archives89.py`. El argumento `--write` regenera esta tabla.

| Grupo | ID | Material | Estado | Triángulos | Huesos | Clips |
|---|---|---|---|---:|---:|---:|
""" + "\n".join(rows) + "\n"


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--write", action="store_true")
    args = parser.parse_args()
    report = registry()
    target = DOCS / "REGISTRO_ASSETS.md"
    if args.write:
        target.write_text(report)
    elif report != target.read_text():
        raise SystemExit("El registro difiere de los archivos. Revisar antes de regenerar.")
