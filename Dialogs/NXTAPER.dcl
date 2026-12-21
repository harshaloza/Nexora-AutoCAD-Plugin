nxtaper : dialog {
 label = "Nexora Plugin  |  Taper annotation";
 : boxed_radio_row {
  label = "Note type";
  : radio_button { key = "full"; label = "Full Taper Note"; value = "1"; }
  : radio_button { key = "only"; label = "Thickness Only"; }
 }
 : boxed_column {
  label = "Cutting details";
  : edit_box { key = "angle"; label = "Taper angle (degrees)"; edit_width = 14; }
  : edit_box { key = "top"; label = "Top height (mm)"; edit_width = 14; }
  : edit_box { key = "thick"; label = "Thickness (mm)"; edit_width = 14; }
 }
 : boxed_column {
  label = "Auto-centered note";
  : edit_box { key = "font"; label = "Text height (drawing units)"; edit_width = 14; }
  : text { key = "hint"; width = 52; }
  : toggle { key = "red"; label = "Include red straight cutting"; value = "0"; }
  : text { label = "Pick the center after clicking Place. Border fits the text."; }
 }
 : text { key = "warn"; width = 56; value = ""; }
 : row { fixed_width = true; alignment = centered;
  : button { key = "accept"; label = "Place"; is_default = true; width = 14; }
  : cancel_button { }
 }
}
