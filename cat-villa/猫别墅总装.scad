// ============================================================
//  猫别墅总装 v6：2020 铝型材框架 + 角码连接 + 多功能分层 (全采购件, 无3D打印)
//  框架尺寸：深 680 × 宽 1130 × 高 2650 (mm)，底部脚撑可调顶到天花板
//  角码/合页/脚撑均为采购件(模型仅示意); 角码外形参考 adgaudio/OpenSCAD_connectors (MIT)
// ------------------------------------------------------------
//  层板左右两块嵌入框架内(顶面与横梁顶齐平, 尺寸扣掉铝材厚度含中央纵梁), 层板托支撑(不画)。
//  1层只留抽屉高; 每层中央纵梁托板; 抽屉机柜滑轨(上纵铝材+外柱纵柱); 6道横梁; 2层中央木隔断。
//  分层(层高表=各层横梁顶面):
//   1层 60→410   储物: 2个铝材抽屉(机柜滑轨), 天花@410木板全封闭
//   2层 410→970  中央木隔断; 右=猫厕所, 右天花@970冲孔板+方洞+下沉台阶框; 左天花不设
//   3层 970→1530 天花@1530整木板右侧圆孔
//   4层 1530→2090 天花@2090整木板左侧圆孔(新增层)
//   顶层 2090→2635 顶板@2635与后顶横梁去除(背面>2300有水管), 脚撑顶天花板
//  前面板: 2/3/4/顶层做铝框玻璃双开门(左扇铰左柱/右扇铰右柱,中间对开), 1层为抽屉
// ============================================================

/* [总体尺寸] */
宽 = 1130; 深 = 680; 高 = 2650;

/* [导出部件] */
部件 = "总装";   // [总装,角码,合页,脚撑,抽屉,玻璃门,立柱,横梁X,横梁Y,层板,冲孔板,节点,爆炸,剖视]

/* [2020 型材截面] */
边宽=20; 中心孔=4.2; 宽腔宽=11; 唇口宽=6; 唇厚=1.8; 宽腔深=4.0; 筋宽=2.5; 圆角=1.5;

/* [角码] */
角码厚=3; 角码孔径=5.3; 角码梁孔=1; 角码柱孔=1; 孔偏移=2;

/* [层板/层高] */
板厚=12;   // 层板厚12mm, 层板托支撑后顶面与横梁齐平
层高表 = [60, 410, 970, 1530, 2090, 2635];   // 6道横梁: 1层抽屉高, 上层降低多一层
玻璃厚 = 5;
中央纵梁 = true;   // 每层面板中央加一根纵梁托板

/* [脚撑] */
脚撑伸出 = 30;      // M8 螺杆伸出量(调节顶天花板)
脚垫径   = 40;
脚撑座高 = 12;

/* [抽屉] */
抽屉高 = 300; 抽屉隙 = 10; 轨道厚 = 12; 抽屉玻璃 = 5;

/* [猫厕所层] */
隔断厚 = 15;
冲孔板厚 = 2; 冲孔孔径 = 8; 冲孔间距 = 20;
方入口 = 200;       // 方形入口边长
台阶下沉 = 200;     // 下沉正方体框架边长(=一级台阶高)

/* [3层天花圆孔] */
圆孔径 = 180; 圆孔右偏 = 280;   // 圆心距右侧内边

/* [围板/门] */
围板厚 = 4; 背板厚 = 15;        // 背板改木板
门框 = 20; 门隙 = 4;
顶板移除 = true; 后顶梁移除 = true;
水管高 = 2300;      // 背面水管下沿高度, 背板在此以上裁掉避让

$fn = 48;

/* [Hidden] */
// 连接改为外侧L/T角件(自建), 不再依赖内侧角码库; OpenSCAD_connectors/ 仅作历史参考

