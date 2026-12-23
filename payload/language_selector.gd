extends Node

const PREF = "user://sp_ru_language.cfg"
var selection := "ru"
var pending := false
var boot_font: Font
var boot_font_is_custom := false
var settings_panel: Control
var hud_nodes: Array[WeakRef] = []
var lobby_spinboxes: Array[WeakRef] = []
var hud_rules := {}
var popup_suffix := RegEx.new()
const HUD_RULES = {"help":[["^\\s*\\[\\s*([^\\n]+?),\\s+([^\\n]+?),\\s+([^\\n]+?),\\s+([^\\n]+?)\\s*\\]\\s+\\-\\s+Access\\s+inventory\\s+slots\\s*$","[ %s, %s, %s, %s ] — ячейки инвентаря",4],["^\\s*\\[\\s*([^\\n]+?)\\s*\\]\\s+\\-\\s+Open/close\\s+top\\s+\\(with\\s+empty\\s+hand\\)\\s*$","[ %s ] — открыть/закрыть крышку (пустой рукой)",1],["^\\s*\\[\\s*Press/hold\\s+([^\\n]+?)\\s*\\]\\s+\\-\\s+Drop/throw\\s+item\\s*$","[ Нажми/удерживай %s ] — бросить предмет",1],["^\\s*\\[\\s*([^\\n]+?)\\s*\\]\\s+\\-\\s+Spin\\s+cylinder/load\\s+ammo\\s*$","[ %s ] — вращать барабан/зарядить",1],["^\\s*\\[\\s*([^\\n]+?)\\s*\\]\\s+\\-\\s+Withdrawl/deposit\\s+money\\s*$","[ %s ] — снять/внести деньги",1],["^\\s*\\[\\s*([^\\n]+?)\\s*\\]\\s+\\-\\s+Inspect\\s+wallet\\s+contents\\s*$","[ %s ] — осмотреть содержимое кошелька",1],["^\\s*\\[\\s*Hold\\s+([^\\n]+?)\\s*\\]\\s+\\-\\s+Swap\\s+arm\\s+priority\\s*$","[ Удерживай %s ] — сменить активную руку",1],["^\\s*\\[\\s*([^\\n]+?)\\s*\\]\\s+\\-\\s+Save\\s+photo\\s+to\\s+gallery\\s*$","[ %s ] — сохранить фото в галерею",1],["^\\s*\\[\\s*Hold\\s+([^\\n]+?)\\s*\\]\\s+\\-\\s+Use\\s+hand\\s+signals\\s*$","[ Удерживай %s ] — жесты",1],["^\\s*\\[\\s*([^\\n]+?)/([^\\n]+?)/([^\\n]+?)/([^\\n]+?)\\s*\\]\\s+\\-\\s+Move\\s+Around\\s*$","[ %s/%s/%s/%s ] — движение",4],["^\\s*\\[\\s*([^\\n]+?)\\s*\\]\\s+\\-\\s+Load/unload\\s+magazine\\s*$","[ %s ] — вставить/извлечь магазин",1],["^\\s*\\[\\s*([^\\n]+?)\\s*\\]\\s+\\-\\s+Swap\\s+items\\s+in\\s+hands\\s*$","[ %s ] — поменять предметы в руках",1],["^\\s*\\[\\s*([^\\n]+?)\\s+\\+\\s+([^\\n]+?)\\s*\\]\\s+\\-\\s+Launch\\s+grenade\\s*$","[ %s + %s ] — выстрелить гранатой",2],["^\\s*\\[\\s*Hold\\s+([^\\n]+?)\\s*\\]\\s+\\-\\s+Use\\s+voice\\s+chat\\s*$","[ Удерживай %s ] — голосовой чат",1],["^\\s*\\[\\s*([^\\n]+?)\\s*\\]\\s+\\-\\s+Shake/rotate\\s+object\\s*$","[ %s ] — трясти/вращать предмет",1],["^\\s*\\[\\s*Hold\\s+([^\\n]+?)\\s*\\]\\s+\\-\\s+Unlock\\s+camera\\s*$","[ Удерживай %s ] — разблокировать камеру",1],["^\\s*\\[\\s*Hold/Release\\s+([^\\n]+?)\\s*\\]\\s+\\-\\s+Jump\\s*$","[ Удерживай/отпусти %s ] — прыжок",1],["^\\s*\\[\\s*([^\\n]+?)\\s*\\]\\s+\\-\\s+Dial\\s+phone\\s+number\\s*$","[ %s ] — набрать номер телефона",1],["^\\s*\\[\\s*([^\\n]+?)\\s*\\]\\s+\\-\\s+Access\\s+inventory\\s*$","[ %s ] — инвентарь",1],["^\\s*\\[\\s*([^\\n]+?)\\s*\\]\\s+\\-\\s+Cycle\\s+pitch\\s+mode\\s*$","[ %s ] — сменить тон",1],["^\\s*\\[\\s*([^\\n]+?)\\s*\\]\\s+\\-\\s+Take\\s+out\\s+object\\s*$","[ %s ] — достать предмет",1],["^\\s*\\[\\s*([^\\n]+?)\\s*\\]\\s+\\-\\s+Reset\\s+placement\\s*$","[ %s ] — сбросить размещение",1],["^\\s*\\[\\s*([^\\n]+?)\\s*\\]\\s+\\-\\s+([^\\n]+?)\\s+\\(right\\s+hand\\)\\s*$","[ %s ] — %s (правая рука)",2],["^\\s*\\[\\s*Hold\\s+([^\\n]+?)\\s*\\]\\s+\\-\\s+Blindfire\\s*$","[ Удерживай %s ] — стрельба вслепую",1],["^\\s*\\[\\s*([^\\n]+?)\\s*\\]\\s+\\-\\s+([^\\n]+?)\\s+\\(left\\s+hand\\)\\s*$","[ %s ] — %s (левая рука)",2],["^\\s*\\[\\s*([^\\n]+?)\\s*\\]\\s+\\-\\s+Open\\s+cylinder\\s*$","[ %s ] — открыть барабан",1],["^\\s*\\[\\s*([^\\n]+?)\\s*\\]\\s+\\-\\s+Crouch/get\\s+up\\s*$","[ %s ] — присесть/встать",1],["^\\s*\\[\\s*([^\\n]+?)\\s*\\]\\s+\\-\\s+Use\\s+text\\s+chat\\s*$","[ %s ] — текстовый чат",1],["^\\s*\\[\\s*([^\\n]+?)\\s*\\]\\s+\\-\\s+Rev/turn\\s+off\\s*$","[ %s ] — включить/выключить",1],["^\\s*\\[\\s*([^\\n]+?)\\s*\\]\\s+\\-\\s+Rack\\s+weapon\\s*$","[ %s ] — передёрнуть затвор",1],["^\\s*\\[\\s*([^\\n]+?)\\s*\\]\\s+\\-\\s+Open\\s+barrel\\s*$","[ %s ] — открыть ствол",1],["^\\s*\\[\\s*([^\\n]+?)/([^\\n]+?)\\s*\\]\\s+\\-\\s+Aim/run\\s*$","[ %s/%s ] — прицеливание/бег",2],["^\\s*\\[\\s*([^\\n]+?)\\s*\\]\\s+\\-\\s+Interact\\s*$","[ %s ] — взаимодействовать",1],["^\\s*\\[\\s*([^\\n]+?)\\s*\\]\\s+\\-\\s+Pull\\s+pin\\s*$","[ %s ] — выдернуть чеку",1],["^\\s*\\[\\s*([^\\n]+?)\\s*\\]\\s+\\-\\s+Uncap\\s*$","[ %s ] — снять колпачок",1],["^\\s*\\[\\s*([^\\n]+?)\\s*\\]\\s+\\-\\s+Kick\\s*$","[ %s ] — ударить ногой",1]],"tutorial":[["^\\s*The\\s+weapons\\s+you\\s+got\\s+from\\s+your\\s+kit\\s+are\\s+automatically\\s+put\\s+into\\s+your\\s+hotbar\\s+slots\\.\\s+Press\\s+([^\\n]+?),\\s+([^\\n]+?),\\s+([^\\n]+?),\\s+or\\s+([^\\n]+?)\\s+to\\s+bring\\s+an\\s+item\\s+from\\s+your\\s+hotbar\\s+to\\s+your\\s+hands\\s+and\\s+vice\\s+versa\\.\\s+Hold\\s+([^\\n]+?)\\s+to\\s+view\\s+your\\s+inventory,\\s+here\\s+you\\s+can\\s+put\\s+any\\s+item\\s+in\\s+any\\s+slot,\\s+try\\s+clicking\\s+and\\s+dragging\\s+them\\s+around\\.\\s*$","Предметы из набора автоматически помещаются в ячейки быстрого доступа. Нажми %s, %s, %s или %s, чтобы взять предмет из ячейки или убрать обратно. Удерживай %s, чтобы открыть инвентарь; перетаскивай предметы между ячейками мышью.",5],["^\\s*When\\s+holding\\s+a\\s+weapon,\\s+press\\s+([^\\n]+?)\\s+to\\s+take\\s+out/put\\s+away\\s+a\\s+compatible\\s+magazine\\.\\s+Then\\s+press\\s+([^\\n]+?)\\s+to\\s+load/unload\\s+the\\s+magazine,\\s+and\\s+([^\\n]+?)\\s+to\\s+rack\\s+the\\s+gun\\.\\s+Check\\s+the\\s+help\\s+menu\\s+on\\s+the\\s+right\\s+for\\s+more\\s+information\\-\\s+not\\s+all\\s+weapons\\s+work\\s+the\\s+same\\.\\s*$","С оружием в руках нажми %s, чтобы достать или убрать подходящий магазин. Затем %s — вставить или извлечь магазин, %s — передёрнуть затвор. Подсказки справа помогут разобраться: оружие в игре устроено по-разному.",3],["^\\s*In\\s+a\\s+real\\s+game,\\s+SMOG\\s+would\\s+exchange\\s+this\\s+duffel\\s+bag\\s+for\\s+the\\s+hostage\\.\\s+Inspect\\s+it\\s+with\\s+([^\\n]+?)/([^\\n]+?)\\s+to\\s+see\\s+how\\s+much\\s+cash\\s+is\\s+inside,\\s+it\\s+can\\s+vary\\s+from\\s+500P\\s+to\\s+4000P\\.\\s+Money\\s+can\\s+be\\s+taken\\s+in\\s+and\\s+out\\s+with\\s+([^\\n]+?)\\s+while\\s+inspecting\\s+to\\s+adjust\\s+the\\s+deal\\.\\s*$","В обычном матче СМОГ обменял бы эту сумку на заложника. Осмотри её клавишами %s/%s: внутри от 500 до 4000Р. При осмотре клавиша %s позволяет добавлять и вынимать деньги для сделки.",3],["^\\s*This\\s+is\\s+your\\s+wallet\\.\\s+Make\\s+a\\s+deposit\\s+or\\s+withdrawl\\s+with\\s+([^\\n]+?)\\.\\s+How\\s+much\\s+cash\\s+you\\s+currently\\s+have\\s+can\\s+be\\s+seen\\s+in\\s+the\\s+upper\\s+left\\s+corner\\s+while\\s+holding\\s+([^\\n]+?)\\.\\s+Don't\\s+lose\\s+it\\.\\s+Put\\s+some\\s+extra\\s+cash\\s+in\\s+the\\s+duffel\\s+bag\\s+if\\s+you're\\s+feeling\\s+generous\\.\\s*$","Это твой кошелёк. Внести или снять деньги можно клавишей %s. Сумма видна в левом верхнем углу при удержании %s. Не потеряй его. Можешь положить лишние деньги в сумку, если хочешь поделиться.",2],["Arrest the VIP (the one without the balaclava). Killing him outright will result in a loss, try to cripple him and go in for the arrest. You and your teammates will respawn in waves with better and better weaponry each time.","Арестуйте VIP-персону (без балаклавы). Если он погибнет, вы проиграете. Постарайтесь взять его живым. Вы с товарищами будете возвращаться в бой волнами, получая лучшее снаряжение.",0],["^\\s*Pick\\s+up\\s+items\\s+with\\s+([^\\n]+?)\\s+and\\s+drop\\s+them\\s+with\\s+([^\\n]+?)\\.\\s+If\\s+you\\s+are\\s+holding\\s+a\\s+usable\\s+item,\\s+like\\s+a\\s+gun\\s+or\\s+bandage,\\s+([^\\n]+?)\\s+uses\\s+the\\s+item\\s+in\\s+your\\s+right\\s+hand\\s+and\\s+([^\\n]+?)\\s+uses\\s+the\\s+item\\s+in\\s+your\\s+left\\.\\s+Press\\s+([^\\n]+?)\\s+to\\s+swap\\s+items\\s+between\\s+your\\s+hands\\.\\s*$","Подбирай предметы клавишей %s, бросай клавишей %s. \nЕсли держишь используемый предмет, например оружие или бинт, \n%s использует предмет в правой руке, а %s — в левой. \nНажми %s, чтобы поменять предметы местами.",5],["^\\s*When\\s+you\\s+fall,\\s+your\\s+body\\s+enters\\s+a\\s+ragdoll\\-like\\s+state\\.\\s+You\\s+can\\s+hold\\s+([^\\n]+?)\\s+to\\s+get\\s+back\\s+up\\s+or,\\s+if\\s+you\\s+want\\s+to\\s+crawl,\\s+use\\s+([^\\n]+?)\\s+and\\s+([^\\n]+?)\\s+to\\s+grab\\s+the\\s+ground\\s+with\\s+both\\s+hands\\s+and\\s+pull\\s+yourself\\s+forward\\.\\s+Press\\s+([^\\n]+?)\\s+to\\s+forcibly\\s+ragdoll\\.\\s*$","При падении тело становится мягким. Удерживай %s, чтобы подняться, или ползи, используя %s и %s для захвата земли обеими руками. Нажми %s, чтобы обмякнуть.",4],["^\\s*You\\s+are\\s+now\\s+spectating\\s+through\\s+a\\s+security\\s+camera\\.\\s+Use\\s+your\\s+movement\\s+inputs\\s+to\\s+take\\s+manual\\s+control\\s+and\\s+click\\s+on\\s+other\\s+cameras\\s+to\\s+swap\\s+to\\s+them\\.\\s+To\\s+return\\s+to\\s+the\\s+team\\s+select\\s+menu,\\s+hold\\s+([^\\n]+?)\\s+and\\s+press\\s+“SKIP\\s+TIMER”\\.\\s*$","Ты смотришь через камеру наблюдения. Используй клавиши передвижения для ручного управления и нажимай на другие камеры для переключения. Чтобы вернуться к выбору команды, удерживай %s и нажми «ПРОПУСТИТЬ ТАЙМЕР».",1],["^\\s*Exchange\\s+this\\s+duffel\\s+bag\\s+for\\s+the\\s+hostage\\.\\s+Inspect\\s+it\\s+with\\s+([^\\n]+?)/([^\\n]+?)\\s+to\\s+see\\s+how\\s+much\\s+cash\\s+is\\s+inside,\\s+it\\s+can\\s+vary\\s+from\\s+500P\\s+to\\s+4000P\\.\\s+Money\\s+can\\s+be\\s+taken\\s+in\\s+and\\s+out\\s+with\\s+([^\\n]+?)\\s+while\\s+inspecting\\s+to\\s+adjust\\s+the\\s+deal\\.\\s*$","Обменяй эту сумку на заложника. Осмотри её клавишами %s/%s: внутри от 500 до 4000Р. При осмотре клавиша %s позволяет добавлять и вынимать деньги для сделки.",3],["^\\s*Depot\\s+this\\s+duffel\\s+bag\\s+at\\s+the\\s+'SECURE\\s+CASH'\\s+objective\\s+marker,\\s+or\\s+negotiate\\s+for\\s+more\\.\\s+The\\s+bag\\s+spawns\\s+with\\s+a\\s+random\\s+amount\\s+of\\s+cash\\s+between\\s+500P\\s+and\\s+4000P\\.\\s+Inspect\\s+with\\s+([^\\n]+?)/([^\\n]+?)\\s+to\\s+see\\s+how\\s+much\\s+is\\s+inside\\.\\s*$","Отнеси сумку к точке «ЗАБРАТЬ ДЕНЬГИ» или договорись о большей сумме. В ней случайная сумма от 500 до 4000Р. Осмотри её клавишами %s/%s.",2],["^\\s*This\\s+is\\s+the\\s+briefing\\s+menu\\.\\s+Read\\s+the\\s+brief,\\s+pick\\s+a\\s+kit,\\s+and\\s+buy\\s+some\\s+equipment\\.\\s+You\\s+can\\s+close\\s+and\\s+reopen\\s+this\\s+menu\\s+with\\s+([^\\n]+?)\\.\\s+In\\s+a\\s+real\\s+game,\\s+you’ll\\s+only\\s+be\\s+able\\s+to\\s+access\\s+this\\s+menu\\s+during\\s+setup\\s+time\\.\\s*$","Это меню инструктажа. Прочти задачу, выбери набор и купи снаряжение. Закрыть и открыть меню снова можно клавишей %s. В обычной игре меню доступно только на подготовке.",1],["^\\s*Inspect\\s+the\\s+hostage's\\s+wallet\\s+with\\s+([^\\n]+?)\\s+to\\s+determine\\s+his\\s+value\\.\\s+Hostages\\s+that\\s+seem\\s+wealthier\\s+go\\s+for\\s+higher\\s+prices\\s+\\(max\\s+4000P,\\s+min\\s+500P\\)\\.\\s+It\\s+can\\s+be\\s+given\\s+to\\s+SMOG\\s+for\\s+them\\s+to\\s+inspect\\s+too\\.\\s*$","Осмотри кошелёк заложника клавишей %s, чтобы узнать его стоимость. Чем он богаче, тем выше выкуп (максимум 4000Р, минимум 500Р). Кошелёк можно передать СМОГ для осмотра.",1],["^\\s*Dial\\s+a\\s+number\\s+with\\s+([^\\n]+?)!\\s+After\\s+dialing\\s+the\\s+phone\\s+will\\s+start\\s+ringing,\\s+hold\\s+it\\s+up\\s+to\\s+your\\s+ear\\s+with\\s+([^\\n]+?)/([^\\n]+?)\\s+to\\s+complete\\s+the\\s+call!\\s+Make\\s+sure\\s+to\\s+stay\\s+near\\s+the\\s+'ESCORT\\s+VIP'\\s+objective\\s+marker\\.\\s*$","Набери номер клавишей %s! Когда телефон зазвонит, поднеси его к уху с помощью %s/%s, чтобы завершить звонок. Оставайся рядом с точкой «СОПРОВОДИТЬ VIP».",3],["You are the VIP! You have a lot more health. Get to the 'ESCORT VIP' objective markers and make a call using the phone in your inventory when you get there. Make 3 calls to win.","Ты VIP! У тебя гораздо больше здоровья. Доберись до точек «СОПРОВОДИТЬ VIP» и позвони с телефона в инвентаре. Три звонка принесут победу.",0],["^\\s*Pull\\s+the\\s+grenade’s\\s+pin\\s+with\\s+([^\\n]+?)\\.\\s+Press\\s+and\\s+hold\\s+([^\\n]+?)\\s+to\\s+start\\s+throwing\\.\\s+Drag\\s+your\\s+mouse\\s+up\\s+and\\s+down\\s+to\\s+throw\\s+it\\s+overhandedly\\s+or\\s+underhandedly\\.\\s+Release\\s+([^\\n]+?)\\s+to\\s+actually\\s+throw\\.\\s*$","В игре нажми %s, чтобы подготовить гранату. Удерживай %s, чтобы выбрать бросок. Отпусти %s для броска.",3],["^\\s*([^\\n]+?)\\s+to\\s+enter\\s+aiming\\s+mode\\.\\s+This\\s+will\\s+enable\\s+the\\s+crosshair\\s+and\\s+slightly\\s+improve\\s+accuracy\\.\\s+([^\\n]+?)\\s+to\\s+return\\s+to\\s+normal,\\s+and\\s+([^\\n]+?)\\s+again\\s+while\\s+moving\\s+forward\\s+to\\s+start\\s+running\\.\\s*$","%s — режим прицеливания. \nВ нём появляется прицел и повышается точность. \n%s — вернуться к обычному режиму; нажми %s ещё раз на ходу, чтобы побежать.",3],["Escort the VIP to the 'ESCORT VIP' objective markers where he will make a call. When the VIP makes 3 calls you win. Waves of SMOG officers will try to stop you.","Сопроводите VIP к точкам «СОПРОВОДИТЬ VIP», где он совершит звонок. После трёх звонков вы победите. Бойцы СМОГ будут пытаться остановить вас.",0],["^\\s*This\\s+is\\s+your\\s+wallet\\.\\s+Make\\s+a\\s+deposit\\s+or\\s+withdrawl\\s+with\\s+([^\\n]+?)\\.\\s+How\\s+much\\s+cash\\s+you\\s+currently\\s+have\\s+can\\s+be\\s+seen\\s+in\\s+the\\s+upper\\s+left\\s+corner\\s+while\\s+holding\\s+([^\\n]+?)\\.\\s+Don't\\s+lose\\s+it\\.\\s*$","Это твой кошелёк. Внести или снять деньги можно клавишей %s. Сумма видна в левом верхнем углу при удержании %s. Не потеряй его.",2],["^\\s*Inspect\\s+the\\s+hostage's\\s+wallet\\s+with\\s+([^\\n]+?)\\s+to\\s+determine\\s+his\\s+value\\.\\s+Hostages\\s+that\\s+seem\\s+wealthier\\s+go\\s+for\\s+higher\\s+prices\\s+\\(max\\s+4000P,\\s+min\\s+500P\\)\\.\\s*$","Осмотри кошелёк заложника клавишей %s, чтобы узнать его стоимость. Чем он богаче, тем выше выкуп (максимум 4000Р, минимум 500Р).",1],["^\\s*Grab\\s+the\\s+hostage\\s+with\\s+([^\\n]+?)/([^\\n]+?)\\s+and\\s+shake\\s+him\\s+down\\s+with\\s+([^\\n]+?)\\s+to\\s+take\\s+his\\s+wallet\\.\\s+It\\s+will\\s+provide\\s+valuable\\s+information\\.\\s*$","Схвати заложника клавишами %s/%s и обыщи его клавишей %s, чтобы получить кошелёк. В нём важная информация.",3],["^\\s*In\\s+FREEPLAY,\\s+all\\s+players\\s+can\\s+open\\s+up\\s+the\\s+admin\\s+menu\\s+with\\s+([^\\n]+?)\\s+to\\s+spawn\\s+in\\s+any\\s+item,\\s+and\\s+to\\s+respawn\\s+when\\s+killed\\.\\s*$","В СВОБОДНОЙ ИГРЕ все могут открыть меню администратора клавишей %s, создавать предметы и возрождаться.",1],["Photos you take with the camera will be saved to your gallery. Check out the gallery on the main menu!","Снимки с камеры сохраняются в галерее. Открой её в главном меню!",0],["Medkits won't stop bleeding, but will bring you back from the brink if you’ve taken heavy damage.","Аптечка не остановит кровотечение, но поможет при тяжёлых ранениях.",0],["Bandages will stop your bleeding, allowing you to slowly heal back to full health.","Бинты останавливают кровотечение и позволяют постепенно восстановить здоровье.",0],["This isn't your wallet, but keep it in your inventory for safekeeping.","Это не твой кошелёк, но сохрани его в инвентаре.",0],["Stimulants prevent you from losing consciousness. Don’t take too many.","Стимуляторы помогают не потерять сознание в игре. Не переборщи.",0],["Money... keep it safe. Take out your wallet and put it inside.","Деньги... береги их. Достань кошелёк и положи их внутрь.",0],["^\\s*Hold\\s+down\\s+([^\\n]+?)/([^\\n]+?)\\s+to\\s+freely\\s+swing\\s+melee\\s+weapons\\s+around\\.\\s*$","Удерживай %s/%s, чтобы свободно размахивать предметом ближнего боя.",2],["Join SMOG or Zelenomash and click “START ROUND”.","Присоединись к СМОГ или «Зеленомашу» и нажми «НАЧАТЬ РАУНД».",0],["[ F1 ] - Next tip","[ F1 ] — следующая подсказка",0],["^\\s*\\[\\s*([^\\n]+?)\\s*\\]\\s+\\-\\s+Next\\s+tip\\s*$","[ %s ] — следующая подсказка",1],["[ F1 ] - Dismiss","[ F1 ] — закрыть",0],["Next tip","Следующая подсказка",0],["^\\s*Look\\s+around\\s+the\\s+level\\s+and\\s+try\\s+out\\s+some\\s+of\\s+the\\s+equipment\\s+in\\s+the\\s+briefing\\s+menu\\s+\\(([^\\n]+?)\\)\\.\\s+Also,\\s+check\\s+out\\s+the\\s+door\\s+under\\s+the\\s+flashing\\s+light\\.\\.\\.\\s*$","Осмотрись и опробуй снаряжение в меню инструктажа (%s). Посмотри на дверь под мигающей лампой...",1],["^\\s*The\\s+hostage\\s+you\\s+just\\s+killed\\s+was\\s+worth\\s+([^\\n]+?)P\\.\\s+Do\\s+you\\s+think\\s+you\\s+could\\s+have\\s+figured\\s+that\\s+out\\?\\s+Go\\s+up\\s+to\\s+the\\s+door\\s+again\\s+to\\s+spawn\\s+another\\s+one\\.\\s*$","Заложник стоил %sР. \nКак думаешь, можно было это выяснить заранее? \nПодойди опять к двери, чтобы появился следующий.",1],["^\\s*The\\s+hostage,\\s+like\\s+all\\s+humans,\\s+can\\s+be\\s+pickpocketed\\.\\s+Grab\\s+him\\s+with\\s+([^\\n]+?)\\s+and/or\\s+([^\\n]+?)\\s+and\\s+shake\\s+him\\s+down\\s+by\\s+repeatedly\\s+pressing\\s+([^\\n]+?)\\.\\s+In\\s+the\\s+actual\\s+game,\\s+you\\s+can\\s+steal\\s+wallets\\s+and\\s+money\\s+from\\s+other\\s+people\\s+like\\s+this\\s+for\\s+extra\\s+points\\s+and\\s+extra\\s+cash\\.\\s+Wallets\\s+will\\s+also\\s+drop\\s+on\\s+death\\.\\s*$","В игре кошельки можно забирать у заложников: схвати его клавишами %s и/или %s, затем многократно нажимай %s. За кошельки и деньги начисляются дополнительные очки и деньги. Кошельки также выпадают при гибели персонажа.",3],["^\\s*\\[\\s*([^\\]\\n]+?)\\s*\\]\\s*-\\s*Dismiss\\s*$","[ %s ] - закрыть",1]],"items":[["^\\s*\\[\\s*([^\\n]+?)\\s*\\]\\s+SAIGA\\s+AMMO\\s*$","[ %s ] МАГАЗИН «САЙГИ»",1],["SAIGA AMMO","МАГАЗИН «САЙГИ»",0],["SAIGA","САЙГА",0],["TT-33","ТТ-33",0]],"interaction":[["[E] - Push\n[Shift + E] - Pull","[E] — толкать\n[Shift + E] — тянуть",0],["^\\s*\\[\\s*([^\\n]+?)\\s*\\]\\s+SAIGA\\s+AMMO\\s*$","[ %s ] МАГАЗИН «САЙГИ»",1],["^\\s*\\[\\s*([^\\n]+?)\\s*\\]\\s+\\-\\s+Pick\\s+up\\s*$","[ %s ] — подобрать",1],["[ E ] - Toggle","[ E ] — переключить",0],["[E] - Pick up","[E] — подобрать",0],["[ E ] - Knock","[ E ] — постучать",0],["[E] - Toggle","[E] — переключить",0]],"pause":[["^\\s*([^\\n]+?)\\s+\\(([^\\n]+?)\\)\\s+\\-\\s+CLICK\\s+TO\\s+UNBAN\\s*$","%s (%s) — нажми, чтобы снять блокировку",2],["TIP: It's my birthday!","СОВЕТ: Сегодня мой день рождения!",0],["TIP: there is nothing.","СОВЕТ: здесь ничего нет.",0]],"inventory_prompt":[["^\\s*\\[\\s*([^\\]\\n]+?)\\s*\\]\\s*PUT\\s+AWAY\\s*$","[ %s ] УБРАТЬ",1],["PUT AWAY","УБРАТЬ",0]],"server_status":[["Lobby no longer exists.","Лобби больше не существует.",0],["^\\s*LOBBY\\s+OWNER\\s+UPDATED!\\s+new\\s+owner:\\s+([^\\n]+?)\\s*$","ХОСТ ЛОББИ ИЗМЕНИЛСЯ: %s",1],["^\\s*Trying\\s+to\\s+reconnect\\s+to\\s+([^\\n]+?)\\.\\.\\.\\s*$","Повторное подключение к %s...",1],["Already in a lobby!","Ты уже в лобби!",0],["Already in this lobby!","Ты уже в этом лобби!",0],["Joined lobby!","Подключился к лобби!",0],["This lobby no longer exists.","Лобби больше не существует.",0],["You don't have permission to join this lobby.","У тебя нет разрешения войти в это лобби.",0],["The lobby is now full.","Лобби заполнено.",0],["Something unexpected happened!","Произошло что-то неожиданное!",0],["You are banned from this lobby.","Ты заблокирован в этом лобби.",0],["You cannot join due to having a limited account.","Не удалось подключиться: у аккаунта ограниченные возможности.",0],["This lobby is locked or disabled.","Лобби закрыто или отключено.",0],["This lobby is community locked.","Лобби доступно только сообществу.",0],["A user in the lobby has blocked you from joining.","Один из участников лобби запретил тебе вход.",0],["A user you have blocked is in the lobby.","В лобби находится заблокированный тобой пользователь.",0],["^\\s*Failed\\s+to\\s+join\\s+lobby\\s+for\\s+reason:\\s+([^\\n]+?)\\s+Please\\s+retry\\.\\s*$","Не удалось подключиться к лобби: %s. Попробуй ещё раз.",1],["^\\s*([^\\n]+?)\\s+has\\s+requested\\s+entry\\.\\s*$","%s запросил вход.",1],["^\\s*([^\\n]+?)\\s+has\\s+been\\s+denied\\s+entry\\.\\s*$","%s отказано во входе.",1],["^\\s*([^\\n]+?)\\s+has\\s+been\\s+waitlisted\\s+for\\s+entry\\.\\s*$","%s добавлен в список ожидания.",1],["^\\s*([^\\n]+?)\\s+is\\s+trying\\s+to\\s+join\\.\\.\\.\\s*$","%s пытается подключиться...",1],["^\\s*([^\\n]+?)\\s+has\\s+been\\s+granted\\s+entry\\.\\s*$","%s разрешён вход.",1],["^\\s*Joining\\s+([^\\n]+?)'s\\s+lobby\\.\\.\\.\\s*$","Подключение к лобби %s...",1],["Cannot leave lobby- not in a lobby!","Нельзя выйти: ты не в лобби!",0],["Left lobby!","Вышел из лобби!",0],["^\\s*([^\\n]+?)\\s+joined\\.\\s*$","%s присоединился.",1],["Lobby host disconnected.","Хост лобби отключился.",0],["^\\s*([^\\n]+?)\\s+left\\.\\s*$","%s вышел.",1],["^\\s*([^\\n]+?)\\s+was\\s+kicked\\.\\s*$","%s исключён.",1],["^\\s*([^\\n]+?)\\s+was\\s+banned\\.\\s*$","%s заблокирован.",1],["Kicked from lobby.","Исключён из лобби.",0],["^\\s*\\(([^\\n]+?)\\s+lost\\s+connection\\.\\.\\.\\)\\s*$","(%s потерял соединение...)",1],["^\\s*([^\\n]+?)\\s+lost\\s+connection\\s*$","%s потерял соединение",1],["Lost connection to host.","Соединение с хостом потеряно.",0],["^\\s*\\(([^\\n]+?)\\s+was\\s+kicked\\.\\.\\.\\)\\s*$","(%s исключён...)",1],["^\\s*([^\\n]+?)\\s+was\\s+kicked\\s*$","%s исключён",1],["Banned from lobby.","Ты заблокирован в лобби.",0],["^\\s*\\(([^\\n]+?)\\s+was\\s+banned\\.\\.\\.\\)\\s*$","(%s заблокирован...)",1],["^\\s*([^\\n]+?)\\s+was\\s+banned\\s*$","%s заблокирован",1],["Denied entry from lobby.","Во входе в лобби отказано.",0],["^\\s*([^\\n]+?)\\s+was\\s+denied\\s+entry\\s*$","%s отказано во входе",1],["Timed out!","Время ожидания истекло!",0],["^\\s*([^\\n]+?)\\s+has\\s+arrived\\.\\s*$","%s прибыл.",1],["^\\s*([^\\n]+?)\\s+is\\s+now\\s+here\\.\\s*$","%s теперь здесь.",1],["^\\s*([^\\n]+?)\\s+has\\s+entered\\.\\s*$","%s вошёл.",1],["^\\s*([^\\n]+?)\\s+ran\\s+away\\.\\s*$","%s сбежал.",1],["^\\s*([^\\n]+?)\\s+is\\s+gone\\.\\s*$","%s ушёл.",1],["^\\s*([^\\n]+?)\\s+exited\\.\\s*$","%s вышел.",1],["You just hid the hud with F2, by the way. Press F2 again to show the hud.","Ты скрыл интерфейс клавишей F2. Нажми F2 снова, чтобы показать его.",0],["Achievements have been disabled.","Достижения отключены.",0],["Failed to save photo","Не удалось сохранить фото.",0],["Saved photo to gallery!","Фото сохранено в галерею!",0],["A round is in progress. You will automatically join when the round is over. Please wait...\n\nTime left ~190s","Раунд уже идёт. Ты автоматически подключишься после окончания. Подожди...\n\nОсталось около 190 с",0],["^\\s*A\\s+round\\s+is\\s+in\\s+progress\\.\\s+You\\s+will\\s+automatically\\s+join\\s+when\\s+the\\s+round\\s+is\\s+over\\.\\s+Please\\s+wait\\.\\.\\.\\s+Time\\s+left:\\s+([^\\n]+?)\\s+\\(or\\s+sooner\\)\\s*$","Раунд уже идёт. Ты автоматически подключишься после окончания. Подожди...\n\nОсталось: %s (или меньше)",1],["^\\s*Wasn't\\s+able\\s+to\\s+create\\s+lobby:\\s+([^\\n]+?)\\s+You\\s+may\\s+be\\s+offline\\s+on\\s+Steam\\.\\s*$","Не удалось создать лобби: %s.\n\nВозможно, Steam находится офлайн.",1],["^\\s*Attempting\\s+to\\s+join\\s+lobby\\s+([^\\n]+?)\\s*$","Подключение к лобби %s",1],["^\\s*Created\\s+a\\s+lobby:\\s+([^\\n]+?)\\s*$","Лобби создано: %s",1],["^\\s*Steam\\s+failed\\s+to\\s+initialize:\\s+([^\\n]+?)\\s*$","Не удалось запустить Steam: %s",1]]}
const HUD_ACTIONS = {"Detonate": "Взорвать", "Make a call": "Позвонить", "Swing": "Взмах", "Shoot": "Стрелять", "Saw": "Пила", "Drill": "Дрель", "Start fuse": "Запустить запал", "Inspect": "Осмотреть", "Drink": "Выпить", "Use item": "Использовать предмет", "Place": "Разместить", "Grab": "Схватить"}
const BOOT_FONT = "res://assets/theme/fonts/Graph-35-pix.ttf"

