local PlayedFrame = CreateFrame("Frame", "Kuma_PlayTime", UIParent)
PlayedFrame:SetMovable(true)
PlayedFrame:EnableMouse(true)
PlayedFrame:RegisterForDrag("LeftButton")
PlayedFrame:SetScript("OnDragStart", PlayedFrame.StartMoving)
PlayedFrame:SetScript("OnDragStop", PlayedFrame.StopMovingOrSizing)
PlayedFrame:SetPoint("CENTER")
PlayedFrame:SetWidth(200)
PlayedFrame:SetHeight(60)

local tex = PlayedFrame:CreateTexture("ARTWORK")
tex:SetAllPoints()
tex:SetColorTexture(0, 0, 0)
tex:SetAlpha(0.75)

local PlayText = PlayedFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
PlayText:SetText("Total time played: \nTime played this level: \nEstimated time for next Level: ")
PlayText:SetPoint("TOPLEFT", PlayedFrame, "TOPLEFT", 5, -5)
PlayText:SetJustifyV("TOP")
PlayText:SetJustifyH("LEFT")

PlayedFrame:Hide()

local TimeTotal, TimeLevel, cachingPlaytime = 0, 0, false

function KumaAddon_OnUpdate(self, elapsed)
    self.elapsed = (self.elapsed or 0) + elapsed
    if (self.elapsed >= 1.0) then
        local XPCalc = 100 / (UnitXP("player") / UnitXPMax("player") * 100) * TimeLevel

        local displayText = string.format(
            "Total time played: %s\n" ..
            "Time played this level: %s\n" ..
            "Estimated time for this level: %s\n" ..
            "Estimated time for level up: %s",
            KumaSecondsToDays(TimeTotal),
            KumaSecondsToDays(TimeLevel),
            KumaSecondsToDays(XPCalc),
            KumaSecondsToDays(XPCalc - TimeLevel)
        )

        PlayText:SetText(displayText)
        PlayedFrame:SetWidth(PlayText:GetStringWidth() + 10)

        TimeLevel = TimeLevel + 1
        TimeTotal = TimeTotal + 1

        self.elapsed = 0
    end
end

local o = ChatFrame_DisplayTimePlayed
ChatFrame_DisplayTimePlayed = function (...)
    if (cachingPlaytime) then
        cachingPlaytime = false
        return
    end
    return o(...)
end

function Kuma_PlayFrame()
    if PlayedFrame:IsVisible() then
        PlayedFrame:Hide()
    else
        cachingPlaytime = true
        RequestTimePlayed()
        PlayedFrame:Show()
        PlayedFrame:SetScript("OnUpdate", KumaAddon_OnUpdate)
    end
end

local KumaTime = CreateFrame("Frame")
KumaTime:RegisterEvent("TIME_PLAYED_MSG")
KumaTime:RegisterEvent("PLAYER_LOGIN")
KumaTime:RegisterEvent("PLAYER_LEVEL_UP")

function KumaTime:TIME_PLAYED_MSG(total, currentLevel)
    TimeTotal = total
    TimeLevel = currentLevel
end

KumaDB = KumaDB or {}

function KumaTime:PLAYER_LEVEL_UP(newLevel)
    if PlayedFrame:IsVisible() == false then
        Kuma_PlayFrame()
    end

    local oldLevel = newLevel - 1
    print("|cffFF4700[Level " .. oldLevel .. "] |cffFFFF00took: " .. KumaSecondsToDays(TimeLevel))

    cachingPlaytime = true
    RequestTimePlayed()

    KumaDB[oldLevel] = TimeLevel
end

function KumaTime:PLAYER_LOGIN()
    if (UnitLevel("player") < 80) then
        Kuma_PlayFrame()
    end
end

KumaTime:SetScript("OnEvent", function(self, event, ...)
    return self[event] and self[event](self, ...)
end)

function KumaSecondsToDays(inputSeconds)
    local fDays = math.floor(inputSeconds / 86400)
    local fHours = math.floor(bit.mod(inputSeconds, 86400) / 3600)
    local fMinutes = math.floor(bit.mod(bit.mod(inputSeconds, 86400), 3600) / 60)
    local fSeconds = math.floor(bit.mod(bit.mod(bit.mod(inputSeconds, 86400), 3600), 60))

    local daysStr = KumaTimeCalc(fDays, "day")
    local hoursStr = KumaTimeCalc(fHours, "hour")
    local minutesStr = KumaTimeCalc(fMinutes, "minute")
    local secondsStr = KumaTimeCalc(fSeconds, "second")

    local timeComponents = {daysStr, hoursStr, minutesStr, secondsStr}
    
    -- Filter out empty strings from the array
    local nonEmptyTimeComponents = {}
    for _, value in ipairs(timeComponents) do
        if value ~= "" then
            table.insert(nonEmptyTimeComponents, value)
        end
    end

    -- Join the non-empty strings with commas
    local fullTime = table.concat(nonEmptyTimeComponents, ", ")

    return fullTime
end

function KumaTimeCalc(fUnit, mUnit)
    if fUnit > 0 then
        return string.format("%.0f %s%s", fUnit, mUnit, (fUnit > 1) and "s" or "")
    else
        return ""
    end
end

function KumaLevels()
    local playerName = UnitName("player")
    local realmName = GetRealmName()

    local kumaKeys = {}
    -- populate the table that holds the keys
    for key in pairs(KumaDB) do
        table.insert(kumaKeys, key)
    end
    -- sort the keys
    table.sort(kumaKeys)
    -- use the keys to retrieve the values in the sorted order
    for _, key in ipairs(kumaKeys) do
        print(playerName .. " (" .. realmName .. ") Level " .. key .. ": " .. KumaSecondsToDays(KumaDB[key]))
    end
end

SLASH_TIME1 = "/kumatime"
SlashCmdList["TIME"] = Kuma_PlayFrame

SLASH_LEVELS1 = "/kumalevels"
SlashCmdList["LEVELS"] = KumaLevels
