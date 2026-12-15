// Parametric Panel Clip - Enclosed 4-Wall Shaft
// All dimensions in mm

$fn = 80;

/* [Base Flange] */
flange_diameter  = 11.7;
flange_thickness = 0.5;

/* [Central Shaft] */
total_height     = 6.86;
tower_x          = 6.06; // Outer shaft width
tower_y          = tower_x; // Outer shaft depth

/* [Inner Hole] */
// Must be smaller than outer shaft to keep all 4 walls solid
hole_x           = tower_x - 1.07; // Inner hole width (1.0mm wall thickness on X sides)
hole_y           = tower_y - 1.07; // Inner hole depth (0.5mm wall thickness on Y sides)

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