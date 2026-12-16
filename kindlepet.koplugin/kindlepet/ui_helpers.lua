local UIHelpers = {}

--- Check whether touch coordinates `pos` fall within widget bounds `d`.
function UIHelpers.pointInDimen(d, pos)
    if not d or not pos then
        return false
    end
    return d.x and d.y and d.w and d.h
        and pos.x >= d.x and pos.x <= d.x + d.w
        and pos.y >= d.y and pos.y <= d.y + d.h
end

--- Map a 0-100 percentage stat value to a discrete 0-10 circular meter level.
function UIHelpers.statToLevel(val)
    local clamped = math.max(0, math.min(100, tonumber(val) or 0))
    if clamped <= 0 then
        return 0
    end
    return math.max(1, math.min(10, math.floor((clamped + 5) / 10)))
end

return UIHelpers
