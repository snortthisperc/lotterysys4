-- sh_lottery_types.lua - Defines all lottery types available in the system
LOTTERY = LOTTERY or {}

-- Define lottery types with comprehensive configuration
LOTTERY.Types = {
    ["quick"] = {
        name = "Quick Draw",
        duration = 300,
        interval = 900,
        entry_cost = 500,
        base_prize = 2500,
        min_players = 1, 
        max_entries_per_player = 3,
        color = Color(52, 152, 219),
        icon = "icon16/clock.png"
    },
    
    ["daily"] = {
        name = "Daily Lottery",
        duration = 3600,
        interval = 86400,
        entry_cost = 2000,
        base_prize = 15000,
        min_players = 1, 
        max_entries_per_player = 5,
        color = Color(46, 204, 113),
        icon = "icon16/calendar_view_day.png"
    }
}

-- Add helper function to get lottery type info
function LOTTERY.GetLotteryType(lottery_type)
    return LOTTERY.Types[lottery_type] or {}
end

-- Add helper function to get all lottery types
function LOTTERY.GetAllLotteryTypes()
    return table.Copy(LOTTERY.Types)
end

-- Debug print to confirm loading
if SERVER then
    print("[Lottery] Lottery types loaded: " .. table.Count(LOTTERY.Types))
end

-- Client compatibility
if CLIENT then
    -- Make sure Lottery.Types exists for the UI
    Lottery = Lottery or {}
    Lottery.Types = LOTTERY.Types
    
    -- Add helper functions to client namespace
    Lottery.GetLotteryType = LOTTERY.GetLotteryType
    Lottery.GetAllLotteryTypes = LOTTERY.GetAllLotteryTypes
    
    -- Print confirmation
    print("[Lottery] Client: Lottery types loaded: " .. table.Count(Lottery.Types))
end

-- Add hook to notify when types are loaded
hook.Run("LotteryTypesLoaded", LOTTERY.Types)
