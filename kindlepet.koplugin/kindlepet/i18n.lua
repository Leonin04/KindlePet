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
        feed_title = "Despensa de comida",
        feed_card_qty = "x%d",
        feed_card_hunger = "+%d Hambre",
        feed_card_mood = "+%d Ánimo",
        feed_card_hygiene = "+%d Hig.",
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
        lang_name_auto = "Automático (%s)",
        setting_rename = "Renombrar mascota (%s)",
        setting_animations = "Animaciones e-ink: %s",
        val_on = "Activadas",
        val_off = "Desactivadas",
        setting_source = "Fuente de lectura: %s",
        source_statistics = "Estadísticas KOReader (statistics.sqlite3)",
        source_session = "Contador interno de sesión",
        setting_reset = "Reiniciar mascota (nuevo huevo)",
        setting_reset_confirm = "¿Seguro que quieres reiniciar y empezar un nuevo huevo? La mascota actual pasará al historial si ya nació.",
        setting_instructions = "Instrucciones / Cómo jugar",
        setting_test_popup = "Probar aviso de meta",
        instructions_title = "Cómo jugar a KindlePet",
        instructions_body = [[• Lectura diaria = Comida
Lee hasta alcanzar tu objetivo diario (por defecto 30 min) para que tu mascota te dé 1-3 comidas al azar y aparezca sonriendo abajo a la izquierda sin cortar tu lectura.
• Racha y lectura extra
Cada 3 días seguidos cumpliendo tu meta recibes un premio especial (Pastel o Té verde). Si lees bloques completos adicionales en el mismo día, ganas hasta 3 comidas extra.

• Controles rápidos en pantalla
  - Toca el huevo para incubar y elegir nombre.
  - Toca a tu mascota directamente para acariciarla (30 min entre caricias).
  - Toca los 3 círculos de abajo directamente:
    1. Tenedor y cuchillo (Hambre) → Abrir despensa y dar de comer.
    2. Pastilla de jabón (Higiene) → Limpiar suciedades.
    3. Carita feliz (Ánimo) → Jugar al minijuego de los vasitos (hasta 5 premios al día).

• Animales, evolución y cuidados
Al incubar nace al azar uno de 6 animales: Perro, Gato, Gallina, Rana, Ajolote o Ardilla. Evolucionan según sus días de vida y minutos leídos (Huevo → Bebé → Joven → Adulto).
Con 1-2 cuidados al día estará feliz. Si pasa ~2-3 días descuidada enferma; tras ~5-6 días sin cuidados se marcha al Historial.

• Bookshelf y actualizaciones
En Ajustes puedes añadir o quitar el icono de KindlePet de tu repisa principal de Bookshelf. Tu mascota se guarda fuera de la carpeta del plugin, así que actualizar desde App Store nunca borra tu partida.]],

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
        feed_title = "Food Pantry",
        feed_card_qty = "x%d",
        feed_card_hunger = "+%d Hunger",
        feed_card_mood = "+%d Mood",
        feed_card_hygiene = "+%d Hyg.",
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
        lang_name_auto = "Auto (%s)",
        setting_rename = "Rename pet (%s)",
        setting_animations = "E-ink animations: %s",
        val_on = "On",
        val_off = "Off",
        setting_source = "Reading source: %s",
        source_statistics = "KOReader Statistics (statistics.sqlite3)",
        source_session = "Internal session timer",
        setting_reset = "Reset pet (new egg)",
        setting_reset_confirm = "Reset and start a new egg? Your current hatched pet will be recorded in History.",
        setting_instructions = "Instructions / How to play",
        setting_test_popup = "Test goal popup",
        instructions_title = "How to play KindlePet",
        instructions_body = [[• Daily reading = Food
Reach your daily reading goal (default 30 min) to earn 1-3 random foods and see your companion pop up smiling at the bottom-left without interrupting your book.
• Streaks & bonus reading
Every 3-day goal streak grants a special treat (Cake or Green Tea). Reading extra full goal blocks in the same day awards up to 3 bonus foods.

• Quick screen taps
  - Tap the egg to hatch & name your pet.
  - Tap your pet directly to pet them (30-min cooldown).
  - Tap the 3 bottom circles directly:
    1. Fork & knife (Hunger) → Open food pantry.
    2. Soap bar (Hygiene) → Clean up messes.
    3. Smiley face (Mood) → Play the shell minigame (up to 5 rewarded rounds/day).

• Animals, growth & daily care
Each egg hatches randomly into 1 of 6 animals: Dog, Cat, Chicken, Frog, Axolotl, or Squirrel. They evolve with days alive & reading time (Egg → Baby → Young → Adult).
1-2 cares/day keep them thriving. ~2-3 days without care makes them sick; ~5-6 days of neglect archives them in History.

• Bookshelf & safe updates
In Settings you can toggle the KindlePet icon on your main Bookshelf shelf. Save data lives outside the plugin folder, so updating via App Store keeps your pet safe.]],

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
}

function I18n.resolveLanguage(setting)
    if setting == "es" or setting == "en" then
        return setting
    end
    if setting == "auto" and G_reader_settings then
        local ok, ko_lang = pcall(function()
            return G_reader_settings:readSetting("language")
        end)
        if ok and type(ko_lang) == "string" and ko_lang:sub(1, 2):lower() == "es" then
            return "es"
        elseif ok and type(ko_lang) == "string" and ko_lang ~= "" then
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
