local UiBuilder = {}

local Colors = {}
local DefaultColors = {}

local T = setmetatable({}, {

    __index = function(_, key)

        return { ThemeKey = key }

    end

})

UiBuilder.Colors = Colors
UiBuilder.DefaultColors = DefaultColors
UiBuilder.Theme = T
UiBuilder.Templates = {}

function UiBuilder.create(class, properties, parent)

    local instance = Instance.new(class)

    for prop, value in properties or {} do

        if prop == "Parent" then
            continue
        end

        if type(value) == "table" and value.ThemeKey then

            instance:SetAttribute("Theme_" .. prop, value.ThemeKey)

            value = assert(Colors[value.ThemeKey], "Unknown theme color: " .. value.ThemeKey)

        end

        instance[prop] = value

    end

    instance.Parent = parent or (properties and properties.Parent)

    return instance

end

function UiBuilder.corner(parent, radius)

    return UiBuilder.create("UICorner", { CornerRadius = UDim.new(0, radius or 2) }, parent)

end

function UiBuilder.stroke(parent, color, thickness)

    return UiBuilder.create("UIStroke", { Color = color or (Colors.Outline and T.Outline), Thickness = thickness or 1 }, parent)

end

function UiBuilder.padding(parent, bottom, left, right, top)

    return UiBuilder.create("UIPadding", {
        PaddingBottom = UDim.new(0, bottom or 0),
        PaddingLeft = UDim.new(0, left or 0),
        PaddingRight = UDim.new(0, right or 0),
        PaddingTop = UDim.new(0, top or 0)
    }, parent)

end

function UiBuilder.layout(parent, spacing, direction, horizontalAlignment, verticalAlignment)

    return UiBuilder.create("UIListLayout", {
        Padding = UDim.new(0, spacing or 0),
        FillDirection = direction or Enum.FillDirection.Vertical,
        HorizontalAlignment = horizontalAlignment or Enum.HorizontalAlignment.Left,
        VerticalAlignment = verticalAlignment or Enum.VerticalAlignment.Top,
        SortOrder = Enum.SortOrder.LayoutOrder
    }, parent)

end

function UiBuilder.ApplyTheme(colors)

    assert(type(colors) == "table", "colors must be a table")

    for key, color in colors do

        if typeof(color) == "Color3" then

            Colors[key] = color

        end

    end

    if not UiBuilder.ScreenGui then
        return
    end

    for _, instance in UiBuilder.ScreenGui:GetDescendants() do

        for attribute, key in instance:GetAttributes() do

            local prop = attribute:match("^Theme_(.+)$")

            if prop and Colors[key] then

                instance[prop] = Colors[key]

            end

        end

    end

end

function UiBuilder.SetDefaultTheme(colors)

    assert(type(colors) == "table", "colors must be a table")

    DefaultColors = table.freeze(table.clone(colors))
    UiBuilder.DefaultColors = DefaultColors

    UiBuilder.ResetTheme()

end

function UiBuilder.ResetTheme()

    table.clear(Colors)
    UiBuilder.ApplyTheme(DefaultColors)

end

return UiBuilder
