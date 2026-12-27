# Nexora Plugin project handover

Created by **HARSHAL OZA** · [MIT license](LICENSE)

## Current state

[PR #1](https://github.com/harshaloza/Nexora-AutoCAD-Plugin/pull/1) merged the four commits on `legacy-dotnet-installers` through `f7f931a`. The branch adds two legacy Windows installers and changes three of the 15 commands. The existing universal download and previously installed copies do not update when the source branch merges.

| Distribution | Status |
| --- | --- |
| [Universal v2.0.1](https://github.com/harshaloza/Nexora-AutoCAD-Plugin/releases/tag/v2.0.1) | Existing README download for .NET 4.5+. Includes the installer responsiveness fix. Predates the S, P and D changes. |
| [Legacy v2.0.2](https://github.com/harshaloza/Nexora-AutoCAD-Plugin/releases/tag/v2.0.2-legacy) | Published .NET 3.5 and 4.0 installers. Both contain the reviewed S, P and D source. |
| Universal v2.0.2 | Builds from this source. Tested locally, not published as a universal release during the merge. |

## What changed

- **S and P** in [SPLARC.lsp](Commands/SPLARC.lsp) check that a block exposes IsDynamicBlock before reading it. This avoids an unavailable-property error on AutoCAD 2004–2005 while retaining the dynamic-block exclusion where available.
- **D** in [NXDXF.lsp](Commands/NXDXF.lsp) uses the Windows Personal shell folder when an untitled drawing has no normal Documents directory. My Documents is the last fallback. Named drawings still default to their own folder.
- [Compat.cs](Installer/Compat.cs) supplies registry access, COM calls and embedded ZIP extraction for older frameworks. [Build.ps1](Installer/Build.ps1) builds all three installers. The installers run as x86 processes. The ribbon modules target both architectures.

## Verification before merge

- Rebuilt all three installers from an isolated checkout. Each passed install, repair and removal checks for 23 year-specific layouts in temporary directories. The two legacy installers also passed registry and COM tests on the installed CLR 2 and CLR 4 runtimes.
- Verified both checked-in legacy EXEs against the GitHub asset SHA-256 values and compared their embedded S, P and D code with the reviewed files.
- In a disposable AutoCAD 2007 drawing, S and P converted a spline and a dense polyline into five arcs in model space and five more in a named block. Yellow and magenta were preserved.
- D wrote an AC1021 DXF containing the selected circle and annotation without the unselected arcs. A separate test forced the missing-folder path and confirmed the Personal directory fallback. An object lacking IsDynamicBlock exercised the property guard.
- Only AutoCAD 2007 was tested live. Windows XP, AutoCAD 2004–2005, a 32-bit Windows host and modern ribbon workspaces still need direct testing. Package checks do not demonstrate host compatibility.

## Continuing development

Start with [setup and build prerequisites](Docs/UniversalSetup.md) and the [command guide](Docs/UserGuide.md). The command catalog in [Nexora.lsp](Nexora.lsp) feeds both the toolbar and the ribbon. Keep the matching AutoLISP files, dialogs, icons and toolbar labels together.

Run from the repository root in Windows PowerShell. Build first because the universal v2.0.2 EXE is generated locally. Use a temporary checkout to avoid replacing the published legacy binaries in your working tree.

~~~powershell
powershell.exe -NoProfile -File Installer/Build.ps1
powershell.exe -NoProfile -File Installer/TestPackages.ps1
powershell.exe -NoProfile -File Installer/TestLegacy.ps1
~~~

Before publishing a new universal release, verify the actual setup EXE on a fresh profile, check startup after restart, exercise all 15 tools on disposable drawings and confirm the downloaded asset hash. Update the README download button only after the corresponding asset is available.
