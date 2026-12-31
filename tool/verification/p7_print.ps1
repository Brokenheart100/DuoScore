param([Parameter(Mandatory)][string]$Folder)
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Drawing
$base=(Resolve-Path -LiteralPath $Folder).Path
$doc=[System.Drawing.Printing.PrintDocument]::new()
try {
    $doc.PrintController=[System.Drawing.Printing.StandardPrintController]::new()
    $doc.PrinterSettings.PrinterName='Microsoft Print to PDF'
    if (!$doc.PrinterSettings.IsValid -or $doc.PrinterSettings.PrinterName -ne 'Microsoft Print to PDF') {throw 'Virtual printer unavailable'}
    $doc.PrinterSettings.PrintToFile=$true
    $doc.PrinterSettings.PrintFileName=Join-Path $base 'printed.pdf'
    $paper=$doc.PrinterSettings.PaperSizes | Where-Object { $_.Kind -eq 'Legal' } | Select-Object -First 1
    if (!$paper) { throw 'Legal required' }
    $doc.DefaultPageSettings.PaperSize=$paper
    $doc.DefaultPageSettings.Color=$true
    $doc.DefaultPageSettings.Margins=[System.Drawing.Printing.Margins]::new(0,0,0,0)
    $script:pageNo=0
    $doc.add_QueryPageSettings({
        param($sender,$e)
        $e.PageSettings.Landscape=($script:pageNo % 2 -eq 1)
    })
    $doc.add_PrintPage({
        param($sender,$e)
        $script:pageNo++
        $image=[System.Drawing.Image]::FromFile((Join-Path $base "print-$script:pageNo.png"))
        try {
            $wide=$script:pageNo % 2 -eq 0
            $w=if($wide){800}else{600}
            $h=if($wide){600}else{800}
            $graphics=$e.Graphics
            $graphics.PageUnit=[System.Drawing.GraphicsUnit]::Point
            $x=($e.PageBounds.Width*.72-$w)/2-$e.PageSettings.HardMarginX*.72
            $y=($e.PageBounds.Height*.72-$h)/2-$e.PageSettings.HardMarginY*.72
            $graphics.DrawImage($image,[System.Drawing.RectangleF]::new($x,$y,$w,$h))
            $e.HasMorePages=$script:pageNo -lt 4
        } finally { $image.Dispose() }
    })
    $doc.Print()
    Write-Output "Microsoft Print to PDF Legal 100% $script:pageNo pages"
} finally { $doc.Dispose() }
