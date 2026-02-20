// --- Parameters ---
arm_lengthH = 50;     // Length of arm horizontal in mm
arm_lengthV = 28;     // Length of arm vertical in mm
width = 30;          // Width of the brackets in mm
thickness = 7;       // Thickness of the material in mm

// Screw Dimensions 
//  add 0.5mm tolerance for 3D printing fit
printer_tolerance = 0.4; // Adjusted tolerance for better fit based on testing
screw_dia = 6.35;  // 1/4 inch. standard camera mount size (1/4)*2.54
//horizontal hole is for the screw, 
//vertical hole is for the bolt that attaches to the wall.
hole_diaH = screw_dia + printer_tolerance; 
hole_diaV = 12 + printer_tolerance; 



// Smoothness of the holes
$fn = 60; 

// --- Geometry ---
difference() {
    // 1. Create the L-Shape Body
    union() {
        // Horizontal Arm (X-axis)
        cube([arm_lengthH, width, thickness]);
        
        // Vertical Arm (Z-axis)
        // Note: We overlap the corner to create a solid object
        cube([thickness, width, arm_lengthV]);
        
        // Triangular support - Front side (Y=0)
        // translate([0, 0 , 0])
        //     linear_extrude(height = thickness)
        //         polygon(points = [[0, 0], [arm_lengthV, 0], [0, arm_lengthV]]);
        
        // Triangular support - Back side (Y=width)
        translate([0, width, 0])
            rotate([90, 0, 0])
                linear_extrude(height = thickness)
                    polygon(points = [[0, 0], [arm_lengthV, 0], [0, arm_lengthV]]);

        translate([0, thickness, 0])
            rotate([90, 0, 0])
                linear_extrude(height = thickness)
                    polygon(points = [[0, 0], [arm_lengthV, 0], [0, arm_lengthV]]);
    }

    // 2. Remove material for the Holes
    
    // Hole on Horizontal Arm
    // Positioned 10mm from the end edge, centered on width
    translate([arm_lengthH - 10, width / 2, -1])
        cylinder(h = thickness + 2, d = hole_diaH);

    // Hole on Vertical Arm
    // Positioned 10mm from the top edge, centered on width
    translate([-1, width / 2, arm_lengthV - 10])
        rotate([0, 90, 0]) // Rotate cylinder to point along X-axis
        cylinder(h = thickness + 2, d = hole_diaV);
}