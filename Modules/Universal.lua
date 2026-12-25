local Universal = {}

function Universal.new(Loaded)

    local self = {}

    self.Library = Loaded.Library
    self.Settings = Loaded.Settings
    self.Services = Loaded.Services

    function self:Show()

    end

    function self:Hide()

    end

    function self:Unload()

    end

    return self

end

return Universal