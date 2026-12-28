local _, Centered = ...
local censet = nil
local DEFAULT_WIDTH = 640
local DEFAULT_HEIGHT = 420
function Centered:ToggleSettings()
	if censet == nil then return end
	censet:Toggle()
end

local function GetCollapsed(key)
	if key == nil then return nil end
	if type(D4CEN) ~= "table" then return nil end
	if type(D4CEN["COLLAPSED"]) ~= "table" then return nil end
	return D4CEN["COLLAPSED"][key]
end

local function SetCollapsed(key, collapsed)
	if key == nil then return end
	if type(D4CEN) ~= "table" then return end
	if type(D4CEN["COLLAPSED"]) ~= "table" then D4CEN["COLLAPSED"] = {} end
	if collapsed then
		D4CEN["COLLAPSED"][key] = true
	else
		D4CEN["COLLAPSED"][key] = nil
	end
end

local function AddSlider(key, dbkey, default, vmin, vmax, step, decimals, func)
	censet:AddSlider({
		["label"] = "LID_" .. key,
		["search"] = key,
		["value"] = D4CENGetConfig(dbkey, default),
		["min"] = vmin,
		["max"] = vmax,
		["step"] = step,
		["decimals"] = decimals,
		["func"] = function(value)
			Centered:SV(D4CEN, dbkey, value)
			if func then func(value) end
		end
	})
end

function Centered:InitSettings()
	D4CEN = D4CEN or {}
	Centered:SetVersion()
	Centered:InitLanguage({
		["getDB"] = function() return D4CEN end,
		["key"] = "LANGUAGE"
	})
	Centered:InitAddonDesign({
		["getDB"] = function() return D4CEN end,
		["key"] = "DESIGN",
		["default"] = "modern"
	})
	D4CEN["WHATSNEW"] = D4CEN["WHATSNEW"] or {}
	Centered.WhatsNew = Centered:CreateUIWhatsNew({
		["name"] = "CenteredWhatsNew",
		["title"] = format("|T%s:16:16:0:0|t Centered v%s", Centered:GetAddonIcon(), Centered:GetVersion()),
		["db"] = D4CEN["WHATSNEW"],
		["since"] = "2026-12-28",
		["getSettings"] = function() return censet end
	})
	Centered:AddSlash("cen", Centered.ToggleSettings)
	Centered:AddSlash("centered", Centered.ToggleSettings)
	local savedWidth = Centered:GV(D4CEN, "WINDOWWIDTH", DEFAULT_WIDTH)
	if savedWidth < 560 then savedWidth = DEFAULT_WIDTH end
	censet = Centered:CreateUIWindow({
		["name"] = "CenteredSettings",
		["pTab"] = {"CENTER"},
		["width"] = savedWidth,
		["height"] = Centered:GV(D4CEN, "WINDOWHEIGHT", DEFAULT_HEIGHT),
		["minWidth"] = 560,
		["minHeight"] = 300,
		["navigation"] = "pages",
		["navWidth"] = 192,
		["design"] = Centered:GetDesign(),
		["onResize"] = function(width, height)
			Centered:SV(D4CEN, "WINDOWWIDTH", width)
			Centered:SV(D4CEN, "WINDOWHEIGHT", height)
		end,
		["getCollapsed"] = function(key) return GetCollapsed(key) end,
		["setCollapsed"] = function(key, collapsed) SetCollapsed(key, collapsed) end,
		["title"] = format("|T%s:16:16:0:0|t Centered v%s", Centered:GetAddonIcon(), Centered:GetVersion())
	})

	censet:SuspendLayout()
	censet:AddSearch()
	censet:AddDiscordFooter("https://discord.gg/Ja7AVgUUNb")
	censet:AddCategory({
		["label"] = "LID_UNITFRAMES",
		["key"] = "UNITFRAMES",
		["search"] = "UNITFRAMES",
		["level"] = 1,
		["navIcon"] = "Interface\\Icons\\Achievement_Character_Human_Male",
		["navSection"] = "LID_NAV_FRAMES"
	})
	AddSlider("PLAYERGAP", "playergap", -8, -480, 50, 1, 0, function() Centered:Update() end)
	AddSlider("PLAYERHEIGHT", "playerheight", 278, -450, 440, 1, 0, function() Centered:Update() end)

	censet:AddCategory({
		["label"] = "LID_WIDESCREEN",
		["key"] = "WIDESCREEN",
		["search"] = "WIDESCREEN",
		["level"] = 1,
		["navIcon"] = "Interface\\Icons\\INV_Misc_Spyglass_03",
		["navSection"] = "LID_NAV_DISPLAY"
	})
	AddSlider("PLAYERGAPWIDE", "playergap", -8, -2280, 1850, 1, 0, function() Centered:Update() end)

	censet:AddCategory({
		["label"] = "LID_GENERAL",
		["key"] = "GENERAL",
		["search"] = "GENERAL",
		["level"] = 1,
		["navIcon"] = "Interface\\Icons\\Trade_Engineering",
		["navSection"] = "LID_NAV_ADDON"
	})
	censet:AddAddonGeneralSettings({
		["getDB"] = function() return D4CEN end,
		["mmBtnName"] = "Centered",
		["mmBtnKey"] = "MMBTN",
		["mmBtnDefault"] = Centered:GetWoWBuild() ~= "RETAIL",
		["compKey"] = "ADDONCOMPARTMENT",
		["designAdded"] = "2026-12-28",
		["compAdded"] = "2026-12-28",
		["whatsNew"] = Centered.WhatsNew,
		["whatsNewAdded"] = "2026-12-28"
	})

	censet:ResumeLayout()
	Centered:CreateMinimapButton({
		["name"] = "Centered",
		["icon"] = Centered:GetAddonIcon(),
		["dbtab"] = D4CEN,
		["addoncompEnabled"] = Centered:GV(D4CEN, "ADDONCOMPARTMENT", true),
		["vTT"] = {{format("|T%s:16:16:0:0|t Centered", Centered:GetAddonIcon()), "v" .. Centered:GetVersion()}, {Centered:Trans("LID_LEFTCLICK"), Centered:Trans("LID_OPENSETTINGS")}, {Centered:Trans("LID_RIGHTCLICK"), Centered:Trans("LID_OPENSETTINGS")}, {Centered:Trans("LID_SHIFTRIGHTCLICK"), Centered:Trans("LID_HIDEMINIMAPBUTTON")}},
		["funcL"] = function() Centered:ToggleSettings() end,
		["funcR"] = function() Centered:ToggleSettings() end,
		["funcSR"] = function()
			Centered:SV(D4CEN, "MMBTN", false)
			Centered:MSG("Minimap Button is now hidden.")
			Centered:HideMMBtn("Centered")
			if censet then censet:SyncMMBtn("Centered", false) end
		end,
		["dbkey"] = "MMBTN"
	})
	if C_Timer and C_Timer.After then
		C_Timer.After(2, function()
			if not InCombatLockdown() and Centered.WhatsNew then Centered.WhatsNew:ShowIfNew() end
		end)
	elseif not InCombatLockdown() and Centered.WhatsNew then
		Centered.WhatsNew:ShowIfNew()
	end
end
