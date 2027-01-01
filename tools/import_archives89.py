"""Build the typed Godot catalog from Mauro's original design package."""
import json
from pathlib import Path

root = Path(__file__).resolve().parents[1]
src = root / "docs/archives89"
out = root / "data/archives89"
data = json.loads((src / "data/armageddon_archives89.json").read_text())
assert data["version"] == "archives89_canon_v3" and data["squad_max"] == 3
assert len(data["realms"]) == data["main_bosses"] == 9
assert data["realms"][0]["boss"]["name"] == "Goliat" and data["realms"][-1]["boss"]["name"] == "Og"
units = {m["name"]: m["id"] for m in data["mecas"]}
assert len(units) == len(set(units.values())) == len(data["mecas"]) == 24
sheets = sorted((src / "art").glob("*.png"))
assert len(sheets) == 13
schemas = {
    "mecas": ("Unit", "tradition reference_type palette silhouette equipment skill role height_m"),
    "jefes": ("Boss", "source visual attack counter concept_scale_m"),
    "subjefes": ("Lieutenant", "source visual mechanic"),
    "tropas": ("Troop", "color visual role"),
    "escenarios": ("Stage", "description"),
    "reinos": ("Realm", "region premise allies revelation"),
}
rows = {key: [] for key in schemas}
prompts = set()
def add(kind, entry, realm, sheet, pattern):
    item = dict(entry)
    item["title"] = item.pop("name", item.get("title"))
    if pattern:
        paths = list((src / "prompts" / kind).glob(pattern + ".md"))
        if kind == "tropas":
            paths = [p for p in paths if p.read_text().startswith("# " + item["title"] + " —")]
        assert len(paths) == 1, (kind, pattern, paths)
        path = paths[0]
        prompts.add(path)
        item.setdefault("id", path.stem)
        item["prompt"] = path.read_text()
    item["realm_id"] = realm
    item["sheet"] = sheet
    rows[kind].append(item)

for i, m in enumerate(data["mecas"]):
    add("mecas", m, "", 1+i//12, m["id"])
allies = []
for i, r in enumerate(data["realms"]):
    key = r["id"]
    assert len(r["levels"]) == len(r["subbosses"]) == 3
    if i < 8:
        allies.extend(units[name.strip()] for name in r["allies"].split(","))
    add("reinos", {k:r[k] for k in ("id","title","region","premise","allies","revelation")}, key, 8, "")
    add("jefes", r["boss"], key, 3, key+"_*")
    for j, sub in enumerate(r["subbosses"],1):
        add("subjefes", sub, key, 4+i//3, f"{key}_{j}_*")
    for troop in r["troops"]:
        add("tropas", troop, key, 7 if i==5 else (9 if i<4 else 10), key+"_*")
    for j, level in enumerate(r["levels"],1):
        assert level["id"] == f"{key}_{j}"
        add("escenarios", level, key, 11+i//3, level["id"])
assert len(allies)==24 and set(allies)==set(units.values())
assert prompts == set((src/"prompts").rglob("*.md")) and len(prompts)==125
assert list(map(len,rows.values())) == [24,9,27,38,27,9]

def quoted(value):
    return json.dumps(value,ensure_ascii=False)
def script(key):
    return f'[ext_resource type="Script" path="res://data/archives89/{key}.gd" id="{key}"]'
lines = ['[gd_resource type="Resource" format=3]',script("catalog")]
catalog = "class_name Archives89\nextends Resource\n\n"
fields = []
for kind,(suffix, attributes) in schemas.items():
    lines.append(script(kind))
    cls = "Archive" + suffix
    code = f"class_name {cls}\nextends Resource\n\n"
    for attr in ["id","title","realm_id","sheet","prompt"]+attributes.split():
        dtype = "int" if attr=="sheet" else "float" if attr in ["height_m","concept_scale_m"] else "String"
        code += f"@export var {attr}: {dtype}\n"
    (out/(kind+".gd")).write_text(code)
    catalog += f"@export var {kind}: Array[{cls}] = []\n"
for kind, items in rows.items():
    refs = []
    for i,item in enumerate(items):
        sid = kind+str(i)
        refs.append(f'SubResource("{sid}")')
        lines.extend(['',f'[sub_resource type="Resource" id="{sid}"]',f'script = ExtResource("{kind}")'])
        lines.extend(f"{k} = {quoted(v)}" for k,v in item.items())
    fields.append(f'{kind} = Array[ExtResource("{kind}")](['+", ".join(refs)+"])")
catalog += "@export var sheets: PackedStringArray\n@export var unlocks: PackedStringArray\n"
(out/"catalog.gd").write_text(catalog)
lines.extend(['','[resource]','script = ExtResource("catalog")',*fields])
for field,values in [('sheets',['res://'+p.relative_to(root).as_posix() for p in sheets]),('unlocks',allies)]:
    lines.append(field+" = PackedStringArray("+", ".join(map(quoted,values))+")")
(out/"catalog.tres").write_text("\n".join(lines)+"\n")
print("Validated 125 prompts, 13 sheets, 9 realms and 24 unlocks")
