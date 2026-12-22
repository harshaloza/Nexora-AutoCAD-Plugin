# Test the built installer in temporary folders. Does not modify any AutoCAD profile.
$ErrorActionPreference='Stop'
$exe=[Reflection.Assembly]::Load([IO.File]::ReadAllBytes((Join-Path $PSScriptRoot 'Nexora Setup v2.0.1.exe')))
$setup=$exe.GetType('Setup')
$release=$exe.GetType('Release')
$flags=[Reflection.BindingFlags]'Static,NonPublic'
$instance=[Reflection.BindingFlags]'Instance,NonPublic'
$change=$setup.GetMethod('Change',$flags)
$noop=[Action[string]]{param($p)}
$detected=$release.GetMethod('Detect',$flags).Invoke($null,$null)
foreach($r in $detected){Write-Host "Detected $r"}
$temp=Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString())
New-Item -ItemType Directory $temp | Out-Null
try {
    foreach($year in 2004..2026) {
        $target=$release.GetConstructors($instance)[0].Invoke(@([int]$year))
        $folder=$temp+"/Nexora $year"
        $hook=$temp+"/custom.mnl"
        $change.Invoke($null,@($folder,$hook,$false,$noop,$target))
        $rows=Get-Content "$folder/Buttons.tsv"
        if($rows.Count -ne 15){throw 'Expected 15 tools'}
        foreach($row in $rows) {
            $k,$title,$command,$file,$help=$row.Split("`t")
            if(!(Test-Path "$folder/Docs/Buttons/$k.png") -or !(Test-Path "$folder/Icons/$k.bmp")){throw "Missing $k"}
            if($file -ne '-' -and !(Select-String -Path "$folder/Commands/$file.lsp" -SimpleMatch "(defun c:$command ")){throw "Missing $file"}
        }
        $modules=@(Get-ChildItem $folder -Filter '*.dll')
        if($year -ge 2009){
            if($modules.Count -ne 1 -or $modules[0].Name -ne "NexoraRibbon$year.dll"){throw "Wrong DLL for $year"}
        }elseif($modules.Count){throw "Unexpected ribbon in $year"}
        if($year -ge 2013){
            $bundle=([xml](Get-Content "$folder/PackageContents.xml" -Raw)).ApplicationPackage
            $req=$bundle.Components.RuntimeRequirements
            if($req.SeriesMin -ne $req.SeriesMax -or $req.SeriesMin -ne ('R'+$release.GetProperty('Version',$instance).GetValue($target))){throw "Incorrect release $year"}
            foreach($entry in $bundle.Components.ComponentEntry){
                if(!(Test-Path "$folder/$($entry.ModuleName)")){throw "Missing component $year"}
            }
        }elseif(!(Test-Path $hook)){throw 'Missing startup'}
        Remove-Item -LiteralPath "$folder/Commands/NXLEAD.lsp"
        $change.Invoke($null,@($folder,$hook,$false,$noop,$target))
        if(!(Test-Path "$folder/Commands/NXLEAD.lsp")){throw "Repair failed $year"}
        $change.Invoke($null,@($folder,$hook,$true,$noop,$target))
        if((Test-Path $folder) -or (Test-Path $hook)){throw "Removal failed $year"}
    }
    Write-Host 'All 23 package layouts passed install, repair and removal checks.'
}finally{Remove-Item -LiteralPath $temp -Recurse -Force}
