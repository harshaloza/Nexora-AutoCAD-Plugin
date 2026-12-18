nxktab : dialog {
 label = "Nexora  |  Custom clockwise tab";
 : boxed_column {
  label = "Red profile";
  : edit_box { key="wid"; label="Tab width (mm)"; edit_width=14; }
  : edit_box { key="ext"; label="Tab length (mm)"; edit_width=14; }
  : edit_box { key="deg"; label="Angle (degrees)"; edit_width=14; }
 }
 : text { label="Length is measured from the rim to the flat tip."; }
 : text { label="0 = right, 90 = up. Angles increase counterclockwise."; }
 : text { label="Circles must be wider than the tab. Use mm drawings."; }
 : text { key="warn"; width=52; }
 ok_cancel;
}
