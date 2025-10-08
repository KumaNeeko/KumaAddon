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
    ResampleAlwaysSharpen = false,
}

function KumaUpdateCVar(CVar)
    SetCVar(CVar, KumaSettings[CVar] and 1 or 0)
end

-- Helper function for creating checkbox settings
function KumaAddon:CreateCheckbox(category, label, key, tooltip, onChange)
    local variable = "KumaAddon_" .. key
    local variableTbl = KumaSettings
    local defaultValue = KumaSettings[key]

    local setting = Settings.RegisterAddOnSetting(category, variable, key, variableTbl, type(defaultValue), label, defaultValue)
    setting:SetValueChangedCallback(function(setting, value)
        if onChange then
            onChange(setting, value)
        end
    end)

    Settings.CreateCheckbox(category, setting, tooltip)
end

-- Helper function for merging default settings
local function MergeDefaults(target, defaults)
    if not target then
        return CopyTable(defaults)
    end
    for key, value in pairs(defaults) do
        if target[key] == nil then
            target[key] = value
        end
    end
    return target
end

-- Event Handler
KumaAddon:SetScript("OnEvent", function(self, event, ...)
    if event == "ADDON_LOADED" then
        local addonName = ...
        if addonName == "KumaAddon" then
            -- Merge default settings with saved settings
            KumaSettings = MergeDefaults(KumaSettings, self.defaults)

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
    Settings.RegisterAddOnCategory(category)

    -- Display LUA Errors
    self:CreateCheckbox(
        category,
        "Display LUA Errors",
        "scriptErrors",
        "Enable or disable display of Lua errors.",
        function() KumaUpdateCVar("scriptErrors") end
    )

    -- Hide Macro Names
    self:CreateCheckbox(
        category,
        "Hide Macro Names",
        "hideMacroNames",
        "Enable or disable display of macro names.",
        function() hideMacroName() end
    )

    -- Always Sharpen (Resample) toggle
    self:CreateCheckbox(
        category,
        "Always Sharpen (Resample)",
        "ResampleAlwaysSharpen",
        "Toggle the 'ResampleAlwaysSharpen' console variable.",
        function() KumaUpdateCVar("ResampleAlwaysSharpen") end
    )
end

-- New slash command for reloading UI with /rl
SLASH_RELOADUI1 = "/rl"
SlashCmdList["RELOADUI"] = ReloadUI
