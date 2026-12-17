-- VanillaHelpersHelper window (/vhh). Plain Lua 5.0 / 1.12 API.

local unit = "player"   -- the unit the window morphs: "player" or "target"
local sex               -- 2 / 3 chosen with the gender buttons; nil = the unit's own
local itemSlot = 5
local n = 0

local f = CreateFrame("Frame", "VHHFrame", UIParent)
f:SetWidth(340)
f:SetHeight(476)
f:SetPoint("CENTER", UIParent, "CENTER", 0, 40)
f:SetBackdrop({
	bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
	edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
	tile = true, tileSize = 32, edgeSize = 32,
	insets = { left = 11, right = 12, top = 12, bottom = 11 },
})
f:SetFrameStrata("DIALOG")
f:SetMovable(true)
f:SetClampedToScreen(true)
f:EnableMouse(true)
f:RegisterForDrag("LeftButton")
f:SetScript("OnDragStart", function() this:StartMoving() end)
f:SetScript("OnDragStop", function() this:StopMovingOrSizing() end)
f:Hide()
table.insert(UISpecialFrames, "VHHFrame")

local close = CreateFrame("Button", "VHHFrameClose", f, "UIPanelCloseButton")
close:SetPoint("TOPRIGHT", f, "TOPRIGHT", -6, -6)

local function Text(template, x, y, text)
	local fs = f:CreateFontString(nil, "ARTWORK", template)
	fs:SetPoint("TOPLEFT", f, "TOPLEFT", x, y)
	fs:SetText(text or "")
	return fs
end

local function Button(text, x, y, w, onClick, tip)
	n = n + 1
	local b = CreateFrame("Button", "VHHButton" .. n, f, "UIPanelButtonTemplate")
	b:SetPoint("TOPLEFT", f, "TOPLEFT", x, y)
	b:SetWidth(w)
	b:SetHeight(22)
	b:SetText(text)
	b:SetScript("OnClick", function()
		onClick(this)
		VHH.RefreshGUI()
	end)
	if tip then
		b:SetScript("OnEnter", function()
			GameTooltip:SetOwner(this, "ANCHOR_RIGHT")
			GameTooltip:SetText(text)
			GameTooltip:AddLine(tip, 1, 1, 1, 1)
			GameTooltip:Show()
		end)
		b:SetScript("OnLeave", function() GameTooltip:Hide() end)
	end
	return b
end

local function EditBox(x, y, w, onEnter)
	n = n + 1
	local e = CreateFrame("EditBox", "VHHEdit" .. n, f, "InputBoxTemplate")
	e:SetPoint("TOPLEFT", f, "TOPLEFT", x + 6, y)
	e:SetWidth(w)
	e:SetHeight(20)
	e:SetAutoFocus(false)
	e:SetScript("OnEnterPressed", function() onEnter(this) this:ClearFocus() VHH.RefreshGUI() end)
	e:SetScript("OnEscapePressed", function() this:ClearFocus() end)
	return e
end

local function Check(x, y, label, tip, onClick)
	n = n + 1
	local name = "VHHCheck" .. n
	local c = CreateFrame("CheckButton", name, f, "UICheckButtonTemplate")
	c:SetPoint("TOPLEFT", f, "TOPLEFT", x, y)
	c:SetWidth(24)
	c:SetHeight(24)
	getglobal(name .. "Text"):SetText(label)
	c:SetScript("OnClick", function() onClick(this:GetChecked() and true or false) VHH.RefreshGUI() end)
	c:SetScript("OnEnter", function()
		GameTooltip:SetOwner(this, "ANCHOR_RIGHT")
		GameTooltip:SetText(label)
		GameTooltip:AddLine(tip, 1, 1, 1, 1)
		GameTooltip:Show()
	end)
	c:SetScript("OnLeave", function() GameTooltip:Hide() end)
	return c
end

local function Selected(b, on)
	if on then b:LockHighlight() else b:UnlockHighlight() end
end

