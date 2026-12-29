# Builds all three installers: .NET 3.5, .NET 4.0 and universal (.NET 4.5+).
# Each is a 32-bit program, so it runs on both 32-bit and 64-bit Windows.
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression.FileSystem
$root = Split-Path $PSScriptRoot
$temp = Join-Path ([IO.Path]::GetTempPath()) ([Guid]::NewGuid().ToString())
$payload = Join-Path $temp 'payload'
New-Item -ItemType Directory $payload | Out-Null
try {
    $files = @('Nexora.lsp','Commands\NexoraSquare.dll','Installer/Logo.png','README.md','LICENSE','Restore Toolbar.vbs','Docs/UserGuide.md','Docs/UniversalSetup.md','Docs/Toolbar.png','Preview\WireView.html')
    $files+=@(Get-ChildItem "$root/Docs/Buttons/*.png" | ForEach-Object {"Docs/Buttons/"+$_.Name})
    foreach ($folder in 'Commands','Dialogs','Icons') {
        Get-ChildItem (Join-Path $root $folder) -File -Recurse | Where-Object Extension -in '.lsp','.dcl','.bmp' |
            ForEach-Object { $files += $_.FullName.Substring($root.Length+1) }
    }
    foreach ($match in [regex]::Matches((Get-Content (Join-Path $root 'Restore Toolbar.vbs') | Where-Object { $_ -like 'For Each name In Array*' }),'(?i)"([^"]+\.(lsp|bmp|dcl|html))"')) {
        if ($files -notcontains $match.Groups[1].Value.Replace('/','\')) { throw "Missing $match" }
    }
    foreach ($item in $files) {
        $dest = Join-Path $payload $item
        New-Item -ItemType Directory -Force (Split-Path $dest) | Out-Null
        Copy-Item -LiteralPath (Join-Path $root $item) -Destination $dest
    }
    # The toolbar and ribbon share one command catalog.
    $rows=foreach($line in Get-Content "$root/Nexora.lsp") {
        if($line -match '\("([A-Z]) - ([^"]+)" "([A-Z]+)" "[A-Z]" ("[^"]+"|nil) "([^"]+)"'){
            $file=$Matches[4].Trim('"')
            if($file -eq 'nil'){$file='-'}
            $Matches[1],$Matches[2],$Matches[3],$file,$Matches[5] -join "`t"
        }
    }
    if($rows.Count -ne 18){throw 'Missing ribbon commands'}
    $rows | Set-Content "$payload/Buttons.tsv" -Encoding ascii
    & "$PSScriptRoot/BuildRibbon.ps1" -Output $payload
    $zip = Join-Path $temp 'plugin.zip'
    [IO.Compression.ZipFile]::CreateFromDirectory($payload,$zip)
    $sources = 'Compat.cs','Release.cs','Setup.cs' | ForEach-Object { "$PSScriptRoot\$_" }
    foreach ($target in '3.5','4.0','Universal') {
        $suffix = if ($target -eq 'Universal') { '' } else { " (.NET $target)" }
        $out = Join-Path $PSScriptRoot "Nexora Setup v2.0.6$suffix.exe"
        $clr = if ($target -eq '3.5') { 'v3.5' } else { 'v4.0.30319' }
        $argsList = @('/nologo','/target:winexe','/platform:x86','/optimize+',"/win32icon:$PSScriptRoot\Nexora.ico",
            "/resource:$PSScriptRoot\Logo.png,Logo.png","/resource:$zip,plugin.zip","/out:$out") + $sources
        $names = 'System','System.Core','System.Drawing','System.Windows.Forms','System.Xml','System.Xml.Linq'
        if ($target -eq '4.0') {
            # Compile against the real 4.0 API, not the 4.5+ assemblies that replace it on this PC.
            $refs = & "$PSScriptRoot/References.ps1" -Net40
            $argsList += @('/noconfig','/nostdlib',"/r:$refs\mscorlib.dll") + @($names | ForEach-Object { "/r:$refs\$_.dll" })
        } else { $argsList += $names | ForEach-Object { "/r:$_.dll" } }
        & "$env:WINDIR\Microsoft.NET\Framework\$clr\csc.exe" @argsList
        if ($LASTEXITCODE) { throw "Installer compilation failed for $target" }
        Write-Output "Built $out with 18 commands and 18 release-specific ribbon modules"
    }
} finally {
    if ($temp -and (Test-Path -LiteralPath $temp)) { Remove-Item -Recurse -Force -LiteralPath $temp }
}
