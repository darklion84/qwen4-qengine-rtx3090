$ErrorActionPreference = 'Stop'
$h = Split-Path $PSScriptRoot -Parent
$app = Join-Path $h 'QEngine-2.6.1-win-x64'; $model = Join-Path $h 'model'; $bin = Join-Path $h 'bin'
$bad = @()
if (-not (Test-Path "$app\server\app.py")) { $bad += "QEngine is not in $app (unpack QEngine-2.6.1-win-x64.zip next to this file)" }
elseif ((Get-Content "$app\VERSION" -TotalCount 1).Trim() -ne '2.6.1') { $bad += "QEngine must be version 2.6.1 exactly" }
if (-not (Test-Path "$model\config.json")) { $bad += "The model is not in $model" }
if (-not (Test-Path "$model\dflash2\model.safetensors")) { $bad += "The drafter is not in $model\dflash2" }
if (-not (Test-Path "$bin\qflash_q35.dll")) { $bad += "qflash_q35.dll is not in $bin (download it from the Releases page of this repository)" }
if ($bad) { $bad | ForEach-Object { Write-Host "[!] $_" }; exit 1 }
function Install-One($src, $dst) {
    if ((Get-FileHash $src).Hash -eq (Get-FileHash $dst).Hash) { Write-Host "already in place: $dst"; return }
    if (Test-Path "$dst.orig") { Remove-Item $dst } else { Rename-Item $dst ((Split-Path $dst -Leaf) + '.orig') }
    Copy-Item $src $dst; Write-Host "installed: $dst"
}
Install-One "$h\server\features\steering.py" "$app\server\features\steering.py"
Install-One "$h\server\formats\tools.py" "$app\server\formats\tools.py"
Install-One "$h\files\token_rank.bin" "$model\token_rank.bin"
Copy-Item "$app\build\cudart64_13.dll" $bin -Force
Write-Host 'Done. Now run start.cmd'
