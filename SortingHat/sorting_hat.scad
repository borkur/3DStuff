// Sorting Hat (Harry Potter) - realistic, sculpted-surface version
//
// The hat body is a swept, displaced surface (polyhedron). The face, wrinkles,
// stitched seam, patch and tear are all height-field displacements of the cloth,
// so they behave like real folds instead of stuck-on shapes.
//
// Coordinates used for surface detail:  w = distance around the hat (mm, 0 = front, +w = right)
//                                       s = distance up the hat from the brim (mm)

hat_col = "#7a5a3a";

Nphi  = 560;   // cone: samples around
Nt    = 560;   // cone: samples along
BNphi = 480;   // brim: samples around
BNq   = 70;    // brim: samples radially

// ---------- helpers ----------
function sum(v)        = len(v) == 0 ? 0 : v * [for (x = v) 1];
function unit(v)       = v / norm(v);
function sstep(a, b, x) = let(u = min(1, max(0, (x - a) / (b - a)))) u * u * (3 - 2 * u);
// Rotated anisotropic gaussian bump at (w0,s0): half-widths a (along), b (across), angle ang, height amp
function G(w, s, w0, s0, a, b, ang, amp) =
    let(dx = w - w0, dy = s - s0,
        x =  dx * cos(ang) + dy * sin(ang),
        y = -dx * sin(ang) + dy * cos(ang))
    amp * exp(-(x * x) / (a * a) - (y * y) / (b * b));
function chain(w, s, pts, a, b, amp) = sum([for (p = pts) G(w, s, p[0], p[1], a, b, 0, amp)]);
function wrap(a) = a > 180 ? a - 360 : (a < -180 ? a + 360 : a);

// ---------- spine and profile of the cone ----------
P0 = [0, 0]; P1 = [0, 48]; P2 = [10, 100]; P3 = [62, 138];   // (y, z) cubic bezier
function bez(t)  = pow(1 - t, 3) * P0 + 3 * pow(1 - t, 2) * t * P1 + 3 * (1 - t) * t * t * P2 + t * t * t * P3;
function dbez(t) = 3 * pow(1 - t, 2) * (P1 - P0) + 6 * (1 - t) * t * (P2 - P1) + 3 * t * t * (P3 - P2);
function rad(t)  = 1.2 + 24.6 * pow(1 - t, 0.95);

// ---------- the face (all in w,s) ----------
function arc(g, cx, u0, u1, sc, sq, sl) =                 // lid-like arc: [w, s] points for u in -1..1
    [for (u = [-1 : 0.2 : 1]) [g * (cx + u0 * u), sc - sq * u * u - sl * u]];

function eye(w, s, g) =
      G(w, s, g * 7.2, 47.0, 4.6, 3.1, -g * 12, -1.7)    // socket
    + G(w, s, g * 7.2, 46.8, 2.7, 2.0, -g * 8,   1.5)    // eyeball
    + G(w, s, g * 7.0, 46.6, 0.7, 0.7, 0,       -0.9)    // pupil
    + chain(w, s, arc(g, 7.2, 4.0, 0, 49.4, 1.5, 0.9), 1.1, 1.1,  1.0)   // heavy upper lid
    + chain(w, s, arc(g, 7.2, 4.4, 0, 51.4, 1.0, 0.6), 1.0, 0.5, -0.45)  // lid crease
    + chain(w, s, arc(g, 7.2, 3.6, 0, 44.4, -1.2, 0.4), 1.0, 0.9,  0.5)  // lower lid
    + chain(w, s, arc(g, 7.2, 3.8, 0, 42.6, -1.0, 0.4), 1.0, 0.4, -0.4)  // eye bag crease
    + G(w, s, g * 14.6, 47.6, 2.0, 0.35,  g * 14, -0.55) // crow's feet
    + G(w, s, g * 14.4, 45.8, 2.0, 0.35, -g * 6,  -0.55)
    + G(w, s, g * 14.0, 49.4, 1.8, 0.35,  g * 32, -0.45);

function brow(w, s, g) =
    chain(w, s, [for (u = [0 : 0.125 : 1]) [g * (2.0 + 11.5 * u), 53.0 + 4.0 * u - 3.4 * u * u]], 1.6, 1.2, 1.1);

function fwrinkle(w, s, s0, a, k, amp) =
    amp * exp(-pow(w / a, 4) - pow((s - s0 - k * w * w) / 0.5, 2));

function nose(w, s) =
      G(w, s, 0, 44.5, 1.7, 7.0, 0, 1.5)                 // bridge
    + G(w, s, 0, 38.0, 2.6, 5.0, 0, 2.8)                 // body
    + G(w, s, 0, 34.0, 2.7, 2.3, 0, 2.2)                 // tip
    + G(w, s,  3.1, 34.2, 1.9, 1.7, 0, 1.5)              // nostril wings
    + G(w, s, -3.1, 34.2, 1.9, 1.7, 0, 1.5)
    + G(w, s,  1.5, 32.4, 0.9, 0.7, 0, -1.5)             // nostrils
    + G(w, s, -1.5, 32.4, 0.9, 0.7, 0, -1.5)
    + G(w, s,  4.9, 35.0, 0.5, 2.3, -15, -0.9)           // alar creases
    + G(w, s, -4.9, 35.0, 0.5, 2.3,  15, -0.9)
    + G(w, s, 0, 28.8, 0.9, 1.8, 0, -0.45);              // philtrum

