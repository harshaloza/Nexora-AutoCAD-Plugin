param([string]$Output,[int[]]$Years=(2009..2026))
$ErrorActionPreference='Stop'
& "$PSScriptRoot/References.ps1"
$cache=Join-Path $env:LOCALAPPDATA 'NexoraBuild/refs'
foreach($year in $Years){
    $refs=Get-ChildItem "$cache/$year" -Filter *.dll -Recurse | ForEach-Object {"/r:$($_.FullName)"}
    $argsList=@('/nologo','/target:library','/optimize+',"/out:$Output\NexoraRibbon$year.dll","$PSScriptRoot\..\Ribbon\Ribbon.cs","$PSScriptRoot\..\Ribbon\Square.cs")+$refs
    if($year -eq 2009){$argsList+="/define:ACAD2009"}
    if($year -le 2024){
        $legacy=$year -le 2012
        $ver=if($legacy){'v3.5'}else{'v4.0.30319'}
        $wpf=if($legacy){"${env:ProgramFiles(x86)}\Reference Assemblies\Microsoft\Framework\v3.0"}else{"$env:WINDIR\Microsoft.NET\Framework\v4.0.30319\WPF"}
        foreach($name in 'WindowsBase','PresentationCore','PresentationFramework'){$argsList+="/r:$wpf\$name.dll"}
        if(!$legacy){$argsList+='/r:System.Xaml.dll'}
        & "$env:WINDIR\Microsoft.NET\Framework\$ver\csc.exe" @argsList
    } else {
        $dotnet=Split-Path (Get-Command dotnet.exe).Source
        $sdk=Get-ChildItem "$dotnet/sdk" -Directory | Sort-Object {[version]$_.Name} -Descending | Select-Object -First 1
        foreach($pack in 'Microsoft.NETCore.App.Ref','Microsoft.WindowsDesktop.App.Ref'){
            $dir=Get-ChildItem "$dotnet/packs/$pack" -Filter '8.*' -Directory | Select-Object -First 1
            $argsList+=@(Get-ChildItem "$($dir.FullName)/ref/net8.0/*.dll" | Where-Object {$pack -ne "Microsoft.NETCore.App.Ref" -or $_.Name -ne "WindowsBase.dll"} | ForEach-Object {"/r:$($_.FullName)"})
        }
        & dotnet "$($sdk.FullName)/Roslyn/bincore/csc.dll" /nostdlib @argsList
    }
    if($LASTEXITCODE){throw "Ribbon compilation failed for $year"}
}
