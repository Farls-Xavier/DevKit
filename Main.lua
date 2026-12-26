-- Main.lua

local url = "https://raw.githubusercontent.com/Farls-Xavier/DevKit/refs/heads/main/"
local Loader = assert(loadstring(httpget(url .. "Core/Loader.lua")))()

local Loaded = Loader.Load()

local Services = Loaded.Services
local Settings = Loaded.Settings