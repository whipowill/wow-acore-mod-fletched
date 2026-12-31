-- A hunter's mana bar looks like the pet's Focus bar: its color, and the word "Focus" in front of the numbers. Underneath it is still mana.
local function IsHunterMana(unit)
    if not unit then return false end
    local _, class = UnitClass(unit)
    local _, power = UnitPowerType(unit)
    return class == "HUNTER" and power == "MANA"
end

-- the game colors every bar of its unit frames (player, target, focus, party) in this one function
local function Paint(bar)
    if bar and not bar.lockColor and IsHunterMana(bar.unit) then
        local c = PowerBarColor["FOCUS"]
        bar:SetStatusBarColor(c.r, c.g, c.b)
    end
end
hooksecurefunc("UnitFrameManaBar_UpdateType", Paint)

-- "Mana 2115 / 4230" -> "Focus 50 / 100", at every level. With the game's percentages on: "Focus 50%". Only the finished text is changed: writing to
-- the bar's own fields (bar.prefix) could make the game block its unit frames in combat.
local function Rename(bar)
    local label = bar and bar.TextString
    local text = label and label:GetText()
    -- powerType: only power bars have it, health bars do not (the party's bars have no prefix to go by)
    if not text or text == "" or not bar.powerType or not IsHunterMana(bar.unit) then return end
    local word = text:sub(1, #MANA + 1) == MANA .. " " and FOCUS .. " " or ""      -- the game leaves the word out for the party, and when the numbers are always shown
    local _, full = bar:GetMinMaxValues()
    if text:find("%%$") then
        label:SetText((text:gsub("^" .. MANA .. " ", word)))
    elseif full > 0 then
        label:SetText(word .. math.floor(bar:GetValue() / full * 100) .. " / 100")
    end
end
hooksecurefunc("TextStatusBar_UpdateTextString", Rename)

-- Tooltips of your own spells, talents and glyphs. The cost goes by the same scale as the bar: "105 Mana" -> "5 Focus" when that is 5% of it.
local SKIP = { 3034, 19464, 53290 }     -- Viper Sting, Improved Stings, Hunting Party: their text is about the mana of others. Their cost is still yours.
local COST = "^" .. MANA_COST:gsub("%%d", "(%%d+)") .. "$"
local word = MANA:lower()

local function IsSkipped(name)
    for _, id in ipairs(SKIP) do
        if name == GetSpellInfo(id) then return true end
    end
end

local function Reword(tooltip, own)
    if not IsHunterMana("player") then return end
    local first = _G[tooltip:GetName() .. "TextLeft1"]
    local name = first and first:GetText()
    -- the game finds a spell by its name only when it is in your spellbook: somebody else's, linked in the chat, stays as it is
    if not name or not (own or GetSpellInfo(name)) then return end
    local full, skipped, changed = UnitPowerMax("player", 0), IsSkipped(name), false
    for i = 2, tooltip:NumLines() do
        local line = _G[tooltip:GetName() .. "TextLeft" .. i]
        local text = line and line:GetText()
        if text and text ~= "" then
            local cost, new = tonumber(text:match(COST)), text
            if cost and full > 0 then
                new = math.max(1, math.floor(cost / full * 100 + 0.5)) .. " " .. FOCUS
            elseif not cost and not skipped then
                new = text:gsub("%f[%a]" .. MANA .. "%f[%A]", FOCUS):gsub("%f[%a]" .. word .. "%f[%A]", FOCUS)
            end
            if new ~= text then
                line:SetText(new)
                changed = true
            end
        end
    end
    if changed then tooltip:Show() end      -- fits the size of the tooltip to the new text
end

GameTooltip:HookScript("OnTooltipSetSpell", function(self) Reword(self) end)
ItemRefTooltip:HookScript("OnTooltipSetSpell", function(self) Reword(self) end)
hooksecurefunc(GameTooltip, "SetTalent", function(self, _, _, inspect) if not inspect then Reword(self, true) end end)
hooksecurefunc(GameTooltip, "SetGlyph", function(self) Reword(self, true) end)

-- the player's own bar may have been drawn before this was loaded
local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function() Paint(PlayerFrameManaBar) Rename(PlayerFrameManaBar) end)
