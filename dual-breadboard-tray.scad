// Parametric Dual Breadboard Tray
// Copyright (c) 2026 David Frisbee
// License: BSD-2-Clause
// Designed for 830 tie-point full-size clones

/* [Board Dimensions] */

// Length of the full-size board (tall axis)
bb_length = 163;            

// Width of ONE board (includes power rails and seam gap tolerance)
bb_width_single = 54;       

// Width of the detachable power rail piece
rail_width = 9.5;           

// Distance from top/bottom edge to center of outer side dovetails
dt_y_inset = 14.5;      // originally 14   

/* [Dovetail and Clearance Settings] */

// How far the tab sticks out
dt_depth = 1.35;            

// Width of the narrowest part of the tab
dt_neck  = 3.5;             

// Width of the widest part of the tab
dt_head  = 4;             

// Clearance added to female cutouts for slip fit
dt_tol   = 0.3;             

// Breathing room so the big boards don't wedge tightly
cavity_tol = 0.5;           

/* [Tray Settings] */

// Thickness of the outer retaining walls
wall_thick = 5.0;

// Thickness of the bottom plate
base_thick = 2.0;

// How high the walls come up the side
lip_height = 6.0;

// Radius for the smooth outer corners
corner_radius = 3.0;    // originally 2    

/* [Hidden] */

// --- Auto-Calculated Math (Do not change) ---
bb_width = bb_width_single * 2;
main_width = bb_width_single - (rail_width * 2);

// X centers for the window loops (Center of Board 1 & Board 2)
c1 = rail_width / 2;
c2 = rail_width + (main_width / 2);
window_x_centers = [c2, c2 + bb_width_single];

// Y centers for the 3 side dovetails
dt_y_centers = [dt_y_inset, bb_length / 2, bb_length - dt_y_inset];

// Y centers for the 4 windows (Bottom half, Top half)
window_y_centers = [bb_length / 4, (bb_length * 3) / 4];

// Polygon math
f_n = (dt_neck / 2) + dt_tol; f_h = (dt_head / 2) + dt_tol; f_d = dt_depth + dt_tol;
f_poly = [ [-f_n, 0], [-f_h, -f_d], [f_h, -f_d], [f_n, 0] ];

outer_w = bb_width + cavity_tol + (wall_thick * 2);
outer_l = bb_length + cavity_tol + (wall_thick * 2);

// --- Main Module ---
module dual_tray() {
  difference() {
    // 1. Base Solid Union 
    union() {
      translate([-wall_thick, -wall_thick, 0])
        linear_extrude(height = base_thick + lip_height)
          offset(r = corner_radius, $fn = 50)
            offset(r = -corner_radius)
              square([outer_w, outer_l]);
    }

    // 2. Subtractions (Center Cavity with Tolerance)
    translate([0, 0, base_thick])
      minkowski() {
        cube([bb_width + cavity_tol, bb_length + cavity_tol, lip_height]);
        cylinder(r1=0.2, r2=0, h=0.4, $fn=16);
      }

    // --- THE CROSS BRACE (Nested For Loop) ---
    for (x = window_x_centers) {
      for (y = window_y_centers) {
        translate([x, y, -1])
          linear_extrude(height = base_thick + 2)
            offset(r = corner_radius / 2, $fn = 50)
              offset(r = -(corner_radius / 2))
                // Width = 1 board minus 20mm. Height = half a board minus 20mm.
                square([bb_width_single - 20, (bb_length / 2) - 20], center=true);
      }
    }

    // Female Dovetails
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
    //       text("INSERT TEXT HERE",
    //         size = 4,
    //         font = "Liberation Sans:style=Bold",
    //         halign = "center",
    //         valign = "center");
  }
}

dual_tray();