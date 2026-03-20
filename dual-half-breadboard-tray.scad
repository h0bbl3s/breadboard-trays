// Parametric Dual Half-Breadboard Tray
// Copyright (c) 2026 David Frisbee
// License: BSD-2-Clause
// Designed for any modular 400 tie-point half-breadboard clones

/* [Board Dimensions] */

// Length of the board (tall axis)
bb_length = 81.5;

// Width of a single board (Left flat to right flat)
bb_width_single = 54;

// Width of the detachable power rail piece
rail_width = 9.5;

// Distance from top/bottom edge to center of side dovetails
dt_y_inset = 14.0;

/* [Dovetail Dimensions] */

// How far the tab sticks out
dt_depth = 1.35;

// Width of the narrowest part of the tab
dt_neck = 3.25;

// Width of the widest part of the tab
dt_head = 3.8;

// Clearance added to female cutouts for slip fit
dt_tol = 0.3;

/* [Tray Settings] */

// Thickness of the outer retaining walls
wall_thick = 5.0;

// Thickness of the bottom plate
base_thick = 2.0;

// How high the walls come up the side
lip_height = 6.0;

// Radius for the smooth outer corners
corner_radius = 3.0;

/* [Hidden] */

// --- Auto-Calculated Math (Do not change) ---
bb_width = bb_width_single * 2;
main_width = bb_width_single - (rail_width * 2);

// Calculate exact X centers based on your specific power rail width
c1 = rail_width / 2;
c2 = rail_width + (main_width / 2);
c3 = rail_width + main_width + (rail_width / 2);

dt_x_centers = [
  c1, c2, c3,                                                  // Board 1
  c1 + bb_width_single, c2 + bb_width_single, c3 + bb_width_single // Board 2
];

// Calculate exact Y centers based on your edge inset
dt_y_centers = [dt_y_inset, bb_length - dt_y_inset];

// Calculate Polygon Points
f_n = (dt_neck / 2) + dt_tol;
f_h = (dt_head / 2) + dt_tol;
f_d = dt_depth + dt_tol;
f_poly = [ [-f_n, 0], [-f_h, -f_d], [f_h, -f_d], [f_n, 0] ];

// --- Main Module ---
module dual_breadboard_tray() {
  difference() {
    // 1. Base Solid Union (Main block + Male Tabs)
    union() {
      // Main outer block with rounded corners
      translate([-wall_thick, -wall_thick, 0])
        linear_extrude(height = base_thick + lip_height)
          offset(r = corner_radius, $fn = 50)
            offset(r = -corner_radius)
              square([bb_width + (wall_thick * 2), bb_length + (wall_thick * 2)]);    
    }

    // 2. Subtractions (Center cavity + Female Cutouts + Text)

    // Center Cavity (Now with a slight top-edge bevel for easier board insertion)
    translate([0, 0, base_thick])
      minkowski() {
        cube([bb_width, bb_length, lip_height]);
        cylinder(r1=0.2, r2=0, h=0.4, $fn=16);
      }
     
    // Double Finger holes
    for (x_center = [c2, c2 + bb_width_single]) {
      translate([x_center, bb_length / 2, -1])
        linear_extrude(height = base_thick +2)
        offset(r = corner_radius / 2, $fn = 50)
          offset(r = -(corner_radius /2))
            square([bb_width_single - 24, bb_length - 30], center = true);
    }

    // Female Cutouts (BOTTOM)
    for (x = dt_x_centers) {
      translate([x, 0, base_thick])
        linear_extrude(height = lip_height + 1)
          polygon(f_poly);
    }

    // Female Cutouts (LEFT)
    for (y = dt_y_centers) {
      translate([0, y, base_thick])
        rotate([0, 0, -90])
          linear_extrude(height = lip_height + 1)
            polygon(f_poly);
    }

    // --- 3. Text Label on Front Wall ---
    // translate([bb_width / 2, -wall_thick + 0.5, base_thick + (lip_height / 2)])
    //   rotate([90, 0, 0])
    //     linear_extrude(height = 1.0)
    //       text("Your Text Here!",
    //         size = 4,
    //         font = "Liberation Sans:style=Bold",
    //         halign = "center",
    //         valign = "center");
  }
}

// Render the final model
dual_breadboard_tray();