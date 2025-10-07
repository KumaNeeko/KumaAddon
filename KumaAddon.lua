-- Prints on Load
print("|cff00FF96Kuma|cffffffff's Addon is Loaded")

-- Create the main addon frame
local KumaAddon = CreateFrame("Frame")

-- Hides MacroNames from toolbar
function hideMacroName()
    local bars = {
        "MainMenuBar",        -- Action Bar 1
        "MultiBarBottomLeft", -- Action Bar 2
        "MultiBarBottomRight",-- Action Bar 3
        "MultiBarRight",      -- Action Bar 4
        "MultiBarLeft",       -- Action Bar 5
        "MultiBar5",          -- Action Bar 6
        "MultiBar6",          -- Action Bar 7
        "MultiBar7"           -- Action Bar 8
    }
    for _, barName in ipairs(bars) do
        for i = 1, 12 do
            local buttonName = _G[barName .. "Button" .. i .. "Name"]
            if buttonName then
                buttonName:SetAlpha(KumaSettings["hideMacroNames"] and 0 or 1)
            end
        end
    end
end

KumaAddon.defaults = {
    scriptErrors = false,
    hideMacroNames = true,
}

function KumaUpdateCVar(CVar)
    SetCVar(CVar, KumaSettings[CVar] and 1 or 0)
end

-- Event Handler
KumaAddon:SetScript("OnEvent", function(self, event, ...)
    if event == "ADDON_LOADED" then
        local addonName = ...
        if addonName == "KumaAddon" then
            -- Merge default settings with saved settings
            KumaSettings = KumaSettings or CopyTable(self.defaults)

            -- Initialize addon settings in the Blizzard settings panel
            self:InitializeOptions()

            -- Apply settings
            KumaUpdateCVar("scriptErrors")
            hideMacroName()
        end
    end
end)

-- Register Events
KumaAddon:RegisterEvent("ADDON_LOADED")

function KumaAddon:InitializeOptions()

    -- Register a settings category for the addon
    local category = Settings.RegisterVerticalLayoutCategory("KumaAddon")

    -- Register a setting for displaying Lua errors
    do
        local name = "Display LUA Errors"
        local variable = "KumaAddon_LuaErrors"
        local variableKey = "scriptErrors"
        local variableTbl = KumaSettings
        local defaultValue = KumaSettings["scriptErrors"]
        local tooltip = "Enable or disable display of Lua errors."

        -- Register the setting
        local setting = Settings.RegisterAddOnSetting(category, variable, variableKey, variableTbl, type(defaultValue), name, defaultValue)
        setting:SetValueChangedCallback(function(setting, value)
            KumaUpdateCVar("scriptErrors")
        end)

        Settings.CreateCheckbox(category, setting, tooltip)
    end

    -- Register a setting for Hiding Macro Names
    do
        local name = "Hide Macro Names"
        local variable = "KumaAddon_MacroNames"
        local variableKey = "hideMacroNames"
        local variableTbl = KumaSettings
        local defaultValue = KumaSettings["hideMacroNames"]
        local tooltip = "Enable or disable display macro names."

        -- Register the setting
        local setting = Settings.RegisterAddOnSetting(category, variable, variableKey, variableTbl, type(defaultValue), name, defaultValue)
        setting:SetValueChangedCallback(function(setting, value)
            hideMacroName()
        end)

        Settings.CreateCheckbox(category, setting, tooltip)
    end

    Settings.RegisterAddOnCategory(category)
end

-- New slash command for reloading UI with /rl
SLASH_RELOADUI1 = "/rl"
SlashCmdList["RELOADUI"] = ReloadUI
