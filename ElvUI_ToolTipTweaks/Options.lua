local E, L, _, P = unpack(ElvUI)
local AddOnName = ...
local TTT = E:GetModule(AddOnName)
local TT = E.Tooltip
local ACH = E.Libs.ACH

local function PlacementDisabled()
	return not TT.Initialized or not E.db.tooltiptweaks.ttPlacement.enable
end

local function BagOffsetsDisabled()
	return PlacementDisabled() or E.db.tooltiptweaks.ttPlacement.ignoreBagFrame or TT.db.anchorToBags == 'DISABLED'
end

local function ChatOffsetsDisabled()
	return PlacementDisabled() or E.db.tooltiptweaks.ttPlacement.ignoreRightChatPanel or TT.db.anchorToBags == 'DISABLED' or E:HasMoverBeenMoved('TooltipMover')
end

-- Keep saved profiles compatible while presenting custom offsets as opt-in.
local function GetCustomOffsets(info)
	return not E.db.tooltiptweaks.ttPlacement[info[#info-1]].useDefault
end

local function SetCustomOffsets(info, value)
	E.db.tooltiptweaks.ttPlacement[info[#info-1]].useDefault = not value
end

local function ResetSettings()
	E.db.tooltiptweaks = E:CopyTable({}, P.tooltiptweaks)
	E.Libs.AceConfigRegistry:NotifyChange('ElvUI')
end

local function GetMainCategory()
	local rrp = E.Options.args.rrp
	if not rrp then
		rrp = ACH:Group('|cff00FF98Repooc Reforged|r |cffA330C9'..L["Plugins"]..'|r', nil, 6)
		E.Options.args.rrp = rrp
	end

	-- Share the legacy library's category without replacing other plugins or Help.
	if not rrp.args.help then
		local help = ACH:Group(L["Help"], nil, 99)
		rrp.args.help = help
		help.args.support = ACH:Group(L["Support"], nil, 1)
		help.args.support.inline = true
		local links = {
			{ 'curse', L["Addons on CurseForge"], 'https://legacy.curseforge.com/members/repooc/projects' },
			{ 'wago', L["Addons on Wago"], 'https://addons.wago.io/user/Repooc' },
			{ 'discord', L["Discord"], 'https://repoocreforged.dev/discord' }
		}
		for index, link in ipairs(links) do
			local url = link[3]
			help.args.support.args[link[1]] = ACH:Execute(link[2], nil, index, function() E:StaticPopup_Show('ELVUI_EDITBOX', nil, nil, url) end, nil, nil, 140)
		end

		local supporters = {
			'|cFF08E8DEBotanica|r',
			E:TextGradient('Eltreum', 0.50, 0.70, 1, 0.67, 0.95, 1),
			'Jiberish',
			E:TextGradient('Simpy but my name needs to be longer.', 0.18, 1.00, 0.49, 0.32, 0.85, 1.00, 0.55, 0.38, 0.85, 1.00, 0.55, 0.71, 1.00, 0.68, 0.32),
			'|cFFb8bb26Thurin|r',
			'Tsxy'
		}
		table.sort(supporters, function(a, b) return E:StripString(a) < E:StripString(b) end)
		help.args.supporters = ACH:Group(L["Supporters"], nil, 8)
		help.args.supporters.inline = true
		help.args.supporters.args.string = ACH:Description('|cff00FF98Repooc Reforged|r |cffA330C9'..L["Community"]..'|r|n'..table.concat(supporters, '|n'), 1, 'medium')
	end

	return rrp
end

local function optionsTable()
	--* Repooc Reforged Plugin section
	local rrp = GetMainCategory()

	--* Plugin Section
	local title = gsub(TTT.Title, "^.-|r%s", "")
	local ToolTipTweaks = ACH:Group(title, nil, 6, 'tab')
	rrp.args.ttt = ToolTipTweaks

	ToolTipTweaks.args.version = ACH:Header(title..' — |cff99ff33'..TTT.Version..'|r', 0)
	ToolTipTweaks.args.tooltipDisabled = ACH:Description(L["Enable ElvUI's tooltip module and reload your UI to use these settings. Help and download links remain available."], 1, 'medium', nil, nil, nil, nil, 'full', function() return TT.Initialized end)
	ToolTipTweaks.args.tooltipSettings = ACH:Execute(L["Open ElvUI Tooltip Settings"], L["Open ElvUI's tooltip settings to configure cursor anchoring, bag anchoring, and the health bar."], 2, function() E.Libs.AceConfigDialog:SelectGroup('ElvUI', 'tooltip') end, nil, nil, 240)
	ToolTipTweaks.args.resetSettings = ACH:Execute(L["Reset ToolTip Tweaks Settings"], L["Restore ToolTip Tweaks defaults for the current profile. ElvUI tooltip settings and mover positions are unchanged."], 3, ResetSettings, nil, L["Reset all ToolTip Tweaks settings in the current profile? This disables its customizations and restores default values."], 240)

	--* Tooltip Location Offsets Section
	local TTPlacement = ACH:Group(L["Tooltip Placement"], nil, 1, nil, function(info) return E.db.tooltiptweaks[info[#info-1]][info[#info]] end, function(info, value) E.db.tooltiptweaks[info[#info-1]][info[#info]] = value E.Libs.AceConfigRegistry:NotifyChange('ElvUI') end, function() return not TT.Initialized end)
	ToolTipTweaks.args.ttPlacement = TTPlacement

	TTPlacement.args.enable = ACH:Toggle(L["Enable"], L["Customize tooltip offsets for the mover, bags, and right chat panel. Cursor anchoring continues to use ElvUI settings."], 1)
	TTPlacement.args.spacer = ACH:Spacer(2, 'full')
	TTPlacement.args.ignoreBagFrame = ACH:Toggle(L["Ignore Bag Frame"], L["Skip the bag frame when choosing a tooltip anchor. The right chat panel or tooltip mover will be used instead."], 5, nil, nil, nil, nil, nil, PlacementDisabled)
	TTPlacement.args.ignoreRightChatPanel = ACH:Toggle(L["Ignore Right Chat Panel"], L["Skip the right chat panel when choosing a tooltip anchor. The tooltip mover will be used instead."], 6, nil, nil, nil, nil, nil, PlacementDisabled)
	TTPlacement.args.spacer2 = ACH:Spacer(10, 'full')

	--* General Section
	local General = ACH:Group(L["Tooltip Mover"], nil, 15, nil, function(info) return E.db.tooltiptweaks[info[#info-2]][info[#info-1]][info[#info]] end, function(info, value) E.db.tooltiptweaks[info[#info-2]][info[#info-1]][info[#info]] = value end, PlacementDisabled)
	TTPlacement.args.general = General
	General.args.useDefault = ACH:Toggle(L["Use Custom Offsets"], L["Enable custom X and Y offsets for this location. Disable to use the offsets configured under ElvUI > Tooltip. Custom offsets replace ElvUI offsets; they are not added to them."], 5, nil, nil, nil, GetCustomOffsets, SetCustomOffsets, PlacementDisabled)
	General.args.spacer = ACH:Spacer(10, 'full')
	General.args.xOffset = ACH:Range(L["X Offset"], nil, 11, { min = -250, max = 250, step = 1 }, nil, nil, nil, function() return PlacementDisabled() or E.db.tooltiptweaks.ttPlacement.general.useDefault end)
	General.args.yOffset = ACH:Range(L["Y Offset"], nil, 12, { min = -250, max = 250, step = 1 }, nil, nil, nil, function() return PlacementDisabled() or E.db.tooltiptweaks.ttPlacement.general.useDefault end)

	--* Bags Section
	local Bags = ACH:Group(L["Bags"], nil, 16, nil, function(info) return E.db.tooltiptweaks[info[#info-2]][info[#info-1]][info[#info]] end, function(info, value) E.db.tooltiptweaks[info[#info-2]][info[#info-1]][info[#info]] = value end, PlacementDisabled)
	TTPlacement.args.bags = Bags
	Bags.args.warning = ACH:Description(format('%s%s|r', '|cffFF3300', L["Bag offsets are inactive when Ignore Bag Frame is enabled or ElvUI Tooltip > Anchor to Bags is disabled."]), 1, 'medium', nil, nil, nil, nil, 'full', function() return PlacementDisabled() or not BagOffsetsDisabled() end)
	Bags.args.useDefault = ACH:Toggle(L["Use Custom Offsets"], L["Enable custom X and Y offsets for this location. Disable to use the offsets configured under ElvUI > Tooltip. Custom offsets replace ElvUI offsets; they are not added to them."], 5, nil, nil, nil, GetCustomOffsets, SetCustomOffsets, BagOffsetsDisabled)
	Bags.args.spacer = ACH:Spacer(10, 'full')
	Bags.args.xOffset = ACH:Range(L["X Offset"], nil, 11, { min = -250, max = 250, step = 1 }, nil, nil, nil, function() return BagOffsetsDisabled() or E.db.tooltiptweaks.ttPlacement.bags.useDefault end)
	Bags.args.yOffset = ACH:Range(L["Y Offset"], nil, 12, { min = -250, max = 250, step = 1 }, nil, nil, nil, function() return BagOffsetsDisabled() or E.db.tooltiptweaks.ttPlacement.bags.useDefault end)

	--* Right Chat Panel Section
	local RightChatPanel = ACH:Group(L["Right Chat Panel"], nil, 17, nil, function(info) return E.db.tooltiptweaks[info[#info-2]][info[#info-1]][info[#info]] end, function(info, value) E.db.tooltiptweaks[info[#info-2]][info[#info-1]][info[#info]] = value end, PlacementDisabled)
	TTPlacement.args.rightchatpanel = RightChatPanel
	RightChatPanel.args.warning = ACH:Description(format('%s%s|r', '|cffFF3300', L["Right chat panel offsets are inactive when the tooltip mover has been moved, Ignore Right Chat Panel is enabled, or ElvUI Tooltip > Anchor to Bags is disabled."]), 1, 'medium', nil, nil, nil, nil, 'full', function() return PlacementDisabled() or not ChatOffsetsDisabled() end)
	RightChatPanel.args.useDefault = ACH:Toggle(L["Use Custom Offsets"], L["Enable custom X and Y offsets for this location. Disable to use the offsets configured under ElvUI > Tooltip. Custom offsets replace ElvUI offsets; they are not added to them."], 5, nil, nil, nil, GetCustomOffsets, SetCustomOffsets, ChatOffsetsDisabled)
	RightChatPanel.args.spacer = ACH:Spacer(10, 'full')
	RightChatPanel.args.xOffset = ACH:Range(L["X Offset"], nil, 11, { min = -250, max = 250, step = 1 }, nil, nil, nil, function() return ChatOffsetsDisabled() or E.db.tooltiptweaks.ttPlacement.rightchatpanel.useDefault end)
	RightChatPanel.args.yOffset = ACH:Range(L["Y Offset"], nil, 12, { min = -250, max = 250, step = 1 }, nil, nil, nil, function() return ChatOffsetsDisabled() or E.db.tooltiptweaks.ttPlacement.rightchatpanel.useDefault end)

	--* Health Section
	local Health = ACH:Group(L["Health"], nil, 2, nil, function(info) return E.db.tooltiptweaks[info[#info-1]][info[#info]] end, function(info, value) E.db.tooltiptweaks[info[#info-1]][info[#info]] = value end, function(info) if not TT.Initialized then return true elseif info[#info] == 'healthBar' then return false elseif info[#info] ~= 'enable' then return not E.db.tooltiptweaks.healthBar.enable end end)
	ToolTipTweaks.args.healthBar = Health
	Health.args.enable = ACH:Toggle(L["Enable"], nil, 1)
	Health.args.spacer = ACH:Spacer(2, 'full')
	Health.args.spacing = ACH:Range(L["Spacing"], L["Adjust the gap between the tooltip and its health bar. Negative values reduce the gap; zero keeps ElvUI spacing; positive values increase it. The gap cannot go below zero. Applies when the health bar position is Top or Bottom."], 5, { min = -10, max = 10, step = 1 }, nil, nil, nil, function() return not TT.Initialized or not E.db.tooltiptweaks.healthBar.enable or TT.db.healthBar.statusPosition == 'DISABLED' end)

	--* Help Tab
	local Help = ACH:Group(L["Help"], nil, 99, nil, nil, nil, false)
	ToolTipTweaks.args.help = Help

	local Support = ACH:Group(L["Support"], nil, 1)
	Help.args.support = Support
	Support.inline = true
	Support.args.wago = ACH:Execute(L["Wago Page"], nil, 1, function() E:StaticPopup_Show('ELVUI_EDITBOX', nil, nil, 'https://addons.wago.io/addons/tooltip-tweaks-elvui-plugin') end, nil, nil, 140)
	Support.args.curse = ACH:Execute(L["CurseForge Page"], nil, 1, function() E:StaticPopup_Show('ELVUI_EDITBOX', nil, nil, 'https://www.curseforge.com/wow/addons/tooltip-tweaks-elvui-plugin') end, nil, nil, 140)
	Support.args.git = ACH:Execute(L["Ticket Tracker"], nil, 2, function() E:StaticPopup_Show('ELVUI_EDITBOX', nil, nil, 'https://github.com/Repooc/ElvUI_ToolTipTweaks/issues') end, nil, nil, 140)
	Support.args.discord = ACH:Execute(L["Discord"], nil, 3, function() E:StaticPopup_Show('ELVUI_EDITBOX', nil, nil, 'https://repoocreforged.dev/discord') end, nil, nil, 140)

	local Download = ACH:Group(L["Download"], nil, 2)
	Help.args.download = Download
	Download.inline = true
	Download.args.development = ACH:Execute(L["Development Version"], L["Link to the latest development version."], 1, function() E:StaticPopup_Show('ELVUI_EDITBOX', nil, nil, 'https://github.com/Repooc/ElvUI_ToolTipTweaks/archive/refs/heads/main.zip') end, nil, nil, 140)
end
tinsert(TTT.Options, optionsTable)
