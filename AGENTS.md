# AGENTS.md

Guía para agentes de IA y colaboradores humanos que trabajen en **launxers**.
Este es el documento de referencia del proyecto. `CLAUDE.md` solo remite aquí.

---

## 🎯 Propósito del proyecto

Un único script de PowerShell (`Install-GameLaunchers.ps1`) que instala, en modo
**silencioso**, los principales launchers de videojuegos para Windows. Motor
principal: **winget**. Respaldo: **descarga directa** del instalador oficial con
flags silenciosos.

---

## 🗂️ Estructura del repositorio

| Archivo | Responsabilidad |
|---|---|
| `Install-GameLaunchers.ps1` | Script principal: catálogo, menú, instalación, log, resumen. |
| `README.md` | Documentación de usuario (qué hace, cómo se usa, FAQ). |
| `AGENTS.md` | Este archivo: guía de desarrollo y reglas de mantenimiento. |
| `CLAUDE.md` | Puntero a `AGENTS.md`. No duplicar contenido aquí. |
| `CHANGELOG.md` | Historial de cambios (Keep a Changelog + SemVer). |
| `tests/Invoke-Checks.ps1` | Comprobaciones automáticas (sintaxis, ASCII, versión sincronizada, `-List`, `-All -DryRun`). No instala nada. |
| `PSScriptAnalyzerSettings.psd1` | Reglas de PSScriptAnalyzer desactivadas a propósito, con su motivo. |
| `.github/workflows/ci.yml` | CI en `windows-latest`: `Invoke-Checks.ps1` en PowerShell 5.1 y 7, más PSScriptAnalyzer. |
| `.gitignore` | Ignora logs e instaladores temporales. |
| `LICENSE` | Licencia MIT. |

---

## 🧱 Arquitectura del script

Secciones, en orden, dentro de `Install-GameLaunchers.ps1`:

1. **Cabecera de ayuda** (`<# .SYNOPSIS ... #>`) + `param()` (`-All`, `-List`, `-NoFallback`, `-Update`, `-DryRun`; más `-Elevated`, de uso interno).
2. **Constantes**: `$ScriptVersion`, `$ScriptRoot`, `$LogFile`, `$script:MinWingetVersion`, `$script:InstallerTimeoutSeconds`.
3. **Catálogo `$Launchers`**: array de `pscustomobject` (ver abajo).
4. **Utilidades**: `Write-Log`, `Write-Banner`, `Wait-ForEnter`.
5. **Auto-elevación**: `Test-Admin`, `Resolve-UncPath` (traduce unidades de red mapeadas a UNC, porque no existen en la sesión elevada), `Invoke-SelfElevation`. El proceso original espera a la copia elevada y devuelve su código de salida. Reenvía **todos** los flags a la copia elevada y añade `-Elevated`, que hace que esa ventana nueva espere un Enter antes de cerrarse. **Si añades un flag a `param()`, reenvíalo aquí** o se perderá al elevar.
6. **winget**: `Test-Winget`, `Initialize-Winget` (además de existir, winget debe responder y ser ≥ `$script:MinWingetVersion`; con `-All` no pregunta nada), `Get-WingetVersion`, `Invoke-Winget` (ejecuta winget en un **job** en segundo plano con `-TimeoutSeconds` para evitar cuelgues en consolas elevadas por UAC; cualquier fallo, incluido que winget no llegue a arrancar, devuelve `1`, nunca `0`), `Test-InstalledNow` (comprobación en caliente), `Initialize-WingetListCache` (carga el listado en un job con timeout) + `Test-LauncherInstalled` (consulta la caché). Listas `$script:WingetBenignCodes` / `$script:WingetRebootCodes` para clasificar exit codes.
7. **Instalación/actualización**: `Install-ViaWinget` (con verificación post-fallo), `Update-ViaWinget`, `Start-Installer` (espera solo al proceso principal del instalador y con timeout; **no usar `Start-Process -Wait`**, que espera también a los procesos hijos y se bloquea si el instalador abre el launcher), `Install-ViaFallback`, `Install-Launcher` (gestiona `-Update`, `-DryRun` y el contador de progreso; devuelve `@{ Level; Status }`, donde `Level` es `OK`, `WARN` (omitido) o `ERROR`).
8. **UI**: `Show-Catalog` (muestra estado `[OK]`), `Select-Launchers`, `Show-Summary` (colorea por `Level`, nunca por el texto de `Status`).
9. **MAIN**: flujo principal al final del archivo. Termina con código de salida `0` (todo bien u omitido) o `1` (algún `ERROR`).

