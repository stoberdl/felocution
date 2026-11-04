-- The minimap button, and the same controls in the Addon Compartment (the small
-- drawer on the minimap). Left click: cat on or off. Right click: girly mode.
-- Drag to move it around the minimap. Written with no library so there is
-- nothing extra to keep working on Forever.
local _, F = ...
if not CreateFrame then return end      -- loaded outside WoW (tests)

local ICON = "Interface\\Icons\\Ability_Druid_CatForm"
local button

local function refresh()
  if not button then return end
  local db = F.GetDB()
  local on = db and db.enabled
  button.icon:SetDesaturated(not on)
  if on and db.girly then
    button.icon:SetVertexColor(1, 0.65, 0.85)
  else
    button.icon:SetVertexColor(1, 1, 1)
  end
end
F.RefreshButton = refresh

local function showTooltip(owner)
  local db = F.GetDB()
  if not (db and GameTooltip) then return end
  GameTooltip:SetOwner(owner, "ANCHOR_LEFT")
  GameTooltip:AddLine("Felocution")
  GameTooltip:AddLine(db.enabled and "Cat speak: |cff7ee49aon|r" or "Cat speak: |cffff8a7aoff|r")
  GameTooltip:AddLine(db.girly and "Girly mode: |cffff9ad5on|r" or "Girly mode: off")
  GameTooltip:AddLine(" ")
  GameTooltip:AddLine("Left click: cat speak on or off", 0.8, 0.8, 0.8)
  GameTooltip:AddLine("Right click: girly mode on or off", 0.8, 0.8, 0.8)
  GameTooltip:AddLine("Drag: move this button", 0.8, 0.8, 0.8)
  GameTooltip:Show()
end

local function click(which)
  if which == "RightButton" then F.ToggleGirly() else F.ToggleEnabled() end
end

local function place()
  local db = F.GetDB()
  local rad = math.rad(db.button.angle)
  local r = (Minimap:GetWidth() / 2) + 5
  button:ClearAllPoints()
  button:SetPoint("CENTER", Minimap, "CENTER", math.cos(rad) * r, math.sin(rad) * r)
end

local function followCursor()
  local mx, my = Minimap:GetCenter()
  local scale = Minimap:GetEffectiveScale()
  local cx, cy = GetCursorPosition()
  F.GetDB().button.angle = math.deg(math.atan2(cy / scale - my, cx / scale - mx)) % 360
  place()
end

function F.BuildButton()
  if button or not Minimap then return end
  button = CreateFrame("Button", "FelocutionMinimapButton", Minimap)
  button:SetSize(31, 31)
  button:SetFrameStrata("MEDIUM")
  button:SetFrameLevel(8)
  button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  button:RegisterForDrag("LeftButton")
  button:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

  local bg = button:CreateTexture(nil, "BACKGROUND")
  bg:SetSize(24, 24)
  bg:SetPoint("CENTER")
  bg:SetTexture("Interface\\Minimap\\UI-Minimap-Background")

  local icon = button:CreateTexture(nil, "ARTWORK")
  icon:SetSize(18, 18)
  icon:SetPoint("CENTER")
  icon:SetTexture(ICON)
  icon:SetTexCoord(0.05, 0.95, 0.05, 0.95)
  button.icon = icon

  local ring = button:CreateTexture(nil, "OVERLAY")
  ring:SetSize(50, 50)
  ring:SetPoint("TOPLEFT")
  ring:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")

  button:SetScript("OnClick", function(self, which)
    click(which)
    showTooltip(self)
  end)
  button:SetScript("OnEnter", showTooltip)
  button:SetScript("OnLeave", function() GameTooltip:Hide() end)
  button:SetScript("OnDragStart", function(self)
    GameTooltip:Hide()
    self:SetScript("OnUpdate", followCursor)
  end)
  button:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)

  place()
  button:SetShown(not F.GetDB().button.hide)
  refresh()
end

function F.ToggleButton()
  local db = F.GetDB()
  db.button.hide = not db.button.hide
  if button then button:SetShown(not db.button.hide) end
  return not db.button.hide
end

-- Addon Compartment. The names are declared in the .toc.
function Felocution_OnCompartmentClick(_, which) click(which) end
function Felocution_OnCompartmentEnter(_, frame) if frame then showTooltip(frame) end end
function Felocution_OnCompartmentLeave() if GameTooltip then GameTooltip:Hide() end end
