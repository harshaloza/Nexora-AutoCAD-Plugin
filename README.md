<p align="center">
  <img src="Installer/Logo.png" width="64" height="64" alt="Nexora logo">
</p>

<h1 align="center">Nexora Plugin</h1>

<p align="center">
  <strong>Wire EDM drawing tools for AutoCAD on Windows</strong><br>
  Created by <strong>HARSHAL OZA</strong>
</p>

<p align="center">
  <a href="https://github.com/harshaloza/Nexora-AutoCAD-Plugin/releases/download/v2.0.6/Nexora-Universal-Setup-v2.0.6.exe"><img src="https://img.shields.io/badge/v2.0.6-Universal%20Setup-00796B?style=for-the-badge&amp;logo=github&amp;logoColor=white" alt="Download Nexora v2.0.6 Windows installers"></a>
  <a href="https://github.com/harshaloza/Nexora-AutoCAD-Plugin/releases/download/v2.0.6/Nexora-Setup-v2.0.6-NET3.5.exe"><img src="https://img.shields.io/badge/v2.0.6-NET%203.5%20Setup-365579?style=for-the-badge&amp;logo=github&amp;logoColor=white" alt="Download Nexora v2.0.6 .NET 3.5 installer"></a>
  <a href="https://github.com/harshaloza/Nexora-AutoCAD-Plugin/releases/download/v2.0.6/Nexora-Setup-v2.0.6-NET4.0.exe"><img src="https://img.shields.io/badge/v2.0.6-NET%204.0%20Setup-365579?style=for-the-badge&amp;logo=github&amp;logoColor=white" alt="Download Nexora v2.0.6 .NET 4.0 installer"></a>
</p>

<p align="center">
  <a href="#installation">Installation</a> ·
  <a href="#toolbar">18 tools</a> ·
  <a href="Docs/UserGuide.md">User guide</a> ·
  <a href="https://github.com/harshaloza/Nexora-AutoCAD-Plugin/releases/tag/v2.0.6">Release notes</a> · <a href="LICENSE">MIT License</a>
</p>

Prepare imported curves, add lead-ins, check synchronized wire travel and export annotated DXF files from one AutoCAD toolbar.

## Nexora 2.0.6 · Windows installers

[Setup and compatibility guide](Docs/UniversalSetup.md) · **HARSHAL OZA**

**Q** draws a square or rectangle from its center. Enter the full length and width using **Tab** to switch between fields. The live preview shows only the outline. Older hosts without the preview module prompt for the sizes separately.

**V** centers the selected window on portrait A4 at 1:1. You can zoom between picks. Running object snaps are temporarily disabled while selecting corners. If the window exceeds the printable area, select a smaller window. Nexora reuses existing toolbar buttons, icons and docking settings and skips repeated toolbar setup when you open another drawing in the same session. Each build retains the **S** and **P** fixes for AutoCAD 2004–2005 and the **D** export folder fix for Windows XP. For AutoCAD 2007, open a drawing before clicking **Install or repair**.

The v2 installer targets full AutoCAD 2004–2026 on Windows. This release includes 18 tools on the classic toolbar and, from 2009, a Nexora ribbon tab. AutoCAD 2007 is the live-tested release. Other versions need validation on their respective hosts.

**V** requires AutoCAD 2007 or later with DWG To PDF.pc3.

## Installation

**Requirements** — Windows and full AutoCAD. AutoCAD LT is excluded. Choose the installer that matches the PC. All three contain the same tools.

