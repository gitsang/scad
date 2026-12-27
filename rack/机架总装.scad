// ============================================================
//  机架总装：2020 铝型材框架（三通角件）+ 4 根钣金机柜立柱
//  立柱底翼贴铝型材内侧面，安装面（方孔）朝机架前/后。
//  左右铝型材中心距 = 安装孔距 + 64.5
//  仅 Preview 装配模式；分件导出用 生成3MF.py 脚本。
// ============================================================

/* [机架] */
机架 = 10;          // [10,19] 机架尺寸(寸)
U数  = 3;           // [1:42]  U 数
深度 = 200;         // [100:10:600] 前后铝型材中心距

/* [导出部件] */
部件 = "总装";      // [总装,立柱,三通,二通,竖柱段,横梁段,纵梁段,立柱段长,立柱段短,中段剖,插接剖,纵剖,配合,爆炸]
对比设备 = "无";    // [无,10寸,19寸] 叠加标准1U设备(耳朵孔距)做宽度对比

/* [打印与拼接] */
打印尺寸 = [300,300,300];  // 打印机成型尺寸[长,宽,高]
打印边距 = 5;        // [0:20] 打印边距
二通本体厚 = 6;      // [4:20] 二通方形中心厚(段间间隙)
插柱深   = 12;       // [6:24] 梯形插柱插入深度
插柱旷量 = 0.2;      // [0:0.1:0.5] 插柱与槽隙单边旷量
顶丝底孔 = 3.3;      // M4 攻丝底孔(配M4x6顶丝)
用热熔螺母 = false;  // 是否开热熔螺母圆槽
螺母外径 = 5.6;      // 热熔螺母外径+旷量
螺母长   = 4.0;      // 热熔螺母长度
单段最大 = max(打印尺寸[0], 打印尺寸[1]) - 打印边距;

/* [2020 型材截面] */
边宽   = 20;         // 2020 边宽
中心孔 = 4.2;        // 中心孔
宽腔宽 = 11;         // T 槽宽腔宽
唇口宽 = 6;          // T 槽口宽
唇厚   = 1.8;        // 唇口厚
宽腔深 = 4.0;        // 宽腔深
筋宽   = 2.5;        // 对角加强筋宽
圆角   = 1.5;        // 外角圆角
大孔   = 13;         // 三通外侧大孔
小孔   = 5;          // 三通内侧小孔
台肩   = 4;          // 三通台肩
$fn    = 48;

/* [Hidden] */
// ---- 钣金立柱截面常量 ----
柱宽=62; 柱高=29.5; 壁厚=2.5; 底翼=38.5; 右翼=18.5; 折高=12;
方孔=9.5; 方孔顶=2.5; 圆孔=6; U距=44.45;

// ---- 派生尺寸 ----
左右距 = (机架==19) ? 529.6 : 301.025;
前后距 = 深度;
高度距 = U数*U距 + 边宽;
xD = 柱宽-右翼;  dx = xD-底翼;  dy = 折高;
sl = sqrt(dx*dx+dy*dy);  nx = -dy/sl;  ny = dx/sl;
Cx = 底翼+壁厚*nx;  Cy = 壁厚*ny;
function ix(Y) = Cx + (Y-Cy)*dx/dy;
eia = [6.35, 22.225, 38.1];

echo(str("机架 ", 机架, "寸  左右中心距=", 左右距,
         "  前后=", 前后距, "  高度=", 高度距,
         "  安装孔距=", 左右距-64.5));

// ---------------- 钣金立柱 ----------------
module profile() {
    Sout = [底翼 + (折高-壁厚)*dx/dy, 折高-壁厚];
    Sin  = [ix(折高), 折高];
    polygon([[0,0],[底翼,0], Sout, [柱宽,折高-壁厚],[柱宽,折高], Sin,
             [ix(壁厚),壁厚],[壁厚,壁厚],[壁厚,柱高],[0,柱高]]);
}
module post(u) {
    Lp = u*U距 + 0.4;
    zc左 = 柱高-方孔顶-方孔/2;  xc右 = 柱宽-右翼/2;
    difference() {
        linear_extrude(height=Lp) profile();
        for (i=[0:u-1], o=eia) {
            z = 0.2 + i*U距 + o;
            translate([-1, zc左-方孔/2, z-方孔/2]) cube([壁厚+2, 方孔, 方孔]);
            translate([xc右-方孔/2, 折高-壁厚-1, z-方孔/2]) cube([方孔, 壁厚+2, 方孔]);
        }
        for (i=[0:u-1])
            translate([底翼/2, -1, 0.2+i*U距+U距/2])
                rotate([-90,0,0]) cylinder(d=圆孔, h=壁厚+2);
    }
}

