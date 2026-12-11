$ErrorActionPreference = 'Stop'
Set-Location (Join-Path $PSScriptRoot '..')
Add-Type -AssemblyName System.Drawing
$layout = Get-Content GUI/Layout.json -Raw | ConvertFrom-Json
$radii = @{header=28;preset_frame=26;modulation_glass=23;reverb_glass=46;mod_glass=46;tone_glass=34}
foreach ($part in $layout.assets | Where-Object {$radii.ContainsKey($_.name)}) {
    $scale = 2
    $width = [int]($part.w*$scale)
    $height = [int]($part.h*$scale)
    $img = [Drawing.Bitmap]::new($width,$height,[Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [Drawing.Graphics]::FromImage($img)
    $g.SmoothingMode = 'AntiAlias'
    $shape = [Drawing.Drawing2D.GraphicsPath]::new()
    $diam = 2*$radii[$part.name]*$scale
    $x=2; $y=2; $x2=$width-3; $y2=$height-3
    $shape.AddArc($x,$y,$diam,$diam,180,90)
    $shape.AddArc(($x2-$diam),$y,$diam,$diam,270,90)
    $shape.AddArc(($x2-$diam),($y2-$diam),$diam,$diam,0,90)
    $shape.AddArc($x,($y2-$diam),$diam,$diam,90,90)
    $shape.CloseFigure()
    $c=[Drawing.Color]
    $region=[Drawing.Rectangle]::new(0,0,$width,$height)
    $gradient=[Drawing.Drawing2D.LinearGradientBrush]::new($region,$c::Black,$c::Black,90.0)
    $blend=[Drawing.Drawing2D.ColorBlend]::new(4)
    $blend.Positions=[single[]]@(0,.18,.84,1)
    $isHeader=$part.name -in @('header','preset_frame')
    $a=if($isHeader){245}else{211}
    $blend.Colors=[Drawing.Color[]]@($c::FromArgb($a,27,51,89),$c::FromArgb($a,9,26,54),$c::FromArgb($a,5,21,48),$c::FromArgb($a,30,66,117))
    $gradient.InterpolationColors=$blend
    $g.FillPath($gradient,$shape)
    $rim=[Drawing.Drawing2D.LinearGradientBrush]::new($region,$c::FromArgb(218,161,205,252),$c::FromArgb(232,106,179,252),90.0)
    $edgeBlend=[Drawing.Drawing2D.ColorBlend]::new(4)
    $edgeBlend.Positions=[single[]]@(0,.17,.80,1)
    $edgeBlend.Colors=[Drawing.Color[]]@($c::FromArgb(215,175,216,255),$c::FromArgb(98,96,156,228),$c::FromArgb(55,83,139,220),$c::FromArgb(228,117,185,252))
    $rim.InterpolationColors=$edgeBlend
    $pen=[Drawing.Pen]::new($rim,2.4)
    $g.DrawPath($pen,$shape)
    $img.Save((Join-Path $PWD ('Assets/'+$part.name+'.png')),[Drawing.Imaging.ImageFormat]::Png)
    $pen.Dispose();$rim.Dispose();$gradient.Dispose();$shape.Dispose();$g.Dispose();$img.Dispose()
}
