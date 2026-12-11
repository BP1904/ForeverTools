-- Embedded original; license and changes: ../NOTICE.txt
local _, FT = ...
local function Component(...)
-- Machine translated (2026-10-22); corrections welcome: https://github.com/cjber/forever-core/issues/new?template=translation.yml
local _, ns = ...
if GetLocale() ~= "ptBR" then
	return
end
local L = ns.L

L["%s (%s)"] = "%s (%s)"
L["%s and %s"] = "%s e %s"
L["%s, %s and %s"] = "%s, %s e %s"
L["%s, %s, %s and %d more"] = "%s, %s, %s e mais %d"
L["+%d more"] = "+%d mais"
L["%d contributions"] = "%d contribuições" -- mt
L[", "] = ", "
L["%s (last %d):"] = "%s (últimas %d):"
L["%s: no lines yet."] = "%s: ainda não há linhas."
L["All addons"] = "Todos os addons"
L["Bug"] = "Erro"
L["Bug: "] = "Erro: "
L["Close"] = "Fechar"
L["Copy issue link"] = "Copiar link da issue"
L["Copy report"] = "Copiar relatório"
L["Debug log is already on and pinned for this character."] =
	"O registro de depuração já está ativado e fixado para este personagem."
L["Debug log is off and unpinned."] = "O registro de depuração está desativado e desafixado."
L["Debug log is off for this session; it is still pinned."] =
	"O registro de depuração está desativado para esta sessão; ele continua fixado."
L["Debug log is off."] = "O registro de depuração está desativado."
L["Debug log is on and pinned for this character."] =
	"O registro de depuração está ativado e fixado para este personagem."
L["Debug log is on for this session."] = "O registro de depuração está ativado para esta sessão."
L["Feature request"] = "Sugestão de recurso"
L["Feature request: "] = "Sugestão de recurso: "
L["ForeverCore"] = "ForeverCore"
L["Forever addons"] = "AddOns Forever"
L["Hide this section"] = "Hide this section"
L["Inspired by"] = "Inspirado por"
L["Lock the tracker"] = "Travar o rastreador"
L["No addon has attached its log yet."] = "Nenhum addon anexou seu registro ainda."
L["No one is listed yet."] = "Ninguém está listado ainda."
L["On"] = "Ativado"
L["Players"] = "Jogadores"
L["Report a bug or request a feature"] = "Relatar um erro ou pedir um recurso"
L["Thanks"] = "Agradecimentos"
L["Thanks to %s"] = "Agradecimentos a %s"
L["The link is selected. Press Ctrl+C (Cmd+C on a Mac), then paste into a browser; GitHub opens a filled-in issue."] =
	"O link está selecionado. Pressione Ctrl+C (Cmd+C no Mac) e cole em um navegador; o GitHub abre uma issue já preenchida."
L["The players who helped each Forever addon."] = "Os jogadores que ajudaram cada addon Forever."
L["The text is selected. Press Ctrl+C (Cmd+C on a Mac) to copy it, then paste it into your bug report."] =
	"O texto está selecionado. Pressione Ctrl+C (Cmd+C no Mac) para copiar e cole no seu relatório de erro."
L["Title"] = "Título"
L["Tracker background"] = "Fundo do rastreador"
L["Tracker position"] = "Posição do rastreador"
L["Under the quest tracker"] = "Abaixo do rastreador de missões"
L["Left of the quest tracker"] = "À esquerda do rastreador de missões"
L["Always stay under the quest tracker"] = "Sempre ficar abaixo do rastreador de missões" -- mt
L["Attach to quest tracker"] = "Fixar no rastreador de missões" -- mt
L["The shared Forever tracker sits under the quest tracker when this is on, and left of it when it is off. Every Forever addon shows this same setting."] =
	"O rastreador compartilhado do Forever fica abaixo do rastreador de missões quando ativado e à esquerda dele quando desativado. Todos os addons Forever mostram esta mesma opção." -- mt
L["Tracker"] = "Rastreador"
L["Click to %s"] = "Clique para %s"
L["Right-click for options"] = "Clique com o botão direito para ver opções"
L["Unavailable in combat"] = "Indisponível em combate"
L["Usage: /forever debug, /forever debug on, /forever debug off, /forever debug pin, /forever debug show"] =
	"Uso: /forever debug, /forever debug on, /forever debug off, /forever debug pin, /forever debug show"
L["What happened, or what you would like"] = "O que aconteceu, ou o que você gostaria"

L["1 ms"] = "1 ms"
L["5 ms"] = "5 ms"
L["10 ms"] = "10 ms"
L["50 ms"] = "50 ms"
L["100 ms"] = "100 ms"
L["Addon"] = "Addon"
L["Application"] = "Aplicativo"
L["Last"] = "Última"
L["Memory KB"] = "Memória KB"
L["Memory: not available on this client."] = "Memória: não disponível neste cliente."
L["Peak"] = "Pico"
L["Recent"] = "Recente"
L["Session"] = "Sessão"
L["Performance (read when this window opened):"] = "Desempenho (lido ao abrir esta janela):"
L["Performance: not available on this client."] = "Desempenho: não disponível neste cliente."
L["Performance: the client's add-on profiler is off."] =
	"Desempenho: o criador de perfil de addons do cliente está desativado."
