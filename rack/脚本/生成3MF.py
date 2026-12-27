# -*- coding: utf-8 -*-
"""单入口: 1)调 OpenSCAD 逐件导出 STL 2)生成物料表 3)按 BOM 打包多对象 3MF。
用法: python 生成3MF.py
"""
import io, os, zipfile, csv, subprocess

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
PLATE = 220.0
GAP   = 5.0
OSC   = os.path.join(ROOT, "tools", "oscad2026", "OpenSCAD-2026.11-RC0-x86-64", "openscad.exe")
SCAD  = os.path.join(ROOT, "机架总装.scad")
STLDIR= os.path.join(ROOT, "产物", "分件STL")
PARTS = ["三通", "二通", "竖柱段", "横梁段", "纵梁段", "立柱段长", "立柱段短"]

def export_stls():
    os.makedirs(STLDIR, exist_ok=True)
    for pt in PARTS:
        out = os.path.join(STLDIR, pt + ".stl")
        r = subprocess.run([OSC, "-o", out, "-D", '部件="%s"' % pt, SCAD], capture_output=True)
        if r.returncode != 0:
            print("export fail", pt, r.stderr.decode(errors="ignore")[-200:])
    print("STL exported ->", len(PARTS), "parts")

export_stls()
import 生成物料表  # 写 物料表.csv

def load_stl(path):
    verts, tris, idx = [], [], {}
    def vid(x, y, z):
        k = (round(x,4), round(y,4), round(z,4))
        if k not in idx:
            idx[k] = len(verts); verts.append(k)
        return idx[k]
    cur = []
    for line in io.open(path, encoding="utf-8", errors="ignore"):
        line = line.strip()
        if line.startswith("vertex"):
            _, x, y, z = line.split()
            cur.append(vid(float(x), float(y), float(z)))
            if len(cur) == 3:
                tris.append(tuple(cur)); cur = []
    return verts, tris

def bbox(v):
    xs=[a[0] for a in v]; ys=[a[1] for a in v]; zs=[a[2] for a in v]
    return min(xs),min(ys),min(zs),max(xs),max(ys),max(zs)

rows = []
with io.open(os.path.join(ROOT, "产物", "物料表.csv"), encoding="utf-8-sig") as f:
    for r in csv.DictReader(f):
        if r["部件"] and r["部件"] != "合计" and r["打印数量"]:
            rows.append((r["部件"], r["零件名称"], int(r["打印数量"])))

objects, items = [], []
oid = 0; cx = cy = rowh = 0.0
for part, name, qty in rows:
    p = os.path.join(STLDIR, part + ".stl")
    if not os.path.exists(p):
        print("skip missing", p); continue
    verts, tris = load_stl(p)
    x0,y0,z0,x1,y1,z1 = bbox(verts)
    w, d = x1-x0, y1-y0
    oid += 1
    vxml = "".join('<vertex x="%.4f" y="%.4f" z="%.4f"/>' % v for v in verts)
    txml = "".join('<triangle v1="%d" v2="%d" v3="%d"/>' % t for t in tris)
    objects.append('<object id="%d" type="model" name="%s"><mesh><vertices>%s</vertices>'
                   '<triangles>%s</triangles></mesh></object>' % (oid, name, vxml, txml))
    for i in range(qty):
        if cx + w > PLATE and cx > 0:
            cx = 0.0; cy += rowh + GAP; rowh = 0.0
        items.append('<item objectid="%d" transform="1 0 0 0 1 0 0 0 1 %.3f %.3f 0"/>'
                     % (oid, cx-x0, cy-y0))
        cx += w + GAP; rowh = max(rowh, d)

model = ('<?xml version="1.0" encoding="UTF-8"?>\n'
         '<model unit="millimeter" xml:lang="zh-CN" '
         'xmlns="http://schemas.microsoft.com/3dmanufacturing/core/2015/02">\n'
         '<resources>%s</resources>\n<build>%s</build>\n</model>' % ("".join(objects), "".join(items)))
ct = ('<?xml version="1.0" encoding="UTF-8"?>\n'
      '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
      '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
      '<Default Extension="model" ContentType="application/vnd.ms-package.3dmanufacturing-3dmodel+xml"/></Types>')
rels = ('<?xml version="1.0" encoding="UTF-8"?>\n'
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
        '<Relationship Target="/3D/3dmodel.model" Id="rel0" '
        'Type="http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel"/></Relationships>')

out = os.path.join(ROOT, "产物", "机架物料.3mf")
with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
    z.writestr("[Content_Types].xml", ct)
    z.writestr("_rels/.rels", rels)
    z.writestr("3D/3dmodel.model", model)
print("3MF -> 机架物料.3mf  objects=%d items=%d" % (len(objects), len(items)))
