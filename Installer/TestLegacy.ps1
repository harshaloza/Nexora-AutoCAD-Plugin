# Test both legacy installers on their own CLR. Needs .NET 3.5 enabled on the build PC.
param([ValidateSet('3.5','4.0')][string]$Only)
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
$temp=Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString())
New-Item -ItemType Directory $temp | Out-Null
try {
    foreach($case in @('3.5','v3.5','v2.0.50727','3.5.0.0'),@('4.0','v4.0.30319','v4.0.30319','4.0.0.0')) {
        $framework,$compiler,$runtime,$highest=$case
        if($Only -and $Only -ne $framework){continue}
        $exe=Join-Path $PSScriptRoot "Nexora Setup v2.0.1 (.NET $framework).exe"
        $resource=[Reflection.Assembly]::Load([IO.File]::ReadAllBytes($exe)).GetManifestResourceStream('plugin.zip')
        $files="$temp\files$framework"
        $zip=New-Object IO.Compression.ZipArchive $resource
        [IO.Compression.ZipFileExtensions]::ExtractToDirectory($zip,$files)
        $zip.Dispose()
        $test="$temp\Test$framework.exe"
        & "$env:WINDIR\Microsoft.NET\Framework\$compiler\csc.exe" /nologo /platform:x86 "/out:$test" "$PSScriptRoot\TestLegacy.cs"
        if($LASTEXITCODE){throw "Test compilation failed for $framework"}
        & $test $exe $runtime $highest $files
        if($LASTEXITCODE){throw "Checks failed for .NET $framework"}
    }
}finally{Remove-Item -LiteralPath $temp -Recurse -Force}
