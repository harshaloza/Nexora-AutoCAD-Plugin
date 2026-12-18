nxwire : dialog {
 label = "Nexora  |  WireCut preview";
 : boxed_radio_column {
  label="1   Choose geometry";
  : radio_button { key="straight"; label="Straight   -   one profile"; value="1"; }
  : radio_button { key="taper"; label="Fixed taper   -   closed bottom profile"; }
  : radio_button { key="complex"; label="Complex   -   bottom then top, pick matching starts"; }
 }
 : boxed_column {
  label="2   Preview settings   /   millimetre drawings";
  : edit_box { key="height"; label="Distance between profile planes (mm)"; edit_width=12; }
  : edit_box { key="angle"; label="Taper from vertical (degrees)"; edit_width=12; }
  : toggle { key="inside"; label="Taper inward at the top"; }
  : toggle { key="manual"; label="Manual sync points - pick bottom and top pairs"; }
  : toggle { key="flip"; label="Reverse travel (both planes)"; }
  : text { label="Complex: magenta = bottom, yellow = top. First pair sets loop start."; }
 }
 : boxed_column {
  label="3   Cut side / XY preview";
  : radio_row {
   : radio_button { key="center"; label="On profile"; value="1"; }
   : radio_button { key="cavity"; label="Cavity (inside)"; }
   : radio_button { key="punch"; label="Punch (outside)"; }
   : radio_button { key="left"; label="Left"; }
   : radio_button { key="right"; label="Right"; }
  }
  : edit_box { key="offset"; label="Total offset per side (mm)"; edit_width=12; }
  : text { label="Cavity/punch follow the outline. Left/right follow travel."; }
 }
 : text { label="Local browser animation only. No machine output."; }
 : text { key="warn"; width=57; }
 : row {
  : button { key="accept"; label="Select and simulate"; is_default=true; }
  : cancel_button { }
 }
}
