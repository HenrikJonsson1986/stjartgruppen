-- Stjartgruppen: Battle Marks, marks for battlegrounds.
-- In a battleground raid only the leader and assistants may set real raid markers (the server
-- refuses everyone else). Battle Marks are Stjartgruppen's own marks instead, with their own
-- icons so they never look like raid markers: an icon drawn next to the player's nameplate, on
-- the target frame and on the raid frames, sent to everyone in the group who runs Stjartgruppen.
-- Players without it see nothing. The raid frames matter for friends, because friendly
-- nameplates can be forbidden to addons in instances.
--
-- Marks follow player names (UnitGUID is restricted for addons in PvP), so only players can
-- be marked. Each mark sits on one player at a time, and a player has one mark.
-- Marks are cleared on every loading screen (entering or leaving a battleground).
--
-- Use: /mark kill (or protect, healer, flag, danger, watch, or 1-6) marks your target; the
-- same mark again removes it. /mark clear, /mark reset, /mark list. Works in macros too.
-- The marker wheel (Marker.lua) shows these marks in battlegrounds and runs the same /mark
-- commands; it reads them from ns.battleMarks.
-- Key bindings: Options > Keybindings > AddOns > Stjartgruppen.
-- The icons are Media/mark-*.tga, painted with ComfyUI; see art-bible/MARKS.md.

local _, ns = ...

local PREFIX = "SGBATTLEMARKS" -- its own prefix, apart from Core.lua's version messages
local ICON_SIZE = 28
local RAID_ICON_SIZE = 18
local MEDIA = "Interface\\AddOns\\Stjartgruppen\\Media\\mark-"

-- The marks, numbered 1..6 (the number is what goes over the wire).
local MARKS = {
    { key = "kill", label = "Kill" },
    { key = "protect", label = "Protect" },
    { key = "healer", label = "Healer" },
    { key = "flag", label = "Flag carrier" },
    { key = "danger", label = "Danger" },
    { key = "watch", label = "Watch" },
}
local NUM_MARKS = #MARKS
local MARK_BY_NAME = {}
for i, mark in ipairs(MARKS) do
    mark.texture = MEDIA .. mark.key
    MARK_BY_NAME[mark.key] = i
    MARK_BY_NAME[tostring(i)] = i
end

local markOf = {}   -- full name ("Name-Realm") -> mark 1..NUM_MARKS
local plates = {}   -- nameplate unit token -> nameplate frame, while shown

local function Print(msg)
    ns.say(msg) -- Core.lua's prefixed chat line (Core.lua loads last, so look it up when used)
end

local function IconText(icon)
    return "|T" .. MARKS[icon].texture .. ":0|t " .. MARKS[icon].label
end

local function IsSecret(value)
    return issecretvalue and issecretvalue(value)
end

-- "Name-Realm" for a player unit, with this realm filled in when the game leaves it out, so the
-- same player gets the same key on every client. nil for non-players or hidden names.
local function FullName(unit)
    if not UnitExists(unit) or not UnitIsPlayer(unit) then
        return nil
    end
    local name, realm = UnitName(unit)
    if not name or IsSecret(name) or IsSecret(realm) then
        return nil
    end
    if not realm or realm == "" then
        realm = GetNormalizedRealmName()
    end
    if not realm or realm == "" then
        return name
    end
    return name .. "-" .. realm
end

-- Short name for chat: drop this realm, keep other realms.
local function ShortName(fullName)
    local name, realm = strsplit("-", fullName, 2)
    if realm and realm ~= GetNormalizedRealmName() then
        return fullName
    end
    return name
end

---------------------------------------------------------------- display

local function GetIcon(parent, key)
    local tex = parent[key]
    if not tex then
        tex = parent:CreateTexture(nil, "OVERLAY")
        tex:SetSize(ICON_SIZE, ICON_SIZE)
        tex:Hide()
        parent[key] = tex
    end
    return tex
end

local function ShowOn(tex, icon)
    if icon then
        tex:SetTexture(MARKS[icon].texture)
        tex:Show()
    else
        tex:Hide()
    end
end

-- Left of the nameplate, so it covers neither the name nor the debuff row above it.
-- Friendly nameplates in instances can be forbidden to addons; GetNamePlateForUnit then
-- returns nil and that player only shows the mark on the target frame.
local function UpdatePlate(unit)
    local plate = plates[unit]
    if not plate then
        return
    end
    local tex = plate.BattleMarksIcon
    if not tex then
        tex = GetIcon(plate, "BattleMarksIcon")
        tex:SetPoint("RIGHT", plate, "LEFT", -2, 0)
    end
    local name = FullName(unit)
    ShowOn(tex, name and markOf[name])
