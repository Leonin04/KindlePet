local Engine = {}

Engine.STATE_VERSION = 1

Engine.PET_COOLDOWN_SECONDS = 1800 -- 30 minutes
Engine.GAME_COOLDOWN_SECONDS = 3600 -- 1 hour
Engine.MAX_POOPS = 4
Engine.POOP_INTERVAL_HOURS = 11
Engine.SICK_NEGLECT_HOURS = 15     -- ~2.25 days from full stats
Engine.DEATH_NEGLECT_HOURS = 90    -- ~5.38 days from full stats
Engine.MAX_REWARDED_GAMES_PER_DAY = 5
Engine.MAX_EXTRA_MILESTONES_PER_DAY = 3
Engine.MAX_MEMORIAL_ENTRIES = 30

Engine.SPECIES_ORDER = { "dog", "cat", "chicken", "frog", "axolotl", "squirrel" }

local VALID_SPECIES = {
    dog = true,
    cat = true,
    chicken = true,
    frog = true,
    axolotl = true,
    squirrel = true,
}

Engine.FOOD_ORDER = { "apple", "onigiri", "burger", "ramen", "icecream", "cake", "tea", "golden_candy" }

Engine.FOODS = {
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

local function clamp(val, min_val, max_val)
    if val < min_val then
        return min_val
    elseif val > max_val then
        return max_val
    end
    return val
end

local function sanitizeName(name)
    if type(name) ~= "string" then
        return "Mochi"
    end
    local trimmed = name:gsub("^%s+", ""):gsub("%s+$", "")
    if trimmed == "" then
        return "Mochi"
    end
    if #trimmed > 24 then
        trimmed = trimmed:sub(1, 24)
    end
    return trimmed
end

local function createFreshPet(now)
    now = now or os.time()
    return {
        name = "",
        stage = "egg",
        species = nil,
        alive = true,
        born_at = now,
        hatched_at = nil,
        died_at = nil,
        last_update_at = now,
        hunger = 85,
        hygiene = 90,
        happiness = 85,
        poops = 0,
        poop_accum_hours = 0,
        neglect_hours = 0,
        is_sick = false,
        ever_sick = false,
        last_pet_at = 0,
        last_cups_at = 0,
        last_rps_at = 0,
        games_played_date = "",
        games_rewarded_today = 0,
        reading_minutes_with_pet = 0,
        care_score_sum = 0,
        care_score_count = 0,
    }
end

function Engine.newDefaultState(now)
    now = now or os.time()
    return {
        version = Engine.STATE_VERSION,
        settings = {
            daily_goal_minutes = 30,
            language = "es",
            animations_enabled = true,
            color_mode = "auto",
        },
        pet = createFreshPet(now),
        inventory = {
            apple = 2,
            onigiri = 1,
            burger = 0,
            ramen = 0,
            icecream = 0,
            cake = 0,
            tea = 0,
            golden_candy = 0,
        },
        reading = {
            goal_claimed_date = "",
            last_goal_date = "",
            streak_days = 0,
            lost_streak_days = 0,
            extra_claimed_date = "",
            extra_milestones_claimed = 0,
            last_credited_date = "",
            last_credited_minutes = 0,
            fallback_date = "",
            fallback_seconds = 0,
        },
        memorial = {},
    }
end

function Engine.normalizeState(raw, now)
    now = now or os.time()
    if type(raw) ~= "table" then
        function Engine.isDeviceColorSupported()
    local ok_dev, dev = pcall(require, "device")
    if ok_dev and dev and dev.screen then
        if type(dev.screen.isColorEnabled) == "function" then
            local ok_en, val = pcall(dev.screen.isColorEnabled)
            if ok_en and val ~= nil then
                return val == true
            end
        end
        if type(dev.screen.isColorScreen) == "function" then
            local ok_cs, val = pcall(dev.screen.isColorScreen)
            if ok_cs and val ~= nil then
                return val == true
            end
        end
    end
    return false
end

function Engine.isColorMode(state)
    local mode = state and state.settings and state.settings.color_mode or "auto"
    if mode == "color" then
        return true
    elseif mode == "bw" then
        return false
    end
    return Engine.isDeviceColorSupported()
end

function Engine.getSpriteDir(plugin_dir, state)
    local base = plugin_dir or ""
    if Engine.isColorMode(state) then
        return base .. "assets/sprites_color/"
    end
    return base .. "assets/sprites/"
end

return Engine.newDefaultState(now)
    end
    local defaults = Engine.newDefaultState(now)

    raw.version = Engine.STATE_VERSION

    if type(raw.settings) ~= "table" then
        raw.settings = defaults.settings
    else
        local goal = tonumber(raw.settings.daily_goal_minutes) or 30
        raw.settings.daily_goal_minutes = clamp(math.floor(goal), 5, 240)
        local lang = raw.settings.language
        if lang ~= "es" and lang ~= "en" and lang ~= "fr" and lang ~= "auto" then
            raw.settings.language = "es"
        end
        local cmode = raw.settings.color_mode
        if cmode ~= "auto" and cmode ~= "color" and cmode ~= "bw" then
            raw.settings.color_mode = "auto"
        end
        if raw.settings.animations_enabled == nil then
            raw.settings.animations_enabled = true
        else
            raw.settings.animations_enabled = (raw.settings.animations_enabled == true)
        end
    end

    if type(raw.pet) ~= "table" then
        raw.pet = defaults.pet
    else
        local p = raw.pet
        if p.stage ~= "egg" and p.stage ~= "baby" and p.stage ~= "young" and p.stage ~= "adult" then
            p.stage = "egg"
        end
        p.adult_form = nil
        if p.stage == "egg" then
            p.species = nil
            p.name = ""
        else
            p.name = sanitizeName(p.name)
            if not VALID_SPECIES[p.species] then
                p.species = Engine.rollRandomSpecies()
            end
        end
        if p.alive == nil then
            p.alive = true
        end
        p.born_at = tonumber(p.born_at) or now
        p.last_update_at = tonumber(p.last_update_at) or now
        p.hunger = clamp(tonumber(p.hunger) or 85, 0, 100)
        p.hygiene = clamp(tonumber(p.hygiene) or 90, 0, 100)
        p.happiness = clamp(tonumber(p.happiness) or 85, 0, 100)
        p.poops = clamp(math.floor(tonumber(p.poops) or 0), 0, Engine.MAX_POOPS)
        p.poop_accum_hours = math.max(0, tonumber(p.poop_accum_hours) or 0)
        p.neglect_hours = math.max(0, tonumber(p.neglect_hours) or 0)
        p.is_sick = p.is_sick == true
        p.ever_sick = p.ever_sick == true
        p.last_pet_at = tonumber(p.last_pet_at) or 0
        p.last_cups_at = tonumber(p.last_cups_at) or 0
        p.last_rps_at = tonumber(p.last_rps_at) or 0
        p.games_played_date = type(p.games_played_date) == "string" and p.games_played_date or ""
        p.games_rewarded_today = math.max(0, math.floor(tonumber(p.games_rewarded_today) or 0))
        p.reading_minutes_with_pet = math.max(0, math.floor(tonumber(p.reading_minutes_with_pet) or 0))
        p.care_score_sum = math.max(0, tonumber(p.care_score_sum) or 0)
        p.care_score_count = math.max(0, math.floor(tonumber(p.care_score_count) or 0))
    end

    if type(raw.inventory) ~= "table" then
        raw.inventory = defaults.inventory
    else
        for _, id in ipairs(Engine.FOOD_ORDER) do
            raw.inventory[id] = math.max(0, math.floor(tonumber(raw.inventory[id]) or 0))
        end
    end

    if type(raw.reading) ~= "table" then
        raw.reading = defaults.reading
    else
        local r = raw.reading
        r.goal_claimed_date = type(r.goal_claimed_date) == "string" and r.goal_claimed_date or ""
        r.last_goal_date = type(r.last_goal_date) == "string" and r.last_goal_date or ""
        r.streak_days = math.max(0, math.floor(tonumber(r.streak_days) or 0))
        r.lost_streak_days = math.max(0, math.floor(tonumber(r.lost_streak_days) or 0))
        r.extra_claimed_date = type(r.extra_claimed_date) == "string" and r.extra_claimed_date or ""
        r.extra_milestones_claimed = math.max(0, math.floor(tonumber(r.extra_milestones_claimed) or 0))
        r.last_credited_date = type(r.last_credited_date) == "string" and r.last_credited_date or ""
        r.last_credited_minutes = math.max(0, math.floor(tonumber(r.last_credited_minutes) or 0))
        r.fallback_date = type(r.fallback_date) == "string" and r.fallback_date or ""
        r.fallback_seconds = math.max(0, math.floor(tonumber(r.fallback_seconds) or 0))
    end

    if type(raw.memorial) ~= "table" then
        raw.memorial = {}
    end

    return raw
end

function Engine.getTotalFoodCount(state)
    local total = 0
    for _, id in ipairs(Engine.FOOD_ORDER) do
        total = total + (state.inventory[id] or 0)
    end
    return total
end

function Engine.getPetAgeDays(pet, now)
    now = now or os.time()
    local ref = pet.hatched_at or pet.born_at or now
    local end_ts = pet.alive and now or (pet.died_at or now)
    if end_ts < ref then
        return 0
    end
    return math.floor((end_ts - ref) / 86400)
end

local function recordCareSample(pet)
    local avg = (pet.hunger + pet.hygiene + pet.happiness) / 3
    pet.care_score_sum = (pet.care_score_sum or 0) + avg
    pet.care_score_count = (pet.care_score_count or 0) + 1
end

local function recoverNeglectFromCare(pet)
    if pet.hunger >= 60 and pet.hygiene >= 60 and pet.happiness >= 60 then
        pet.neglect_hours = 0
        pet.is_sick = false
    elseif pet.hunger >= 30 and pet.hygiene >= 30 and pet.happiness >= 30 then
        pet.neglect_hours = math.max(0, (pet.neglect_hours or 0) - 16)
        pet.is_sick = pet.neglect_hours >= Engine.SICK_NEGLECT_HOURS
    end
end

function Engine.archivePetToMemorial(state, now)
    local pet = state.pet
    if not pet or pet.stage == "egg" then
        return
    end
    local entry = {
        name = pet.name,
        stage = pet.stage,
        species = pet.species,
        age_days = Engine.getPetAgeDays(pet, now),
        reading_minutes = pet.reading_minutes_with_pet or 0,
        born_at = pet.hatched_at or pet.born_at or now,
        died_at = pet.died_at or now,
    }
    table.insert(state.memorial, 1, entry)
    while #state.memorial > Engine.MAX_MEMORIAL_ENTRIES do
        table.remove(state.memorial)
    end
end

local rng_seeded = false

function Engine.ensureRngSeeded()
    if rng_seeded then
        return
    end
    rng_seeded = true
    local ptr = tonumber(tostring({}):match("0x(%x+)"), 16) or 0
    local seed = os.time() + math.floor((os.clock() or 0) * 1000000) + (ptr % 1000000)
    math.randomseed(seed)
    math.random()
    math.random()
    math.random()
end

function Engine.rollRandomSpecies()
    Engine.ensureRngSeeded()
    function Engine.isDeviceColorSupported()
    local ok_dev, dev = pcall(require, "device")
    if ok_dev and dev and dev.screen then
        if type(dev.screen.isColorEnabled) == "function" then
            local ok_en, val = pcall(dev.screen.isColorEnabled)
            if ok_en and val ~= nil then
                return val == true
            end
        end
        if type(dev.screen.isColorScreen) == "function" then
            local ok_cs, val = pcall(dev.screen.isColorScreen)
            if ok_cs and val ~= nil then
                return val == true
            end
        end
    end
    return false
end

function Engine.isColorMode(state)
    local mode = state and state.settings and state.settings.color_mode or "auto"
    if mode == "color" then
        return true
    elseif mode == "bw" then
        return false
    end
    return Engine.isDeviceColorSupported()
end

function Engine.getSpriteDir(plugin_dir, state)
    local base = plugin_dir or ""
    if Engine.isColorMode(state) then
        return base .. "assets/sprites_color/"
    end
    return base .. "assets/sprites/"
end

return Engine.SPECIES_ORDER[math.random(1, #Engine.SPECIES_ORDER)]
end

function Engine.tick(state, now)
    now = now or os.time()
    local pet = state.pet
    local events = {
        died = false,
        evolved_to = nil,
    }

    if not pet.alive then
        pet.last_update_at = now
        return events
    end

    if now <= (pet.last_update_at or now) then
        pet.last_update_at = now
        return events
    end

    if pet.stage == "egg" then
        pet.last_update_at = now
        return events
    end

    local remaining_hours = (now - pet.last_update_at) / 3600
    -- Cap extreme clock jumps (> 90 days) to avoid pathological loop iterations while still resolving death cleanly.
    if remaining_hours > 2160 then
        remaining_hours = 2160
    end

    local sim_ts = pet.last_update_at
    while remaining_hours > 0 do
        local dt = math.min(1.0, remaining_hours)
        remaining_hours = remaining_hours - dt
        sim_ts = sim_ts + dt * 3600

        -- Hunger decays 100 -> 0 in 40h (2.5/h)
        pet.hunger = clamp(pet.hunger - 2.5 * dt, 0, 100)

        -- Hygiene decays 2.0/h + 0.5/h per poop on floor
        local poop_penalty = (pet.poops or 0) * 0.5
        pet.hygiene = clamp(pet.hygiene - (2.0 + poop_penalty) * dt, 0, 100)

        -- Happiness decays 2.0/h + penalties if hungry or dirty
        local mood_penalty = ((pet.hunger < 20) and 0.5 or 0) + ((pet.hygiene < 20) and 0.5 or 0)
        pet.happiness = clamp(pet.happiness - (2.0 + mood_penalty) * dt, 0, 100)

        -- Spawn poops up to MAX_POOPS
        if pet.poops < Engine.MAX_POOPS then
            pet.poop_accum_hours = pet.poop_accum_hours + dt
            while pet.poop_accum_hours >= Engine.POOP_INTERVAL_HOURS and pet.poops < Engine.MAX_POOPS do
                pet.poops = pet.poops + 1
                pet.poop_accum_hours = pet.poop_accum_hours - Engine.POOP_INTERVAL_HOURS
            end
        else
            pet.poop_accum_hours = 0
        end

        -- Neglect accumulation / recovery
        if pet.hunger <= 0 or (pet.hygiene <= 0 and pet.happiness <= 0) then
            pet.neglect_hours = pet.neglect_hours + 1.0 * dt
        elseif pet.hygiene <= 0 or pet.happiness <= 0 then
            pet.neglect_hours = pet.neglect_hours + 0.4 * dt
        elseif pet.hunger >= 40 and pet.hygiene >= 40 and pet.happiness >= 40 then
            pet.neglect_hours = math.max(0, pet.neglect_hours - 1.5 * dt)
        end

        -- Sickness threshold (~2-3 days without care)
        if pet.neglect_hours >= Engine.SICK_NEGLECT_HOURS then
            pet.is_sick = true
            pet.ever_sick = true
        else
            pet.is_sick = false
        end

        -- Strict death threshold (~5-6 days without care)
        if pet.neglect_hours >= Engine.DEATH_NEGLECT_HOURS then
            pet.alive = false
            pet.is_sick = false
            pet.died_at = math.floor(sim_ts)
            pet.last_update_at = now
            Engine.archivePetToMemorial(state, now)
            events.died = true
            return events
        end
    end

    pet.last_update_at = now

    -- Evolution checks (only while healthy)
    if not pet.is_sick then
        local age_days = (now - (pet.hatched_at or pet.born_at)) / 86400
        if pet.stage == "baby" then
            if (age_days >= 2 and pet.reading_minutes_with_pet >= 30) or age_days >= 4 then
                pet.stage = "young"
                events.evolved_to = "young"
            end
        elseif pet.stage == "young" then
            if (age_days >= 7 and pet.reading_minutes_with_pet >= 180) or age_days >= 10 then
                pet.stage = "adult"
                events.evolved_to = "adult"
            end
        end
    end

    return events
end

function Engine.hatchEgg(state, name, now)
    now = now or os.time()
    local pet = state.pet
    if pet.stage ~= "egg" then
        return { ok = false, reason = "not_egg" }
    end
    pet.name = sanitizeName(name or pet.name)
    pet.stage = "baby"
    pet.species = Engine.rollRandomSpecies()
    pet.alive = true
    pet.hatched_at = now
    pet.last_update_at = now
    pet.hunger = 85
    pet.hygiene = 90
    pet.happiness = 85
    pet.poops = 0
    pet.poop_accum_hours = 0
    pet.neglect_hours = 0
    pet.is_sick = false
    pet.ever_sick = false
    recordCareSample(pet)
    return { ok = true, name = pet.name, species = pet.species }
end

function Engine.renamePet(state, name)
    state.pet.name = sanitizeName(name)
    return state.pet.name
end

function Engine.feed(state, food_id, now, today_date, yesterday_date)
    now = now or os.time()
    local events = Engine.tick(state, now)
    local pet = state.pet
    if not pet.alive or pet.stage == "egg" then
        return { ok = false, reason = "unavailable", events = events }
    end
    local food = Engine.FOODS[food_id]
    if not food then
        return { ok = false, reason = "invalid_food", events = events }
    end
    local qty = state.inventory[food_id] or 0
    if qty <= 0 then
        return { ok = false, reason = "empty", events = events }
    end

    if food.restores_streak then
        local r = state.reading or {}
        state.reading = r
        today_date = today_date or os.date("%Y-%m-%d", now)
        yesterday_date = yesterday_date or os.date("%Y-%m-%d", now - 86400)

        local restored = false
        if (r.lost_streak_days or 0) > 0 then
            local claimed_today = (r.goal_claimed_date == today_date)
            r.streak_days = r.lost_streak_days + (claimed_today and 1 or 0)
            r.lost_streak_days = 0
            r.last_goal_date = claimed_today and today_date or yesterday_date
            restored = true
        elseif r.last_goal_date ~= "" and r.last_goal_date ~= today_date and r.last_goal_date ~= yesterday_date and (r.streak_days or 0) > 0 then
            r.last_goal_date = yesterday_date
            restored = true
        end

        if not restored then
            return { ok = false, reason = "no_lost_streak", events = events }
        end

        state.inventory[food_id] = qty - 1
        return {
            ok = true,
            food = food,
            streak_restored = r.streak_days,
            events = events,
        }
    end

    state.inventory[food_id] = qty - 1
    pet.hunger = clamp(pet.hunger + food.hunger, 0, 100)
    pet.happiness = clamp(pet.happiness + food.happiness, 0, 100)
    if food.hygiene and food.hygiene ~= 0 then
        pet.hygiene = clamp(pet.hygiene + food.hygiene, 0, 100)
    end
    pet.poop_accum_hours = pet.poop_accum_hours + 2.5
    recoverNeglectFromCare(pet)
    recordCareSample(pet)

    return {
        ok = true,
        food = food,
        events = events,
    }
end

function Engine.clean(state, now)
    now = now or os.time()
    local events = Engine.tick(state, now)
    local pet = state.pet
    if not pet.alive or pet.stage == "egg" then
        return { ok = false, reason = "unavailable", events = events }
    end
    if pet.poops == 0 and pet.hygiene >= 98 then
        return { ok = false, reason = "already_clean", events = events }
    end

    local before = pet.hygiene
    local gain = 45 + (pet.poops * 10)
    pet.hygiene = clamp(pet.hygiene + gain, 0, 100)
    pet.poops = 0
    pet.poop_accum_hours = 0
    recoverNeglectFromCare(pet)
    recordCareSample(pet)

    return {
        ok = true,
        hygiene_gain = math.floor(pet.hygiene - before + 0.5),
        events = events,
    }
end

function Engine.pet(state, now)
    now = now or os.time()
    local events = Engine.tick(state, now)
    local pet = state.pet
    if not pet.alive or pet.stage == "egg" then
        return { ok = false, reason = "unavailable", events = events }
    end

    local elapsed = now - (pet.last_pet_at or 0)
    if elapsed < Engine.PET_COOLDOWN_SECONDS then
        local remaining_min = math.max(1, math.ceil((Engine.PET_COOLDOWN_SECONDS - elapsed) / 60))
        return {
            ok = false,
            reason = "cooldown",
            remaining_min = remaining_min,
            events = events,
        }
    end

    local before = pet.happiness
    pet.last_pet_at = now
    pet.happiness = clamp(pet.happiness + 12, 0, 100)
    recoverNeglectFromCare(pet)
    recordCareSample(pet)

    return {
        ok = true,
        happiness_gain = math.floor(pet.happiness - before + 0.5),
        events = events,
    }
end

local function calcCooldownMinutes(last_ts, cooldown_seconds, now)
    now = now or os.time()
    last_ts = tonumber(last_ts) or 0
    if last_ts <= 0 then
        return 0
    end
    local elapsed = now - last_ts
    if elapsed < 0 or elapsed >= cooldown_seconds then
        return 0
    end
    return math.max(1, math.ceil((cooldown_seconds - elapsed) / 60))
end

function Engine.getPetCooldownMinutes(state, now)
    local pet = state and state.pet
    if not pet or not pet.alive or pet.stage == "egg" then
        return 0
    end
    return calcCooldownMinutes(pet.last_pet_at, Engine.PET_COOLDOWN_SECONDS, now)
end

function Engine.getGameCooldownMinutes(state, game_id, now)
    local pet = state and state.pet
    if not pet or not pet.alive or pet.stage == "egg" then
        return 0
    end
    local last_ts = (game_id == "rps") and pet.last_rps_at or pet.last_cups_at
    return calcCooldownMinutes(last_ts, Engine.GAME_COOLDOWN_SECONDS, now)
end

function Engine.applyMinigameResult(state, won, today_date, now, game_id)
    now = now or os.time()
    local events = Engine.tick(state, now)
    local pet = state.pet
    if not pet.alive or pet.stage == "egg" then
        return { ok = false, reason = "unavailable", events = events }
    end

    if game_id == "cups" then
        pet.last_cups_at = now
    elseif game_id == "rps" then
        pet.last_rps_at = now
    end

    if pet.games_played_date ~= today_date then
        pet.games_played_date = today_date
        pet.games_rewarded_today = 0
    end

    if pet.games_rewarded_today >= Engine.MAX_REWARDED_GAMES_PER_DAY then
        return {
            ok = true,
            won = won,
            rewarded = false,
            happiness_gain = 0,
            events = events,
        }
    end

    pet.games_rewarded_today = pet.games_rewarded_today + 1
    local gain = won and 22 or 10
    local before = pet.happiness
    pet.happiness = clamp(pet.happiness + gain, 0, 100)
    pet.hunger = clamp(pet.hunger - 5, 0, 100)
    recoverNeglectFromCare(pet)
    recordCareSample(pet)

    return {
        ok = true,
        won = won,
        rewarded = true,
        happiness_gain = math.floor(pet.happiness - before + 0.5),
        events = events,
    }
end

function Engine.startNewEgg(state, now, archive_current)
    now = now or os.time()
    if archive_current and state.pet and state.pet.alive and state.pet.stage ~= "egg" then
        state.pet.died_at = now
        Engine.archivePetToMemorial(state, now)
    end
    state.pet = createFreshPet(now)
    local total = Engine.getTotalFoodCount(state)
    if total < 2 then
        state.inventory.apple = (state.inventory.apple or 0) + (2 - total)
    end
    return state.pet
end

function Engine.rollRandomFood()
    Engine.ensureRngSeeded()
    local total_weight = 0
    for _, id in ipairs(Engine.FOOD_ORDER) do
        total_weight = total_weight + Engine.FOODS[id].weight
    end
    local r = math.random(1, total_weight)
    local acc = 0
    for _, id in ipairs(Engine.FOOD_ORDER) do
        acc = acc + Engine.FOODS[id].weight
        if r <= acc then
            return id
        end
    end
    return "apple"
end

function Engine.syncReadingAndGrantRewards(state, today_seconds, today_date, yesterday_date, now)
    Engine.ensureRngSeeded()
    now = now or os.time()
    local today_minutes = math.floor(math.max(0, today_seconds or 0) / 60)
    local goal = state.settings.daily_goal_minutes or 30
    local reading = state.reading
    local pet = state.pet

    -- Credit incremental reading time toward pet evolution & memorial stats
    if reading.last_credited_date ~= today_date then
        reading.last_credited_date = today_date
        reading.last_credited_minutes = 0
    end
    if today_minutes > reading.last_credited_minutes then
        local delta = today_minutes - reading.last_credited_minutes
        reading.last_credited_minutes = today_minutes
        if pet.alive and pet.stage ~= "egg" then
            pet.reading_minutes_with_pet = (pet.reading_minutes_with_pet or 0) + delta
        end
    end

    local result = {
        today_minutes = today_minutes,
        goal_minutes = goal,
        goal_completed = (reading.goal_claimed_date == today_date),
        goal_just_completed = false,
        foods_granted = {},
        streak_days = reading.streak_days or 0,
        streak_bonus_food = nil,
        extra_foods = {},
        changed = false,
    }

    -- Daily reading goal reward: random 1-3 foods + 3-day streak special bonus
    if today_minutes >= goal and reading.goal_claimed_date ~= today_date then
        if reading.last_goal_date == yesterday_date then
            reading.streak_days = (reading.streak_days or 0) + 1
            reading.lost_streak_days = 0
        else
            if (reading.streak_days or 0) > 0 and reading.last_goal_date ~= "" and reading.last_goal_date ~= today_date then
                reading.lost_streak_days = reading.streak_days
            end
            reading.streak_days = 1
        end
        reading.goal_claimed_date = today_date
        reading.last_goal_date = today_date

        local count = math.random(1, 3)
        for _ = 1, count do
            local fid = Engine.rollRandomFood()
            state.inventory[fid] = (state.inventory[fid] or 0) + 1
            table.insert(result.foods_granted, fid)
        end

        if reading.streak_days % 3 == 0 then
            local streak_pool = { "tea", "cake", "icecream", "golden_candy" }
            local bonus_id = streak_pool[math.random(1, #streak_pool)]
            state.inventory[bonus_id] = (state.inventory[bonus_id] or 0) + 1
            result.streak_bonus_food = bonus_id
        end

        result.goal_completed = true
        result.goal_just_completed = true
        result.streak_days = reading.streak_days
        result.changed = true
    end

    -- Extra reading milestones beyond daily goal (up to 3/day)
    if reading.extra_claimed_date ~= today_date then
        reading.extra_claimed_date = today_date
        reading.extra_milestones_claimed = 0
    end
    if reading.goal_claimed_date == today_date and goal > 0 then
        local extra_earned = math.min(
            Engine.MAX_EXTRA_MILESTONES_PER_DAY,
            math.max(0, math.floor(today_minutes / goal) - 1)
        )
        while reading.extra_milestones_claimed < extra_earned do
            reading.extra_milestones_claimed = reading.extra_milestones_claimed + 1
            local fid = Engine.rollRandomFood()
            state.inventory[fid] = (state.inventory[fid] or 0) + 1
            table.insert(result.extra_foods, fid)
            result.changed = true
        end
    end

    return result
end

function Engine.getSpeciesLabelKey(species)
    if VALID_SPECIES[species] then
        return "species_" .. species
    end
    return "species_cat"
end

function Engine.getStageLabelKey(pet)
    if not pet.alive then
        return "stage_dead"
    end
    if pet.stage == "egg" then
        return "stage_egg"
    elseif pet.stage == "baby" then
        return "stage_baby"
    elseif pet.stage == "young" then
        return "stage_young"
    elseif pet.stage == "adult" then
        return "stage_adult"
    end
    return "stage_egg"
end

local VALID_FRAMES = {
    happy = true,
    happy_blink = true,
    happy_talk = true,
    sad = true,
    sad_blink = true,
    eat = true,
    eat2 = true,
}

function Engine.getBaseMood(pet)
    if pet.is_sick or pet.hunger < 25 or pet.hygiene < 25 or pet.happiness < 25 then
        return "sad"
    end
    return "happy"
end

function Engine.getSpriteName(pet, frame_override)
    if not pet.alive then
        return "dead.png"
    end
    if pet.stage == "egg" then
        if frame_override == "egg_wiggle" then
            return "egg_wiggle.png"
        end
        return "egg.png"
    end
    local frame = VALID_FRAMES[frame_override] and frame_override or Engine.getBaseMood(pet)
    local species = VALID_SPECIES[pet.species] and pet.species or "cat"
    local stage = (pet.stage == "baby" or pet.stage == "young" or pet.stage == "adult") and pet.stage or "baby"
    return string.format("%s_%s_%s.png", species, stage, frame)
end

function Engine.getStatusBadge(pet)
    if not pet.alive or pet.stage == "egg" then
        return nil
    end
    if pet.is_sick then
        return "badge_sick.png"
    elseif pet.hunger < 25 then
        return "badge_hungry.png"
    elseif pet.happiness >= 85 and pet.hunger >= 75 and pet.hygiene >= 75 then
        return "badge_sparkle.png"
    end
    return nil
end

function Engine.isDeviceColorSupported()
    local ok_dev, dev = pcall(require, "device")
    if ok_dev and dev and dev.screen then
        if type(dev.screen.isColorEnabled) == "function" then
            local ok_en, val = pcall(dev.screen.isColorEnabled)
            if ok_en and val ~= nil then
                return val == true
            end
        end
        if type(dev.screen.isColorScreen) == "function" then
            local ok_cs, val = pcall(dev.screen.isColorScreen)
            if ok_cs and val ~= nil then
                return val == true
            end
        end
    end
    return false
end

function Engine.isColorMode(state)
    local mode = state and state.settings and state.settings.color_mode or "auto"
    if mode == "color" then
        return true
    elseif mode == "bw" then
        return false
    end
    return Engine.isDeviceColorSupported()
end

function Engine.getSpriteDir(plugin_dir, state)
    local base = plugin_dir or ""
    if Engine.isColorMode(state) then
        return base .. "assets/sprites_color/"
    end
    return base .. "assets/sprites/"
end

return Engine
