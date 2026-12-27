// ============================================================
//  组件：2020 铝型材（单根，长度参数化）
//  标准 T 槽：窄唇口 + 宽腔(下角被对角筋削斜) + 中心孔 + 圆角四角
// ============================================================

/* [型材] */
长度   = 200;        // [20:10:600] 型材长度
边宽   = 20;         // 2020 边宽
中心孔 = 4.2;        // 中心孔
宽腔宽 = 11;         // T 槽宽腔宽
唇口宽 = 6;          // T 槽口宽
唇厚   = 1.8;        // 唇口厚
宽腔深 = 4.0;        // 宽腔深
筋宽   = 2.5;        // 对角加强筋宽
圆角   = 1.5;        // 外角圆角
$fn    = 48;

module cavity2d() { translate([0, 边宽/2-唇厚-宽腔深/2]) square([宽腔宽, 宽腔深], center=true); }
module slot_void() {
    translate([0, 边宽/2-唇厚/2]) square([唇口宽, 唇厚], center=true);
    cavity2d();
}
module profile_2020() {
    difference() {
        intersection() {
            offset(r=圆角) square([边宽-2*圆角, 边宽-2*圆角], center=true);
            union() {
                difference() {
                    offset(r=圆角) square([边宽-2*圆角, 边宽-2*圆角], center=true);
                    for (a=[0,90,180,270]) rotate(a) slot_void();
                }
                for (a=[45,135,225,315]) rotate(a) square([筋宽, 边宽*2], center=true);
            }
        }
        circle(d=中心孔);
    }
}

linear_extrude(height=长度) profile_2020();
