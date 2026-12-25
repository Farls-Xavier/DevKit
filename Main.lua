-- Main.lua

local url = "https://raw.githubusercontent.com/Farls-Xavier/DevKit/refs/heads/main/"
local Loader = assert(loadstring(httpget(url .. "Core/Loader.lua")))()

local Loaded = Loader.Load()

local Ui = Loaded.Library.Ui
local Theme = Ui.Theme
local Services = Loaded.Services
local Settings = Loaded.Settings

-- Ui creation functions

local create = Ui.Create
local corner = Ui.Corner
local stroke = Ui.Stroke
local layout = Ui.Layout
local padding = Ui.Padding

-- Ui creation

local gui = Ui.ScreenGui

local window = create("Frame", {
    Name = "DevKit_Menu",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.new(0, 450, 0, 300),

    BackgroundColor3 = Color3.fromRGB(11, 11, 11),
    BackgroundTransparency = 0.03,
}, gui)
corner(window)
layout(window, 3)

local function createCell(text)
    local cell = create("Frame", {

        Name = "Module_Cell",
        Size = UDim2.new(1, 0, 0, 20),
        BackgroundTransparency = 1

    }, window)

    local cellTitle = create("TextLabel", {

        Name = "Module_Title",
        Size = UDim2.new(1, 0, 1, 0),

        Text = text or "Unloaded module",
        Font = Enum.Font.SourceSans,
        TextSize = 16,
        TextColor3 = Color3.fromRGB(255, 255, 255),
        TextXAlignment = Enum.TextXAlignment.Left,

        BackgroundTransparency = 1

    }, cell)
    padding(cellTitle, 0, 5, 0, 0)

    local cellLoadButton = create("TextButton", {

        Name = "Load_Module",
        Size = UDim2.new(0, 50, 1, 0),

        Text = "Load",
        TextSize = 14,
        TextColor3 = Color3.fromRGB(230, 233, 239),
        BackgroundColor3 = Color3.fromRGB(36, 42, 51),

    }, cell)
    corner(cellLoadButton)

    cellLoadButton.Activated:Connect(function()
        


    end)
end

gui.Parent = Services.CoreGui