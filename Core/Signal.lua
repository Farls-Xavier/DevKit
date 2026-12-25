local Signal = {}
Signal.__index = Signal

function Signal.new()
	local self = setmetatable({}, Signal)
	self._connections = {}
	return self
end

function Signal:Connect(fn)
	assert(type(fn) == "function", "Expected a callback function")

	local connections = self._connections
	local connection = { Connected = true, _callback = fn }

	function connection:Disconnect()
		if not self.Connected then
			return
		end

		self.Connected = false
		self._callback = nil
		table.remove(connections, table.find(connections, self))
		connections = nil
	end

	table.insert(connections, connection)
	return connection
end

function Signal:Fire(...)
	for _, connection in ipairs(table.clone(self._connections)) do
		if connection.Connected then
			task.spawn(connection._callback, ...)
		end
	end
end

return Signal