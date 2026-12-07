<#
.SYNOPSIS
  Prepara el proyecto Tree Tops Web en Windows (se ejecuta una sola vez).

.DESCRIPTION
  1. Verifica Dart, Git y Node.
  2. Instala la CLI de Jaspr.
  3. Genera la base de Jaspr (modo static, multi-page) sin sobrescribir los archivos del proyecto.
  4. Instala dependencias de Dart.
  5. Instala los skills oficiales de Jaspr para Antigravity.
  6. Instala dependencias de Node y Chromium para BDD.
  7. Formatea el código y crea el primer commit.
  8. (Opcional) Crea el repositorio privado en GitHub.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File .\scripts\setup.ps1
  powershell -ExecutionPolicy Bypass -File .\scripts\setup.ps1 -CrearRepoGitHub
#>
param(
  [switch]$CrearRepoGitHub,
  [string]$NombreRepo = 'tree-tops-web'
)

$ErrorActionPreference = 'Stop'
$raiz = Split-Path -Parent $PSScriptRoot
Set-Location -LiteralPath $raiz

function Paso([string]$n, [string]$texto) {
  Write-Host ""
  Write-Host "[$n] $texto" -ForegroundColor Cyan
}

function Ejecutar([string]$comando, [string[]]$argumentos) {
  & $comando @argumentos
  if ($LASTEXITCODE -ne 0) { throw "Falló: $comando $($argumentos -join ' ')" }
}

function Requiere([string]$comando, [string]$ayuda) {
  if (-not (Get-Command $comando -ErrorAction SilentlyContinue)) {
    throw "No se encontró '$comando'. $ayuda"
  }
}

