-- Embedded original; license and changes: ../NOTICE.txt
local _, FT = ...
local function Component(...)
-- Machine translated (2026-10-22); corrections welcome: https://github.com/cjber/forever-core/issues/new?template=translation.yml
local _, ns = ...
if GetLocale() ~= "esMX" then
	return
end
local L = ns.L

L["%s (%s)"] = "%s (%s)"
L["%s and %s"] = "%s y %s"
L["%s, %s and %s"] = "%s, %s y %s"
L["%s, %s, %s and %d more"] = "%s, %s, %s y %d más"
L["+%d more"] = "+%d más"
L["%d contributions"] = "%d contribuciones" -- mt
L[", "] = ", "
L["%s (last %d):"] = "%s (últimas %d):"
L["%s: no lines yet."] = "%s: aún no hay líneas."
L["All addons"] = "Todos los addons"
L["Bug"] = "Error"
L["Bug: "] = "Error: "
L["Close"] = "Cerrar"
L["Copy issue link"] = "Copiar enlace de la incidencia"
L["Copy report"] = "Copiar informe"
L["Debug log is already on and pinned for this character."] =
	"El registro de depuración ya está activado y fijado para este personaje."
L["Debug log is off and unpinned."] = "El registro de depuración está desactivado y sin fijar."
L["Debug log is off for this session; it is still pinned."] =
	"El registro de depuración está desactivado para esta sesión; sigue fijado."
L["Debug log is off."] = "El registro de depuración está desactivado."
L["Debug log is on and pinned for this character."] =
	"El registro de depuración está activado y fijado para este personaje."
L["Debug log is on for this session."] = "El registro de depuración está activado para esta sesión."
L["Feature request"] = "Solicitud de función"
L["Feature request: "] = "Solicitud de función: "
L["ForeverCore"] = "ForeverCore"
L["Forever addons"] = "Addons Forever"
L["Hide this section"] = "Hide this section"
L["Inspired by"] = "Inspirado por"
L["Lock the tracker"] = "Bloquear el rastreador"
L["No addon has attached its log yet."] = "Ningún addon ha adjuntado su registro todavía."
L["No one is listed yet."] = "Todavía no hay nadie en la lista."
L["On"] = "Activado"
L["Players"] = "Jugadores"
L["Report a bug or request a feature"] = "Informar de un error o pedir una función"
L["Thanks"] = "Gracias"
L["Thanks to %s"] = "Gracias a %s"
L["The link is selected. Press Ctrl+C (Cmd+C on a Mac), then paste into a browser; GitHub opens a filled-in issue."] =
	"El enlace está seleccionado. Presiona Ctrl+C (Cmd+C en Mac) y pégalo en un navegador; GitHub abrirá un reporte ya rellenado."
L["The players who helped each Forever addon."] = "Los jugadores que ayudaron a cada complemento Forever."
L["The text is selected. Press Ctrl+C (Cmd+C on a Mac) to copy it, then paste it into your bug report."] =
	"El texto está seleccionado. Pulsa Ctrl+C (Cmd+C en Mac) para copiarlo y pégalo en tu informe de error."
L["Title"] = "Título"
L["Tracker background"] = "Fondo del rastreador"
L["Tracker position"] = "Posición del rastreador"
L["Under the quest tracker"] = "Debajo del rastreador de misiones"
L["Left of the quest tracker"] = "A la izquierda del rastreador de misiones"
L["Always stay under the quest tracker"] = "Permanecer siempre debajo del rastreador de misiones" -- mt
L["Attach to quest tracker"] = "Anclar al rastreador de misiones" -- mt
L["The shared Forever tracker sits under the quest tracker when this is on, and left of it when it is off. Every Forever addon shows this same setting."] =
	"El rastreador compartido de Forever se coloca debajo del rastreador de misiones cuando está activado y a su izquierda cuando está desactivado. Todos los addons Forever muestran este mismo ajuste." -- mt
L["Tracker"] = "Rastreador"
L["Click to %s"] = "Haz clic para %s"
L["Right-click for options"] = "Haz clic derecho para ver las opciones"
L["Unavailable in combat"] = "No disponible en combate"
L["Usage: /forever debug, /forever debug on, /forever debug off, /forever debug pin, /forever debug show"] =
	"Uso: /forever debug, /forever debug on, /forever debug off, /forever debug pin, /forever debug show"
L["What happened, or what you would like"] = "Qué pasó o qué te gustaría"

L["1 ms"] = "1 ms"
L["5 ms"] = "5 ms"
L["10 ms"] = "10 ms"
L["50 ms"] = "50 ms"
L["100 ms"] = "100 ms"
L["Addon"] = "Addon"
L["Application"] = "Aplicación"
L["Last"] = "Última"
L["Memory KB"] = "Memoria KB"
L["Memory: not available on this client."] = "Memoria: no disponible en este cliente."
L["Peak"] = "Máximo"
L["Recent"] = "Reciente"
L["Session"] = "Sesión"
L["Performance (read when this window opened):"] = "Rendimiento (leído al abrir esta ventana):"
L["Performance: not available on this client."] = "Rendimiento: no disponible en este cliente."
L["Performance: the client's add-on profiler is off."] =
	"Rendimiento: el generador de perfiles de complementos del cliente está desactivado."
