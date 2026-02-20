/*
 3D Model for a Ceiling Motion Sensor Clamp
 Designed based on user specifications.

 --- Dimensions ---
 Cup:
 - Base Diameter: 150mm
 - Base Thickness: 10mm
 - Wall Thickness: 5mm
 - Wall Height: 20mm

 Clamp Arms:
 - Number of Arms: 3
 - Arm Height: 150mm (vertical part, from top of the cup)
 - Arm Angle: 45 degrees (top part, towards center)
 - Arm Extension: 10mm (length of the angled top part)
 - Arm Thickness: 10mm (assumed for stability)
*/

// --- Parameters ---
cup_diameter = 150;
cup_base_thickness = 10;
cup_wall_thickness = 10;
cup_wall_height = 60;

num_arms = 3;
arm_height = 150;
arm_angle = 30;
arm_extension = 40;
arm_thickness = 10; // Assumed thickness for the arms

// --- Model ---

// Use high resolution for smooth curves
$fn = 100;

// --- Main Body ---
union() {
    // 1. The Cup
    cup(cup_diameter, cup_base_thickness, cup_wall_height, cup_wall_thickness);

    // 2. The Arms
    // Distribute arms evenly around the cup
    for (i = [0 : num_arms - 1]) {
        angle = i * (360 / num_arms);
        rotate([0, 0, angle]) {
            // Position each arm on the outside of the cup wall
            // The arm starts on top of the wall
            translate([cup_diameter/2 - arm_thickness, -arm_thickness/2, cup_base_thickness + cup_wall_height]) {
                 clamp_arm(arm_height, arm_thickness, arm_angle, arm_extension);
            }
        }
    }
}

// --- Modules ---

// Module for the cup
module cup(diameter, base_thickness, wall_height, wall_thickness) {
    radius = diameter / 2;
    inner_radius = radius - wall_thickness;

    union() {
        // Base of the cup
        cylinder(h = base_thickness, r = radius);

        // Walls of the cup (as a separate hollow cylinder on top of the base)
        translate([0, 0, base_thickness]) {
            difference() {
                cylinder(h = wall_height, r = radius);
                cylinder(h = wall_height, r = inner_radius);
            }
        }
        // Screw hole in the center of the base
        cylinder(h = base_thickness + 1, r = 3, center = false);
    }
}

// Module for a single clamp arm
module clamp_arm(height, thickness, angle, extension) {
    union() {
        // Vertical part of the arm
        cube([thickness, thickness, height]);

        // Angled top part of the arm (the "clamp" part)
        // Position it at the top-front edge of the vertical part
        translate([thickness, thickness / 2, height]) {
            // Rotate it inwards (around the Y-axis)
            rotate([0, -angle, 0]) {
                // The extension part
                // We translate it back so it connects nicely
                translate([-extension, -thickness / 2, 0]) {
                    cube([extension, thickness, thickness]);
                }
            }
        }
    }
}
