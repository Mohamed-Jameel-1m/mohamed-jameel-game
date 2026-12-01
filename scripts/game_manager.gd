extends Node

signal language_changed(lang_code: String)
signal settings_changed

const SAVE_PATH := "user://save_data.cfg"

const LANGUAGES := [
	{"code": "ar", "name": "العربية"},
	{"code": "en", "name": "English"},
	{"code": "fr", "name": "Français"},
	{"code": "es", "name": "Español"},
	{"code": "de", "name": "Deutsch"},
	{"code": "tr", "name": "Türkçe"},
	{"code": "ru", "name": "Русский"},
]

const LEVELS := [
	{"num": 1, "path": "res://livels/main.tscn", "key": "lvl_1"},
	{"num": 2, "path": "res://livels/level_2.tscn", "key": "lvl_2"},
	{"num": 3, "path": "res://livels/level_3.tscn", "key": "lvl_3"},
	{"num": 4, "path": "res://livels/level_4.tscn", "key": "lvl_4"},
	{"num": 5, "path": "res://livels/level_5.tscn", "key": "lvl_5"},
]

var unlocked_level: int = 1
var language: String = "ar"
var master_volume: float = 0.85
var mouse_sensitivity: float = 0.004
var fov: float = 75.0

const TRANSLATIONS := {
	"ar": {
		"game_title": "محمد جميل: صياد الزومبي",
		"menu_subtitle": "اختر المستوى وابدأ القتال!",
		"settings": "الإعدادات",
		"back": "رجوع",
		"quit": "خروج",
		"language": "اللغة",
		"volume": "الصوت",
		"sensitivity": "حساسية الماوس",
		"fov": "مجال الرؤية (FOV)",
		"reset_progress": "إعادة ضبط التقدم",
		"progress_reset_done": "تم إعادة قفل المستويات!",
		"locked": "مقفل",
		"lvl_1": "المستوى 1: البداية (7 زومبي)",
		"lvl_2": "المستوى 2: الغروب (10 زومبي)",
		"lvl_3": "المستوى 3: الخطر (14 زومبي)",
		"lvl_4": "المستوى 4: العاصفة (18 زومبي)",
		"lvl_5": "المستوى 5: الزعيم الأخير (20 زومبي + Boss)",
		"controls_hint": "WASD حركة | Shift جري | Space نط | V تبديل الكاميرا | كليك شمال ضرب | كليك يمين تصويب | R تعمير | Esc إيقاف",
		"health": "الصحة",
		"ammo": "الذخيرة",
		"reloading": "جاري التعمير...",
		"zombies_left": "الزومبي المتبقي",
		"kills": "القتلى",
		"boss_name": "ملك الزومبي (BOSS)",
		"boss_incoming": "⚠️ تحذير! الزعيم الأخير نزل الساحة!",
		"pause_title": "إيقاف مؤقت",
		"pause_sub": "اضغط Esc أو استكمال للمتابعة",
		"resume": "استكمال اللعب",
		"next_level": "المستوى التالي",
		"retry": "إعادة المحاولة",
		"main_menu": "القائمة الرئيسية",
		"win_title": "عاش! فزت بالمستوى 🎉",
		"win_sub": "كل الزومبي اتصفوا! تم فتح المستوى التالي!",
		"win_all_title": "أسطورة! خلّصت اللعبة كلها 🏆",
		"win_all_sub": "قضيت على الزعيم الأخير وختمت الـ 5 مستويات!",
		"lose_title": "خسرت! 💀",
		"lose_sub": "الزومبي قضوا عليك.. حاول تاني!",
		"pickup_health": "+35 صحة ❤️",
		"pickup_ammo": "+45 ذخيرة 🔫",
		"pickup_boost": "⚡ سرعة + قوة مضاعفة (10 ثواني)!",
		"wave_clear": "تم القضاء على كل الزومبي!",
	},
	"en": {
		"game_title": "Mohamed Jameel: Zombie Hunter",
		"menu_subtitle": "Choose a level and survive!",
		"settings": "Settings",
		"back": "Back",
		"quit": "Quit",
		"language": "Language",
		"volume": "Volume",
		"sensitivity": "Mouse Sensitivity",
		"fov": "Field of View (FOV)",
		"reset_progress": "Reset Progress",
		"progress_reset_done": "Levels locked again!",
		"locked": "Locked",
		"lvl_1": "Level 1: First Wave (7 Zombies)",
		"lvl_2": "Level 2: Dusk (10 Zombies)",
		"lvl_3": "Level 3: Danger Zone (14 Zombies)",
		"lvl_4": "Level 4: Night Storm (18 Zombies)",
		"lvl_5": "Level 5: Final Boss (20 Zombies + BOSS)",
		"controls_hint": "WASD Move | Shift Run | Space Jump | V Camera | LMB Shoot | RMB Aim | R Reload | Esc Pause",
		"health": "Health",
		"ammo": "Ammo",
		"reloading": "Reloading...",
		"zombies_left": "Zombies Left",
		"kills": "Kills",
		"boss_name": "ZOMBIE KING (BOSS)",
		"boss_incoming": "⚠️ WARNING! The Final BOSS has arrived!",
		"pause_title": "Paused",
		"pause_sub": "Press Esc or Resume to continue",
		"resume": "Resume",
		"next_level": "Next Level",
		"retry": "Retry",
		"main_menu": "Main Menu",
		"win_title": "Level Complete! 🎉",
		"win_sub": "All zombies eliminated! Next level unlocked!",
		"win_all_title": "Legend! You Beat the Game! 🏆",
		"win_all_sub": "You defeated the Final Boss and cleared all 5 levels!",
		"lose_title": "Game Over! 💀",
		"lose_sub": "The zombies got you... Try again!",
		"pickup_health": "+35 Health ❤️",
		"pickup_ammo": "+45 Ammo 🔫",
		"pickup_boost": "⚡ Speed + Double Damage (10s)!",
		"wave_clear": "All regular zombies cleared!",
	},
	"fr": {
		"game_title": "Mohamed Jameel: Chasseur de Zombies",
		"menu_subtitle": "Choisissez un niveau et survivez !",
		"settings": "Paramètres",
		"back": "Retour",
		"quit": "Quitter",
		"language": "Langue",
		"volume": "Volume",
		"sensitivity": "Sensibilité souris",
		"fov": "Champ de vision (FOV)",
		"reset_progress": "Réinitialiser",
		"progress_reset_done": "Niveaux verrouillés !",
		"locked": "Verrouillé",
		"lvl_1": "Niveau 1: Début (7 Zombies)",
		"lvl_2": "Niveau 2: Crépuscule (10 Zombies)",
		"lvl_3": "Niveau 3: Danger (14 Zombies)",
		"lvl_4": "Niveau 4: Tempête (18 Zombies)",
		"lvl_5": "Niveau 5: Boss Final (20 Zombies + BOSS)",
		"controls_hint": "WASD Bouger | Shift Courir | Espace Sauter | V Caméra | Clic G Tirer | Clic D Viser | R Recharger | Esc Pause",
		"health": "Santé",
		"ammo": "Munitions",
		"reloading": "Rechargement...",
		"zombies_left": "Zombies restants",
		"kills": "Éliminations",
		"boss_name": "ROI ZOMBIE (BOSS)",
		"boss_incoming": "⚠️ ATTENTION ! Le BOSS final arrive !",
		"pause_title": "Pause",
		"pause_sub": "Appuyez sur Esc ou Reprendre",
		"resume": "Reprendre",
		"next_level": "Niveau suivant",
		"retry": "Réessayer",
		"main_menu": "Menu principal",
		"win_title": "Niveau terminé ! 🎉",
		"win_sub": "Tous les zombies éliminés ! Niveau suivant débloqué !",
		"win_all_title": "Légende ! Jeu terminé ! 🏆",
		"win_all_sub": "Vous avez vaincu le Boss final et terminé les 5 niveaux !",
		"lose_title": "Perdu ! 💀",
		"lose_sub": "Les zombies vous ont eu... Réessayez !",
		"pickup_health": "+35 Santé ❤️",
		"pickup_ammo": "+45 Munitions 🔫",
		"pickup_boost": "⚡ Vitesse + Dégâts x2 (10s) !",
		"wave_clear": "Tous les zombies éliminés !",
	},
	"es": {
		"game_title": "Mohamed Jameel: Cazador de Zombis",
		"menu_subtitle": "¡Elige un nivel y sobrevive!",
		"settings": "Ajustes",
		"back": "Volver",
		"quit": "Salir",
		"language": "Idioma",
		"volume": "Volumen",
		"sensitivity": "Sensibilidad",
		"fov": "Campo de visión (FOV)",
		"reset_progress": "Reiniciar progreso",
		"progress_reset_done": "¡Niveles bloqueados!",
		"locked": "Bloqueado",
		"lvl_1": "Nivel 1: Inicio (7 Zombis)",
		"lvl_2": "Nivel 2: Ocaso (10 Zombis)",
		"lvl_3": "Nivel 3: Peligro (14 Zombis)",
		"lvl_4": "Nivel 4: Tormenta (18 Zombis)",
		"lvl_5": "Nivel 5: Jefe Final (20 Zombis + BOSS)",
		"controls_hint": "WASD Mover | Shift Correr | Espacio Saltar | V Cámara | Clic Izq Disparar | Clic Der Apuntar | R Recargar | Esc Pausa",
		"health": "Salud",
		"ammo": "Munición",
		"reloading": "Recargando...",
		"zombies_left": "Zombis restantes",
		"kills": "Bajas",
		"boss_name": "REY ZOMBI (BOSS)",
		"boss_incoming": "⚠️ ¡CUIDADO! ¡Ha llegado el JEFE final!",
		"pause_title": "Pausa",
		"pause_sub": "Pulsa Esc o Continuar",
		"resume": "Continuar",
		"next_level": "Siguiente nivel",
		"retry": "Reintentar",
		"main_menu": "Menú principal",
		"win_title": "¡Nivel completado! 🎉",
		"win_sub": "¡Zombis eliminados! ¡Siguiente nivel desbloqueado!",
		"win_all_title": "¡Leyenda! ¡Juego completado! 🏆",
		"win_all_sub": "¡Derrotaste al Jefe Final y completaste los 5 niveles!",
		"lose_title": "¡Has muerto! 💀",
		"lose_sub": "Los zombis te atraparon... ¡Inténtalo de nuevo!",
		"pickup_health": "+35 Salud ❤️",
		"pickup_ammo": "+45 Munición 🔫",
		"pickup_boost": "⚡ ¡Velocidad + Daño x2 (10s)!",
		"wave_clear": "¡Todos los zombis eliminados!",
	},
	"de": {
		"game_title": "Mohamed Jameel: Zombie-Jäger",
		"menu_subtitle": "Wähle ein Level und überlebe!",
		"settings": "Einstellungen",
		"back": "Zurück",
		"quit": "Beenden",
		"language": "Sprache",
		"volume": "Lautstärke",
		"sensitivity": "Mausempfindlichkeit",
		"fov": "Sichtfeld (FOV)",
		"reset_progress": "Fortschritt zurücksetzen",
		"progress_reset_done": "Level wieder gesperrt!",
		"locked": "Gesperrt",
		"lvl_1": "Level 1: Anfang (7 Zombies)",
		"lvl_2": "Level 2: Dämmerung (10 Zombies)",
		"lvl_3": "Level 3: Gefahrenzone (14 Zombies)",
		"lvl_4": "Level 4: Nachtsturm (18 Zombies)",
		"lvl_5": "Level 5: Endboss (20 Zombies + BOSS)",
		"controls_hint": "WASD Bewegen | Shift Rennen | Leertaste Springen | V Kamera | LMB Schießen | RMB Zielen | R Nachladen | Esc Pause",
		"health": "Leben",
		"ammo": "Munition",
		"reloading": "Nachladen...",
		"zombies_left": "Übrige Zombies",
		"kills": "Kills",
		"boss_name": "ZOMBIE-KÖNIG (BOSS)",
		"boss_incoming": "⚠️ ACHTUNG! Der Endboss ist erschienen!",
		"pause_title": "Pausiert",
		"pause_sub": "Drücke Esc oder Fortsetzen",
		"resume": "Fortsetzen",
		"next_level": "Nächstes Level",
		"retry": "Nochmal",
		"main_menu": "Hauptmenü",
		"win_title": "Level geschafft! 🎉",
		"win_sub": "Alle Zombies besiegt! Nächstes Level freigeschaltet!",
		"win_all_title": "Legende! Spiel durchgespielt! 🏆",
		"win_all_sub": "Du hast den Endboss besiegt und alle 5 Level geschafft!",
		"lose_title": "Verloren! 💀",
		"lose_sub": "Die Zombies haben dich erwischt... Versuch's nochmal!",
		"pickup_health": "+35 Leben ❤️",
		"pickup_ammo": "+45 Munition 🔫",
		"pickup_boost": "⚡ Tempo + 2x Schaden (10s)!",
		"wave_clear": "Alle Zombies besiegt!",
	},
	"tr": {
		"game_title": "Mohamed Jameel: Zombi Avcısı",
		"menu_subtitle": "Bir seviye seç ve hayatta kal!",
		"settings": "Ayarlar",
		"back": "Geri",
		"quit": "Çıkış",
		"language": "Dil",
		"volume": "Ses",
		"sensitivity": "Fare Hassasiyeti",
		"fov": "Görüş Alanı (FOV)",
		"reset_progress": "İlerlemeyi Sıfırla",
		"progress_reset_done": "Seviyeler tekrar kilitlendi!",
		"locked": "Kilitli",
		"lvl_1": "Seviye 1: Başlangıç (7 Zombi)",
		"lvl_2": "Seviye 2: Alacakaranlık (10 Zombi)",
		"lvl_3": "Seviye 3: Tehlike (14 Zombi)",
		"lvl_4": "Seviye 4: Fırtına (18 Zombi)",
		"lvl_5": "Seviye 5: Son Patron (20 Zombi + BOSS)",
		"controls_hint": "WASD Hareket | Shift Koş | Space Zıpla | V Kamera | Sol Tık Ateş | Sağ Tık Nişan | R Doldur | Esc Duraklat",
		"health": "Can",
		"ammo": "Mermi",
		"reloading": "Dolduruluyor...",
		"zombies_left": "Kalan Zombi",
		"kills": "Leş",
		"boss_name": "ZOMBİ KRALI (BOSS)",
		"boss_incoming": "⚠️ DİKKAT! Son BOSS sahneye indi!",
		"pause_title": "Duraklatıldı",
		"pause_sub": "Devam etmek için Esc veya Devam Et'e bas",
		"resume": "Devam Et",
		"next_level": "Sonraki Seviye",
		"retry": "Tekrar Dene",
		"main_menu": "Ana Menü",
		"win_title": "Seviye Tamamlandı! 🎉",
		"win_sub": "Tüm zombiler temizlendi! Yeni seviye açıldı!",
		"win_all_title": "Efsane! Oyunu Bitirdin! 🏆",
		"win_all_sub": "Son Patronu yendin ve 5 seviyeyi de tamamladın!",
		"lose_title": "Kaybettin! 💀",
		"lose_sub": "Zombiler seni yakaladı... Tekrar dene!",
		"pickup_health": "+35 Can ❤️",
		"pickup_ammo": "+45 Mermi 🔫",
		"pickup_boost": "⚡ Hız + 2x Hasar (10sn)!",
		"wave_clear": "Tüm zombiler temizlendi!",
	},
	"ru": {
		"game_title": "Mohamed Jameel: Охотник на зомби",
		"menu_subtitle": "Выберите уровень и выживите!",
		"settings": "Настройки",
		"back": "Назад",
		"quit": "Выход",
		"language": "Язык",
		"volume": "Громкость",
		"sensitivity": "Чувствительность мыши",
		"fov": "Поле зрения (FOV)",
		"reset_progress": "Сбросить прогресс",
		"progress_reset_done": "Уровни снова заблокированы!",
		"locked": "Закрыто",
		"lvl_1": "Уровень 1: Начало (7 зомби)",
		"lvl_2": "Уровень 2: Закат (10 зомби)",
		"lvl_3": "Уровень 3: Опасность (14 зомби)",
		"lvl_4": "Уровень 4: Шторм (18 зомби)",
		"lvl_5": "Уровень 5: Финальный Босс (20 зомби + BOSS)",
		"controls_hint": "WASD Движение | Shift Бег | Space Прыжок | V Камера | ЛКМ Огонь | ПКМ Прицел | R Перезарядка | Esc Пауза",
		"health": "Здоровье",
		"ammo": "Патроны",
		"reloading": "Перезарядка...",
		"zombies_left": "Осталось зомби",
		"kills": "Убийства",
		"boss_name": "КОРОЛЬ ЗОМБИ (БОСС)",
		"boss_incoming": "⚠️ ВНИМАНИЕ! Появился финальный БОСС!",
		"pause_title": "Пауза",
		"pause_sub": "Нажмите Esc или Продолжить",
		"resume": "Продолжить",
		"next_level": "Следующий уровень",
		"retry": "Повторить",
		"main_menu": "Главное меню",
		"win_title": "Уровень пройден! 🎉",
		"win_sub": "Все зомби уничтожены! Открыт следующий уровень!",
		"win_all_title": "Легенда! Игра пройдена! 🏆",
		"win_all_sub": "Вы победили Финального Босса и прошли все 5 уровней!",
		"lose_title": "Поражение! 💀",
		"lose_sub": "Зомби одолели вас... Попробуйте снова!",
		"pickup_health": "+35 Здоровье ❤️",
		"pickup_ammo": "+45 Патроны 🔫",
		"pickup_boost": "⚡ Скорость + 2x Урон (10с)!",
		"wave_clear": "Все обычные зомби уничтожены!",
	},
}


