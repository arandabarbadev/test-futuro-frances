Add-Type -AssemblyName System.Drawing

# Colores de la app (como index.html)
$azul = [System.Drawing.Color]::FromArgb(255, 31, 83, 214)     # --accent #1F53D6
$papel = [System.Drawing.Color]::FromArgb(255, 246, 244, 239)  # --bg #F6F4EF
$blanco = [System.Drawing.Color]::White

# Helper: rectangulo redondeado como GraphicsPath
function New-RoundRect([float]$x, [float]$y, [float]$w, [float]$h, [float]$r) {
    $p = New-Object System.Drawing.Drawing2D.GraphicsPath
    $p.AddArc($x, $y, $r, $r, 180, 90)
    $p.AddArc($x + $w - $r, $y, $r, $r, 270, 90)
    $p.AddArc($x + $w - $r, $y + $h - $r, $r, $r, 0, 90)
    $p.AddArc($x, $y + $h - $r, $r, $r, 90, 90)
    $p.CloseFigure()
    return $p
}

# Dibuja la «F» de Futur sobre un bitmap de $tam x $tam.
# $completo = $true -> fondo cuadrado sin transparencia (maskable / apple)
function New-Icono([int]$tam, [bool]$completo) {
    $escala = $tam / 512.0
    $bmp = New-Object System.Drawing.Bitmap($tam, $tam)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit

    if ($completo) {
        $g.Clear($azul)
    } else {
        $g.Clear($papel)
        # cuadro azul redondeado al estilo de las tarjetas del test
        $r = 116 * $escala
        $margen = 36 * $escala
        $fondoPath = New-RoundRect $margen $margen ($tam - 2*$margen) ($tam - 2*$margen) $r
        $bgBrush = New-Object System.Drawing.SolidBrush($azul)
        $g.FillPath($bgBrush, $fondoPath)
        $fondoPath.Dispose(); $bgBrush.Dispose()
    }

    # La F de Futur, blanca y centrada (con margen extra de zona segura)
    $fontSize = [int](0.56 * $tam)
    $font = New-Object System.Drawing.Font('Segoe UI', $fontSize, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
    $sf = New-Object System.Drawing.StringFormat
    $sf.Alignment = [System.Drawing.StringAlignment]::Center
    $sf.LineAlignment = [System.Drawing.StringAlignment]::Center
    $rect = New-Object System.Drawing.RectangleF(0, (0.01 * $tam), $tam, $tam)
    $brush = New-Object System.Drawing.SolidBrush($blanco)
    $g.DrawString('F', $font, $brush, $rect, $sf)
    $font.Dispose(); $brush.Dispose(); $sf.Dispose()

    $g.Dispose()
    return $bmp
}

$out = "C:\Users\Usuario\test-futuro-frances"
New-Icono 512 $false | ForEach-Object { $_.Save("$out\icono-512.png", [System.Drawing.Imaging.ImageFormat]::Png); $_.Dispose() }
New-Icono 512 $true  | ForEach-Object { $_.Save("$out\icono-512-maskable.png", [System.Drawing.Imaging.ImageFormat]::Png); $_.Dispose() }
New-Icono 192 $false | ForEach-Object { $_.Save("$out\icono-192.png", [System.Drawing.Imaging.ImageFormat]::Png); $_.Dispose() }
New-Icono 180 $true  | ForEach-Object { $_.Save("$out\icono-180.png", [System.Drawing.Imaging.ImageFormat]::Png); $_.Dispose() }

Get-ChildItem "$out\icono-*.png" | Select-Object Name, Length
