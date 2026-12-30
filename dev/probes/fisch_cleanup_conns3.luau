local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[fclean3]", table.concat(parts, " "))
end

local rs = game:GetService("ReplicatedStorage")
local rc = require(rs.client.legacyControllers.ReelController)
local sig = rc.OnReelCreated
local dummy = sig._handlerListHead
if not dummy then
	log("no handlers")
	return
end
log("dummy fn source", tostring(debug.info(dummy._fn, "s")), "line", tostring(debug.info(dummy._fn, "l")))
-- Signal modules often use a dummy head node whose _next is the first real handler, or head is a real handler.
local prev = nil
local node = sig._handlerListHead
local removed = 0
while node do
	local nxt = node._next
	local fn = node._fn
	local src = type(fn) == "function" and debug.info(fn, "s") or "?"
	local isOurs = type(fn) == "function" and src == ""
	if isOurs then
		if prev == nil then
			-- keep dummy head if it points to next; if the head itself is a real handler swap to next
			sig._handlerListHead = nxt
		else
			prev._next = nxt
		end
		node.Connected = false
		removed += 1
		log("removed handler line", tostring(debug.info(fn, "l")))
	else
		prev = node
		log("kept handler", tostring(src), "line", tostring(type(fn) == "function" and debug.info(fn, "l") or "?"))
	end
	node = nxt
end
log("removed", removed)

-- verify
local n = 0
local cur = sig._handlerListHead
while cur do
	n += 1
	cur = cur._next
end
log("remaining nodes", n)
