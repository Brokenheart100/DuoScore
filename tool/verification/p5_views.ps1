param([Parameter(Mandatory)][string]$Base)
$ErrorActionPreference='Stop'
foreach ($name in 'A1-1','A1-2','A2-1','A2-2','B-1','B-2','B-3','C-1','C-2') {
    $p="$base/$name"
    foreach ($layer in 'reference','engine','p4') {
        ffmpeg -loglevel error -y -i "$p/input.png" -i "$p/$layer.png" -filter_complex "[0:v][1:v]overlay=format=rgb,scale=900:1200:flags=lanczos" -frames:v 1 "$p/$layer-view.png"
        if($LASTEXITCODE -ne 0){throw "ffmpeg $name"}
    }
    ffmpeg -loglevel error -y -i "$p/input.png" -vf "lut=y='if(lt(val,240),0,255)',scale=900:1200:flags=lanczos" -frames:v 1 "$p/mask.png"
    if($LASTEXITCODE -ne 0){throw "ffmpeg mask $name"}
}
