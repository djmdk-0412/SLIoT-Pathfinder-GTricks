/* Pathfinder Smart Post - Final Enclosure Design
   University of Moratuwa - Engineering Project
*/

// --- 1. BOX DIMENSIONS ---
box_length = 154;
box_width = 124;
box_height = 75;
wall_thickness = 2;
corner_radius = 3;
skirt_depth = 10; // Extension below the floor for water protection

// --- 2. PCB DIMENSIONS ---
pcb_hole_dist_x = 104; 
pcb_hole_dist_y = 76; 
standoff_height = 25;   
standoff_diameter = 6;
pcb_screw_hole_dia = 2.5; 

// --- 3. LID SCREW SETTINGS ---
lid_screw_hole_dia = 3; 

// --- 4. COMPONENT HOLES SETTINGS ---
// Front Wall Components
led_hole_dia = 5.2;               
led1_pos_x = box_length/2 - 20;                  
led2_pos_x = box_length/2; 
led3_pos_x = box_length/2 + 20; 
led_pos_z = box_height-10;      

button_hole_dia = 16;           
button_pos_x = box_length/2;   
button_pos_z = box_height-35;    

mic_hole_dia = 2.5;               
mic_pos_x = (box_length / 2) + 40; 
mic_pos_z = 10;                   

// Side Wall (Right)
antenna_hole_dia = 6.5;           
antenna_pos_y = box_width / 2;
antenna_pos_z = box_height-10;

// Back Wall
usb_w = 10;        
usb_h = 7;         
usb_pos_x = (box_length / 2); 
usb_pos_z = standoff_height + 12;

// Bottom Floor (Pentagon)
pent_hole_dia = 4;            
pent_radius = 8;              
pent_center_x = box_length / 2;
pent_center_y = box_width / 2;
bmp_hole_dia = 4; // Center of pentagon

// Smoothness setting
$fn = 80; 

// --- MODULES ---

// Helper for rounded shapes
module rounded_rect(l, w, h, r) {
    hull() {
        translate([r, r, 0]) cylinder(r=r, h=h);
        translate([l-r, r, 0]) cylinder(r=r, h=h);
        translate([r, w-r, 0]) cylinder(r=r, h=h);
        translate([l-r, w-r, 0]) cylinder(r=r, h=h);
    }
}

module box_base() {
    
    // --- STEP A: WATER PROTECTION SKIRT ---
    // Solid walls extending downward into the negative Z direction
    difference() {
        translate([0, 0, -skirt_depth])
            rounded_rect(box_length, box_width, skirt_depth, corner_radius);
        
        translate([wall_thickness, wall_thickness, -skirt_depth - 1])
            rounded_rect(box_length - (wall_thickness*2), 
                         box_width - (wall_thickness*2), 
                         skirt_depth + 2, 
                         corner_radius - 0.5);
    }

    // --- STEP B: MAIN BOX & CUTOUTS ---
    difference() {
        // Main solid volume
        rounded_rect(box_length, box_width, box_height, corner_radius);
        
        // Hollow out the interior
        translate([wall_thickness, wall_thickness, wall_thickness])
            rounded_rect(box_length - (wall_thickness*2), 
                         box_width - (wall_thickness*2), 
                         box_height, 
                         corner_radius - 0.5); 
                                 
        // 1. LEDs (Front)
        translate([led1_pos_x, 0, led_pos_z]) rotate([-90, 0, 0]) cylinder(d=led_hole_dia, h=wall_thickness * 10, center=true);
        translate([led2_pos_x, 0, led_pos_z]) rotate([-90, 0, 0]) cylinder(d=led_hole_dia, h=wall_thickness * 10, center=true);
        translate([led3_pos_x, 0, led_pos_z]) rotate([-90, 0, 0]) cylinder(d=led_hole_dia, h=wall_thickness * 10, center=true);
            
        // 2. Button (Front)
        translate([button_pos_x, 0, button_pos_z]) rotate([-90, 0, 0]) cylinder(d=button_hole_dia, h=wall_thickness * 10, center=true);

        // 3. Microphone (Front)
        translate([mic_pos_x, 0, mic_pos_z]) rotate([-90, 0, 0]) cylinder(d=mic_hole_dia, h=wall_thickness * 10, center=true);

        // 4. Antenna (Side-Right)
        translate([box_length, antenna_pos_y, antenna_pos_z]) rotate([0, 90, 0]) cylinder(d=antenna_hole_dia, h=wall_thickness * 10, center=true);

        // 5. BMP280 Center Point (Floor)
        translate([box_length / 2, box_width / 2, 0]) cylinder(d=bmp_hole_dia, h=wall_thickness * 10, center=true);

        // 6. USB Port (Back)
        translate([usb_pos_x - (usb_w/2), box_width - wall_thickness, usb_pos_z]) cube([usb_w, wall_thickness * 10, usb_h]);

        // 7. Pentagon Ventilation (Floor)
        for (i = [0 : 72 : 359]) {
            translate([pent_center_x + pent_radius * cos(i), pent_center_y + pent_radius * sin(i), 0])
            cylinder(d=pent_hole_dia, h=wall_thickness * 10, center=true);
        }
    } 