function cheek(w, s, g) =
      G(w, s, g * 10.8, 31.0, 3.4, 4.5, 0, 1.4)
    + G(w, s, g * 9.0, 40.0, 4.0, 1.8, -g * 10, 0.6)
    + chain(w, s, [for (u = [0 : 0.125 : 1]) [g * (5.4 + 4.8 * u + 1.4 * sin(180 * u)), 36 - 12 * u]], 0.9, 1.5, -0.5)   // nasolabial fold
    + chain(w, s, [for (u = [0 : 0.125 : 1]) [g * (6.8 + 4.8 * u + 1.4 * sin(180 * u)), 36 - 12 * u]], 0.7, 1.5, 0.3)    // fold's outer lip
    + G(w, s, g * 10.5, 15.5, 3.2, 4.0, 0, 0.9);         // jowl

function sm(w) = 21 + 0.017 * w * w + 0.05 * w;           // mouth line (slightly crooked smile)
function mouth(w, s) =
    let(e = exp(-pow(w / 11.5, 4)), m = sm(w))
      e * (-2.4 * exp(-pow((s - m) / 0.75, 2))            // the slit
           + 1.5 * exp(-pow((s - m - 1.9) / 1.15, 2))     // upper lip
           + 1.7 * exp(-pow((s - m + 2.0) / 1.6, 2)))     // lower lip
    + G(w, s, 0, sm(0) + 2.6, 2.5, 0.9, 0, 0.7)           // cupid's bow
    + G(w, s, -12.4, sm(-12.4) + 0.6, 0.9, 0.9, 0, -0.9)  // corner dimples
    + G(w, s,  12.4, sm(12.4) + 0.6, 0.9, 0.9, 0, -0.9)
    + G(w, s, 0, 12.5, 5.2, 3.3, 0, 1.8)                  // chin
    + G(w, s, 0, 16.4, 4.6, 0.55, 0, -0.9);               // chin crease

function face(w, s) =
    (abs(w) > 22 || s < 6 || s > 72) ? 0 :
      eye(w, s, 1) + eye(w, s, -1) + brow(w, s, 1) + brow(w, s, -1)
    + fwrinkle(w, s, 60.5, 9.0, 0.012, -0.8) + fwrinkle(w, s, 63.5, 8.0, 0.014, -0.7) + fwrinkle(w, s, 66.3, 6.5, 0.016, -0.55)
    + nose(w, s) + cheek(w, s, 1) + cheek(w, s, -1) + mouth(w, s);

// ---------- cloth damage and craft ----------
function seam(sw, s) =                                   // stitched back seam
    s < 1 ? 0 :
      0.55 * exp(-pow(sw / 0.55, 2)) * (0.55 + 0.45 * sin(360 * s / 1.5))
    - 0.35 * exp(-pow((abs(sw) - 1.5) / 0.4, 2));

function patch(wp, s) =                                  // mended patch with stitching
    let(f = max(abs(wp) / 5.5, abs(s - 62) / 6.5))
      0.55 * (1 - sstep(0.96, 1.04, f))
    - 0.5  * exp(-pow((f - 1.08) / 0.05, 2))
    + 0.35 * exp(-pow((f - 0.86) / 0.045, 2)) * (0.5 + 0.5 * sin(360 * (wp + s) / 1.7));

function tear(wt, s) =                                   // frayed, wandering tear
    (s < 38 || s > 66) ? 0 :
    let(u = (s - 42) / 22, c = 1.0 * sin(300 * u),
        env = sstep(0, 0.05, u) * (1 - sstep(0.9, 1, u)))
    env * (-1.4 * exp(-pow((wt - c) / 0.45, 2))
           + 0.5 * exp(-pow((wt - c - 1.1) / 0.5, 2))
           + 0.5 * exp(-pow((wt - c + 1.1) / 0.5, 2)));

function disp(t, ph) =
    let(s = 150 * t, r = rad(t), k = PI / 180 * r,
        wf = wrap(ph) * k,
        fm = exp(-pow(wf / 17, 4) - pow((s - 38) / 36, 4)),
        calm = (1 - 0.7 * fm) * min(1, r / 6),
        gen = calm * ((0.5 - 0.2 * t) * sin(360 * s / 17 + 25 * sin(3 * ph + 40))
                    + 0.30 * sin(360 * s / 9.3 + 60 * sin(2 * ph) + 80)
                    + 0.45 * sin(5 * ph + 30 + 0.9 * s)
                    + 0.22 * sin(11 * ph + 100 + 2.1 * s)),
        oval = r * 0.03 * sin(2 * ph + 20) * min(1, r / 6))
    gen + oval
    + face(wf, s)
    + seam(wrap(ph - 180) * k, s)
    + patch(wrap(ph - 78) * k, s)
    + tear(wrap(ph - 290) * k, s);

