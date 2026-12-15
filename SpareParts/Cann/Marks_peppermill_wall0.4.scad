// Parametric Panel Clip - Enclosed 4-Wall Shaft
// All dimensions in mm

$fn = 80;

/* [Base Flange] */
flange_diameter  = 11.7;
flange_thickness = 0.5;

/* [Central Shaft] */
total_height     = 6.86;
tower_x          = 5.8; // Outer shaft width (was 6.06, walls were too thick)
tower_y          = tower_x; // Outer shaft depth

/* [Inner Hole] */
// Fixed size (the hole fits the grinder shaft, so don't tie it to the tower)
hole_x           = 4.99; // Inner hole width
hole_y           = 4.99; // Inner hole depth
// Wall = (tower - hole)/2 = 0.405mm

/* [Snap-Fit Wings] */
grip_clearance   = 0.0;  // Distance from flange to bottom of tab
//tab_outer_width  = 6.0;  // Width across expanded tabs
//tab_height       = 1.0;  // Ramp height

tab_outer_width  = 5.0;  // Width across expanded tabs
tab_height       = 0.0;  // Ramp height

// --- MODEL ASSEMBLY ---
tower_height = total_height - flange_thickness;

module clip() {
    difference() {
        union() {
            // Flat Base Flange
            cylinder(d = flange_diameter, h = flange_thickness);

            // Central Tower Shaft
            translate([-tower_x/2, -tower_y/2, flange_thickness])
                cube([tower_x, tower_y, tower_height]);

            // Ramped Snap Tabs
            translate([0, 0, flange_thickness + grip_clearance])
                hull() {
                    translate([-tab_outer_width/2, -tower_y/2, tab_height - 0.1])
                        cube([tab_outer_width, tower_y, 0.1]);
                    translate([-tower_x/2, -tower_y/2, 0])
                        cube([tower_x, tower_y, 0.1]);
                }
        }

        // Central Socket (Enclosed by 4 solid walls)
        translate([-hole_x/2, -hole_y/2, -0.5])
            cube([hole_x, hole_y, total_height + 1.0]);
    }
}

clip();