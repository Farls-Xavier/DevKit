local Universal = {}

function Universal.new(Loaded)
    local self = {}

    self.Library = Loaded.Library
    self.Settings = Loaded.Settings
    self.Services = Loaded.Services or {}

    

    return self
end

return Universal