func _ready():
	var config := ConfigFile.new()
	if config.load(PREF) == OK:
		selection = str(config.get_value("language", "locale", "ru"))
	if selection not in ["ru", "en"]:
		selection = "ru"
	TranslationServer.set_locale(selection)
	var custom := FontFile.new()
	var custom_path: String = str(get_script().resource_path).get_base_dir().path_join("ZelTerminalMono-Regular.ttf")
	if FileAccess.file_exists(custom_path) and custom.load_dynamic_font(custom_path) == OK:
		boot_font = custom
		boot_font_is_custom = true
	elif ResourceLoader.exists(BOOT_FONT):
		boot_font = load(BOOT_FONT) as Font
	process_priority = 1000
	_compile_hud_rules()
	get_tree().node_added.connect(_on_node_added)
	for n in get_tree().root.find_children("*", "Label", true, false):
		_register_hud_label(n)
	for n in get_tree().root.find_children("*", "RichTextLabel", true, false):
		_register_hud_label(n)
	for spin in get_tree().root.find_children("*", "SpinBox", true, false):
		_register_lobby_spinbox(spin)
	_queue_scan()

func _on_node_added(n: Node):
	if n is SpinBox:
		call_deferred("_register_lobby_spinbox",n)
	if n is Label or n is RichTextLabel:
		call_deferred("_maybe_apply_intro_font", n)
		call_deferred("_register_hud_label", n)
	if n is Label and n.name == "Label":
		_queue_scan()

