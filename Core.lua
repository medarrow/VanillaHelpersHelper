-- VanillaHelpersHelper core: wrappers around the VanillaHelpers.dll Lua functions, the saved player morph,
-- and the true Orb of Deception. Plain Lua 5.0 / 1.12 API (SuperWoW's UnitBuff spell ID used if present).

local DEFAULTS = { keep = true, trueOrb = true, items = {} }

function VHH.Print(msg)
	DEFAULT_CHAT_FRAME:AddMessage("|cff66ccffVHH|r: " .. tostring(msg))
end
local Print = VHH.Print

function VHH.Loaded()
	return type(SetUnitDisplayID) == "function"
end

-- Calls a VanillaHelpers function, printing its error instead of raising it. Returns ok, results...
function VHH.Call(fname, ...)
	local f = getglobal(fname)
	if type(f) ~= "function" then
		Print("|cffff5555VanillaHelpers.dll isn't loaded (" .. fname .. " is missing).|r")
		return false
	end
	local ok, a, b, c = pcall(f, unpack(arg))
	if not ok then
		Print("|cffff5555" .. fname .. ": " .. tostring(a) .. "|r")
		return false
	end
	return true, a, b, c
end
local Call = VHH.Call

-- lookups ------------------------------------------------------------------------------------------------

local function squash(s) return string.lower(string.gsub(s or "", "[%s_%-']", "")) end

function VHH.FindRace(text)
	local s = squash(text)
	if s == "" then return end
	s = VHH.RACE_ALIASES[s] and squash(VHH.RACE_ALIASES[s]) or s
	for _, r in ipairs(VHH.RACES) do
		if squash(r.key) == s then return r end
	end
	for _, r in ipairs(VHH.RACES) do
		if string.find(squash(r.key), s, 1, true) == 1 then return r end
	end
end

function VHH.RaceByKey(key)
	for _, r in ipairs(VHH.RACES) do
		if r.key == key then return r end
	end
end

function VHH.FindSlot(text)
	local n = tonumber(text)
	if n and n >= 1 and n <= 19 then return n end
	local s = squash(text)
	if VHH.SLOT_ALIASES[s] then return VHH.SLOT_ALIASES[s] end
	for _, slot in ipairs(VHH.SLOTS) do
		if string.lower(slot.name) == s then return slot.id end
	end
end

function VHH.SlotName(id)
	for _, slot in ipairs(VHH.SLOTS) do
		if slot.id == id then return slot.name end
	end
	return tostring(id)
end

-- a number, or the ID in an item link / "item:1234" text
function VHH.ParseItemID(text)
	if not text then return end
	local _, _, id = string.find(text, "item:(%d+)")
	return tonumber(id or text)
end

-- sex for a unit: 2 male, 3 female (UnitSex; unknown counts as male)
function VHH.UnitSexOrMale(unit)
	return UnitSex and UnitSex(unit) == 3 and 3 or 2
end

local function IsPlayer(unit) return unit == "player" or UnitIsUnit(unit, "player") end

-- morphs (saved when the unit is the player) -------------------------------------------------------------

-- SetUnitDisplayID, except that 0 (native form) first drops the current override: a race morph also moves
-- the unit's native display, so 0 straight after one would keep the morphed race.
local function RawDisplay(unit, displayID)
	if displayID == 0 then pcall(SetUnitDisplayID, unit) end
	return pcall(SetUnitDisplayID, unit, displayID)
end

-- displayID: a number, 0 for the native form (drops illusions, transformations and shapeshifts), nil resets
function VHH.SetDisplay(unit, displayID)
	if displayID == 0 and VHH.Loaded() then pcall(SetUnitDisplayID, unit) end
	if not Call("SetUnitDisplayID", unit, displayID) then return false end
	if IsPlayer(unit) then VHH_Char.display = displayID end
	return true
end

function VHH.SetRace(unit, race, sex)
	sex = sex or VHH.UnitSexOrMale(unit)
	return VHH.SetDisplay(unit, sex == 3 and race.f or race.m)
end

function VHH.SetMount(unit, mountID)
	if not Call("SetUnitMountDisplayID", unit, mountID) then return false end
	if IsPlayer(unit) then VHH_Char.mount = mountID end
	return true
end

-- itemID: a number (0 hides the slot), nil puts the real item back
function VHH.SetItem(unit, slot, itemID)
	if not Call("SetUnitVisibleItemID", unit, slot, itemID) then return false end
	if IsPlayer(unit) then VHH_Char.items[slot] = itemID end
	return true
end

function VHH.ResetAll(unit)
	if type(SetUnitCustomization) == "function" then pcall(SetUnitCustomization, unit) end
	VHH.SetDisplay(unit, nil)
	VHH.SetMount(unit, nil)
	for slot = 1, 19 do
		Call("SetUnitVisibleItemID", unit, slot, nil)
		if IsPlayer(unit) then VHH_Char.items[slot] = nil end
	end
end

-- Fake Orb: a random race of the other faction, same sex.
function VHH.FakeOrb(unit)
	local side = UnitFactionGroup(unit) == "Horde" and "Alliance" or "Horde"
	local pool = {}
	for _, r in ipairs(VHH.RACES) do
		if r.side == side then table.insert(pool, r) end
	end
	local race = pool[math.random(table.getn(pool))]
	if VHH.SetRace(unit, race) then return race end
end

-- Re-applies the saved player morph (overrides live in memory only).
function VHH.ApplySaved()
	if not VHH.Loaded() then return end
	local c = VHH_Char
	if c.display then RawDisplay("player", c.display) end
	if c.mount then pcall(SetUnitMountDisplayID, "player", c.mount) end
	for slot, id in pairs(c.items) do
		pcall(SetUnitVisibleItemID, "player", slot, id)
	end
end

-- true Orb of Deception ------------------------------------------------------------------------------------
-- The real Orb shows an NPC of the other faction in preset clothes. With trueOrb on, that NPC is swapped for
-- the same race and sex as a real character: your own gear and your own customizations, read for that race.

local orbActive = false

-- true / false with SuperWoW (UnitBuff gives spell IDs), nil when it can't tell
local function HasOrbAura()
	local i = 1
	local sawID = false
	while true do
		local tex, _, spellID = UnitBuff("player", i)
		if not tex then break end
		if spellID then sawID = true end
		if spellID == VHH.ORB_SPELL then return true end
		i = i + 1
	end
	if sawID then return false end
end

local function EndOrb()
	orbActive = false
	RawDisplay("player", VHH_Char.display)
end

function VHH.OrbActive() return orbActive end

function VHH.CheckOrb()
	if not VHH.Loaded() or not VHH_Char then return end
	local has = HasOrbAura()
	if not VHH_Char.trueOrb then
		if orbActive then EndOrb() end
		return
	end
	if orbActive then
		if has == false then EndOrb() end
		return
	end
	if has == false then return end
	-- a saved display morph hides the server's display: drop it for a moment to read what the server sent
	if VHH_Char.display and has then pcall(SetUnitDisplayID, "player") end
	local ok, displayID = pcall(UnitDisplayInfo, "player")
	local orb = ok and VHH.ORB_DISPLAYS[displayID]
	if orb then
		local race = VHH.RaceByKey(orb[1])
		orbActive = true
		pcall(SetUnitDisplayID, "player", orb[2] == 3 and race.f or race.m)
	elseif VHH_Char.display and has then
		RawDisplay("player", VHH_Char.display)
	end
end

function VHH.SetTrueOrb(on)
	VHH_Char.trueOrb = on and true or false
	VHH.CheckOrb()
end

-- events -----------------------------------------------------------------------------------------------------

local events = CreateFrame("Frame")
events:RegisterEvent("VARIABLES_LOADED")
events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:RegisterEvent("UNIT_AURA")
events:RegisterEvent("UNIT_MODEL_CHANGED")
events:SetScript("OnEvent", function()
	if event == "VARIABLES_LOADED" then
		if type(VHH_Char) ~= "table" then VHH_Char = {} end
		for k, v in pairs(DEFAULTS) do
			if VHH_Char[k] == nil then VHH_Char[k] = type(v) == "table" and {} or v end
		end
		if not VHH.Loaded() then
			Print("VanillaHelpers.dll isn't loaded: morphs won't work. Add it to dlls.txt.")
		end
	elseif event == "PLAYER_ENTERING_WORLD" then
		-- VanillaHelpers forgets its overrides when the UI shuts down (logout, /reload): put the saved morph
		-- back, or with keep off, forget it so the Orb doesn't restore a stale one
		if not this.started then
			this.started = true
			if not VHH_Char.keep then
				VHH_Char.display, VHH_Char.mount, VHH_Char.items = nil, nil, {}
			end
		end
		VHH.ApplySaved()
		VHH.CheckOrb()
	elseif arg1 == "player" then
		VHH.CheckOrb()
	end
	if VHH.RefreshGUI then VHH.RefreshGUI() end
end)
