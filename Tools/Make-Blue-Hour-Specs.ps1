$ErrorActionPreference = 'Stop'
Set-Location (Join-Path $PSScriptRoot '..')
Add-Type -AssemblyName System.Drawing
$layout=Get-Content GUI/Layout.json -Raw | ConvertFrom-Json
function Json($name,$data){ConvertTo-Json -InputObject $data -Depth 20 | Set-Content "Specifications/$name.json" -Encoding utf8}
$components=@()
foreach($part in $layout.assets){
    $components+=@{id=$part.name;role='art';z=1;bounds=@($part.x,$part.y,$part.w,$part.h);asset="Assets/$($part.name).png";interactive=$false}
}
$components+=@{id='room';role='background';z=0;bounds=@(0,0,1408,1056);asset='Assets/room.png';interactive=$false}
$components+=@{id='motion';role='telemetry';z=2;bounds=@(385,309,459,70);interactive=$false}
$components+=@{id='spectrum';role='telemetry';z=2;bounds=@(537,858,345,70);interactive=$false}
foreach($entry in (@($layout.controls)+,( @('depth','DEPTH',916,340,50,35,'35 %') ))){
    $id,$label,$x,$y,$diameter,$sample,$example=$entry
    $cap=if($id -eq 'depth'){$null}elseif($id -eq 'dream'){'Assets/knob_main.png'}elseif($diameter -gt 100){'Assets/knob_small.png'}else{'Assets/knob_trim.png'}
    $hit=@(($x-$diameter/2),($y-$diameter/2),$diameter,$diameter)
    $text=if($id -eq 'depth'){@(945,340,81,28)}else{@(($x-92),($y+$diameter/2+$(if($id -eq 'dream'){41}else{21})),184,27)}
    $labelBounds=if($id -eq 'depth'){@(951,307,70,23)}else{$item=$layout.assets | Where-Object name -eq "label_$id";@($item.x,$item.y,$item.w,$item.h)}
    $components+=@{id=$id;role='parameter';parameter=$id;z=3;bounds=$hit;hit=$hit;pivot=@($x,$y);labelBounds=$labelBounds;valueBounds=$text;angleDegrees=@(225,495);angleConvention='from noon clockwise';asset=$cap;interactive=$true;label=$label;tooltip=$label}
}
foreach($action in @(
    @('previous','Previous factory preset',444,31,48,49),@('next','Next factory preset',870,31,48,49),
    @('preset','Open preset browser',494,31,374,49),@('save','Save user preset',950,29,52,53),
    @('copy','Copy current parameter state as XML',1015,29,52,53),@('undo','Undo parameter edit',1134,29,52,53),
    @('redo','Redo parameter edit',1200,29,52,53),@('bypass','Bypass effect',1320,29,53,53)
)){
    $id,$label,$x,$y,$w,$h=$action
    $components+=@{id=$id;role='workflow';z=3;bounds=@($x,$y,$w,$h);hit=@($x,$y,$w,$h);label=$label;tooltip=$label;interactive=$true}
}
Json 'layout' @{canvas=@(1408,1056);editorDefault=@(1056,792);minimum=@(704,528);maximum=@(1408,1056);aspectRatio='4:3';scaling='fixed aspect with linear coordinates';components=$components}
$manifest=foreach($f in Get-ChildItem Assets,Artwork/Masters -Filter '*.png' -File){
    $im=[Drawing.Bitmap]::new($f.FullName)
    $assetPath=$f.FullName.Substring($PWD.Path.Length+1).Replace('\','/')
    $role=switch -Regex ($f.BaseName){
        'room$' {'Clean room background';break}
        'cap$|knob_' {'Fixed rotary face and machining';break}
        'glass|header|frame' {'UI glass';break}
        'icon' {'Toolbar icon';break}
        default {'Fixed label, lettering, or decoration'}
    }
    $origin=if($f.BaseName -match 'blue-hour|^room$|knob_(main|small|trim)'){'Separate artwork; see Artwork documentation'}else{'Independent procedural artwork from the existing DREAM ROOM source'}
    [ordered]@{path=$assetPath;format='PNG';role=$role;pixelSize=@($im.Width,$im.Height);rgba=[Drawing.Image]::IsAlphaPixelFormat($im.PixelFormat);sizeBytes=$f.Length;sha256=(Get-FileHash $f.FullName).Hash.ToLowerInvariant();provenance=$origin}
    $im.Dispose()
}
Json 'asset-manifest' @($manifest)
Copy-Item Specifications/asset-manifest.json Artwork/Asset-Manifest.json -Force
$processor=Get-Content DSP/DreamEngine.h -Raw
$parameters=foreach($m in [regex]::Matches($processor,'\{"([a-z]+)","([^"]+)",([-.\d]+)f?,([-.\d]+)f?,([-.\d]+)f?,([-.\d]+)f?,"([^"]*)"\}')){
    $id=$m.Groups[1].Value
    [ordered]@{id=$id;label=$m.Groups[2].Value;min=[double]$m.Groups[3].Value;max=[double]$m.Groups[4].Value;step=[double]$m.Groups[5].Value;default=[double]$m.Groups[6].Value;unit=$m.Groups[7].Value;type=$(if($id -eq 'bypass'){'boolean workflow'}else{'continuous'});normalization='linear rescale from min through max, then quantize to step'}
}
Json 'parameter-map' @{version=1;parameters=@($parameters);automation='JUCE APVTS attachments; double click resets each rotary; DSP smooths parameter changes'}
Json 'design-tokens' @{background='#080e1a';text='#dcecff';arcInactive='#344969';arcActive=@('#f0f3ff','#72baff');glass=@('#1b3359','#091a36','#051530','#1e4275');rasterType='existing DejaVu Serif and Lato labels rendered to asset; runtime values native sans';geometry='native pointer and arc over fixed-lit cap'}
Json 'visual-telemetry' @{rateHz=30;motion=@{source='DSP modulation oscillator scaled by Depth';range=@(-1,1);history=100;transport='atomic float';view='upper panel'};spectrum=@{source='post-processor mono sum';transport='512 atomic samples and write position';window='Hann';transform='512-point FFT in GUI';view='lower panel';idle='falls to short baseline when the input is silent'};offlinePreview='Illustrated activity in visual comparison only; idle and bypass previews have no generated activity.'}
Json 'processing-state' @{stateType='DREAM_ROOM_STATE';parameterVersion=1;fields=@('parameters','program');factoryPresets=50;userExtension='.dreamroom';routing=@('mono','stereo');latencySamples=0;tailEstimateSeconds=30;sidechain=$false;bypass='host-visible and ramps to dry inside the engine'}