func _queue_scan():
	if pending:
		return
	pending = true
	call_deferred("_scan")

func _scan():
	pending = false
	if boot_font != null:
		for intro in get_tree().root.find_children("*", "Label", true, false):
			_maybe_apply_intro_font(intro)
		for intro in get_tree().root.find_children("*", "RichTextLabel", true, false):
			_maybe_apply_intro_font(intro)
	for node in get_tree().root.find_children("*", "Label", true, false):
		if not is_instance_valid(node) or node.text != "GAMEPLAY" or not str(node.get_path()).ends_with("/base_panel/HBoxContainer2/gameplay/vbox/Label"):
			continue
		var container := node.get_parent()
		if not container is BoxContainer:
			continue
		var panel := container.get_parent().get_parent() as Control
		if panel != null:
			_wire_settings(panel)
		if container.get_node_or_null("SP_LanguageRow") != null:
			continue
		_add_row(container, node)

func _add_row(container: Node, heading: Label):
	var row := HBoxContainer.new()
	row.name = "SP_LanguageRow"
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	var label := Label.new()
	label.name = "LanguageLabel"
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.text = "Язык" if selection == "ru" else "Language"
	var options := OptionButton.new()
	options.name = "LanguageOptions"
	options.add_item("Русский", 0)
	options.add_item("English", 1)
	options.select(0 if selection == "ru" else 1)
	var example := container.get_node_or_null("../../video/vbox/graphics_optionbutton") as OptionButton
	if example != null:
		options.theme = example.theme
		options.theme_type_variation = example.theme_type_variation
		for prop in example.get_property_list():
			var key := str(prop.name)
			if key.begins_with("theme_override_") and example.get(key) != null:
				options.set(key, example.get(key))
	row.add_child(label)
	row.add_child(options)
	container.add_child(row)
	container.move_child(row, heading.get_index() + 1)
	options.item_selected.connect(_language_changed.bind(label))

