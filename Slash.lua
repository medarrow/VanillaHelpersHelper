-- VanillaHelpersHelper slash commands: /vhh (alias /vanillahelpers). Plain Lua 5.0.

local Print, Call = VHH.Print, VHH.Call

local HELP = {
	"|cff66ccff/vhh|r opens the window. Commands (an optional unit token at the end, default player):",
	"  race <race> [male|female] [unit]  - Human Dwarf NightElf Gnome HighElf Orc Undead Tauren Troll Goblin",
	"  orb [unit]  - fake Orb: a random race of the other faction",
	"  trueorb on|off  - the real Orb of Deception shows a real character of that race in your gear",
	"  display <id|native|reset> [unit]  - native = your own form, no illusion or transformation",
	"  mount <id|reset> [unit]",
	"  item <slot> <itemID|link|hide|reset> [unit]  - slot: 1-19 or head, chest, mainhand...",
	"  reset [unit]  - display, mount and all items",
	"  info [unit]  - display, native and mount display IDs",
	"  keep on|off  - put your morph back after a relog or /reload",
	"  remap display <old[,old2...]> <new|reset>",
	"  remap mount <old[,old2...]> <new|reset>",
	"  remap item <slot> <old[,old2...]> <new|reset>",
	"  itemdisplay <itemID|link>",
	"  blip <unit> <texture|reset> [scale]",
	"  typeblip <type> <texture|reset> [scale]  - auctioneer banker flightmaster innkeeper repair trainer",
	"      vendor summoningunit summoningobject brainwashing mailbox",
	"  write <file> <text>, append <file> <text>, read <file>  - files in VanillaHelpersData",
	"  look [skin face hairstyle haircolor facialhair] [unit]  - exact look after a race morph (needs TrueMorph.dll;",
	"      - keeps that one, nothing clears); look ? lists how many of each the shown race has",
}

local function Tokens(msg)
	-- an item link has spaces in its name: keep only its "item:ID" part
	msg = string.gsub(msg, "|c%x+|H(item:%d+)[^|]*|h[^|]*|h|r", "%1")
	local t = {}
	for w in string.gfind(msg, "%S+") do table.insert(t, w) end
	return t
end

-- takes a trailing unit token off the list
local function PopUnit(t, minArgs)
	local last = t[table.getn(t)]
	if table.getn(t) > (minArgs or 0) and last and UnitExists(last) then
		table.remove(t)
		return string.lower(last)
	end
	return "player"
end

local function IDList(text)
	local list = {}
	for n in string.gfind(text or "", "%d+") do table.insert(list, tonumber(n)) end
	return list
end

local function OnOff(word, current)
	word = string.lower(word or "")
	if word == "on" or word == "1" then return true end
	if word == "off" or word == "0" then return false end
	return not current
end

local function Rest(msg, n)
	-- the text after the first n words, spaces kept
	local s = msg
	for _ = 1, n do s = string.gsub(s, "^%s*%S+", "", 1) end
	return string.gsub(s, "^%s+", "")
end

local commands = {}

function commands.race(t)
	local unit = PopUnit(t, 2)
	local race = VHH.FindRace(t[2])
	if not race then return Print("Unknown race. " .. HELP[2]) end
	local sex
	local g = string.lower(t[3] or "")
	if g == "male" or g == "m" then sex = 2 elseif g == "female" or g == "f" then sex = 3 end
	if VHH.SetRace(unit, race, sex) then Print(unit .. " looks like a " .. race.name .. " now.") end
end

function commands.orb(t)
	local unit = PopUnit(t, 1)
	local race = VHH.FakeOrb(unit)
	if race then Print(unit .. " looks like a " .. race.name .. " now.") end
end

function commands.trueorb(t)
	VHH.SetTrueOrb(OnOff(t[2], VHH_Char.trueOrb))
	Print("True Orb of Deception " .. (VHH_Char.trueOrb and "on." or "off."))
end

