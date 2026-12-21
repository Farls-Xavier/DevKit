-- Explorer.lua

local Explorer = {}


--// Services

local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")


--// Configuration

local Theme = {
    Background = Color3.fromRGB(11, 13, 16),
    Topbar = Color3.fromRGB(36, 42, 51),
    Input = Color3.fromRGB(25, 29, 35),

    Hover = Color3.fromRGB(30, 35, 42),
    Selected = Color3.fromRGB(38, 77, 119),

    Text = Color3.fromRGB(230, 233, 239),
    SecondaryText = Color3.fromRGB(139, 147, 161),
    Placeholder = Color3.fromRGB(95, 103, 116),

    Accent = Color3.fromRGB(126, 193, 255),
    Border = Color3.fromRGB(49, 59, 74),
    Properties = Color3.fromRGB(17, 20, 26),
}

local Config = {
    Width = 322,
    Height = 480,

    RowHeight = 22,
    Indentation = 16,

    PropertiesHeight = 190,
    SearchDelay = 0.18,

    RefreshInterval = 0.65,
    SearchRefreshInterval = 2,
}


--// Utility Functions

local function Create(className, properties, parent)
    local object = Instance.new(className)

    for property, value in pairs(properties) do
        object[property] = value
    end

    object.Parent = parent

    return object
end


local function CreateCorner(parent, radius)
    return Create("UICorner", {
        CornerRadius = UDim.new(0, radius or 3),
    }, parent)
end