func _language_changed(index: int, label: Label):
	selection = "ru" if index == 0 else "en"
	TranslationServer.set_locale(selection)
	label.text = "Язык" if selection == "ru" else "Language"
	var config := ConfigFile.new()
	config.set_value("language", "locale", selection)
	config.save(PREF)
	_sync_settings_text()
	_refresh_intro_fonts()


func _with_intro_fallback(original: Font, fallback: Font) -> Font:
	if boot_font_is_custom:
		return fallback
	if original == null:
		return fallback
	var variation := FontVariation.new()
	variation.base_font = original
	var fallbacks: Array[Font] = [fallback]
	variation.fallbacks = fallbacks
	return variation

func _maybe_apply_intro_font(node: Node):
	if boot_font == null or selection != "ru" or not is_instance_valid(node) or not node.is_inside_tree() or node.has_meta("sp_ru_boot_font"):
		return
	if not str(node.get_path()).contains("/boot_canvas/"):
		return
	var before := {}
	if node is Label:
		if node.label_settings != null and node.label_settings.font != null:
			before["settings"] = node.label_settings
			var label_settings := node.label_settings.duplicate() as LabelSettings
			label_settings.font = _with_intro_fallback(label_settings.font, boot_font)
			node.label_settings = label_settings
		else:
			before["font"] = node.get_theme_font("font") if node.has_theme_font_override("font") else null
			node.add_theme_font_override("font", _with_intro_fallback(node.get_theme_font("font"), boot_font))
	elif node is RichTextLabel:
		for key in ["normal_font", "bold_font", "italics_font", "bold_italics_font", "mono_font"]:
			before[key] = node.get_theme_font(key) if node.has_theme_font_override(key) else null
			node.add_theme_font_override(key, _with_intro_fallback(node.get_theme_font(key), boot_font))
	else:
		return
	node.set_meta("sp_ru_boot_original", before)
	node.set_meta("sp_ru_boot_font", true)

