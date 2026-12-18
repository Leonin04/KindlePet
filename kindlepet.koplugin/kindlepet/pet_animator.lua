local ImageWidget = require("ui/widget/imagewidget")
local UIManager = require("ui/uimanager")

local Engine = require("kindlepet/engine")

local PetAnimator = {}
PetAnimator.__index = PetAnimator

local IDLE_SEQUENCES = {
    egg = {
        { "egg", 2.0 },
        { "egg_wiggle", 0.45 },
    },
    happy = {
        { "happy", 2.2 },
        { "happy_blink", 0.4 },
        { "happy", 1.8 },
        { "happy_talk", 0.65 },
    },
    sad = {
        { "sad", 2.4 },
        { "sad_blink", 0.5 },
    },
}

local ACTION_SEQUENCES = {
    eat = {
        { "eat2", 0.45 },
        { "eat", 0.45 },
        { "eat2", 0.5 },
        { "happy_talk", 0.55 },
    },
    joy = {
        { "happy_blink", 0.4 },
        { "happy_talk", 0.55 },
        { "happy_blink", 0.4 },
        { "happy_talk", 0.55 },
    },
}

function PetAnimator:new(screen)
    return setmetatable({
        screen = screen,
        paused = false,
        task = nil,
        index = 1,
        action_queue = nil,
    }, PetAnimator)
end

function PetAnimator:reset()
    self.index = 1
    self.action_queue = nil
end

function PetAnimator:stop()
    if self.task then
        UIManager:unschedule(self.task)
        self.task = nil
    end
end

function PetAnimator:pause()
    self.paused = true
    self:stop()
end

function PetAnimator:getIdleSequence()
    local screen = self.screen
    local pet = screen.state and screen.state.pet
    if not pet or not pet.alive then
        return nil
    end
    if pet.stage == "egg" then
        return IDLE_SEQUENCES.egg
    end
    return IDLE_SEQUENCES[Engine.getBaseMood(pet)]
end

function PetAnimator:swapFrame(frame_name)
    local screen = self.screen
    if not screen.is_open or self.paused or not screen.pet_sprite_holder or not screen.sprite_size then
        return
    end
    if screen.current_frame == frame_name then
        return
    end
    local sprite_file = Engine.getSpriteName(screen.state.pet, frame_name)
    if screen.pet_sprite_holder[1] then
        screen.pet_sprite_holder[1]:free()
    end
    screen.pet_sprite_holder[1] = ImageWidget:new{
        file = screen.sprite_dir .. sprite_file,
        width = screen.sprite_size,
        height = screen.sprite_size,
    }
    screen.current_frame = frame_name
    local d = screen.pet_sprite_holder.dimen
    if d and d.x ~= nil and d.y ~= nil then
        UIManager:setDirty(screen, function()
            return "fast", d
        end)
    else
        UIManager:setDirty(screen, "ui")
    end
end

function PetAnimator:scheduleIdleAfterInitialPaint()
    local screen = self.screen
    self:stop()
    if not screen.is_open or self.paused then
        return
    end
    if not screen.state or not screen.state.settings or screen.state.settings.animations_enabled == false then
        return
    end
    local seq = self:getIdleSequence()
    if not seq or #seq == 0 then
        return
    end
    self.index = (#seq >= 2) and 2 or 1
    local first_delay = seq[1][2] or 1.8
    self.task = function()
        self.task = nil
        self:scheduleNextTick()
    end
    UIManager:scheduleIn(first_delay, self.task)
end

function PetAnimator:scheduleNextTick()
    local screen = self.screen
    self:stop()
    if not screen.is_open or self.paused then
        return
    end
    if not screen.state or not screen.state.settings or screen.state.settings.animations_enabled == false then
        return
    end
    local pet = screen.state.pet
    if not pet or not pet.alive then
        return
    end

    local next_frame, delay
    if self.action_queue and #self.action_queue > 0 then
        local step = table.remove(self.action_queue, 1)
        next_frame, delay = step[1], step[2]
        if #self.action_queue == 0 then
            self.action_queue = nil
            screen.mood_override = nil
            self.index = 1
        end
    else
        local seq = self:getIdleSequence()
        if not seq or #seq == 0 then
            return
        end
        if self.index > #seq then
            self.index = 1
        end
        local step = seq[self.index]
        next_frame, delay = step[1], step[2]
        self.index = (self.index % #seq) + 1
    end

    self:swapFrame(next_frame)

    self.task = function()
        self.task = nil
        self:scheduleNextTick()
    end
    UIManager:scheduleIn(delay, self.task)
end

function PetAnimator:resume()
    local screen = self.screen
    self.paused = false
    if not screen.is_open then
        return
    end
    if not screen.state or not screen.state.settings or screen.state.settings.animations_enabled == false then
        return
    end
    if not screen.state.pet or not screen.state.pet.alive then
        return
    end
    self:scheduleIdleAfterInitialPaint()
end

function PetAnimator:playAction(kind)
    local template = ACTION_SEQUENCES[kind]
    if not template then
        return
    end
    self:stop()
    self.action_queue = {}
    for _, step in ipairs(template) do
        table.insert(self.action_queue, { step[1], step[2] })
    end
    self.paused = false
    -- Wait briefly so the full-screen repaint settles before starting fast frame swaps
    self.task = function()
        self.task = nil
        self:scheduleNextTick()
    end
    UIManager:scheduleIn(0.35, self.task)
end

return PetAnimator
