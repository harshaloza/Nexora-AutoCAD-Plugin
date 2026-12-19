nxktab : dialog {
 label = "Nexora  |  Circle and tab";
 : boxed_radio_row {
  label="Profile";
  : radio_button { key="plain"; label="Normal (yellow)"; }
  : radio_button { key="flattip"; label="Square tab (red)"; value="1"; }
  : radio_button { key="roundtip"; label="Round tab (red)"; }
 }
 : boxed_radio_row {
  label="Cut direction";
  : radio_button { key="cw"; label="Clockwise"; value="1"; }
  : radio_button { key="ccw"; label="Anticlockwise"; }
 }
 : row {
  : boxed_column {
   label = "Settings";
   : edit_box { key="wid"; label="Tab width (mm)"; edit_width=12; }
   : slider { key="swid"; min_value=1; max_value=1000; small_increment=1; big_increment=10; width=36; }
   : edit_box { key="ext"; label="Tab length (mm)"; edit_width=12; }
   : slider { key="sext"; min_value=1; max_value=1000; small_increment=1; big_increment=10; width=36; }
   : edit_box { key="deg"; label="Angle (degrees)"; edit_width=12; }
   : slider { key="sdeg"; min_value=0; max_value=360; small_increment=1; big_increment=15; width=36; }
   : text { label="Drag to preview or type and press Tab."; }
  }
  : boxed_column {
   label="Live preview";
   : row {
    : column {
     : image { key="profile"; width=29; aspect_ratio=1; color=0; }
     : text { key="source"; width=29; alignment=centered; }
    }
    : column {
     : image { key="detail"; width=29; aspect_ratio=1; color=0; }
     : text { label="Entry detail"; alignment=centered; }
    }
   }
   : text { label="Cyan = centerline. Green arrows = cut direction."; }
  }
 }
 : text { label="Length includes the tip. Round radius is half the width. Use mm drawings."; }
 : text { label="0 degrees points right, 90 points up. Sliders cover 0.01 to 10 mm. Type for other sizes."; }
 : text { key="warn"; width=80; }
 : row {
  alignment=centered;
  : button { key="accept"; label="Create Profile"; is_default=true; fixed_width=true; width=22; }
  : button { key="cancel"; label="Cancel"; is_cancel=true; fixed_width=true; width=16; }
 }
}
