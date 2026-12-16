return {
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
    species_dragon = "Dragon",
    species_owl = "Hibou",
    species_snake = "Serpent",
    species_hamster = "Hamster",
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
    reading_extra_progress = "Défi bonus aujourd'hui : %d / %d min",
    reading_extra_done = "✓ Défi bonus atteint (%d/%d min)",
    extra_popup_title = "Défi bonus ! ★",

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
    lang_name_it = "Italiano",
    lang_name_pt = "Português",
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
    setting_reset_wait = "Réinitialiser (attente %s)",
    msg_reset_cooldown = "Vous ne pouvez réinitialiser manuellement votre compagnon qu'une fois toutes les 24 h.\n\nTemps restant : %s.",
    setting_reset_confirm = "Réinitialiser et commencer un nouvel œuf ? Votre compagnon actuel sera enregistré dans l'historique.",
    setting_instructions = "Instructions / Comment jouer",
    setting_test_popup = "Tester l'alerte d'objectif",
    setting_cat_general = "Paramètres généraux",
    setting_cat_pet = "Compagnon",
    instructions_title = "Comment jouer à KindlePet",
    instructions_body = [[• Lecture quotidienne = Nourriture
Lisez jusqu'à atteindre votre objectif du jour (30 min par défaut) pour gagner 1 à 3 aliments au hasard et voir votre compagnon sourire en bas à gauche sans couper votre lecture.
• Série, défi bonus et Bonbon doré
Tous les 3 jours de série vous recevez une friandise spéciale (Gâteau, Thé vert, Glace ou Bonbon doré). Le Bonbon doré restaure une série perdue sans modifier la faim ni l'humeur. Une fois l'objectif atteint, un défi bonus aléatoire (15, 20 ou 25 min) débloque des aliments supplémentaires.

• Commandes rapides à l'écran
  - Touchez l'œuf pour le faire éclore et lui donner un nom.
  - Touchez directement votre compagnon pour le caresser (30 min d'attente).
  - Touchez l'icône d'évolution en haut à gauche pour voir la progression vers le stade suivant.
  - Touchez les 3 cercles du bas (avec leur % exact) :
1. Fourchette et couteau (Faim) → Ouvrir le garde-manger.
2. Savonnette (Hygiène) → Nettoyer les saletés.
3. Visage souriant (Humeur) → Menu Gobelets (1 h), Pierre, Feuille, Ciseaux (1 h) et Caresser (30 min). Jusqu'à 5 récompenses/jour.

• Animaux, mode couleur et soins
Chaque œuf donne 1 des 10 animaux : Chien, Chat, Poule, Grenouille, Axolotl, Écureuil, Dragon, Hibou, Serpent ou Hamster. Compatible mode couleur et 5 langues (Español, English, Français, Italiano, Português). Évolution selon les jours et minutes lues (Œuf → Bébé → Jeune → Adulte). Réinitialisation manuelle limitée à 1 fois toutes les 24 h.

• Bookshelf, SimpleUI et mises à jour sûres
Compatible avec Bookshelf et SimpleUI sur l'écran d'accueil. La sauvegarde est hors du dossier du plugin, les mises à jour conservent votre partie intacte.]],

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

    -- Evolution progress dialog
    evo_title = "Progrès d'évolution",
    evo_max = "%s a atteint le stade maximal (%s).\nJours en vie : %d • Lecture ensemble : %d min.",
    evo_progress_body = "Stade actuel : %s → Suivant : %s\n\n• Jours : %d / %d (encore %d j)\n• Lecture avec vous : %d / %d min (encore %d min)\n• Évolution automatique par temps : dans %d jour(s).",
    evo_sick_warning = "⚠ Votre compagnon est malade/négligé : soignez-le d'abord pour qu'il puisse évoluer.",

    -- SimpleUI module
    simpleui_tap_hint = "Touchez pour ouvrir KindlePet",
    setting_simpleui_home = "Afficher dans SimpleUI : %s",
    simpleui_home_added = "KindlePet ajouté à l'écran d'accueil SimpleUI.",
    simpleui_home_removed = "KindlePet retiré de l'écran d'accueil SimpleUI.",
    simpleui_home_failed = "Impossible de mettre à jour l'écran d'accueil SimpleUI.",
}
