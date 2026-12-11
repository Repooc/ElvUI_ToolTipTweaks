local E, L, V, P, G = unpack(ElvUI)
local AddOnName = ...
local TTT = E:GetModule(AddOnName)
local AB = E.ActionBars
local B = E.Bags
local TT = E.Tooltip

local InCombatLockdown = InCombatLockdown

function TTT:GameTooltip_SetDefaultAnchor(tt, parent)
	if not E.private.tooltip.enable or not TT.db.visibility or tt:IsForbidden() or not tt.GetAnchorType or tt:GetAnchorType() ~= 'ANCHOR_NONE' then
		return
	elseif (InCombatLockdown() and not TT:IsModKeyDown(TT.db.visibility.combatOverride)) or (not AB.KeyBinder.active and not TT:IsModKeyDown(TT.db.visibility.actionbars) and AB.handledbuttons[tt:GetOwner()]) then
		return
	end

	local db = E.db.tooltiptweaks
	if not db then return end

	local statusBar = (tt == _G.GameTooltip and _G.GameTooltipStatusBar) or tt.StatusBar
	local position = TT.db.healthBar.statusPosition
	if statusBar and db.healthBar.enable then
		local spacing = math.max(0, (E.Spacing * 3) + (db.healthBar.spacing or 0))

		-- ElvUI resets these points on every default-anchor call.
		if position == 'BOTTOM' then
			statusBar:ClearAllPoints()
			statusBar:Point('TOPLEFT', tt, 'BOTTOMLEFT', E.Border, -spacing)
			statusBar:Point('TOPRIGHT', tt, 'BOTTOMRIGHT', -E.Border, -spacing)
		elseif position == 'TOP' then
			statusBar:ClearAllPoints()
			statusBar:Point('BOTTOMLEFT', tt, 'TOPLEFT', E.Border, spacing)
			statusBar:Point('BOTTOMRIGHT', tt, 'TOPRIGHT', -E.Border, spacing)
		end
	end

	if not db.ttPlacement.enable then return end

	if parent and TT.db.cursorAnchor then
		return
	end

	local RightChatPanel = _G.RightChatPanel
	local TooltipMover = _G.TooltipMover
	local _, anchor = tt:GetPoint()

	if anchor == nil or anchor == B.BagFrame or anchor == RightChatPanel or anchor == TooltipMover or anchor == _G.GameTooltipDefaultContainer or anchor == _G.UIParent or anchor == E.UIParent then
		local placement = db.ttPlacement
		local offsets = placement.general
		local anchorFrame = TooltipMover
		local point = E:GetScreenQuadrant(TooltipMover)
		if point == 'LEFT' then
			point = 'BOTTOMLEFT'
		elseif point == 'RIGHT' or point == 'CENTER' then
			point = 'BOTTOMRIGHT'
		end
		local relativePoint = E.InversePoints[point]

		-- Follow ElvUI's bag/chat priority and anchor direction.
		local anchorBags = TT.db.anchorToBags
		if anchorBags ~= 'DISABLED' then
			if not placement.ignoreBagFrame and B.BagFrame and B.BagFrame:IsShown() then
				anchorFrame = B.BagFrame
				offsets = placement.bags
			elseif not placement.ignoreRightChatPanel and not E:HasMoverBeenMoved('TooltipMover') and RightChatPanel and RightChatPanel:GetAlpha() == 1 and RightChatPanel:IsShown() then
				anchorFrame = RightChatPanel
				offsets = placement.rightchatpanel
			end

			if anchorFrame ~= TooltipMover then
				point = E.InversePoints[anchorBags]
				relativePoint = anchorBags
			end
		end

		local xOffset = offsets.useCustomOffsets and offsets.xOffset or TT.db.xOffset
		local yOffset = offsets.useCustomOffsets and offsets.yOffset or TT.db.yOffset
		tt:ClearAllPoints()
		tt:Point(point, anchorFrame, relativePoint, xOffset, yOffset)
	end
end