s=边宽; th=角码厚;
Lx = 宽-2*s; Ly = 深-2*s;   // 外侧角件不占间隙, 横梁净长直接顶紧立柱
内宽 = 宽-2*s; 内深 = 深-2*s; midx = 宽/2;
层数 = len(层高表); 顶h = 层高表[层数-1];
底h = 层高表[0]-s;        // 底层框架底面(最低铝型材), 立柱底端到此为止
柱长 = 高-底h;            // 立柱不向下突出, 四角高度由脚撑提升

echo(str("猫别墅v6 宽",宽," 深",深," 高",高," 横梁X",Lx," 横梁Y",Ly," 层数",层数));

// ---------------- 型材 ----------------
module cavity2d(){ translate([0,边宽/2-唇厚-宽腔深/2]) square([宽腔宽,宽腔深],center=true); }
module slot_void(){ translate([0,边宽/2-唇厚/2]) square([唇口宽,唇厚],center=true); cavity2d(); }
module profile_2020(){
    difference(){
        intersection(){
            offset(r=圆角) square([边宽-2*圆角,边宽-2*圆角],center=true);
            union(){
                difference(){ offset(r=圆角) square([边宽-2*圆角,边宽-2*圆角],center=true);
                    for(a=[0,90,180,270]) rotate(a) slot_void(); }
                for(a=[45,135,225,315]) rotate(a) square([筋宽,边宽*2],center=true);
            }
        }
        circle(d=中心孔);
    }
}
module extrusion(len){ linear_extrude(height=len) profile_2020(); }
module member(len){ extrusion(len); }   // 整根铝型材, 不打印

// ---------------- 角码 ----------------
// ---------------- 外侧锁定 L/T 形角件(贴外表面, 不伸进开口, 内嵌板免裁角) ----------------
// 基准: 前-左角, 两腿贴 y=0 与 x=0 外表面, 厚 th 向外, 高=梁高 s
module ext_L_base(h){
    color("#2E8B57") difference(){
        union(){
            translate([0,-th,h-s]) cube([2*s, th, s]);      // 前腿(锁立柱前面+前梁前面)
            translate([-th,0,h-s]) cube([th, 2*s, s]);      // 左腿(锁立柱左面+左梁左面)
        }
        for(px=[s/2, s+s/2]) translate([px,-th-1,h-s/2]) rotate([-90,0,0]) cylinder(d=角码孔径,h=th+2);
        for(py=[s/2, s+s/2]) translate([-th-1,py,h-s/2]) rotate([0,90,0]) cylinder(d=角码孔径,h=th+2);
    }
}
module ext_corners(h){ for(cx=[0,宽],cy=[0,深]) translate([cx,cy,0]) scale([cx==0?1:-1, cy==0?1:-1, 1]) ext_L_base(h); }
// 中央纵梁端部: 底面平连接板(锁前/后梁底面+中梁底面), 向下不碰任何嵌板
module ext_mid(h){
    color("#2E8B57") for(yy=[0, 深-2*s]) difference(){
        translate([midx-s/2, yy, h-s-th]) cube([s, 2*s, th]);
        for(py=[yy+s/2, yy+s+s/2]) translate([midx,py,h-s-th-1]) cylinder(d=角码孔径,h=th+2);
    }
}

// ---------------- 脚撑(M8可调, 参考MadBobUK) ----------------
module foot(){
    color("#444") difference(){
        translate([-15,-15,-脚撑座高]) cube([30,30,脚撑座高]);      // 座体
        translate([0,0,-脚撑座高-1]) cylinder(d=5,h=脚撑座高+2);     // M5 锁立柱中心孔
        translate([0,0,-脚撑座高]) cylinder(d=8.6,h=脚撑座高/2+1);   // M8 螺母沉孔
    }
    color("#999") translate([0,0,-脚撑座高-脚撑伸出]) cylinder(d=8,h=脚撑伸出+脚撑座高/2); // M8螺杆
    color("#222") translate([0,0,-脚撑座高-脚撑伸出-5]) cylinder(d=脚垫径,h=5);            // 脚垫
}
module feet(){ for(px=[s/2,宽-s/2],py=[s/2,深-s/2]) translate([px,py,底h]) foot(); }   // 脚撑顶在立柱底面, 提升整机