end

-- Just left of where Blizzard's own raid marker goes on the target frame, so a real raid
-- marker and a Battle Mark can both show without covering each other.
local targetIcon
local function UpdateTarget()
    if not targetIcon then
        if not TargetFrame then
            return
        end
        targetIcon = TargetFrame:CreateTexture(nil, "OVERLAY", nil, 7)
        targetIcon:SetSize(ICON_SIZE + 2, ICON_SIZE + 2)
        local content = TargetFrame.TargetFrameContent
        local blizzardIcon = content and content.TargetFrameContentContextual
            and content.TargetFrameContentContextual.RaidTargetIcon
        if blizzardIcon then
            targetIcon:SetPoint("RIGHT", blizzardIcon, "LEFT", -4, 0)
        else
            targetIcon:SetPoint("BOTTOM", TargetFrame, "TOP", 0, -8)
        end
    end
    local name = FullName("target")
    ShowOn(targetIcon, name and markOf[name])
end

-- Blizzard's raid and party frames (CompactUnitFrame), top right corner. Battleground teammates
-- are always in your raid, so this works for friends even where their nameplates are forbidden.
-- Nameplates use the same frame type; they are handled by UpdatePlate instead.
local unitFrames = setmetatable({}, { __mode = "k" })
local function UpdateUnitFrame(frame)
    if frame:IsForbidden() then
        return
    end
    local unit = frame.unit
    if type(unit) == "string" and unit:find("^nameplate") then
        return
    end
    unitFrames[frame] = true
    local tex = frame.BattleMarksIcon
    if not tex then
        if not unit then
            return
        end
        tex = GetIcon(frame, "BattleMarksIcon")
        tex:SetSize(RAID_ICON_SIZE, RAID_ICON_SIZE)
        tex:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -2, -2)
    end
    local name = unit and FullName(unit)
    ShowOn(tex, name and markOf[name])
end

local function UpdateUnitFrames()
    for frame in pairs(unitFrames) do
        UpdateUnitFrame(frame)
    end
end

local function UpdateAll()
    for unit in pairs(plates) do
        UpdatePlate(unit)
    end
    UpdateTarget()
    UpdateUnitFrames()
end

---------------------------------------------------------------- marks

-- Puts mark 1..NUM_MARKS on fullName, or removes fullName's mark when icon is 0.
local function SetMark(fullName, icon)
    if icon ~= 0 then
        for other, otherIcon in pairs(markOf) do
            if otherIcon == icon then
                markOf[other] = nil
            end
        end
    end
    markOf[fullName] = (icon ~= 0) and icon or nil
    UpdateAll()
end

local function ClearAll()
    wipe(markOf)
    UpdateAll()
end

local function Channel()
    if IsInGroup(LE_PARTY_CATEGORY_INSTANCE or 2) then
        return "INSTANCE_CHAT"
    elseif IsInRaid() then
        return "RAID"
    elseif IsInGroup() then
        return "PARTY"
    end
end

local function Send(msg)
    local channel = Channel()
    if channel then
        pcall(C_ChatInfo.SendAddonMessage, PREFIX, msg, channel)
    end
end

-- Mark your target with mark 1..NUM_MARKS (the same mark again removes it), or 0 to remove its mark.
local function MarkTarget(icon)
    local name = FullName("target")
    if not name then
        Print("target a player first (only players can be marked).")
        return
    end
    if icon ~= 0 and markOf[name] == icon then
        icon = 0
    end
    SetMark(name, icon)
    Send("S:" .. icon .. ":" .. name)
end

local function ResetAll()
    ClearAll()
    Send("R")
end

-- For the marker wheel: `marks` lists { key, label, texture } in order; the key is what /mark
-- takes. `clear` is the "remove the mark" entry (/mark clear) with its own icon.
ns.battleMarks = {
    marks = {},
    clear = { key = "clear", label = "Remove mark", texture = MEDIA .. "clear" },
}
for i, mark in ipairs(MARKS) do
    ns.battleMarks.marks[i] = { key = mark.key, label = mark.label, texture = mark.texture }
end