func _refresh_intro_fonts():
	for type in ["Label","RichTextLabel"]:
		for node in get_tree().root.find_children("*",type,true,false):
			if selection == "ru":
				_maybe_apply_intro_font(node)
			elif node.has_meta("sp_ru_boot_original"):
				var before: Dictionary = node.get_meta("sp_ru_boot_original")
				for key in before:
					if key == "settings":
						node.label_settings = before[key]
					elif before[key] == null:
						node.remove_theme_font_override(key)
					else:
						node.add_theme_font_override(key,before[key])
				node.remove_meta("sp_ru_boot_original")
				node.remove_meta("sp_ru_boot_font")

func _wire_settings(panel: Control):
	settings_panel = panel
	if not panel.has_meta("sp_ru_settings_wired"):
		panel.set_meta("sp_ru_settings_wired", true)
		panel.visibility_changed.connect(_queue_settings_sync)
		for slider in panel.find_children("*", "HSlider", true, false):
			slider.value_changed.connect(_slider_changed)
	_sync_settings_text()

func _slider_changed(_value: float):
	_queue_settings_sync()

func _queue_settings_sync():
	call_deferred("_sync_settings_text")

func _sync_settings_text():
	if not is_instance_valid(settings_panel):
		return
	var source_prefixes := ["Sensitivity - ", "Master Volume - ", "Music Volume - "]
	var russian_prefixes := ["Чувствительность — ", "Общая громкость — ", "Громкость музыки — "]
	for label in settings_panel.find_children("*", "Label", true, false):
		var raw: String = label.text
		if raw.begins_with("Input device is determined by Steam.") or raw == "Push-to-talk is enabled by default.":
			label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			label.custom_minimum_size.x = 0
			label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		for i in range(source_prefixes.size()):
			var suffix: String
			if raw.begins_with(source_prefixes[i]):
				suffix = raw.substr(source_prefixes[i].length())
			elif raw.begins_with(russian_prefixes[i]):
				suffix = raw.substr(russian_prefixes[i].length())
			else:
				continue
			label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
			var prefix: String = russian_prefixes[i] if selection == "ru" else source_prefixes[i]
			if label.text != prefix + suffix:
				label.text = prefix + suffix
			break

