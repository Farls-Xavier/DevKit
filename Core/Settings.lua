local Settings = {}

local Services = setmetatable({}, {
    __index = function(_, service)
        return cloneref(game:GetService(service))
    end
})

local HttpService = Services.HttpService

local Path = "DevKit/settings.json"

local Defaults = {
    Menu = {
        Keybind = "RightAlt",
        Blur = true,
        BlurSize = 12
    },

    Explorer = {
        ShowHiddenProperties = true,
        ShowIcons = true,

        Root_Services = {
            "Workspace",
            "Players",
            "CoreGui",
            "Lighting",
            "NetworkClient",
            "ReplicatedFirst",
            "ReplicatedStorage",
            "StarterGui",
            "StarterPack",
            "StarterPlayer",
            "Teams",
            "SoundService",
            "Chat",
            "TextChatService",
        }
    },

    Theme = { -- to do

    }
}

local Validators = {
    ["Menu.BlurSize"] = function(value)

        return value >= 0 and value <= 56

    end,

    ["Menu.Keybind"] = function(value)

        local success, key = pcall(function()

            return Enum.KeyCode[value]

        end)

        return success and typeof(key) == "EnumItem" and key ~= Enum.KeyCode.Unknown

    end,

    ["Explorer.Root_Services"] = function(value)

        for index, service in value do

            if type(index) ~= "number" or type(service) ~= "string" then
                return false
            end

        end

        return true

    end
}

local Current = {}

local function resolve(t, path)

    if type(t) ~= "table" or type(path) ~= "string" then

        return nil

    end

    local parts = string.split(path, ".")

    local current = t

    local key = parts[#parts]

    if key == "" then

        return nil

    end

    for i = 1, #parts - 1 do

        local part = parts[i]

        if part == "" or type(current[part]) ~= "table" then

            return nil

        end

        current = current[part]

    end

    return current, key

end

local function validate(path, value)

    local parent, key = resolve(Defaults, path)

    if not parent or parent[key] == nil then
        return false
    end

    if type(parent[key]) ~= type(value) then
        return false
    end

    local validator = Validators[path]

    if validator then

        return validator(value)

    end

    return true

end

local function deepClone(t)

    local clone = table.clone(t)

    for key, value in t do

        if type(value) == "table" then

            clone[key] = deepClone(value)

        end

    end

    return clone

end

local function merge(defaults, settings, prefix)

    for key, value in defaults do

        local saved = settings[key]
        local path = prefix and (prefix .. "." .. key) or key

        if not validate(path, saved) then

            if type(value) == "table" then

                settings[key] = deepClone(value)

            else

                settings[key] = value

            end

        elseif type(value) == "table" and value[1] == nil then

            merge(value, saved, path)

        end

    end

    return settings

end

local function backup(contents)

    local path = "DevKit/settings_corrupted_" .. os.time() .. ".json"

    return pcall(function()

        writefile(path, contents)
    
    end)

end

function Settings.Load(Signal)

    Settings.Changed = Settings.Changed or Signal.new()

    if not isfolder("DevKit") then

        makefolder("DevKit")

    end

    if not isfile(Path) then

        Current = deepClone(Defaults)
        return Settings.Save()

    end

    local success, contents = pcall(readfile, Path)

    if not success then

        Current = deepClone(Defaults)

        warn("Failed to read settings. Using defaults:", contents)

        return false, contents

    end

    local decoded, result = pcall(function()

        return HttpService:JSONDecode(contents)

    end)

    if not decoded or type(result) ~= "table" then
        
        Current = deepClone(Defaults)

        local backedUp, err = backup(contents)

        if not backedUp then

            warn("Failed to back up corrupted settings:", err)
            
            return false, err

        end
        
        warn("Backed up corrupted settings. Restoring defaults.")

        return Settings.Save()

    end

    Current = merge(Defaults, result)

    return true

end

function Settings.Save()
    
    return pcall(function()

        writefile(Path, HttpService:JSONEncode(Current))
    
    end)

end

function Settings.Get(path)

    local parent, key = resolve(Current, path)

    if not parent then
        return nil
    end

    local value = parent[key]

    return type(value) == "table" and deepClone(value) or value

end

function Settings.Set(path, value)

    if not validate(path, value) then

        return false

    end

    local parent, key = resolve(Current, path)

    if not parent then

        return false

    end

    local oldValue = parent[key]

    if oldValue == value then

        return true

    end

    parent[key] = type(value) == "table" and deepClone(value) or value

    Settings.Changed:Fire(path, parent[key], oldValue)

    return true

end

function Settings.Reset(path)
end

return Settings