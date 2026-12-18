nxwire : dialog {
 label = "Nexora  |  WireCut preview";
 : boxed_column {
  label = "1   Prepare profile";
  : row {
   : button { key="edit"; label="PEDIT profile..."; }
   : text { label="Edit or join curves, then click W again."; }
  }
 }
 : boxed_radio_column {
  label="2   Choose geometry";
  : radio_button { key="straight"; label="Straight   -   one profile"; value="1"; }
  : radio_button { key="taper"; label="Fixed taper   -   closed bottom profile"; }
  : radio_button { key="complex"; label="Complex   -   bottom then top, pick matching starts"; }
 }
 : boxed_column {
  label="3   Preview settings   /   millimetre drawings";
  : edit_box { key="height"; label="Distance between profile planes (mm)"; edit_width=12; }
  : edit_box { key="angle"; label="Taper from vertical (degrees)"; edit_width=12; }
  : toggle { key="inside"; label="Taper inward at the top"; }
  : toggle { key="manual"; label="Manual sync points - pick bottom and top pairs"; }
  : toggle { key="flip"; label="Reverse both profiles after aligning directions"; }
  : text { label="Complex: magenta = bottom, yellow = top. First pair sets loop start."; }
 }
 : text { label="Local browser animation only. No machine output."; }
 : text { key="warn"; width=57; }
 : row {
  : button { key="accept"; label="Select and simulate"; is_default=true; }
  : cancel_button { }
 }
}