func _compile_hud_rules():
	for group in HUD_RULES:
		var prepared := []
		for entry in HUD_RULES[group]:
			if entry[2] == 0:
				prepared.append([null, entry[0], entry[1], 0])
				continue
			var regex := RegEx.new()
			if regex.compile(entry[0]) == OK:
				prepared.append([regex, "", entry[1], entry[2]])
		hud_rules[group] = prepared
	popup_suffix.compile("(?s)^(.*?)(\\n\\s*\\[\\s*([^\\]\\n]+)\\s*\\]\\s*-\\s*Next tip\\s*)$")

func _register_hud_label(node: Node):
	if not is_instance_valid(node) or not node.is_inside_tree() or node.has_meta("sp_ru_hud_mode"):
		return
	if not (node is Label or node is RichTextLabel):
		return
	var path := str(node.get_path()).to_lower()
	var label_name := str(node.name).to_lower()
	var mode := ""
	if path.contains("/help_menu/") or path.ends_with("/help_menu") or path.contains("/help_vbox/"):
		mode = "help"
	elif path.contains("/popup_tip/") or path.ends_with("/popup_tip"):
		mode = "tutorial"
	elif label_name == "item_name_label" and path.contains("/hotbar_slot") and str(node.get_parent().name).to_lower() == "panel":
		mode = "items"
	elif path.contains("/human_user_interface/") and label_name in ["put_away_label","controls_prompt_label"] and (path.contains("/inventory_item_preview/") or path.contains("/inventory_item_capture_")):
		mode = "inventory_prompt"
	elif path.contains("/human_user_interface/") and label_name in ["stared_object_label","grab_interaction_label"]:
		mode = "interaction"
	elif str(node.get_parent().name).to_lower() == "system_messages_vbox":
		mode = "server_status"
	elif (path.contains("/warning_popup/") and label_name == "warning_label") or (path.contains("/waitlisted_popup/") and label_name == "waitlisted_label"):
		mode = "server_status"
	elif path.contains("/lobby_menu/") and label_name == "other_settings_label":
		mode = "lobby_description"
	elif path.contains("/pause_menu/") and label_name == "tip_label":
		mode = "pause"
	if mode != "":
		node.set_meta("sp_ru_hud_mode", mode)
		hud_nodes.append(weakref(node))

