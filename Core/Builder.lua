local UiBuilder = {}

UiBuilder.Templates = {}

function UiBuilder.create(class, properties, parent)

    local instance = Instance.new(class)

    for prop, value in properties or {} do

        if prop == "Parent" then
            continue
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

    return UiBuilder.create("UIStroke", { Color = color, Thickness = thickness or 1 }, parent)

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

return UiBuilder
