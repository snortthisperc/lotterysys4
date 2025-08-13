-- sh_utils.lua - Shared utility functions for the lottery system
LOTTERY = LOTTERY or {}
LOTTERY.Utils = LOTTERY.Utils or {}

-- Format money with DarkRP support
function LOTTERY.Utils.FormatMoney(amount)
    if DarkRP and DarkRP.formatMoney then
        return DarkRP.formatMoney(amount)
    else
        return "$" .. string.Comma(amount)
    end
end

-- Format time in a human-readable way
function LOTTERY.Utils.FormatTime(seconds)
    if not seconds or seconds < 0 then return "00:00" end
    
    local days = math.floor(seconds / 86400)
    seconds = seconds % 86400
    local hours = math.floor(seconds / 3600)
    seconds = seconds % 3600
    local minutes = math.floor(seconds / 60)
    seconds = math.floor(seconds % 60)
    
    if days > 0 then
        return string.format("%dd %02d:%02d:%02d", days, hours, minutes, seconds)
    elseif hours > 0 then
        return string.format("%02d:%02d:%02d", hours, minutes, seconds)
    else
        return string.format("%02d:%02d", minutes, seconds)
    end
end

-- Format date in a human-readable way
function LOTTERY.Utils.FormatDate(timestamp)
    return os.date("%Y-%m-%d %H:%M:%S", timestamp or os.time())
end

-- Check if a player is VIP
function LOTTERY.Utils.IsVIP(ply)
    if not IsValid(ply) or not LOTTERY.Config or not LOTTERY.Config.VIP_GROUPS then 
        return false 
    end
    
    for group, _ in pairs(LOTTERY.Config.VIP_GROUPS) do
        if ply:IsUserGroup(group) then
            return true
        end
    end
    return false
end

-- Get VIP info for a player
function LOTTERY.Utils.GetPlayerVIPInfo(ply)
    if not IsValid(ply) or not LOTTERY.Config or not LOTTERY.Config.VIP_GROUPS then 
        return {} 
    end
    
    for group, info in pairs(LOTTERY.Config.VIP_GROUPS) do
        if ply:IsUserGroup(group) then
            return info
        end
    end
    return {}
end

-- Safe table access with default value
function LOTTERY.Utils.GetTableValue(tbl, key, default)
    if not tbl then return default end
    return tbl[key] or default
end

-- Debug print function
function LOTTERY.Utils.DebugPrint(...)
    if LOTTERY.Config and LOTTERY.Config.DEBUG_MODE then
        print("[Lottery Debug]", ...)
    end
end

-- Client compatibility
if CLIENT then
    Lottery = Lottery or {}
    Lottery.Utils = LOTTERY.Utils
    
    -- Add utility functions to global Lottery table for easier access
    Lottery.FormatMoney = LOTTERY.Utils.FormatMoney
    Lottery.FormatTime = LOTTERY.Utils.FormatTime
    Lottery.FormatDate = LOTTERY.Utils.FormatDate
    Lottery.IsVIP = LOTTERY.Utils.IsVIP
    Lottery.GetPlayerVIPInfo = LOTTERY.Utils.GetPlayerVIPInfo
    
    print("[Lottery] Client: Utility functions loaded")
end

-- Add hook to notify when utils are loaded
hook.Run("LotteryUtilsLoaded", LOTTERY.Utils)
