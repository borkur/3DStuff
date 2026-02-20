// ==========================================
// Camera Screw Extension (1/4"-20 UNC)
// FIXED: High-Definition Threads
// ==========================================

/* [Global Settings] */
extension_length = 20; // [10:1:100]
body_diameter = 20; 
clearance = 0.6; // [0.1:0.05:0.8] Increase if threads are too tight

/* [Quality] */
$fn = 60; // Resolution (Higher = smoother but slower)

module main() {
    // Constants for 1/4"-20 UNC
    major_dia = 6.35; // 1/4 inch in mm
    pitch = 1.27;     // 20 threads per inch (25.4 / 20)
    
    difference() {
        // --- POSITIVE BODY ---
        union() {
            // 1. Grip Body
            knurled_cylinder(h=extension_length, d=body_diameter);
            
            // 2. The Male Screw (Top)
            translate([0, 0, extension_length]) {
                // We render the thread ON TOP of the cylinder
                make_thread(major_dia=major_dia, pitch=pitch, length=6, internal=false);
            }
            
            // 3. Tapered neck for strength
            translate([0,0,extension_length])
            cylinder(h=1, d1=major_dia+3, d2=major_dia, $fn=$fn);
        }

        // --- NEGATIVE SHAPES ---
        
        // 4. The Female Thread (Bottom Hole)
        translate([0, 0, -0.1]) {
            // We make a "screw" shape and subtract it to create the hole
            // We add 'clearance' to the diameter so the real screw fits
            make_thread(major_dia=major_dia + clearance, pitch=pitch, length=10, internal=true);
        }
        
        // 5. Chamfer for the hole (makes it easier to insert screw)
        translate([0,0,-0.1])
        cylinder(h=1.5, d1=major_dia+clearance+2, d2=major_dia+clearance, $fn=$fn);
    }
}

module knurled_cylinder(h, d) {
    difference() {
        cylinder(h=h, d=d, $fn=$fn);
        // Vertical cuts for grip
        for(i=[0:15]) {
            rotate([0,0,i*360/16])
            translate([d/2, 0, -1])
            cylinder(h=h+2, d=2, $fn=12); // Low poly for knurls is fine
        }
    }
}

// ==========================================
// THREAD ENGINE
// ==========================================
module make_thread(major_dia, pitch, length, internal=false) {
    
    // ISO/UTS Thread Geometry
    // The height of the thread triangle (H) is 0.866 * Pitch
    H = 0.866025 * pitch;
    
    // For 1/4-20, we need correct minor diameter
    // d_minor = d_major - 1.08 * P (approx standard)
    minor_dia = major_dia - (1.082532 * pitch);
    
    // Radius values
    R_major = major_dia / 2;
    R_minor = minor_dia / 2;
    
    // 1. THE CORE CYLINDER
    // If external (screw), we need a solid core.
    // If internal (hole), we don't need a core (the difference() in main handles it),
    // but we usually generate the whole solid shape to subtract.
    
    if (internal) {
         // For a hole, we create a solid cylinder representing the AIR
         // that the screw would occupy.
         union() {
            cylinder(r=R_minor, h=length, $fn=$fn);
            thread_spiral(R_minor, pitch, length, H);
         }
    } else {
        // For a screw
        union() {
            cylinder(r=R_minor, h=length, $fn=$fn);
            thread_spiral(R_minor, pitch, length, H);
        }
    }
}

module thread_spiral(radius, pitch, length, thread_depth) {
    // Calculate total rotation
    // 360 degrees per pitch
    // Negative twist for Right-Hand Thread standard
    turns = length / pitch;
    twist_angle = -360 * turns;
    
    // Overlap ensures the thread connects to the core
    overlap = 0.1;
    
    translate([0,0,0]) // Ensure it starts at 0
    linear_extrude(
        height = length, 
        twist = twist_angle, 
        slices = turns * 20, // High resolution slices
        convexity = 10
    )
    // Move the triangle out to the radius
    translate([radius - overlap, 0, 0])
    rotate([90, 0, 0]) // Stand the triangle up
    rotate([0, 0, -90]) // Face it outwards
    polygon(points=[
        [0, -pitch/2],           // Bottom of V
        [thread_depth+overlap, 0], // Tip of V (sticking out)
        [0, pitch/2]             // Top of V
    ]);
}

main();