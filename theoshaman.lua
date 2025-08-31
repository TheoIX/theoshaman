-- Track Fire Nova and Magma usage
local fireNovaCastTime = 0
local lastFireNovaCastID = 0
local lastMagmaUseFireNovaID = 0
local magmaWindowClosedForID = 0

-- Utility to get spellbook index by name
local function GetSpellIndex(spellName)
    local i = 1
    while true do
        local name = GetSpellName(i, "spell")
        if not name then break end
        if name == spellName then return i end
        i = i + 1
    end
    return nil
end

-- Define the smart fire totem function
local function CastSmartFireTotem()
    local t = GetTime()

    local fireNovaIndex = GetSpellIndex("Fire Nova Totem")
    local magmaIndex = GetSpellIndex("Magma Totem")
    if not fireNovaIndex or not magmaIndex then return end

    -- Try to cast Fire Nova Totem
    local fireStart, fireDuration, fireEnabled = GetSpellCooldown(fireNovaIndex, "spell")
    if fireEnabled == 1 and fireDuration == 0 then
        CastSpellByName("Fire Nova Totem")
        fireNovaCastTime = t
        lastFireNovaCastID = lastFireNovaCastID + 1
        magmaWindowClosedForID = 0 -- reset magma lockout for new cycle
        DEFAULT_CHAT_FRAME:AddMessage("[TheoShaman] Cast Fire Nova Totem")
        return
    elseif fireEnabled == 1 and fireDuration > 0 and fireNovaCastTime == 0 then
        fireNovaCastTime = t  -- Assume it was cast externally
        lastFireNovaCastID = lastFireNovaCastID + 1
        magmaWindowClosedForID = 0
    end

    -- Check Magma eligibility: only once per Fire Nova, and only during the 5-8s window after
    local timeSinceFireNova = t - fireNovaCastTime
    if fireNovaCastTime > 0 and timeSinceFireNova >= 5 and timeSinceFireNova <= 8 and lastMagmaUseFireNovaID < lastFireNovaCastID and magmaWindowClosedForID ~= lastFireNovaCastID then
        local magmaStart, magmaDuration, magmaEnabled = GetSpellCooldown(magmaIndex, "spell")
        if magmaEnabled == 1 and magmaDuration == 0 then
            CastSpellByName("Magma Totem")
            lastMagmaUseFireNovaID = lastFireNovaCastID
            magmaWindowClosedForID = lastFireNovaCastID
        end
    end
end

-- Register the slash command AFTER function definition
SLASH_FIRETOTEM1 = "/firetotem"
SlashCmdList["FIRETOTEM"] = CastSmartFireTotem

