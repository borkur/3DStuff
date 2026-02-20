// Tripod Screw Bolt (1/4"-20 UNC Standard)
// Designed as a double-ended threaded rod/stud.

/* [Parameters] */
bolt_diameter = 6.35; // Standard 1/4" tripod screw diameter.
bolt_length = 13;
thread_pitch = 1.27;  // 20 threads per inch (25.4 / 20)
$fn = 60;             // Smoothness

/* [Hidden] */
tolerance = 0.1; 

// --- Main Render ---

intersection() {
    // Creating the threaded rod
    screw_thread(bolt_diameter - tolerance, thread_pitch, bolt_length);

    // Chamfering both ends (cutting off sharp edges)
    union() {
        // Main cylinder body
        translate([0, 0, 1])
            cylinder(h = bolt_length - 2, r = bolt_diameter/2 + 1); 
        
        // Bottom chamfer
        cylinder(h = 1, r1 = bolt_diameter/2 - 0.5, r2 = bolt_diameter/2 + 0.1);
        
        // Top chamfer
        translate([0, 0, bolt_length - 1])
            cylinder(h = 1, r1 = bolt_diameter/2 + 0.1, r2 = bolt_diameter/2 - 0.5);
    }
}

// --- Modules ---

// Robust Thread Module using Linear Extrude
module screw_thread(od, pitch, length) {
    // Thread parameters
    // ISO Standard approx: H = 0.866*P, Depth = 0.541*P (internal) or 0.613*P (external)
    // We use a simplified robust triangular profile
    
    thread_depth = 0.6 * pitch; 
    id = od - 2 * thread_depth;
    
    turns = length / pitch;
    segments = $fn ? $fn : 32;
    
    // Create the thread spiral
    linear_extrude(height = length, twist = -360 * turns, slices = turns * segments, convexity = 10)
        projection(cut = true)
            translate([0, 0, 0])
            rotate([90, 0, 0])
            translate([0, 0, 0])
            polygon(points = [
                [id/2, -pitch/2],  // Bottom Inner
                [od/2, 0],         // Peak Outer
                [id/2, pitch/2],   // Top Inner
                [0, pitch/2],      // Close to axis
                [0, -pitch/2]      // Close to axis
            ]);
            
    // Core cylinder
    cylinder(r = id/2, h = length);
}
