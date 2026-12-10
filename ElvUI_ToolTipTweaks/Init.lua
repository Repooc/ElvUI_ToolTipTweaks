local E, L = unpack(ElvUI)
local EP = E.Libs.EP
local TT = E.Tooltip

local AddOnName = ...

local TTT = E:NewModule(AddOnName, 'AceHook-3.0')

local function GetVersion()
	local version = C_AddOns.GetAddOnMetadata(AddOnName, 'Version') or ''
	if version == '' or version:find('project%-version') then
		local previousVersion = C_AddOns.GetAddOnMetadata(AddOnName, 'X-PreviousVersion') or '0.0.0'
		return previousVersion..'-git'
	end

	return (version:gsub('^v(%d)', '%1'))
end

TTT.Title = C_AddOns.GetAddOnMetadata(AddOnName, 'Title')
TTT.Version = GetVersion()
TTT.Options = {}

local function GetOptions()
	for _, func in pairs(TTT.Options) do
		func()
	end
end
local function ResetMovers(_, arg)
	local all = not arg or arg == ''

	if all or arg == 'TooltipMover' or arg == L["Tooltip"] then
		E.Libs.AceConfigRegistry:NotifyChange('ElvUI')
	end
end

local function Initialize()
	EP:RegisterPlugin(AddOnName, GetOptions, nil, TTT.Version)
	if not TT.Initialized then return end

	TTT:SecureHook(TT, 'GameTooltip_SetDefaultAnchor', TTT.GameTooltip_SetDefaultAnchor)
	TTT:SecureHook(E, 'ResetMovers', ResetMovers)
	TooltipMover:HookScript('OnDragStop', function() ResetMovers(nil, 'TooltipMover') end)
end
EP:HookInitialize(TTT, Initialize)
