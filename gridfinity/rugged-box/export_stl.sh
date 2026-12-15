#!/usr/bin/env bash
# 交互式导出 rugged box 全部零件 STL
#
# 本脚本不接受命令行参数。运行后从菜单里选一个预设。
# 预设存放在 rugged-box-gridfinity.json（OpenSCAD 参数集文件）。
#
# 用法: ./export_all.sh
#
# 要新增或修改预设：用 OpenSCAD 打开 rugged-box-gridfinity.scad，
# 在 Customizer 里设好数值，然后 "Design > Save parameter set"。
set -e

cd "$(dirname "$0")"

SCAD="rugged-box-gridfinity.scad"
JSON="rugged-box-gridfinity.json"

OSC="${OSC:-/c/Program Files/OpenSCAD/openscad.com}"
[ -x "$OSC" ] || OSC="$(command -v openscad || command -v openscad.com)"
if [ -z "$OSC" ]; then
  echo "[ERROR] 找不到 OpenSCAD，请修改脚本里的 OSC 路径。"
  exit 1
fi
[ -f "$SCAD" ] || { echo "[ERROR] 找不到 $SCAD"; exit 1; }

# ---------- 读取预设列表 ----------
NAMES=()
if [ -f "$JSON" ]; then
  while IFS= read -r line; do
    line="${line%$'\r'}"
    [ -n "$line" ] && NAMES+=("$line")
  done < <(python - "$JSON" <<'PYEOF'
import json, sys
with open(sys.argv[1], encoding='utf-8') as f:
    data = json.load(f)
for name in (data.get('parameterSets') or {}):
    print(name)
PYEOF
)
fi

echo
echo "============================================================"
echo "  Gridfinity Rugged Storage Box - STL 导出"
echo "============================================================"
echo
echo "  0) 使用 $SCAD 里当前保存的数值（不套用任何预设）"
i=1
for n in "${NAMES[@]}"; do
  echo "  $i) 预设: $n"
  i=$((i + 1))
done
echo
if [ ${#NAMES[@]} -eq 0 ]; then
  echo "  [提示] $JSON 里没有预设，只有选项 0 可用。"
  echo
fi

read -r -p "请输入编号 [0]: " CHOICE
[ -z "$CHOICE" ] && CHOICE=0

PRESET=""
OUTDIR="export/scad_defaults"

if [ "$CHOICE" != "0" ]; then
  if ! [[ "$CHOICE" =~ ^[0-9]+$ ]] \
     || [ "$CHOICE" -lt 1 ] || [ "$CHOICE" -gt "${#NAMES[@]}" ]; then
    echo
    echo "[ERROR] \"$CHOICE\" 不在列表里。"
    exit 1
  fi
  PRESET="${NAMES[$((CHOICE - 1))]}"
  OUTDIR="export/$PRESET"
fi

mkdir -p "$OUTDIR"

echo
echo "------------------------------------------------------------"
if [ -n "$PRESET" ]; then
  echo "  预设    : $PRESET"
  echo "  参数    : -p $JSON -P \"$PRESET\""
else
  echo "  预设    : (无) - 使用 $SCAD 里当前保存的数值"
fi
echo "  输出    : $OUTDIR/"
echo "------------------------------------------------------------"
echo

# ---------- 导出全部零件 ----------
for p in bottom top latch stacking_latch handle label; do
  out="$OUTDIR/$p.stl"
  echo "  [$p] 渲染中..."
  if [ -n "$PRESET" ]; then
    "$OSC" -o "$out" -p "$JSON" -P "$PRESET" -D "Part=\"$p\"" "$SCAD" 2>&1 \
      | grep -iE "ECHO.*screw|^(ERROR|WARNING)" | sed "s/^/  [$p] /" || true
  else
    "$OSC" -o "$out" -D "Part=\"$p\"" "$SCAD" 2>&1 \
      | grep -iE "ECHO.*screw|^(ERROR|WARNING)" | sed "s/^/  [$p] /" || true
  fi
  if [ ! -s "$out" ] || [ "$(wc -c < "$out")" -lt 200 ]; then
    echo "  [跳过] 当前配置下没有 $p 零件"
    rm -f "$out"
  else
    echo "  -> $out"
  fi
done

# ---------- 把悬空的小零件下沉到 z=0 ----------
echo
echo "== 修正悬空零件（小零件导出时不在床上）=="
python fix_bed.py "$OUTDIR"

echo
echo "== 完成 =="
ls -la "$OUTDIR"/*.stl