local function CreateText(className, parent, text, position, size)
    return Create(className, {
        BackgroundColor3 = Theme.Input,
        BorderSizePixel = 0,

        Position = position,
        Size = size,

        Font = Enum.Font.SourceSans,
        Text = text,
        TextSize = 14,
        TextColor3 = Theme.Text,

        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, parent)
end


local function GetChildren(object)
    local success, children = pcall(function()
        return object:GetChildren()
    end)

    return success and children or {}
end


local function ReadProperty(object, property)
    if property == "Path" then
        return object:GetFullName()
    end

    return object[property]
end


local function DecodeJSON(value)
    if type(value) == "string" then
        return HttpService:JSONDecode(value)
    end

    return value
end


--// Roblox API

local function BuildAPI(api)
    local classes = {}
    local cache = {}

    local success, result = pcall(function()
        local data = DecodeJSON(api)

        if type(data) ~= "table" then
            return {}
        end

        data = DecodeJSON(data.Data or data)

        return data.Classes or data
    end)

    if success and type(result) == "table" then
        for key, class in pairs(result) do
            if type(class) == "table" and class.Members then
                classes[class.Name or key] = class
            end
        end
    else
        warn("[Explorer] Failed to load Roblox API.")
    end


    local function IsBrowsable(member)
        local tags = member.Tags or {}
        local security = member.Security

        if member.MemberType ~= "Property" then
            return false
        end

        if security and security.Read ~= "None" then
            return false
        end

        if table.find(tags, "Hidden") then
            return false
        end

        if table.find(tags, "Deprecated") then
            return false
        end

        if table.find(tags, "NotScriptable") then
            return false
        end

        return true
    end


    local function GetProperties(className)
        if cache[className] then
            return cache[className]
        end

        local class = classes[className]

        if not class then
            return nil
        end

        local properties = {}
        local visited = {}

        local seen = {
            Name = true,
            ClassName = true,
            Parent = true,
            Path = true,
        }

        -- Walk through inherited classes.

        while class and not visited[class] do
            visited[class] = true

            for _, member in pairs(class.Members) do
                local name = member.Name

                if member.MemberType == "Property" and name and not seen[name] then
                    seen[name] = true

                    if IsBrowsable(member) then
                        table.insert(properties, {
                            Name = name,
                            Category = member.Category or "Other",
                            ValueType = member.ValueType,
                            Security = member.Security,
                            Tags = member.Tags or {},
                        })
                    end
                end
            end

            class = classes[class.Superclass]
        end

        table.sort(properties, function(a, b)
            if a.Category == b.Category then
                return a.Name < b.Name
            end

            return a.Category < b.Category
        end)

        cache[className] = properties

        return properties
    end


    return GetProperties
end


--// Explorer Constructor

function Explorer.new(Loaded)
    local self = {}

    self.API = Loaded.API
    self.Library = Loaded.Library
    self.Settings = Loaded.Settings
    self.Services = Loaded.Services or {}

    self.Nodes = {}
    self.Selected = nil

    self.Roots = {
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

    --// Internal State

    local GetProperties = BuildAPI(self.API)

    local Roots = {}
    local Rows = {}
    local Pool = {}
    local Fields = {}

    local Expanded = setmetatable({}, {
        __mode = "k",
    })

    local Folded = {}

    local Query = ""
    local SearchRevision = 0
    local CanvasWidth = Config.Width

    local Destroyed = false
    local MenuTarget = nil

    local Render
    local Refresh
    local SelectObject
    local HideMenu

    --// ScreenGui

    self.ScreenGui = Create("ScreenGui", {
        Name = "DevKit_Explorer",

        ResetOnSpawn = false,
        DisplayOrder = 100,

        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    })


    --// Main Window

    self.Window = Create("Frame", {
        Name = "Window",

        BackgroundColor3 = Theme.Background,
        BackgroundTransparency = 0.05,

        BorderSizePixel = 0,

        Position = UDim2.fromOffset(500, 100),
        Size = UDim2.fromOffset(Config.Width, Config.Height),
    }, self.ScreenGui)

    CreateCorner(self.Window, 3)


    --// Topbar

    self.Topbar = Create("Frame", {
        Name = "Topbar",

        BackgroundColor3 = Theme.Topbar,
        BorderSizePixel = 0,

        Position = UDim2.fromOffset(0, -40),
        Size = UDim2.new(1, 0, 0, 40),
    }, self.Window)

    CreateCorner(self.Topbar, 3)


    self.Topbar_TextLabel = CreateText(
        "TextLabel",
        self.Topbar,
        "Explorer",
        UDim2.fromOffset(6, 0),
        UDim2.new(1, -32, 0, 18)
    )

    self.Topbar_TextLabel.Name = "Title"
    self.Topbar_TextLabel.BackgroundTransparency = 1
    self.Topbar_TextLabel.Font = Enum.Font.SourceSansSemibold
    self.Topbar_TextLabel.Active = true


    self.Topbar_Close = CreateText(
        "TextButton",
        self.Topbar,
        "×",
        UDim2.new(1, -24, 0, 0),
        UDim2.fromOffset(24, 18)
    )

    self.Topbar_Close.Name = "Close"
    self.Topbar_Close.BackgroundTransparency = 1
    self.Topbar_Close.TextSize = 18
    self.Topbar_Close.TextXAlignment = Enum.TextXAlignment.Center


    --// Searchbar

    self.Topbar_Searchbar = CreateText(
        "TextBox",
        self.Topbar,
        "",
        UDim2.fromOffset(5, 18),
        UDim2.new(1, -10, 0, 18)
    )

    self.Topbar_Searchbar.Name = "Searchbar"
    self.Topbar_Searchbar.ClearTextOnFocus = false
    self.Topbar_Searchbar.PlaceholderText = "Search names or classes"
    self.Topbar_Searchbar.PlaceholderColor3 = Theme.Placeholder
    self.Topbar_Searchbar.Font = Enum.Font.SourceSansSemibold

    CreateCorner(self.Topbar_Searchbar, 2)


    Create("UIPadding", {
        PaddingLeft = UDim.new(0, 4),
        PaddingRight = UDim.new(0, 20),
    }, self.Topbar_Searchbar)


    self.Searchbar_SearchIcon = Create("ImageLabel", {
        Name = "SearchIcon",

        BackgroundTransparency = 1,

        Position = UDim2.new(1, 2, 0, 1),
        Size = UDim2.fromOffset(15, 15),

        Image = "rbxassetid://13850024796",
        ImageColor3 = Theme.Placeholder,
    }, self.Topbar_Searchbar)


    --// Explorer ScrollingFrame

    self.ExplorerScrolling = Create("ScrollingFrame", {
        Name = "ExplorerScrolling",

        Active = true,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,

        Size = UDim2.fromScale(1, 1),

        CanvasSize = UDim2.fromOffset(0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.None,

        ScrollBarThickness = 4,
        ScrollBarImageColor3 = Theme.SecondaryText,
    }, self.Window)


    local EmptyLabel = CreateText(
        "TextLabel",
        self.ExplorerScrolling,
        "No matches",
        UDim2.fromOffset(0, 12),
        UDim2.new(1, 0, 0, 25)
    )

    EmptyLabel.BackgroundTransparency = 1
    EmptyLabel.TextColor3 = Theme.SecondaryText
    EmptyLabel.TextXAlignment = Enum.TextXAlignment.Center
    EmptyLabel.Visible = false


    --// Node Template

    self.Template_Node = Create("Frame", {
        Name = "Template_Node",

        BackgroundColor3 = Theme.Hover,
        BackgroundTransparency = 1,

        BorderSizePixel = 0,

        Size = UDim2.new(1, 0, 0, Config.RowHeight),
        Visible = false,
    }, self.ExplorerScrolling)


    self.NodeActionIcon = Create("ImageButton", {
        Name = "NodeActionIcon",

        BackgroundTransparency = 1,
        BorderSizePixel = 0,

        Position = UDim2.fromOffset(4, 3),
        Size = UDim2.fromOffset(16, 16),

        Image = "rbxassetid://6511490623",
        ImageRectOffset = Vector2.new(144, 16),
        ImageRectSize = Vector2.new(16, 16),

        ZIndex = 3,
    }, self.Template_Node)


    self.ObjectImage = Create("ImageLabel", {
        Name = "ObjectImage",

        BackgroundTransparency = 1,
        BorderSizePixel = 0,

        Position = UDim2.fromOffset(21, 3),
        Size = UDim2.fromOffset(16, 16),

        Image = "rbxassetid://135148380892747",
        ImageRectOffset = Vector2.new(416, 512),
        ImageRectSize = Vector2.new(32, 32),
    }, self.Template_Node)


    self.ObjectName = CreateText(
        "TextLabel",
        self.Template_Node,
        "Workspace",
        UDim2.fromOffset(38, 0),
        UDim2.new(1, -42, 1, 0)
    )

    self.ObjectName.Name = "ObjectName"
    self.ObjectName.BackgroundTransparency = 1
    self.ObjectName.TextColor3 = Theme.SecondaryText


    --// Properties Window

    self.Properties = Create("Frame", {
        Name = "Properties",

        BackgroundColor3 = Theme.Properties,
        BorderSizePixel = 0,

        Position = UDim2.new(0, 0, 1, -Config.PropertiesHeight),
        Size = UDim2.new(1, 0, 0, Config.PropertiesHeight),

        Visible = false,
    }, self.Window)


    local PropertiesTitle = CreateText(
        "TextLabel",
        self.Properties,
        "   Properties",
        UDim2.fromOffset(0, 0),
        UDim2.new(1, -26, 0, 24)
    )

    PropertiesTitle.Font = Enum.Font.SourceSansSemibold
    PropertiesTitle.BackgroundColor3 = Theme.Topbar


    local PropertiesClose = CreateText(
        "TextButton",
        self.Properties,
        "×",
        UDim2.new(1, -26, 0, 0),
        UDim2.fromOffset(26, 24)
    )

    PropertiesClose.BackgroundColor3 = Theme.Topbar
    PropertiesClose.TextXAlignment = Enum.TextXAlignment.Center
    PropertiesClose.TextSize = 18


    self.PropertiesScrolling = Create("ScrollingFrame", {
        Name = "PropertiesScrolling",

        BackgroundTransparency = 1,
        BorderSizePixel = 0,

        Position = UDim2.fromOffset(0, 26),
        Size = UDim2.new(1, 0, 1, -26),

        CanvasSize = UDim2.fromOffset(0, 0),

        ScrollBarThickness = 4,
        ScrollBarImageColor3 = Theme.SecondaryText,
    }, self.Properties)


    --// Context Menu

    local MenuOverlay = Create("TextButton", {
        Name = "ContextOverlay",

        BackgroundTransparency = 1,
        BorderSizePixel = 0,

        Size = UDim2.fromScale(1, 1),

        Text = "",
        Visible = false,

        ZIndex = 10,
    }, self.ScreenGui)


    self.ContextMenu = Create("Frame", {
        Name = "ContextMenu",

        BackgroundColor3 = Theme.Border,
        BorderSizePixel = 0,

        Size = UDim2.fromOffset(148, 108),

        Active = true,
    }, MenuOverlay)

    CreateCorner(self.ContextMenu, 4)


    --// Root Instances

    for _, rootName in ipairs(self.Roots) do
        local success, object = pcall(function()
            return self.Services[rootName]
                or game:FindFirstChildOfClass(rootName)
        end)

        if success and object then
            table.insert(Roots, object)
        end
    end


    self.NilInstances = Instance.new("Folder")
    self.NilInstances.Name = "Nil Instances"

    table.insert(Roots, self.NilInstances)


    --// Property Functions

    local function UpdateProperties()
        if not self.Selected then
            return
        end

        for box, property in pairs(Fields) do
            if not box:IsFocused() then
                local success, value = pcall(
                    ReadProperty,
                    self.Selected,
                    property
                )

                box.Text = success and tostring(value) or "Unavailable"
            end
        end
    end


    local function CreateCategory(category, position)
        local header = CreateText(
            "TextLabel",
            self.PropertiesScrolling,
            "   " .. category,
            UDim2.fromOffset(0, position),
            UDim2.new(1, -4, 0, 22)
        )

        header.Name = category
        header.BackgroundColor3 = Theme.Topbar
        header.Font = Enum.Font.SourceSansSemibold

        return header
    end


    local function CreateProperty(object, property, position, editable)
        local label = CreateText(
            "TextLabel",
            self.PropertiesScrolling,
            property,
            UDim2.fromOffset(8, position),
            UDim2.fromOffset(110, 22)
        )

        label.Name = property .. "_Label"
        label.BackgroundTransparency = 1
        label.TextColor3 = Theme.SecondaryText


        local box = CreateText(
            "TextBox",
            self.PropertiesScrolling,
            "",
            UDim2.fromOffset(120, position),
            UDim2.new(1, -130, 0, 22)
        )

        box.Name = property .. "_Value"
        box.ClearTextOnFocus = false
        box.TextEditable = editable == true
        box.TextTruncate = Enum.TextTruncate.None
        box.ClipsDescendants = true

        CreateCorner(box, 2)

        Create("UIPadding", {
            PaddingLeft = UDim.new(0, 4),
        }, box)

        Fields[box] = property


        if editable then
            box.TextColor3 = Theme.Accent

            box.FocusLost:Connect(function(enterPressed)
                if Destroyed or self.Selected ~= object then
                    return
                end

                if enterPressed and box.Text:find("%S") then
                    local success = pcall(function()
                        object.Name = box.Text
                    end)

                    if not success then
                        PropertiesTitle.Text = "   Rename unavailable"
                    end

                    Refresh()
                end

                UpdateProperties()
            end)
        end

        return box
    end


    SelectObject = function(object, rename)
        self.Selected = object

        table.clear(Fields)

        self.PropertiesScrolling:ClearAllChildren()
        self.PropertiesScrolling.CanvasPosition = Vector2.zero

        self.Properties.Visible = object ~= nil

        self.ExplorerScrolling.Size = UDim2.new(
            1,
            0,
            1,
            object and -Config.PropertiesHeight or 0
        )

        Render()

        if not object then
            return
        end

        PropertiesTitle.Text = "   Properties   /   " .. object.ClassName

        local position = 0
        local category = nil


        local function AddProperty(name, editable)
            local box = CreateProperty(
                object,
                name,
                position,
                editable
            )

            position = position + 24

            return box
        end


        local nameBox = AddProperty(
            "Name",
            not table.find(Roots, object)
        )

        AddProperty("ClassName")
        AddProperty("Path")
        AddProperty("Parent")


        local properties = GetProperties(object.ClassName)

        if properties then
            for _, property in ipairs(properties) do
                local success = pcall(
                    ReadProperty,
                    object,
                    property.Name
                )

                if success then
                    if category ~= property.Category then
                        category = property.Category

                        CreateCategory(category, position)

                        position = position + 24
                    end

                    AddProperty(property.Name)
                end
            end
        else
            -- Fallback when API metadata is unavailable.

            local fallback = {
                "Archivable",
                "Value",
                "Position",
                "Size",
                "Orientation",
                "Color",
                "Material",
                "Transparency",
                "Anchored",
                "CanCollide",
                "Visible",
                "Enabled",
                "Text",
                "BackgroundColor3",
                "Health",
                "WalkSpeed",
                "UserId",
                "Team",
                "PrimaryPart",
                "SoundId",
                "Volume",
            }

            for _, property in ipairs(fallback) do
                local success, value = pcall(
                    ReadProperty,
                    object,
                    property
                )

                if success then
                    local isChild = typeof(value) == "Instance"
                        and value == object:FindFirstChild(property)

                    if not isChild then
                        AddProperty(property)
                    end
                end
            end
        end

        self.PropertiesScrolling.CanvasSize = UDim2.fromOffset(
            0,
            position
        )

        UpdateProperties()


        if rename and nameBox.TextEditable then
            task.defer(function()
                if Destroyed or not nameBox.Parent then
                    return
                end

                nameBox:CaptureFocus()

                nameBox.CursorPosition = #nameBox.Text + 1
                nameBox.SelectionStart = 1
            end)
        end
    end


    PropertiesClose.Activated:Connect(function()
        SelectObject(nil)
    end)


    --// Context Menu Functions

    HideMenu = function()
        MenuOverlay.Visible = false
        MenuTarget = nil
    end


    local function ToggleNode(object)
        if Query == "" then
            Expanded[object] = not Expanded[object]
        else
            Folded[object] = not Folded[object]
        end

        Refresh()
    end


    local function CreateMenuAction(index, text, callback)
        local button = CreateText(
            "TextButton",
            self.ContextMenu,
            "   " .. text,
            UDim2.fromOffset(2, 2 + index * 26),
            UDim2.fromOffset(144, 26)
        )

        button.Name = text
        button.AutoButtonColor = false


        button.MouseEnter:Connect(function()
            button.BackgroundColor3 = Theme.Selected
        end)


        button.MouseLeave:Connect(function()
            button.BackgroundColor3 = Theme.Input
        end)


        button.Activated:Connect(function()
            local object = MenuTarget

            HideMenu()

            if object then
                callback(object)
            end
        end)

        return button
    end


    CreateMenuAction(0, "Properties", function(object)
        SelectObject(object)
    end)


    local RenameButton = CreateMenuAction(1, "Rename", function(object)
        SelectObject(object, true)
    end)


    local ToggleButton = CreateMenuAction(2, "Expand", function(object)
        ToggleNode(object)
    end)


    CreateMenuAction(3, "Collapse all", function()
        table.clear(Expanded)
        table.clear(Folded)

        Query = ""

        self.Topbar_Searchbar.Text = ""
        self.ExplorerScrolling.CanvasPosition = Vector2.zero

        Refresh()
    end)


    local function OpenMenu(object)
        MenuTarget = object

        local mouse = UserInputService:GetMouseLocation()
        local position = mouse - self.ScreenGui.AbsolutePosition

        local size = self.ScreenGui.AbsoluteSize
        local menuSize = self.ContextMenu.AbsoluteSize

        local x = math.clamp(
            position.X,
            0,
            math.max(0, size.X - menuSize.X)
        )

        local y = math.clamp(
            position.Y,
            0,
            math.max(0, size.Y - menuSize.Y)
        )

        self.ContextMenu.Position = UDim2.fromOffset(x, y)

        RenameButton.Visible = not table.find(Roots, object)

        local node = self.Nodes[object]

        ToggleButton.Text = node and node.Expanded
            and "   Collapse"
            or "   Expand"

        MenuOverlay.Visible = true
    end


    MenuOverlay.Activated:Connect(HideMenu)

    MenuOverlay.MouseButton2Click:Connect(HideMenu)


    --// Icon Functions

    local function SetObjectIcon(image, object)
        local success = pcall(function()
            local icon = self.Library:GetIcon(object.ClassName)

            image.Image = icon.Image
            image.ImageRectOffset = icon.ImageRectOffset
            image.ImageRectSize = icon.ImageRectSize
        end)

        if not success then
            image.Image = "rbxasset://textures/ClassImages.png"
            image.ImageRectOffset = Vector2.zero
            image.ImageRectSize = Vector2.new(16, 16)
        end
    end


    local function SetActionIcon(image, expanded)
        local success = pcall(function()
            self.Library:SetIcon(
                image,
                expanded and "Collapse" or "Expand",
                "MiscIconMap"
            )
        end)

        if not success then
            image.Rotation = expanded and 90 or 0
        end
    end


    --// Node Appearance

    local function UpdateAppearance(slot)
        local frame = slot.Frame

        local selected = slot.Object == self.Selected
        local highlighted = selected or slot.Hovered

        frame.BackgroundTransparency = highlighted and 0 or 1

        frame.BackgroundColor3 = selected
            and Theme.Selected
            or Theme.Hover

        frame.ObjectName.TextColor3 = highlighted
            and Theme.Text
            or Theme.SecondaryText
    end


    --// Row Pool

    local function CreateRow()
        local frame = self.Template_Node:Clone()

        frame.Name = "ExplorerNode"
        frame.Parent = self.ExplorerScrolling

        local slot = {
            Frame = frame,
            Object = nil,

            Hovered = false,
            Expanded = nil,
        }


        local button = Create("TextButton", {
            Name = "Hitbox",

            BackgroundTransparency = 1,
            BorderSizePixel = 0,

            Size = UDim2.fromScale(1, 1),

            Text = "",
            AutoButtonColor = false,

            ZIndex = 2,
        }, frame)


        button.Activated:Connect(function()
            if not slot.Object then
                return
            end

            HideMenu()

            SelectObject(slot.Object)
        end)


        button.MouseButton2Click:Connect(function()
            if not slot.Object then
                return
            end

            OpenMenu(slot.Object)
        end)


        frame.NodeActionIcon.Activated:Connect(function()
            if slot.Object then
                ToggleNode(slot.Object)
            end
        end)


        frame.MouseEnter:Connect(function()
            slot.Hovered = true

            UpdateAppearance(slot)
        end)


        frame.MouseLeave:Connect(function()
            slot.Hovered = false

            UpdateAppearance(slot)
        end)

        return slot
    end


    local function UpdateRow(slot, node, index)
        local frame = slot.Frame
        local object = node.Object

        local indentation = node.Depth * Config.Indentation + 4

        frame.Visible = true

        frame.Position = UDim2.fromOffset(
            0,
            (index - 1) * Config.RowHeight
        )

        frame.Size = UDim2.fromOffset(
            CanvasWidth,
            Config.RowHeight
        )


        -- Object name

        frame.ObjectName.Text = object.Name

        frame.ObjectName.Position = UDim2.fromOffset(
            indentation + 34,
            0
        )

        frame.ObjectName.Size = UDim2.new(
            1,
            -indentation - 42,
            1,
            0
        )


        -- Object icon

        frame.ObjectImage.Position = UDim2.fromOffset(
            indentation + 17,
            3
        )

        if slot.Object ~= object then
            slot.Object = object

            SetObjectIcon(frame.ObjectImage, object)
        end


        -- Expand and collapse icon

        local actionIcon = frame.NodeActionIcon

        actionIcon.Position = UDim2.fromOffset(indentation, 3)
        actionIcon.Visible = node.HasChildren

        if node.HasChildren and slot.Expanded ~= node.Expanded then
            slot.Expanded = node.Expanded

            SetActionIcon(actionIcon, node.Expanded)
        end

        UpdateAppearance(slot)
    end


    --// Rendering
    -- Only creates enough rows to cover the visible area.

    Render = function()
        if Destroyed then
            return
        end

        local scrolling = self.ExplorerScrolling

        local startIndex = math.floor(
            scrolling.CanvasPosition.Y / Config.RowHeight
        )

        local visibleCount = math.ceil(
            scrolling.AbsoluteSize.Y / Config.RowHeight
        ) + 2

        for index = 1, math.max(visibleCount, #Pool) do
            local rowIndex = startIndex + index
            local node = index <= visibleCount and Rows[rowIndex]

            local slot = Pool[index]

            if node then
                if not slot then
                    slot = CreateRow()

                    Pool[index] = slot
                end

                UpdateRow(slot, node, rowIndex)
            elseif slot then
                slot.Frame.Visible = false
                slot.Object = nil
                slot.Hovered = false
            end
        end
    end


    --// Hierarchy Functions

    local function GetVisibleChildren(object)
        local children = {}

        for _, child in ipairs(GetChildren(object)) do
            if child ~= self.ScreenGui then
                table.insert(children, child)
            end
        end

        return children
    end


    local function MatchesSearch(object)
        if Query == "" then
            return true
        end

        local name = object.Name:lower()
        local className = object.ClassName:lower()

        return name:find(Query, 1, true) ~= nil
            or className:find(Query, 1, true) ~= nil
    end


    function self:CreateNode(object, depth)
        local node = {
            Object = object,

            Depth = depth or 0,
            Children = {},

            Expanded = false,
            HasChildren = false,
        }


        if Query == "" then
            node.Expanded = Expanded[object] == true
        else
            node.Expanded = not Folded[object]
        end


        local children = GetVisibleChildren(object)

        node.HasChildren = #children > 0


        if node.Expanded or Query ~= "" then
            for _, child in ipairs(children) do
                local childNode = self:CreateNode(
                    child,
                    node.Depth + 1
                )

                if childNode then
                    table.insert(node.Children, childNode)
                end
            end

            node.HasChildren = #node.Children > 0
        end


        -- Keep ancestors of matching search results.

        if Query ~= "" then
            if not node.HasChildren and not MatchesSearch(object) then
                return nil
            end
        end

        self.Nodes[object] = node

        return node
    end


    local function FlattenNode(node)
        if not node then
            return
        end

        table.insert(Rows, node)

        CanvasWidth = math.max(
            CanvasWidth,
            node.Depth * Config.Indentation + 210
        )

        if node.Expanded then
            for _, child in ipairs(node.Children) do
                FlattenNode(child)
            end
        end
    end


    --// Refresh

    Refresh = function()
        if Destroyed then
            return
        end

        table.clear(Rows)
        table.clear(self.Nodes)

        CanvasWidth = Config.Width

        for _, object in ipairs(Roots) do
            local node = self:CreateNode(object, 0)

            FlattenNode(node)
        end

        EmptyLabel.Visible = #Rows == 0

        self.ExplorerScrolling.CanvasSize = UDim2.fromOffset(
            CanvasWidth,
            #Rows * Config.RowHeight
        )

        Render()
    end


    function self:Refresh()
        Refresh()
    end


    --// Search

    local function Search()
        SearchRevision = SearchRevision + 1

        local revision = SearchRevision

        task.delay(Config.SearchDelay, function()
            if Destroyed or revision ~= SearchRevision then
                return
            end

            local text = self.Topbar_Searchbar.Text

            Query = text:lower():match("^%s*(.-)%s*$")

            table.clear(Folded)

            self.ExplorerScrolling.CanvasPosition = Vector2.zero

            HideMenu()

            Refresh()
        end)
    end


    self.Topbar_Searchbar:GetPropertyChangedSignal("Text"):Connect(Search)


    self.ExplorerScrolling:GetPropertyChangedSignal(
        "CanvasPosition"
    ):Connect(Render)


    self.ExplorerScrolling:GetPropertyChangedSignal(
        "AbsoluteSize"
    ):Connect(Render)


    --// Public Selection Functions

    function self:Select(object)
        SelectObject(object)
    end


    function self:Expand(object)
        Expanded[object] = true
        Folded[object] = nil

        Refresh()
    end


    function self:Collapse(object)
        Expanded[object] = nil
        Folded[object] = true

        Refresh()
    end


    function self:CollapseAll()
        table.clear(Expanded)
        table.clear(Folded)

        Query = ""

        self.Topbar_Searchbar.Text = ""
        self.ExplorerScrolling.CanvasPosition = Vector2.zero

        Refresh()
    end


    function self:GetProperties(object)
        return GetProperties(object.ClassName)
    end


    --// Window Dragging

    local DragInput = nil
    local DragStart = nil
    local StartPosition = nil


    local function SetWindowPosition(x, y)
        local screenSize = self.ScreenGui.AbsoluteSize

        local height = math.clamp(
            screenSize.Y - 48,
            220,
            Config.Height
        )

        local width = math.min(
            Config.Width,
            math.max(1, screenSize.X)
        )

        self.Window.Size = UDim2.fromOffset(width, height)

        local clampedX = math.clamp(
            x,
            0,
            math.max(0, screenSize.X - width)
        )

        local clampedY = math.clamp(
            y,
            40,
            math.max(40, screenSize.Y - height)
        )

        self.Window.Position = UDim2.fromOffset(
            clampedX,
            clampedY
        )
    end


    self.Topbar_TextLabel.InputBegan:Connect(function(input)
        local mouse = input.UserInputType == Enum.UserInputType.MouseButton1
        local touch = input.UserInputType == Enum.UserInputType.Touch

        if mouse or touch then
            DragInput = input
            DragStart = input.Position
            StartPosition = self.Window.Position

            HideMenu()
        end
    end)


    local MovementConnection = UserInputService.InputChanged:Connect(function(input)
        if not DragInput then
            return
        end

        local mouse = input.UserInputType == Enum.UserInputType.MouseMovement

        if input == DragInput or mouse then
            local delta = input.Position - DragStart

            SetWindowPosition(
                StartPosition.X.Offset + delta.X,
                StartPosition.Y.Offset + delta.Y
            )
        end
    end)


    local ReleaseConnection = UserInputService.InputEnded:Connect(function(input)
        if input == DragInput then
            DragInput = nil
        end
    end)


    --// Visibility

    function self:Show()
        if Destroyed then
            return
        end

        self.ScreenGui.Enabled = true

        Refresh()
    end


    function self:Hide()
        if Destroyed then
            return
        end

        DragInput = nil

        HideMenu()

        self.ScreenGui.Enabled = false
    end


    function self:Toggle()
        if self.ScreenGui.Enabled then
            self:Hide()
        else
            self:Show()
        end
    end


    self.Topbar_Close.Activated:Connect(function()
        self:Hide()
    end)


    --// Cleanup

    local function Cleanup()
        if Destroyed then
            return
        end

        Destroyed = true

        MovementConnection:Disconnect()
        ReleaseConnection:Disconnect()

        self.NilInstances:Destroy()

        table.clear(self.Nodes)
        table.clear(Rows)
        table.clear(Pool)
        table.clear(Fields)
        table.clear(Expanded)
        table.clear(Folded)

        self.Selected = nil

        MenuTarget = nil
        DragInput = nil
    end


    function self:Destroy()
        if Destroyed then
            return
        end

        Cleanup()

        self.ScreenGui:Destroy()
    end


    self.ScreenGui.Destroying:Connect(Cleanup)


    --// Initialization

    self.ScreenGui.Parent = Loaded.GuiParent
        or Players.LocalPlayer:WaitForChild("PlayerGui")


    SetWindowPosition(
        self.ScreenGui.AbsoluteSize.X - Config.Width - 20,
        90
    )


    self.ScreenGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
        SetWindowPosition(
            self.Window.Position.X.Offset,
            self.Window.Position.Y.Offset
        )
    end)


    Refresh()


    --// Automatic Updates

    task.spawn(function()
        while not Destroyed do
            local interval = Query == ""
                and Config.RefreshInterval
                or Config.SearchRefreshInterval

            task.wait(interval)

            if not Destroyed and self.ScreenGui.Enabled then
                local selected = self.Selected

                if selected then
                    local isRoot = table.find(Roots, selected)

                    if not selected.Parent and not isRoot then
                        SelectObject(nil)
                    end
                end

                Refresh()

                UpdateProperties()
            end
        end
    end)

    return self
end

return Explorer