function commands.display(t)
	local unit = PopUnit(t, 2)
	local v = string.lower(t[2] or "")
	if v == "reset" then
		if VHH.SetDisplay(unit, nil) then Print(unit .. ": display reset.") end
	elseif v == "native" then
		if VHH.SetDisplay(unit, 0) then Print(unit .. ": own form.") end
	elseif tonumber(v) then
		if VHH.SetDisplay(unit, tonumber(v)) then Print(unit .. ": display " .. v .. ".") end
	else
		Print(HELP[5])
	end
end

function commands.mount(t)
	local unit = PopUnit(t, 2)
	local v = string.lower(t[2] or "")
	if v == "reset" then
		if VHH.SetMount(unit, nil) then Print(unit .. ": mount reset.") end
	elseif tonumber(v) then
		if VHH.SetMount(unit, tonumber(v)) then Print(unit .. ": mount display " .. v .. ".") end
	else
		Print(HELP[6])
	end
end

function commands.item(t)
	local unit = PopUnit(t, 3)
	local slot = VHH.FindSlot(t[2])
	local v = string.lower(t[3] or "")
	if not slot then return Print(HELP[7]) end
	local name = VHH.SlotName(slot)
	if v == "reset" then
		if VHH.SetItem(unit, slot, nil) then Print(unit .. ": " .. name .. " shows the real item.") end
	elseif v == "hide" then
		if VHH.SetItem(unit, slot, 0) then Print(unit .. ": " .. name .. " hidden.") end
	elseif VHH.ParseItemID(v) then
		local id = VHH.ParseItemID(v)
		if VHH.SetItem(unit, slot, id) then Print(unit .. ": " .. name .. " shows item " .. id .. ".") end
	else
		Print(HELP[7])
	end
end

function commands.reset(t)
	local unit = PopUnit(t, 1)
	VHH.ResetAll(unit)
	Print(unit .. ": morph reset.")
end

function commands.info(t)
	local unit = PopUnit(t, 1)
	local ok, d, n, m = Call("UnitDisplayInfo", unit)
	if ok then Print(unit .. ": display " .. tostring(d) .. ", native " .. tostring(n) .. ", mount " .. tostring(m)) end
end

function commands.keep(t)
	VHH_Char.keep = OnOff(t[2], VHH_Char.keep)
	Print("Keep morph after relog " .. (VHH_Char.keep and "on." or "off."))
end

function commands.remap(t)
	local kind = string.lower(t[2] or "")
	if kind == "display" or kind == "mount" then
		local olds = IDList(t[3])
		if table.getn(olds) == 0 then return Print(HELP[kind == "display" and 11 or 12]) end
		local new = tonumber(t[4])
		local ok
		if kind == "display" then
			ok = Call("RemapDisplayID", olds, new)
		else
			-- faction-indexed table; key 0 is the fallback for every faction
			ok = Call("RemapMountDisplayID", olds, new and { [0] = { new } } or nil)
		end
		if ok then Print("Remapped " .. kind .. " " .. t[3] .. " -> " .. (new and new or "reset")) end
	elseif kind == "item" then
		local slot = VHH.FindSlot(t[3])
		local olds = IDList(t[4])
		if not slot or table.getn(olds) == 0 then return Print(HELP[13]) end
		local new = VHH.ParseItemID(t[5])
		if Call("RemapVisibleItemID", olds, slot, new) then
			Print("Remapped " .. VHH.SlotName(slot) .. " items " .. t[4] .. " -> " .. (new and new or "reset"))
		end
	else
		Print(HELP[11]) Print(HELP[12]) Print(HELP[13])
	end
end

function commands.itemdisplay(t)
	local id = VHH.ParseItemID(t[2])
	if not id then return Print(HELP[14]) end
	local ok, d = Call("GetItemDisplayID", id)
	if ok then Print("Item " .. id .. " uses display " .. tostring(d) .. ".") end
end

function commands.blip(t)
	local unit, tex = t[2], t[3]
	if not unit then return Print(HELP[15]) end
	if not tex or string.lower(tex) == "reset" then tex = nil end
	if Call("SetUnitBlip", unit, tex, tonumber(t[4])) then Print(unit .. ": blip " .. (tex or "reset") .. ".") end
end

