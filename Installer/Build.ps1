$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression.FileSystem
$root = Split-Path $PSScriptRoot
$temp = Join-Path ([IO.Path]::GetTempPath()) ([Guid]::NewGuid().ToString())
$payload = Join-Path $temp 'payload'
New-Item -ItemType Directory $payload | Out-Null
try {
    $files = @('Nexora.lsp','README.md','Restore Toolbar.vbs','Docs/UserGuide.md','Docs/Toolbar.png','Preview\WireView.html')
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
    $zip = Join-Path $temp 'plugin.zip'
    [IO.Compression.ZipFile]::CreateFromDirectory($payload,$zip)
    $compiler = "$env:WINDIR\Microsoft.NET\Framework\v4.0.30319\csc.exe"
    $out = Join-Path $PSScriptRoot 'Nexora Setup.exe'
    & $compiler /nologo /target:winexe /platform:x86 /optimize+ "/win32icon:$PSScriptRoot\Nexora.ico" "/resource:$PSScriptRoot\Logo.png,Logo.png" /r:System.IO.Compression.dll /r:System.IO.Compression.FileSystem.dll "/resource:$zip,plugin.zip" "/out:$out" "$PSScriptRoot\Setup.cs"
    if ($LASTEXITCODE) { throw 'Installer compilation failed' }
    Write-Output "Built $out with $($files.Count) files"
} finally {
    if ($temp -and (Test-Path -LiteralPath $temp)) { Remove-Item -Recurse -Force -LiteralPath $temp }
}