local function TargetOK()
	if unit == "target" and not UnitExists("target") then
		VHH.Print("No target.")
		return false
	end
	return true
end

-- title, unit and info --------------------------------------------------------------------------------------

Text("GameFontNormalLarge", 20, -18, "VanillaHelpers Helper")

Text("GameFontNormal", 20, -48, "Morph:")
local playerBtn = Button("Player", 80, -44, 70, function() unit = "player" end)
local targetBtn = Button("Target", 154, -44, 70, function() unit = "target" end,
	"Morph your target instead (a friendly player). Target morphs aren't saved.")
local info = Text("GameFontHighlightSmall", 20, -72)

-- races ---------------------------------------------------------------------------------------------------------

Text("GameFontNormal", 20, -96, "Race")
local maleBtn = Button("Male", 196, -92, 62, function() sex = sex ~= 2 and 2 or nil end,
	"Race buttons use this sex. Click again to go back to the character's own.")
local femaleBtn = Button("Female", 262, -92, 62, function() sex = sex ~= 3 and 3 or nil end,
	"Race buttons use this sex. Click again to go back to the character's own.")

local rows = { Alliance = 0, Horde = 0 }
for _, race in ipairs(VHH.RACES) do
	local r = race
	local x = r.side == "Alliance" and 16 or 172
	local y = -116 - rows[r.side] * 24
	rows[r.side] = rows[r.side] + 1
	Button(r.name, x, y, 152, function()
		if TargetOK() then VHH.SetRace(unit, r, sex) end
	end)
end

Button("Own form", 16, -242, 100, function()
	if TargetOK() then VHH.SetDisplay(unit, 0) end
end, "Your own race and look: drops illusions, transformations and shapeshift forms from how you look.")
Button("Fake Orb", 120, -242, 100, function()
	if TargetOK() then VHH.FakeOrb(unit) end
end, "Look like a random race of the other faction, in your own gear. Lasts until you reset it.")
Button("Reset look", 224, -242, 100, function()
	if TargetOK() then VHH.SetDisplay(unit, nil) end
end, "Back to the look the server gives (illusions and transformations come back).")

-- display and mount IDs ----------------------------------------------------------------------------------------

Text("GameFontNormal", 20, -278, "Display ID")
local displayEdit = EditBox(110, -274, 80, function(e)
	local id = tonumber(e:GetText())
	if id and TargetOK() then VHH.SetDisplay(unit, id) end
end)
Button("Apply", 204, -273, 60, function()
	local id = tonumber(displayEdit:GetText())
	if id and TargetOK() then VHH.SetDisplay(unit, id) end
end, "Any creature display ID (Enter also applies).")

Text("GameFontNormal", 20, -306, "Mount ID")
local mountEdit = EditBox(110, -302, 80, function(e)
	local id = tonumber(e:GetText())
	if id and TargetOK() then VHH.SetMount(unit, id) end
end)
Button("Apply", 204, -301, 60, function()
	local id = tonumber(mountEdit:GetText())
	if id and TargetOK() then VHH.SetMount(unit, id) end
end, "Mount display ID: shows while mounted.")
Button("Reset", 264, -301, 60, function()
	if TargetOK() then VHH.SetMount(unit, nil) end
end)

-- items ---------------------------------------------------------------------------------------------------------

Text("GameFontNormal", 20, -338, "Item")
local slotDrop = CreateFrame("Frame", "VHHSlotDropDown", f, "UIDropDownMenuTemplate")
slotDrop:SetPoint("TOPLEFT", f, "TOPLEFT", 46, -330)
UIDropDownMenu_SetWidth(90, slotDrop)
UIDropDownMenu_Initialize(slotDrop, function()
	for _, slot in ipairs(VHH.SLOTS) do
		if slot.visible then
			local info = {}
			info.text = slot.name
			info.value = slot.id
			info.checked = slot.id == itemSlot
			info.func = function()
				itemSlot = this.value
				UIDropDownMenu_SetSelectedValue(VHHSlotDropDown, this.value)
				UIDropDownMenu_SetText(VHH.SlotName(this.value), VHHSlotDropDown)
			end
			UIDropDownMenu_AddButton(info)
		end
	end
end)
UIDropDownMenu_SetSelectedValue(slotDrop, itemSlot)
UIDropDownMenu_SetText(VHH.SlotName(itemSlot), slotDrop)

