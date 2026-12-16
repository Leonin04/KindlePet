return {
    plugin_name = "KindlePet",
    plugin_desc = "Animale virtuale stile Tamagotchi collegato alla tua lettura quotidiana.",

    -- Header & stages
    stage_egg = "Uovo",
    stage_baby = "Cucciolo",
    stage_young = "Giovane",
    stage_adult = "Adulto",
    stage_dead = "Scomparso",
    species_dog = "Cane",
    species_cat = "Gatto",
    species_chicken = "Gallina",
    species_frog = "Rana",
    species_axolotl = "Axolotl",
    species_squirrel = "Scoiattolo",
    species_dragon = "Drago",
    species_owl = "Gufo",
    species_snake = "Serpente",
    species_hamster = "Criceto",
    header_species_stage = "%s (%s)",
    age_days_one = "1 giorno",
    age_days_many = "%d giorni",
    age_new = "Appena nato",
    egg_ready = "Pronto a schiudersi",

    -- Top buttons
    btn_memorial = "Cronologia",
    btn_settings = "Impostazioni",
    btn_close = "✕",

    -- Reading bar
    reading_progress = "Lettura oggi: %d / %d min • Serie: %d g",
    reading_goal_done = "✓ Obiettivo raggiunto (%d/%d min) • Serie: %d g",
    reading_reward_banner = "Obiettivo raggiunto! +%s",
    reading_streak_bonus = " (Bonus serie %d g: +%s)",
    reading_extra_banner = "Lettura bonus! +%s",
    reading_toast_goal = "KindlePet: Obiettivo quotidiano raggiunto! Hai ottenuto: %s",
    reading_toast_extra = "KindlePet: Bonus di lettura extra! Hai ottenuto: %s",
    reading_extra_progress = "Sfida extra oggi: %d / %d min",
    reading_extra_done = "✓ Sfida extra completata (%d/%d min)",
    extra_popup_title = "Sfida extra! ★",

    -- Stats
    stat_hunger = "Fame",
    stat_hygiene = "Igiene",
    stat_happiness = "Umore",
    stat_percent = "%d%%",

    -- Status captions & badges
    status_egg = "Un uovo misterioso... Che animale uscirà? Tocca 'Schiudi' per scoprirlo.",
    status_dead = "%s è salito al cielo dei Tamagotchi dopo %d giorni. Puoi covare un nuovo uovo.",
    status_sick = "%s sta male/è triste! Dagli cibo, pulizia o affetto al più presto.",
    status_hungry = "%s ha fame. Leggi per ottenere cibo o dagli uno spuntino.",
    status_dirty = "È sporco! Pulisci %s perché torni a stare comodo.",
    status_sad = "%s si annoia. Accarezzalo o fai una partita.",
    status_happy = "%s è felice e in salute.",
    status_evolved = "%s si è evoluto in %s!",

    -- Action feedback captions
    msg_hatched = "Dall'uovo è nato %s (%s)! Prenditene cura leggendo ogni giorno.",
    msg_fed = "%s ha mangiato %s (+%d Fame, +%d Umore).",
    msg_cleaned = "Tutto splendente! (+%d Igiene).",
    msg_already_clean = "%s è già pulitissimo.",
    msg_petted = "%s ha adorato le coccole! (+%d Umore).",
    msg_pet_cooldown = "Attendi %d min prima di accarezzarlo di nuovo.",
    msg_game_won = "Vittoria! +%d Umore.",
    msg_game_lost = "Bel tentativo. +%d Umore.",
    msg_game_cap = "Bella partita! (Limite giornaliero di premi raggiunto; resta comunque divertente).",
    msg_new_egg = "È apparso un nuovo uovo! Tocca 'Schiudi e dai un nome' quando vuoi.",
    msg_renamed = "Il tuo compagno ora si chiama %s.",
    msg_streak_restored = "Caramella dorata usata! Serie recuperata: %d giorni ♥",
    msg_no_lost_streak = "Non c'è nessuna serie persa da recuperare ora.",

    -- Action buttons
    btn_hatch = "Schiudi e dai un nome",
    btn_feed = "Dai da mangiare (%d)",
    btn_clean = "Pulisci",
    btn_pet = "Accarezza",
    btn_play = "Gioca",
    btn_new_egg = "Nuovo uovo",
    btn_view_memorial = "Vedi cronologia",

    -- Foods
    food_apple = "Mela",
    food_onigiri = "Onigiri",
    food_burger = "Hamburger",
    food_ramen = "Ramen",
    food_icecream = "Gelato",
    food_cake = "Torta",
    food_tea = "Tè verde",
    food_golden_candy = "Caramella dorata",
    feed_title = "Dispensa",
    feed_card_qty = "x%d",
    feed_card_hunger = "+%d Fame",
    feed_card_mood = "+%d Umore",
    feed_card_hygiene = "+%d Ig.",
    feed_card_streak_restore = "Recupera serie persa",
    feed_card_hint = "Tocca un cibo per darlo a %s",
    feed_empty_short = "Dispensa vuota: leggi altri %d min per ottenere cibo.",
    feed_item_label = "%s (x%d)  +%d Fame, +%d Umore",
    feed_item_label_hyg = "%s (x%d)  +%d Fame, +%d Umore, +%d Igiene",
    feed_empty = "Non hai più cibo in dispensa.\n\nLeggi altri %d min oggi per completare il tuo obiettivo (%d min) e guadagnare 1-3 cibi casuali.",
    feed_empty_done = "Non hai più cibo in dispensa.\n\nHai già raggiunto l'obiettivo di oggi; leggi un altro blocco da %d min per cibo extra.",
    btn_cancel = "Annulla",

    -- Naming dialog
    name_title = "Nome del tuo compagno",
    name_hint = "Mochi",
    btn_ok = "OK",

    -- Settings dialog
    settings_title = "Impostazioni KindlePet",
    setting_goal = "Obiettivo quotidiano di lettura: %d min",
    setting_goal_title = "Obiettivo quotidiano (minuti)",
    setting_goal_info = "Raggiungendo questo tempo al giorno otterrai 1-3 cibi casuali.",
    setting_lang = "Lingua: %s",
    lang_name_es = "Español",
    lang_name_en = "English",
    lang_name_fr = "Français",
    lang_name_it = "Italiano",
    lang_name_pt = "Português",
    lang_name_auto = "Automatico (%s)",
    setting_rename = "Rinomina (%s)",
    setting_animations = "Animazioni e-ink: %s",
    val_on = "Attive",
    val_off = "Disattive",
    setting_color_mode = "Modalità colore: %s",
    color_mode_auto = "Automatico (%s)",
    color_mode_color = "Colori",
    color_mode_bw = "Bianco e nero",
    setting_source = "Fonte di lettura: %s",
    source_statistics = "Statistiche KOReader (statistics.sqlite3)",
    source_session = "Timer interno di sessione",
    setting_reset = "Riavvia animale (nuovo uovo)",
    setting_reset_wait = "Riavvia animale (attendi %s)",
    msg_reset_cooldown = "Puoi riavviare manualmente il tuo compagno solo una volta ogni 24 ore.\n\nTempo rimanente: %s.",
    setting_reset_confirm = "Vuoi davvero riavviare e iniziare un nuovo uovo? Il compagno attuale passerà nella cronologia.",
    setting_instructions = "Istruzioni / Come giocare",
    setting_test_popup = "Prova avviso obiettivo",
    setting_cat_general = "Impostazioni generali",
    setting_cat_pet = "Compagno",
    instructions_title = "Come giocare a KindlePet",
    instructions_body = [[• Lettura quotidiana = Cibo
Leggi fino a raggiungere il tuo obiettivo giornaliero (30 min predefiniti) per ricevere 1-3 cibi casuali e vedere il tuo compagno sorridere in basso a sinistra senza interrompere la lettura.
• Serie, sfida extra e Caramella dorata
Ogni 3 giorni consecutivi ricevi un premio speciale (Torta, Tè verde, Gelato o Caramella dorata). La Caramella dorata recupera una serie persa senza cambiare fame né umore. Completando l'obiettivo si sblocca una sfida extra casuale (15, 20 o 25 min) con premio aggiuntivo.

• Controlli rapidi sullo schermo
  - Tocca l'uovo per schiuderlo e scegliere il nome.
  - Tocca direttamente il tuo compagno per accarezzarlo (30 min di attesa).
  - Tocca l'icona a freccia in alto a sinistra per vedere quanto manca all'evoluzione.
  - Tocca i 3 cerchi in basso (con la % esatta):
1. Forchetta e coltello (Fame) → Apri dispensa.
2. Saponetta (Igiene) → Pulisci lo sporco.
3. Faccina felice (Umore) → Menu Bicchieri (1 h), Sasso, Carta, Forbici (1 h) e Accarezza (30 min). Fino a 5 premi al giorno.

• Animali, colori, evoluzione e cure
Ogni uovo schiude 1 di 10 animali: Cane, Gatto, Gallina, Rana, Axolotl, Scoiattolo, Drago, Gufo, Serpente o Criceto. Supporta modalità a colori e 5 lingue (Español, English, Français, Italiano, Português). Evolve con giorni e minuti letti (Uovo → Cucciolo → Giovane → Adulto). Riavvio manuale limitato a 1 volta ogni 24 ore.

• Bookshelf, SimpleUI e aggiornamenti sicuri
Compatibile con Bookshelf e SimpleUI sulla schermata iniziale. I salvataggi restano fuori dalla cartella del plugin.]],

    -- Memorial dialog
    memorial_title = "Cronologia compagni",
    memorial_empty = "Nessun compagno passato registrato.\nPrenditi cura del tuo compagno attuale.",
    memorial_entry = "• %s (%s) — %d giorni, %d min letti (%s)",

    -- Minigame (Shell Game)
    game_title = "Gioca: Dov'è?",
    game_show = "Guarda bene dov'è %s!",
    game_cover = "Coprendo i bicchieri...",
    game_shuffle = "Mescolando (%d/%d): Bicchiere %d ↔ Bicchiere %d",
    game_pick = "In quale bicchiere è %s?",
    game_btn_cup = "Bicchiere %d",
    game_win = "Indovinato! %s era nel Bicchiere %d ♥",
    game_lose = "Ops! %s era nel Bicchiere %d.",
    game_cup_swap_tag = "↔",
    game_cup_pick_tag = "★",
    btn_play_again = "Gioca ancora",
    btn_back = "Indietro",
    cooldown_remaining_short = "%d min",

    -- Mood menu & Rock-Paper-Scissors
    mood_menu_title = "Gioco e coccole",
    mood_menu_pet = "Accarezza",
    mood_menu_pet_sub = "Fai una coccola (+12 Umore)",
    mood_menu_cups = "Gioca: Bicchieri",
    mood_menu_cups_sub = "Trova il tuo compagno",
    mood_menu_rps = "Gioca: Sasso, Carta, Forbici",
    mood_menu_rps_sub = "Guadagna umore in 1 round",
    rps_title = "Sasso, Carta, Forbici",
    rps_prompt = "Cosa scegli contro %s?",
    rps_rock = "Sasso",
    rps_paper = "Carta",
    rps_scissors = "Forbici",
    rps_you = "Tu",
    rps_win = "Hai vinto! %s batte %s ♥",
    rps_lose = "Hai perso! %s batte %s.",
    rps_tie = "Pareggio (%s)! Scegli di nuovo gratis.",
    rps_try_again = "Scegli la tua mossa:",

    -- Bookshelf integration
    setting_bookshelf_shelf = "Mostra su scaffale Bookshelf: %s",
    bookshelf_shelf_added = "KindlePet aggiunto al tuo scaffale principale Bookshelf.",
    bookshelf_shelf_removed = "KindlePet rimosso dal tuo scaffale principale Bookshelf.",
    bookshelf_shelf_failed = "Impossibile aggiornare Bookshelf (crea prima uno scaffale con libri).",
    bookshelf_title = "KindlePet",
    bookshelf_summary = "Il tuo compagno virtuale KindlePet. Funziona offline.",
    bookshelf_style_label = "Stile: %s",
    bookshelf_style_tamagotchi = "Tamagotchi",
    bookshelf_style_pet = "Solo compagno",
    bookshelf_show_name = "Mostra nome: %s",
    bookshelf_open_now = "Apri KindlePet",

    -- Bottom-left goal achievement popup
    goal_popup_title = "Obiettivo raggiunto! ♥",
    goal_popup_foods = "+%s",
    goal_popup_streak = "Serie %d g: +%s",

    -- Evolution progress dialog
    evo_title = "Progresso evoluzione",
    evo_max = "%s ha raggiunto lo stadio massimo (%s).\nGiorni vivo: %d • Lettura insieme: %d min.",
    evo_progress_body = "Stadio attuale: %s → Prossimo: %s\n\n• Giorni: %d / %d (mancano %d g)\n• Lettura con te: %d / %d min (mancano %d min)\n• Evoluzione automatica col tempo: tra %d giorno/i.",
    evo_sick_warning = "⚠ Il tuo compagno è malato/trascurato: curalo prima perché possa evolversi.",

    -- SimpleUI module
    simpleui_tap_hint = "Tocca per aprire KindlePet",
    setting_simpleui_home = "Mostra su SimpleUI: %s",
    simpleui_home_added = "KindlePet aggiunto alla schermata iniziale di SimpleUI.",
    simpleui_home_removed = "KindlePet rimosso dalla schermata iniziale di SimpleUI.",
    simpleui_home_failed = "Impossibile aggiornare la schermata iniziale di SimpleUI.",
}
