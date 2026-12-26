local Engine = {}

local SCRIPT_DIR = (debug.getinfo(1, "S").source:match("^@(.*/)") or "")
local function loadCatalog()
    if package.loaded["kindlepet/catalog"] then
        return package.loaded["kindlepet/catalog"]
    end
    local ok, mod = pcall(require, "kindlepet/catalog")
    if ok and mod then
        return mod
    end
    mod = assert(dofile(SCRIPT_DIR .. "catalog.lua"))
    package.loaded["kindlepet/catalog"] = mod
    return mod
end

local Catalog = loadCatalog()

Engine.STATE_VERSION = Catalog.STATE_VERSION
Engine.PET_COOLDOWN_SECONDS = Catalog.PET_COOLDOWN_SECONDS
Engine.GAME_COOLDOWN_SECONDS = Catalog.GAME_COOLDOWN_SECONDS
Engine.RESET_COOLDOWN_SECONDS = Catalog.RESET_COOLDOWN_SECONDS
Engine.VACATION_DURATION_SECONDS = Catalog.VACATION_DURATION_SECONDS
Engine.MAX_POOPS = Catalog.MAX_POOPS
Engine.POOP_INTERVAL_HOURS = Catalog.POOP_INTERVAL_HOURS
Engine.SICK_NEGLECT_HOURS = Catalog.SICK_NEGLECT_HOURS
Engine.DEATH_NEGLECT_HOURS = Catalog.DEATH_NEGLECT_HOURS
Engine.MAX_REWARDED_GAMES_PER_DAY = Catalog.MAX_REWARDED_GAMES_PER_DAY
Engine.MAX_EXTRA_MILESTONES_PER_DAY = Catalog.MAX_EXTRA_MILESTONES_PER_DAY
Engine.EGG_HATCH_MINUTES = Catalog.EGG_HATCH_MINUTES
Engine.ADOPTION_TICKET_STREAK_DAYS = Catalog.ADOPTION_TICKET_STREAK_DAYS
Engine.ADOPTION_TICKET_CHANCE_PERCENT = Catalog.ADOPTION_TICKET_CHANCE_PERCENT
Engine.MIN_LIFESPAN_DAYS = Catalog.MIN_LIFESPAN_DAYS
Engine.MAX_LIFESPAN_DAYS = Catalog.MAX_LIFESPAN_DAYS
Engine.OLD_AGE_BONUS_FOOD_COUNT = Catalog.OLD_AGE_BONUS_FOOD_COUNT
Engine.MAX_MEMORIAL_ENTRIES = Catalog.MAX_MEMORIAL_ENTRIES
Engine.MAX_ACTIVITY_LOG_ENTRIES = Catalog.MAX_ACTIVITY_LOG_ENTRIES

Engine.SPECIES_ORDER = Catalog.SPECIES_ORDER
local VALID_SPECIES = Catalog.VALID_SPECIES
Engine.FOOD_ORDER = Catalog.FOOD_ORDER
Engine.FOODS = Catalog.FOODS
Engine.EVOLUTION_RULES = Catalog.EVOLUTION_RULES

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
        egg_reading_minutes = 0,
        vacation_until = 0,
        vacation_paused_seconds = 0,
        max_lifespan_days = nil,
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
            extra_goal_date = "",
            extra_goal_minutes = 0,
            extra_goal_claimed_date = "",
            last_credited_date = "",
            last_credited_minutes = 0,
            fallback_date = "",
            fallback_seconds = 0,
        },
        last_reset_at = 0,
        adoption_tickets = 0,
        pending_ticket_popup = false,
        pending_farewell = nil,
        activity_log = {},
        memorial = {},
    }
end

