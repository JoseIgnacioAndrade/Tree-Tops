<#
.SYNOPSIS
  Ejecuta los mismos chequeos que el CI: formato, análisis, tests, build, reglas de Firestore y BDD.

.EXAMPLE
  .\scripts\verificar.ps1
#>
$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath (Split-Path -Parent $PSScriptRoot)

function Chequeo([string]$nombre, [scriptblock]$bloque) {
  Write-Host ""
  Write-Host "> $nombre" -ForegroundColor Cyan
  & $bloque
  if ($LASTEXITCODE -ne 0) {
    Write-Host "X $nombre falló" -ForegroundColor Red
    exit 1
  }
  Write-Host "OK $nombre" -ForegroundColor Green
}

Chequeo 'Formato'                      { dart format --output=none --set-exit-if-changed . }
Chequeo 'Análisis estático'            { dart analyze }
Chequeo 'Tests unitarios/componentes'  { dart test }
Chequeo 'Build del sitio'              { jaspr build }
Chequeo 'Reglas de los hooks del agente' { npm run hooks:test }
Chequeo 'Reglas de Firestore'          { npm run reglas }

# Con CI=1, Playwright sirve build/jaspr (lo mismo que se despliega)
$env:CI = '1'
try {
  Chequeo 'Escenarios BDD (con Firebase Emulator)' { npm run bdd:emulador }
} finally {
  Remove-Item Env:CI -ErrorAction SilentlyContinue
}

Write-Host ""
Write-Host 'Todo en verde. Listo para abrir el PR.' -ForegroundColor Green