func _translate_hud_single(raw: String, mode: String) -> String:
	for rule in hud_rules.get(mode, []):
		if rule[3] == 0:
			if raw.strip_edges() == rule[1].strip_edges():
				return rule[2]
			continue
		var m: RegExMatch = rule[0].search(raw)
		if m == null:
			continue
		var args := []
		for i in range(1,rule[3]+1):
			var value := m.get_string(i).strip_edges()
			if mode == "help" and i == 2 and (raw.strip_edges().ends_with("(right hand)") or raw.strip_edges().ends_with("(left hand)")):
				value = str(HUD_ACTIONS.get(value,value))
			args.append(value)
		return rule[2] % args
	if mode in ["items", "tutorial", "lobby_description"]:
		return TranslationServer.translate(raw)
	if mode == "pause" and (raw.begins_with("TIP : ") or raw.begins_with("TIP: ")):
		var hint := raw.substr(raw.find(":") + 1).strip_edges()
		return "СОВЕТ: " + TranslationServer.translate(hint)
	return raw

func _translate_hud_text(raw: String, mode: String) -> String:
	if mode == "tutorial":
		var suffix := popup_suffix.search(raw)
		if suffix != null:
			return _translate_hud_single(suffix.get_string(1).strip_edges(),mode) + "\n\n[ " + suffix.get_string(3).strip_edges() + " ] — следующая подсказка"
		return _translate_hud_single(raw,mode)
	if mode == "help" and raw.contains("\n"):
		var lines := raw.split("\n",true)
		for i in range(lines.size()):
			lines[i] = _translate_hud_single(lines[i],mode)
		return "\n".join(lines)
	return _translate_hud_single(raw,mode)

