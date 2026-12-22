# Membangun ulang ikon launcher Android & ikon web dari aset logo baru.
# Logo sumber: assets/icons/app_logo.png (lengkap) dan
# assets/icons/app_logo_mark.png (simbol rumah + sapu, latar putih).
# Jalankan dari folder root project: powershell -File tools\make_logo.ps1
Add-Type -AssemblyName System.Drawing

$root = Split-Path -Parent $PSScriptRoot
$markPath = Join-Path $root "assets\icons\app_logo_mark.png"
$fullPath = Join-Path $root "assets\icons\app_logo.png"

function Resize-Png {
    param([string]$source, [string]$target, [int]$size, [double]$scale = 1.0)
    $img = [System.Drawing.Image]::FromFile($source)
    $bmp = New-Object System.Drawing.Bitmap $size, $size
    $gfx = [System.Drawing.Graphics]::FromImage($bmp)
    $gfx.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $gfx.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
    $gfx.Clear([System.Drawing.Color]::White)
    $inner = [int]($size * $scale)
    $off = [int](($size - $inner) / 2)
    $gfx.DrawImage($img, $off, $off, $inner, $inner)
    $gfx.Dispose()
    $dir = Split-Path -Parent $target
    if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir | Out-Null }
    $bmp.Save($target, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
    $img.Dispose()
}

$res = Join-Path $root "android\app\src\main\res"
$legacy = @{ "mdpi" = 48; "hdpi" = 72; "xhdpi" = 96; "xxhdpi" = 144; "xxxhdpi" = 192 }
foreach ($k in $legacy.Keys) {
    Resize-Png $markPath (Join-Path $res "mipmap-$k\ic_launcher.png") $legacy[$k]
}
$foreground = @{ "mdpi" = 108; "hdpi" = 162; "xhdpi" = 216; "xxhdpi" = 324; "xxxhdpi" = 432 }
foreach ($k in $foreground.Keys) {
    Resize-Png $markPath (Join-Path $res "drawable-$k\ic_launcher_foreground.png") $foreground[$k]
}

$web = Join-Path $root "web"
Resize-Png $fullPath (Join-Path $web "favicon.png") 64
Resize-Png $markPath (Join-Path $web "icons\Icon-192.png") 192
Resize-Png $markPath (Join-Path $web "icons\Icon-512.png") 512
Resize-Png $markPath (Join-Path $web "icons\Icon-maskable-192.png") 192 0.74
Resize-Png $markPath (Join-Path $web "icons\Icon-maskable-512.png") 512 0.74

Write-Host "Ikon selesai diperbarui dari $markPath"
