local I18n = {}

local STRINGS = {
    es = {
        plugin_name = "KindlePet",
        plugin_desc = "Mascota virtual estilo Tamagotchi conectada a tu lectura diaria.",

        -- Header & stages
        stage_egg = "Huevo",
        stage_baby = "Bebé",
        stage_young = "Joven",
        stage_adult = "Adulto",
        stage_dead = "Fallecido",
        species_dog = "Perro",
        species_cat = "Gato",
        species_chicken = "Gallina",
        species_frog = "Rana",
        species_axolotl = "Ajolote",
        species_squirrel = "Ardilla",
        header_species_stage = "%s (%s)",
        age_days_one = "1 día",
        age_days_many = "%d días",
        age_new = "Recién nacido",
        egg_ready = "Listo para nacer",

        -- Top buttons
        btn_memorial = "Historial",
        btn_settings = "Ajustes",
        btn_close = "✕",

        -- Reading bar
        reading_progress = "Lectura hoy: %d / %d min • Racha: %d d",
        reading_goal_done = "✓ Objetivo cumplido (%d/%d min) • Racha: %d d",
        reading_reward_banner = "¡Objetivo cumplido! +%s",
        reading_streak_bonus = " (Bonus racha %d d: +%s)",
        reading_extra_banner = "¡Lectura extra! +%s",
        reading_toast_goal = "KindlePet: ¡Objetivo diario cumplido! Ganaste: %s",
        reading_toast_extra = "KindlePet: ¡Bonus de lectura extra! Ganaste: %s",

        -- Stats
        stat_hunger = "Hambre",
        stat_hygiene = "Higiene",
        stat_happiness = "Ánimo",
        stat_percent = "%d%%",

        -- Status captions & badges
        status_egg = "Un huevo misterioso... ¿Qué animal saldrá? Toca 'Incubar' para descubrirlo.",
        status_dead = "%s partió al cielo Tamagotchi tras %d días. Puedes incubar un huevo nuevo.",
        status_sick = "¡%s está enfermo/triste! Dales comida, limpieza o cariño pronto.",
        status_hungry = "%s tiene hambre. Lee para conseguir comida o dale un bocado.",
        status_dirty = "¡Hay suciedad! Limpia a %s para que vuelva a estar cómodo.",
        status_sad = "%s está aburrido. Acarícialo o juega con él.",
        status_happy = "%s está feliz y sano.",
        status_evolved = "¡%s evolucionó a %s!",

        -- Action feedback captions
        msg_hatched = "¡Del huevo nació %s (%s)! Cuídalo leyendo cada día.",
        msg_fed = "%s comió %s (+%d Hambre, +%d Ánimo).",
        msg_cleaned = "¡Todo reluciente! (+%d Higiene).",
        msg_already_clean = "%s ya está completamente limpio.",
        msg_petted = "¡A %s le encantó la caricia! (+%d Ánimo).",
        msg_pet_cooldown = "Espera %d min para volver a acariciar.",
        msg_game_won = "¡Victoria! +%d Ánimo.",
        msg_game_lost = "Buen intento. +%d Ánimo.",
        msg_game_cap = "¡Buen juego! (Máximo de premios diarios alcanzado; sigue siendo divertido).",
        msg_new_egg = "¡Ha aparecido un huevo nuevo! Toca 'Incubar y nombrar' cuando quieras.",
        msg_renamed = "Tu mascota ahora se llama %s.",
        msg_streak_restored = "¡Caramelo dorado usado! Racha recuperada: %d días ♥",
        msg_no_lost_streak = "No hay ninguna racha perdida que recuperar ahora.",

        -- Action buttons
        btn_hatch = "Incubar y nombrar",
        btn_feed = "Comer (%d)",
        btn_clean = "Limpiar",
        btn_pet = "Acariciar",
        btn_play = "Jugar",
        btn_new_egg = "Nuevo huevo",
        btn_view_memorial = "Ver historial",

        -- Foods
        food_apple = "Manzana",
        food_onigiri = "Onigiri",
        food_burger = "Hamburguesa",
        food_ramen = "Ramen",
        food_icecream = "Helado",
        food_cake = "Pastel",
        food_tea = "Té verde",
        food_golden_candy = "Caramelo dorado",
        feed_title = "Despensa de comida",
        feed_card_qty = "x%d",
        feed_card_hunger = "+%d Hambre",
        feed_card_mood = "+%d Ánimo",
        feed_card_hygiene = "+%d Hig.",
        feed_card_streak_restore = "Recupera racha perdida",
        feed_card_hint = "Toca una comida para dársela a %s",
        feed_empty_short = "Sin comida: lee %d min más para ganar comida.",
        feed_item_label = "%s (x%d)  +%d Hambre, +%d Ánimo",
        feed_item_label_hyg = "%s (x%d)  +%d Hambre, +%d Ánimo, +%d Higiene",
        feed_empty = "No te queda comida en la despensa.\n\nLee %d min más hoy para completar tu objetivo diario (%d min) y ganar entre 1 y 3 comidas al azar.",
        feed_empty_done = "No te queda comida en la despensa.\n\nYa cumpliste tu objetivo hoy; lee otro bloque de %d min para ganar comida extra.",
        btn_cancel = "Cancelar",

        -- Naming dialog
        name_title = "Nombre de tu mascota",
        name_hint = "Mochi",
        btn_ok = "Aceptar",

        -- Settings dialog
        settings_title = "Ajustes de KindlePet",
        setting_goal = "Objetivo diario de lectura: %d min",
        setting_goal_title = "Objetivo diario (minutos)",
        setting_goal_info = "Al completar este tiempo al día ganarás 1-3 comidas aleatorias.",
        setting_lang = "Idioma: %s",
        lang_name_es = "Español",
        lang_name_en = "English",
        lang_name_fr = "Français",
        lang_name_auto = "Automático (%s)",
        setting_rename = "Renombrar mascota (%s)",
        setting_animations = "Animaciones e-ink: %s",
        val_on = "Activadas",
        val_off = "Desactivadas",
        setting_color_mode = "Modo de color: %s",
        color_mode_auto = "Automático (%s)",
        color_mode_color = "Color",
        color_mode_bw = "Blanco y negro",
        setting_source = "Fuente de lectura: %s",
        source_statistics = "Estadísticas KOReader (statistics.sqlite3)",
        source_session = "Contador interno de sesión",
        setting_reset = "Reiniciar mascota (nuevo huevo)",
        setting_reset_confirm = "¿Seguro que quieres reiniciar y empezar un nuevo huevo? La mascota actual pasará al historial si ya nació.",
        setting_instructions = "Instrucciones / Cómo jugar",
        setting_test_popup = "Probar aviso de meta",
        setting_cat_general = "Ajustes generales",
        setting_cat_pet = "Mascota",
        instructions_title = "Cómo jugar a KindlePet",
        instructions_body = [[• Lectura diaria = Comida
Lee hasta alcanzar tu objetivo diario (por defecto 30 min) para que tu mascota te dé 1-3 comidas al azar y aparezca sonriendo abajo a la izquierda sin cortar tu lectura.
• Racha, lectura extra y Caramelo dorado
Cada 3 días seguidos cumpliendo tu meta recibes un premio especial (Pastel, Té verde, Helado o Caramelo dorado). El Caramelo dorado recupera una racha de lectura perdida sin cambiar hambre ni ánimo. Si lees bloques completos adicionales el mismo día, ganas hasta 3 comidas extra.

• Controles rápidos en pantalla
  - Toca el huevo para incubar y elegir nombre.
  - Toca a tu mascota directamente para acariciarla (30 min entre caricias).
  - Toca los 3 círculos de abajo (con su % exacto):
    1. Tenedor y cuchillo (Hambre) → Abrir despensa y dar de comer.
    2. Pastilla de jabón (Higiene) → Limpiar suciedades.
    3. Carita feliz (Ánimo) → Menú de Vasitos (1 h), Piedra, Papel, Tijera (1 h) y Acariciar (30 min). Hasta 5 premios de ánimo al día.

• Animales, color, evolución y cuidados
Al incubar nace al azar uno de 6 animales: Perro, Gato, Gallina, Rana, Ajolote o Ardilla. Se adapta automáticamente a color (Kobo Clara Colour, Kindle Colorsoft...) o B/N, configurable en Ajustes generales (Español, English, Français). Evolucionan con los días y minutos leídos (Huevo → Bebé → Joven → Adulto). Con 1-2 cuidados diarios estará feliz; si pasa ~2-3 días sin cuidados enferma y tras ~5-6 días pasa al Historial.

• Bookshelf y actualizaciones
En Ajustes puedes añadir o quitar KindlePet de tu repisa principal de Bookshelf. Tu partida se guarda fuera del plugin, así que actualizar nunca borra tu mascota.]],

        -- Memorial dialog
        memorial_title = "Historial de mascotas",
        memorial_empty = "Todavía no hay mascotas en el historial.\nCuida bien a tu compañero actual.",
        memorial_entry = "• %s (%s) — %d días, %d min leídos (%s)",

        -- Minigame (Los Vasitos / Shell Game)
        game_title = "Jugar: ¿Dónde está?",
        game_show = "¡Fíjate bien dónde está %s!",
        game_cover = "Tapando los vasitos...",
        game_shuffle = "Mezclando (%d/%d): Vaso %d ↔ Vaso %d",
        game_pick = "¿En qué vaso está %s?",
        game_btn_cup = "Vaso %d",
        game_win = "¡Acertaste! %s estaba en el Vaso %d ♥",
        game_lose = "¡Ups! %s estaba en el Vaso %d.",
        game_cup_swap_tag = "↔",
        game_cup_pick_tag = "★",
        btn_play_again = "Jugar otra vez",
        btn_back = "Volver",
        cooldown_remaining_short = "%d min",

        -- Mood menu & Rock-Paper-Scissors
        mood_menu_title = "Jugar y cariño",
        mood_menu_pet = "Acariciar",
        mood_menu_pet_sub = "Dale cariño (+12 Ánimo)",
        mood_menu_cups = "Jugar: Vasitos",
        mood_menu_cups_sub = "Encuentra a tu mascota",
        mood_menu_rps = "Jugar: Piedra, Papel, Tijera",
        mood_menu_rps_sub = "Gana ánimo en 1 ronda",
        rps_title = "Piedra, Papel, Tijera",
        rps_prompt = "¿Qué eliges contra %s?",
        rps_rock = "Piedra",
        rps_paper = "Papel",
        rps_scissors = "Tijera",
        rps_you = "Tú",
        rps_win = "¡Ganaste! %s vence a %s ♥",
        rps_lose = "¡Perdiste! %s vence a %s.",
        rps_tie = "¡Empate (%s)! Elige otra vez gratis.",
        rps_try_again = "Elige tu jugada:",

        -- Bookshelf integration
        setting_bookshelf_shelf = "Mostrar en repisa de Bookshelf: %s",
        bookshelf_shelf_added = "KindlePet añadido a tu repisa principal de Bookshelf.",
        bookshelf_shelf_removed = "KindlePet quitado de tu repisa principal de Bookshelf.",
        bookshelf_shelf_failed = "No se pudo actualizar la repisa de Bookshelf (crea primero una repisa con libros).",
        bookshelf_title = "KindlePet",
        bookshelf_summary = "Tu mascota virtual KindlePet. Funciona sin conexión.",
        bookshelf_style_label = "Estilo: %s",
        bookshelf_style_tamagotchi = "Tamagotchi",
        bookshelf_style_pet = "Solo mascota",
        bookshelf_show_name = "Mostrar nombre: %s",
        bookshelf_open_now = "Abrir KindlePet",

        -- Bottom-left goal achievement popup
        goal_popup_title = "¡Meta cumplida! ♥",
        goal_popup_foods = "+%s",
        goal_popup_streak = "Racha %d d: +%s",
    },
    en = {
        plugin_name = "KindlePet",
        plugin_desc = "Tamagotchi-style virtual pet connected to your daily reading.",

        -- Header & stages
        stage_egg = "Egg",
        stage_baby = "Baby",
        stage_young = "Young",
        stage_adult = "Adult",
        stage_dead = "Departed",
        species_dog = "Dog",
        species_cat = "Cat",
        species_chicken = "Chicken",
        species_frog = "Frog",
        species_axolotl = "Axolotl",
        species_squirrel = "Squirrel",
        header_species_stage = "%s (%s)",
        age_days_one = "1 day",
        age_days_many = "%d days",
        age_new = "Just hatched",
        egg_ready = "Ready to hatch",

        -- Top buttons
        btn_memorial = "History",
        btn_settings = "Settings",
        btn_close = "✕",

        -- Reading bar
        reading_progress = "Read today: %d / %d min • Streak: %d d",
        reading_goal_done = "✓ Goal complete (%d/%d min) • Streak: %d d",
        reading_reward_banner = "Daily goal complete! +%s",
        reading_streak_bonus = " (%d-day streak bonus: +%s)",
        reading_extra_banner = "Extra reading bonus! +%s",
        reading_toast_goal = "KindlePet: Daily reading goal complete! Earned: %s",
        reading_toast_extra = "KindlePet: Extra reading bonus! Earned: %s",

        -- Stats
        stat_hunger = "Hunger",
        stat_hygiene = "Hygiene",
        stat_happiness = "Mood",
        stat_percent = "%d%%",

        -- Status captions & badges
        status_egg = "A mysterious egg... Which animal will hatch? Tap 'Hatch' to find out.",
        status_dead = "%s passed to Tamagotchi heaven after %d days. Hatch a new egg anytime.",
        status_sick = "%s is sick/sad! Feed, clean, or cheer them up soon.",
        status_hungry = "%s is hungry. Read to earn food or give a snack.",
        status_dirty = "Messy floor! Clean up after %s.",
        status_sad = "%s feels bored. Pet them or play a quick game.",
        status_happy = "%s is happy and healthy.",
        status_evolved = "%s evolved into %s!",

        -- Action feedback captions
        msg_hatched = "%s hatched as a %s! Care for them by reading daily.",
        msg_fed = "%s ate %s (+%d Hunger, +%d Mood).",
        msg_cleaned = "Sparkling clean! (+%d Hygiene).",
        msg_already_clean = "%s is already spotless.",
        msg_petted = "%s loved the pets! (+%d Mood).",
        msg_pet_cooldown = "Wait %d min before petting again.",
        msg_game_won = "You won! +%d Mood.",
        msg_game_lost = "Nice try! +%d Mood.",
        msg_game_cap = "Fun round! (Daily mood reward cap reached; still fun to play).",
        msg_new_egg = "A fresh egg appeared! Tap 'Hatch & Name' whenever you're ready.",
        msg_renamed = "Your pet is now named %s.",
        msg_streak_restored = "Golden Candy used! Reading streak restored: %d days ♥",
        msg_no_lost_streak = "There is no lost reading streak to restore right now.",

        -- Action buttons
        btn_hatch = "Hatch & Name",
        btn_feed = "Feed (%d)",
        btn_clean = "Clean",
        btn_pet = "Pet",
        btn_play = "Play",
        btn_new_egg = "New Egg",
        btn_view_memorial = "View History",

        -- Foods
        food_apple = "Apple",
        food_onigiri = "Onigiri",
        food_burger = "Burger",
        food_ramen = "Ramen",
        food_icecream = "Ice Cream",
        food_cake = "Cake",
        food_tea = "Green Tea",
        food_golden_candy = "Golden Candy",
        feed_title = "Food Pantry",
        feed_card_qty = "x%d",
        feed_card_hunger = "+%d Hunger",
        feed_card_mood = "+%d Mood",
        feed_card_hygiene = "+%d Hyg.",
        feed_card_streak_restore = "Restores lost streak",
        feed_card_hint = "Tap a food to feed %s",
        feed_empty_short = "Empty pantry: read %d more min to earn food.",
        feed_item_label = "%s (x%d)  +%d Hunger, +%d Mood",
        feed_item_label_hyg = "%s (x%d)  +%d Hunger, +%d Mood, +%d Hygiene",
        feed_empty = "Your pantry is empty.\n\nRead %d more min today to reach your daily goal (%d min) and earn 1-3 random foods.",
        feed_empty_done = "Your pantry is empty.\n\nYou already reached today's goal; read another %d min block for bonus food.",
        btn_cancel = "Cancel",

        -- Naming dialog
        name_title = "Name your pet",
        name_hint = "Mochi",
        btn_ok = "OK",

        -- Settings dialog
        settings_title = "KindlePet Settings",
        setting_goal = "Daily reading goal: %d min",
        setting_goal_title = "Daily goal (minutes)",
        setting_goal_info = "Reaching this daily target grants 1-3 random foods.",
        setting_lang = "Language: %s",
        lang_name_es = "Español",
        lang_name_en = "English",
        lang_name_fr = "Français",
        lang_name_auto = "Auto (%s)",
        setting_rename = "Rename pet (%s)",
        setting_animations = "E-ink animations: %s",
        val_on = "On",
        val_off = "Off",
        setting_color_mode = "Color mode: %s",
        color_mode_auto = "Auto (%s)",
        color_mode_color = "Color",
        color_mode_bw = "Black & white",
        setting_source = "Reading source: %s",
        source_statistics = "KOReader Statistics (statistics.sqlite3)",
        source_session = "Internal session timer",
        setting_reset = "Reset pet (new egg)",
        setting_reset_confirm = "Reset and start a new egg? Your current hatched pet will be recorded in History.",
        setting_instructions = "Instructions / How to play",
        setting_test_popup = "Test goal popup",
        setting_cat_general = "General settings",
        setting_cat_pet = "Pet",
        instructions_title = "How to play KindlePet",
        instructions_body = [[• Daily reading = Food
Reach your daily reading goal (default 30 min) to earn 1-3 random foods and see your companion pop up smiling at the bottom-left without interrupting your book.
• Streaks, bonus reading & Golden Candy
Every 3-day streak grants a special treat (Cake, Green Tea, Ice Cream, or Golden Candy). Golden Candy restores a lost reading streak without changing hunger or mood. Extra full reading blocks in the same day award up to 3 bonus foods.

• Quick screen taps
  - Tap the egg to hatch & name your pet.
  - Tap your pet directly to pet them (30-min cooldown).
  - Tap the 3 bottom circles (showing exact %):
    1. Fork & knife (Hunger) → Open food pantry.
    2. Soap bar (Hygiene) → Clean up messes.
    3. Smiley face (Mood) → Visual menu with Shell Game (1h cooldown), Rock, Paper, Scissors (1h cooldown), and Pet (30 min). Up to 5 mood rewards/day.

• Animals, Color Mode, growth & care
Each egg hatches randomly into 1 of 6 animals: Dog, Cat, Chicken, Frog, Axolotl, or Squirrel. Supports automatic Color Mode on color e-readers (Kobo Clara Colour, Kindle Colorsoft...) or B/W, plus English, Spanish & French in General settings. Pets evolve with days alive & reading time (Egg → Baby → Young → Adult). 1-2 cares/day keep them thriving; ~2-3 days neglected makes them sick, and ~5-6 days archives them in History.

• Bookshelf & safe updates
In Settings you can toggle KindlePet on your main Bookshelf shelf. Save data lives outside the plugin folder, so updating never erases your pet.]],

        -- Memorial dialog
        memorial_title = "Pet History",
        memorial_empty = "No past pets recorded yet.\nTake good care of your current companion.",
        memorial_entry = "• %s (%s) — %d days, %d min read (%s)",

        -- Minigame (Shell Game)
        game_title = "Play: Find Your Pet",
        game_show = "Watch closely where %s hides!",
        game_cover = "Covering the cups...",
        game_shuffle = "Shuffling (%d/%d): Cup %d ↔ Cup %d",
        game_pick = "Which cup hides %s?",
        game_btn_cup = "Cup %d",
        game_win = "You found %s in Cup %d! ♥",
        game_lose = "Oops! %s was in Cup %d.",
        game_cup_swap_tag = "↔",
        game_cup_pick_tag = "★",
        btn_play_again = "Play Again",
        btn_back = "Back",
        cooldown_remaining_short = "%d min",

        -- Mood menu & Rock-Paper-Scissors
        mood_menu_title = "Play & Care",
        mood_menu_pet = "Pet",
        mood_menu_pet_sub = "Give affection (+12 Mood)",
        mood_menu_cups = "Play: Shell Game",
        mood_menu_cups_sub = "Find your hidden pet",
        mood_menu_rps = "Play: Rock, Paper, Scissors",
        mood_menu_rps_sub = "Boost mood in 1 round",
        rps_title = "Rock, Paper, Scissors",
        rps_prompt = "Pick your move against %s!",
        rps_rock = "Rock",
        rps_paper = "Paper",
        rps_scissors = "Scissors",
        rps_you = "You",
        rps_win = "You win! %s beats %s ♥",
        rps_lose = "You lose! %s beats %s.",
        rps_tie = "Tie (%s)! Pick again for free.",
        rps_try_again = "Choose your move:",

        -- Bookshelf integration
        setting_bookshelf_shelf = "Show on Bookshelf shelf: %s",
        bookshelf_shelf_added = "KindlePet added to your main Bookshelf shelf.",
        bookshelf_shelf_removed = "KindlePet removed from your main Bookshelf shelf.",
        bookshelf_shelf_failed = "Could not update Bookshelf shelf (create a book shelf first).",
        bookshelf_title = "KindlePet",
        bookshelf_summary = "Your KindlePet virtual pet. Works offline.",
        bookshelf_style_label = "Style: %s",
        bookshelf_style_tamagotchi = "Tamagotchi",
        bookshelf_style_pet = "Pet only",
        bookshelf_show_name = "Show name: %s",
        bookshelf_open_now = "Open KindlePet",

        -- Bottom-left goal achievement popup
        goal_popup_title = "Goal complete! ♥",
        goal_popup_foods = "+%s",
        goal_popup_streak = "%d-day streak: +%s",
    },
    fr = {
        plugin_name = "KindlePet",
        plugin_desc = "Compagnon virtuel façon Tamagotchi lié à votre lecture quotidienne.",

        -- Header & stages
        stage_egg = "Œuf",
        stage_baby = "Bébé",
        stage_young = "Jeune",
        stage_adult = "Adulte",
        stage_dead = "Parti",
        species_dog = "Chien",
        species_cat = "Chat",
        species_chicken = "Poule",
        species_frog = "Grenouille",
        species_axolotl = "Axolotl",
        species_squirrel = "Écureuil",
        header_species_stage = "%s (%s)",
        age_days_one = "1 jour",
        age_days_many = "%d jours",
        age_new = "Nouveau-né",
        egg_ready = "Prêt à éclore",

        -- Top buttons
        btn_memorial = "Historique",
        btn_settings = "Paramètres",
        btn_close = "✕",

        -- Reading bar
        reading_progress = "Lecture aujourd'hui : %d / %d min • Série : %d j",
        reading_goal_done = "✓ Objectif atteint (%d/%d min) • Série : %d j",
        reading_reward_banner = "Objectif quotidien atteint ! +%s",
        reading_streak_bonus = " (Bonus série %d j : +%s)",
        reading_extra_banner = "Lecture bonus ! +%s",
        reading_toast_goal = "KindlePet : Objectif du jour atteint ! Reçu : %s",
        reading_toast_extra = "KindlePet : Bonus de lecture ! Reçu : %s",

        -- Stats
        stat_hunger = "Faim",
        stat_hygiene = "Hygiène",
        stat_happiness = "Humeur",
        stat_percent = "%d%%",

        -- Status captions & badges
        status_egg = "Un œuf mystérieux... Quel animal va éclore ? Touchez « Faire éclore ».",
        status_dead = "%s a rejoint le paradis Tamagotchi après %d jours. Vous pouvez couver un nouvel œuf.",
        status_sick = "%s est malade/triste ! Nourrissez, lavez ou amusez-le vite.",
        status_hungry = "%s a faim. Lisez pour obtenir de la nourriture ou donnez-lui un encas.",
        status_dirty = "C'est sale ! Nettoyez l'espace de %s.",
        status_sad = "%s s'ennuie. Caressez-le ou faites une partie.",
        status_happy = "%s est heureux et en pleine forme.",
        status_evolved = "%s a évolué en %s !",

        -- Action feedback captions
        msg_hatched = "%s (%s) vient d'éclore ! Prenez-en soin en lisant chaque jour.",
        msg_fed = "%s a mangé %s (+%d Faim, +%d Humeur).",
        msg_cleaned = "Tout propre ! (+%d Hygiène).",
        msg_already_clean = "%s est déjà impeccable.",
        msg_petted = "%s a adoré les caresses ! (+%d Humeur).",
        msg_pet_cooldown = "Attendez %d min avant de caresser à nouveau.",
        msg_game_won = "Gagné ! +%d Humeur.",
        msg_game_lost = "Bien essayé ! +%d Humeur.",
        msg_game_cap = "Belle partie ! (Limite quotidienne de récompenses atteinte ; toujours amusant).",
        msg_new_egg = "Un nouvel œuf est apparu ! Touchez « Faire éclore et nommer » quand vous voulez.",
        msg_renamed = "Votre compagnon s'appelle désormais %s.",
        msg_streak_restored = "Bonbon doré utilisé ! Série restaurée : %d jours ♥",
        msg_no_lost_streak = "Aucune série perdue à restaurer pour le moment.",

        -- Action buttons
        btn_hatch = "Faire éclore et nommer",
        btn_feed = "Nourrir (%d)",
        btn_clean = "Nettoyer",
        btn_pet = "Caresser",
        btn_play = "Jouer",
        btn_new_egg = "Nouvel œuf",
        btn_view_memorial = "Voir l'historique",

        -- Foods
        food_apple = "Pomme",
        food_onigiri = "Onigiri",
        food_burger = "Burger",
        food_ramen = "Ramen",
        food_icecream = "Glace",
        food_cake = "Gâteau",
        food_tea = "Thé vert",
        food_golden_candy = "Bonbon doré",
        feed_title = "Garde-manger",
        feed_card_qty = "x%d",
        feed_card_hunger = "+%d Faim",
        feed_card_mood = "+%d Humeur",
        feed_card_hygiene = "+%d Hyg.",
        feed_card_streak_restore = "Restaure la série perdue",
        feed_card_hint = "Touchez un aliment pour nourrir %s",
        feed_empty_short = "Garde-manger vide : lisez encore %d min.",
        feed_item_label = "%s (x%d)  +%d Faim, +%d Humeur",
        feed_item_label_hyg = "%s (x%d)  +%d Faim, +%d Humeur, +%d Hygiène",
        feed_empty = "Votre garde-manger est vide.\n\nLisez encore %d min aujourd'hui pour atteindre votre objectif (%d min) et gagner 1 à 3 aliments au hasard.",
        feed_empty_done = "Votre garde-manger est vide.\n\nObjectif du jour déjà atteint ; lisez un autre bloc de %d min pour un aliment bonus.",
        btn_cancel = "Annuler",

        -- Naming dialog
        name_title = "Nommer votre compagnon",
        name_hint = "Mochi",
        btn_ok = "OK",

        -- Settings dialog
        settings_title = "Paramètres KindlePet",
        setting_goal = "Objectif quotidien : %d min",
        setting_goal_title = "Objectif quotidien (minutes)",
        setting_goal_info = "Atteindre cet objectif chaque jour offre 1 à 3 aliments au hasard.",
        setting_lang = "Langue : %s",
        lang_name_es = "Español",
        lang_name_en = "English",
        lang_name_fr = "Français",
        lang_name_auto = "Auto (%s)",
        setting_rename = "Renommer (%s)",
        setting_animations = "Animations e-ink : %s",
        val_on = "Activées",
        val_off = "Désactivées",
        setting_color_mode = "Mode couleur : %s",
        color_mode_auto = "Auto (%s)",
        color_mode_color = "Couleur",
        color_mode_bw = "Noir et blanc",
        setting_source = "Source de lecture : %s",
        source_statistics = "Statistiques KOReader (statistics.sqlite3)",
        source_session = "Minuteur de session interne",
        setting_reset = "Réinitialiser (nouvel œuf)",
        setting_reset_confirm = "Réinitialiser et commencer un nouvel œuf ? Votre compagnon actuel sera enregistré dans l'historique.",
        setting_instructions = "Instructions / Comment jouer",
        setting_test_popup = "Tester l'alerte d'objectif",
        setting_cat_general = "Paramètres généraux",
        setting_cat_pet = "Compagnon",
        instructions_title = "Comment jouer à KindlePet",
        instructions_body = [[• Lecture quotidienne = Nourriture
Lisez jusqu'à atteindre votre objectif du jour (30 min par défaut) pour gagner 1 à 3 aliments au hasard et voir votre compagnon sourire en bas à gauche sans couper votre lecture.
• Série, bonus et Bonbon doré
Tous les 3 jours de série vous recevez une friandise spéciale (Gâteau, Thé vert, Glace ou Bonbon doré). Le Bonbon doré restaure une série perdue sans modifier la faim ni l'humeur. Chaque bloc complet supplémentaire dans la journée rapporte jusqu'à 3 aliments bonus.

• Commandes rapides à l'écran
  - Touchez l'œuf pour le faire éclore et lui donner un nom.
  - Touchez directement votre compagnon pour le caresser (30 min d'attente).
  - Touchez les 3 cercles du bas (avec leur % exact) :
    1. Fourchette et couteau (Faim) → Ouvrir le garde-manger.
    2. Savonnette (Hygiène) → Nettoyer les saletés.
    3. Visage souriant (Humeur) → Menu Gobelets (1 h), Pierre, Feuille, Ciseaux (1 h) et Caresser (30 min). Jusqu'à 5 récompenses/jour.

• Animaux, mode couleur et soins
Chaque œuf donne 1 des 6 animaux : Chien, Chat, Poule, Grenouille, Axolotl ou Écureuil. Le mode couleur s'active automatiquement sur liseuse couleur (Kobo Clara Colour, Kindle Colorsoft...) ou en N&B, avec Español / English / Français dans Paramètres généraux. Évolution selon les jours et minutes lues (Œuf → Bébé → Jeune → Adulte).

• Bookshelf et mises à jour sûres
Dans les Paramètres, affichez ou masquez KindlePet sur votre étagère Bookshelf. La sauvegarde est hors du dossier du plugin, les mises à jour conservent votre partie intacte.]],

        -- Memorial dialog
        memorial_title = "Historique des compagnons",
        memorial_empty = "Aucun compagnon enregistré pour le moment.\nPrenez bien soin de votre compagnon actuel.",
        memorial_entry = "• %s (%s) — %d jours, %d min lues (%s)",

        -- Minigame (Shell Game)
        game_title = "Jouer : Où est-il ?",
        game_show = "Regardez bien où se cache %s !",
        game_cover = "On couvre les gobelets...",
        game_shuffle = "Mélange (%d/%d) : Gobelet %d ↔ Gobelet %d",
        game_pick = "Sous quel gobelet est %s ?",
        game_btn_cup = "Gobelet %d",
        game_win = "Trouvé ! %s était sous le Gobelet %d ♥",
        game_lose = "Oups ! %s était sous le Gobelet %d.",
        game_cup_swap_tag = "↔",
        game_cup_pick_tag = "★",
        btn_play_again = "Rejouer",
        btn_back = "Retour",
        cooldown_remaining_short = "%d min",

        -- Mood menu & Rock-Paper-Scissors
        mood_menu_title = "Jeux et caresses",
        mood_menu_pet = "Caresser",
        mood_menu_pet_sub = "Un câlin (+12 Humeur)",
        mood_menu_cups = "Jouer : Gobelets",
        mood_menu_cups_sub = "Trouvez votre compagnon",
        mood_menu_rps = "Jouer : Pierre, Feuille, Ciseaux",
        mood_menu_rps_sub = "Gagnez de l'humeur en 1 tour",
        rps_title = "Pierre, Feuille, Ciseaux",
        rps_prompt = "Choisissez votre coup contre %s !",
        rps_rock = "Pierre",
        rps_paper = "Feuille",
        rps_scissors = "Ciseaux",
        rps_you = "Vous",
        rps_win = "Gagné ! %s bat %s ♥",
        rps_lose = "Perdu ! %s bat %s.",
        rps_tie = "Égalité (%s) ! Rejouez gratuitement.",
        rps_try_again = "Choisissez votre coup :",

        -- Bookshelf integration
        setting_bookshelf_shelf = "Afficher sur l'étagère Bookshelf : %s",
        bookshelf_shelf_added = "KindlePet ajouté à votre étagère principale Bookshelf.",
        bookshelf_shelf_removed = "KindlePet retiré de votre étagère principale Bookshelf.",
        bookshelf_shelf_failed = "Impossible de mettre à jour Bookshelf (créez d'abord une étagère de livres).",
        bookshelf_title = "KindlePet",
        bookshelf_summary = "Votre compagnon virtuel KindlePet. Fonctionne hors ligne.",
        bookshelf_style_label = "Style : %s",
        bookshelf_style_tamagotchi = "Tamagotchi",
        bookshelf_style_pet = "Compagnon seul",
        bookshelf_show_name = "Afficher le nom : %s",
        bookshelf_open_now = "Ouvrir KindlePet",

        -- Bottom-left goal achievement popup
        goal_popup_title = "Objectif atteint ! ♥",
        goal_popup_foods = "+%s",
        goal_popup_streak = "Série %d j : +%s",
    },
}

function I18n.resolveLanguage(setting)
    if setting == "es" or setting == "en" or setting == "fr" then
        return setting
    end
    if setting == "auto" and G_reader_settings then
        local ok, ko_lang = pcall(function()
            return G_reader_settings:readSetting("language")
        end)
        if ok and type(ko_lang) == "string" and ko_lang ~= "" then
            local prefix = ko_lang:sub(1, 2):lower()
            if prefix == "es" or prefix == "fr" or prefix == "en" then
                return prefix
            end
            return "en"
        end
    end
    return "es"
end

function I18n.t(lang, key, ...)
    local dict = STRINGS[lang] or STRINGS.es
    local template = dict[key] or STRINGS.es[key] or key
    if select("#", ...) > 0 then
        local ok, formatted = pcall(string.format, template, ...)
        if ok then
            return formatted
        end
    end
    return template
end

return I18n
