-- Loader.lua

local Loader = {}

local url = "https://raw.githubusercontent.com/Farls-Xavier/DevKit/refs/heads/main/"

local Dependencies = {
    API = "Core/API.lua",
    Library = "Core/Library.lua",
    Settings = "Core/Settings.lua",
    Signal = "Core/Signal.lua"
}

local Modules = {
    Explorer = {
        Name = "Explorer",
        Description = "Browse instances and their properties",
        Path = "Modules/Explorer.lua",
        Dependencies = {"API", "Library", "Settings"}
    },

    Universal = {
        Available = false,
        Name = "Universal Script",
        Description = "Aimbot, ESP, Flight etc",
        Path = "Modules/Universal.lua",
        Dependencies = {"Library", "Settings"}
    }
}

local Services = setmetatable({}, {
    __index = function(_, service)
        return cloneref(game:GetService(service))
    end
})

-- Loader

local Cache = {}
local Loaded = {}
local Running = {}

local function loadModule(path)

    if Cache[path] ~= nil then

        return Cache[path]

    end

    local source = httpget(url .. path)

    local loaded, err = loadstring(source)

    if not loaded then

        error(err)

    end

    local result = loaded()

    Cache[path] = result

    return result

end

local function loadDependency(dependency, status)

    if Loaded[dependency] then

        return Loaded[dependency]

    end

    local path = Dependencies[dependency]

    assert(path, "Unknown dependency: " .. tostring(dependency))

    status("Loading " .. dependency .. "...")
    local loadedDependency = loadModule(path)

    if dependency == "Settings" then

        local success, err = loadedDependency.Load(loadDependency("Signal", status))
        assert(success, err or "Failed to load settings")

    elseif dependency == "API" then

        if not isfolder("DevKit/API") then
            makefolder("DevKit/API")
        end

        loadedDependency = loadedDependency.Load(status, Services)

    end

    Loaded[dependency] = loadedDependency

    return loadedDependency

end

local function loadDependencies(dependencies, status)

    local result = {
        Services = Services
    }

    for _, name in dependencies do

        result[name] = loadDependency(name, status)

    end

    return result

end

local function noop() 
end

function Loader.Load(status)

    local result = loadDependencies({"Library", "Signal", "Settings"}, status or noop)

    result.Modules = Modules

    return result

end

local function open(name, status)

    local module = assert(Modules[name], "Unknown module")
    assert(module.Available ~= false, "Module unavailable")

    if Running[name] then
        Running[name]:Show()
        return Running[name]
    end

    Loader.Load(status)
    local context = loadDependencies(module.Dependencies, status)

    status("Opening " .. module.Name .. "...")

    local instance = loadModule(module.Path).new(context)
    Running[name] = instance

    if instance.ScreenGui then

        instance.ScreenGui.Destroying:Connect(function()
            if Running[name] == instance then
                Running[name] = nil
            end
        end)

    end

    return instance

end

local loading = false

function Loader.Open(name, status)

    if loading then
        return nil, "Already loading a module"
    end

    loading = true
    local success, result = pcall(open, name, status or noop)
    loading = false

    if not success then
        return nil, result
    end

    return result

end

return Loader