local function ApplyItem(id)
	if id and TargetOK() then VHH.SetItem(unit, itemSlot, id) end
end
local itemEdit = EditBox(196, -334, 120, function(e) ApplyItem(VHH.ParseItemID(e:GetText())) end)
Button("Apply", 110, -360, 70, function() ApplyItem(VHH.ParseItemID(itemEdit:GetText())) end,
	"Show this item ID in the slot (an item link pasted into the box works too).")
Button("Hide", 182, -360, 70, function() ApplyItem(0) end, "Show nothing in the slot.")
Button("Real", 254, -360, 70, function()
	if TargetOK() then VHH.SetItem(unit, itemSlot, nil) end
end, "Show the item really worn in the slot.")

-- Shift-clicking an item while the item box has focus puts its ID in the box.
local origInsert = ChatFrameEditBox.Insert
local origIsVisible = ChatFrameEditBox.IsVisible
local function ItemBoxFocused() return f:IsVisible() and itemEdit.hasFocus end
itemEdit:SetScript("OnEditFocusGained", function() this.hasFocus = true end)
itemEdit:SetScript("OnEditFocusLost", function() this.hasFocus = false end)
ChatFrameEditBox.IsVisible = function(self)
	if ItemBoxFocused() then return 1 end
	return origIsVisible(self)
end
ChatFrameEditBox.Insert = function(self, text)
	if ItemBoxFocused() then
		local id = VHH.ParseItemID(text)
		if id then itemEdit:SetText(tostring(id)) end
		return
	end
	return origInsert(self, text)
end

-- options ---------------------------------------------------------------------------------------------------------

local orbCheck = Check(16, -394, "True Orb of Deception",
	"When you use the real Orb of Deception, you look like a real character of the race it picks, in your own gear, instead of a preset NPC.",
	function(on) VHH.SetTrueOrb(on) end)
local keepCheck = Check(16, -418, "Keep my morph after a relog or /reload",
	"Puts your race, mount and item morphs back when you log in or reload.",
	function(on) VHH_Char.keep = on end)

Button("Reset all", 224, -440, 100, function()
	if TargetOK() then VHH.ResetAll(unit) end
end, "Reset the look, the mount and every item slot.")

-- refresh ----------------------------------------------------------------------------------------------------------

function VHH.RefreshGUI()
	if not f:IsVisible() or not VHH_Char then return end
	Selected(playerBtn, unit == "player")
	Selected(targetBtn, unit == "target")
	Selected(maleBtn, sex == 2)
	Selected(femaleBtn, sex == 3)
	orbCheck:SetChecked(VHH_Char.trueOrb)
	keepCheck:SetChecked(VHH_Char.keep)
	if not VHH.Loaded() then
		info:SetText("|cffff5555VanillaHelpers.dll isn't loaded.|r")
	elseif not UnitExists(unit) then
		info:SetText("No " .. unit .. ".")
	else
		local ok, d, native, mount = pcall(UnitDisplayInfo, unit)
		if ok then
			local text = UnitName(unit) .. ": display " .. d .. ", native " .. native .. ", mount " .. mount
			if unit == "player" and VHH.OrbActive() then text = text .. "  |cff66ff66(true Orb)|r" end
			info:SetText(text)
		else
			info:SetText(tostring(d))
		end
	end
end

local elapsed = 0
f:SetScript("OnUpdate", function()
	elapsed = elapsed + arg1
	if elapsed > 0.5 then
		elapsed = 0
		VHH.RefreshGUI()
	end
end)
f:SetScript("OnShow", function() VHH.RefreshGUI() end)

function VHH.ToggleGUI()
	if f:IsVisible() then f:Hide() else f:Show() end
end
