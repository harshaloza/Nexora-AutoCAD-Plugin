# Nexora Plugin 2.0.5 for Windows

Created by **HARSHAL OZA**

## Install

Use [Nexora-Universal-Setup-v2.0.5.exe](https://github.com/harshaloza/Nexora-AutoCAD-Plugin/releases/download/v2.0.5/Nexora-Universal-Setup-v2.0.5.exe) or the identical **Nexora Setup v2.0.5.exe** in the Installer folder. This standalone installer includes the commands, toolbar icons, dialog layouts, WireCut viewer and ribbon modules. The installer is unsigned.

1. Start each full AutoCAD release once to initialize its profile. The universal installer requires Windows with .NET Framework 4.5 or later. Older PCs can use a [legacy installer](#older-windows-pcs). AutoCAD LT, Mac and Web are outside the supported targets.
2. Run setup under your usual Windows account. Select a detected AutoCAD release in the dropdown. If setup asks you to open AutoCAD, wait for the command prompt and retry. Setup checks the 32-bit and 64-bit AutoCAD registry entries and looks for acad.exe.
3. Follow the instructions shown for the selected release and click **Install or repair**. Repeat for additional versions.
4. Restart the selected AutoCAD release. On a ribbon workspace, look for the **Nexora** tab. If the ribbon is hidden, enter `RIBBON`. The **Nexora Plugin** classic toolbar is also available.

| Target | Setup instructions | Interface | D output |
| --- | --- | --- | --- |
| 2004–2006 | Open the target release with a drawing | Classic toolbar | 2004 DXF |
| 2007–2008 | Open the target release with a drawing | Classic toolbar | 2007 DXF |
| 2009–2012 | Open the target release for first install. Close AutoCAD for repair or removal. | Classic toolbar and ribbon | 2007 DXF |
| 2013–2026 | Close AutoCAD before setup | Classic toolbar and ribbon | 2007 DXF |

Only AutoCAD 2007 has been tested in a running installation. The other releases are compatibility targets. Packaging checks cover all 23 years. The 18 ribbon modules compile against release-specific references. Before production use on another release, check the tools on a copy of a drawing and confirm the DXF format in the receiving software.

## Older Windows PCs

The [v2.0.5 release](https://github.com/harshaloza/Nexora-AutoCAD-Plugin/releases/tag/v2.0.5) contains the same tools and setup steps for PCs without .NET Framework 4.5.

| Windows on the target PC | Installer |
| --- | --- |
| Windows 7, Windows XP SP3 with .NET 3.5 SP1, or the error "you first must install .NET Framework v4.0.30319" | [.NET 3.5 setup](https://github.com/harshaloza/Nexora-AutoCAD-Plugin/releases/download/v2.0.5/Nexora-Setup-v2.0.5-NET3.5.exe) |
| .NET Framework 4.0 installed, but not 4.5 or later | [.NET 4.0 setup](https://github.com/harshaloza/Nexora-AutoCAD-Plugin/releases/download/v2.0.5/Nexora-Setup-v2.0.5-NET4.0.exe) |
| Windows with .NET Framework 4.5 or later | [Universal setup](https://github.com/harshaloza/Nexora-AutoCAD-Plugin/releases/download/v2.0.5/Nexora-Universal-Setup-v2.0.5.exe) |

Windows 7 normally includes .NET Framework 3.5.1. If it is turned off, enable it under **Control Panel → Programs → Turn Windows features on or off**.

### Windows XP (32-bit) with AutoCAD 2004 or 2007

Install Windows XP SP3 and the full offline package of .NET Framework 3.5 SP1, then use the .NET 3.5 setup. The universal setup cannot run on XP. Copy the installer from a newer PC if the XP browser cannot open GitHub.

**W · WireCut Preview is not available on XP** because it needs a current web browser. V requires AutoCAD 2007 or later and DWG To PDF.pc3. This combination has not been tested on a real XP PC, so try the tools on a copy of a drawing first.

## Ribbon panels

| Panel | Tools |
| --- | --- |
| Prepare | S · Spline to Arcs, P · Polyline to Arcs, B · Create Boundary, C · Profile Check |
| Profiles | X · Explode, E · Edit Polyline, K · Circle and Tab |
| Lead & resize | N · Lead In, G · Auto Lead, R · Resize |
| Wire EDM | T · Taper Note, A · Profile Arrow, W · WireCut Preview |
| Drawing | Q · Center Square, L · Set ByLayer, F · ByLayer Defaults, D · Export DXF, V · PDF 1:1 (2007+ with DWG To PDF.pc3) |

The ribbon and toolbar use the same [18 command definitions](../Nexora.lsp). See the [user guide](UserGuide.md) for selection and operation details.

## Installation details

- **2004–2012** use a version-specific folder under `%LOCALAPPDATA%\Nexora` and an AutoCAD menu startup file. Setup checks the connected release and protects unrelated startup code. If multiple releases share a COM registration, open only the target release before installing. If the CUSTOM group is unavailable, setup tries a separate legacy partial menu.
- **2013–2026** use a per-user bundle under `%APPDATA%\Autodesk\ApplicationPlugins\NexoraYYYY.bundle`. Each manifest targets one release. Approved plugin loading and a ribbon workspace are required. If your organization blocks plugins, ask the CAD administrator to review that specific bundle. Keep AutoCAD security controls enabled.
- Run setup again and select the same year to repair or remove the installed files. Keep drawings and personal files outside managed installation folders. Restart AutoCAD after changes. A previous manually installed toolbar can return after removal.
- The manual Restore Toolbar.vbs utility is for the original 2007 workflow. Use the EXE for v2 deployment.

## Build and verify

Use Windows PowerShell 5.1, .NET Framework 3.5 and 4.x compilers with WPF reference assemblies, the .NET 8 Windows Desktop targeting pack and a .NET SDK. Internet access is needed for the first reference download. Build scripts cache NuGet references under `%LOCALAPPDATA%\NexoraBuild\refs`. The 2009–2014 reference packages are community packaged. Later releases use AutoCAD.NET packages. Only Nexora assemblies are deployed.

~~~powershell
powershell.exe -NoProfile -File .\Installer\Build.ps1
powershell.exe -NoProfile -File .\Installer\TestPackages.ps1
powershell.exe -NoProfile -File .\Installer\TestLegacy.ps1
~~~

One build creates three installers in the Installer folder: `Nexora Setup v2.0.5 (.NET 3.5).exe`, `Nexora Setup v2.0.5 (.NET 4.0).exe` and the universal `Nexora Setup v2.0.5.exe`. Each runs on 32-bit and 64-bit Windows. The ribbon modules support 32-bit and 64-bit AutoCAD. TestLegacy.ps1 needs .NET Framework 3.5 enabled.

The package tests use temporary directories and leave the active AutoCAD profile alone. They do not launch every AutoCAD version.
