param()
$ErrorActionPreference = 'Stop'
Set-Location (Join-Path $PSScriptRoot '..')
Add-Type -AssemblyName System.Drawing
$layout = Get-Content GUI/Layout.json -Raw | ConvertFrom-Json
$factory = Get-Content Presets/FactoryPresets.json -Raw | ConvertFrom-Json
$images = @{}
Get-ChildItem Assets -Filter '*.png' | ForEach-Object {
    $images[$_.BaseName] = [Drawing.Image]::FromFile($_.FullName)
}
function Color($value) { [Drawing.ColorTranslator]::FromHtml($value) }
function Rect($x,$y,$w,$h) { [Drawing.RectangleF]::new($x,$y,$w,$h) }
function Draw-Text($str,$x,$y,$w,$h,$size,$color) {
    $font = [Drawing.Font]::new('Segoe UI',$size,[Drawing.GraphicsUnit]::Pixel)
    $brush = [Drawing.SolidBrush]::new((Color $color))
    $format = [Drawing.StringFormat]::new()
    $format.Alignment = 'Center'
    $format.LineAlignment = 'Center'
    $graphics.DrawString($str,$font,$brush,(Rect $x $y $w $h),$format)
    $font.Dispose()
    $brush.Dispose()
    $format.Dispose()
}
$spec = @{}
$engine = Get-Content DSP/DreamEngine.h -Raw
foreach ($m in [regex]::Matches($engine,'\{"([a-z]+)","([^"]+)",([-.\d]+)f?,([-.\d]+)f?,([-.\d]+)f?,([-.\d]+)f?,"([^"]*)"\}')) {
    $spec[$m.Groups[1].Value] = @{min=[double]$m.Groups[3].Value; max=[double]$m.Groups[4].Value; unit=$m.Groups[7].Value}
}
function Stroke($color,$width) {
    $pen = [Drawing.Pen]::new((Color $color),$width)
    $pen.StartCap = 'Round'
    $pen.EndCap = 'Round'
    $pen
}
function Paint-Dial($x,$y,$d,$normal,$image) {
    $r=$d*.46
    $arc=Rect ($x-$r) ($y-$r) ($r*2) ($r*2)
    $pen=Stroke '#344969' ($d*.035)
    $graphics.DrawArc($pen,$arc.X,$arc.Y,$arc.Width,$arc.Height,135,270)
    $pen.Dispose()
    if($normal -gt 0){
        $pen=Stroke '#a6d8ff' ($d*.028)
        $graphics.DrawArc($pen,$arc.X,$arc.Y,$arc.Width,$arc.Height,135,[single](270*$normal))
        $pen.Dispose()
    }
    if ($image) {
        $diam=$d*$(if($d -gt 200){.92}else{.86})
        $graphics.DrawImage($image,(Rect ($x-$diam/2) ($y-$diam/2) $diam $diam))
        $rad=(135+270*$normal)*[math]::PI/180
        $cos=[math]::Cos($rad);$sin=[math]::Sin($rad)
        $pen=Stroke '#dcecff' ([math]::Max(1.7,$d*.018))
        $graphics.DrawLine($pen,[single]($x+$cos*$diam*.31),[single]($y+$sin*$diam*.31),[single]($x+$cos*$diam*.43),[single]($y+$sin*$diam*.43))
        $pen.Dispose()
    }
}
$cases=@(
    @{name='assembled-default';w=1056;h=792;state='default'},
    @{name='assembled-minimum';w=704;h=528;state='default'},
    @{name='assembled-maximum';w=1408;h=1056;state='default'},
    @{name='controls-minimum';w=1056;h=792;state='min'},
    @{name='controls-maximum';w=1056;h=792;state='max'},
    @{name='idle';w=1056;h=792;state='idle'},
    @{name='bypassed';w=1056;h=792;state='bypass'},
    @{name='assembled@3x';w=3168;h=2376;state='default'},
    @{name='assembled@5x';w=5280;h=3960;state='default'}
)
foreach($case in $cases){
    $bmp=[Drawing.Bitmap]::new($case.w,$case.h)
    $graphics=[Drawing.Graphics]::FromImage($bmp)
    $graphics.SmoothingMode='AntiAlias'
    $graphics.InterpolationMode='HighQualityBicubic'
    $graphics.TextRenderingHint='AntiAliasGridFit'
    $graphics.ScaleTransform($case.w/1408.0,$case.h/1056.0)
    $graphics.DrawImage($images.room,(Rect 0 0 1408 1056))
    foreach($part in $layout.assets) {
        $graphics.DrawImage($images[$part.name],(Rect $part.x $part.y $part.w $part.h))
    }
    $ink='#dcecff'
    foreach($control in (@($layout.controls) + ,(@('depth','DEPTH',916,340,50,35,'35 %')))){
        $id,$label,$x,$y,$d,$sample,$example=$control
        $range=$spec[$id]
        $value = switch($case.state){
            'min' {$range.min}
            'max' {$range.max}
            default {$factory[0].parameters.$id}
        }
        $norm=($value-$range.min)/($range.max-$range.min)
        $asset=if($id -eq 'depth'){$null}elseif($id -eq 'dream'){$images.knob_main}elseif($d -gt 100){$images.knob_small}else{$images.knob_trim}
        Paint-Dial $x $y $d $norm $asset
        $valueText=switch($range.unit){
            's' {$value.ToString('0.00')+' s'}
            'Hz' {if($value -ge 1000){($value/1000).ToString('0.0')+' kHz'}else{"$value Hz"}}
            'dB' {if($id -eq 'tone' -and $value -eq 0){'+0.0 dB'}else{$value.ToString('+0.0;-0.0;0.0')+' dB'}}
            default {"$value "+$range.unit}
        }
        if($id -eq 'depth'){
            Draw-Text DEPTH 951 307 70 23 15 $ink
            Draw-Text $valueText 945 340 81 28 19 $ink
        }else{
            $big=$id -eq 'dream';$ytext=$y+$d*.5+$(if($big){41}else{21})
            Draw-Text $valueText ($x-92) $ytext 184 27 $(if($big){21}else{16}) $ink
        }
    }
    Draw-Text ([string][char]0x2039) 444 31 48 49 29 $ink
    Draw-Text $factory[0].name 494 31 374 49 21 $ink
    Draw-Text ([string][char]0x203a) 870 31 48 49 29 $ink
    if ($case.state -eq 'default'){
        $pen=Stroke '#78bbff' 2
        $points=for($i=0;$i -lt 100;$i++){
            $u=$i/99.0
            [Drawing.PointF]::new((385+455*$u),(344+24*[math]::Sin(21*$u)*[math]::Sin([math]::PI*$u)))
        }
        $graphics.DrawLines($pen,[Drawing.PointF[]]$points)
        for($i=0;$i -lt 50;$i++){
            $x=537+7*$i
            $height=2+37*[math]::Exp(-[math]::Pow(($i-21)/10.0,2))+9*[math]::Exp(-[math]::Pow(($i-42)/5.0,2))
            $graphics.DrawLine($pen,[single]$x,[single](902-$height),[single]$x,[single]902)
        }
        $pen.Dispose()
    }
    if($case.state -eq 'bypass'){
        $graphics.FillRectangle([Drawing.Brushes]::MidnightBlue,(Rect 1320 29 53 53))
        Draw-Text OFF 1320 29 53 53 14 $ink
    }
    $pen=Stroke '#7da4d4' 1.3
    $graphics.DrawRectangle($pen,10,12,1388,1032)
    $pen.Dispose()
    $path=Join-Path (Join-Path $PWD 'QA') ($case.name+'.png')
    $bmp.Save($path,[Drawing.Imaging.ImageFormat]::Png)
    $graphics.Dispose()
    $bmp.Dispose()
}
foreach($image in $images.Values){$image.Dispose()}
$reference=[Drawing.Image]::FromFile((Resolve-Path Artwork/Approved-Reference.png).Path)
$assembly=[Drawing.Image]::FromFile((Resolve-Path QA/assembled-default.png).Path)
$bmp=[Drawing.Bitmap]::new(1408,564)
$graphics=[Drawing.Graphics]::FromImage($bmp)
$graphics.Clear((Color '#081323'))
$graphics.InterpolationMode='HighQualityBicubic'
Draw-Text 'Approved reference' 0 4 704 26 15 '#dcecff'
Draw-Text 'Independent production assembly' 704 4 704 26 15 '#dcecff'
$graphics.DrawImage($reference,(Rect 0 36 704 528))
$graphics.DrawImage($assembly,(Rect 704 36 704 528))
$bmp.Save((Join-Path $PWD 'QA/reference-comparison.png'),[Drawing.Imaging.ImageFormat]::Png)
$graphics.Dispose()
$bmp.Dispose()
$reference.Dispose()
$assembly.Dispose()