-- For Bindings.xml (binding code runs in the global environment).
StjartgruppenBattleMarks = { MarkTarget = MarkTarget, ResetAll = ResetAll }
for i, mark in ipairs(MARKS) do
    _G["BINDING_NAME_STJARTGRUPPEN_MARK_" .. i] = "Battle Mark on target: " .. mark.label
end
_G.BINDING_NAME_STJARTGRUPPEN_MARK_CLEAR = "Battle Marks: remove target's mark"
_G.BINDING_NAME_STJARTGRUPPEN_MARK_RESET = "Battle Marks: remove all marks"

---------------------------------------------------------------- messages

local function OnMessage(text, sender)
    if text == "R" then
        if next(markOf) then
            Print(ShortName(sender) .. " removed all marks.")
        end
        ClearAll()
        return
    end
    local kind, icon, name = strsplit(":", text, 3)
    icon = tonumber(icon)
    if kind ~= "S" or not icon or icon < 0 or icon > NUM_MARKS or not name or name == "" then
        return
    end
    icon = math.floor(icon)
    if markOf[name] == ((icon ~= 0) and icon or nil) then
        return -- nothing changes (our own message coming back, or a repeat)
    end
    SetMark(name, icon)
    if icon ~= 0 then
        Print(format("%s put %s on %s.", ShortName(sender), IconText(icon), ShortName(name)))
    end
end

---------------------------------------------------------------- slash command

local function ListMarks()
    if not next(markOf) then
        Print("no marks.")
        return
    end
    for i = 1, NUM_MARKS do
        for name, icon in pairs(markOf) do
            if icon == i then
                Print(IconText(icon) .. ": " .. ShortName(name))
            end
        end
    end
end

SLASH_STJARTGRUPPENMARK1 = "/mark"
SlashCmdList.STJARTGRUPPENMARK = function(input)
    local arg = strtrim(input or ""):lower()
    if MARK_BY_NAME[arg] then
        MarkTarget(MARK_BY_NAME[arg])
    elseif arg == "clear" or arg == "0" then
        MarkTarget(0)
    elseif arg == "reset" then
        ResetAll()
        Print("all marks removed.")
    elseif arg == "list" then
        ListMarks()
    else
        Print("/mark kill|protect|healer|flag|danger|watch (or 1-6) marks your target; the same mark again removes it.")
        Print("/mark clear removes your target's mark, /mark reset removes all marks, /mark list shows them.")
        Print("Macros work too: a macro with /mark kill marks your target.")
        Print("Only group members who run Stjartgruppen see these marks. In a battleground the marker wheel shows them too.")
    end
end

---------------------------------------------------------------- events

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:RegisterEvent("PLAYER_TARGET_CHANGED")
events:RegisterEvent("NAME_PLATE_UNIT_ADDED")
events:RegisterEvent("NAME_PLATE_UNIT_REMOVED")
events:RegisterEvent("CHAT_MSG_ADDON")
events:RegisterEvent("PLAYER_LOGIN")
events:RegisterEvent("GROUP_ROSTER_UPDATE")
events:SetScript("OnEvent", function(_, event, arg1, arg2, arg3, arg4)
    if event == "NAME_PLATE_UNIT_ADDED" then
        plates[arg1] = C_NamePlate.GetNamePlateForUnit(arg1)
        UpdatePlate(arg1)
    elseif event == "NAME_PLATE_UNIT_REMOVED" then
        local plate = plates[arg1]
        if plate and plate.BattleMarksIcon then
            plate.BattleMarksIcon:Hide()
        end
        plates[arg1] = nil
    elseif event == "PLAYER_TARGET_CHANGED" then
        UpdateTarget()
    elseif event == "CHAT_MSG_ADDON" then
        if arg1 ~= PREFIX or type(arg2) ~= "string" then
            return
        end
        if arg3 == "INSTANCE_CHAT" or arg3 == "RAID" or arg3 == "PARTY" then
            OnMessage(arg2, arg4 or "?")
        end
    elseif event == "GROUP_ROSTER_UPDATE" then
        -- A raid slot can get a new player without its frame changing unit; check once
        -- Blizzard has redrawn the frames.
        C_Timer.After(0, UpdateUnitFrames)
    elseif event == "PLAYER_LOGIN" then
        if CompactUnitFrame_UpdateAll then
            hooksecurefunc("CompactUnitFrame_UpdateAll", UpdateUnitFrame)
        end
    elseif event == "PLAYER_ENTERING_WORLD" then
        C_ChatInfo.RegisterAddonMessagePrefix(PREFIX)
        wipe(plates)
        ClearAll()
    end
end)
