-- Loader.lua

local Loader = {}

local url = "https://raw.githubusercontent.com/Farls-Xavier/DevKit/refs/heads/main/"

local Dependencies = {
    API = "Core/API.lua",
    UiBuilder = "Core/UiBuilder.lua",
    Settings = "Core/Settings.lua",
    Signal = "Core/Signal.lua"
}

local Modules = {
    Explorer = {
        Available = true,
        Name = "Explorer",
        Description = "Browse & Edit instances and their properties",
        Path = "Modules/Explorer.lua",
        Dependencies = {"API", "Settings"} -- will port over to ui builder eventually ngl maybe
    },

    RemoteSpy = {
        Available = false,
        Name = "Remote Spy",
        Description = "View remote calls and their arguments",
        Path = "Modules/RSpy.lua",
        Dependencies = {"UiBuilder", "Settings"}
    },

    Universal = {
        Available = false,
        Name = "Universal Script",
        Description = "Aimbot, ESP, Flight etc",
        Path = "Modules/Universal.lua",
        Dependencies = {"UiBuilder", "Settings"}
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

local Debug = true

local function log(category, warning, ...)

    if not Debug then
        
        return

    end

    local theMessageCategoryGodHahahaEWGFDLRASFASFJKSDHFJK = "[DevKit] [" .. category .. "]"

    if warning == true then

        warn(theMessageCategoryGodHahahaEWGFDLRASFASFJKSDHFJK, ...)

    elseif warning == false then

        print(theMessageCategoryGodHahahaEWGFDLRASFASFJKSDHFJK, ...)

    else

        print(theMessageCategoryGodHahahaEWGFDLRASFASFJKSDHFJK, warning, ...)

    end


end

local function loadModule(path, ...)

    if Cache[path] ~= nil then

        log("Cache", "Using cached script:", path)
        return Cache[path]

    end

    log("Download", "Downloading:", path)

    local source = httpget(url .. path)

    local loaded, err = loadstring(source)

    if not loaded then

        error(err)

    end

    local result = loaded(...)

    Cache[path] = result

    log("Cache", "Cached script:", path)

    return result

end

local function loadDependency(dependency, status)

    if Loaded[dependency] then

        log("Dependency", "Already initialized:", dependency)
        return Loaded[dependency]

    end

    log("Dependency", "Initializing:", dependency)

    local path = Dependencies[dependency]

    assert(path, "Unknown dependency: " .. tostring(dependency))

    status("Loading " .. dependency .. "...")
    local loadedDependency

    if dependency == "UiBuilder" then

        loadedDependency = loadModule(path)

    end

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

    log("Dependency", "Initialized:", dependency)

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

function Loader.Load(status)

    local result = loadDependencies({"UiBuilder", "Signal", "Settings"}, status or print)
    result.Modules = Modules

    return result

end

local loadingModule = false

local function startModule(module) -- Making a wrapper here to handle errors better and some issues with loadingModule staying true permanently 
    
    local module = assert(Modules[module], "Unknown module.")
    assert(module.Available ~= false, "Module unavailable.")

    if Running[module] then

        log("Module", module.Name, "is already running.")
        
        Running[module]:Show()
        return Running[module]

    end
    
    log("Module", "Starting:", module.Name)

    for _, dependency in module.Dependencies do

        if Loaded[dependency] then

            log("Dependency", dependency, "[Cached]")

        else

            log("Dependency", dependency, "[Required]")

        end

    end

    local module_dependencies = loadDependencies(module.Dependencies, print)

    local instance = loadModule(module.Path).new(module_dependencies)
    Running[module] = instance

    log("Module", "Successfully started:", module.Name)

    if instance.ScreenGui then

        instance.ScreenGui.Destroying:Connect(function()
            
            if Running[module] == instance then

                Running[module] = nil

            end

        end)

    end

    return instance

end

-- Every module needs to be initialized with:
    -- .new()

-- And have these functions:
    -- :Show()
    -- :Hide()
    -- :Unload()

function Loader.StartModule(module)

    if loadingModule then

        log("Loader", "Already loading a module.")
        return false

    end

    loadingModule = true

    local success, result = pcall(startModule, module)

    loadingModule = false

    if not success then

        log("Loader", true, result)
        return false, result

    end
end

return Loader
