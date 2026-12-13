std = "lua51"
max_line_length = false
ignore = { "212/self", "212/event" }

globals = {
    "StjartgruppenDB",
    "SLASH_STJARTGRUPPEN1", "BINDING_HEADER_STJARTGRUPPEN", "_G", "SLASH_STJARTGRUPPEN2", "SlashCmdList",
    "SLASH_STJARTGRUPPENMARK1", "StjartgruppenBattleMarks",
}

read_globals = {
    "CreateFrame", "print", "GetTime", "IsInGuild", "IsInGroup", "UnitName",
    "C_ChatInfo", "C_AddOns", "C_Timer",
    "PlaySound", "PlaySoundFile", "SOUNDKIT",
    "UIParent", "UISpecialFrames", "tinsert", "wipe", "StopSound",
    "IsInRaid", "GetNumGroupMembers", "GetNumSubgroupMembers", "UnitExists", "UnitIsUnit",
    "UnitIsConnected", "UnitDistanceSquared", "issecretvalue",
    "C_RestrictedActions", "InCombatLockdown",
    "SecureHandlerWrapScript", "C_Texture", "CANCEL", "GetBindingKey", "Settings", "MinimalSliderWithSteppersMixin", "GetBindingAction", "GetBindingText", "SecureHandlerSetFrameRef", "GetCursorPosition", "UnitGUID", "SetOverrideBindingClick", "ClearOverrideBindings",
    "Ambiguate", "C_FriendList", "C_GuildInfo", "GetNumGuildMembers", "GetGuildRosterInfo", "time",
    "IsInInstance",
    -- BattleMarks.lua
    "TargetFrame", "C_NamePlate", "UnitIsPlayer", "GetNormalizedRealmName", "LE_PARTY_CATEGORY_INSTANCE",
    "strsplit", "strtrim", "format", "hooksecurefunc", "CompactUnitFrame_UpdateAll",
}
