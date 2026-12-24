param([string]$out,[string]$names)
Add-Type -AssemblyName System.Drawing
$dir=Join-Path $PSScriptRoot '..\shots\prototypes'; $n=$names -split ','
$rows=[math]::Ceiling($n.Count/2); $b=New-Object Drawing.Bitmap 1600,($rows*450); $g=[Drawing.Graphics]::FromImage($b)
$g.InterpolationMode='HighQualityBicubic'
for($i=0;$i -lt $n.Count;$i++){if(!(Test-Path "$dir\$($n[$i]).png")){continue};$im=[Drawing.Image]::FromFile("$dir\$($n[$i]).png");$g.DrawImage($im,($i%2)*800,[math]::Floor($i/2)*450,800,450);$im.Dispose()}
$b.Save("$dir\$out.png");$g.Dispose();$b.Dispose()