// ---------------- 框架 ----------------
module posts(){ for(px=[s/2,宽-s/2],py=[s/2,深-s/2]) translate([px,py,底h]) color("#9AA5B1") member(柱长); }
module level_frame(h){
    top = (h==顶h);
    for(y0=[0,深-s]){
        if(!(top && 后顶梁移除 && y0==深-s))          // 去掉后顶横梁
            translate([s,y0+s/2,h-s/2]) rotate([0,90,0]) color("#9AA5B1") member(Lx);
    }
    for(x0=[0,宽-s])
        translate([x0+s/2,s,h-s/2]) rotate([-90,0,0]) color("#9AA5B1") member(Ly);
    if(中央纵梁 && !top)
        translate([midx,s,h-s/2]) rotate([-90,0,0]) color("#9AA5B1") member(Ly);
    ext_corners(h);                                   // 外侧L角件锁立柱+横梁
    if(中央纵梁 && !top) ext_mid(h);                   // 中梁底面连接板
}
// 1层中立柱(前/后中点), 用于固定抽屉机柜滑轨的中纵柱
module center_posts(){ for(py=[s/2,深-s/2]) translate([midx,py,层高表[0]]) color("#9AA5B1") extrusion(层高表[1]-层高表[0]); }
module frame(){ posts(); center_posts(); for(h=层高表) level_frame(h); }

// ---------------- 层板 ----------------
// 层板左右两块, 嵌入框架内(顶面与横梁顶齐平), 尺寸扣掉铝材厚度(含中央纵梁), 层板托支撑(不画)
module wood_full(h, hole=0, hx=宽/2, hy=深/2){
    for(side=[0,1]){
        x0 = side==0 ? s : midx+s/2;       // 左块止于中央梁左侧面, 右块始于中央梁右侧面
        x1 = side==0 ? midx-s/2 : 宽-s;
        translate([0,0,h-板厚]) color("#C8A165") difference(){
            translate([x0,s,0]) cube([x1-x0, 内深, 板厚]);
            if(hole>0) translate([hx,hy,-1]) cylinder(d=hole,h=板厚+2);
        }
    }
}
// 冲孔板(右半), 带方形入口
module perforated(h, x0, x1, sqx, sqy){
    translate([0,0,h-冲孔板厚]) color("#B0B7BF") difference(){
        translate([x0, s, 0]) cube([x1-x0, 内深, 冲孔板厚]);
        for(px=[x0+冲孔间距/2:冲孔间距:x1], py=[s+冲孔间距/2:冲孔间距:深-s])
            translate([px,py,-1]) cylinder(d=冲孔孔径,h=冲孔板厚+2);
        translate([sqx,sqy,-1]) cube([方入口,方入口,冲孔板厚+2]);   // 方形入口
    }
}
// 下沉正方体台阶框(铝型材12棱 + 底部木踏板), 位于方洞角部
module step_frame(sqx, sqy, htop){
    e=方入口; z0=htop-台阶下沉;
    color("#9AA5B1"){
        for(px=[sqx,sqx+e-s],py=[sqy,sqy+e-s]) translate([px+s/2,py+s/2,z0]) extrusion(台阶下沉); // 4竖
        for(z=[z0,htop-s]){
            for(py=[sqy,sqy+e-s]) translate([sqx+s/2,py+s/2,z+s/2]) rotate([0,90,0]) extrusion(e-s);
            for(px=[sqx,sqx+e-s]) translate([px+s/2,sqy+s/2,z+s/2]) rotate([-90,0,0]) extrusion(e-s);
        }
    }
    color("#C8A165") translate([sqx+s,sqy+s,z0]) cube([e-2*s,e-2*s,板厚]);  // 踏板
}
module panels(){
    wood_full(层高表[0]);                                   // 1层地板(储物底)
    wood_full(层高表[1]);                                   // 1层天花=2层地板, 全封闭
    // 2层天花: 右冲孔板+方洞+台阶框; 左不设
    sqx = 宽-s-方入口-10; sqy = 深-s-方入口-10;
    perforated(层高表[2], midx+s/2, 宽-s, sqx, sqy);
    step_frame(sqx, sqy, 层高表[2]);
    // 3层天花: 整木板右侧圆孔
    wood_full(层高表[3], 圆孔径, 宽-s-圆孔右偏, 深/2);
    // 4层天花(新增层): 整木板左侧圆孔
    wood_full(层高表[4], 圆孔径, s+圆孔右偏, 深/2);
    // 顶板移除
}

