# Pack the supplied glossy icons into a four-row RGBA atlas for offline Studio builds.
Add-Type -AssemblyName System.Drawing
$icons = 'Cash','Target','Trophy','ShopBasket','Book','PetPaw','Settings','Calendar','Music','Sound','Shoe','Rocket','Backpack','Gift','Dice','Energy'
$atlas = [Drawing.Bitmap]::new(384,384)
$graphics = [Drawing.Graphics]::FromImage($atlas)
$graphics.InterpolationMode = 'HighQualityBicubic'
for ($i=0; $i -lt $icons.Count; $i++) {
    $icon = [Drawing.Image]::FromFile("$PSScriptRoot\assets\Hud\$($icons[$i])_Glossy.png")
    $scale = 92 / [Math]::Max($icon.Width,$icon.Height)
    $w = [int]($icon.Width*$scale)
    $h = [int]($icon.Height*$scale)
    $graphics.DrawImage($icon,[int](96*($i%4)+(96-$w)/2),[int](96*[Math]::Floor($i/4)+(96-$h)/2),$w,$h)
    $icon.Dispose()
}
$graphics.Dispose()
$atlas.Save("$PSScriptRoot\assets\Hud\Atlas.png",[Drawing.Imaging.ImageFormat]::Png)
$bytes = [IO.MemoryStream]::new()
for ($y=0; $y -lt 384; $y++) {
    for ($x=0; $x -lt 384; $x++) {
        $c = $atlas.GetPixel($x,$y)
        $bytes.WriteByte($c.R)
        $bytes.WriteByte($c.G)
        $bytes.WriteByte($c.B)
        $bytes.WriteByte($c.A)
    }
}
[Convert]::ToBase64String($bytes.ToArray()) | node -e "const fs=require('fs');fs.writeFileSync('assets/Hud/Atlas.zst',require('node:zlib').zstdCompressSync(Buffer.from(fs.readFileSync(0,'utf8'),'base64')))"
$atlas.Dispose()

