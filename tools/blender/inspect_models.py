"""Read exported GLBs and precomputed Blender motion audit. Pack inspection evidence.

python3 tools/blender/inspect_models.py --review /path/to/production --out /path/to/evidence.zip
"""
import argparse
import json
from pathlib import Path
from struct import unpack_from
from zipfile import ZIP_DEFLATED, ZipFile

ROOT = Path(__file__).resolve().parents[2]
CATALOG = ROOT / 'docs/archives89/data/armageddon_archives89.json'
STORY = {'david', 'escipion', 'juana_de_arco'}
VIEWS = ['front', 'side', 'back', 'quarter']


def read_glb(path):
    data = path.read_bytes()
    magic, version, length, size, tag = unpack_from('<4sIII4s', data)
    assert magic == b'glTF' and version == 2 and length == len(data) and tag == b'JSON'
    doc = json.loads(data[20:20+size])
    assert len(doc['meshes']) == 5 and len(doc['skins']) == 1
    assert len(doc['skins'][0]['joints']) == 17
    assert len(doc['animations']) == (32 if path.stem == 'merlin' else 30)
    total = 0
    for mesh in doc['meshes']:
        for primitive in mesh['primitives']:
            assert {'POSITION', 'NORMAL', 'COLOR_0', 'TEXCOORD_0', 'JOINTS_0', 'WEIGHTS_0'} <= primitive['attributes'].keys()
            assert primitive.get('mode', 4) == 4
            total += doc['accessors'][primitive['indices']]['count'] // 3
    return total, {a['name'] for a in doc['animations']}


def pack(review, destination, audits=None):
    units = json.loads(CATALOG.read_text())['mecas']
    assert len(units) == 24
    report = ['# Armageddon · Mechanical Archives ’89', '',
              '## Revisión de las 24 armaduras humanas', '',
              'Cada carpeta contiene las vistas frontal, lateral, posterior y tres cuartos del mismo modelo. Las tres unidades del prólogo usan Cycles con iluminación de estudio. Las otras 21 usan Workbench con color por vértice para revisar formas, piezas y paleta. La iluminación final depende de Godot.', '',
              'Los modelos comparten un chasis articulado de 17 huesos. Los perfiles cambian la silueta, el casco, los colores, los accesorios o las armas. Cada unidad tiene 30 clips, con cuatro artes de arma. Merlin suma dos de levitación. Las variantes de equipo se distinguen por su geometría. Los nombres internos Plate sword y Sling designan los dos lotes de equipo heredados de David.', '',
              'Las medidas están en metros. La altura total incluye antenas, soportes y armas en reposo. Las columnas LOD1 y LOD2 describen las copias de trabajo con reducción de polígonos en Blender. El GLB lleva la geometría LOD0. El motor puede generar sus propias simplificaciones al importar.', '',
              '| Unidad | Alto total | LOD0 | LOD1 | LOD2 |', '|---|---:|---:|---:|---:|']
    with ZipFile(destination, 'w', ZIP_DEFLATED) as z:
        for unit in units:
            uid = unit['id']
            base = review / uid if uid in STORY else review / 'mecas' / uid
            if audits is not None:
                audit = audits / uid / (uid+".json")
            else:
                audit = base / (uid+".json") if uid in STORY else base.parent / (uid+".json")
            measurements = json.loads(audit.read_text())
            source = ROOT / 'production/blender/models/mecas' / (uid+'.blend')
            assert source.is_file() and source.stat().st_size > 10000, source
            tri, clips = read_glb(ROOT / 'art/models/archives89' / (uid+'.glb'))
            assert set(measurements['actions']) == clips
            assert tri == measurements['triangles'][0], (uid, tri, measurements['triangles'])
            assert all(values[0] >= -.015 and values[2] >= -.015 for values in measurements['contacts'].values())
            assert len(measurements['contacts']) == (15 if uid == "merlin" else 13)
            for view in VIEWS:
                path = base / (view+'.png')
                assert path.read_bytes()[:8] == b'\x89PNG\r\n\x1a\n'
                z.write(path, uid+'/'+path.name)
            z.write(audit, uid+'/'+audit.name)
            report.append('| %s | %.3f | %d | %d | %d |' % (unit['name'], measurements['height_rest'], *measurements['triangles']))
        report += ['', '## Cómo interpretar los datos', '',
                   'El JSON de cada unidad incluye el listado de acciones y las métricas de 13 clips (15 en Merlin) muestreados cuadro a cuadro a 30 FPS. En contacts, cada fila contiene el mínimo y el máximo de la suela más baja, el mínimo del equipo de la mano derecha y la cota máxima del casco. Las correcciones se calculan en el espacio del esqueleto y las magnitudes de la tabla se expresan en metros.', '',
                   'La inspección automática comprueba estructura GLB, atributos de vértice, conteo de triángulos y clips. El límite de penetración de la prueba de apoyo es de 1,5 cm. La carrera permite instantes con ambos pies en el aire.', '',
                   '## Alcance de la revisión', '',
                   'Los sistemas hidráulicos y las piezas de equipo son representaciones visuales con anclajes rígidos. Los drones se muestran acoplados y el estandarte queda fijo al mástil. La proyección UV métrica y el color por vértice permiten editar el acabado. Quedan por revisar manualmente las intersecciones entre accesorios y cuerpo durante los giros, el contacto del arma izquierda y la legibilidad de todas las combinaciones en combate. El reparto de clips y la silueta requieren aprobación artística.', '',
                   'La autoría de los conceptos corresponde al material de Archives ’89 aportado al proyecto. Los modelos se generan localmente con los scripts incluidos en el proyecto. No se incorporaron bibliotecas de modelos externas.']
        z.writestr('LEEME.md', '\n'.join(report)+'\n')
    with ZipFile(destination) as z:
        assert z.testzip() is None
        print('PASS', len(z.namelist()), 'files, 24 sources, 24 GLBs, 96 views, 722 animation entries')


if __name__ == '__main__':
    p = argparse.ArgumentParser()
    p.add_argument('--review', type=Path, required=True)
    p.add_argument('--out', type=Path, required=True)
    p.add_argument('--audits', type=Path, help='Optional folder with ID/ID.json motion audits')
    args = p.parse_args()
    pack(args.review, args.out, args.audits)
