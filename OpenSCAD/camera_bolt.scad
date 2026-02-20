// camera_bolt.scad
// A 1/4-20 camera bolt with flat T-handle
// Requires BOSL2 library installed in OpenSCAD library path

include <BOSL2/std.scad>;
include <BOSL2/threading.scad>;

// --- Parameters ---
handle_diameter = 10;      // Diameter of T-handle (mm)
handle_thickness = 5;     // Thickness of T-handle (mm)
plate_diameter = 7;       // Diameter of the plate under the handle (mm)
stem_length = 8 + plate_diameter;          // Length of stem (mm)
stem_diameter = 6.35;     // 1/4" bolt major diameter (mm)
thread_pitch = 1.27;      // 1/4-20 UNC pitch (mm)
bosl2_slop = 0.08;        // Clearance for 3D printing

$fn = 64; // Smoothness resolution

// --- Main Render ---
// Flipped 180° so T-handle faces down for easier printing.
translate([0, 0, handle_thickness])
rotate([180, 0, 0])
union() {
    // T-handle (flat disk)
    cylinder(d = handle_diameter, h = handle_thickness);

    // Bolt stem (threaded rod)
    translate([0, 0, -stem_length])
        threaded_rod(
            d = stem_diameter,
            l = stem_length,
            pitch = thread_pitch,
            internal = false,
            bevel = true,
            blunt_start = true,
            anchor = BOT,
            $slop = bosl2_slop
        );

    // Fillet (optional, strengthens neck)
    translate([0, 0, -1.5])
        cylinder(d1 = stem_diameter, d2 = stem_diameter + 4, h = 1.5);
}
