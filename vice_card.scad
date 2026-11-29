include <qr_matrix.scad>

// Change to "base", "qr", "text", or "chip" for STL exports ("all" for preview)
part = "chip";

// --- Card Dimensions (ISO/IEC 7810 ID-1) ---
card_w   = 85.6;
card_h   = 54.0;
corner_r = 3.18;
card_t   = 1.2;   // 6 layers @ 0.20 mm total thickness
inlay_h  = 0.4;   // 2 layers @ 0.20 mm color depth

// --- Card Details ---
qr_box    = 36.0;
qr_pos    = [44.5, 9.0];
access_id = "CONOR_VC";
font_bold = "Helvetica:style=Bold";  // Swap to "Liberation Sans:style=Bold" if needed

$fn = 48;

module rounded_rect(w, h, r) {
    hull() {
        translate([r, r])         circle(r = r);
        translate([w - r, r])     circle(r = r);
        translate([r, h - r])     circle(r = r);
        translate([w - r, h - r]) circle(r = r);
    }
}

module faux_chip(w = 11.0, h = 8.5) {
    difference() {
        rounded_rect(w, h, 1.4);
        translate([0.9, 0.9]) rounded_rect(w - 1.8, h - 1.8, 0.8);
    }
    translate([w * 0.34, 0.8]) square([0.7, h - 1.6]);
    translate([w * 0.62, 0.8]) square([0.7, h - 1.6]);
    translate([0.8, h * 0.46]) square([w - 1.6, 0.7]);
}

// --- Shared 2D Layouts (used for both cutouts and inlays) ---
module qr_2d() {
    mod = qr_box / qr_size;
    translate(qr_pos)
    for (r = [0 : qr_size - 1]) {
        for (c = [0 : qr_size - 1]) {
            if (qr_matrix[r][c] == 1) {
                translate([c * mod, (qr_size - 1 - r) * mod])
                    square([mod + 0.02, mod + 0.02]);
            }
        }
    }
}

module text_2d() {
    translate([6.0, 44.5]) text("LEONIDA NET", size = 4.4, font = font_bold);
    translate([6.0, 39.2]) text("VC-06 ACCESS", size = 2.8, font = font_bold);
    translate([6.0, 36.5]) square([32.5, 0.8]);
    translate([6.0, 15.8]) text("ACCESS ID", size = 2.6, font = font_bold);
    translate([6.0, 10.2]) text(access_id, size = 4.4, font = font_bold);
    translate([6.0, 5.2])  text("CLEARANCE // 06", size = 2.6, font = font_bold);
}

module chip_2d() {
    translate([6.0, 23.5]) faux_chip();
}

// --- 3D Parts ---
module part_base() {
    difference() {
        linear_extrude(height = card_t)
            rounded_rect(card_w, card_h, corner_r);
        // Cut 0.4 mm pockets into the top face (+0.1 mm avoids coplanar artifacts)
        translate([0, 0, card_t - inlay_h])
            linear_extrude(height = inlay_h + 0.1) {
                qr_2d();
                text_2d();
                chip_2d();
            }
    }
}

module part_qr() {
    translate([0, 0, card_t - inlay_h])
        linear_extrude(height = inlay_h)
            qr_2d();
}

module part_text() {
    translate([0, 0, card_t - inlay_h])
        linear_extrude(height = inlay_h)
            text_2d();
}

module part_chip() {
    translate([0, 0, card_t - inlay_h])
        linear_extrude(height = inlay_h)
            chip_2d();
}

if (part == "all" || part == "base") color("white")    part_base();
if (part == "all" || part == "qr")   color("black")    part_qr();
if (part == "all" || part == "text") color("deeppink") part_text();
if (part == "all" || part == "chip") color("gold")     part_chip();