function Engine.normalizeState(raw, now)
    now = now or os.time()
    if type(raw) ~= "table" then
        return Engine.newDefaultState(now)
    end
    local defaults = Engine.newDefaultState(now)

    raw.version = Engine.STATE_VERSION
    raw.last_reset_at = math.max(0, tonumber(raw.last_reset_at) or 0)
    raw.adoption_tickets = math.max(0, math.floor(tonumber(raw.adoption_tickets) or 0))
    raw.pending_ticket_popup = (raw.pending_ticket_popup == true)
    if type(raw.pending_farewell) ~= "table" then
        raw.pending_farewell = nil
    end

    if type(raw.settings) ~= "table" then
        raw.settings = defaults.settings
    else
        local goal = tonumber(raw.settings.daily_goal_minutes) or 30
        raw.settings.daily_goal_minutes = clamp(math.floor(goal), 5, 240)
        local lang = raw.settings.language
        if lang ~= "es" and lang ~= "en" and lang ~= "fr" and lang ~= "it" and lang ~= "pt" and lang ~= "auto" then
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
        p.egg_reading_minutes = math.max(0, math.floor(tonumber(p.egg_reading_minutes) or 0))
        p.vacation_until = math.max(0, math.floor(tonumber(p.vacation_until) or 0))
        p.vacation_paused_seconds = math.max(0, tonumber(p.vacation_paused_seconds) or 0)
        local max_life = tonumber(p.max_lifespan_days)
        if p.stage ~= "egg" and p.alive then
            if not max_life or max_life < Catalog.MIN_LIFESPAN_DAYS or max_life > Catalog.MAX_LIFESPAN_DAYS then
                Engine.ensureRngSeeded()
                p.max_lifespan_days = math.random(Catalog.MIN_LIFESPAN_DAYS, Catalog.MAX_LIFESPAN_DAYS)
            else
                p.max_lifespan_days = math.floor(max_life)
            end
        else
            p.max_lifespan_days = nil
        end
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
        r.extra_goal_date = type(r.extra_goal_date) == "string" and r.extra_goal_date or ""
        local eg_min = tonumber(r.extra_goal_minutes) or 0
        if eg_min ~= 15 and eg_min ~= 20 and eg_min ~= 25 then
            eg_min = 0
        end
        r.extra_goal_minutes = eg_min
        r.extra_goal_claimed_date = type(r.extra_goal_claimed_date) == "string" and r.extra_goal_claimed_date or ""
        r.last_credited_date = type(r.last_credited_date) == "string" and r.last_credited_date or ""
        r.last_credited_minutes = math.max(0, math.floor(tonumber(r.last_credited_minutes) or 0))
        r.fallback_date = type(r.fallback_date) == "string" and r.fallback_date or ""
        r.fallback_seconds = math.max(0, math.floor(tonumber(r.fallback_seconds) or 0))
    end

    if type(raw.memorial) ~= "table" then
        raw.memorial = {}
    end

    if type(raw.activity_log) ~= "table" then
        raw.activity_log = {}
    else
        while #raw.activity_log > Engine.MAX_ACTIVITY_LOG_ENTRIES do
            table.remove(raw.activity_log)
        end
    end

    return raw
end

function Engine.addActivityLog(state, entry)
    if not state or type(entry) ~= "table" then
        return
    end
    if type(state.activity_log) ~= "table" then
        state.activity_log = {}
    end
    table.insert(state.activity_log, 1, entry)
    while #state.activity_log > Engine.MAX_ACTIVITY_LOG_ENTRIES do
        table.remove(state.activity_log)
    end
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
    local paused = math.max(0, tonumber(pet.vacation_paused_seconds) or 0)
    if end_ts < ref then
        return 0
    end
    return math.floor(math.max(0, end_ts - ref - paused) / 86400)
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

