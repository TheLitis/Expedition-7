--!strict

type Status = "Pending" | "Resolved" | "Rejected"

export type Promise<T> = {
	Then: <R>(self: Promise<T>, onResolved: ((T) -> R)?, onRejected: ((any) -> R)?) -> Promise<R>,
	Catch: (self: Promise<T>, onRejected: (any) -> T) -> Promise<T>,
	Timeout: (self: Promise<T>, seconds: number, reason: string?) -> Promise<T>,
}

local Promise = {}
Promise.__index = Promise

function Promise.new<T>(executor: (resolve: (T) -> (), reject: (any) -> ()) -> ()): Promise<T>
	local self = setmetatable({
		_status = "Pending" :: Status,
		_value = nil,
		_reason = nil,
		_resolveHandlers = {},
		_rejectHandlers = {},
	}, Promise)

	local function resolve(value: T)
		if self._status ~= "Pending" then
			return
		end
		self._status = "Resolved"
		self._value = value
		for _, handler in ipairs(self._resolveHandlers) do
			task.defer(handler, value)
		end
		table.clear(self._resolveHandlers)
		table.clear(self._rejectHandlers)
	end

	local function reject(reason: any)
		if self._status ~= "Pending" then
			return
		end
		self._status = "Rejected"
		self._reason = reason
		for _, handler in ipairs(self._rejectHandlers) do
			task.defer(handler, reason)
		end
		table.clear(self._resolveHandlers)
		table.clear(self._rejectHandlers)
	end

	local ok, err = pcall(executor, resolve, reject)
	if not ok then
		reject(err)
	end

	return self
end

function Promise.Resolve<T>(value: T): Promise<T>
	return Promise.new(function(resolve, _)
		resolve(value)
	end)
end

function Promise.Reject<T>(reason: any): Promise<T>
	return Promise.new(function(_, reject)
		reject(reason)
	end)
end

function Promise:Then<R>(onResolved: ((any) -> R)?, onRejected: ((any) -> R)?): Promise<R>
	return Promise.new(function(resolve, reject)
		local function resolveHandler(value: any)
			if onResolved then
				local ok, result = pcall(onResolved, value)
				if ok then
					resolve(result)
				else
					reject(result)
				end
			else
				resolve(value)
			end
		end

		local function rejectHandler(reason: any)
			if onRejected then
				local ok, result = pcall(onRejected, reason)
				if ok then
					resolve(result)
				else
					reject(result)
				end
			else
				reject(reason)
			end
		end

		if self._status == "Resolved" then
			resolveHandler(self._value)
		elseif self._status == "Rejected" then
			rejectHandler(self._reason)
		else
			table.insert(self._resolveHandlers, resolveHandler)
			table.insert(self._rejectHandlers, rejectHandler)
		end
	end)
end

function Promise:Catch(onRejected: (any) -> any): Promise<any>
	return self:Then(nil, onRejected)
end

function Promise:Timeout(seconds: number, reason: string?): Promise<any>
	return Promise.new(function(resolve, reject)
		local settled = false
		self:Then(function(result)
			if settled then
				return
			end
			settled = true
			resolve(result)
		end, function(err)
			if settled then
				return
			end
			settled = true
			reject(err)
		end)
		task.delay(seconds, function()
			if not settled then
				settled = true
				reject(reason or "Promise timeout")
			end
		end)
	end)
end

return Promise
