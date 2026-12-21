nxresize : dialog {
 label = "Nexora | Resize profiles";
 : boxed_column {
  label = "Exact dimensions (mm)";
  : text { key="summary"; width=52; }
  : edit_box { key="dia"; label="Circle diameter"; edit_width=16; }
  : edit_box { key="side"; label="Square side length"; edit_width=16; }
 }
 : boxed_column {
  label="Rectangles (mm)";
  : edit_box { key="width"; label="Width"; edit_width=16; }
  : edit_box { key="height"; label="Height"; edit_width=16; }
  : text { label="Width follows the edge closest to horizontal."; }
 }
 : text { label="Each profile keeps its own center and rotation."; }
 : text { label="Leave a field blank to keep those sizes unchanged."; }
 : text { key="warn"; width=52; }
 ok_cancel;
}
