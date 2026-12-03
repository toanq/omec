base_cols  = 2; // [2:29]
base_rows  = 1; // [1:29]
left_rows  = 0; // [0:29]
right_rows = 0; // [0:29]
left_square_edge = false;
right_square_edge = false;

/* [Hidden] */
$fn = 2^5;
epsilon = 0.02;
bar_thickness = 2.5;
bar_unit = 10; // hole gap / per cell bar width / height
clearance_gap = 0.25;
d_m4 = 4;
d_hole_m4 = d_m4 + clearance_gap;
l_chamfer = 0.5;
part_color = false; // optional [r,g,b] 0..1; false = colorscheme default

/* [Hidden] geometry preconditions — fail fast on bad params */
assert(base_cols >= 2, "base_cols must be >= 2");
assert(base_rows >= 1, "base_rows must be >= 1");
assert(left_rows >= 0 && right_rows >= 0, "wing rows must be >= 0");
assert(bar_unit > 2 * l_chamfer, "bar_unit too small for chamfer");
assert(bar_thickness > 2 * l_chamfer, "bar_thickness too small for chamfer");
assert(d_hole_m4 < bar_unit, "M4 hole wider than one bar cell");

// Round pillar at one grid cell; hull of several makes a bar.
module body_node() {
    // half bar width, 360 deg rotate will double it
    half_width = bar_unit / 2;

    rotate_extrude()
        polygon([
            [ 0, bar_thickness], [ 0, 0],
            [ half_width - l_chamfer, 0], [ half_width, l_chamfer],
            [ half_width, bar_thickness - l_chamfer], [ half_width - l_chamfer, bar_thickness ]
        ]);
}

module cutter_holes(cols = 1, rows = 1) {
    for (i = [0:cols-1]) {
        for (j = [0:rows-1]) {
            translate([ bar_unit * i, bar_unit * j, -epsilon])
                cylinder(bar_thickness + 2 * epsilon, d = d_hole_m4);
        }
    }
}

module body_bar(cols = 1, rows = 1, l_square_edge = false, r_square_edge = false) {
    gap = bar_unit;

    difference() {
        hull() {
            body_node(); // 1
            translate([ gap * (cols - 1), 0, 0])
                body_node(); // 2
            if (rows > 1) {
                translate([ gap * (cols - 1), gap * (rows - 1), 0])
                    body_node(); // 3
                translate([ 0, gap * (rows - 1), 0])
                    body_node(); // 4

            }

            if (l_square_edge) {
                translate([-bar_unit,-bar_unit/2,0])
                    body_edge([bar_thickness,bar_unit*rows,bar_thickness]);
            }

            if (r_square_edge) {
                translate([bar_unit*cols,-bar_unit/2,0])
                    rotate([0,-90,0])
                        body_edge([bar_thickness,bar_unit*rows,bar_thickness]);
            }

        }
        cutter_holes(cols, rows);
    }


}

// Chamfered wedge that blends a wing into the base.
// z_base = plane the wedge sits on; z_tilt = +1/-1 chamfer slope direction.
module edge_chamfer(z_base = 0, z_tilt = 1, rows = base_rows) {
    x_inner = bar_thickness - bar_unit;
    polyhedron(points = [
        [x_inner - l_chamfer, -bar_unit/2,            z_base + z_tilt*l_chamfer],
        [x_inner + l_chamfer, l_chamfer - bar_unit/2, z_base],
        [x_inner,             l_chamfer - bar_unit/2, z_base - z_tilt*l_chamfer],

        [x_inner - l_chamfer, bar_unit/2 + bar_unit*(rows-1),             z_base + z_tilt*l_chamfer],
        [x_inner + l_chamfer, bar_unit/2 - l_chamfer + bar_unit*(rows-1), z_base],
        [x_inner,             bar_unit/2 - l_chamfer + bar_unit*(rows-1), z_base - z_tilt*l_chamfer],
    ], faces = [
        [0,1,2],
        [3,5,4],
        [0,3,4,1],
        [1,4,5,2],
        [2,5,3,0],
    ]);
}

// Vertical side extension ("wing") plus its blend wedge.
module body_wing(rows, x_offset, z_base, z_tilt) {
    translate([x_offset,0,bar_unit])
        rotate([0,-90,0]) {
            body_bar(rows, base_rows, rows > 0);
            edge_chamfer(z_base = z_base, z_tilt = z_tilt, rows = base_rows);
        }
}

module body_main() {
    body_bar(base_cols, base_rows,
             left_rows > 0 || left_square_edge,
             right_rows > 0 || right_square_edge); // base

    if (left_rows > 0)
        body_wing(left_rows, bar_thickness - bar_unit, 0, 1); // left

    if (right_rows > 0)
        body_wing(right_rows, bar_unit * base_cols, bar_thickness, -1); // right
}

// Box of size vec = [width, height, depth] with all edges chamfered by
// l_chamfer. Built as cube (+) octahedron via minkowski; needs every dim
// > 2*l_chamfer. Spans [0,vec.x] x [0,vec.y] x [0,vec.z].
module body_edge(vec = [0, 0, 0]) {
    l = l_chamfer;
    translate([l, l, l]) minkowski() {
        cube([vec.x - 2*l, vec.y - 2*l, vec.z - 2*l]);
        polyhedron(
            points = [[l,0,0],[-l,0,0],[0,l,0],[0,-l,0],[0,0,l],[0,0,-l]],
            faces  = [[0,2,4],[2,1,4],[1,3,4],[3,0,4],
                      [2,0,5],[1,2,5],[3,1,5],[0,3,5]]);
    }
}

if (part_color) color(part_color) body_main(); else body_main();
