local Catalog = {}

Catalog.STATE_VERSION = 1

Catalog.PET_COOLDOWN_SECONDS = 1800 -- 30 minutes
Catalog.GAME_COOLDOWN_SECONDS = 3600 -- 1 hour
Catalog.RESET_COOLDOWN_SECONDS = 86400 -- 24 hours
Catalog.VACATION_DURATION_SECONDS = 48 * 3600 -- 2 days
Catalog.MAX_POOPS = 4
Catalog.POOP_INTERVAL_HOURS = 11
Catalog.SICK_NEGLECT_HOURS = 15     -- ~2.25 days from full stats
Catalog.DEATH_NEGLECT_HOURS = 90    -- ~5.38 days from full stats
Catalog.MAX_REWARDED_GAMES_PER_DAY = 5
Catalog.MAX_EXTRA_MILESTONES_PER_DAY = 3
Catalog.EXTRA_GOAL_OPTIONS = { 15, 20, 25 }
Catalog.EGG_HATCH_MINUTES = 15
Catalog.ADOPTION_TICKET_STREAK_DAYS = 7
Catalog.ADOPTION_TICKET_CHANCE_PERCENT = 2
Catalog.MIN_LIFESPAN_DAYS = 21
Catalog.MAX_LIFESPAN_DAYS = 24
Catalog.OLD_AGE_BONUS_FOOD_COUNT = 3
Catalog.MAX_MEMORIAL_ENTRIES = 30
Catalog.MAX_ACTIVITY_LOG_ENTRIES = 40

Catalog.SPECIES_ORDER = { "dog", "cat", "chicken", "frog", "axolotl", "squirrel", "dragon", "owl", "snake", "hamster", "shrimp", "lobster", "pony", "rabbit", "lion", "reindeer" }

Catalog.VALID_SPECIES = {
    dog = true,
    cat = true,
    chicken = true,
    frog = true,
    axolotl = true,
    squirrel = true,
    dragon = true,
    owl = true,
    snake = true,
    hamster = true,
    shrimp = true,
    lobster = true,
    pony = true,
    rabbit = true,
    lion = true,
    reindeer = true,
}

Catalog.FOOD_ORDER = { "apple", "onigiri", "burger", "ramen", "icecream", "cake", "tea", "golden_candy" }

Catalog.FOODS = {
    apple = {
        id = "apple",
        name_key = "food_apple",
        sprite = "food_apple.png",
        hunger = 22,
        happiness = 5,
        hygiene = 0,
        weight = 35,
    },
    onigiri = {
        id = "onigiri",
        name_key = "food_onigiri",
        sprite = "food_onigiri.png",
        hunger = 30,
        happiness = 5,
        hygiene = 0,
        weight = 30,
    },
    burger = {
        id = "burger",
        name_key = "food_burger",
        sprite = "food_burger.png",
        hunger = 40,
        happiness = 15,
        hygiene = 0,
        weight = 18,
    },
    ramen = {
        id = "ramen",
        name_key = "food_ramen",
        sprite = "food_ramen.png",
        hunger = 45,
        happiness = 12,
        hygiene = 0,
        weight = 20,
    },
    icecream = {
        id = "icecream",
        name_key = "food_icecream",
        sprite = "food_icecream.png",
        hunger = 18,
        happiness = 32,
        hygiene = 0,
        weight = 12,
    },
    cake = {
        id = "cake",
        name_key = "food_cake",
        sprite = "food_cake.png",
        hunger = 25,
        happiness = 30,
        hygiene = 0,
        weight = 10,
    },
    tea = {
        id = "tea",
        name_key = "food_tea",
        sprite = "food_tea.png",
        hunger = 35,
        happiness = 25,
        hygiene = 10,
        weight = 5,
    },
    golden_candy = {
        id = "golden_candy",
        name_key = "food_golden_candy",
        sprite = "food_golden_candy.png",
        hunger = 0,
        happiness = 0,
        hygiene = 0,
        weight = 4,
        restores_streak = true,
    },
}

Catalog.STREAK_BONUS_POOL = { "tea", "cake", "icecream", "golden_candy" }

Catalog.EVOLUTION_RULES = {
    baby = {
        next_stage = "young",
        min_days = 2,
        min_minutes = 30,
        fallback_days = 4,
    },
    young = {
        next_stage = "adult",
        min_days = 7,
        min_minutes = 180,
        fallback_days = 10,
    },
}

return Catalog
