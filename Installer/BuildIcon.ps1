Add-Type -AssemblyName System.Drawing
$ErrorActionPreference='Stop'
$sizes=16,20,24,32,40,48,64,96,128,256
$ico=[IO.BinaryWriter]::new([IO.File]::Create((Join-Path $PSScriptRoot 'Nexora.ico')))
try {
    $ico.Write([uint16]0)
    $ico.Write([uint16]1)
    $ico.Write([uint16]$sizes.Count)
    $offset=6+16*$sizes.Count
    $frames=@()
    foreach($size in $sizes){
        $bitmap=[Drawing.Bitmap]::new($size,$size)
        $g=[Drawing.Graphics]::FromImage($bitmap)
        $g.SmoothingMode='AntiAlias'
        $g.ScaleTransform(($size/256),($size/256))
        $path=[Drawing.Drawing2D.GraphicsPath]::new()
        $path.AddArc(5,5,100,100,180,90)
        $path.AddArc(151,5,100,100,270,90)
        $path.AddArc(151,151,100,100,0,90)
        $path.AddArc(5,151,100,100,90,90)
        $path.CloseFigure()
        $bg=[Drawing.Drawing2D.LinearGradientBrush]::new([Drawing.Rectangle]::new(0,0,256,256),[Drawing.Color]::FromArgb(16,77,94),[Drawing.Color]::FromArgb(5,21,43),55.0)
        $g.FillPath($bg,$path)
        $mint=[Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(43,237,207))
        $g.FillPolygon([Drawing.Brushes]::White,[Drawing.Point[]]@('53,206','53,50','93,50','165,144','165,206','91,111','91,206'))
        $g.FillPolygon($mint,[Drawing.Point[]]@('165,88','203,50','203,206','165,206'))
        $g.FillEllipse($mint,151,36,36,36)
        $g.Dispose(); $path.Dispose(); $bg.Dispose(); $mint.Dispose()
        $ms=[IO.MemoryStream]::new()
        $bitmap.Save($ms,[Drawing.Imaging.ImageFormat]::Png)
        if($size -eq 64){[IO.File]::WriteAllBytes((Join-Path $PSScriptRoot 'Logo.png'),$ms.ToArray())}
        $frames+=,$ms.ToArray()
        $ico.Write([byte]($size%256)); $ico.Write([byte]($size%256))
        $ico.Write([uint16]0); $ico.Write([uint16]1); $ico.Write([uint16]32)
        $ico.Write([int]$ms.Length); $ico.Write([int]$offset)
        $offset+=$ms.Length
        $ms.Dispose(); $bitmap.Dispose()
    }
    foreach($frame in $frames){$ico.Write($frame)}
} finally { $ico.Dispose() }
