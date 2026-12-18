# Nexora Plugin

AutoCAD 2007 for Windows. The **Nexora Plugin** toolbar appears at the top of AutoCAD with thirteen buttons.

## First-time setup or repair

1. Keep the complete project folder and its subfolders together. On this PC the folder is **D:\MY PROJECT\Nexora Plugin**.
2. Open AutoCAD 2007 and wait until a drawing is open. Press Esc twice to finish any active command.
3. In File Explorer, double-click **Restore Toolbar.vbs** once.
4. Look for **S**, **P**, **D**, **B**, **X**, **T**, **A**, **W**, **E**, **C**, **J**, **R** and **K** at the top. The toolbar loads automatically on future starts. No APPLOAD or typing is needed.

Repeat setup after moving the folder or changing AutoCAD profiles. Keep the folder available when AutoCAD starts.

## Which button should I use?

| Button | Action | What to select |
| --- | --- | --- |
| Blue S | Replace splines with circular arcs | Nothing. Processes the drawing. |
| Green P | Replace dense 2D polylines with arcs | Nothing. Processes the drawing. |
| Purple B | Replace lines and arcs with a closed polyline | Click inside the loop. |
| Orange D | Save selected curves as an AutoCAD 2007 DXF | Select just the curves to export. |
| Red X | Explode joined curves into separate segments | Select the polylines to separate. |
| Teal T | Add a framed taper note | Enter the values and pick the center. |
| Blue A | Add a profile arrow and label | Click a curve and place the leader elbow. |
| W | Animated WireCut preview | Pick one profile or a bottom/top pair. |
| E | Native PEDIT | Select the profile to edit, join or close. |
| Split circle (C) | Split each circle into four arcs and a 45-degree radius | Preselect one or more circles parallel to XY. |
| J | Yellow circle PEDIT, one center-start clockwise polyline per circle | Preselect circles or click J and select them. |
| R | Red clockwise circle with 45-degree tab | Preselect one or more circles in a millimetre drawing. |
| K | Custom red clockwise tab | Select circles and specify width, length and angle. |

[Open the user guide](Docs/UserGuide.md) for detailed instructions, WireCut preview settings and manual sync points.

## Project folders

| Location | Contents |
| --- | --- |
| Nexora.lsp | Startup and toolbar registration. Keep this file beside Restore Toolbar.vbs. |
| Commands/ | AutoLISP commands for conversion, boundaries, export, annotations and WireCut |
| Dialogs/ | Taper annotation and WireCut dialog layouts |
| Icons/ | Toolbar bitmaps named after each button |
| Preview/ | Offline WireCut viewer template |
| Docs/ | User guide |
| Archive/ | Local legacy files excluded from Git. Do not load these at startup. |

## If the toolbar is missing

- Right-click an empty toolbar area and look under **CUSTOM** for **Nexora Plugin**. Enable it if hidden.
- Close extra AutoCAD sessions after saving your work. Run **Restore Toolbar.vbs** again with one AutoCAD 2007 drawing open.
- The installer uses the CUSTOM menu group and writes **custom.mnl** beside custom.cui. If you already have a different custom.mnl, preserve it. For manual setup, append the following two lines to that file using your actual plugin path, then restart AutoCAD.

~~~lisp
(load "D:/MY PROJECT/Nexora Plugin/Nexora.lsp")
(nx:toolbar "D:/MY PROJECT/Nexora Plugin")
~~~

To disable automatic loading, close AutoCAD and remove only the Nexora startup lines from custom.mnl. If the file contains only the Nexora Plugin startup marker and launcher, you can rename it to custom.mnl.disabled.