# Copia archivos de $origen a $destino sin sobrescribir los existentes.
# Excepción: .gitignore se combina (se agregan las líneas que falten).
function Copiar-SinSobrescribir([string]$origen, [string]$destino) {
  $origen = (Resolve-Path -LiteralPath $origen).Path
  $excluir = @('.dart_tool', 'build', '.git')
  Get-ChildItem -LiteralPath $origen -Recurse -Force -File | ForEach-Object {
    $relativa = $_.FullName.Substring($origen.Length).TrimStart('\', '/')
    $primera = ($relativa -split '[\\/]')[0]
    if ($excluir -contains $primera) { return }

    $objetivo = Join-Path $destino $relativa
    if (Test-Path -LiteralPath $objetivo) {
      if ($_.Name -eq '.gitignore') {
        $existentes = Get-Content -LiteralPath $objetivo
        $nuevas = Get-Content -LiteralPath $_.FullName | Where-Object { $_ -and ($existentes -notcontains $_) }
        if ($nuevas) {
          Add-Content -LiteralPath $objetivo -Value "`n# --- Agregado por jaspr create ---"
          Add-Content -LiteralPath $objetivo -Value $nuevas
        }
      } else {
        Write-Host "   (se conserva el archivo del proyecto) $relativa" -ForegroundColor DarkGray
      }
    } else {
      $carpeta = Split-Path -Parent $objetivo
      if (-not (Test-Path -LiteralPath $carpeta)) { New-Item -ItemType Directory -Path $carpeta -Force | Out-Null }
      Copy-Item -LiteralPath $_.FullName -Destination $objetivo
      Write-Host "   + $relativa"
    }
  }
}

# ---------------------------------------------------------------------------
Paso '1/8' 'Verificando herramientas'
Requiere 'dart' 'Instala el Dart SDK (stable): https://dart.dev/get-dart y abre una terminal nueva.'
Requiere 'git'  'Instala Git: https://git-scm.com'
Requiere 'node' 'Instala Node.js LTS: https://nodejs.org'
Requiere 'npm'  'Instala Node.js LTS: https://nodejs.org'
Ejecutar 'dart' @('--version')
# La base que genera Jaspr exige Dart 3.10 o superior.
$versionDart = [regex]::Match((& dart --version 2>&1 | Out-String), '(\d+)\.(\d+)\.(\d+)')
if ($versionDart.Success) {
  $mayor = [int]$versionDart.Groups[1].Value
  $menor = [int]$versionDart.Groups[2].Value
  if ($mayor -lt 3 -or ($mayor -eq 3 -and $menor -lt 10)) {
    throw "Tienes Dart $($versionDart.Value). Jaspr necesita Dart 3.10 o superior. Actualízalo (https://dart.dev/get-dart) y abre una terminal nueva."
  }
}

# ---------------------------------------------------------------------------
Paso '2/8' 'Instalando Jaspr CLI'
Ejecutar 'dart' @('pub', 'global', 'activate', 'jaspr_cli')
$pubBin = Join-Path $env:LOCALAPPDATA 'Pub\Cache\bin'
if (($env:Path -split ';') -notcontains $pubBin) { $env:Path = "$env:Path;$pubBin" }
$pathUsuario = [Environment]::GetEnvironmentVariable('Path', 'User')
if (-not $pathUsuario -or (($pathUsuario -split ';') -notcontains $pubBin)) {
  [Environment]::SetEnvironmentVariable('Path', (@($pathUsuario, $pubBin) | Where-Object { $_ }) -join ';', 'User')
  Write-Host "   Se agregó $pubBin a tu PATH de usuario (abre una terminal nueva para usar 'jaspr')." -ForegroundColor Yellow
}
Requiere 'jaspr' "No se encontró 'jaspr' después de instalarlo. Revisa que $pubBin esté en el PATH."

# ---------------------------------------------------------------------------
Paso '3/8' 'Generando la base de Jaspr (static + multi-page)'
if (Test-Path -LiteralPath (Join-Path $raiz 'pubspec.yaml')) {
  Write-Host '   Ya existe pubspec.yaml: se omite este paso.' -ForegroundColor DarkGray
} else {
  # Carpeta temporal dentro del proyecto (no en %TEMP%): en Windows %TEMP% puede usar la
  # ruta corta 8.3 (p. ej. JOSEIG~1) y FullName la larga, lo que rompe las rutas relativas.
  $temporal = Join-Path $raiz ('.tmp_jaspr_' + [guid]::NewGuid().ToString('N'))
  New-Item -ItemType Directory -Path $temporal | Out-Null
  Push-Location -LiteralPath $temporal
  try {
    # Todas las opciones van como parámetros, así jaspr create no hace preguntas.
    Ejecutar 'jaspr' @('create', '--mode', 'static', '--routing', 'multi-page', '--flutter', 'none', 'tree_tops_web')
  } finally {
    Pop-Location
  }
  Copiar-SinSobrescribir (Join-Path $temporal 'tree_tops_web') $raiz
  Remove-Item -LiteralPath $temporal -Recurse -Force
}

# ---------------------------------------------------------------------------
Paso '4/8' 'Dependencias de Dart'
Ejecutar 'dart' @('pub', 'add', 'get_it', 'equatable')
Ejecutar 'dart' @('pub', 'add', 'dev:jaspr_test', 'dev:mocktail')
Ejecutar 'dart' @('pub', 'get')

# ---------------------------------------------------------------------------
Paso '5/8' 'Skills oficiales de Jaspr para Antigravity'
# Si falla (por ejemplo, en otra versión de la CLI), no detiene el resto de la instalación.
& jaspr install-skills --agent antigravity
if ($LASTEXITCODE -ne 0) {
  Write-Host '   No se pudieron instalar los skills de Jaspr. Más tarde ejecuta: jaspr install-skills --agent antigravity' -ForegroundColor Yellow
  Write-Host '   (en versiones nuevas de Jaspr el comando es: dart run skills@ get -p jaspr -a)' -ForegroundColor Yellow
}

# ---------------------------------------------------------------------------
Paso '6/8' 'Dependencias de Node y Chromium (BDD)'
if (Test-Path -LiteralPath (Join-Path $raiz 'package-lock.json')) {
  Ejecutar 'npm' @('ci')
} else {
  Ejecutar 'npm' @('install')
}
Ejecutar 'npx' @('playwright', 'install', 'chromium')

# ---------------------------------------------------------------------------
Paso '7/8' 'Formato y primer commit'
Ejecutar 'dart' @('format', '.')
if (-not (Test-Path -LiteralPath (Join-Path $raiz '.git'))) {
  Ejecutar 'git' @('init', '-b', 'main')
}
$correo = (git config user.email)
if (-not $correo) {
  Write-Host '   Git no tiene tu nombre/correo. Ejecuta esto y luego vuelve a correr el script:' -ForegroundColor Yellow
  Write-Host '     git config --global user.name  "Tu Nombre"'
  Write-Host '     git config --global user.email "tu@correo.com"'
  throw 'Falta configurar Git.'
}
Ejecutar 'git' @('add', '-A')
$pendientes = (git status --porcelain)
if ($pendientes) {
  Ejecutar 'git' @('commit', '-m', 'chore: scaffold Jaspr static site with SDD/BDD/TDD tooling')
} else {
  Write-Host '   No hay cambios para commitear.' -ForegroundColor DarkGray
}

# ---------------------------------------------------------------------------
Paso '8/8' 'Repositorio en GitHub'
if ($CrearRepoGitHub) {
  Requiere 'gh' 'Instala GitHub CLI: https://cli.github.com y ejecuta: gh auth login'
  $remotos = (git remote)
  if ($remotos -contains 'origin') {
    Write-Host '   Ya existe el remoto origin: se hace push.' -ForegroundColor DarkGray
    Ejecutar 'git' @('push', '-u', 'origin', 'main')
  } else {
    Ejecutar 'gh' @('repo', 'create', $NombreRepo, '--private', '--source', '.', '--remote', 'origin', '--push')
  }
} else {
  Write-Host '   Omitido. Para crearlo después: .\scripts\setup.ps1 -CrearRepoGitHub' -ForegroundColor DarkGray
}

Write-Host ""
Write-Host 'Listo. Siguientes pasos:' -ForegroundColor Green
Write-Host '  1. Abre esta carpeta en Antigravity (File > Open Folder).'
Write-Host '  2. Prueba el sitio:   jaspr serve   ->  http://localhost:8080'
Write-Host '  3. Verifica todo:     .\scripts\verificar.ps1'
Write-Host '  4. En el agente de Antigravity escribe: /nueva-feature  (empieza por specs/001-home)'
