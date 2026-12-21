# Nexora Plugin

Created by **HARSHAL OZA**

[![Download Nexora Plugin v1.0 Setup.exe](https://img.shields.io/badge/Download-Nexora%20Plugin%20v1.0%20Setup.exe-00796B?style=for-the-badge&logo=github&logoColor=white)](https://github.com/harshaloza/Nexora-AutoCAD-Plugin/releases/download/v1.0/Nexora-Setup.exe)

AutoCAD 2007 for Windows. The **Nexora Plugin** toolbar appears at the top of AutoCAD with fifteen buttons.

## Windows installer

1. Click the download button above to save **Nexora-Setup.exe**. Only the EXE is needed. Use Windows with full AutoCAD 2007, Visual LISP, the CUSTOM menu and .NET Framework 4.5 or later.
2. Double-click **Nexora-Setup.exe** and choose **Install or repair**. Use the same Windows account and privilege level as AutoCAD. Setup starts AutoCAD if needed. If startup fails, open AutoCAD yourself, wait for a drawing, press Esc twice and retry.
3. Look for the 15-button **Nexora Plugin** toolbar at the top. Restart AutoCAD to check automatic loading. Keep the EXE for updates, repairs and removal.

Setup installs to %LOCALAPPDATA%\Nexora\AutoCAD2007 for the current AutoCAD profile. Keep your drawings and custom files outside this managed folder. Running setup again replaces the installed copy. Run the latest installer after changing the source code. The EXE is unsigned.

Choose **Remove** in setup to remove this copy and restore any previous Nexora startup. If you had a manual setup, the old toolbar can return. Setup leaves unrelated custom.mnl code alone. Use manual setup below if your profile has its own startup file.

To rebuild the EXE from the project, run `powershell.exe -NoProfile -File .\Installer\Build.ps1` from the repository root with the .NET Framework compiler installed.

## Manual setup or repair from the source folder

1. Keep the complete project folder and its subfolders together. Use a short local path.
2. Open AutoCAD 2007 and wait until a drawing is open. Press Esc twice to finish any active command.
3. In File Explorer, double-click **Restore Toolbar.vbs** once.
4. Look for **S**, **P**, **D**, **B**, **X**, **T**, **A**, **W**, **E**, **K**, **L**, **F**, **N**, **G** and **R** at the top. The toolbar loads automatically on future starts. No APPLOAD or typing is needed.

Repeat setup after moving the folder or changing AutoCAD profiles. Keep the folder available when AutoCAD starts.

## Which button should I use?

![Nexora toolbar guide](Docs/Toolbar.png)

| Button | Action | What to select |
| --- | --- | --- |
| **S** - Spline to Arcs | Replace splines with circular arcs | Nothing. Processes the drawing. |
| **P** - Polyline to Arcs | Replace dense 2D polylines with arcs | Nothing. Processes the drawing. |
| **B** - Create Boundary | Replace lines and arcs with a closed ByLayer polyline | Click inside the loop. |
| **D** - Export DXF 2007 | Save an AutoCAD 2007 DXF | Select curves and any annotations to include. |
| **X** - Explode | Explode joined curves into separate segments | Select the polylines to separate. |
| **T** - Taper Note | Choose Full Taper Note or Thickness Only | Enter the values and pick the center. |
| **A** - Profile Arrow | Add a profile arrow and label | Click a curve and place the leader elbow. |
| **W** - WireCut Preview | Animated WireCut preview | Pick one profile or a bottom/top pair. |
| **E** - Edit Polyline | Native PEDIT | Edit, join or close profiles. E sets linetype and lineweight to ByLayer and keeps the resulting color. |
| **K** - Circle and Tab | Yellow circle or red tab | Choose Normal, Square or Round, select Clockwise or Anticlockwise, check the green preview arrows and click **Create Profile**. Width and length apply to tabs. |
| **L** - Set ByLayer | Color, linetype and lineweight | Select curves and click L to inherit all three from their existing layers. |
| **F** - ByLayer Defaults | Current drawing defaults | Set ByLayer defaults and green dimensions. Enter text height and arrow size, then choose whether to update existing dimensions. |
| **N** - Lead In | Join a lead and one profile | Click N, select a hole, then select the target edge. Auto Profile creates a horizontal or vertical lead and joins the loop and preserves the edge color. Choose Manual for a custom direction. |
| **G** - Auto Lead | Shortest horizontal or vertical lead | Select a start hole and a circle, line or arc. G traces the connected loop automatically. |
| **R** - Resize | Set circle diameter, square side or rectangle width and height | Select multiple profiles and enter the new sizes. Each center stays fixed. |

[Open the user guide](Docs/UserGuide.md) for detailed instructions, WireCut preview settings and manual sync points.

## Project folders

| Location | Contents |
| --- | --- |
| Nexora.lsp | Startup and toolbar registration. Keep this file beside Restore Toolbar.vbs. |
| Commands/ | AutoLISP commands for conversion, boundaries, export, annotations and WireCut |
| Dialogs/ | Taper annotation and WireCut dialog layouts |
| Icons/ | 24 px toolbar icons and 16 px versions in Small/ |
| Preview/ | Offline WireCut viewer template |
| Docs/ | User guide and illustrated toolbar reference |
| Tools/ | BuildIcons.ps1 regenerates the icons and guide using Windows PowerShell |

## If the toolbar is missing

- Right-click an empty toolbar area and look under **CUSTOM** for **Nexora Plugin**. Enable it if hidden.
- Close extra AutoCAD sessions after saving your work. Run **Restore Toolbar.vbs** again with one AutoCAD 2007 drawing open.
- The installer uses the CUSTOM menu group and writes **custom.mnl** beside custom.cui. If you already have a different custom.mnl, preserve it. For manual setup, append the following two lines to that file using your actual plugin path, then restart AutoCAD.

~~~lisp
(load "D:/MY PROJECT/Nexora Plugin/Nexora.lsp")
(nx:toolbar "D:/MY PROJECT/Nexora Plugin")
~~~

To disable automatic loading, close AutoCAD and remove only the Nexora startup lines from custom.mnl. If the file contains only the Nexora Plugin startup marker and launcher, you can rename it to custom.mnl.disabled.

K uses the AutoLISP file `Commands/CircleTools.lsp`.
