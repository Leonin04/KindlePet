return {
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
    species_dragon = "Dragon",
    species_owl = "Owl",
    species_snake = "Snake",
    species_hamster = "Hamster",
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
    reading_extra_progress = "Bonus challenge today: %d / %d min",
    reading_extra_done = "✓ Bonus challenge complete (%d/%d min)",
    extra_popup_title = "Bonus challenge! ★",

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
    lang_name_it = "Italiano",
    lang_name_pt = "Português",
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
    setting_reset_wait = "Reset pet (wait %s)",
    msg_reset_cooldown = "You can only manually reset your pet once every 24h.\n\nTime remaining: %s.",
    setting_reset_confirm = "Reset and start a new egg? Your current hatched pet will be recorded in History.",
    setting_instructions = "Instructions / How to play",
    setting_test_popup = "Test goal popup",
    setting_cat_general = "General settings",
    setting_cat_pet = "Pet",
    instructions_title = "How to play KindlePet",
    instructions_body = [[• Daily reading = Food
Reach your daily reading goal (default 30 min) to earn 1-3 random foods and see your companion pop up smiling at the bottom-left without interrupting your book.
• Streaks, bonus challenge & Golden Candy
Every 3-day streak grants a special treat (Cake, Green Tea, Ice Cream, or Golden Candy). Golden Candy restores a lost reading streak without changing hunger or mood. Completing your daily goal unlocks a random extra challenge (15, 20, or 25 min) for bonus snacks.

• Quick screen taps
  - Tap the egg to hatch & name your pet.
  - Tap your pet directly to pet them (30-min cooldown).
  - Tap the top-left evolution arrow icon to see days & reading left to evolve.
  - Tap the 3 bottom circles (showing exact %):
1. Fork & knife (Hunger) → Open food pantry.
2. Soap bar (Hygiene) → Clean up messes.
3. Smiley face (Mood) → Visual menu with Shell Game (1h cooldown), Rock, Paper, Scissors (1h cooldown), and Pet (30 min). Up to 5 mood rewards/day.

• Animals, Color Mode, growth & care
Each egg hatches randomly into 1 of 10 animals: Dog, Cat, Chicken, Frog, Axolotl, Squirrel, Dragon, Owl, Snake, or Hamster. Supports Color Mode and 5 languages (Español, English, Français, Italiano, Português). Pets evolve with days alive & reading time (Egg → Baby → Young → Adult). Manual resets have a 24h cooldown while your pet is alive.

• Bookshelf, SimpleUI & safe updates
Compatible with Bookshelf and SimpleUI home widgets. Save data lives outside the plugin folder, so updating never erases your pet.]],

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

    -- Evolution progress dialog
    evo_title = "Evolution progress",
    evo_max = "%s has reached max stage (%s).\nDays alive: %d • Reading together: %d min.",
    evo_progress_body = "Current stage: %s → Next: %s\n\n• Days: %d / %d (%d d left)\n• Reading together: %d / %d min (%d min left)\n• Time-only evolution: in %d day(s).",
    evo_sick_warning = "⚠ Your pet is sick/neglected: care for them first so they can evolve.",

    -- SimpleUI module
    simpleui_tap_hint = "Tap to open KindlePet",
    setting_simpleui_home = "Show on SimpleUI home: %s",
    simpleui_home_added = "KindlePet added to SimpleUI Home Screen.",
    simpleui_home_removed = "KindlePet removed from SimpleUI Home Screen.",
    simpleui_home_failed = "Could not update SimpleUI Home Screen.",
}