// ---------------- 2层木隔断 ----------------
module divider(){
    z0=层高表[1]; z1=层高表[2];
    color("#C8A165") translate([midx-隔断厚/2, s, z0]) cube([隔断厚, 内深, z1-z0]);
}

// ---------------- 抽屉(铝框+玻璃前+木侧背底+上纵铝材滑轨边) ----------------
module drawer(w, d, h){
    color("#9AA5B1"){
        for(px=[s/2, w-s/2]) translate([px,s/2,0]) extrusion(h);                 // 前框2竖
        for(z=[s/2,h-s/2]) translate([s/2,s/2,z]) rotate([0,90,0]) extrusion(w-s); // 前框2横
        for(px=[s/2, w-s/2]) translate([px,s+s/2,h-s/2]) rotate([-90,0,0]) extrusion(d-s); // 上纵铝材(滑轨固定边)
    }
    color("#AED6F1",0.6) translate([s,s+2,s]) cube([w-2*s, 抽屉玻璃, h-2*s]);   // 玻璃前
    color("#C8A165"){
        translate([0,s,0]) cube([板厚,d,h- s]);             // 左侧
        translate([w-板厚,s,0]) cube([板厚,d,h-s]);         // 右侧
        translate([0,d-板厚,0]) cube([w,板厚,h]);           // 背
        translate([0,s,0]) cube([w,d-s,板厚]);              // 底
    }
}
// 外柱对应位置纵柱(左/中/右), 固定机柜滑轨外轨
module cabinet_rails(){
    zr = 层高表[0]+抽屉高-s/2;
    for(cx=[s+s/2, midx, 宽-s-s/2]) translate([cx,s+th,zr]) rotate([-90,0,0]) color("#9AA5B1") extrusion(Ly);
}
module drawers(){
    dw=(内宽-3*抽屉隙)/2; dd=内深-20; z0=层高表[0]; zr=z0+抽屉高-s/2;
    for(i=[0,1]) translate([s+抽屉隙+i*(dw+抽屉隙), s+10, z0]) drawer(dw, dd, 抽屉高);
    // 机柜滑轨(抽屉上纵铝材侧边 ↔ 外柱纵柱), 每抽屉两侧
    color("#555") for(i=[0,1]){
        xL=s+抽屉隙+i*(dw+抽屉隙);
        translate([xL-轨道厚/2, s+dd*0.1, zr-4]) cube([轨道厚, dd*0.8, 8]);          // 左滑轨
        translate([xL+dw-轨道厚/2, s+dd*0.1, zr-4]) cube([轨道厚, dd*0.8, 8]);       // 右滑轨
    }
}

