Add-Type -AssemblyName System.Drawing

$size = 1024
$bmp = New-Object System.Drawing.Bitmap $size, $size
$gfx = [System.Drawing.Graphics]::FromImage($bmp)
$gfx.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$gfx.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$gfx.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAlias

# --- Background: vertical green gradient circle ---
$bgBrush = New-Object System.Drawing.Drawing2D.LinearGradientBrush (
    (New-Object System.Drawing.Point 0, 0),
    (New-Object System.Drawing.Point $size, $size),
    [System.Drawing.Color]::FromArgb(255, 56, 142, 60),
    [System.Drawing.Color]::FromArgb(255, 13, 76, 26)
)
$gfx.FillEllipse($bgBrush, 16, 16, 992, 992)

# soft top-left highlight (radial, no hard diagonal seam)
$hlPath = New-Object System.Drawing.Drawing2D.GraphicsPath
$hlPath.AddEllipse((New-Object System.Drawing.Rectangle 16, 16, 992, 992))
$hlBrush = New-Object System.Drawing.Drawing2D.PathGradientBrush @($hlPath)
$hlBrush.CenterPoint = New-Object System.Drawing.PointF 330, 300
$hlBrush.CenterColor = [System.Drawing.Color]::FromArgb(85, 255, 255, 255)
$hlBrush.SurroundColors = @([System.Drawing.Color]::FromArgb(0, 255, 255, 255))
$gfx.FillEllipse($hlBrush, 16, 16, 992, 992)

# inner ring
$ringPen = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(48, 255, 255, 255)), 5
$gfx.DrawEllipse($ringPen, 88, 88, 848, 848)

function New-SparklePath {
    param([float]$cx, [float]$cy, [float]$r)
    $path = New-Object System.Drawing.Drawing2D.GraphicsPath
    $path.StartFigure()
    $path.AddBezier((New-Object System.Drawing.PointF $cx, ($cy - $r)),
                    (New-Object System.Drawing.PointF $cx, $cy),
                    (New-Object System.Drawing.PointF $cx, $cy),
                    (New-Object System.Drawing.PointF ($cx + $r), $cy))
    $path.AddBezier((New-Object System.Drawing.PointF ($cx + $r), $cy),
                    (New-Object System.Drawing.PointF $cx, $cy),
                    (New-Object System.Drawing.PointF $cx, $cy),
                    (New-Object System.Drawing.PointF $cx, ($cy + $r)))
    $path.AddBezier((New-Object System.Drawing.PointF $cx, ($cy + $r)),
                    (New-Object System.Drawing.PointF $cx, $cy),
                    (New-Object System.Drawing.PointF $cx, $cy),
                    (New-Object System.Drawing.PointF ($cx - $r), $cy))
    $path.AddBezier((New-Object System.Drawing.PointF ($cx - $r), $cy),
                    (New-Object System.Drawing.PointF $cx, $cy),
                    (New-Object System.Drawing.PointF $cx, $cy),
                    (New-Object System.Drawing.PointF $cx, ($cy - $r)))
    $path.CloseFigure()
    return $path
}

$white = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255, 255, 255, 255))
$whiteSoft = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(210, 255, 255, 255))
$mint = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255, 200, 240, 199))

# Big central sparkle
$gfx.FillPath($white, (New-SparklePath 500 470 250))

# Small sparkles
$gfx.FillPath($whiteSoft, (New-SparklePath 760 265 120))
$gfx.FillPath($whiteSoft, (New-SparklePath 275 300 88))

# Water drop — bottom-right, clean teardrop, clearly separated from the big sparkle
$drop = New-Object System.Drawing.Drawing2D.GraphicsPath
$drop.StartFigure()
# Top center
$drop.AddLine((New-Object System.Drawing.PointF 680, 620), (New-Object System.Drawing.PointF 680, 620))
# Right curve down
$drop.AddBezier((New-Object System.Drawing.PointF 680, 620),
                (New-Object System.Drawing.PointF 730, 620),
                (New-Object System.Drawing.PointF 770, 660),
                (New-Object System.Drawing.PointF 770, 710))
# Bottom point
$drop.AddBezier((New-Object System.Drawing.PointF 770, 710),
                (New-Object System.Drawing.PointF 770, 780),
                (New-Object System.Drawing.PointF 680, 860),
                (New-Object System.Drawing.PointF 680, 860))
# Left curve up
$drop.AddBezier((New-Object System.Drawing.PointF 680, 860),
                (New-Object System.Drawing.PointF 590, 780),
                (New-Object System.Drawing.PointF 590, 710),
                (New-Object System.Drawing.PointF 590, 710))
# Back to top
$drop.AddBezier((New-Object System.Drawing.PointF 590, 710),
                (New-Object System.Drawing.PointF 590, 660),
                (New-Object System.Drawing.PointF 630, 620),
                (New-Object System.Drawing.PointF 680, 620))
$drop.CloseFigure()
$gfx.FillPath($mint, $drop)

# drop highlight (inner white crescent)
$dropIn = New-Object System.Drawing.Drawing2D.GraphicsPath
$dropIn.AddBezier((New-Object System.Drawing.PointF 660, 645),
                  (New-Object System.Drawing.PointF 690, 645),
                  (New-Object System.Drawing.PointF 720, 680),
                  (New-Object System.Drawing.PointF 720, 730))
$dropIn.AddBezier((New-Object System.Drawing.PointF 720, 730),
                  (New-Object System.Drawing.PointF 720, 790),
                  (New-Object System.Drawing.PointF 680, 840),
                  (New-Object System.Drawing.PointF 680, 840))
$dropIn.AddBezier((New-Object System.Drawing.PointF 680, 840),
                  (New-Object System.Drawing.PointF 630, 790),
                  (New-Object System.Drawing.PointF 620, 730),
                  (New-Object System.Drawing.PointF 635, 685))
$dropIn.AddBezier((New-Object System.Drawing.PointF 635, 685),
                  (New-Object System.Drawing.PointF 630, 645),
                  (New-Object System.Drawing.PointF 650, 640),
                  (New-Object System.Drawing.PointF 660, 645))
$dropIn.CloseFigure()
$dropInBrush = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(190, 255, 255, 255))
$gfx.FillPath($dropInBrush, $dropIn)

$out = "D:\DeepSeek_Harness\TechnoApp\bersihin\assets\icons\app_logo.png"
$bmp.Save($out, [System.Drawing.Imaging.ImageFormat]::Png)
$bmp.Dispose()
$gfx.Dispose()
Write-Host "Saved $out"