    // --- STEP C: SOLID CORNER POSTS ---
    post_radius = corner_radius + 1.5;
    difference() {
        union() {
            translate([corner_radius, corner_radius, 0]) cylinder(r=post_radius, h=box_height);
            translate([box_length-corner_radius, corner_radius, 0]) cylinder(r=post_radius, h=box_height);
            translate([corner_radius, box_width-corner_radius, 0]) cylinder(r=post_radius, h=box_height);
            translate([box_length-corner_radius, box_width-corner_radius, 0]) cylinder(r=post_radius, h=box_height);
        }
        translate([corner_radius, corner_radius, wall_thickness]) cylinder(d=lid_screw_hole_dia, h=box_height+1);
        translate([box_length-corner_radius, corner_radius, wall_thickness]) cylinder(d=lid_screw_hole_dia, h=box_height+1);
        translate([corner_radius, box_width-corner_radius, wall_thickness]) cylinder(d=lid_screw_hole_dia, h=box_height+1);
        translate([box_length-corner_radius, box_width-corner_radius, wall_thickness]) cylinder(d=lid_screw_hole_dia, h=box_height+1);
    }

    // --- STEP D: PCB STANDOFFS ---
    off_x = (box_length - pcb_hole_dist_x) / 2;
    off_y = (box_width - pcb_hole_dist_y) / 2;
    difference() {
        union() {
            translate([off_x, off_y, wall_thickness]) cylinder(d=standoff_diameter, h=standoff_height);
            translate([off_x + pcb_hole_dist_x, off_y, wall_thickness]) cylinder(d=standoff_diameter, h=standoff_height);
            translate([off_x, off_y + pcb_hole_dist_y, wall_thickness]) cylinder(d=standoff_diameter, h=standoff_height);
            translate([off_x + pcb_hole_dist_x, off_y + pcb_hole_dist_y, wall_thickness]) cylinder(d=standoff_diameter, h=standoff_height);
        }
        translate([off_x, off_y, wall_thickness]) cylinder(d=pcb_screw_hole_dia, h=standoff_height+1);
        translate([off_x + pcb_hole_dist_x, off_y, wall_thickness]) cylinder(d=pcb_screw_hole_dia, h=standoff_height+1);
        translate([off_x, off_y + pcb_hole_dist_y, wall_thickness]) cylinder(d=pcb_screw_hole_dia, h=standoff_height+1);
        translate([off_x + pcb_hole_dist_x, off_y + pcb_hole_dist_y, wall_thickness]) cylinder(d=pcb_screw_hole_dia, h=standoff_height+1);
    }
} 

module box_lid() {
    difference() {
        rounded_rect(box_length, box_width, wall_thickness, corner_radius);
        lid_clearance = lid_screw_hole_dia + 0.4;
        translate([corner_radius, corner_radius, -1]) cylinder(d=lid_clearance, h=wall_thickness+2);
        translate([box_length-corner_radius, corner_radius, -1]) cylinder(d=lid_clearance, h=wall_thickness+2);
        translate([corner_radius, box_width-corner_radius, -1]) cylinder(d=lid_clearance, h=wall_thickness+2);
        translate([box_length-corner_radius, box_width-corner_radius, -1]) cylinder(d=lid_clearance, h=wall_thickness+2);
    }
}

// --- FINAL RENDER COMMANDS (LIFTED TO Z=0) ---
// We lift the box by the skirt_depth so it starts at the floor level
translate([0, 0, skirt_depth]) {
    box_base();
    
    // The lid stays relative to the box base
   translate([0, box_width + 10, 0]) 
        box_lid();
}