// ---------------- 2020 型材 ----------------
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
module extrusion(len) { linear_extrude(height=len) profile_2020(); }
module connector_3way() {
    color("#D85A30")
    difference() {
        cube(边宽+0.4, center=true);
        for (rot=[[0,0,0],[0,90,0],[-90,0,0]]) rotate(rot) {
            translate([0,0,-边宽/2+台肩]) cylinder(d=大孔, h=边宽-台肩+1);
            translate([0,0,-边宽/2-1]) cylinder(d=小孔, h=台肩+1.5);
        }
    }
}

// ---------------- 二通（方形中心+两端各4梯形柱+径向M4+可选热熔圆槽） ----------------
module prong2d() {
    offset(delta=-插柱旷量)
        difference() {
            cavity2d();
            for (a=[45,135,225,315]) rotate(a) square([筋宽, 边宽*2], center=true);
        }
}
module connector_2way() {
    color("#D85A30")
    difference() {
        union() {
            linear_extrude(二通本体厚, center=true)
                offset(r=圆角) square([边宽-2*圆角, 边宽-2*圆角], center=true);
            for (s=[1,-1], a=[0,90,180,270])
                rotate([0,0,a]) translate([0,0,s*二通本体厚/2]) scale([1,1,s])
                    linear_extrude(插柱深) prong2d();
        }
        for (s=[1,-1], a=[0,90,180,270])
            rotate([0,0,a]) translate([0,0,s*(二通本体厚/2+插柱深/2)])
                translate([0, 边宽/2-唇厚-宽腔深-1, 0]) rotate([-90,0,0])
                    cylinder(d=顶丝底孔, h=唇厚+宽腔深+2);
        if (用热熔螺母)
            for (s=[1,-1], a=[0,90,180,270])
                rotate([0,0,a]) translate([0,0,s*(二通本体厚/2+插柱深/2)])
                    translate([0, 边宽/2-唇厚-螺母长/2, 0]) rotate([-90,0,0])
                        cylinder(d=螺母外径, h=螺母长+0.4);   // 圆形热熔螺母槽
    }
}
module coupler(kind) { connector_2way(); }

// ---------------- 分段 ----------------
module prof2d(kind) { if (kind=="ext") profile_2020(); else profile(); }
module body(kind, bl, z0=0) {
    difference() {
        linear_extrude(bl) prof2d(kind);
        if (kind=="post") {
            zc左 = 柱高-方孔顶-方孔/2;  xc右 = 柱宽-右翼/2;
            for (k=[0:U数-1], o=eia) {
                z = 0.2 + k*U距 + o - z0;
                translate([-1, zc左-方孔/2, z-方孔/2]) cube([壁厚+2, 方孔, 方孔]);
                translate([xc右-方孔/2, 折高-壁厚-1, z-方孔/2]) cube([方孔, 壁厚+2, 方孔]);
            }
            for (k=[0:U数-1])
                translate([底翼/2, -1, 0.2+k*U距+U距/2-z0])
                    rotate([-90,0,0]) cylinder(d=圆孔, h=壁厚+2);
        }
    }
}
module post_split() {
    maxU = max(1, floor(单段最大/U距));
    n    = max(1, ceil(U数/maxU));
    base = floor(U数/n);  rem = U数-base*n;
    for (i=[0:n-1])
        translate([0,0,(base*i+min(i,rem))*U距]) post(base+(i<rem?1:0));
}
module member_split(kind, len) {
    c   = 二通本体厚;
    n   = max(1, ceil((len+c)/(单段最大+c)));
    seg = (len-(n-1)*c)/n;
    for (i=[0:n-1]) {
        translate([0,0,i*(seg+c)]) body(kind, seg, i*(seg+c));
        if (i<n-1) translate([0,0,i*(seg+c)+seg+c/2]) coupler(kind);
    }
}

// ---------------- 标准 1U 设备参考（对比孔距/宽度/贴合） ----------------
module 参考设备() {
    面板宽 = (对比设备=="19寸") ? 482.6 : 254;      // 10"/19" 面板总宽
    孔距   = (对比设备=="19寸") ? 465.1 : 236.525;  // 安装孔中心距
    体宽   = 面板宽 - 2*15.875;                     // 机身净宽(耳朵各15.875)
    深     = 前后距 - 2*边宽 - 20;
    高     = 44.45;                                 // 1U
    y前    = -前后距/2 + 边宽/2 + 1;                 // 面板贴前立柱安装面
    color("#2E86DE", 0.45) translate([0, y前+深/2, 0]) cube([体宽,深,高], center=true);
    color("#154360") for (sx=[-1,1]) difference() {
        translate([sx*(体宽/2+15.875/2), y前, 0]) cube([15.875, 2, 高], center=true);
        translate([sx*孔距/2, y前, 0]) rotate([90,0,0]) cylinder(d=6.35, h=8, center=true);
    }
}