L["%d more rows not shown."] = "%d filas más sin mostrar."
L["Debug capture is on: /forever debug off stops it."] =
	"La captura de depuración está activa: /forever debug off la detiene."
L["Debug capture is on. Attach the files in the client's Logs folder to your report. Turn it off with /forever debug off."] =
	"La captura de depuración está activada. Adjunta a tu informe los archivos de la carpeta Logs del cliente. Desactívala con /forever debug off."
L["Debug capture is on. The client's logs are in its Logs folder; turn it off with /forever debug off."] =
	"La captura de depuración está activada. Los registros del cliente están en su carpeta Logs; desactívala con /forever debug off."
L["Debug capture is off and the client's settings are back; the debug log is off and unpinned."] =
	"La captura de depuración está desactivada y la configuración del cliente ha vuelto; el registro de depuración está desactivado y sin fijar."
L["Debug capture could not start because ForeverCore has not finished loading."] =
	"La captura de depuración no pudo iniciarse porque ForeverCore aún no ha terminado de cargarse."
L["%s: the installed ForeverCore is another addon (%s). Remove it and install ForeverCore from CurseForge."] =
	"%s: El ForeverCore instalado es otro addon (%s). Elimínalo e instala ForeverCore desde CurseForge." -- mt
L["%s needs ForeverCore. Install it from CurseForge, or choose Reinstall on ForeverCore in the CurseForge app."] =
	"%s necesita ForeverCore. Instálalo desde CurseForge o elige Reinstalar en ForeverCore en la aplicación de CurseForge." -- mt
L["%s: ForeverCore is turned off. Enable it in the AddOns list to fix this."] =
	"%s: ForeverCore está desactivado. Actívalo en la lista de addons para solucionarlo." -- mt
L["Quests"] = "Misiones"

L["ForeverCore startup report"] = "Informe de inicio de ForeverCore" -- mt
L["Core: %s; API %s"] = "Core: %s; API %s" -- mt
L["Runtime: %s copy %s"] = "Ejecución: %s, copia %s" -- mt
L["Runtime error: %s"] = "Error de ejecución: %s" -- mt
L["Standalone runtime"] = "Ejecución independiente" -- mt
L["Core copies:"] = "Copias de Core:" -- mt
L["Rejected"] = "Rechazada" -- mt
L["Sealed"] = "Completa" -- mt
L["Unsealed"] = "Incompleta" -- mt
L["%s: build %s, %s"] = "%s: compilación %s, %s" -- mt
L['No installed Forever addon named "%s".'] = 'No hay ningún addon Forever instalado llamado "%s".' -- mt
L["No installed Forever addons found."] = "No se encontraron addons Forever instalados." -- mt
L["Enable ForeverCore or a Forever addon in AddOns if /fcore is unavailable, then /reload and read Lua errors."] =
	"Si /fcore no es un comando, abre AddOns, activa ForeverCore o un addon Forever y lee el primer error de Lua tras /reload." -- mt
L["Installed Forever addons:"] = "Addons Forever instalados:" -- mt
L["Registered"] = "Registrado" -- mt
L["Loaded but not registered"] = "Cargado pero no registrado" -- mt
L["Not loaded"] = "No cargado" -- mt
L["Load: %s; enabled: %s; core pin: %s"] = "Cargado: %s; activado: %s; versión de Core: %s" -- mt
L["Requires: %s; optional: %s"] = "Requiere: %s; opcional: %s" -- mt
L["Loadable: %s; reason: %s"] = "Se puede cargar: %s; motivo: %s" -- mt
L["First error: %s"] = "Primer error: %s" -- mt
L["No error captured. Use /console scriptErrors 1, then /reload and read the first error naming %s."] =
	"No se capturó ningún error. Activa los errores de Lua con /console scriptErrors 1, usa /reload y lee el primer error que mencione %s." -- mt
L["Callback error: %s"] = "Error de callback: %s" -- mt
L["Login error: %s"] = "Error de inicio de sesión: %s" -- mt
L["Warning: %s"] = "Advertencia: %s" -- mt
L["Copy %s: %s"] = "Copia %s: %s" -- mt

L["Drag to move the tabs."] = "Arrastra para mover las pestañas."
L["Reset tab position"] = "Restablecer la posición de las pestañas"

L["ForeverCore no longer has its own quest list. It never hides or moves the game's or Questie's quest tracker. Each addon's %s setting only places the Forever column."] =
	"ForeverCore ya no tiene su propia lista de misiones. Nunca oculta ni mueve el rastreador de misiones del juego ni el de Questie. La opción «%s» de cada addon solo coloca la columna de Forever."
L["Usage: /fcore report, /fcore debug, /fcore tracker"] = "Uso: /fcore report, /fcore debug, /fcore tracker"

L["Performance: work ForeverCore ran for each addon:"] =
	"Rendimiento: trabajo que ForeverCore ejecutó para cada addon:"
L["%s: startup %s ms in %s calls; tracker %s ms total, %s ms peak in %s updates"] =
	"%s: inicio %s ms en %s llamadas; rastreador %s ms en total, pico %s ms en %s actualizaciones"



end
FT.embedded.SkillUpForever:Add("ForeverCore", Component, "Locales/esMX.lua")
