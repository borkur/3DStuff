// --- Parameters ---

// --- Head (Top) Dimensions ---
// Width of the flat top (mm) - Updated to 25mm
head_diameter = 25;
// Thickness of the flat top (mm)
head_thickness = 5;

// --- Body (Stem) Dimensions ---
// Length of the extension tube below the head (mm)
stem_length = 8; 
// Diameter of the extension tube (mm)
// Kept at ~10mm as requested before
stem_diameter = 10; 

// --- Flathead Slot Dimensions ---
slot_width = 2.5; 
slot_depth = 2.0;

// --- Thread Settings (1/4"-20 UNC) ---
screw_diameter = 6.35; 
pitch = 1.27; 
// Tolerance: Increase to 0.5 if your printer over-extrudes
tolerance = 0.4; 

$fn = 80; // Resolution

// --- Main Render ---

difference() {
    // 1. Positive Geometry (The T-Shape)
    union() {
        // The Wide Head (25mm)
        cylinder(d = head_diameter, h = head_thickness);
        
        // The Stem (Body)
        translate([0, 0, -stem_length])
        cylinder(d = stem_diameter, h = stem_length);
        
        // Fillet: Strengthens the connection between the wide head and thin stem
        translate([0, 0, -1])
        difference() {
            cylinder(d = stem_diameter + 4, h = 1);
            translate([0,0,-0.1])
            difference() {
                 cylinder(d = stem_diameter + 6, h = 1.2);
                 cylinder(d1 = stem_diameter, d2 = stem_diameter + 4, h = 1.2);
            }
        }
    }

    // 2. Negative Geometry (Cuts)
    union() {
        // The Threaded Hole (Standard 1/4"-20)
        translate([0, 0, -stem_length - 1])
        english_thread_cutter(screw_diameter + tolerance, pitch, head_thickness + stem_length + 2);
        
        // The Flathead Screwdriver Slot
        translate([0, 0, head_thickness - slot_depth])
        cube([head_diameter + 2, slot_width, slot_depth + 1], center=true);
    }
}

// --- Modules ---

module english_thread_cutter(maj_dia, pitch, length) {
    turns = length / pitch;
    thread_depth = 0.6 * pitch; 
    
    intersection() {
        cylinder(d = maj_dia + 1, h = length);
        
        linear_extrude(height = length, twist = -360 * turns, convexity = 10)
        translate([maj_dia/2 - thread_depth/2, 0, 0])
        rotate([0, 0, 90]) 
        polygon(points=[
            [-thread_depth, -pitch/2.5], 
            [0, 0], 
            [-thread_depth, pitch/2.5]
        ]);
    }
    
    // Chamfer for easy entry
    translate([0, 0, 0])
    cylinder(d1 = maj_dia + 1.5, d2 = maj_dia, h = 1.0);
}
