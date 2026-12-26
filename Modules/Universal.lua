local Universal = {}

function Universal.new(Loaded)

    local self = {}

    local Services = Loaded.Services
    local Settings = Loaded.Settings
    local Uibuilder = Loaded.Uibuilder
    local Theme = Uibuilder.Theme

    function self:Show()

        self.ScreenGui.Enabled = true

    end

    function self:Hide()

        self.ScreenGui.Enabled = false

    end

    function self:Unload()

        self.ScreenGui:Destroy()

    end

    return self

end

return Universal