`-DryRun` debe predecir lo mismo que haría la ejecución real: si cambias la lógica de `Install-Launcher`, actualiza también su rama de simulación.

### Cómo añadir un launcher

Añade un `pscustomobject` al array `$Launchers` con estos campos:

| Campo | Descripción |
|---|---|
| `Name` | Nombre visible en menú/resumen. |
| `WingetId` | ID en el repositorio de winget (motor principal). Verifícalo en winget-pkgs. |
| `WingetSource` | `'winget'` (por defecto) o `'msstore'` (apps de la Store). |
| `WingetExtraArgs` | (Opcional) Argumentos extra para winget, p. ej. `@('--location', '<ruta>')` cuando el paquete lo exige. |
| `SkipWinget` | (Opcional) `$true` para omitir winget e instalar solo por descarga directa (p. ej. Battle.net, cuyo hash winget no puede saltarse estando elevado). |
| `FallbackNoWait` | (Opcional) `$true` para instaladores *bootstrapper* que no terminan su proceso (Battle.net): se lanzan y el script sigue sin esperar. |
| `FallbackUrl` | URL directa del instalador oficial, o `$null` si no hay. |
| `FallbackArgs` | Array de flags silenciosos (`@('/S')`, `@('/quiet','/norestart')`...). |
| `Notes` | Aclaración breve mostrada en el catálogo. |

Convención: si la instalación silenciosa directa de un launcher es frágil o no
tiene URL estable (p. ej. EA app, GOG Galaxy, Rockstar), deja
`FallbackUrl = $null` y anótalo en `Notes` para que dependa solo de winget.
Battle.net es la excepción inversa: usa `SkipWinget` y se instala siempre por
descarga directa.

Los `FallbackArgs` deben ser los del instalador real que sirve la URL (un `.exe`
no acepta flags de MSI); el manifiesto del paquete en winget-pkgs
(`InstallerSwitches`) es la mejor referencia.

---

## 🎨 Convenciones de estilo

- PowerShell compatible con **5.1** (Windows PowerShell) y 7+.
- Verbos aprobados en funciones (`Get-`, `Test-`, `Install-`, `Show-`, `Invoke-`).
- Sin acentos en strings de consola/log para evitar problemas de codificación en
  consolas heredadas; los acentos quedan para la documentación Markdown.
- Mensajes de usuario en **español**; nombres de funciones/variables en inglés.

---

## ✅ Verificación

Desarrollo en macOS, ejecución en Windows. Pasos recomendados:

1. **Automático**: `tests/Invoke-Checks.ps1` (sintaxis, ASCII puro, versión
   sincronizada, `-List` y `-All -DryRun` sin errores). La CI lo ejecuta en cada
   push y PR en PowerShell 5.1 y 7, junto con PSScriptAnalyzer; en local:
   `powershell -ExecutionPolicy Bypass -File .\tests\Invoke-Checks.ps1`.
   No instala nada, así que **no sustituye** a la prueba manual.
2. **En Windows 10/11**:
   - `winget search <nombre>` para confirmar cada `WingetId` del catálogo.
   - `.\Install-GameLaunchers.ps1 -List` → comprueba que el catálogo se imprime.
   - Probar primero un launcher ligero (Playnite, itch.io).
   - Probar el camino de fallback (p. ej. con un equipo sin winget).
   - `-All` en una VM para validar el lote completo + log + resumen.

---

## 📌 Reglas de mantenimiento (OBLIGATORIAS)

> Con **cada cambio funcional** en el proyecto:
>
> 1. **Actualiza la documentación afectada** — `README.md` y/o este `AGENTS.md`
>    (catálogo de launchers, flags, requisitos, FAQ...).
> 2. **Añade una entrada a `CHANGELOG.md`** siguiendo *Keep a Changelog*:
>    sección `[X.Y.Z] - AAAA-MM-DD` con la categoría correcta
>    (`Added` / `Changed` / `Fixed` / `Removed` / `Deprecated` / `Security`).
> 3. **Versiona con SemVer**: `MAJOR` (rupturas), `MINOR` (nuevas funciones,
>    p. ej. añadir un launcher), `PATCH` (correcciones).
> 4. **Sincroniza la versión** en `$ScriptVersion` (dentro del `.ps1`), en el
>    badge del `README.md` y en `CHANGELOG.md`.

Un cambio no se considera completo si la documentación y el changelog no reflejan
lo realizado.
