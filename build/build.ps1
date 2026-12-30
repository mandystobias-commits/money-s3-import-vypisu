# Sestavi offline verzi z index.html:
#   stahnout/Prevodnik-vypisu.html - vse v jednom souboru vcetne PDF.js
#   stahnout/Prevodnik-vypisu.exe  - totez jako program pro Windows
# Staci Windows, pouziva se prekladac z .NET Frameworku. Spusteni: powershell -ExecutionPolicy Bypass -File build\build.ps1
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$out = Join-Path $root 'stahnout'
$tmp = Join-Path ([IO.Path]::GetTempPath()) ('prevodnik-' + [Guid]::NewGuid().ToString('N'))
$null = New-Item -ItemType Directory -Force $out, $tmp
Add-Type -AssemblyName System.Drawing

function New-IconPng([int]$s) {
  $bmp = New-Object Drawing.Bitmap $s, $s
  $g = [Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = 'AntiAlias'
  $g.ScaleTransform($s / 64, $s / 64)
  $green = New-Object Drawing.SolidBrush ([Drawing.Color]::FromArgb(31, 92, 74))
  $bg = New-Object Drawing.Drawing2D.GraphicsPath
  $bg.AddArc(0, 0, 24, 24, 180, 90); $bg.AddArc(40, 0, 24, 24, 270, 90)
  $bg.AddArc(40, 40, 24, 24, 0, 90); $bg.AddArc(0, 40, 24, 24, 90, 90); $bg.CloseFigure()
  $g.FillPath($green, $bg)
  # list papiru s radky a sipkou dolu
  $g.FillRectangle([Drawing.Brushes]::White, 16, 10, 32, 44)
  $g.FillRectangle($green, 22, 17, 20, 4)
  $g.FillRectangle($green, 29, 26, 6, 12)
  $pts = [Drawing.PointF[]]@((New-Object Drawing.PointF 21, 36), (New-Object Drawing.PointF 43, 36), (New-Object Drawing.PointF 32, 48))
  $g.FillPolygon($green, $pts)
  $g.Dispose()
  $ms = New-Object IO.MemoryStream
  $bmp.Save($ms, [Drawing.Imaging.ImageFormat]::Png); $bmp.Dispose()
  return , $ms.ToArray()
}

# ---------- jeden HTML soubor ----------
$html = [IO.File]::ReadAllText("$root\index.html")
$pdf = [IO.File]::ReadAllText("$PSScriptRoot\vendor\pdf.min.js")
$worker = [IO.File]::ReadAllText("$PSScriptRoot\vendor\pdf.worker.min.js")
$cdn = '<script src="https://cdnjs.cloudflare.com/ajax/libs/pdf.js/3.11.174/pdf.min.js"></script>'
if (-not $html.Contains($cdn)) { throw 'V index.html chybi ocekavany odkaz na PDF.js.' }
if (($pdf + $worker) -match '</script') { throw 'PDF.js nejde vlozit do stranky.' }
$html = [Text.RegularExpressions.Regex]::Replace($html, '(?s)[ \t]*<!-- web -->.*?<!-- /web -->\r?\n', '')
$html = $html.Replace($cdn, "<script>$pdf</script>`n<script type=`"text/plain`" id=`"pdf-worker`">$worker</script>")
$html = $html.Replace('</title>', "</title>`n<link rel=`"icon`" href=`"data:image/png;base64,$([Convert]::ToBase64String((New-IconPng 64)))`">")
$html = $html.Replace('<html lang="cs">', '<html lang="cs" translate="no">')   # Edge by jinak nabizel preklad
$utf8 = New-Object Text.UTF8Encoding $false
[IO.File]::WriteAllText("$out\Prevodnik-vypisu.html", $html, $utf8)

# ---------- ikona ----------
$sizes = 16, 32, 48, 256
$pngs = @{}; foreach ($s in $sizes) { $pngs[$s] = New-IconPng $s }
$w = New-Object IO.BinaryWriter ([IO.File]::Create("$tmp\app.ico"))
$w.Write([uint16]0); $w.Write([uint16]1); $w.Write([uint16]$sizes.Count)
$offset = 6 + 16 * $sizes.Count
foreach ($s in $sizes) {
  $w.Write([byte]($s % 256)); $w.Write([byte]($s % 256)); $w.Write([uint16]0)
  $w.Write([uint16]1); $w.Write([uint16]32); $w.Write([uint32]$pngs[$s].Length); $w.Write([uint32]$offset)
  $offset += $pngs[$s].Length
}
foreach ($s in $sizes) { $w.Write([byte[]]$pngs[$s]) }
$w.Close()

# ---------- program ----------
$bytes = $utf8.GetBytes($html)
$gz = New-Object IO.Compression.GZipStream ([IO.File]::Create("$tmp\index.html.gz")), ([IO.Compression.CompressionLevel]::Optimal)
$gz.Write($bytes, 0, $bytes.Length); $gz.Close()
$csc = "$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
& $csc /nologo /codepage:65001 /target:winexe /optimize+ "/win32icon:$tmp\app.ico" "/resource:$tmp\index.html.gz,index.html.gz" `
  /r:System.Windows.Forms.dll "/out:$out\Prevodnik-vypisu.exe" "$PSScriptRoot\Program.cs"
if ($LASTEXITCODE) { throw 'Preklad programu selhal.' }
Remove-Item -Recurse -Force $tmp
Get-ChildItem $out | Select-Object Name, Length