func _ready() -> void:
	load_data()
	apply_audio_volume()


func tr_text(key: String) -> String:
	var dict: Dictionary = TRANSLATIONS.get(language, TRANSLATIONS["en"])
	if dict.has(key):
		return dict[key]
	if TRANSLATIONS["en"].has(key):
		return TRANSLATIONS["en"][key]
	return key


func set_language(lang_code: String) -> void:
	if TRANSLATIONS.has(lang_code) and language != lang_code:
		language = lang_code
		save_data()
		emit_signal("language_changed", language)


func apply_audio_volume() -> void:
	var idx := AudioServer.get_bus_index("Master")
	if idx >= 0:
		if master_volume <= 0.01:
			AudioServer.set_bus_mute(idx, true)
		else:
			AudioServer.set_bus_mute(idx, false)
			AudioServer.set_bus_volume_db(idx, linear_to_db(master_volume))


func unlock_next_level(current_level_num: int) -> void:
	if current_level_num >= unlocked_level and current_level_num < LEVELS.size():
		unlocked_level = current_level_num + 1
		save_data()


func reset_progress() -> void:
	unlocked_level = 1
	save_data()


func save_data() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("progress", "unlocked_level", unlocked_level)
	cfg.set_value("settings", "language", language)
	cfg.set_value("settings", "master_volume", master_volume)
	cfg.set_value("settings", "mouse_sensitivity", mouse_sensitivity)
	cfg.set_value("settings", "fov", fov)
	cfg.save(SAVE_PATH)


func load_data() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		unlocked_level = clampi(int(cfg.get_value("progress", "unlocked_level", 1)), 1, LEVELS.size())
		language = str(cfg.get_value("settings", "language", "ar"))
		if not TRANSLATIONS.has(language):
			language = "ar"
		master_volume = clampf(float(cfg.get_value("settings", "master_volume", 0.85)), 0.0, 1.0)
		mouse_sensitivity = clampf(float(cfg.get_value("settings", "mouse_sensitivity", 0.004)), 0.001, 0.012)
		fov = clampf(float(cfg.get_value("settings", "fov", 75.0)), 60.0, 100.0)