function Engine.archivePetToMemorial(state, now, reason, extra)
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
        death_reason = reason or "unknown",
        perfect_care = (extra and extra.perfect_care == true) or false,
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

    local vac_until = tonumber(pet.vacation_until) or 0
    if vac_until > 0 then
        if now <= vac_until then
            local paused_dt = math.max(0, now - (pet.last_update_at or now))
            pet.vacation_paused_seconds = (pet.vacation_paused_seconds or 0) + paused_dt
            pet.last_update_at = now
            return events
        end
        pet.vacation_until = 0
        if (pet.last_update_at or now) < vac_until then
            pet.vacation_paused_seconds = (pet.vacation_paused_seconds or 0) + (vac_until - pet.last_update_at)
            pet.last_update_at = vac_until
        end
        if now <= pet.last_update_at then
            pet.last_update_at = now
            return events
        end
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
            Engine.archivePetToMemorial(state, now, "neglect")
            events.died = true
            return events
        end
    end

    pet.last_update_at = now

    -- Natural lifespan check (random 21-24 active days, paused during Vacation Mode)
    local ref = pet.hatched_at or pet.born_at or now
    local paused = math.max(0, tonumber(pet.vacation_paused_seconds) or 0)
    local active_age_days = math.max(0, (now - ref - paused) / 86400)
    local max_life = tonumber(pet.max_lifespan_days)
    if not max_life or max_life < Catalog.MIN_LIFESPAN_DAYS or max_life > Catalog.MAX_LIFESPAN_DAYS then
        Engine.ensureRngSeeded()
        max_life = math.random(Catalog.MIN_LIFESPAN_DAYS, Catalog.MAX_LIFESPAN_DAYS)
        pet.max_lifespan_days = max_life
    end
    if active_age_days >= max_life then
        Engine.ensureRngSeeded()
        pet.alive = false
        pet.is_sick = false
        pet.died_at = now
        local perfect_care = (pet.ever_sick ~= true)
        local bonus_foods = {}
        local pool = Catalog.STREAK_BONUS_POOL
        for _ = 1, Catalog.OLD_AGE_BONUS_FOOD_COUNT do
            local fid = pool[math.random(1, #pool)]
            state.inventory[fid] = (state.inventory[fid] or 0) + 1
            table.insert(bonus_foods, fid)
        end
        if perfect_care then
            state.adoption_tickets = (state.adoption_tickets or 0) + 1
        end
        local age_days_int = math.floor(active_age_days)
        Engine.archivePetToMemorial(state, now, "old_age", { perfect_care = perfect_care })
        Engine.addActivityLog(state, {
            ts = now,
            kind = "old_age",
            pet_name = pet.name,
            species = pet.species,
            stage = pet.stage,
            age_days = age_days_int,
            perfect_care = perfect_care,
        })
        state.pending_farewell = {
            name = pet.name,
            species = pet.species,
            stage = pet.stage,
            age_days = age_days_int,
            reading_minutes = math.floor(pet.reading_minutes_with_pet or 0),
            perfect_care = perfect_care,
            bonus_foods = bonus_foods,
            ticket_granted = perfect_care,
        }
        events.died = true
        events.died_of_old_age = true
        return events
    end

    -- Evolution checks (only while healthy)
    if not pet.is_sick then
        local rule = Catalog.EVOLUTION_RULES[pet.stage]
        if rule then
            if (active_age_days >= rule.min_days and pet.reading_minutes_with_pet >= rule.min_minutes)
                or active_age_days >= rule.fallback_days
            then
                pet.stage = rule.next_stage
                events.evolved_to = rule.next_stage
                Engine.addActivityLog(state, {
                    ts = now,
                    kind = "evolve",
                    pet_name = pet.name,
                    species = pet.species,
                    stage = rule.next_stage,
                })
            end
        end
    end

    return events
end

function Engine.isEggReadyToHatch(pet)
    return pet ~= nil
        and pet.alive == true
        and pet.stage == "egg"
        and (pet.egg_reading_minutes or 0) >= Engine.EGG_HATCH_MINUTES
end

function Engine.hatchEgg(state, name, now, chosen_species, chosen_goal_minutes)
    Engine.ensureRngSeeded()
    now = now or os.time()
    local pet = state.pet
    if pet.stage ~= "egg" then
        return { ok = false, reason = "not_egg" }
    end
    if not Engine.isEggReadyToHatch(pet) then
        return { ok = false, reason = "not_ready" }
    end
    if chosen_goal_minutes ~= nil then
        state.settings.daily_goal_minutes = clamp(math.floor(tonumber(chosen_goal_minutes) or 30), 5, 240)
    end
    local species = nil
    local used_ticket = false
    if chosen_species and VALID_SPECIES[chosen_species] and (state.adoption_tickets or 0) >= 1 then
        state.adoption_tickets = state.adoption_tickets - 1
        species = chosen_species
        used_ticket = true
    else
        species = Engine.rollRandomSpecies()
    end
    pet.name = sanitizeName(name or pet.name)
    pet.stage = "baby"
    pet.species = species
    pet.alive = true
    pet.hatched_at = now
    pet.last_update_at = now
    pet.vacation_until = 0
    pet.vacation_paused_seconds = 0
    pet.max_lifespan_days = math.random(Catalog.MIN_LIFESPAN_DAYS, Catalog.MAX_LIFESPAN_DAYS)
    pet.hunger = 85
    pet.hygiene = 90
    pet.happiness = 85
    pet.poops = 0
    pet.poop_accum_hours = 0
    pet.neglect_hours = 0
    pet.is_sick = false
    pet.ever_sick = false
    recordCareSample(pet)
    Engine.addActivityLog(state, {
        ts = now,
        kind = "hatch",
        pet_name = pet.name,
        species = pet.species,
        used_ticket = used_ticket,
    })
    return { ok = true, name = pet.name, species = pet.species, used_ticket = used_ticket }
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
        Engine.addActivityLog(state, {
            ts = now,
            kind = "streak_restore",
            pet_name = pet.name,
            food_id = food_id,
            streak = r.streak_days,
        })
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
    Engine.addActivityLog(state, {
        ts = now,
        kind = "feed",
        pet_name = pet.name,
        food_id = food_id,
        hunger = food.hunger,
        happiness = food.happiness,
        hygiene = food.hygiene or 0,
    })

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

    local hygiene_gain = math.floor(pet.hygiene - before + 0.5)
    Engine.addActivityLog(state, {
        ts = now,
        kind = "clean",
        pet_name = pet.name,
        hygiene = hygiene_gain,
    })

    return {
        ok = true,
        hygiene_gain = hygiene_gain,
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

    local happiness_gain = math.floor(pet.happiness - before + 0.5)
    Engine.addActivityLog(state, {
        ts = now,
        kind = "pet",
        pet_name = pet.name,
        happiness = happiness_gain,
    })

    return {
        ok = true,
        happiness_gain = happiness_gain,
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
        Engine.addActivityLog(state, {
            ts = now,
            kind = "game",
            pet_name = pet.name,
            game_id = game_id or "cups",
            won = won == true,
            happiness = 0,
        })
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
    local happiness_gain = math.floor(pet.happiness - before + 0.5)
    Engine.addActivityLog(state, {
        ts = now,
        kind = "game",
        pet_name = pet.name,
        game_id = game_id or "cups",
        won = won == true,
        happiness = happiness_gain,
    })

    return {
        ok = true,
        won = won,
        rewarded = true,
        happiness_gain = happiness_gain,
        events = events,
    }
end

function Engine.getResetCooldownSeconds(state, now)
    now = now or os.time()
    if state and state.pet and not state.pet.alive then
        return 0
    end
    local last_reset = state and tonumber(state.last_reset_at) or 0
    if last_reset <= 0 then
        return 0
    end
    local elapsed = now - last_reset
    if elapsed < 0 or elapsed >= Engine.RESET_COOLDOWN_SECONDS then
        return 0
    end
    return math.max(1, math.ceil(Engine.RESET_COOLDOWN_SECONDS - elapsed))
end

function Engine.isOnVacation(pet, now)
    now = now or os.time()
    return pet ~= nil
        and pet.alive == true
        and pet.stage ~= "egg"
        and (tonumber(pet.vacation_until) or 0) > now
end

function Engine.getVacationRemainingSeconds(pet, now)
    now = now or os.time()
    if not Engine.isOnVacation(pet, now) then
        return 0
    end
    return math.max(1, math.ceil((tonumber(pet.vacation_until) or 0) - now))
end

function Engine.startVacation(state, now)
    now = now or os.time()
    local events = Engine.tick(state, now)
    local pet = state.pet
    if not pet or not pet.alive or pet.stage == "egg" then
        return { ok = false, reason = "unavailable", events = events }
    end
    pet.vacation_until = now + Engine.VACATION_DURATION_SECONDS
    pet.last_update_at = now
    Engine.addActivityLog(state, {
        ts = now,
        kind = "vacation_start",
        pet_name = pet.name,
    })
    return {
        ok = true,
        vacation_until = pet.vacation_until,
        events = events,
    }
end

function Engine.endVacation(state, now)
    now = now or os.time()
    local events = Engine.tick(state, now)
    local pet = state.pet
    if not pet or not pet.alive or pet.stage == "egg" then
        return { ok = false, reason = "unavailable", events = events }
    end
    pet.vacation_until = 0
    pet.last_update_at = now
    Engine.addActivityLog(state, {
        ts = now,
        kind = "vacation_end",
        pet_name = pet.name,
    })
    return {
        ok = true,
        events = events,
    }
end

function Engine.getEvolutionProgress(pet, now)
    now = now or os.time()
    if not pet or not pet.alive or pet.stage == "egg" then
        return nil
    end
    if pet.stage == "adult" then
        return {
            is_max = true,
            current_stage = "adult",
            age_days = Engine.getPetAgeDays(pet, now),
            reading_minutes = pet.reading_minutes_with_pet or 0,
        }
    end
    local rule = Catalog.EVOLUTION_RULES[pet.stage]
    if not rule then
        return nil
    end
    local ref = pet.hatched_at or pet.born_at or now
    local paused = math.max(0, tonumber(pet.vacation_paused_seconds) or 0)
    local exact_days = math.max(0, (now - ref - paused) / 86400)
    local read_min = pet.reading_minutes_with_pet or 0
    return {
        is_max = false,
        current_stage = pet.stage,
        next_stage = rule.next_stage,
        age_days = math.floor(exact_days),
        min_days = rule.min_days,
        fallback_days = rule.fallback_days,
        reading_minutes = read_min,
        min_minutes = rule.min_minutes,
        days_remaining = math.max(0, math.ceil(rule.min_days - exact_days)),
        minutes_remaining = math.max(0, rule.min_minutes - read_min),
        fallback_days_remaining = math.max(0, math.ceil(rule.fallback_days - exact_days)),
        blocked_by_sickness = (pet.is_sick == true),
    }
end

function Engine.startNewEgg(state, now, archive_current, is_manual_reset)
    now = now or os.time()
    local was_alive = state.pet and state.pet.alive
    if is_manual_reset and was_alive then
        state.last_reset_at = now
    end
    if archive_current and state.pet and state.pet.alive and state.pet.stage ~= "egg" then
        state.pet.died_at = now
        Engine.archivePetToMemorial(state, now, "reset")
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

    local was_egg_ready = Engine.isEggReadyToHatch(pet)
    local egg_progressed = false

    -- Credit incremental reading time toward egg incubation, pet evolution & memorial stats
    if reading.last_credited_date ~= today_date then
        reading.last_credited_date = today_date
        reading.last_credited_minutes = 0
    end
    if today_minutes > reading.last_credited_minutes then
        local delta = today_minutes - reading.last_credited_minutes
        reading.last_credited_minutes = today_minutes
        if pet.alive then
            if pet.stage == "egg" then
                pet.egg_reading_minutes = (pet.egg_reading_minutes or 0) + delta
                egg_progressed = true
            else
                pet.reading_minutes_with_pet = (pet.reading_minutes_with_pet or 0) + delta
            end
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
        adoption_ticket_granted = false,
        adoption_ticket_reason = nil,
        egg_just_ready = (not was_egg_ready) and Engine.isEggReadyToHatch(pet),
        changed = egg_progressed,
    }

    -- Daily reading goal reward: random 1-3 foods + 3-day streak special bonus + adoption ticket (7d streak or 2%)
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
            local streak_pool = Catalog.STREAK_BONUS_POOL
            local bonus_id = streak_pool[math.random(1, #streak_pool)]
            state.inventory[bonus_id] = (state.inventory[bonus_id] or 0) + 1
            result.streak_bonus_food = bonus_id
        end

        if reading.streak_days % Engine.ADOPTION_TICKET_STREAK_DAYS == 0 then
            state.adoption_tickets = (state.adoption_tickets or 0) + 1
            result.adoption_ticket_granted = true
            result.adoption_ticket_reason = "streak"
        elseif math.random(1, 100) <= Engine.ADOPTION_TICKET_CHANCE_PERCENT then
            state.adoption_tickets = (state.adoption_tickets or 0) + 1
            result.adoption_ticket_granted = true
            result.adoption_ticket_reason = "lucky"
        end

        result.goal_completed = true
        result.goal_just_completed = true
        result.streak_days = reading.streak_days
        result.changed = true
        Engine.addActivityLog(state, {
            ts = now,
            kind = "goal",
            foods_count = #result.foods_granted,
            streak = reading.streak_days,
        })
        if result.adoption_ticket_granted then
            state.pending_ticket_popup = true
            Engine.addActivityLog(state, {
                ts = now,
                kind = "ticket",
                streak = reading.streak_days,
                reason = result.adoption_ticket_reason,
            })
        end
    end

    -- Extra daily reading challenge (random 15 / 20 / 25 min after primary goal is completed)
    if reading.goal_claimed_date == today_date then
        if reading.extra_goal_date ~= today_date or (reading.extra_goal_minutes ~= 15 and reading.extra_goal_minutes ~= 20 and reading.extra_goal_minutes ~= 25) then
            local opts = Catalog.EXTRA_GOAL_OPTIONS
            reading.extra_goal_minutes = opts[math.random(1, #opts)]
            reading.extra_goal_date = today_date
            result.changed = true
        end
        local extra_progress = math.max(0, today_minutes - goal)
        result.extra_goal_minutes = reading.extra_goal_minutes
        result.extra_progress_minutes = extra_progress
        result.extra_goal_completed = (reading.extra_goal_claimed_date == today_date)
        result.extra_goal_just_completed = false

        if extra_progress >= reading.extra_goal_minutes and reading.extra_goal_claimed_date ~= today_date then
            reading.extra_goal_claimed_date = today_date
            local extra_count = math.random(1, 2)
            for _ = 1, extra_count do
                local fid = Engine.rollRandomFood()
                state.inventory[fid] = (state.inventory[fid] or 0) + 1
                table.insert(result.extra_foods, fid)
            end
            result.extra_goal_completed = true
            result.extra_goal_just_completed = true
            result.changed = true
            Engine.addActivityLog(state, {
                ts = now,
                kind = "extra_goal",
                foods_count = #result.extra_foods,
            })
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
