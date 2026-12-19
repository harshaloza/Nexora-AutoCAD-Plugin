nxktab : dialog {
 label = "Nexora  |  Custom clockwise tab";
 : boxed_column {
  label = "Red profile";
  : edit_box { key="wid"; label="Tab width (mm)"; edit_width=14; }
  : edit_box { key="ext"; label="Tab length (mm)"; edit_width=14; }
  : edit_box { key="deg"; label="Angle (degrees)"; edit_width=14; }
 }
 : boxed_radio_row {
  label="Outward tip shape";
  : radio_button { key="flattip"; label="Flat"; value="1"; }
  : radio_button { key="roundtip"; label="Round (semicircle)"; }
 }
 : text { label="Length runs from the rim to the outermost point."; }
 : text { label="Round tip radius = half the tab width."; }
 : text { label="0 = right, 90 = up. Angles increase counterclockwise."; }
 : text { label="Circles must be wider than the tab. Use mm drawings."; }
 : text { key="warn"; width=52; }
 ok_cancel;
}
