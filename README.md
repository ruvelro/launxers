<div align="center">

# 🎮 launxers

### Instala **todos** tus launchers de videojuegos en Windows, en silencio y de un tirón.

*Un solo script de PowerShell. winget como motor, descarga directa de respaldo. Cero asistentes, cero clics de "Siguiente, Siguiente, Siguiente".*

![Windows](https://img.shields.io/badge/Windows-10%20%7C%2011-0078D6?logo=windows&logoColor=white)
![PowerShell](https://img.shields.io/badge/PowerShell-5.1%2B-5391FE?logo=powershell&logoColor=white)
![winget](https://img.shields.io/badge/winget-powered-blueviolet)
![Versión](https://img.shields.io/badge/versión-1.2.0-success)
![Licencia](https://img.shields.io/badge/licencia-MIT-green)

</div>

---

## ✨ ¿Qué hace?

Montas un PC nuevo, formateas, o simplemente quieres tener todas tus tiendas de juegos listas sin perder media tarde. **launxers** lo resuelve:

- 🤫 **Instalación silenciosa de verdad** — sin asistentes ni ventanas de "Siguiente".
- 📦 **winget primero** — usa el gestor de paquetes nativo de Windows, siempre actualizado.
- 🛟 **Fallback automático** — si winget no está o un paquete falla, descarga el instalador oficial y lo lanza con flags silenciosos.
- 🧩 **Menú interactivo** — elige cuáles quieres… o instala **todos** con un flag. Marca con `[OK]` lo que ya tienes instalado.
- 🔄 **Actualiza también** — con `-Update` pone al día tus launchers ya instalados.
- 🔍 **Modo simulación** — con `-DryRun` ves qué haría sin tocar nada (ni pide admin).
- 🛡️ **Auto-elevación UAC** — se relanza como Administrador solo cuando hace falta.
- 📝 **Log + tabla resumen** — con contador de progreso `[i/N]`; sabes qué se instaló y qué falló.

---

## 🚀 Inicio rápido

Abre **PowerShell** y ejecuta:

```powershell
powershell -ExecutionPolicy Bypass -File .\Install-GameLaunchers.ps1
```

Aparecerá el menú. Escribe los números que quieras (`1 3 5`), `A` para **todos** o `Q` para salir. Eso es todo. ☕

> 💡 ¿Quieres instalarlo **todo** sin preguntar? Añade `-All`.

---

## 🕹️ Uso

| Comando | Qué hace |
|---|---|
| `.\Install-GameLaunchers.ps1` | Menú interactivo para elegir launchers. |
| `.\Install-GameLaunchers.ps1 -All` | Instala **toda** la lista sin interacción. |
| `.\Install-GameLaunchers.ps1 -List` | Muestra el catálogo (con estado *instalado*) y sale. |
| `.\Install-GameLaunchers.ps1 -Update` | **Actualiza** (winget upgrade) los launchers seleccionados ya instalados; los que no lo estén se omiten. |
| `.\Install-GameLaunchers.ps1 -DryRun` | **Simula** la operación: muestra qué haría sin instalar nada (no pide admin). |
| `.\Install-GameLaunchers.ps1 -NoFallback` | Usa **solo** winget, sin descarga directa de respaldo. |

> Los flags se combinan: por ejemplo `-All -Update` actualiza toda la lista, y `-All -DryRun` simula una instalación completa.

El script devuelve un **código de salida**: `0` si todo se instaló, actualizó u omitió sin errores, y `1` si algún launcher falló. Para automatizarlo (tareas programadas, scripts de despliegue), lánzalo con `-All` desde una consola **ya elevada**: así no abre una ventana nueva ni espera ninguna tecla.

Recuerda anteponer `powershell -ExecutionPolicy Bypass -File` si tu política de ejecución lo requiere.

---

## 📚 Launchers soportados

| # | Launcher | Motor principal (winget) | Notas |
|---|---|---|---|
| 1 | **Steam** | `Valve.Steam` | Cliente de Valve. |
| 2 | **Epic Games** | `EpicGames.EpicGamesLauncher` | Instalador MSI. |
| 3 | **EA app** | `ElectronicArts.EADesktop` | Sustituto de Origin. Solo winget. |
| 4 | **Ubisoft Connect** | `Ubisoft.Connect` | Antes Uplay. |
| 5 | **GOG Galaxy** | `GOG.Galaxy` | Juegos sin DRM. |
| 6 | **Battle.net** | Instalador oficial (sin winget) | Blizzard. Ver FAQ. |
| 7 | **Amazon Games** | `Amazon.Games` | Incluye Prime Gaming. |
| 8 | **Rockstar Launcher** | `RockstarGames.Launcher` | GTA, Red Dead… |
| 9 | **Xbox / Game Pass** | `9MV0B5HZVK9Z` (Store) | App Xbox vía Microsoft Store. |
| 10 | **itch.io** | `ItchIo.Itch` | Juegos indie. |
| 11 | **Playnite** | `Playnite.Playnite` | Meta-launcher: unifica todas tus bibliotecas. |

---

## 🧰 Requisitos

- **Windows 10 (1809+) o Windows 11.**
- **winget 1.4 o superior** (App Installer) — viene preinstalado en Windows 11 y en Windows 10 actualizado. Si falta, no responde o es más antiguo, el script te avisa, te ofrece abrir Microsoft Store para actualizarlo y mientras tanto usa el fallback de descarga directa.
- Ejecutar como **Administrador** (el script se auto-eleva con UAC).

---

## ❓ FAQ

<details>
<summary><b>¿Por qué algunos launchers solo se instalan por winget?</b></summary>

**EA app**, **GOG Galaxy**, **Playnite** y la app de **Xbox** no tienen una URL de descarga directa estable (o su instalación silenciosa directa es muy frágil), así que dependen solo de winget y no tienen fallback. **Battle.net** es el caso contrario: es el único que se instala siempre por descarga directa (ver más abajo).
</details>

<details>
<summary><b>¿Inicia sesión en mis cuentas?</b></summary>

No. launxers **solo instala los clientes**. Iniciar sesión en Steam, Epic, etc. lo haces tú la primera vez que los abras.
</details>

<details>
<summary><b>¿Dónde está el registro de lo que hizo?</b></summary>

En `Install-GameLaunchers.log`, junto al script. Cada ejecución añade entradas con fecha/hora.
</details>

<details>
<summary><b>¿Se puede volver a ejecutar sin problemas?</b></summary>

Sí. Es idempotente: winget detecta lo ya instalado y lo omite. Si un launcher ya
está, el resumen lo marca como *Ya estaba instalado*.
</details>

<details>
<summary><b>La app de Xbox falla con un error de certificado, ¿por qué?</b></summary>

Es un problema de la fuente **msstore** de winget en tu equipo/red (certificado
fijado), no del script. La app Xbox suele venir **preinstalada** en Windows; si
no, instálala desde Microsoft Store. El script verifica si ya está presente y, en
ese caso, la marca como instalada igualmente.
</details>

<details>
<summary><b>Battle.net no termina de instalarse en silencio</b></summary>

winget **no puede** instalar Battle.net cuando se ejecuta como Administrador: el
instalador de Blizzard cambia constantemente y su hash no coincide con el del
manifiesto, y winget [no permite saltarse esa comprobación estando
elevado](https://github.com/microsoft/winget-cli/issues/3640). Por eso Battle.net
se instala **directamente desde el instalador oficial de Blizzard** (sin winget).
Ese instalador es un *bootstrapper* sin modo silencioso documentado, así que su
ventana puede aparecer y quizá tengas que dar un par de clics. Es el único
launcher que no es 100% desatendido.
</details>

<details>
<summary><b>El script está en una unidad de red, ¿funciona?</b></summary>

Sí. Las unidades de red mapeadas (`Z:`) no existen en la sesión de
Administrador, así que al elevarse el script traduce su ruta a la forma
`\\servidor\recurso\...` para que la copia elevada lo encuentre.
</details>

<details>
<summary><b>Un instalador se ha quedado abierto, ¿se bloquea todo?</b></summary>

No. En la descarga directa el script espera como máximo 20 minutos a cada
instalador y solo a su proceso principal: si el instalador abre el launcher al
terminar, o se queda esperando un clic, el lote continúa y ese launcher sale en
rojo en el resumen.
</details>

<details>
<summary><b>¿Qué significan las marcas del resumen?</b></summary>

`OK` (verde) es instalado, actualizado o ya presente; `--` (amarillo) es omitido
sin error (por ejemplo, `-Update` sobre un launcher que no tienes instalado); y
`!!` (rojo) es un fallo: el detalle está en el log.
</details>

<details>
<summary><b>Veo "Instalado (requiere reinicio)", ¿qué hago?</b></summary>

La instalación se completó pero ese launcher pide reiniciar para terminar.
Reinicia Windows cuando te venga bien.
</details>

---

## 🖼️ Demo

> _(Próximamente: captura/GIF del menú interactivo en acción.)_

---

## 🤝 Contribuir

¿Quieres añadir un launcher o ajustar un flag? Lee **[AGENTS.md](AGENTS.md)** — explica la estructura del catálogo y las reglas de mantenimiento (actualizar docs + CHANGELOG en cada cambio).

---

## 📜 Licencia

[MIT](LICENSE) · Historial de cambios en **[CHANGELOG.md](CHANGELOG.md)**.

<div align="center">

*Hecho para que jugar empiece antes. 🎮*

</div>