function ring(t, ph) =
    let(c = bez(t), T = unit(dbez(t)), R = rad(t) + disp(t, ph))
    [0, c[0], c[1]] + R * (cos(ph) * [1, 0, 0] + sin(ph) * [0, T[1], -T[0]]);

module cone() {
    bc = (Nt + 1) * Nphi;       // bottom centre vertex
    ap = bc + 1;                // apex vertex
    c1 = bez(1); T1 = unit(dbez(1));
    pts = concat(
        [for (j = [0 : Nt]) for (i = [0 : Nphi - 1]) ring(j / Nt, 360 * i / Nphi)],
        [[0, 0, 0]],
        [[0, c1[0], c1[1]] + 0.6 * [0, T1[0], T1[1]]]
    );
    faces = concat(
        [for (j = [0 : Nt - 1]) for (i = [0 : Nphi - 1])
            let(i2 = (i + 1) % Nphi,
                a = j * Nphi + i, b = (j + 1) * Nphi + i, c = (j + 1) * Nphi + i2, d = j * Nphi + i2)
            each [[a, b, c], [a, c, d]]],
        [for (i = [0 : Nphi - 1]) [bc, i, (i + 1) % Nphi]],
        [for (i = [0 : Nphi - 1]) [ap, Nt * Nphi + (i + 1) % Nphi, Nt * Nphi + i]]
    );
    polyhedron(points = pts, faces = faces, convexity = 10);
}

// ---------- brim ----------
function Rb(ph) = 47 + 2.6 * sin(3 * ph + 50) + 1.8 * sin(5 * ph + 10) + 1.0 * sin(8 * ph + 120);
function ztop(q, ph) =
      3.2 - 8 * pow(q, 1.4)
    + q * q * (4.5 * sin(2 * ph + 60) + 2.8 * sin(3 * ph + 200) + 1.6 * sin(5 * ph + 30))
    + 0.45 * q * q * sin(11 * ph + 70 + 40 * q)
    + 0.35 * exp(-pow((q - 0.9) / 0.02, 2)) * (0.55 + 0.45 * sin(90 * ph))   // stitched hem
    - 0.25 * exp(-pow((q - 0.865) / 0.025, 2));
function bpt(m, ph) =
    let(top = m <= BNq,
        q = top ? m / BNq : (2 * BNq + 1 - m) / BNq,
        r = 17 + (Rb(ph) - 17) * q,
        z = top ? ztop(q, ph) : ztop(q, ph) - (2.2 - 0.9 * q))
    [r * cos(ph), r * sin(ph), z];

module brim() {
    Mp = 2 * (BNq + 1);
    pts = [for (m = [0 : Mp - 1]) for (i = [0 : BNphi - 1]) bpt(m, 360 * i / BNphi)];
    faces = [for (m = [0 : Mp - 1]) for (i = [0 : BNphi - 1])
        let(m2 = (m + 1) % Mp, i2 = (i + 1) % BNphi,
            a = m * BNphi + i, b = m * BNphi + i2, c = m2 * BNphi + i2, d = m2 * BNphi + i)
        each [[a, b, c], [a, c, d]]];
    polyhedron(points = pts, faces = faces, convexity = 10);
}

// ---------- eyes: white eyeballs with black irises, seated in the sockets ----------
// Place children on the cloth surface at (w, s), with local x = around, y = up the hat, z = outward.
module on_surface(w, s, out = 0) {
    t = s / 150;
    r = rad(t);
    ph = w / (PI / 180 * r);
    c = bez(t); T = unit(dbez(t));
    n = [cos(ph), sin(ph) * T[1], -sin(ph) * T[0]];       // outward normal
    a = [-sin(ph), cos(ph) * T[1], -cos(ph) * T[0]];      // tangent around the hat
    p = [0, c[0], c[1]] + (r + out) * n;
    multmatrix([[a[0], 0,    n[0], p[0]],
                [a[1], T[0], n[1], p[1]],
                [a[2], T[1], n[2], p[2]],
                [0,    0,    0,    1   ]]) children();
}

module eye_ball(g) {
    on_surface(g * 7.2, 46.3, -1.5) rotate([0, 0, -g * 8]) {
        color("#f4f1e8") scale([3.5, 2.2, 2.0]) sphere(1, $fn = 64);          // white
        color("#050505") translate([-g * 0.6, 0.35, 1.62]) scale([1.3, 1.3, 0.5]) sphere(1, $fn = 48);   // iris
    }
}

if (is_undef(PROBE)) {
    color(hat_col) { cone(); brim(); }
    eye_ball(1);
    eye_ball(-1);
}