func _register_lobby_spinbox(node: Node):
	if not is_instance_valid(node) or not node.is_inside_tree() or not node is SpinBox or node.has_meta("sp_ru_spin_original"):
		return
	if not str(node.get_path()).to_lower().contains("/lobby_menu/"):
		return
	var names := {"round_length_spinbox":"Round length:","starting_cash_spinbox":"Starting cash:","target_profits_spinbox":"Target earnings:"}
	var expected: String = names.get(str(node.name),"")
	if expected == "" or node.prefix.strip_edges() != expected:
		return
	var original := {"prefix":node.prefix,"suffix":node.suffix}
	# Keep exact source strings; do not modify numeric values or signals.
	node.set_meta("sp_ru_spin_original",original)
	lobby_spinboxes.append(weakref(node))

func _sync_lobby_spinboxes():
	for i in range(lobby_spinboxes.size()-1,-1,-1):
		var node = lobby_spinboxes[i].get_ref()
		if not is_instance_valid(node):
			lobby_spinboxes.remove_at(i)
			continue
		var original: Dictionary = node.get_meta("sp_ru_spin_original")
		var expected := str(original["prefix"]).strip_edges()
		var ru_prefix: String = {"Round length:":"Длительность раунда:","Starting cash:":"Стартовая сумма:","Target earnings:":"Целевой заработок:"}.get(expected,expected)
		var desired_prefix: String = ru_prefix if selection == "ru" else original["prefix"]
		var desired_suffix: String = "с" if selection == "ru" and str(original["suffix"]).strip_edges() == "second(s)" else original["suffix"]
		if node.prefix != desired_prefix:
			node.prefix = desired_prefix
		if node.suffix != desired_suffix:
			node.suffix = desired_suffix

func _process(_delta: float):
	_sync_lobby_spinboxes()
	# Presentation-only: the small allowlisted HUD set is processed after the game UI.
	for i in range(hud_nodes.size()-1,-1,-1):
		var node = hud_nodes[i].get_ref()
		if not is_instance_valid(node):
			hud_nodes.remove_at(i)
			continue
		var raw: String = node.text
		var last: String = str(node.get_meta("sp_ru_hud_last",""))
		var original: String = str(node.get_meta("sp_ru_hud_source",""))
		if selection != "ru":
			if last != "" and raw == last:
				node.text = original
			if node.has_meta("sp_ru_hud_last"): node.remove_meta("sp_ru_hud_last")
			if node.has_meta("sp_ru_hud_source"): node.remove_meta("sp_ru_hud_source")
			if node.has_meta("sp_ru_hud_unmatched"): node.remove_meta("sp_ru_hud_unmatched")
			continue
		if last != "" and raw == last:
			continue
		if last != "" and raw == original:
			node.text = last
			continue
		if node.has_meta("sp_ru_hud_unmatched") and raw == str(node.get_meta("sp_ru_hud_unmatched")):
			continue
		var result: String = _translate_hud_text(raw,str(node.get_meta("sp_ru_hud_mode")))
		if result != raw:
			if node.has_meta("sp_ru_hud_unmatched"): node.remove_meta("sp_ru_hud_unmatched")
			node.set_meta("sp_ru_hud_source",raw)
			node.set_meta("sp_ru_hud_last",result)
			node.text = result
		else:
			node.set_meta("sp_ru_hud_unmatched",raw)
			if node.has_meta("sp_ru_hud_last"): node.remove_meta("sp_ru_hud_last")
			if node.has_meta("sp_ru_hud_source"): node.remove_meta("sp_ru_hud_source")
