# Nexora Plugin

One-click arc conversion for AutoCAD 2007 on Windows.

Open AutoCAD and double-click **Restore Toolbar.vbs**. Repeat after moving the repository. The **To Arcs** toolbar uses the files in this folder.

- **S** replaces splines with circular arcs.
- **P** replaces 2D polylines with at least 100 parameter intervals. Use this for dense imported DXF curves.

Both actions scan model space, layouts and ordinary named blocks. Editing a block definition affects every instance. Locked layers, external references, anonymous and dynamic blocks are skipped. Test on a copy. The fit uses samples and a default tolerance of 0.01 drawing units. Inspect the result before saving.

## Development notes

SPLARC.lsp contains both commands. S.bmp and P.bmp are toolbar icons. In AutoCAD 2007 tests, a sample spline produced 26 arcs and a DXF with 10 dense polylines produced 63 arcs while preserving two lines. The legacy run-on-load script is kept locally in Archive and is excluded from Git.
