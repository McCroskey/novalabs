// Orange Pi cluster mount - shared parameters and modules.
//
// Coordinate system: the block is centred on the origin, X runs along the
// boards' 100 mm edge, Y across. The long (±Y) faces carry the heat-set
// inserts used to fix the stack to a pair of parallel mounting plates.

$fn = 48;

/* [Boards] */
board_len    = 100;
plus_board_w = 75;   // Orange Pi 5 Plus
opi5_board_w = 62;   // Orange Pi 5
pcb_t        = 1.6;

// Hole pattern centre-to-centre [x, y] and the offset of the pattern's
// centre from the board's centre. Verify against real boards with fit_test.
plus_hole_spacing = [87.08, 49.21];  // unverified - from a community CAD measurement
plus_hole_offset  = [0, 0];
opi5_hole_spacing = [94, 56];         // 3 mm in from each edge
opi5_hole_offset  = [0, 0];

/* [Board standoffs - M2.5 heat-set inserts, OD 3.5, L 4] */
board_insert_hole_d = 3.3;
board_insert_depth  = 5.5;
standoff_d          = 7;
standoff_h          = 10;   // air gap under the board

/* [Block] */
pitch           = 50;   // floor-to-floor distance between stacked blocks
floor_t         = 4;
board_clearance = 3;    // gap between board edge and posts
post_size       = 12;
mid_posts       = true; // extra posts at the middle of the long sides

/* [Stacking pegs] */
peg_d         = 6;
peg_h         = 4;
peg_chamfer   = 1;
peg_clearance = 0.3;    // radial

/* [Mounting plate inserts - M3 heat-set, OD 4.5, L 5] */
plate_insert_hole_d = 4.2;
plate_insert_depth  = 6.5;
plate_insert_z      = [pitch * 0.25, pitch * 0.75];

/* [Preview] */
show_boards = true;

/* [Fit test] */
fit_floor_t   = 2;
fit_standoff_h = 6;

eps = 0.01;

inner = [board_len + 2 * board_clearance,
         max(plus_board_w, opi5_board_w) + 2 * board_clearance];
outer = inner + [2 * post_size, 2 * post_size];

function hole_pattern(spacing, offset) =
    [for (sx = [-1, 1], sy = [-1, 1])
        [offset[0] + sx * spacing[0] / 2, offset[1] + sy * spacing[1] / 2]];

all_holes = concat(hole_pattern(plus_hole_spacing, plus_hole_offset),
                   hole_pattern(opi5_hole_spacing, opi5_hole_offset));

post_positions = concat(
    [for (sx = [-1, 1], sy = [-1, 1])
        [sx * (outer[0] - post_size) / 2, sy * (outer[1] - post_size) / 2]],
    mid_posts ? [for (sy = [-1, 1]) [0, sy * (outer[1] - post_size) / 2]] : []);

// Open floor: perimeter rim plus ribs through every standoff so air can
// flow vertically through the stack.
module floor_frame(t = floor_t) {
    difference() {
        translate([-outer[0] / 2, -outer[1] / 2, 0]) cube([outer[0], outer[1], t]);
        translate([-inner[0] / 2, -inner[1] / 2, -eps]) cube([inner[0], inner[1], t + 2 * eps]);
    }
    for (h = all_holes) {
        translate([-inner[0] / 2, h[1] - standoff_d / 2, 0]) cube([inner[0], standoff_d, t]);
        translate([h[0] - standoff_d / 2, -inner[1] / 2, 0]) cube([standoff_d, inner[1], t]);
    }
}

module standoffs(base = floor_t, h = standoff_h) {
    for (p = all_holes)
        translate([p[0], p[1], 0]) cylinder(d = standoff_d, h = base + h);
}

module standoff_insert_holes(base = floor_t, h = standoff_h) {
    for (p = all_holes)
        translate([p[0], p[1], base + h - board_insert_depth])
            cylinder(d = board_insert_hole_d, h = board_insert_depth + eps);
}

module peg() {
    cylinder(d = peg_d, h = peg_h - peg_chamfer);
    translate([0, 0, peg_h - peg_chamfer - eps])
        cylinder(d1 = peg_d, d2 = peg_d - 2 * peg_chamfer, h = peg_chamfer + eps);
}

module peg_socket() {
    socket_d = peg_d + 2 * peg_clearance;
    translate([0, 0, -eps]) cylinder(d = socket_d, h = peg_h + 0.5 + eps);
    // entrance chamfer counters first-layer squish
    translate([0, 0, -eps]) cylinder(d1 = socket_d + 1.2, d2 = socket_d, h = 0.6 + eps);
}

module posts() {
    for (p = post_positions) translate([p[0], p[1], 0]) {
        translate([-post_size / 2, -post_size / 2, 0]) cube([post_size, post_size, pitch]);
        translate([0, 0, pitch - eps]) peg();
    }
}

module plate_insert_holes() {
    for (p = post_positions, z = plate_insert_z, m = [0, 1])
        mirror([0, m, 0])
            translate([p[0], outer[1] / 2 + eps, z])
                rotate([90, 0, 0]) cylinder(d = plate_insert_hole_d, h = plate_insert_depth + eps);
}

module board_ghosts() {
    z = floor_t + standoff_h;
    % translate([-board_len / 2, -plus_board_w / 2, z])
        cube([board_len, plus_board_w, pcb_t]);
    % translate([-board_len / 2, -opi5_board_w / 2, z + pcb_t + 0.5])
        cube([board_len, opi5_board_w, pcb_t]);
}

module block() {
    difference() {
        union() {
            floor_frame();
            standoffs();
            posts();
        }
        standoff_insert_holes();
        for (p = post_positions) translate([p[0], p[1], 0]) peg_socket();
        plate_insert_holes();
    }
    if (show_boards) board_ghosts();
}

// Thin, quick print for checking both hole patterns against real boards.
module fit_test() {
    difference() {
        union() {
            floor_frame(fit_floor_t);
            standoffs(fit_floor_t, fit_standoff_h);
        }
        standoff_insert_holes(fit_floor_t, fit_standoff_h);
    }
}
