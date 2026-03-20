// Parametric Breadboard Tray
// Copyright (c) 2026 David Frisbee
// License: BSD-2-Clause
// Designed for 830 tie-point full-size clones

/* [Board Dimensions] */

// Length of the board (tall axis)
bb_length = 163.0; // og 162, gonna do 163

// Width of board (Left flat to right flat)
bb_width = 54.0;

// Distance from top/bottom edge to center of side dovetails
dt_y_inset = 14.5; // og 14 then 15.5, gonna do 14.5

/* [Dovetail Dimensions] */

// How far the tab sticks out
dt_depth = 1.35;

// Width of the narrowest part of the tab
dt_neck = 3.5; // was 3.25

// Width of the widest part of the tab
dt_head = 4.0; // was 3.8 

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

// Calculate exact Y centers (Top inset, Dead Center, Bottom inset)
dt_y_centers = [dt_y_inset, bb_length / 2, bb_length - dt_y_inset];

// Calculate Polygon Points for Female Slots
f_n = (dt_neck / 2) + dt_tol;
f_h = (dt_head / 2) + dt_tol;
f_d = dt_depth + dt_tol;
f_poly = [ [-f_n, 0], [-f_h, -f_d], [f_h, -f_d], [f_n, 0] ];

// --- Main Module ---
module breadboard_tray() {
  difference() {
    // 1. Base Solid Union (Just the main outer block)
    translate([-wall_thick, -wall_thick, 0])
      linear_extrude(height = base_thick + lip_height)
        offset(r = corner_radius, $fn = 50)
          offset(r = -corner_radius)
            square([bb_width + (wall_thick * 2), bb_length + (wall_thick * 2)]);

    // 2. Subtractions (Center cavity + Side Cutouts + Finger hole)

    // Center Cavity (With a slight top-edge bevel for easier board insertion)
    translate([0, 0, base_thick])
      minkowski() {
        cube([bb_width, bb_length, lip_height]);
        cylinder(r1=0.2, r2=0, h=0.4, $fn=16);
      }

   
// Y centers for the 2 windows (Bottom half, Top half)
    window_y_centers = [bb_length / 4, (bb_length * 3) / 4];

    // --- Finger holes ---
    for (y = window_y_centers) {
      translate([bb_width / 2, y, -1])
        linear_extrude(height = base_thick + 2)
          offset(r = corner_radius / 2, $fn = 50)
            offset(r = -(corner_radius / 2))
              // Width = full pocket minus 30mm border. Height = half a board minus 20mm.
              square([bb_width - 30, (bb_length / 2) - 20], center=true);
    }
    // Female dovetail cutouts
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
    //       text("Your Text here!",
    //         size = 4,
    //         font = "Liberation Sans:style=Bold",
    //         halign = "center",
    //         valign = "center");
  }
}

// Render the final model
breadboard_tray();