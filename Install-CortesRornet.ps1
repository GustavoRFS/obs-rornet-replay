$ErrorActionPreference = 'Stop'

$sourceDir = Join-Path $PSScriptRoot 'src'
$scriptFile = Join-Path $sourceDir 'rornet-replay.lua'
$assetDir = Join-Path $PSScriptRoot 'assets'
$targetDir = Join-Path $env:APPDATA 'obs-studio\scripts\CortesRornet'
$targetSourceDir = Join-Path $targetDir 'src'
$targetAssetDir = Join-Path $targetDir 'assets'

if (-not (Test-Path -LiteralPath $scriptFile -PathType Leaf)) {
    throw 'Não encontrei os arquivos do instalador. Extraia o ZIP completo antes de executar.'
}

New-Item -ItemType Directory -Path $targetSourceDir -Force | Out-Null
New-Item -ItemType Directory -Path $targetAssetDir -Force | Out-Null
Copy-Item -LiteralPath $scriptFile -Destination $targetSourceDir -Force
Copy-Item -LiteralPath (Join-Path $assetDir 'libffmpeg.so') -Destination $targetAssetDir -Force

Write-Host 'Instalação concluída.' -ForegroundColor Green
Write-Host 'No OBS, abra Ferramentas > Scripts, clique em + e escolha:'
Write-Host (Join-Path $targetSourceDir 'rornet-replay.lua')
Write-Host 'Não é necessário reiniciar o OBS.'
Read-Host 'Pressione Enter para fechar'
