// --- Parameters ---

include <BOSL2/std.scad>;
include <BOSL2/threading.scad>;

// --- Head (Top) Dimensions ---
head_width = 15;       // Width of the T-handle
head_thickness = 5;    // Thickness of the handle

// --- Stem (Body) Dimensions ---
stem_length = 8;      // Length of the vertical part
stem_diameter = 12;    // Outer diameter (increased slightly to 12mm for wall strength)

// --- Screw / Thread Dimensions (1/4"-20 UNC) --
// Standard 1/4" screw is ~6.35mm. 
// We add tolerance because 3D printed holes shrink.
screw_hole_diameter = 6.35;
printer_tolerance = 0.5; // Legacy tolerance used by the custom thread cutter
bosl2_slop = 0.08;       // BOSL2 $slop (adds 4*$slop clearance to internal threads)
use_bosl2_threads = true;
thread_pitch = 1.27;     // 1/4-20 has a pitch of 1.27mm

// --- Flathead Slot Dimensions ---
slot_width = 2.5;
slot_depth = 2.0;

$fn = 64; // Smoothness resolution


// --- Modules ---

module english_thread_cutter(diameter, pitch, length) {
    // This creates the negative volume of the thread
    
    // 1. The Thread Helix
    turns = length / pitch;
    // Thread depth for 60-degree standard threads is approx 0.6 * pitch
    // We make it slightly deeper for 3D printing clearance
    t_depth = 0.65 * pitch; 
    
    intersection() {
        // Keep the threads inside a cylinder
        cylinder(d = diameter + 1, h = length);
        
        // Generate the twist
        linear_extrude(height = length, twist = -360 * turns, convexity = 10)
        translate([diameter/2 - t_depth/2, 0, 0])
        rotate([0, 0, 90])
        polygon(points=[
            [-t_depth, -pitch/2.2], // Bottom of V
            [0.2, 0],               // Tip of V (slightly truncated)
            [-t_depth, pitch/2.2]   // Top of V
        ]);
    }
    
    // 2. The Core Hole (Clearance for the screw shaft)
    cylinder(d = diameter - (0.5 * pitch), h = length);

    // 3. Lead-in Chamfer (The "Bearing" entry)
    // This creates a smooth cone at the bottom to catch the screw
    cylinder(d1 = diameter + 1.5, d2 = diameter - 1, h = 1.5);
}



// --- Main Render ---

// Flip model so the T-handle faces down for easier printing.
translate([0, 0, head_thickness])
rotate([180, 0, 0])
difference() {
    // 1. Positive Shape (The T-Knob)
    union() {
        // The Handle (Head)
        cylinder(d = head_width, h = head_thickness);
        
        // The Stem
        translate([0, 0, -stem_length])
        cylinder(d = stem_diameter, h = stem_length);
        
        // Fillet (Strengthens the neck)
        translate([0, 0, -1.5])
        cylinder(d1=stem_diameter, d2=stem_diameter+4, h=1.5);
    }

    // 2. Negative Shapes (Cuts)
    union() {
        // A. The Threaded Hole (The "Bearing Screw" Receptor)
        translate([0, 0, -stem_length - 0.1])
        if (use_bosl2_threads)
            threaded_rod(
                d = screw_hole_diameter,
                l = stem_length + head_thickness - 2, // Stop before breaking top surface
                pitch = thread_pitch,
                internal = true,
                bevel = true,
                blunt_start = true,
                anchor = BOT,
                $slop = bosl2_slop
            );
        else
            english_thread_cutter(
                diameter = screw_hole_diameter + printer_tolerance,
                pitch = thread_pitch,
                length = stem_length + head_thickness - 2 // Stop before breaking top surface
            );
        
        // B. The Screwdriver Slot (Top)
        translate([0, 0, head_thickness - slot_depth])
        cube([head_width + 2, slot_width, slot_depth + 1], center=true);
    }
}
