$ErrorActionPreference = 'Stop'
$dest = Join-Path $PSScriptRoot 'assets\vendor'
New-Item -ItemType Directory -Force -Path $dest | Out-Null
$js = Join-Path $dest 'hls.min.js'
$tmp = "$js.download"
try {
    Invoke-WebRequest -UseBasicParsing -Uri 'https://cdn.jsdelivr.net/npm/hls.js@1.7.4/dist/hls.min.js' -OutFile $tmp
    if ((Get-Item $tmp).Length -lt 10000) { throw 'Download incompleto' }
    Invoke-WebRequest -UseBasicParsing -Uri 'https://cdn.jsdelivr.net/npm/hls.js@1.7.4/LICENSE' -OutFile (Join-Path $dest 'HLS-LICENSE.txt')
    Move-Item -Force $tmp $js
    Write-Host 'HLS.js installato localmente. Ricarica Ritmora con Ctrl+F5.'
} finally { if (Test-Path $tmp) { Remove-Item $tmp } }
