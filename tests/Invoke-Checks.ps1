<#
.SYNOPSIS
    Comprobaciones automaticas de launxers. No instala nada.

.DESCRIPTION
    Las ejecuta la CI en Windows PowerShell 5.1 y en PowerShell 7, y sirven
    igual en local:

        powershell -ExecutionPolicy Bypass -File .\tests\Invoke-Checks.ps1

    Comprueba la sintaxis del script, que sea ASCII puro, que la version este
    sincronizada entre script, README y CHANGELOG, y que -List y -All -DryRun
    se ejecuten sin errores con el motor de PowerShell actual.

    Termina con codigo 0 si todo pasa y 1 si algo falla.
#>

[CmdletBinding()]
param()

# La CI lanza los pasos con $ErrorActionPreference = 'Stop', y en PowerShell 5.1
# eso convierte cualquier linea de stderr de un proceso hijo en una excepcion.
$ErrorActionPreference = 'Continue'

$root = Split-Path -Parent $PSScriptRoot
$target = Join-Path $root 'Install-GameLaunchers.ps1'
$engine = (Get-Process -Id $PID).Path
$failures = [System.Collections.Generic.List[string]]::new()

function Assert-That {
    param([bool]$Condition, [Parameter(Mandatory)] [string]$Message)
    if ($Condition) {
        Write-Host "  ok     $Message" -ForegroundColor Green
    } else {
        Write-Host "  FALLO  $Message" -ForegroundColor Red
        $failures.Add($Message)
    }
}

# Ejecuta el script principal en un proceso hijo con el mismo motor y devuelve
# su salida completa (stdout + stderr) y su codigo de salida.
function Invoke-Launxers {
    param([string[]]$Arguments)
    $out = & $engine -NoProfile -ExecutionPolicy Bypass -File $target @Arguments 2>&1 | Out-String
    return @{ Output = $out; Code = $LASTEXITCODE }
}

# Rastro que deja un error de PowerShell (excepcion, comando inexistente...).
$psErrorPattern = 'FullyQualifiedErrorId|CategoryInfo|ParserError'

Write-Host "Motor: PowerShell $($PSVersionTable.PSVersion) ($engine)" -ForegroundColor Cyan
Write-Host ''

# --- Estatico -------------------------------------------------------------
Write-Host 'Estatico' -ForegroundColor Cyan

$tokens = $null
$parseErrors = $null
[void][System.Management.Automation.Language.Parser]::ParseFile($target, [ref]$tokens, [ref]$parseErrors)
Assert-That ($parseErrors.Count -eq 0) 'El script no tiene errores de sintaxis'
foreach ($e in $parseErrors) { Write-Host "         $e" -ForegroundColor Red }

# Windows PowerShell 5.1 lee los .ps1 sin BOM como ANSI: cualquier caracter no
# ASCII se mostraria corrupto en consola.
$nonAscii = @([System.IO.File]::ReadAllBytes($target) | Where-Object { $_ -gt 127 }).Count
Assert-That ($nonAscii -eq 0) "El script es ASCII puro ($nonAscii bytes no ASCII)"

$text = [System.IO.File]::ReadAllText($target)
$utf8 = [System.Text.Encoding]::UTF8
$readme = [System.IO.File]::ReadAllText((Join-Path $root 'README.md'), $utf8)
$changelog = [System.IO.File]::ReadAllText((Join-Path $root 'CHANGELOG.md'), $utf8)

$scriptVer = if ($text -match '\$ScriptVersion\s*=\s*''([\d.]+)''') { $Matches[1] } else { '?' }
$badgeVer = if ($readme -match 'badge/versi[^-]+-([\d.]+)-') { $Matches[1] } else { '?' }
$logVer = if ($changelog -match '(?m)^## \[(\d+\.\d+\.\d+)\]') { $Matches[1] } else { '?' }
Assert-That (($scriptVer -ne '?') -and ($scriptVer -eq $badgeVer) -and ($scriptVer -eq $logVer)) `
    "Version sincronizada (script $scriptVer, README $badgeVer, CHANGELOG $logVer)"

# Numero de entradas del catalogo, contado en el fuente.
$catalogSize = [regex]::Matches($text, '\[pscustomobject\]@\{\s*\r?\n\s*Name\s*=').Count
Assert-That ($catalogSize -gt 0) "El catalogo tiene entradas ($catalogSize)"

# --- Ejecucion ------------------------------------------------------------
Write-Host ''
Write-Host 'Ejecucion (no instala nada)' -ForegroundColor Cyan

$list = Invoke-Launxers -Arguments @('-List')
$listed = [regex]::Matches($list.Output, '(?m)^\s+\[(OK|  )\] \[\s*\d+\]').Count
Assert-That ($list.Code -eq 0) "-List termina con codigo 0 (codigo $($list.Code))"
Assert-That ($list.Output -notmatch $psErrorPattern) '-List no produce errores de PowerShell'
Assert-That ($listed -eq $catalogSize) "-List muestra los $catalogSize launchers ($listed mostrados)"

$dry = Invoke-Launxers -Arguments @('-All', '-DryRun')
$summary = [regex]::Matches($dry.Output, '(?m)^\s+(OK |-- |!! )\S').Count
$errors = [regex]::Matches($dry.Output, '(?m)^\s+!! \S').Count
$expectedCode = if ($errors -gt 0) { 1 } else { 0 }
Assert-That ($dry.Output -notmatch $psErrorPattern) '-All -DryRun no produce errores de PowerShell'
Assert-That ($summary -eq $catalogSize) "-All -DryRun resume los $catalogSize launchers ($summary en el resumen)"
Assert-That ($dry.Code -eq $expectedCode) `
    "-All -DryRun: codigo de salida coherente con el resumen ($errors fallos, codigo $($dry.Code))"

$upd = Invoke-Launxers -Arguments @('-All', '-DryRun', '-Update')
Assert-That ($upd.Output -notmatch $psErrorPattern) '-All -DryRun -Update no produce errores de PowerShell'
Assert-That ($upd.Code -in 0, 1) "-All -DryRun -Update termina con codigo 0 o 1 (codigo $($upd.Code))"

# --- Resultado ------------------------------------------------------------
Write-Host ''
if ($failures.Count -gt 0) {
    Write-Host "$($failures.Count) comprobacion(es) han fallado." -ForegroundColor Red
    Write-Host ''
    Write-Host '--- Salida de -List ---'
    Write-Host $list.Output
    Write-Host '--- Salida de -All -DryRun ---'
    Write-Host $dry.Output
    Write-Host '--- Salida de -All -DryRun -Update ---'
    Write-Host $upd.Output
    exit 1
}
Write-Host 'Todas las comprobaciones han pasado.' -ForegroundColor Green
exit 0
