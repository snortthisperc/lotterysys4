-- sh_config.lua - Configuration for the lottery system
LOTTERY = LOTTERY or {}

-- Enhanced Configuration
LOTTERY.Config = {
    -- Database settings
    USE_MYSQL = false, -- Set to true to use MySQL instead of SQLite
    MYSQL_CONFIG = {
        hostname = "localhost",
        username = "root",
        password = "",
        database = "darkrp_lottery",
        port = 3306
    },
    
    -- VIP Settings
    VIP_GROUPS = {
        ["vip"] = {
            cost_reduction = 0.5, -- 50% off entry cost
            bonus_entries = 1,    -- Extra entry per lottery
            exclusive_access = false
        },
        ["premium"] = {
            cost_reduction = 0.3, -- 30% off entry cost
            bonus_entries = 2,    -- 2 extra entries
            exclusive_access = false
        },
        ["admin"] = {
            cost_reduction = 1.0, -- Free entry
            bonus_entries = 0,
            exclusive_access = true -- Access to admin lotteries
        }
    },
    
    -- Sound settings
    SOUNDS = {
        NOTIFICATION = "lottery/notification.wav",
        DRAWING = "lottery/drawing.wav",
        WINNER = "lottery/winner.wav",
        COUNTDOWN = "lottery/countdown.wav"
    },
    
    -- UI Settings
    UI = {
        ENABLE_3D_BALLS = true,
        ANIMATION_SPEED = 1.0,
        PARTICLE_QUALITY = 1.0, -- 0.5 for low, 1.0 for normal, 2.0 for high
        SHOW_STATISTICS = true
    },
    
    -- Colors (expanded)
    COLORS = {
        PRIMARY = Color(52, 152, 219),
        SUCCESS = Color(46, 204, 113),
        WARNING = Color(241, 196, 15),
        DANGER = Color(231, 76, 60),
        DARK = Color(44, 62, 80),
        LIGHT = Color(236, 240, 241),
        GOLD = Color(255, 215, 0),
        SILVER = Color(192, 192, 192),
        BRONZE = Color(205, 127, 50),
        VIP = Color(138, 43, 226)
    },
    
    -- Logging settings
    LOG_ADMIN_ACTIONS = true,
    LOG_ADMIN_ACTIONS_TO_DB = true,
    LOG_PLAYER_ACTIONS = true,
    
    -- System settings
    AUTO_RESTART_ON_ERROR = true,
    MAINTENANCE_CHECK_INTERVAL = 60, -- seconds
    
    -- Prize settings
    PRIZE_POOL_CONTRIBUTION = 0.8, -- 80% of entry costs go to prize pool
    
    -- Debug settings
    DEBUG_MODE = false
}

-- Helper functions
function LOTTERY.IsVIPGroup(group)
    return LOTTERY.Config.VIP_GROUPS[group] ~= nil
end

function LOTTERY.GetVIPInfo(group)
    return LOTTERY.Config.VIP_GROUPS[group] or {}
end

function LOTTERY.GetColor(color_name)
    return LOTTERY.Config.COLORS[color_name] or Color(255, 255, 255)
end

-- Network strings (expanded)
if SERVER then
    local networkStrings = {
        -- Status and notifications
        "Lottery_RequestStatus", "Lottery_UpdateStatus", "Lottery_ShowNotification",
        
        -- Lottery actions
        "Lottery_JoinLottery", "Lottery_StartDrawing", "Lottery_Winner",
        
        -- Visual effects
        "Lottery_SpawnConfetti", "Lottery_PlaySound", "Lottery_UpdateBalls", "Lottery_WinnerEffect",
        
        -- Data requests
        "Lottery_RequestHistory", "Lottery_SendHistory", 
        "Lottery_RequestLeaderboard", "Lottery_SendLeaderboard", "Lottery_Leaderboard_Info", "Lottery_Leaderboard_Chunk",
        "Lottery_RequestCalendar", "Lottery_SendCalendar",
        
        -- Admin panel
        "Lottery_AdminPanel", "Lottery_AdminAction", "Lottery_AdminData",
        
        -- Legacy/compatibility
        "lottery_admin_action", "lottery_request_initial_data", "lottery_update_data",
        "lottery_jackpot_update", "lottery_next_draw_update", "lottery_ticket_result",
        "lottery_draw_result", "lottery_player_stats", "lottery_request_player_stats",
        "lottery_join", "lottery_toggle", "lottery_create", "lottery_request_history"
    }
    
    for _, str in pairs(networkStrings) do
        util.AddNetworkString(str)
    end
    
    print("[Lottery] Registered " .. #networkStrings .. " network strings")
end

-- Client compatibility
if CLIENT then
    Lottery = Lottery or {}
    Lottery.Config = LOTTERY.Config
    
    -- Add helper functions to client namespace
    Lottery.IsVIPGroup = LOTTERY.IsVIPGroup
    Lottery.GetVIPInfo = LOTTERY.GetVIPInfo
    Lottery.GetColor = LOTTERY.GetColor
    
    print("[Lottery] Client: Configuration loaded")
end

-- Add hook to notify when config is loaded
hook.Run("LotteryConfigLoaded", LOTTERY.Config)