// ---------------- 玻璃门(铝框+玻璃+螺栓合页) ----------------
module hinge(){   // 螺栓合页: 两叶+转轴, 参考MakerWorld 2020 door hinge
    color("#E67E22"){
        translate([-12,-3,-15]) cube([12,6,30]);     // 叶A(锁立柱)
        translate([0,-3,-15]) cube([12,6,30]);       // 叶B(锁门框)
        translate([0,0,-18]) cylinder(d=4,h=36);     // M4 转轴
    }
}
// 单扇门(铝框+玻璃+外侧合页); hinge_right=true 时铰右侧
module door_leaf(xL, xR, hA, hB, hinge_right=false){
    dh = hB-s-hA-2*门隙; w = xR-xL; z0=hA+门隙; y0=2;
    color("#9AA5B1"){
        for(px=[xL+s/2, xR-s/2]) translate([px,y0+s/2,z0]) extrusion(dh);
        for(z=[z0+s/2, z0+dh-s/2]) translate([xL+s/2,y0+s/2,z]) rotate([0,90,0]) extrusion(w-s);
    }
    color("#AED6F1",0.5) translate([xL+s, y0+s/2-玻璃厚/2, z0+s]) cube([w-2*s, 玻璃厚, dh-2*s]);
    if(!hinge_right) for(z=[z0+dh*0.2, z0+dh*0.8]) translate([xL, y0+s/2, z]) hinge();
    else             for(z=[z0+dh*0.2, z0+dh*0.8]) translate([xR, y0+s/2, z]) mirror([1,0,0]) hinge();
    // 中间对开处拉手
    color("#333") translate([hinge_right?xL+8:xR-12, y0-3, z0+dh*0.5]) cube([4,4,40]);
}
// 双开门: 左扇铰左柱, 右扇铰右柱, 中间对开
module glass_door(hA, hB){
    door_leaf(s+门隙, midx-门隙/2, hA, hB, false);
    door_leaf(midx+门隙/2, 宽-s-门隙, hA, hB, true);
}
module doors(){
    glass_door(层高表[1], 层高表[2]);   // 2层
    glass_door(层高表[2], 层高表[3]);   // 3层
    glass_door(层高表[3], 层高表[4]);   // 4层
    glass_door(层高表[4], 层高表[5]);   // 顶层
}

// ---------------- 围板(背木板+左右亚克力, 层间分段) ----------------
module enclosure(){
    for(i=[0:层数-2]){
        z0=层高表[i]; z1=层高表[i+1]-s; hh=z1-z0;
        if(hh>0){
            zb=min(z1,水管高); hb=zb-z0;                                                   // 背板避让水管
            if(hb>0) color("#C8A165") translate([s,深-s-背板厚,z0]) cube([内宽,背板厚,hb]);  // 背木板
            color("#7FB3D5",0.4) translate([s,s,z0]) cube([围板厚,内深,hh]);                // 左
            color("#7FB3D5",0.4) translate([宽-s-围板厚,s,z0]) cube([围板厚,内深,hh]);      // 右
        }
    }
}

// ---------------- 总装 ----------------
module assembly(){ frame(); feet(); cabinet_rails(); panels(); divider(); drawers(); doors(); enclosure(); }

// ---------------- 输出 ----------------
if      (部件=="总装")   assembly();
else if (部件=="角码")   ext_L_base(层高表[1]);   // 外侧L角件单件
else if (部件=="合页")   hinge();
else if (部件=="脚撑")   foot();
else if (部件=="抽屉")   drawer((内宽-3*抽屉隙)/2, 内深-20, 抽屉高);
else if (部件=="玻璃门") glass_door(0, 640);
else if (部件=="立柱")   member(柱长);
else if (部件=="横梁X")  member(Lx);
else if (部件=="横梁Y")  member(Ly);
else if (部件=="层板")   wood_full(0, 圆孔径, 宽-s-圆孔右偏, 深/2);
else if (部件=="冲孔板") perforated(0, midx+s/2, 宽-s, 宽-s-方入口-10, 深-s-方入口-10);
else if (部件=="节点") {
    h=层高表[1];
    translate([s/2,s/2,h-60]) color("#9AA5B1") extrusion(140);
    translate([s,s/2,h-s/2]) rotate([0,90,0]) color("#9AA5B1") extrusion(140);
    translate([s/2,s,h-s/2]) rotate([-90,0,0]) color("#9AA5B1") extrusion(140);
    ext_L_base(h);
}
else if (部件=="爆炸") { frame(); for(i=[0:层数-1]) translate([0,0,(i+1)*70]) wood_full(层高表[i]); }
else if (部件=="剖视") difference(){ assembly(); translate([-60,-1,-60]) cube([宽+120, 深/2+1, 高+120]); }