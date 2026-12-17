$ErrorActionPreference = 'Stop'

$sourceDir = Join-Path $PSScriptRoot 'src'
$scriptFile = Join-Path $sourceDir 'rornet-replay.lua'
$assetFile = Join-Path $sourceDir 'video.mp4'
$targetDir = Join-Path $env:APPDATA 'obs-studio\scripts\CortesRornet'

if (-not (Test-Path -LiteralPath $scriptFile -PathType Leaf)) {
    throw 'Não encontrei os arquivos do instalador. Extraia o ZIP completo antes de executar.'
}

New-Item -ItemType Directory -Path $targetDir -Force | Out-Null
Copy-Item -LiteralPath $scriptFile -Destination $targetDir -Force
if (Test-Path -LiteralPath $assetFile -PathType Leaf) {
    Copy-Item -LiteralPath $assetFile -Destination $targetDir -Force
}

Write-Host 'Instalação concluída.' -ForegroundColor Green
Write-Host 'No OBS, abra Ferramentas > Scripts, clique em + e escolha:'
Write-Host (Join-Path $targetDir 'rornet-replay.lua')
Write-Host 'Não é necessário reiniciar o OBS.'
Read-Host 'Pressione Enter para fechar'
