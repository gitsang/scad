# -*- coding: utf-8 -*-
"""读 机架总装.scad 当前参数, 生成 物料表.csv (打印件 BOM)。"""
import re, io, math, os

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
SRC = os.path.join(ROOT, "机架总装.scad")
s = io.open(SRC, encoding="utf-8").read()

def num(name, default):
    m = re.search(r'^\s*%s\s*=\s*([0-9.]+)' % re.escape(name), s, re.M)
    return float(m.group(1)) if m else default

机架 = int(num("机架", 19))
U数  = int(num("U数", 12))
深度 = num("深度", 300)
边宽 = num("边宽", 20)
c    = num("二通本体厚", 6)
边距 = num("打印边距", 5)
m = re.search(r'打印尺寸\s*=\s*\[([0-9.,\s]+)\]', s)
ps = [float(x) for x in m.group(1).split(",")] if m else [300, 300, 300]
U距 = 44.45

单段最大 = max(ps[0], ps[1]) - 边距
左右距 = 529.2 if 机架 == 19 else 300.625
高度距 = U数*U距 + 边宽
前后距 = 深度

def nseg(L): return max(1, math.ceil((L+c)/(单段最大+c)))
nv, nw, nd = nseg(高度距-边宽), nseg(左右距-边宽), nseg(前后距-边宽)
lv = (高度距-边宽-(nv-1)*c)/nv
lw = (左右距-边宽-(nw-1)*c)/nw
ld = (前后距-边宽-(nd-1)*c)/nd

maxU = max(1, int(单段最大//U距))
np_  = max(1, math.ceil(U数/maxU))
base = U数//np_; rem = U数 - base*np_

rows = []
rows.append(["三通", "三通角件", 8, "", '部件="三通"', "8个角部"])
rows.append(["二通", "二通连接件", 4*(nv-1)+4*(nw-1)+4*(nd-1),
             "本体%g+插柱" % c, '部件="二通"', "型材分段接头"])
rows.append(["竖柱段", "型材段-竖直", 4*nv, round(lv,3), '部件="竖柱段"', "每根竖柱%d段x4" % nv])
rows.append(["横梁段", "型材段-横梁", 4*nw, round(lw,3), '部件="横梁段"', "每根横梁%d段x4" % nw])
rows.append(["纵梁段", "型材段-纵梁", 4*nd, round(ld,3), '部件="纵梁段"', "每根纵梁%d段x4" % nd])
if rem > 0:
    rows.append(["立柱段长", "立柱段-%dU" % (base+1), 4*rem, round((base+1)*U距,2), '部件="立柱段长"', "长段"])
    rows.append(["立柱段短", "立柱段-%dU" % base, 4*(np_-rem), round(base*U距,2), '部件="立柱段短"', "短段"])
else:
    rows.append(["立柱段长", "立柱段-%dU" % base, 4*np_, round(base*U距,2), '部件="立柱段长"',
                 "整根" if np_==1 else "分段"])

total = sum(r[2] for r in rows)
out = os.path.join(ROOT, "产物", "物料表.csv")
with io.open(out, "w", encoding="utf-8-sig", newline="") as f:
    f.write("部件,零件名称,打印数量,单件长度mm,导出参数,备注\n")
    for r in rows:
        f.write(",".join(str(x) for x in r) + "\n")
    f.write("合计,,%d,,,\n" % total)
print("BOM -> 物料表.csv  (机架=%d U=%d 深度=%g, 共%d件)" % (机架, U数, 深度, total))
for r in rows:
    print("  %-8s %-12s x%d" % (r[0], r[1], r[2]))
