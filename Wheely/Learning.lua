local _, ns = ...

function ns.NormalizeUsage(saved)
    local usage = {}
    if type(saved) ~= "table" then return usage end
    for token, count in pairs(saved) do
        token = ns.CanonicalToken(token)
        if ns.Emotes[token] and type(count) == "number" and count >= 0 and count < math.huge then
            usage[token] = (usage[token] or 0) + math.floor(count)
        end
    end
    return usage
end

-- Slots are re-ranked lazily: only after usage or assignments changed.
ns.rankingStale = true

function ns.InvalidateRanking()
    ns.rankingStale = true
end

function ns.RecordUse(token)
    WheelyDB.usage[token] = (WheelyDB.usage[token] or 0) + 1
    ns.InvalidateRanking()
end

-- Apply learned ranking to the saved slots if anything changed since the last ranking.
function ns.RefreshRanking()
    if not ns.rankingStale then return end
    WheelyDB.slots = ns.LearnSlots(WheelyDB.slots, WheelyDB.usage)
    ns.rankingStale = false
end

-- Promote the eight most used distinct emotes; keep ties and other pages stable.
function ns.LearnSlots(slots, usage)
    local candidates, seen = {}, {}
    for index, token in ipairs(slots) do
        if not seen[token] then
            candidates[#candidates + 1] = { index = index, token = token }
            seen[token] = true
        end
    end
    table.sort(candidates, function(a, b)
        local aCount, bCount = usage[a.token] or 0, usage[b.token] or 0
        if aCount == bCount then return a.index < b.index end
        return aCount > bCount
    end)
    local result, promoted = {}, {}
    for index = 1, math.min(ns.SlotsPerPage, #candidates) do
        local candidate = candidates[index]
        result[#result + 1] = candidate.token
        promoted[candidate.index] = true
    end
    for index, token in ipairs(slots) do
        if not promoted[index] then result[#result + 1] = token end
    end
    return result
end