| Windows on the target PC | Installer |
| --- | --- |
| Windows 7, Windows XP SP3 with .NET 3.5 SP1, or the error "you first must install .NET Framework v4.0.30319" | [.NET 3.5 setup](https://github.com/harshaloza/Nexora-AutoCAD-Plugin/releases/download/v2.0.6/Nexora-Setup-v2.0.6-NET3.5.exe) |
| .NET Framework 4.0 installed, but not 4.5 or later | [.NET 4.0 setup](https://github.com/harshaloza/Nexora-AutoCAD-Plugin/releases/download/v2.0.6/Nexora-Setup-v2.0.6-NET4.0.exe) |
| Windows with .NET Framework 4.5 or later | [Universal setup](https://github.com/harshaloza/Nexora-AutoCAD-Plugin/releases/download/v2.0.6/Nexora-Universal-Setup-v2.0.6.exe) |

1. Download one installer from the table above. Run it under your usual Windows account.
2. Select a detected AutoCAD release. For first installation on 2004–2012, open a drawing in that release. For 2013–2026, close AutoCAD before setup.
3. Choose **Install or repair** and restart the selected release. Repeat for any additional versions.

The installers are unsigned. Windows may display a publisher warning. The [release page](https://github.com/harshaloza/Nexora-AutoCAD-Plugin/releases/tag/v2.0.6) includes SHA-256 checksums.

## Toolbar

The buttons appear in toolbar order. Select a tool name for detailed instructions.

| Icon | Tool | Function |
| :---: | :--- | :--- |
| <img src="Docs/Buttons/S.png" width="36" height="36" alt="S"> | **S** · [Spline to Arcs](Docs/UserGuide.md#convert-to-arcs) | Scan the drawing and replace eligible splines with fitted circular arcs. Keep the source color and layer. |
| <img src="Docs/Buttons/P.png" width="36" height="36" alt="P"> | **P** · [Polyline to Arcs](Docs/UserGuide.md#convert-to-arcs) | Convert dense 2D polylines with at least 100 parameter intervals into arcs. Use this for segmented imports. |
| <img src="Docs/Buttons/D.png" width="36" height="36" alt="D"> | **D** · [Export DXF 2007](Docs/UserGuide.md#export-a-dxf) | Export selected curves and annotations as 2007 DXF. AutoCAD 2004–2006 use 2004 DXF. |
| <img src="Docs/Buttons/B.png" width="36" height="36" alt="B"> | **B** · [Create Boundary](Docs/UserGuide.md#pick-a-boundary) | Click inside a loop to bridge small gaps and replace the contributing lines and arcs with a closed ByLayer polyline. |
| <img src="Docs/Buttons/X.png" width="36" height="36" alt="X"> | **X** · [Explode](Docs/UserGuide.md#separate-joined-curves) | Separate a joined polyline into individual lines and arcs with AutoCAD’s EXPLODE command. |
| <img src="Docs/Buttons/T.png" width="36" height="36" alt="T"> | **T** · [Taper Note](Docs/UserGuide.md#taper-annotation) | Place a framed taper note with angle, height and optional straight-cut details, or choose **Thickness Only**. |
| <img src="Docs/Buttons/A.png" width="36" height="36" alt="A"> | **A** · [Profile Arrow](Docs/UserGuide.md#profile-arrows) | Pick a curve and place a leader. Yellow identifies **Top**, magenta **Bottom** and red **Straight Cutting**. |
| <img src="Docs/Buttons/W.png" width="36" height="36" alt="W"> | **W** · [WireCut Preview](Docs/UserGuide.md#wirecut-geometry-preview) | Animate straight, taper or complex cuts. Pair top and bottom profiles and set manual sync points to check wire travel. |
| <img src="Docs/Buttons/E.png" width="36" height="36" alt="E"> | **E** · [Edit Polyline](Docs/UserGuide.md#e---edit-polyline) | Use PEDIT to join, close or edit profiles. Keep the resulting color and set linetype and lineweight to ByLayer. |
| <img src="Docs/Buttons/K.png" width="36" height="36" alt="K"> | **K** · [Circle and Tab](Docs/UserGuide.md#k---circle-and-tab) | Select circles and preview a normal profile, square tab or round tab. Set the entry angle and travel direction. |
| <img src="Docs/Buttons/L.png" width="36" height="36" alt="L"> | **L** · [Set ByLayer](Docs/UserGuide.md#l---set-bylayer) | Make selected curves inherit color, linetype and lineweight from their existing layers. |
| <img src="Docs/Buttons/F.png" width="36" height="36" alt="F"> | **F** · [ByLayer Defaults](Docs/UserGuide.md#f---bylayer-defaults) | Set drawing defaults and green dimensions with 5 mm text and 10 mm arrows. Choose whether to update existing dimensions. |
| <img src="Docs/Buttons/N.png" width="36" height="36" alt="N"> | **N** · [Lead In](Docs/UserGuide.md#n---lead-in) | Pick a hole and target edge. Join a horizontal or vertical lead to the profile and preserve its color, or choose a manual direction. |
| <img src="Docs/Buttons/G.png" width="36" height="36" alt="G"> | **G** · [Auto Lead](Docs/UserGuide.md#g---auto-lead) | Pick a hole and a circle, line or arc. Create the shortest valid horizontal or vertical lead and join the loop into a red polyline. |
| <img src="Docs/Buttons/R.png" width="36" height="36" alt="R"> | **R** · [Resize](Docs/UserGuide.md#r---resize) | Resize multiple circles, squares and rectangles while keeping their centers and rotation. Set rectangle width and height independently. |
| <img src="Docs/Buttons/C.png" width="36" height="36" alt="C"> | **C** · [Profile Check](Docs/UserGuide.md#c---profile-check) | Find gaps, open ends, branches, duplicate curves and tiny segments. Step through each problem. The drawing is not changed. |
| <img src="Docs/Buttons/V.png" width="36" height="36" alt="V"> | **V** · [PDF 1:1](Docs/UserGuide.md#v---pdf-11) | Pick two corners in model space to save a full-scale portrait A4 PDF. |
| <img src="Docs/Buttons/Q.png" width="36" height="36" alt="Q"> | **Q** · [Center Square](Docs/UserGuide.md#q---center-square) | Enter full length and width for a centered square or rectangle with four separate lines. |

> **Before converting a drawing**, save a copy. S and P scan model space, layouts and eligible named blocks. Both replace original geometry after checking the fitted arcs. Editing a block affects all its instances.

## Example workflow for a taper profile

1. **Prepare both profiles.** Use **S** for splines or **P** for dense polylines. Use **E** to join loose segments, keeping the top and bottom profiles separate.
2. **Check the outlines.** Use **C** to find gaps, open ends and duplicate curves, then fix them.
3. **Check travel.** Use **W** to pair the profiles, check direction and adjust synchronization at matching corners. The preview shows geometry only.
4. **Label the drawing.** Use **A** for color-based profile labels and **T** for the taper note.
5. **Export the DXF.** With **D**, select both profiles and every annotation component you want to include, including leader lines, text and borders.

## Setup and support

<details>
<summary><strong>Repair, update or remove the installer copy</strong></summary>

Select the same AutoCAD year in setup. See the [version-specific installation folders](Docs/UniversalSetup.md#installation-details). Keep drawings and personal files outside that folder. **Install or repair** replaces the installed copy. Run the newer installer to update it.

Choose **Remove** to uninstall and restore any previous Nexora startup. A toolbar from an earlier manual installation may reappear.

</details>

<details>
<summary><strong>AutoCAD 2007 only · Install manually from the source folder</strong></summary>

Keep the complete project together in a short local path. Open one AutoCAD 2007 drawing, press Esc twice and double-click **Restore Toolbar.vbs**. Keep that folder available and repeat setup after moving it or changing profiles.

</details>

<details>
<summary><strong>AutoCAD 2007 only · Troubleshoot the classic toolbar</strong></summary>

Right-click an empty toolbar area and enable **CUSTOM → Nexora Plugin**. If it is missing, save your work, close extra AutoCAD sessions and retry setup with a drawing open.

Setup uses `custom.mnl` beside `custom.cui`. If the file contains unrelated startup code, setup leaves it alone. Back it up before manually appending these lines. Substitute your actual source folder and restart AutoCAD.

~~~lisp
(load "D:/MY PROJECT/Nexora Plugin/Nexora.lsp")
(nx:toolbar "D:/MY PROJECT/Nexora Plugin")
~~~

To disable manual startup, close AutoCAD and remove only the Nexora lines from `custom.mnl`.

</details>

<details>
<summary><strong>Project files and rebuilding the installer</strong></summary>

| Location | Contents |
| --- | --- |
| `Nexora.lsp` | Startup and toolbar registration |
| `Commands/` | AutoLISP commands, including `CircleTools.lsp` for K |
| `Dialogs/` | Dialog layouts for T, W, K and R |
| `Icons/` | Standard and small toolbar bitmaps |
| `Preview/` | Offline WireCut viewer |
| `Docs/` | [User guide](Docs/UserGuide.md), [toolbar chart](Docs/Toolbar.png) and README icons |
| `Tools/` | Toolbar icon and chart generator |
| `Installer/` | Windows setup source, artwork and build scripts |

For v2 build prerequisites and package tests, see the [build guide](Docs/UniversalSetup.md#build-and-verify). Run the build from the repository root.

~~~powershell
powershell.exe -NoProfile -File .\Installer\Build.ps1
~~~

</details>

## License

Copyright © 2026 HARSHAL OZA. Distributed under the [MIT License](LICENSE).
