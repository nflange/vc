include <qr_matrix.scad>

// Export each part: "base", "qr", "accent1", "accent2" ("all" for preview)
part = "all";

// --- Card Dimensions (ISO/IEC 7810 ID-1) ---
card_w    = 85.6;
card_h    = 54.0;
corner_r  = 3.18;
card_t    = 1.2;    // 6 layers @ 0.20 mm
inlay_h   = 0.4;    // 2 layers @ 0.20 mm

// Set to true to inlay a black magnetic stripe on the back face
include_magstripe = true;

// --- Card Details ---
qr_box    = 33.0;
qr_pos    = [46.5, 10.5];
access_id = "Clanagan97";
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

module faux_chip(w = 11.5, h = 8.8) {
    difference() {
        rounded_rect(w, h, 1.5);
        translate([0.9, 0.9]) rounded_rect(w - 1.8, h - 1.8, 0.8);
    }
    translate([w * 0.34, 0.8]) square([0.75, h - 1.6]);
    translate([w * 0.63, 0.8]) square([0.75, h - 1.6]);
    translate([0.8, h * 0.46]) square([w - 1.6, 0.75]);
}

module nfc_waves() {
    for (r = [2.2, 3.8, 5.4]) {
        intersection() {
            difference() {
                circle(r = r + 0.85);
                circle(r = r);
            }
            // Clip to right-facing 90-degree wedge
            polygon([[0, 0], [10, 10], [10, -10]]);
        }
    }
}

module outrun_sun(r = 4.6) {
    difference() {
        circle(r = r);
        // Two crisp horizontal sunset slices across the lower half
        translate([-r - 1, -1.5]) square([r * 2 + 2, 0.85]);
        translate([-r - 1, -3.4]) square([r * 2 + 2, 0.95]);
    }
}

module qr_brackets(x0, y0, size, arm = 4.6, t = 0.85) {
    // Bottom-left
    translate([x0, y0]) square([arm, t]);
    translate([x0, y0]) square([t, arm]);
    // Bottom-right
    translate([x0 + size - arm, y0]) square([arm, t]);
    translate([x0 + size - t, y0]) square([t, arm]);
    // Top-left
    translate([x0, y0 + size - t]) square([arm, t]);
    translate([x0, y0 + size - arm]) square([t, arm]);
    // Top-right
    translate([x0 + size - arm, y0 + size - t]) square([arm, t]);
    translate([x0 + size - t, y0 + size - arm]) square([t, arm]);
}

// --- 2D Layers per Color ---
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
    // Crisp dark sub-labels
    translate([6.0, 40.3])  text("VICE CITY // ACCESS", size = 2.2, font = font_bold);
    translate([6.0, 17.6])  text("ACCESS ID", size = 2.2, font = font_bold);
    translate([6.0, 5.4])   text("CLEARANCE 06", size = 2.2, font = font_bold);
    translate([30.2, 5.4])  text("12/26", size = 2.2, font = font_bold);
    translate([51.0, 48.2]) text("SCAN // VC-06", size = 2.1, font = font_bold);
    translate([48.5, 3.0])  text("LEONIDA RESERVE", size = 2.1, font = font_bold);
}

module accent1_2d() {
    // Primary neon header & Access ID
    translate([6.0, 44.5])  text("LEONIDA", size = 5.0, font = font_bold);
    translate([6.0, 38.0])  square([33.5, 0.9]);
    translate([6.0, 11.8])  text(access_id, size = 4.0, font = font_bold);

    // Outrun sliced sun
    translate([34.5, 28.9]) outrun_sun(4.6);

    // Keycard left-edge insert arrow
    translate([2.0, 28.9])  polygon([[0, 0], [2.2, 1.7], [2.2, -1.7]]);
}

module accent2_2d() {
    // Faux EMV chip & contactless waves
    translate([6.0, 24.5])  faux_chip();
    translate([19.2, 28.9]) nfc_waves();

    // Secondary divider bar
    translate([6.0, 36.4])  square([24.0, 0.75]);

    // Scanner viewfinder brackets (3.3 mm outside QR for clean quiet zone)
    qr_brackets(qr_pos[0] - 3.3, qr_pos[1] - 3.3, qr_box + 6.6);
}

module magstripe_2d() {
    intersection() {
        rounded_rect(card_w, card_h, corner_r);
        translate([0, 38.0]) square([card_w, 9.5]);
    }
}

// --- 3D Parts ---
module part_base() {
    difference() {
        linear_extrude(height = card_t)
            rounded_rect(card_w, card_h, corner_r);

        // Front inlays
        translate([0, 0, card_t - inlay_h])
            linear_extrude(height = inlay_h + 0.1) {
                qr_2d();
                accent1_2d();
                accent2_2d();
            }

        // Optional back magnetic stripe
        if (include_magstripe) {
            translate([0, 0, -0.1])
                linear_extrude(height = inlay_h + 0.1)
                    magstripe_2d();
        }
    }
}

module part_qr() {
    translate([0, 0, card_t - inlay_h])
        linear_extrude(height = inlay_h)
            qr_2d();
    if (include_magstripe) {
        linear_extrude(height = inlay_h)
            magstripe_2d();
    }
}

module part_accent1() {
    translate([0, 0, card_t - inlay_h])
        linear_extrude(height = inlay_h)
            accent1_2d();
}

module part_accent2() {
    translate([0, 0, card_t - inlay_h])
        linear_extrude(height = inlay_h)
            accent2_2d();
}

if (part == "all" || part == "base")    color("white")    part_base();
if (part == "all" || part == "qr")      color("black")    part_qr();
if (part == "all" || part == "accent1") color("deeppink") part_accent1();
if (part == "all" || part == "accent2") color("cyan")     part_accent2();
