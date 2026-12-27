# -*- coding: utf-8 -*-
"""单入口: 1)调 OpenSCAD 逐件导出 STL(参考几何) 2)生成物料表。
全采购件方案, 无3D打印, 不再生成打印排板3MF。
用法: python 脚本/生成产物.py
OpenSCAD 查找顺序: 环境变量 OPENSCAD -> 本目录 tools/ 便携版 -> PATH 中的 openscad。"""
import os, shutil, subprocess

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
SCAD = os.path.join(ROOT, "猫别墅总装.scad")
STLDIR = os.path.join(ROOT, "产物", "分件STL")

def find_osc():
    env = os.environ.get("OPENSCAD")
    if env and os.path.exists(env):
        return env
    local = os.path.join(ROOT, "tools", "oscad2026", "OpenSCAD-2026.11-RC0-x86-64", "openscad.exe")
    if os.path.exists(local):
        return local
    for name in ("openscad", "openscad.com", "openscad.exe"):
        p = shutil.which(name)
        if p:
            return p
    raise FileNotFoundError("未找到 OpenSCAD, 请安装或设置环境变量 OPENSCAD 指向可执行文件")
OSC = find_osc()

PARTS = ["角码", "合页", "脚撑", "抽屉", "玻璃门", "立柱", "横梁X", "横梁Y", "层板", "冲孔板"]

def export_stls():
    os.makedirs(STLDIR, exist_ok=True)
    for pt in PARTS:
        out = os.path.join(STLDIR, pt + ".stl")
        r = subprocess.run([OSC, SCAD, "-o", out, "-D", '部件="%s"' % pt, "--render"],
                           capture_output=True)
        if r.returncode != 0 or not os.path.exists(out):
            print("export fail", pt, r.stderr.decode(errors="ignore")[-200:])
    print("STL exported ->", len(PARTS), "parts")

export_stls()
import 生成物料表  # 写 物料表.csv
print("产物完成: 分件STL + 物料表.csv (全采购件, 无打印)")