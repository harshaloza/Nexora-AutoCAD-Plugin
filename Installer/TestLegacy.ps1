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
        # Setup must be 32-bit and the ribbon modules must load in 32-bit and 64-bit AutoCAD.
        if([Reflection.AssemblyName]::GetAssemblyName($exe).ProcessorArchitecture -ne 'X86'){throw "Setup for .NET $framework is not 32-bit"}
        $files="$temp\files$framework"
        $zip=New-Object IO.Compression.ZipArchive $resource
        [IO.Compression.ZipFileExtensions]::ExtractToDirectory($zip,$files)
        $zip.Dispose()
        $modules=@(Get-ChildItem $files -Filter 'NexoraRibbon*.dll')
        if($modules.Count -ne 18){throw 'Expected 18 ribbon modules'}
        foreach($module in $modules){
            if([Reflection.AssemblyName]::GetAssemblyName($module.FullName).ProcessorArchitecture -ne 'MSIL'){throw "$module does not support both 32-bit and 64-bit"}
        }
        $test="$temp\Test$framework.exe"
        & "$env:WINDIR\Microsoft.NET\Framework\$compiler\csc.exe" /nologo /platform:x86 "/out:$test" "$PSScriptRoot\TestLegacy.cs"
        if($LASTEXITCODE){throw "Test compilation failed for $framework"}
        & $test $exe $runtime $highest $files
        if($LASTEXITCODE){throw "Checks failed for .NET $framework"}
    }
}finally{Remove-Item -LiteralPath $temp -Recurse -Force}
