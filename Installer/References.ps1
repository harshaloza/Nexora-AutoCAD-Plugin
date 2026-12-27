# Download compile-time references only. Never deploy Autodesk assemblies.
param([switch]$Net40)
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.IO.Compression.FileSystem
$cache=Join-Path $env:LOCALAPPDATA 'NexoraBuild/refs'
if($Net40){
    $id='microsoft.netframework.referenceassemblies.net40';$version='1.0.3'
    $dir=Join-Path $cache "net40/$version"
    if(!(Test-Path "$dir/ready")){
        New-Item -ItemType Directory -Force $dir | Out-Null
        $tmp=Join-Path $dir 'refs.zip'
        Invoke-WebRequest "https://api.nuget.org/v3-flatcontainer/$id/$version/$id.$version.nupkg" -OutFile $tmp -UseBasicParsing
        $archive=[IO.Compression.ZipFile]::OpenRead($tmp)
        try {
            foreach($entry in $archive.Entries){
                if($entry.FullName -match '^build/\.NETFramework/v4\.0/[^/]+\.dll$'){
                    [IO.Compression.ZipFileExtensions]::ExtractToFile($entry,(Join-Path $dir $entry.Name),$true)
                }
            }
        } finally {$archive.Dispose();Remove-Item -LiteralPath $tmp}
        Set-Content "$dir/ready" $version
    }
    return $dir
}
function Get-ReferenceFiles($year,$id,$version){
    $dir=Join-Path $cache "$year/$id"
    if((Test-Path "$dir/ready") -and (Get-Content "$dir/ready") -eq $version -and ($year -ne 2009 -or (Test-Path "$dir/AcRibbon.dll"))){return}
    New-Item -ItemType Directory -Force $dir | Out-Null
    $url="https://api.nuget.org/v3-flatcontainer/$id"

    $tmp=Join-Path $dir 'refs.zip'
    Invoke-WebRequest "$url/$version/$id.$version.nupkg" -OutFile $tmp -UseBasicParsing
    $archive=[IO.Compression.ZipFile]::OpenRead($tmp)
    try {
        foreach($entry in $archive.Entries){
            if($entry.FullName -match '^lib/[^/]+/(AcMgd|AcCoreMgd|AcDbMgd|AdWindows|AcWindows|AcRibbon)\.dll$'){
                [IO.Compression.ZipFileExtensions]::ExtractToFile($entry,(Join-Path $dir $entry.Name),$true)
            }
        }
    } finally {$archive.Dispose();Remove-Item -LiteralPath $tmp}
    Set-Content "$dir/ready" $version
}
$versions='20.0.0','20.1.0','21.0.0','22.0.0','23.0.0','23.1.0','24.0.0','24.1.51000','24.2.0','24.3.0','25.0.0','25.1.0'
foreach($year in 2009..2026){
    Write-Verbose "References $year"
    if($year -lt 2015){ Get-ReferenceFiles $year "autocad-$year.net.base" (@("1.1.0","1.0.0","1.0.0","1.0.0","1.1.0","1.0.0")[$year-2009]) }
    else {foreach($id in 'autocad.net','autocad.net.core','autocad.net.model'){Get-ReferenceFiles $year $id $versions[$year-2015]}}
}
