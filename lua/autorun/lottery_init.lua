-- lottery_init.lua
Lottery = Lottery or {}
LOTTERY = LOTTERY or {}
LOTTERY.Client = LOTTERY.Client or {}
LOTTERY.State = LOTTERY.State or {
    active_lotteries = {},
    scheduled_lotteries = {},
    global_stats = {
        total_lotteries = 0,
        total_prizes_awarded = 0,
        biggest_jackpot = 0,
        winners_today = 0
    }
}

-- Load files in the correct order
if SERVER then
    -- Load shared files first
    AddCSLuaFile("lottery/shared/sh_config.lua")
    AddCSLuaFile("lottery/shared/sh_lottery_types.lua")
    AddCSLuaFile("lottery/shared/sh_utils.lua")
    
    -- Load client files
    AddCSLuaFile("lottery/client/cl_lottery.lua")
    AddCSLuaFile("lottery/client/cl_ui.lua")
    AddCSLuaFile("lottery/client/cl_effects.lua")
    AddCSLuaFile("lottery/client/cl_leaderboard.lua")
    AddCSLuaFile("lottery/client/cl_calendar.lua")
    AddCSLuaFile("lottery/client/cl_3d_animation.lua")
    
    -- Load shared files on server
    include("lottery/shared/sh_config.lua")
    include("lottery/shared/sh_lottery_types.lua")
    include("lottery/shared/sh_utils.lua")
    
    -- Load server files
    include("lottery/server/sv_lottery.lua")
    include("lottery/server/sv_database.lua")
    include("lottery/server/sv_effects.lua")
    include("lottery/server/sv_admin.lua")
    
    -- Initialize the system with proper delays
    timer.Simple(1, function()
        if LOTTERY.Database then
            LOTTERY.Database:Initialize()
        end
    end)
    
    timer.Simple(2, function()
        if LOTTERY.Effects then
            LOTTERY.Effects:Initialize()
        end
    end)
    
    timer.Simple(3, function()
        if LOTTERY.Server then
            LOTTERY.Server:Initialize()
        end
    end)
    
    timer.Simple(4, function()
        if LOTTERY.Admin then
            LOTTERY.Admin:Initialize()
        end
    end)
end

if CLIENT then
    -- Load shared files on client
    include("lottery/shared/sh_config.lua")
    include("lottery/shared/sh_lottery_types.lua")
    include("lottery/shared/sh_utils.lua")
    
    -- Load client files
    include("lottery/client/cl_lottery.lua")
    include("lottery/client/cl_ui.lua")
    include("lottery/client/cl_effects.lua")
    include("lottery/client/cl_leaderboard.lua")
    include("lottery/client/cl_calendar.lua")
    include("lottery/client/cl_3d_animation.lua")
    
    -- Initialize UI with delay
    timer.Simple(1, function()
        if Lottery and Lottery.UI then
            Lottery.UI:Initialize()
        end
    end)
end