function commands.typeblip(t)
	local kind = VHH.BLIP_TYPES[string.lower(t[2] or "")]
	if not kind then Print(HELP[16]) return Print(HELP[17]) end
	local tex = t[3]
	if not tex or string.lower(tex) == "reset" then tex = nil end
	if Call("SetObjectTypeBlip", kind, tex, tonumber(t[4])) then Print(kind .. ": blip " .. (tex or "reset") .. ".") end
end

local function WriteCmd(mode)
	return function(t, msg)
		local file = t[2]
		if not file then return Print(HELP[18]) end
		if Call("WriteFile", file, mode, Rest(msg, 2)) then Print((mode == "w" and "Wrote " or "Appended to ") .. file .. ".") end
	end
end
commands.write = WriteCmd("w")
commands.append = WriteCmd("a")

function commands.read(t)
	if not t[2] then return Print(HELP[18]) end
	local ok, text = Call("ReadFile", t[2])
	if not ok then return end
	Print(t[2] .. ":")
	for line in string.gfind(text .. "\n", "([^\n]*)\n") do DEFAULT_CHAT_FRAME:AddMessage(line) end
end

-- Runs fn(race, sex, skin, face, hairStyle, hairColor, facialHair) once the unit's model has been rebuilt
-- (a morph frees it and the client builds the new one a few frames later); gives up after 3 seconds.
local waiter = CreateFrame("Frame")
waiter:Hide()
waiter:SetScript("OnUpdate", function()
	this.wait = this.wait - arg1
	this.skip = this.skip - 1
	local a, b, c, d, e, f, g = GetUnitCustomization(this.unit)
	if (a and this.skip <= 0) or this.wait <= 0 then
		this:Hide()
		this.fn(a, b, c, d, e, f, g)
	end
end)
local function AfterRebuild(unit, fn)
	waiter.unit, waiter.fn, waiter.wait, waiter.skip = unit, fn, 3, 3
	waiter:Show()
end

-- TrueMorph.dll: per-character look (skin, face, hair style, hair color, facial hair)
function commands.look(t)
	if type(SetUnitCustomization) ~= "function" then
		return Print("|cffff5555TrueMorph.dll isn't loaded (add it to dlls.txt).|r")
	end
	local unit = PopUnit(t, 1)
	if t[2] == "?" then
		return AfterRebuild(unit, function(race, sex)
			if not race then return Print("No model for " .. unit .. ".") end
			local sk, fa, hs, hc, fh = GetCustomizationCounts(race, sex)
			Print(unit .. " (race " .. race .. "): " .. tostring(sk) .. " skins, " .. tostring(fa) .. " faces, "
				.. tostring(hs) .. " hair styles, " .. tostring(hc) .. " hair colors, " .. tostring(fh) .. " facial hair")
		end)
	end
	local v = {}
	for i = 1, 5 do
		v[i] = tonumber(t[i + 1]) -- "-" or anything else keeps that one
	end
	if Call("SetUnitCustomization", unit, v[1], v[2], v[3], v[4], v[5]) then
		AfterRebuild(unit, function(_, _, sk, fa, hs, hc, fh)
			Print(unit .. " look: skin " .. tostring(sk) .. ", face " .. tostring(fa) .. ", hair " .. tostring(hs)
				.. ", color " .. tostring(hc) .. ", facial " .. tostring(fh))
		end)
	end
end

function commands.help()
	for _, line in ipairs(HELP) do DEFAULT_CHAT_FRAME:AddMessage(line) end
end

SLASH_VANILLAHELPERSHELPER1 = "/vhh"
SLASH_VANILLAHELPERSHELPER2 = "/vanillahelpers"
SlashCmdList["VANILLAHELPERSHELPER"] = function(msg)
	local t = Tokens(msg or "")
	local cmd = string.lower(t[1] or "")
	if cmd == "" then
		if VHH.ToggleGUI then VHH.ToggleGUI() end
	elseif commands[cmd] then
		commands[cmd](t, msg)
	else
		commands.help()
	end
	if VHH.RefreshGUI then VHH.RefreshGUI() end
end