// ---------------- 框架与总装 ----------------
module frame() {
    for (x=[-左右距/2,左右距/2], y=[-前后距/2,前后距/2], z=[-高度距/2,高度距/2])
        translate([x,y,z]) scale([x>0?1:-1, y>0?1:-1, z>0?1:-1]) connector_3way();
    for (x=[-左右距/2,左右距/2], y=[-前后距/2,前后距/2])
        translate([x,y,-(高度距-边宽)/2-1]) member_split("ext", 高度距-边宽+2);
    for (y=[-前后距/2,前后距/2], z=[-高度距/2,高度距/2])
        translate([-(左右距-边宽)/2-1,y,z]) rotate([0,90,0]) member_split("ext", 左右距-边宽+2);
    for (x=[-左右距/2,左右距/2], z=[-高度距/2,高度距/2])
        translate([x,-(前后距-边宽)/2-1,z]) rotate([-90,0,0]) member_split("ext", 前后距-边宽+2);
}
module assembly() {
    frame();
    if (对比设备 != "无") 参考设备();
    for (sx=[-1,1], sy=[-1,1])
        translate([sx*(左右距/2-边宽/2), sy*(前后距/2+底翼/2), -(高度距-边宽)/2])
            scale([-sx,sy,1]) rotate([0,0,-90]) color("#185FA5") post_split();
}

// ---------------- BOM ----------------
竖段数 = max(1, ceil((高度距-边宽+二通本体厚)/(单段最大+二通本体厚)));
横段数 = max(1, ceil((左右距-边宽+二通本体厚)/(单段最大+二通本体厚)));
纵段数 = max(1, ceil((前后距-边宽+二通本体厚)/(单段最大+二通本体厚)));
每柱段数 = max(1, ceil(U数/max(1, floor(单段最大/U距))));
基U = floor(U数/每柱段数);  余U = U数-基U*每柱段数;
echo(str("BOM|三通=8|二通=", 4*(竖段数-1)+4*(横段数-1)+4*(纵段数-1),
         "|型材段v=", 4*竖段数, "x", (高度距-边宽-(竖段数-1)*二通本体厚)/竖段数,
         "|型材段w=", 4*横段数, "x", (左右距-边宽-(横段数-1)*二通本体厚)/横段数,
         "|型材段d=", 4*纵段数, "x", (前后距-边宽-(纵段数-1)*二通本体厚)/纵段数,
         "|立柱段=", 4*每柱段数));

// ---------------- 输出（仅 Preview；分件由脚本 -D 部件 导出） ----------------
if      (部件=="总装")     assembly();
else if (部件=="立柱")     post_split();
else if (部件=="三通")     connector_3way();
else if (部件=="二通")     connector_2way();
else if (部件=="竖柱段")   member_split("ext", 高度距-边宽);
else if (部件=="横梁段")   member_split("ext", 左右距-边宽);
else if (部件=="纵梁段")   member_split("ext", 前后距-边宽);
else if (部件=="立柱段长") post(基U+(余U>0?1:0));
else if (部件=="立柱段短") post(基U);
else if (部件=="中段剖")
    color("#D85A30") difference() { connector_2way(); translate([-50,-50,0]) cube([100,100,100]); }
else if (部件=="插接剖") {
    color("#185FA5") difference() { body("ext",100,0); translate([-50,-50,100-插柱深/2]) cube([100,100,100]); }
    color("#D85A30") difference() { translate([0,0,100+二通本体厚/2]) connector_2way(); translate([-50,-50,100-插柱深/2]) cube([100,100,100]); }
}
else if (部件=="纵剖")
    difference() { union() { body("ext",100,0); translate([0,0,100+二通本体厚/2]) connector_2way(); }
                   translate([-50,-50,-60]) cube([100,50,200]); }
else if (部件=="配合") { body("ext",100,0); translate([0,0,100+二通本体厚/2]) connector_2way(); }
else if (部件=="爆炸") { body("ext",100,0); translate([0,0,110]) connector_2way(); translate([0,0,100+二通本体厚+20]) body("ext",100,100+二通本体厚); }
