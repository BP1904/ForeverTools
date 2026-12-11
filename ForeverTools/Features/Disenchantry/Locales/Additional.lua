-- Embedded from Disenchantry 1.3.7 (MIT); see LICENSE.txt and NOTICE.txt.
local _, FT = ...
local GetLocale = GetLocale or function() return "deDE" end
local function LoadComponent(...)
-- Columns: French, Spanish (Spain/Latin America), Italian, Portuguese,
-- Korean, Simplified Chinese, Traditional Chinese. Keep format tokens intact.
local _, ns = ...
local languages = {"frFR", "esES", "itIT", "ptBR", "koKR", "zhCN", "zhTW"}
ns.LocaleCatalog = ns.LocaleCatalog or {}
for _, locale in ipairs(languages) do ns.LocaleCatalog[locale] = {} end
local function rows(block, locales)
    locales = locales or languages
    for _, locale in ipairs(locales) do ns.LocaleCatalog[locale] = ns.LocaleCatalog[locale] or {} end
    for row in block:gmatch("[^\r\n]+") do
        local fields = {}
        for field in (row .. "|"):gmatch("(.-)|") do fields[#fields + 1] = field end
        assert(#fields == #locales + 1, "Invalid locale row: " .. fields[1])
        for index, locale in ipairs(locales) do
            ns.LocaleCatalog[locale][fields[1]] = fields[index + 1]:gsub("\\n", "\n")
        end
    end
end
rows([=[
AUCTIONATOR_SOURCE|Source de prix Auctionator|Fuente de precios de Auctionator|Fonte prezzi Auctionator|Fonte de preços do Auctionator|Auctionator 가격 출처|Auctionator价格来源|Auctionator價格來源
AUCTIONATOR_LAST|Dernier prix relevé|Último precio registrado|Ultimo prezzo rilevato|Último preço registrado|마지막 확인 가격|最近记录价格|最近記錄價格
AUCTIONATOR_AVERAGE|Moyenne (%d jours)|Media (%d días)|Media (%d giorni)|Média (%d dias)|평균 (%d일)|平均价格（%d天）|平均價格（%d天）
AUCTIONATOR_SOURCE_HINT|La moyenne utilise la période définie dans Auctionator. Sans historique, le prix est inconnu. TSM reste prioritaire.|La media usa el período de Auctionator. Sin historial, el precio es desconocido. TSM tiene prioridad.|La media usa il periodo di Auctionator. Senza storico, il prezzo è sconosciuto. TSM ha la priorità.|A média usa o período do Auctionator. Sem histórico, o preço é desconhecido. TSM tem prioridade.|평균은 Auctionator에 설정된 기간을 사용합니다. 기록이 없으면 가격을 알 수 없습니다. TSM이 우선합니다.|平均价格使用Auctionator设置的时间范围。无历史记录时价格未知。TSM优先。|平均價格使用Auctionator設定的時間範圍。無歷史記錄時價格未知。TSM優先。
SHOW_DE_MATERIALS|Afficher les matériaux possibles|Mostrar materiales posibles|Mostra materiali possibili|Mostrar materiais possíveis|획득 가능한 재료 표시|显示可能获得的材料|顯示可能獲得的材料
SHOW_DE_CHANCES|Afficher les probabilités (%)|Mostrar probabilidades (%)|Mostra probabilità (%)|Mostrar probabilidades (%)|획득 확률 표시 (%)|显示获得几率（%）|顯示獲得機率（%）
SHOW_DE_VALUE|Afficher la valeur de désenchantement estimée|Mostrar valor de desencantamiento estimado|Mostra valore stimato del disincantamento|Mostrar valor estimado de desencantamento|마력 추출 예상 가치 표시|显示预计分解价值|顯示預計分解價值
DE_MATERIALS|Matériaux possibles|Materiales posibles|Materiali possibili|Materiais possíveis|획득 가능한 재료|可能获得的材料|可能獲得的材料
HIDE_MATERIALS|Masquer|Ocultar|Nascondi|Ocultar|숨기기|隐藏|隱藏
SHOW_MATERIALS|Afficher|Mostrar|Mostra|Mostrar|표시|显示|顯示
TOGGLE_MATERIALS_HINT|Afficher ou masquer les matériaux et probabilités dans les deux vues et les infobulles|Mostrar u ocultar materiales y probabilidades en ambas vistas y descripciones|Mostra o nascondi materiali e probabilità in entrambe le viste e nelle descrizioni|Mostrar ou ocultar materiais e probabilidades nas duas visualizações e dicas|두 보기와 아이템 툴팁에서 재료와 확률 표시 또는 숨기기|在两种视图和物品提示中显示或隐藏材料及几率|在兩種檢視和物品提示中顯示或隱藏材料及機率
PREVIOUS_ITEM|Objet précédent|Objeto anterior|Oggetto precedente|Item anterior|이전 아이템|上一个物品|上一個物品
NEXT_ITEM|Objet suivant|Objeto siguiente|Oggetto successivo|Próximo item|다음 아이템|下一个物品|下一個物品
ADDED_AUTO|Cet objet ne peut pas être désenchanté : ajouté aux exclusions|No se puede desencantar el objeto: añadido a exclusiones|L'oggetto non può essere disincantato: aggiunto alle esclusioni|O item não pode ser desencantado: adicionado às exclusões|마력 추출할 수 없는 아이템입니다. 제외 목록에 추가했습니다.|该物品无法分解，已加入排除列表|此物品無法分解，已加入排除清單
ADDED_MANUAL|Objet ajouté aux exclusions|Objeto añadido a exclusiones|Oggetto aggiunto alle esclusioni|Item adicionado às exclusões|제외 목록에 아이템을 추가했습니다.|物品已加入排除列表|物品已加入排除清單
BLACKLIST_CLEARED|Exclusions effacées.|Exclusiones borradas.|Esclusioni cancellate.|Exclusões limpas.|제외 목록을 비웠습니다.|排除列表已清空。|排除清單已清空。
BLACKLIST_EMPTY|Aucune exclusion.|No hay exclusiones.|Nessuna esclusione.|Nenhuma exclusão.|제외 목록이 비어 있습니다.|排除列表为空。|排除清單為空。
BLACKLIST_ITEM_BUTTON|Exclure|Excluir|Escludi|Excluir|제외|排除|排除
BLACKLIST_SUBTITLE|Retirez ici des objets des exclusions|Quita objetos de las exclusiones aquí|Rimuovi qui gli oggetti dalle esclusioni|Remova itens das exclusões aqui|여기에서 제외한 아이템을 목록으로 되돌릴 수 있습니다|在此将排除的物品恢复到列表|在此將排除的物品恢復至清單
BLACKLIST_TITLE|Exclusions|Exclusiones|Esclusioni|Exclusões|제외 목록|排除列表|排除清單
CHECK_ALL_OK|Vérifications réussies. /ed copy ouvre un rapport à copier.|Comprobaciones correctas. /ed copy abre un informe para copiar.|Controlli superati. /ed copy apre un rapporto da copiare.|Verificações concluídas. /ed copy abre um relatório para copiar.|모든 검사를 통과했습니다. /ed copy로 복사 가능한 보고서를 엽니다.|检查全部通过。输入/ed copy打开可复制的报告。|檢查全部通過。輸入/ed copy開啟可複製的報告。
CHECK_COPY_HINT|Ctrl+A pour tout sélectionner, Ctrl+C pour copier, puis collez dans votre rapport de bug.|Ctrl+A para seleccionar todo, Ctrl+C para copiar y pegar en tu informe de error.|Ctrl+A per selezionare tutto, Ctrl+C per copiare e incollare nella segnalazione.|Ctrl+A para selecionar tudo, Ctrl+C para copiar e colar no relatório de erro.|Ctrl+A로 모두 선택하고 Ctrl+C로 복사한 뒤 오류 보고서에 붙여 넣으세요.|Ctrl+A全选，Ctrl+C复制，然后粘贴到错误报告中。|Ctrl+A全選，Ctrl+C複製，然後貼到錯誤報告中。
CHECK_TITLE|Diagnostic|Diagnóstico|Diagnostica|Diagnóstico|진단|诊断|診斷
CLEAR_ALL|Tout effacer|Borrar todo|Cancella tutto|Limpar tudo|모두 지우기|全部清除|全部清除
CLEAR_SELECTION|Désélectionner|Deseleccionar|Deseleziona|Desmarcar|선택 해제|取消选择|取消選取
COMPACT_BLACKLIST_HINT|Clic droit : exclure cet objet|Clic derecho: excluir este objeto|Clic destro: escludi questo oggetto|Clique direito: excluir este item|우클릭: 이 아이템 제외|右键：排除此物品|右鍵：排除此物品
COMPACT_BLACKLIST_HINT_MILLING|Clic droit : exclure cette plante|Clic derecho: excluir esta hierba|Clic destro: escludi questa erba|Clique direito: excluir esta erva|우클릭: 이 약초 제외|右键：排除此草药|右鍵：排除此草藥
COMPACT_BLACKLIST_HINT_PROSPECTING|Clic droit : exclure ce minerai|Clic derecho: excluir este mineral|Clic destro: escludi questo minerale|Clique direito: excluir este minério|우클릭: 이 광석 제외|右键：排除此矿石|右鍵：排除此礦石
COMPACT_BUTTON|Compact|Compacto|Compatto|Compacto|간략히|紧凑|精簡
COMPACT_EMPTY|Rien à désenchanter|Nada que desencantar|Nulla da disincantare|Nada para desencantar|마력 추출할 아이템 없음|没有可分解的物品|沒有可分解的物品
COMPACT_EMPTY_MILLING|Rien à moudre|Nada que moler|Nulla da macinare|Nada para triturar|제분할 약초 없음|没有可研磨的草药|沒有可研磨的草藥
COMPACT_EMPTY_PROSPECTING|Rien à prospecter|Nada que prospectar|Nulla da prospettare|Nada para prospectar|보석 추출할 광석 없음|没有可选矿的矿石|沒有可勘探的礦石
COMPACT_QUEUE|En attente : %d|En cola: %d|In coda: %d|Na fila: %d|대기열: %d|队列：%d|佇列：%d
COMPACT_QUEUE_MILLING|À moudre : %d|Para moler: %d|Da macinare: %d|Para triturar: %d|제분 대기: %d|待研磨：%d|待研磨：%d
COMPACT_QUEUE_PROSPECTING|À prospecter : %d|Para prospectar: %d|Da prospettare: %d|Para prospectar: %d|보석 추출 대기: %d|待选矿：%d|待勘探：%d
COMPACT_SKIPPED_MANY|%d objets de valeur ignorés|%d objetos valiosos omitidos|%d oggetti di valore saltati|%d itens valiosos ignorados|고가 아이템 %d개 건너뜀|已跳过%d件高价值物品|已略過%d件高價值物品
COMPACT_SKIPPED_ONE|1 objet de valeur ignoré|1 objeto valioso omitido|1 oggetto di valore saltato|1 item valioso ignorado|고가 아이템 1개 건너뜀|已跳过1件高价值物品|已略過1件高價值物品
DELETE|Retirer|Quitar|Rimuovi|Remover|제거|移除|移除
DE_EXPECTED_VALUE|Valeur de désenchantement estimée|Valor de desencantamiento estimado|Valore stimato del disincantamento|Valor estimado de desencantamento|마력 추출 예상 가치|预计分解价值|預計分解價值
DE_RESULTS|Matériaux possibles (probabilités estimées)|Materiales posibles (probabilidades estimadas)|Materiali possibili (probabilità stimate)|Materiais possíveis (probabilidades estimadas)|획득 가능한 재료 (예상 확률)|可能获得的材料（估计几率）|可能獲得的材料（估計機率）
DE_UNKNOWN|Aucune donnée|Sin datos|Nessun dato|Sem dados|데이터 없음|无数据|無資料
DE_BASELINE_VALUE|Valeur de désenchantement approximative|Valor de desencantamiento aproximado|Valore approssimativo del disincantamento|Valor aproximado de desencantamento|마력 추출 대략적 가치|大致分解价值|大致分解價值
DE_RETAIL_ESTIMATE|Estimation de base, hors compétence et spécialisation. R = rang du composant.|Estimación base sin habilidad ni especialización. R = rango del componente.|Stima base senza abilità e specializzazione. R = grado del reagente.|Estimativa básica sem perícia e especialização. R = grau do reagente.|기술과 전문화를 반영하지 않은 기본 추정치입니다. R = 재료 등급.|基础估值，不含技能和专精影响。R＝材料品质等级。|基礎估值，不含技能和專精影響。R＝材料品質等級。
DISENCHANT|Désenchanter|Desencantar|Disincanta|Desencantar|마력 추출|分解|分解
DISENCHANT_COUNT|Désenchanter (%d)|Desencantar (%d)|Disincanta (%d)|Desencantar (%d)|마력 추출 (%d)|分解（%d）|分解（%d）
FOUND_COUNT|Trouvés : %d|Encontrados: %d|Trovati: %d|Encontrados: %d|발견: %d|找到：%d|找到：%d
FULL_BUTTON|Complet|Completo|Completo|Completo|전체|完整|完整
]=])
rows([=[
HELP_CHECK|lancer le diagnostic|ejecutar el diagnóstico|avvia la diagnostica|executar diagnóstico|진단 실행|运行诊断|執行診斷
HELP_CLEARBLACKLIST|effacer les exclusions du mode actuel|borrar exclusiones del modo actual|cancella le esclusioni della modalità attuale|limpar exclusões do modo atual|현재 모드의 제외 목록 비우기|清空当前模式的排除列表|清空目前模式的排除清單
HELP_COMPACT|afficher/masquer la barre compacte|mostrar/ocultar barra compacta|mostra/nascondi la barra compatta|mostrar/ocultar barra compacta|간략 막대 표시/숨기기|显示/隐藏紧凑栏|顯示/隱藏精簡列
HELP_COPY|ouvrir un rapport de diagnostic à copier|abrir informe de diagnóstico para copiar|apri un rapporto diagnostico da copiare|abrir relatório de diagnóstico para copiar|복사 가능한 진단 보고서 열기|打开可复制的诊断报告|開啟可複製的診斷報告
HELP_HEADER|Disenchantry — commandes :|Disenchantry — comandos:|Disenchantry — comandi:|Disenchantry — comandos:|Disenchantry — 명령어:|Disenchantry — 命令：|Disenchantry — 指令：
HELP_MINIMAP|afficher/masquer/réinitialiser le bouton de minicarte|mostrar/ocultar/restablecer botón del minimapa|mostra/nascondi/ripristina il pulsante della minimappa|mostrar/ocultar/redefinir botão do minimapa|미니맵 버튼 표시/숨기기/초기화|显示/隐藏/重置小地图按钮|顯示/隱藏/重設小地圖按鈕
HELP_OPTIONS|ouvrir les paramètres|abrir ajustes|apri le impostazioni|abrir configurações|설정 열기|打开设置|開啟設定
HELP_REFRESH|actualiser le contenu des sacs|volver a escanear las bolsas|riesamina le borse|examinar bolsas novamente|가방 다시 검색|重新扫描背包|重新掃描背包
HELP_TOGGLE|ouvrir/fermer la fenêtre|abrir/cerrar ventana|apri/chiudi la finestra|abrir/fechar janela|창 열기/닫기|打开/关闭窗口|開啟/關閉視窗
HOTKEY_CLEAR|Effacer|Borrar|Cancella|Limpar|지우기|清除|清除
HOTKEY_HINT|Traite un objet en attente lorsque la fenêtre est ouverte en mode désenchantement. Remplace alors l'action de la touche. Ctrl/Alt/Maj acceptés. Enregistrement automatique.|Procesa un objeto de la cola con la ventana abierta en modo desencantamiento. Sustituye la acción de la tecla mientras está abierta. Admite Ctrl/Alt/Mayús. Se guarda automáticamente.|Elabora un oggetto in coda mentre la finestra è aperta in modalità disincantamento. Sostituisce temporaneamente l'azione del tasto. Supporta Ctrl/Alt/Maiusc. Salvataggio automatico.|Processa um item da fila com a janela aberta no modo desencantamento. Substitui a ação da tecla enquanto aberta. Aceita Ctrl/Alt/Shift. Salvo automaticamente.|마력 추출 모드의 창이 열려 있을 때 대기열 아이템 하나를 처리합니다. 창이 열린 동안 기존 키 동작을 대체합니다. Ctrl/Alt/Shift 지원. 자동 저장됩니다.|分解模式窗口打开时，处理队列中的一件物品，并暂时覆盖按键原有功能。支持Ctrl/Alt/Shift。自动保存。|分解模式視窗開啟時，處理佇列中的一件物品，並暫時取代按鍵原有功能。支援Ctrl/Alt/Shift。自動儲存。
HOTKEY_PRESS|Appuyez sur une touche (Échap : annuler)|Pulsa una tecla (Esc cancela)|Premi un tasto (Esc annulla)|Pressione uma tecla (Esc cancela)|키를 누르세요 (Esc 취소)|请按键（Esc取消）|請按鍵（Esc取消）
HOTKEY_SET|Cliquer pour assigner|Clic para asignar|Clic per assegnare|Clique para atribuir|클릭하여 지정|点击绑定|點擊綁定
HOTKEY_TITLE|Raccourci de désenchantement|Tecla de desencantamiento|Tasto di disincantamento|Tecla de desencantamento|마력 추출 단축키|分解快捷键|分解快捷鍵
ILVL_BELOW|File auto : niveau inférieur à :|Encolar solo objetos de nivel inferior a:|Accoda solo oggetti di livello inferiore a:|Enfileirar apenas itens abaixo do nível:|자동 대기열 아이템 레벨 상한:|仅自动加入低于此等级的物品：|僅自動加入低於此等級的物品：
ILVL_CAP_EMPTY|Protection par niveau active, mais aucun niveau défini ! Saisissez un niveau ou désactivez la protection.|¡Protección por nivel activa sin límite definido! Introduce un nivel o desactívala.|Protezione per livello attiva, ma nessun livello impostato! Inserisci un livello o disattivala.|Proteção por nível ativa, mas sem nível definido! Digite um nível ou desative-a.|아이템 레벨 보호가 켜져 있지만 레벨이 설정되지 않았습니다. 레벨을 입력하거나 보호를 끄세요.|已启用物品等级保护，但未设置等级！请输入等级或关闭保护。|已啟用物品等級保護，但未設定等級！請輸入等級或關閉保護。
ILVL_HINT|Suggestion : le niveau le plus bas de votre équipement. Ce n'est qu'un repère. Les objets protégés peuvent être sélectionnés manuellement.|Sugerencia: el nivel más bajo de tu equipo. Es solo una referencia. Los objetos protegidos se pueden seleccionar manualmente.|Suggerimento: il livello più basso dell'equipaggiamento indossato. È solo un riferimento. Puoi selezionare manualmente gli oggetti protetti.|Sugestão: o menor nível do equipamento vestido. É apenas uma referência. Itens protegidos podem ser selecionados manualmente.|제안값은 착용 중인 장비의 최저 레벨이며 참고용입니다. 보호된 아이템도 수동으로 선택할 수 있습니다.|建议值为已装备物品中的最低等级，仅供参考。受保护物品仍可手动选择。|建議值為已裝備物品中的最低等級，僅供參考。受保護物品仍可手動選取。
ILVL_PROTECT|Protection par niveau dans la file auto|Protección por nivel en cola automática|Protezione per livello nella coda automatica|Proteção por nível na fila automática|자동 대기열 아이템 레벨 보호|自动队列物品等级保护|自動佇列物品等級保護
ILVL_SUGGEST|Suggérer|Sugerir|Suggerisci|Sugerir|추천|建议|建議
LANGUAGE|Langue de l'addon|Idioma del addon|Lingua dell'addon|Idioma do addon|애드온 언어|插件语言|插件語言
LANGUAGE_APPLY|Appliquer et recharger|Aplicar y recargar|Applica e ricarica|Aplicar e recarregar|적용 후 재시작|应用并重载|套用並重載
LANGUAGE_AUTO|Automatique|Automático|Automatico|Automático|자동|自动|自動
LANGUAGE_HINT|L'addon utilise automatiquement la langue actuelle du client de jeu.|El addon usa automáticamente el idioma actual del cliente del juego.|L'addon usa automaticamente la lingua attuale del client di gioco.|O addon usa automaticamente o idioma atual do cliente do jogo.|애드온은 현재 게임 클라이언트 언어를 자동으로 사용합니다.|插件自动使用当前游戏客户端的语言。|插件自動使用目前遊戲客戶端的語言。
LIST_REFRESHED|Liste actualisée.|Lista actualizada.|Elenco aggiornato.|Lista atualizada.|목록을 갱신했습니다.|列表已刷新。|清單已更新。
MILL|Moudre|Moler|Macina|Triturar|제분|研磨|研磨
MILL_COUNT|Moudre (%d)|Moler (%d)|Macina (%d)|Triturar (%d)|제분 (%d)|研磨（%d）|研磨（%d）
MINIMAP_SHOW_OPTION|Afficher le bouton de minicarte|Mostrar botón del minimapa|Mostra pulsante minimappa|Mostrar botão do minimapa|미니맵 버튼 표시|显示小地图按钮|顯示小地圖按鈕
MM_ALT_HIDE|Alt+clic : masquer le bouton|Alt+clic: ocultar botón|Alt+clic: nascondi pulsante|Alt+clique: ocultar botão|Alt+클릭: 버튼 숨기기|Alt+点击：隐藏按钮|Alt+點擊：隱藏按鈕
MM_COMPACT_HINT|/ed compact : barre compacte|/ed compact alterna la barra compacta|/ed compact attiva la barra compatta|/ed compact alterna a barra compacta|/ed compact: 간략 막대 전환|/ed compact切换紧凑栏|/ed compact切換精簡列
MM_DRAG|Glisser : déplacer le bouton|Arrastrar: mover botón|Trascina: sposta pulsante|Arrastar: mover botão|드래그: 버튼 이동|拖动：移动按钮|拖曳：移動按鈕
MM_HIDDEN|Bouton masqué. /ed show pour le réafficher.|Botón oculto. /ed show para mostrarlo.|Pulsante nascosto. /ed show per mostrarlo.|Botão oculto. /ed show para exibir.|버튼을 숨겼습니다. /ed show로 다시 표시합니다.|按钮已隐藏。输入/ed show恢复。|按鈕已隱藏。輸入/ed show恢復。
MM_LEFT|Clic gauche : ouvrir/fermer|Clic izquierdo: abrir/cerrar|Clic sinistro: apri/chiudi|Clique esquerdo: abrir/fechar|좌클릭: 창 열기/닫기|左键：打开/关闭窗口|左鍵：開啟/關閉視窗
MM_RESET|Position du bouton réinitialisée.|Posición del botón restablecida.|Posizione del pulsante ripristinata.|Posição do botão redefinida.|버튼 위치를 초기화했습니다.|按钮位置已重置。|按鈕位置已重設。
MM_RIGHT|Clic droit : paramètres|Clic derecho: ajustes|Clic destro: impostazioni|Clique direito: configurações|우클릭: 설정|右键：设置|右鍵：設定
MM_SHOWN|Bouton de minicarte affiché.|Botón del minimapa visible.|Pulsante minimappa visibile.|Botão do minimapa visível.|미니맵 버튼을 표시했습니다.|已显示小地图按钮。|已顯示小地圖按鈕。
MODE_CHANGE_IN_COMBAT|Impossible de changer de mode en combat.|No se puede cambiar de modo en combate.|Impossibile cambiare modalità in combattimento.|Não é possível mudar de modo em combate.|전투 중에는 모드를 변경할 수 없습니다.|战斗中无法切换模式。|戰鬥中無法切換模式。
MODE_DISENCHANT|Désenchantement|Desencantamiento|Disincantamento|Desencantamento|마력 추출|分解|分解
MODE_MILLING|Mouture|Molienda|Macinazione|Trituração|제분|研磨|研磨
MODE_NOT_LEARNED_HINT|Compétence de métier non apprise|Habilidad de profesión no aprendida|Abilità della professione non appresa|Habilidade de profissão não aprendida|전문 기술 능력을 배우지 않음|尚未学习专业技能|尚未學習專業技能
MODE_NO_PROTECTION_SETTINGS|Aucun paramètre de protection pour ce mode.|No hay ajustes de protección para este modo.|Nessuna impostazione di protezione per questa modalità.|Não há configurações de proteção para este modo.|이 모드에는 보호 설정이 없습니다.|此模式无保护设置。|此模式無保護設定。
MODE_PROSPECTING|Prospection|Prospección|Prospezione|Prospecção|보석 추출|选矿|勘探
MODE_SWITCH_HINT|Choisir le mode de traitement|Elegir modo de procesamiento|Scegli modalità di lavorazione|Escolher modo de processamento|처리 모드 선택|选择处理模式|選擇處理模式
NOT_IN_COMBAT|Indisponible en combat.|No disponible en combate.|Non disponibile in combattimento.|Indisponível em combate.|전투 중에는 사용할 수 없습니다.|战斗中不可用。|戰鬥中不可用。
NO_QUEUE_ITEM|Aucun objet sélectionné dans la file.|Ningún objeto seleccionado en la cola.|Nessun oggetto selezionato in coda.|Nenhum item selecionado na fila.|대기열에서 선택한 아이템이 없습니다.|队列中未选择物品。|佇列中未選取物品。
OPEN_BLACKLIST|Ouvrir les exclusions|Abrir exclusiones|Apri esclusioni|Abrir exclusões|제외 목록 열기|打开排除列表|開啟排除清單
PRICE_AT_LEAST|Protéger les objets valant au moins :|Proteger objetos con valor mínimo de:|Proteggi oggetti con valore minimo di:|Proteger itens com valor mínimo de:|이 가격 이상인 아이템 보호:|保护价值不低于此金额的物品：|保護價值不低於此金額的物品：
PRICE_GOLD|or|oro|oro|ouro|골드|金币|金幣
PRICE_HINT|La file auto ignore les objets de cette valeur ou plus, ainsi que ceux sans prix connu. La sélection manuelle reste possible. Nécessite TSM ou Auctionator.|La cola automática omite objetos de este valor o superior y aquellos sin precio conocido. Se pueden seleccionar manualmente. Requiere TSM o Auctionator.|La coda automatica salta gli oggetti di questo valore o superiore e quelli senza prezzo noto. Puoi selezionarli manualmente. Richiede TSM o Auctionator.|A fila automática ignora itens desse valor ou superior e itens sem preço conhecido. A seleção manual continua disponível. Requer TSM ou Auctionator.|자동 대기열은 이 가격 이상의 아이템과 가격을 알 수 없는 아이템을 건너뜁니다. 수동 선택은 가능합니다. TSM 또는 Auctionator가 필요합니다.|自动队列跳过达到此价值及以上的物品，以及价格未知的物品。仍可手动选择。需要TSM或Auctionator。|自動佇列略過達到此價值及以上的物品，以及價格未知的物品。仍可手動選取。需要TSM或Auctionator。
PRICE_PROTECT|Protection de valeur dans la file auto|Protección por valor en cola automática|Protezione del valore nella coda automatica|Proteção de valor na fila automática|자동 대기열 고가 아이템 보호|自动队列高价值物品保护|自動佇列高價值物品保護
PRICE_THRESHOLD_EMPTY|Protection de valeur active, mais aucun montant défini ! Saisissez un montant ou désactivez la protection.|¡Protección por valor activa sin importe definido! Introduce un importe o desactívala.|Protezione del valore attiva, ma nessun importo impostato! Inserisci un importo o disattivala.|Proteção de valor ativa, mas sem valor definido! Digite um valor ou desative-a.|가격 보호가 켜져 있지만 금액이 설정되지 않았습니다. 금액을 입력하거나 보호를 끄세요.|已启用价值保护，但未设置金额！请输入金额或关闭保护。|已啟用價值保護，但未設定金額！請輸入金額或關閉保護。
PROSPECT|Prospecter|Prospectar|Prospetta|Prospectar|보석 추출|选矿|勘探
PROSPECT_COUNT|Prospecter (%d)|Prospectar (%d)|Prospetta (%d)|Prospectar (%d)|보석 추출 (%d)|选矿（%d）|勘探（%d）
]=])
rows([=[
QUALITY_2|Inhabituel|Poco común|Non comune|Incomum|고급|优秀|優良
QUALITY_3|Rare|Raro|Raro|Raro|희귀|精良|精良
QUALITY_4|Épique|Épico|Epico|Épico|영웅|史诗|史詩
QUALITY_HEADER|Afficher ces qualités :|Mostrar estas calidades:|Mostra queste qualità:|Mostrar estas qualidades:|목록에 표시할 품질:|显示以下品质的物品：|顯示以下品質的物品：
QUEUE_EMPTY|Aucun objet sélectionné|Ningún objeto seleccionado|Nessun oggetto selezionato|Nenhum item selecionado|선택한 아이템 없음|未选择物品|未選取物品
QUEUE_IN_COMBAT|Verrouillé en combat|Bloqueado en combate|Bloccato in combattimento|Bloqueado em combate|전투 중 잠김|战斗中锁定|戰鬥中鎖定
QUEUE_NEXT|Suivant : %s|Siguiente: %s|Prossimo: %s|Próximo: %s|다음: %s|下一个：%s|下一個：%s
QUEUE_NOT_LEARNED|Désenchantement non appris|Desencantamiento no aprendido|Disincantamento non appreso|Desencantamento não aprendido|마력 추출을 배우지 않음|尚未学习分解|尚未學習分解
QUEUE_TITLE|File d'attente|Cola|Coda|Fila|대기열|队列|佇列
REFRESH|Actualiser|Actualizar|Aggiorna|Atualizar|새로 고침|刷新|更新
REMOVED_FROM_BLACKLIST|Retiré des exclusions : %s|Quitado de exclusiones: %s|Rimosso dalle esclusioni: %s|Removido das exclusões: %s|제외 목록에서 제거: %s|已从排除列表移除：%s|已從排除清單移除：%s
SELECT_ALL|Tout choisir|Elegir todo|Seleziona tutto|Selecionar tudo|모두 선택|全选|全選
SETTINGS_BUTTON|Options|Opciones|Opzioni|Opções|설정|设置|設定
SETTINGS_TITLE|Paramètres|Ajustes|Impostazioni|Configurações|설정|设置|設定
SKIP_BUTTON|Ignorer|Omitir|Salta|Ignorar|건너뛰기|跳过|略過
SKIP_HINT|Ignorer cet objet jusqu'à la fermeture de la fenêtre de l'addon.|Omitir este objeto hasta cerrar la ventana del addon.|Salta questo oggetto fino alla chiusura della finestra dell'addon.|Ignorar este item até fechar a janela do addon.|애드온 창을 닫을 때까지 이 아이템을 건너뜁니다.|在关闭插件窗口前跳过此物品。|在關閉插件視窗前略過此物品。
STATS_AH_ITEMS|Valeur des objets à l'HV :|Valor de objetos en subasta:|Valore oggetti all'asta:|Valor dos itens no leilão:|아이템 경매장 가치:|物品拍卖价值：|物品拍賣價值：
STATS_AH_MATERIALS|Valeur des matériaux à l'HV :|Valor de materiales en subasta:|Valore materiali all'asta:|Valor dos materiais no leilão:|재료 경매장 가치:|材料拍卖价值：|材料拍賣價值：
STATS_BASIS_AH|Comparer : hôtel des ventes|Comparar con: subasta|Confronta con: asta|Comparar com: leilão|비교 기준: 경매장|比较基准：拍卖行|比較基準：拍賣場
STATS_BASIS_VENDOR|Comparer : marchand|Comparar con: vendedor|Confronta con: mercante|Comparar com: vendedor|비교 기준: 상인|比较基准：商人|比較基準：商人
STATS_BUTTON|Statistiques|Estadísticas|Statistiche|Estatísticas|통계|统计|統計
STATS_COUNT|Quantité|Cantidad|Quantità|Quantidade|수량|数量|數量
STATS_EMPTY|Aucun matériau reçu pour l'instant.|Aún no se han recibido materiales.|Nessun materiale ancora ricevuto.|Nenhum material recebido ainda.|아직 획득한 재료가 없습니다.|尚未获得材料。|尚未獲得材料。
STATS_ESTIMATE|Les prix d'enchères sont estimatifs. Statistiques par personnage.|Los precios de subasta son estimaciones. Estadísticas por personaje.|I prezzi d'asta sono stime. Statistiche per personaggio.|Os preços de leilão são estimativas. Estatísticas por personagem.|경매장 가격은 추정치입니다. 통계는 캐릭터별로 집계됩니다.|拍卖价格为估值。统计按角色分别记录。|拍賣價格為估值。統計按角色分別記錄。
STATS_INCOMPLETE|Estimation incomplète : certains prix sont indisponibles.|Estimación incompleta: faltan algunos precios.|Stima incompleta: alcuni prezzi non sono disponibili.|Estimativa incompleta: alguns preços indisponíveis.|불완전한 추정치: 일부 가격을 알 수 없습니다.|估值不完整：部分价格未知。|估值不完整：部分價格未知。
STATS_LOSS|Perte :|Pérdida:|Perdita:|Prejuízo:|손실:|亏损：|虧損：
STATS_MATERIALS|Matériaux reçus|Materiales recibidos|Materiali ricevuti|Materiais recebidos|획득한 재료|获得的材料|獲得的材料
STATS_OVERVIEW|Désenchantés : %d\nTotal marchand : %s\nLe plus cher : %s|Desencantados: %d\nTotal vendedor: %s\nMás caro: %s|Disincantati: %d\nTotale mercante: %s\nPiù costoso: %s|Desencantados: %d\nTotal no vendedor: %s\nMais caro: %s|마력 추출: %d\n상인 판매 총액: %s\n최고가: %s|已分解：%d\n商人售价总计：%s\n最贵物品：%s|已分解：%d\n商人售價總計：%s\n最貴物品：%s
STATS_PROFIT|Bénéfice :|Beneficio:|Profitto:|Lucro:|이익:|利润：|利潤：
STATS_QUALITY|Qualité des objets :|Calidad del objeto:|Qualità oggetto:|Qualidade do item:|아이템 품질:|物品品质：|物品品質：
STATS_RESET|Réinitialiser|Reiniciar sesión|Azzera sessione|Zerar sessão|세션 초기화|重置本次统计|重設本次統計
STATS_SESSION|Session|Sesión|Sessione|Sessão|이번 세션|本次|本次
STATS_TOTAL|Total cumulé|Histórico|Totale storico|Histórico|전체 기간|累计|累計
STATS_UNIT|Prix unitaire|Precio unitario|Prezzo unitario|Preço unitário|개당 가격|单价|單價
STATS_VALUE|Total|Total|Totale|Total|합계|总计|總計
STATUS_IN_COMBAT|Verrouillé en combat.|Bloqueado en combate.|Bloccato in combattimento.|Bloqueado em combate.|전투 중 잠겨 있습니다.|战斗中锁定。|戰鬥中鎖定。
STATUS_NOT_LEARNED|Ce personnage n'a pas appris le désenchantement.|Este personaje no ha aprendido desencantamiento.|Questo personaggio non ha appreso il disincantamento.|Este personagem não aprendeu desencantamento.|이 캐릭터는 마력 추출을 배우지 않았습니다.|此角色尚未学习分解。|此角色尚未學習分解。
SUBTITLE|Sélectionnez des objets, puis cliquez sur Désenchanter une fois par objet|Selecciona objetos y pulsa Desencantar una vez por objeto|Seleziona gli oggetti, poi premi Disincanta una volta per oggetto|Selecione itens e clique em Desencantar uma vez por item|아이템을 선택하고 아이템마다 마력 추출을 한 번씩 누르세요|选择物品，每次点击“分解”处理一件物品|選取物品，每次點擊「分解」處理一件物品
SUBTITLE_MILLING|Sélectionnez les plantes à moudre|Selecciona las hierbas que quieras moler|Seleziona le erbe da macinare|Selecione as ervas para triturar|제분할 약초를 선택하세요|选择要研磨的草药|選取要研磨的草藥
SUBTITLE_PROSPECTING|Sélectionnez les minerais à prospecter|Selecciona los minerales que quieras prospectar|Seleziona i minerali da prospettare|Selecione os minérios para prospectar|보석 추출할 광석을 선택하세요|选择要选矿的矿石|選取要勘探的礦石
UNKNOWN|Inconnu|Desconocido|Sconosciuto|Desconhecido|알 수 없음|未知|未知
UNKNOWN_ITEM|Objet inconnu|Objeto desconocido|Oggetto sconosciuto|Item desconhecido|알 수 없는 아이템|未知物品|未知物品
VALUE_TOOLTIP|Valeur marchande : %s (%s)|Valor de mercado: %s (%s)|Valore di mercato: %s (%s)|Valor de mercado: %s (%s)|시장 가치: %s (%s)|市场价值：%s（%s）|市場價值：%s（%s）
]=])
-- Diagnostic labels are also user-visible. API identifiers remain unchanged.
rows([=[
DIAG_CLIENT|Client|Client|Клиент|Client|Cliente|Client|Cliente|클라이언트|客户端|客戶端
DIAG_LOCALE|Locale|Sprache|Язык|Langue|Idioma|Lingua|Idioma|언어|语言|語言
DIAG_LIBRARIES|Library registry|Bibliotheksregister|Реестр библиотек|Registre des bibliothèques|Registro de bibliotecas|Registro librerie|Registro de bibliotecas|라이브러리 등록|库注册表|程式庫登錄
DIAG_BROKER|Launcher broker|Starter-Broker|Брокер кнопки запуска|Courtier du lanceur|Broker del lanzador|Broker di avvio|Broker de inicialização|실행 버튼 브로커|启动按钮代理|啟動按鈕代理
DIAG_MINIMAP|Minimap library|Minimap-Bibliothek|Библиотека миникарты|Bibliothèque de minicarte|Biblioteca del minimapa|Libreria minimappa|Biblioteca do minimapa|미니맵 라이브러리|小地图库|小地圖程式庫
DIAG_BAGS|Bag API|Taschen-API|API сумок|API des sacs|API de bolsas|API borse|API de bolsas|가방 API|背包API|背包API
DIAG_EQUIPMENT|Equipment API|Ausrüstungs-API|API экипировки|API d'équipement|API de equipo|API equipaggiamento|API de equipamento|장비 API|装备API|裝備API
DIAG_IDENTITY|Item identity|Gegenstandskennung|Идентификация предметов|Identification des objets|Identificación de objetos|Identificazione oggetti|Identificação de itens|아이템 식별|物品识别|物品識別
DIAG_SLOT_FALLBACK|Bag/slot fallback|Tasche/Platz als Ersatz|Резервно: сумка/ячейка|Repli sur sac/emplacement|Alternativa: bolsa/ranura|Alternativa: borsa/scomparto|Alternativa: bolsa/espaço|대체 식별: 가방/칸|备用：背包/格位|備用：背包/欄位
DIAG_COVERAGE|Bag coverage|Erfasste Taschen|Охват сумок|Sacs couverts|Bolsas incluidas|Borse incluse|Bolsas incluídas|가방 검색 범위|背包扫描范围|背包掃描範圍
DIAG_BAG_DETAIL|Containers: %d; reagent bag: %s|Behälter: %d; Reagenzientasche: %s|Контейнеров: %d; сумка реагентов: %s|Conteneurs : %d ; sac de composants : %s|Contenedores: %d; bolsa de componentes: %s|Contenitori: %d; borsa reagenti: %s|Recipientes: %d; bolsa de reagentes: %s|가방: %d; 재료 가방: %s|容器：%d；材料包：%s|容器：%d；材料包：%s
DIAG_PROTECTION|Protection settings|Schutzeinstellungen|Настройки защиты|Paramètres de protection|Ajustes de protección|Impostazioni protezione|Configurações de proteção|보호 설정|保护设置|保護設定
DIAG_PROTECTION_DETAIL|Level: %s/%s; exclusions: %d; compact: %s|Stufe: %s/%s; Ausschlüsse: %d; kompakt: %s|Уровень: %s/%s; исключений: %d; компактный: %s|Niveau : %s/%s ; exclusions : %d ; compact : %s|Nivel: %s/%s; exclusiones: %d; compacto: %s|Livello: %s/%s; esclusioni: %d; compatto: %s|Nível: %s/%s; exclusões: %d; compacto: %s|레벨: %s/%s; 제외: %d; 간략: %s|等级：%s/%s；排除数：%d；紧凑：%s|等級：%s/%s；排除數：%d；精簡：%s
DIAG_MARKET|Market data|Marktdaten|Рыночные данные|Données du marché|Datos de mercado|Dati di mercato|Dados de mercado|시장 데이터|市场数据|市場資料
DIAG_NO_SOURCE|No source|Keine Quelle|Нет источника|Aucune source|Sin fuente|Nessuna fonte|Sem fonte|출처 없음|无来源|無來源
DIAG_THRESHOLD|Threshold: %s|Schwelle: %s|Порог: %s|Seuil : %s|Umbral: %s|Soglia: %s|Limite: %s|기준값: %s|阈值：%s|門檻：%s
DIAG_PROFESSIONS|Profession support|Berufsunterstützung|Поддержка профессий|Métiers pris en charge|Profesiones compatibles|Professioni supportate|Profissões compatíveis|전문 기술 지원|专业支持|專業支援
DIAG_SPELL|Spell: %s|Zauber: %s|Заклинание: %s|Sort : %s|Hechizo: %s|Incantesimo: %s|Feitiço: %s|주문: %s|法术：%s|法術：%s
DIAG_LEARNED|Learned profession|Erlernter Beruf|Изученная профессия|Métier appris|Profesión aprendida|Professione appresa|Profissão aprendida|배운 전문 기술|已学专业|已學專業
DIAG_CLICKS|Click registration|Klickregistrierung|Регистрация нажатия|Enregistrement des clics|Registro de clics|Registrazione clic|Registro de cliques|클릭 등록|点击注册|點擊註冊
DIAG_REFRESH|Inventory refresh|Inventaraktualisierung|Обновление инвентаря|Actualisation de l'inventaire|Actualización de inventario|Aggiornamento inventario|Atualização do inventário|소지품 갱신|背包刷新|背包更新
DIAG_DEFERRED|Deferred during combat|Im Kampf aufgeschoben|Отложено до конца боя|Différé pendant le combat|Pospuesto durante el combate|Rimandato durante il combattimento|Adiado durante o combate|전투 종료 후 처리|延后至战斗结束|延後至戰鬥結束
DIAG_CANDIDATES|Candidates: %d; queued: %d|Kandidaten: %d; eingereiht: %d|Подходящих: %d; в очереди: %d|Candidats : %d ; en attente : %d|Candidatos: %d; en cola: %d|Candidati: %d; in coda: %d|Candidatos: %d; na fila: %d|대상: %d; 대기열: %d|候选：%d；已入队：%d|候選：%d；已入列：%d
DIAG_TARGET|Action target|Aktionsziel|Цель действия|Cible de l'action|Objetivo de acción|Bersaglio azione|Alvo da ação|동작 대상|操作目标|操作目標
DIAG_HEADER|Disenchantry diagnostics|Disenchantry-Diagnose|Диагностика Disenchantry|Diagnostic Disenchantry|Diagnóstico de Disenchantry|Diagnostica Disenchantry|Diagnóstico do Disenchantry|Disenchantry 진단|Disenchantry诊断|Disenchantry診斷
DIAG_OK|OK|OK|УСПЕХ|OK|CORRECTO|OK|OK|정상|正常|正常
DIAG_FAIL|FAIL|FEHLER|ОШИБКА|ÉCHEC|ERROR|ERRORE|FALHA|실패|失败|失敗
DIAG_ENABLED|Enabled|Aktiviert|Включено|Activé|Activado|Attivo|Ativado|켜짐|已启用|已啟用
DIAG_DISABLED|Disabled|Deaktiviert|Выключено|Désactivé|Desactivado|Disattivo|Desativado|꺼짐|已禁用|已停用
ITEM_LEVEL_SHORT|ilvl %d|GS %d|ур. %d|niv. %d|niv. %d|liv. %d|nív. %d|레벨 %d|装等%d|裝等%d
BIND_ACCOUNT_SHORT|WB|Kdg.|Отряд|Compte|Cuenta|Account|Conta|계정|战团|戰隊
BIND_EQUIP_SHORT|BoE|B. Anl.|БоЕ|LqE|Equipar|Equip.|Equipar|착귀|装绑|裝綁
BIND_PICKUP_SHORT|BoP|B. Aufh.|Перс.|LqR|Recoger|Racc.|Pegar|획귀|拾绑|拾綁
]=], {"enUS", "deDE", "ruRU", "frFR", "esES", "itIT", "ptBR", "koKR", "zhCN", "zhTW"})

rows([=[
AH_SCAN|Scan|Сканировать
AH_STOP|Stop|Остановить
AH_BUYOUT|Lot buyout|Выкуп лота
AH_HINT|Probability-weighted estimate, no fee. Uses your price source. Mouse wheel: scroll. Click an item to expand lots. Prices are per lot. Click a column header to sort.|Среднее с учётом шансов, без комиссии. Цены — из настроенного источника. Колесо мыши: прокрутка. Нажмите предмет, чтобы раскрыть лоты. Цены указаны за один лот. Нажмите заголовок для сортировки.
AH_IDLE|Click Scan. Material prices must be available from your price source.|Нажмите «Сканировать». Нужны цены материалов из выбранного источника.
AH_BROWSE|Loading item list…|Загрузка списка предметов…
AH_SEARCH|Checking candidates · refreshing results|Проверка выгодных кандидатов · список обновляется
AH_FILTERING|Filtering browse prices|Быстрый отбор по сводным ценам
AH_MONITORING|Monitoring: next pass in 5 sec.|Наблюдение: следующий проход через 5 сек.
AH_LOADING|Loading item data|Загрузка данных предметов
AH_COMPLETE|Scan complete|Сканирование завершено
AH_STOPPED|Stopped — partial results|Остановлено — неполный список
AH_CLOSED|Auction house closed — results are stale|Аукцион закрыт — результаты устарели
AH_UNSUPPORTED|This auction interface is not supported.|Этот интерфейс аукциона не поддерживается.
AH_TIMEOUT|Server timed out — partial results. Scan again.|Нет ответа сервера — список неполный. Повторите сканирование.
AH_FAILED|Query failed — scan again.|Ошибка запроса — повторите сканирование.
AH_INTERRUPTED|Interrupted by another auction search — partial results.|Поиск прерван другим поиском аукциона — список неполный.
AH_STALLED|Auction list stopped progressing. Stop other scanners; /ed check for diagnostics.|Список аукциона не обновляется. Остановите другие сканеры; /ed check — диагностика.
AH_INCOMPLETE|No profitable lots found yet. Some items are missing prices or item data.|Выгодных лотов пока нет. Для части предметов не хватает цен или данных.
AH_LOSSLIMIT|No lots within the maximum loss per lot.|Нет лотов в пределах указанного убытка.
AH_MATERIALEMPTY|No profitable lots for the selected material.|Нет выгодных лотов для выбранного материала.
AH_COUNTS|Candidates: %d/%d · Lots: %d · Matched: %d · Missing prices/data: %d|Кандидаты: %d/%d · Лоты: %d · Подходящие: %d · Нет цен/данных: %d
AH_EMPTY|No profitable auctions yet.|Выгодных лотов пока нет.
AH_ROUND|Pass %d · Summary keys: %d · Filtered: %d · Awaiting data: %d · Unchanged: %d|Проход %d · В сводке: %d · Отсеяно: %d · Ждут данных: %d · Без изменений: %d
AH_MINIMUM|Minimum profit per lot:|Минимальная прибыль за лот:
AH_RANGE|Showing: %d–%d of %d|Показано: %d–%d из %d
AH_NOMATCH|No auctions meet the minimum profit.|Нет лотов с указанной минимальной прибылью.
BUY_BUY|Buy|Купить
BUY_CHECKING|Checking…|Проверка…
BUY_READY|Buy|Купить
BUY_SENT|Buying…|Покупка…
BUY_CANCEL|Cancel|Отмена
BUY_CHECKINGNOTE|Checking the selected lot…|Проверяем выбранный лот…
BUY_READYNOTE|Price verified. Click Buy again to purchase this one lot.|Цена проверена. Нажмите «Купить» ещё раз для выкупа одного лота.
BUY_SENTNOTE|Waiting for purchase result…|Ожидаем результат покупки…
BUY_BOUGHT|Lot purchased.|Лот куплен.
BUY_STALE|Lot changed, disappeared or expired. Refresh the search.|Лот изменился, исчез или проверка устарела. Повторите поиск.
BUY_FAILED|Purchase failed. Check the game message.|Покупка не выполнена. Проверьте сообщение игры.
BUY_MONEY|Not enough money.|Недостаточно денег.
BUY_UNKNOWN|Purchase not confirmed. Check your mail and refresh the list.|Нет подтверждения покупки. Проверьте почту и обновите список.
BUY_UNAVAILABLE|Lot is no longer available. Check your mail; you can continue buying.|Лот больше не доступен. Проверьте почту; можно продолжать покупки.
BUY_RELEASE|Stop waiting|Снять ожидание
AH_SNIPER|Sniper: |Снайпер: 
AH_INITIAL_SCAN|Initial scan: |Первичный проход: 
AH_DISENCHANT_MATERIAL|Disenchant material:|Материал распыления:
AH_INCLUDE_LOSSES|Include losses|Включить убыточные
AH_MAXIMUM_LOSS_PER_LOT|Maximum loss per lot:|Максимальный убыток за лот:
AH_ALL_MATERIALS|All materials|Все материалы
AH_ITEM|Item|Предмет
AH_QTY|Qty|Кол-во
AH_DE_VALUE_LOT|DE value / lot|Распыление / лот
AH_PROFIT|Profit|Прибыль
AH_PROFIT_PERCENT|Profit %|Прибыль %
AH_DE_VALUE_PER_ITEM|DE value per item|Оценка за штуку
AH_PROFIT_EXCLUDING_DROPS_WITH_CHANCE|Profit excluding drops with ≤1% chance: |Прибыль без дропа с шансом ≤1%: 
AH_SHOW_DISENCHANTRY_AUCTION_TAB_AFTER_RELOAD|Show Disenchantry auction tab (after /reload)|Вкладка Disenchantry на аукционе (после /reload)
]=], {"enUS","ruRU"})

rows([=[
AH_SCAN|Scannen
AH_STOP|Stopp
AH_BUYOUT|Sofortkauf
AH_HINT|Erwartungswert je Los ohne Gebühren. Mausrad zum Scrollen, Gegenstand zum Aufklappen und Spaltentitel zum Sortieren anklicken.
AH_IDLE|Scan starten. Materialpreise aus der gewählten Quelle erforderlich.
AH_BROWSE|Liste wird geladen…
AH_SEARCH|Angebote werden geprüft…
AH_FILTERING|Preise werden gefiltert…
AH_MONITORING|Nächster Scan in 5 Sek.
AH_LOADING|Gegenstandsdaten werden geladen…
AH_COMPLETE|Scan abgeschlossen
AH_STOPPED|Gestoppt – Teilergebnisse
AH_CLOSED|Auktionshaus geschlossen – Ergebnisse veraltet
AH_UNSUPPORTED|Auktionshaus nicht unterstützt
AH_TIMEOUT|Zeitüberschreitung. Scan wiederholen.
AH_FAILED|Anfrage fehlgeschlagen. Scan wiederholen.
AH_INTERRUPTED|Andere Suche hat den Scan unterbrochen.
AH_STALLED|Keine neuen Daten. Andere Scanner stoppen. Diagnose mit /ed check.
AH_INCOMPLETE|Preise oder Daten fehlen für einige Gegenstände.
AH_LOSSLIMIT|Kein Los innerhalb der Verlustgrenze.
AH_MATERIALEMPTY|Keine passenden Lose für dieses Material.
AH_COUNTS|Kandidaten %d/%d · Lose %d · Treffer %d · Ohne Daten %d
AH_EMPTY|Keine profitablen Lose gefunden.
AH_ROUND|Durchlauf %d · Gruppen %d · Gefiltert %d · Ausstehend %d · Unverändert %d
AH_MINIMUM|Mindestgewinn je Los
AH_RANGE|Anzeige %d–%d von %d
AH_NOMATCH|Kein Los erreicht den Mindestgewinn.
BUY_BUY|Kaufen
BUY_CHECKING|Prüfung…
BUY_READY|Kaufen
BUY_SENT|Kauf läuft…
BUY_CANCEL|Abbrechen
BUY_CHECKINGNOTE|Los wird geprüft…
BUY_READYNOTE|Preis bestätigt. Zum Kauf erneut klicken.
BUY_SENTNOTE|Kaufbestätigung ausstehend…
BUY_BOUGHT|Los gekauft.
BUY_STALE|Los geändert oder abgelaufen. Suche erneuern.
BUY_FAILED|Kauf fehlgeschlagen. Spielmeldung prüfen.
BUY_MONEY|Nicht genug Geld.
BUY_UNKNOWN|Kauf unbestätigt. Post prüfen und Liste aktualisieren.
BUY_UNAVAILABLE|Los nicht mehr verfügbar. Post prüfen.
BUY_RELEASE|Warten beenden
AH_SNIPER|Folgescan: 
AH_INITIAL_SCAN|Erster Scan: 
AH_DISENCHANT_MATERIAL|Material
AH_INCLUDE_LOSSES|Verluste zulassen
AH_MAXIMUM_LOSS_PER_LOT|Maximalverlust je Los
AH_ALL_MATERIALS|Alle Materialien
AH_ITEM|Gegenstand
AH_QTY|Menge
AH_DE_VALUE_LOT|Wert je Los
AH_PROFIT|Gewinn
AH_PROFIT_PERCENT|Gewinn %
AH_DE_VALUE_PER_ITEM|Wert je Stück
AH_PROFIT_EXCLUDING_DROPS_WITH_CHANCE|Gewinn ohne Beute mit ≤1% Chance: 
AH_SHOW_DISENCHANTRY_AUCTION_TAB_AFTER_RELOAD|Disenchantry-Reiter im Auktionshaus anzeigen (nach /reload)
]=], {"deDE"})

rows([=[
AH_SCAN|Analyser
AH_STOP|Arrêter
AH_BUYOUT|Achat immédiat
AH_HINT|Estimation par lot hors commission. Utilisez la molette, cliquez sur un objet pour afficher ses lots ou sur un titre pour trier.
AH_IDLE|Lancez une analyse. Les prix des composants doivent être disponibles.
AH_BROWSE|Chargement de la liste…
AH_SEARCH|Vérification des offres…
AH_FILTERING|Filtrage des prix…
AH_MONITORING|Prochaine analyse dans 5 s.
AH_LOADING|Chargement des objets…
AH_COMPLETE|Analyse terminée
AH_STOPPED|Arrêt – résultats partiels
AH_CLOSED|Hôtel des ventes fermé – résultats périmés
AH_UNSUPPORTED|Hôtel des ventes non pris en charge
AH_TIMEOUT|Délai dépassé. Relancez l’analyse.
AH_FAILED|Échec de la requête. Relancez l’analyse.
AH_INTERRUPTED|Une autre recherche a interrompu l’analyse.
AH_STALLED|Liste bloquée. Arrêtez les autres analyses. Diagnostic avec /ed check.
AH_INCOMPLETE|Prix ou données manquants pour certains objets.
AH_LOSSLIMIT|Aucun lot dans la limite de perte.
AH_MATERIALEMPTY|Aucun lot correspondant au composant.
AH_COUNTS|Candidats %d/%d · Lots %d · Retenus %d · Incomplets %d
AH_EMPTY|Aucun lot rentable trouvé.
AH_ROUND|Passage %d · Groupes %d · Filtrés %d · En attente %d · Inchangés %d
AH_MINIMUM|Bénéfice minimum par lot
AH_RANGE|Affichage %d–%d sur %d
AH_NOMATCH|Aucun lot au bénéfice minimum demandé.
BUY_BUY|Acheter
BUY_CHECKING|Vérification…
BUY_READY|Acheter
BUY_SENT|Achat…
BUY_CANCEL|Annuler
BUY_CHECKINGNOTE|Vérification du lot…
BUY_READYNOTE|Prix vérifié. Cliquez à nouveau pour acheter ce lot.
BUY_SENTNOTE|En attente de confirmation…
BUY_BOUGHT|Lot acheté.
BUY_STALE|Lot modifié ou expiré. Actualisez la recherche.
BUY_FAILED|Échec de l’achat. Consultez le message du jeu.
BUY_MONEY|Fonds insuffisants.
BUY_UNKNOWN|Achat non confirmé. Vérifiez votre courrier et actualisez la liste.
BUY_UNAVAILABLE|Lot indisponible. Vérifiez votre courrier.
BUY_RELEASE|Arrêter d’attendre
AH_SNIPER|Suivi : 
AH_INITIAL_SCAN|Analyse initiale : 
AH_DISENCHANT_MATERIAL|Composant de désenchantement
AH_INCLUDE_LOSSES|Inclure les pertes
AH_MAXIMUM_LOSS_PER_LOT|Perte maximum par lot
AH_ALL_MATERIALS|Tous les composants
AH_ITEM|Objet
AH_QTY|Qté
AH_DE_VALUE_LOT|Valeur par lot
AH_PROFIT|Bénéfice
AH_PROFIT_PERCENT|Bénéfice %
AH_DE_VALUE_PER_ITEM|Valeur par objet
AH_PROFIT_EXCLUDING_DROPS_WITH_CHANCE|Bénéfice hors composants à ≤1% : 
AH_SHOW_DISENCHANTRY_AUCTION_TAB_AFTER_RELOAD|Afficher l’onglet Disenchantry à l’hôtel des ventes (après /reload)
]=], {"frFR"})

rows([=[
AH_SCAN|Escanear
AH_STOP|Detener
AH_BUYOUT|Compra directa
AH_HINT|Valor esperado por lote sin comisión. Usa la rueda para desplazarte, pulsa un objeto para ver sus lotes o una cabecera para ordenar.
AH_IDLE|Inicia el escaneo. Se necesitan precios de los materiales.
AH_BROWSE|Cargando lista…
AH_SEARCH|Comprobando ofertas…
AH_FILTERING|Filtrando precios…
AH_MONITORING|Próximo escaneo en 5 s.
AH_LOADING|Cargando objetos…
AH_COMPLETE|Escaneo completo
AH_STOPPED|Detenido – resultados parciales
AH_CLOSED|Subasta cerrada – resultados obsoletos
AH_UNSUPPORTED|Interfaz de subastas incompatible
AH_TIMEOUT|Tiempo agotado. Repite el escaneo.
AH_FAILED|Error de consulta. Repite el escaneo.
AH_INTERRUPTED|Otra búsqueda interrumpió el escaneo.
AH_STALLED|Lista bloqueada. Detén otros escaneos. Diagnóstico con /ed check.
AH_INCOMPLETE|Faltan precios o datos de algunos objetos.
AH_LOSSLIMIT|Ningún lote dentro del límite de pérdida.
AH_MATERIALEMPTY|Ningún lote para el material elegido.
AH_COUNTS|Candidatos %d/%d · Lotes %d · Coincidencias %d · Sin datos %d
AH_EMPTY|No hay lotes rentables.
AH_ROUND|Pasada %d · Grupos %d · Filtrados %d · Pendientes %d · Sin cambios %d
AH_MINIMUM|Beneficio mínimo por lote
AH_RANGE|Mostrando %d–%d de %d
AH_NOMATCH|Ningún lote alcanza el beneficio mínimo.
BUY_BUY|Comprar
BUY_CHECKING|Verificando…
BUY_READY|Comprar
BUY_SENT|Comprando…
BUY_CANCEL|Cancelar
BUY_CHECKINGNOTE|Verificando lote…
BUY_READYNOTE|Precio verificado. Pulsa de nuevo para comprar este lote.
BUY_SENTNOTE|Esperando confirmación…
BUY_BOUGHT|Lote comprado.
BUY_STALE|El lote cambió o caducó. Actualiza la búsqueda.
BUY_FAILED|Compra fallida. Consulta el mensaje del juego.
BUY_MONEY|Dinero insuficiente.
BUY_UNKNOWN|Compra sin confirmar. Revisa el correo y actualiza la lista.
BUY_UNAVAILABLE|Lote no disponible. Revisa el correo.
BUY_RELEASE|Dejar de esperar
AH_SNIPER|Seguimiento: 
AH_INITIAL_SCAN|Escaneo inicial: 
AH_DISENCHANT_MATERIAL|Material de desencantamiento
AH_INCLUDE_LOSSES|Incluir pérdidas
AH_MAXIMUM_LOSS_PER_LOT|Pérdida máxima por lote
AH_ALL_MATERIALS|Todos los materiales
AH_ITEM|Objeto
AH_QTY|Cant.
AH_DE_VALUE_LOT|Valor por lote
AH_PROFIT|Beneficio
AH_PROFIT_PERCENT|Beneficio %
AH_DE_VALUE_PER_ITEM|Valor por unidad
AH_PROFIT_EXCLUDING_DROPS_WITH_CHANCE|Beneficio sin materiales con probabilidad ≤1%: 
AH_SHOW_DISENCHANTRY_AUCTION_TAB_AFTER_RELOAD|Mostrar la pestaña Disenchantry en la subasta (tras /reload)
]=], {"esES"})

rows([=[
AH_SCAN|Scansiona
AH_STOP|Ferma
AH_BUYOUT|Acquisto immediato
AH_HINT|Valore atteso per lotto senza commissioni. Scorri con la rotella, clicca un oggetto per vedere i lotti o una colonna per ordinare.
AH_IDLE|Avvia la scansione. Servono i prezzi dei materiali.
AH_BROWSE|Caricamento elenco…
AH_SEARCH|Verifica delle offerte…
AH_FILTERING|Filtro prezzi…
AH_MONITORING|Prossima scansione tra 5 s.
AH_LOADING|Caricamento oggetti…
AH_COMPLETE|Scansione completata
AH_STOPPED|Interrotta – risultati parziali
AH_CLOSED|Asta chiusa – risultati obsoleti
AH_UNSUPPORTED|Interfaccia aste non supportata
AH_TIMEOUT|Tempo scaduto. Ripeti la scansione.
AH_FAILED|Richiesta fallita. Ripeti la scansione.
AH_INTERRUPTED|Scansione interrotta da un’altra ricerca.
AH_STALLED|Elenco bloccato. Ferma le altre scansioni. Diagnostica con /ed check.
AH_INCOMPLETE|Mancano prezzi o dati per alcuni oggetti.
AH_LOSSLIMIT|Nessun lotto entro il limite di perdita.
AH_MATERIALEMPTY|Nessun lotto per il materiale scelto.
AH_COUNTS|Candidati %d/%d · Lotti %d · Idonei %d · Dati mancanti %d
AH_EMPTY|Nessun lotto redditizio.
AH_ROUND|Passaggio %d · Gruppi %d · Filtrati %d · In attesa %d · Invariati %d
AH_MINIMUM|Profitto minimo per lotto
AH_RANGE|Visualizzati %d–%d di %d
AH_NOMATCH|Nessun lotto raggiunge il profitto minimo.
BUY_BUY|Compra
BUY_CHECKING|Verifica…
BUY_READY|Compra
BUY_SENT|Acquisto…
BUY_CANCEL|Annulla
BUY_CHECKINGNOTE|Verifica del lotto…
BUY_READYNOTE|Prezzo verificato. Clicca di nuovo per comprare il lotto.
BUY_SENTNOTE|In attesa di conferma…
BUY_BOUGHT|Lotto acquistato.
BUY_STALE|Lotto cambiato o scaduto. Aggiorna la ricerca.
BUY_FAILED|Acquisto fallito. Controlla il messaggio del gioco.
BUY_MONEY|Denaro insufficiente.
BUY_UNKNOWN|Acquisto non confermato. Controlla la posta e aggiorna la lista.
BUY_UNAVAILABLE|Lotto non disponibile. Controlla la posta.
BUY_RELEASE|Termina attesa
AH_SNIPER|Monitoraggio: 
AH_INITIAL_SCAN|Prima scansione: 
AH_DISENCHANT_MATERIAL|Materiale di disincantamento
AH_INCLUDE_LOSSES|Includi perdite
AH_MAXIMUM_LOSS_PER_LOT|Perdita massima per lotto
AH_ALL_MATERIALS|Tutti i materiali
AH_ITEM|Oggetto
AH_QTY|Qtà
AH_DE_VALUE_LOT|Valore per lotto
AH_PROFIT|Profitto
AH_PROFIT_PERCENT|Profitto %
AH_DE_VALUE_PER_ITEM|Valore per oggetto
AH_PROFIT_EXCLUDING_DROPS_WITH_CHANCE|Profitto senza materiali con probabilità ≤1%: 
AH_SHOW_DISENCHANTRY_AUCTION_TAB_AFTER_RELOAD|Mostra la scheda Disenchantry nella casa d’aste (dopo /reload)
]=], {"itIT"})

rows([=[
AH_SCAN|Escanear
AH_STOP|Parar
AH_BUYOUT|Arremate
AH_HINT|Valor esperado por lote sem comissão. Use a roda para rolar, clique no item para expandir ou no cabeçalho para ordenar.
AH_IDLE|Inicie a busca. São necessários preços dos materiais.
AH_BROWSE|Carregando lista…
AH_SEARCH|Verificando ofertas…
AH_FILTERING|Filtrando preços…
AH_MONITORING|Próxima busca em 5 s.
AH_LOADING|Carregando itens…
AH_COMPLETE|Busca concluída
AH_STOPPED|Busca interrompida – resultados parciais
AH_CLOSED|Leilão fechado – resultados desatualizados
AH_UNSUPPORTED|Interface de leilão incompatível
AH_TIMEOUT|Tempo esgotado. Repita a busca.
AH_FAILED|Falha na consulta. Repita a busca.
AH_INTERRUPTED|Outra busca interrompeu o escaneamento.
AH_STALLED|Lista travada. Pare outras buscas. Diagnóstico com /ed check.
AH_INCOMPLETE|Faltam preços ou dados para alguns itens.
AH_LOSSLIMIT|Nenhum lote dentro do limite de prejuízo.
AH_MATERIALEMPTY|Nenhum lote para o material escolhido.
AH_COUNTS|Candidatos %d/%d · Lotes %d · Selecionados %d · Sem dados %d
AH_EMPTY|Nenhum lote lucrativo.
AH_ROUND|Rodada %d · Grupos %d · Filtrados %d · Pendentes %d · Inalterados %d
AH_MINIMUM|Lucro mínimo por lote
AH_RANGE|Exibindo %d–%d de %d
AH_NOMATCH|Nenhum lote atinge o lucro mínimo.
BUY_BUY|Comprar
BUY_CHECKING|Verificando…
BUY_READY|Comprar
BUY_SENT|Comprando…
BUY_CANCEL|Cancelar
BUY_CHECKINGNOTE|Verificando lote…
BUY_READYNOTE|Preço confirmado. Clique novamente para arrematar o lote.
BUY_SENTNOTE|Aguardando confirmação…
BUY_BOUGHT|Lote comprado.
BUY_STALE|Lote alterado ou expirado. Atualize a busca.
BUY_FAILED|Compra falhou. Confira a mensagem do jogo.
BUY_MONEY|Dinheiro insuficiente.
BUY_UNKNOWN|Compra não confirmada. Confira o correio e atualize a lista.
BUY_UNAVAILABLE|Lote indisponível. Confira o correio.
BUY_RELEASE|Parar de esperar
AH_SNIPER|Monitoramento: 
AH_INITIAL_SCAN|Busca inicial: 
AH_DISENCHANT_MATERIAL|Material de desencantamento
AH_INCLUDE_LOSSES|Incluir prejuízos
AH_MAXIMUM_LOSS_PER_LOT|Prejuízo máximo por lote
AH_ALL_MATERIALS|Todos os materiais
AH_ITEM|Item
AH_QTY|Qtd.
AH_DE_VALUE_LOT|Valor por lote
AH_PROFIT|Lucro
AH_PROFIT_PERCENT|Lucro %
AH_DE_VALUE_PER_ITEM|Valor por unidade
AH_PROFIT_EXCLUDING_DROPS_WITH_CHANCE|Lucro sem materiais com chance ≤1%: 
AH_SHOW_DISENCHANTRY_AUCTION_TAB_AFTER_RELOAD|Mostrar a aba Disenchantry na casa de leilões (após /reload)
]=], {"ptBR"})

rows([=[
AH_SCAN|검색
AH_STOP|중지
AH_BUYOUT|즉시 구입가
AH_HINT|수수료를 제외한 경매 건당 기댓값입니다. 휠로 스크롤하고 아이템을 클릭해 목록을 펼치거나 열 제목을 클릭해 정렬하세요.
AH_IDLE|검색을 시작하세요. 선택한 출처의 재료 가격이 필요합니다.
AH_BROWSE|목록 불러오는 중…
AH_SEARCH|후보 확인 중…
AH_FILTERING|가격 필터링 중…
AH_MONITORING|5초 후 다시 검색합니다.
AH_LOADING|아이템 정보 불러오는 중…
AH_COMPLETE|검색 완료
AH_STOPPED|검색 중지 · 일부 결과
AH_CLOSED|경매장 닫힘 · 이전 결과
AH_UNSUPPORTED|지원하지 않는 경매장입니다.
AH_TIMEOUT|응답 시간이 초과되었습니다. 다시 검색하세요.
AH_FAILED|요청에 실패했습니다. 다시 검색하세요.
AH_INTERRUPTED|다른 검색으로 중단되었습니다.
AH_STALLED|목록 갱신이 멈췄습니다. 다른 검색을 중지하세요. 진단: /ed check
AH_INCOMPLETE|일부 아이템의 가격이나 정보가 없습니다.
AH_LOSSLIMIT|허용 손실 범위 내의 경매가 없습니다.
AH_MATERIALEMPTY|선택한 재료에 맞는 경매가 없습니다.
AH_COUNTS|후보 %d/%d · 경매 %d · 일치 %d · 정보 없음 %d
AH_EMPTY|수익이 나는 경매가 없습니다.
AH_ROUND|검색 %d · 묶음 %d · 제외 %d · 대기 %d · 변동 없음 %d
AH_MINIMUM|건당 최소 수익
AH_RANGE|%d–%d 표시 / 총 %d
AH_NOMATCH|최소 수익을 충족하는 경매가 없습니다.
BUY_BUY|구입
BUY_CHECKING|확인 중…
BUY_READY|구입
BUY_SENT|구입 중…
BUY_CANCEL|취소
BUY_CHECKINGNOTE|선택한 경매 확인 중…
BUY_READYNOTE|가격을 확인했습니다. 다시 눌러 구입하세요.
BUY_SENTNOTE|구입 확인 대기 중…
BUY_BOUGHT|구입했습니다.
BUY_STALE|경매가 변경되었거나 만료되었습니다. 다시 검색하세요.
BUY_FAILED|구입 실패. 게임 메시지를 확인하세요.
BUY_MONEY|소지금이 부족합니다.
BUY_UNKNOWN|구입이 확인되지 않았습니다. 우편을 확인하고 목록을 갱신하세요.
BUY_UNAVAILABLE|구입할 수 없는 경매입니다. 우편을 확인하세요.
BUY_RELEASE|대기 종료
AH_SNIPER|반복 검색: 
AH_INITIAL_SCAN|최초 검색: 
AH_DISENCHANT_MATERIAL|마력 추출 재료
AH_INCLUDE_LOSSES|손실 포함
AH_MAXIMUM_LOSS_PER_LOT|건당 최대 손실
AH_ALL_MATERIALS|모든 재료
AH_ITEM|아이템
AH_QTY|수량
AH_DE_VALUE_LOT|건당 추출 가치
AH_PROFIT|수익
AH_PROFIT_PERCENT|수익률 %
AH_DE_VALUE_PER_ITEM|개당 추출 가치
AH_PROFIT_EXCLUDING_DROPS_WITH_CHANCE|획득 확률 1% 이하 재료를 제외한 수익: 
AH_SHOW_DISENCHANTRY_AUCTION_TAB_AFTER_RELOAD|경매장에 Disenchantry 탭 표시 (/reload 후 적용)
]=], {"koKR"})

rows([=[
AH_SCAN|扫描
AH_STOP|停止
AH_BUYOUT|一口价
AH_HINT|显示每笔拍卖的期望价值，不含手续费。滚轮可滚动列表，点击物品展开拍卖，点击列标题排序。
AH_IDLE|点击扫描。所选价格来源必须提供材料价格。
AH_BROWSE|正在加载列表…
AH_SEARCH|正在检查候选物品…
AH_FILTERING|正在筛选价格…
AH_MONITORING|将在5秒后再次扫描。
AH_LOADING|正在加载物品数据…
AH_COMPLETE|扫描完成
AH_STOPPED|已停止，仅显示部分结果
AH_CLOSED|拍卖行已关闭，结果可能过期
AH_UNSUPPORTED|不支持此拍卖行界面。
AH_TIMEOUT|服务器超时，请重新扫描。
AH_FAILED|请求失败，请重新扫描。
AH_INTERRUPTED|其他拍卖搜索中断了扫描。
AH_STALLED|列表停止更新。请停止其他扫描，使用 /ed check 诊断。
AH_INCOMPLETE|部分物品缺少价格或数据。
AH_LOSSLIMIT|没有符合亏损上限的拍卖。
AH_MATERIALEMPTY|没有符合所选材料的拍卖。
AH_COUNTS|候选 %d/%d · 拍卖 %d · 符合 %d · 缺少数据 %d
AH_EMPTY|暂无可盈利的拍卖。
AH_ROUND|第%d轮 · 分组 %d · 已过滤 %d · 等待数据 %d · 无变化 %d
AH_MINIMUM|每笔最低利润
AH_RANGE|显示 %d–%d，共 %d
AH_NOMATCH|没有达到最低利润的拍卖。
BUY_BUY|购买
BUY_CHECKING|检查中…
BUY_READY|购买
BUY_SENT|购买中…
BUY_CANCEL|取消
BUY_CHECKINGNOTE|正在检查所选拍卖…
BUY_READYNOTE|价格已核实。再次点击即可购买该笔拍卖。
BUY_SENTNOTE|正在等待购买确认…
BUY_BOUGHT|购买成功。
BUY_STALE|拍卖已变更或过期，请刷新搜索。
BUY_FAILED|购买失败，请查看游戏提示。
BUY_MONEY|资金不足。
BUY_UNKNOWN|购买未确认，请检查邮箱并刷新列表。
BUY_UNAVAILABLE|该笔拍卖已失效，请检查邮箱。
BUY_RELEASE|结束等待
AH_SNIPER|持续扫描：
AH_INITIAL_SCAN|首次扫描：
AH_DISENCHANT_MATERIAL|分解材料
AH_INCLUDE_LOSSES|包含亏损
AH_MAXIMUM_LOSS_PER_LOT|每笔最大亏损
AH_ALL_MATERIALS|所有材料
AH_ITEM|物品
AH_QTY|数量
AH_DE_VALUE_LOT|每笔分解价值
AH_PROFIT|利润
AH_PROFIT_PERCENT|利润率 %
AH_DE_VALUE_PER_ITEM|单件分解价值
AH_PROFIT_EXCLUDING_DROPS_WITH_CHANCE|扣除掉率不超过1%的材料后的利润：
AH_SHOW_DISENCHANTRY_AUCTION_TAB_AFTER_RELOAD|在拍卖行显示 Disenchantry 标签页（/reload 后生效）
]=], {"zhCN"})

rows([=[
AH_SCAN|掃描
AH_STOP|停止
AH_BUYOUT|直購價
AH_HINT|顯示每筆拍賣的期望價值，不含手續費。用滾輪捲動清單，點選物品展開拍賣，點選欄位標題排序。
AH_IDLE|點選掃描。所選價格來源必須提供材料價格。
AH_BROWSE|正在載入清單…
AH_SEARCH|正在檢查候選物品…
AH_FILTERING|正在篩選價格…
AH_MONITORING|將在5秒後再次掃描。
AH_LOADING|正在載入物品資料…
AH_COMPLETE|掃描完成
AH_STOPPED|已停止，僅顯示部分結果
AH_CLOSED|拍賣場已關閉，結果可能過期
AH_UNSUPPORTED|不支援此拍賣場介面。
AH_TIMEOUT|伺服器逾時，請重新掃描。
AH_FAILED|要求失敗，請重新掃描。
AH_INTERRUPTED|其他拍賣搜尋中斷了掃描。
AH_STALLED|清單停止更新。請停止其他掃描，使用 /ed check 診斷。
AH_INCOMPLETE|部分物品缺少價格或資料。
AH_LOSSLIMIT|沒有符合虧損上限的拍賣。
AH_MATERIALEMPTY|沒有符合所選材料的拍賣。
AH_COUNTS|候選 %d/%d · 拍賣 %d · 符合 %d · 缺少資料 %d
AH_EMPTY|目前沒有可獲利的拍賣。
AH_ROUND|第%d輪 · 分組 %d · 已篩選 %d · 等待資料 %d · 無變動 %d
AH_MINIMUM|每筆最低利潤
AH_RANGE|顯示 %d–%d，共 %d
AH_NOMATCH|沒有達到最低利潤的拍賣。
BUY_BUY|購買
BUY_CHECKING|檢查中…
BUY_READY|購買
BUY_SENT|購買中…
BUY_CANCEL|取消
BUY_CHECKINGNOTE|正在檢查所選拍賣…
BUY_READYNOTE|已確認價格。再次點選即可購買該筆拍賣。
BUY_SENTNOTE|正在等待購買確認…
BUY_BOUGHT|購買成功。
BUY_STALE|拍賣已變更或過期，請重新搜尋。
BUY_FAILED|購買失敗，請查看遊戲訊息。
BUY_MONEY|金錢不足。
BUY_UNKNOWN|尚未確認購買，請檢查信箱並重新整理清單。
BUY_UNAVAILABLE|該筆拍賣已失效，請檢查信箱。
BUY_RELEASE|結束等待
AH_SNIPER|持續掃描：
AH_INITIAL_SCAN|首次掃描：
AH_DISENCHANT_MATERIAL|分解材料
AH_INCLUDE_LOSSES|包含虧損
AH_MAXIMUM_LOSS_PER_LOT|每筆最大虧損
AH_ALL_MATERIALS|所有材料
AH_ITEM|物品
AH_QTY|數量
AH_DE_VALUE_LOT|每筆分解價值
AH_PROFIT|利潤
AH_PROFIT_PERCENT|利潤率 %
AH_DE_VALUE_PER_ITEM|單件分解價值
AH_PROFIT_EXCLUDING_DROPS_WITH_CHANCE|扣除掉落率不超過1%的材料後的利潤：
AH_SHOW_DISENCHANTRY_AUCTION_TAB_AFTER_RELOAD|在拍賣場顯示 Disenchantry 分頁（/reload 後生效）
]=], {"zhTW"})

rows([=[
SHOW_SALVAGER_VALUE|Show Arcane Salvager value in tooltips|Wert mit Arcane Salvager im Tooltip anzeigen|Показывать оценку с Arcane Salvager в подсказках|Afficher la valeur avec Arcane Salvager dans les infobulles|Mostrar el valor con Arcane Salvager en la descripción|Mostra il valore con Arcane Salvager nei suggerimenti|Mostrar valor com Arcane Salvager nas dicas|툴팁에 Arcane Salvager 가치 표시|在提示中显示使用 Arcane Salvager 的估值|在提示中顯示使用 Arcane Salvager 的估值
DE_SALVAGER_VALUE|With Arcane Salvager (estimate)|Mit Arcane Salvager (Schätzung)|С Arcane Salvager (оценка)|Avec Arcane Salvager (estimation)|Con Arcane Salvager (estimación)|Con Arcane Salvager (stima)|Com Arcane Salvager (estimativa)|Arcane Salvager 적용 시 예상 가치|使用 Arcane Salvager（估值）|使用 Arcane Salvager（估值）
]=], {"enUS","deDE","ruRU","frFR","esES","itIT","ptBR","koKR","zhCN","zhTW"})

rows([=[
DE_AUTO_LOOT|Automatically loot disenchanting materials|Entzauberungsmaterial automatisch plündern|Автоматически забирать материалы распыления|Ramasser automatiquement les composants de désenchantement|Recoger automáticamente los materiales de desencantamiento|Raccogli automaticamente i materiali del disincantamento|Saquear automaticamente os materiais de desencantamento|마력 추출 재료 자동 획득|自动拾取分解材料|自動拾取分解材料
DE_TOOLTIP_MODE|Show disenchanting info in tooltips|Entzauberungsinfos im Tooltip anzeigen|Показывать информацию о распылении в подсказках|Afficher les informations de désenchantement|Mostrar información de desencantamiento|Mostra informazioni sul disincantamento|Mostrar informações de desencantamento|툴팁에 마력 추출 정보 표시|显示分解提示信息|顯示分解提示資訊
DE_ALWAYS|Always|Immer|Всегда|Toujours|Siempre|Sempre|Sempre|항상|始终|一律顯示
]=], {"enUS","deDE","ruRU","frFR","esES","itIT","ptBR","koKR","zhCN","zhTW"})

end
LoadComponent("ForeverTools", FT.disenchantry)
