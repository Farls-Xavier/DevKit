-- Main.lua

local url = "https://raw.githubusercontent.com/Farls-Xavier/DevKit/refs/heads/main/"
local Loader = assert(loadstring(httpget(url .. "Core/Loader.lua")))()
local Loaded = Loader.Load()

local Services = Loaded.Services
local Settings = Loaded.Settings
local Ui = Loaded.Library.Ui
local T = Ui.Theme
local create = Ui.Create

local names = {}
for name in Loaded.Modules do
    table.insert(names, name)
end
table.sort(names)

local gui = Ui.ScreenGui
local window = create("Frame", {
    Name = "Menu",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(390, 94 + #names * 70),
    BackgroundColor3 = T.Background,
    BorderSizePixel = 0
}, gui)
Ui.Corner(window, 6)
Ui.Stroke(window)

local function label(parent, text, x, y, size, color)

    return create("TextLabel", {
        Position = UDim2.fromOffset(x, y),
        Size = UDim2.new(1, -2 * x, 0, 22),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = color,
        TextSize = size,
        Font = Enum.Font.GothamMedium,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextXAlignment = Enum.TextXAlignment.Left
    }, parent)

end

local function button(parent, text, width, y)

    local item = create("TextButton", {
        Size = UDim2.fromOffset(width, 30),
        Position = UDim2.new(1, -width - 12, 0, y),
        BackgroundColor3 = T.Accent,
        TextColor3 = T.Text,
        Text = text,
        Font = Enum.Font.GothamMedium,
        TextSize = 13
    }, parent)
    Ui.Corner(item, 4)

    return item

end

label(window, "DevKit", 16, 15, 19, T.Text)
local close = button(window, "Hide", 60, 11)
local status = label(window, "", 16, 56 + #names * 70, 12, T.SubText)

local blur = create("BlurEffect", { Name = "DevKitBlur", Size = 0 }, Services.Lighting)
local input = Services.UserInputService
local busy = false

local function show(visible)

    gui.Enabled = visible
    local size = visible and Settings.Get("Menu.Blur") and Settings.Get("Menu.BlurSize") or 0
    Services.TweenService:Create(blur, TweenInfo.new(0.1), { Size = size }):Play()

end

local function hint()
    status.Text = Settings.Get("Menu.Keybind") .. " to toggle menu"
end

local function launch(name, action)

    if busy then return end
    busy = true

    local pending = true
    local message = "Loading..."
    task.delay(0.2, function()
        if pending then
            action.Text = "..."
            status.Text = message
        end
    end)

    local instance, err = Loader.Open(name, function(text)
        message = text
        if action.Text == "..." then
            status.Text = text
        end
    end)

    pending = false
    busy = false

    if instance then
        action.Text = "Open"
        hint()
        show(false)
    else
        action.Text = "Retry"
        status.Text = "Could not open module. See output for details."
        warn(err)
    end

end

for index, name in ipairs(names) do

    local module = Loaded.Modules[name]
    local row = create("Frame", {
        Name = name,
        Size = UDim2.new(1, -24, 0, 62),
        Position = UDim2.fromOffset(12, 52 + (index - 1) * 70),
        BackgroundColor3 = T.Header,
        BorderSizePixel = 0
    }, window)
    Ui.Corner(row, 4)

    label(row, module.Name, 12, 9, 14, T.Text).Size = UDim2.new(1, -124, 0, 22)
    label(row, module.Description, 12, 31, 12, T.SubText).Size = UDim2.new(1, -124, 0, 22)

    if module.Available == false then
        local note = label(row, "Unavailable", 12, 20, 12, T.SubText)
        note.TextXAlignment = Enum.TextXAlignment.Right
    else
        local action = button(row, "Load", 84, 16)
        action.Activated:Connect(function()
            launch(name, action)
        end)
    end

end

close.Activated:Connect(function()
    show(false)
end)

local connection = input.InputBegan:Connect(function(event, processed)
    if not processed and event.KeyCode.Name == Settings.Get("Menu.Keybind") then
        show(not gui.Enabled)
    end
end)

gui.Destroying:Connect(function()
    connection:Disconnect()
    blur:Destroy()
end)

hint()
gui.Parent = Services.CoreGui
show(true)
