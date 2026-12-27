# -*- coding: utf-8 -*-
"""从 A1Mini封箱总装.scad 的 echo(BOM|...) 生成 产物/物料表.csv
用法: python 脚本/生成物料表.py
OpenSCAD 路径查找顺序: 环境变量 OPENSCAD -> PATH 中的 openscad -> 常见安装位置
"""
import csv
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SCAD = ROOT / "A1Mini封箱总装.scad"
OUT = ROOT / "产物" / "物料表.csv"


def find_openscad():
    env = os.environ.get("OPENSCAD")
    if env and Path(env).exists():
        return env
    which = shutil.which("openscad") or shutil.which("openscad.com")
    if which:
        return which
    for p in [
        Path(r"C:/Program Files/OpenSCAD/openscad.exe"),
        Path(r"C:/Program Files/OpenSCAD/openscad.com"),
        Path("/Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD"),
        Path("/usr/bin/openscad"),
    ]:
        if p.exists():
            return str(p)
    sys.exit("未找到 OpenSCAD，请设置环境变量 OPENSCAD 指向可执行文件")


def main():
    osc = find_openscad()
    echo_file = OUT.with_suffix(".echo")
    OUT.parent.mkdir(parents=True, exist_ok=True)
    subprocess.run(
        [osc, "-o", str(echo_file), "--export-format", "echo", str(SCAD)],
        check=True, capture_output=True, text=True,
    )
    rows = []
    for line in echo_file.read_text(encoding="utf-8").splitlines():
        m = re.search(r'BOM\|(.+?)\|([0-9.]+[a-z]*)"?', line)
        if m:
            rows.append((m.group(1), m.group(2)))
    with OUT.open("w", newline="", encoding="utf-8-sig") as f:
        w = csv.writer(f)
        w.writerow(["物料", "数量"])
        w.writerows(rows)
    echo_file.unlink(missing_ok=True)
    print(f"已生成 {OUT}（{len(rows)} 项）")


if __name__ == "__main__":
    main()