L["%d more rows not shown."] = "%d linhas a mais não exibidas."
L["Debug capture is on: /forever debug off stops it."] =
	"A captura de depuração está ativa: /forever debug off a interrompe."
L["Debug capture is on. Attach the files in the client's Logs folder to your report. Turn it off with /forever debug off."] =
	"A captura de depuração está ativada. Anexe ao seu relatório os arquivos da pasta Logs do cliente. Desative-a com /forever debug off."
L["Debug capture is on. The client's logs are in its Logs folder; turn it off with /forever debug off."] =
	"A captura de depuração está ativada. Os registros do cliente estão na pasta Logs; desative-a com /forever debug off."
L["Debug capture is off and the client's settings are back; the debug log is off and unpinned."] =
	"A captura de depuração está desativada e as configurações do cliente voltaram; o registro de depuração está desativado e não está fixado."
L["Debug capture could not start because ForeverCore has not finished loading."] =
	"A captura de depuração não pôde iniciar porque o ForeverCore ainda não terminou de carregar."
L["%s: the installed ForeverCore is another addon (%s). Remove it and install ForeverCore from CurseForge."] =
	"%s: o ForeverCore instalado é outro addon (%s). Remova-o e instale o ForeverCore pelo CurseForge." -- mt
L["%s needs ForeverCore. Install it from CurseForge, or choose Reinstall on ForeverCore in the CurseForge app."] =
	"%s precisa do ForeverCore. Instale-o pelo CurseForge ou escolha Reinstalar em ForeverCore no aplicativo do CurseForge." -- mt
L["%s: ForeverCore is turned off. Enable it in the AddOns list to fix this."] =
	"%s: o ForeverCore está desativado. Ative-o na lista de addons para corrigir isto." -- mt
L["Quests"] = "Missões"

L["ForeverCore startup report"] = "Relatório de inicialização do ForeverCore" -- mt
L["Core: %s; API %s"] = "Core: %s; API %s" -- mt
L["Runtime: %s copy %s"] = "Execução: %s, cópia %s" -- mt
L["Runtime error: %s"] = "Erro de execução: %s" -- mt
L["Standalone runtime"] = "Execução independente" -- mt
L["Core copies:"] = "Cópias do Core:" -- mt
L["Rejected"] = "Rejeitada" -- mt
L["Sealed"] = "Completa" -- mt
L["Unsealed"] = "Incompleta" -- mt
L["%s: build %s, %s"] = "%s: compilação %s, %s" -- mt
L['No installed Forever addon named "%s".'] = 'Nenhum addon Forever instalado chamado "%s".' -- mt
L["No installed Forever addons found."] = "Nenhum addon Forever instalado foi encontrado." -- mt
L["Enable ForeverCore or a Forever addon in AddOns if /fcore is unavailable, then /reload and read Lua errors."] =
	"Se /fcore não for um comando, abra AddOns, ative ForeverCore ou um addon Forever e leia o primeiro erro Lua após /reload." -- mt
L["Installed Forever addons:"] = "Addons Forever instalados:" -- mt
L["Registered"] = "Registrado" -- mt
L["Loaded but not registered"] = "Carregado, mas não registrado" -- mt
L["Not loaded"] = "Não carregado" -- mt
L["Load: %s; enabled: %s; core pin: %s"] = "Carregado: %s; ativado: %s; versão do Core: %s" -- mt
L["Requires: %s; optional: %s"] = "Requer: %s; opcional: %s" -- mt
L["Loadable: %s; reason: %s"] = "Pode carregar: %s; motivo: %s" -- mt
L["First error: %s"] = "Primeiro erro: %s" -- mt
L["No error captured. Use /console scriptErrors 1, then /reload and read the first error naming %s."] =
	"Nenhum erro capturado. Ative os erros Lua com /console scriptErrors 1, use /reload e leia o primeiro erro que mencionar %s." -- mt
L["Callback error: %s"] = "Erro de callback: %s" -- mt
L["Login error: %s"] = "Erro de login: %s" -- mt
L["Warning: %s"] = "Aviso: %s" -- mt
L["Copy %s: %s"] = "Cópia %s: %s" -- mt

L["Drag to move the tabs."] = "Arraste para mover as abas."
L["Reset tab position"] = "Redefinir a posição das abas"

L["ForeverCore no longer has its own quest list. It never hides or moves the game's or Questie's quest tracker. Each addon's %s setting only places the Forever column."] =
	"O ForeverCore não tem mais uma lista de missões própria. Ele nunca oculta nem move o rastreador de missões do jogo ou do Questie. A opção “%s” de cada addon só posiciona a coluna do Forever."
L["Usage: /fcore report, /fcore debug, /fcore tracker"] = "Uso: /fcore report, /fcore debug, /fcore tracker"

L["Performance: work ForeverCore ran for each addon:"] =
	"Desempenho: trabalho que o ForeverCore executou para cada addon:"
L["%s: startup %s ms in %s calls; tracker %s ms total, %s ms peak in %s updates"] =
	"%s: inicialização %s ms em %s chamadas; rastreador %s ms no total, pico de %s ms em %s atualizações"



end
FT.embedded.SkillUpForever:Add("ForeverCore", Component, "Locales/ptBR.lua")
