-- sv_lottery.lua - Core lottery system functionality
LOTTERY.Server = LOTTERY.Server or {}

-- Register all network strings in one place
local function RegisterNetworkStrings()
    util.AddNetworkString("Lottery_RequestStatus")
    util.AddNetworkString("Lottery_UpdateStatus")
    util.AddNetworkString("Lottery_ShowNotification")
    util.AddNetworkString("Lottery_JoinLottery")
    util.AddNetworkString("Lottery_RequestLeaderboard")
    util.AddNetworkString("Lottery_SendLeaderboard")
    util.AddNetworkString("Lottery_Leaderboard_Info")
    util.AddNetworkString("Lottery_Leaderboard_Chunk")
    util.AddNetworkString("Lottery_RequestCalendar")
    util.AddNetworkString("Lottery_SendCalendar")
    util.AddNetworkString("lottery_request_initial_data")
    util.AddNetworkString("lottery_update_data")
    util.AddNetworkString("lottery_jackpot_update")
    util.AddNetworkString("lottery_next_draw_update")
    util.AddNetworkString("lottery_ticket_result")
    util.AddNetworkString("lottery_draw_result")
    util.AddNetworkString("lottery_player_stats")
    util.AddNetworkString("lottery_request_player_stats")
    util.AddNetworkString("lottery_join")
    util.AddNetworkString("lottery_toggle")
    util.AddNetworkString("lottery_create")
    util.AddNetworkString("lottery_request_history")
end

-- Enhanced lottery state
LOTTERY.State = {
    active_lotteries = {},
    scheduled_lotteries = {},
    global_stats = {
        total_lotteries = 0,
        total_prizes_awarded = 0,
        biggest_jackpot = 0,
        winners_today = 0
    }
}

-- Initialize enhanced lottery system
function LOTTERY.Server:Initialize()
    -- Register network strings
    RegisterNetworkStrings()
    
    -- Check if LOTTERY.Types is loaded
    if not LOTTERY.Types then
        print("[Lottery] ERROR: LOTTERY.Types not loaded! Retrying in 1 second...")
        timer.Simple(1, function()
            self:Initialize()
        end)
        return
    end
    
    print("[Lottery] Initializing with " .. table.Count(LOTTERY.Types) .. " lottery types...")
    
    self:LoadScheduledLotteries()
    self:StartLotteryScheduler()
    self:SetupNetworkHandlers()
    print("[Lottery] Enhanced system initialized!")
end

-- Load and schedule all lottery types
function LOTTERY.Server:LoadScheduledLotteries()
    if not LOTTERY.Types then
        print("[Lottery] ERROR: Cannot load scheduled lotteries - LOTTERY.Types is nil!")
        return
    end
    
    for type_id, config in pairs(LOTTERY.Types) do
        print("[Lottery] Scheduling lottery type: " .. type_id)
        self:ScheduleLottery(type_id, config.interval)
    end
end

-- Start lottery scheduler (checks every minute for maintenance)
function LOTTERY.Server:StartLotteryScheduler()
    timer.Create("LotteryScheduler", 60, 0, function()
        self:MaintenanceCheck()
    end)
end

-- Setup network handlers
function LOTTERY.Server:SetupNetworkHandlers()
    -- Handle request for lottery status
    net.Receive("Lottery_RequestStatus", function(len, ply)
        if not IsValid(ply) then return end
        
        -- Create simplified data to reduce network usage
        local simplified_active_lotteries = {}
        
        for lottery_type, lottery_data in pairs(LOTTERY.State.active_lotteries) do
            simplified_active_lotteries[lottery_type] = {
                start_time = lottery_data.start_time,
                end_time = lottery_data.end_time,
                prize_pool = lottery_data.prize_pool,
                enabled = lottery_data.enabled,
                participant_count = #(lottery_data.participants or {})
            }
        end
        
        -- Send the simplified data
        net.Start("Lottery_UpdateStatus")
        net.WriteTable(simplified_active_lotteries)
        net.WriteTable(LOTTERY.State.scheduled_lotteries)
        net.WriteTable(LOTTERY.State.global_stats)
        net.Send(ply)
    end)
    
    -- Handle request for history data
    net.Receive("lottery_request_history", function(len, ply)
        if not IsValid(ply) then return end
        
        if LOTTERY.Database then
            LOTTERY.Database:GetHistory(50, function(data)
                self:SendCompressedData("Lottery_SendHistory", data or {}, ply)
            end)
        else
            self:SendCompressedData("Lottery_SendHistory", {}, ply)
        end
    end)
    
    -- Handle lottery join
    net.Receive("lottery_join", function(len, ply)
        local lotteryType = net.ReadString()
        self:JoinLottery(ply, lotteryType)
    end)
    
    -- Handle lottery join (alternative network string)
    net.Receive("Lottery_JoinLottery", function(len, ply)
        local lotteryType = net.ReadString()
        self:JoinLottery(ply, lotteryType)
    end)
    
    -- Handle lottery toggle
    net.Receive("lottery_toggle", function(len, ply)
        if not IsValid(ply) or not LOTTERY.Admin:IsAdmin(ply) then return end
        
        local lottery_type = net.ReadString()
        local enabled = net.ReadBool()
        
        if LOTTERY.State.active_lotteries[lottery_type] then
            LOTTERY.State.active_lotteries[lottery_type].enabled = enabled
            self:UpdateAllClients()
            
            -- Log admin action
            LOTTERY.Admin:LogAction(ply, string.format("%s lottery %s", 
                enabled and "Enabled" or "Disabled", lottery_type))
        end
    end)
    
    -- Handle initial data request
    net.Receive("lottery_request_initial_data", function(len, ply)
        if not IsValid(ply) then return end
        
        -- Send initial lottery data to player
        net.Start("lottery_update_data")
        net.WriteTable({
            CurrentJackpot = LOTTERY.State.global_stats.biggest_jackpot or 0,
            NextDraw = next(LOTTERY.State.scheduled_lotteries or {}) and 
                      LOTTERY.State.scheduled_lotteries[next(LOTTERY.State.scheduled_lotteries)] or 0
        })
        net.Send(ply)
    end)
    
    -- Handle lottery creation
    net.Receive("lottery_create", function(len, ply)
        if not IsValid(ply) or not LOTTERY.Admin:IsAdmin(ply) then return end
        
        local lottery_type = net.ReadString()
        local name = net.ReadString()
        local duration = net.ReadUInt(32)
        local interval = net.ReadUInt(32)
        local cost = net.ReadUInt(32)
        local prize = net.ReadUInt(32)
        local min_players = net.ReadUInt(16) or 2
        local max_entries = net.ReadUInt(16) or 5
        local vip_only = net.ReadBool()
        local color = net.ReadColor()
        
        -- Check if lottery type already exists
        if LOTTERY.Types[lottery_type] then
            DarkRP.notify(ply, 1, 4, "Lottery type already exists: " .. lottery_type)
            return
        end
        
        -- Create new lottery type
        LOTTERY.Types[lottery_type] = {
            name = name,
            duration = duration,
            interval = interval,
            entry_cost = cost,
            base_prize = prize,
            min_players = min_players,
            max_entries_per_player = max_entries,
            vip_only = vip_only,
            color = color,
            icon = "icon16/money.png"
        }
        
        -- Schedule the new lottery
        self:ScheduleLottery(lottery_type, 60) -- Start in 60 seconds
        
        -- Log admin action
        LOTTERY.Admin:LogAction(ply, "Created new lottery type: " .. lottery_type)
        
        -- Notify player
        DarkRP.notify(ply, 0, 4, "Created new lottery: " .. name)
    end)
    
    -- Handle player stats request
    net.Receive("lottery_request_player_stats", function(len, ply)
        if not IsValid(ply) then return end
        
        -- Get player stats from database
        if LOTTERY.Database then
            LOTTERY.Database:GetPlayerStats(ply:SteamID(), function(stats)
                net.Start("lottery_player_stats")
                net.WriteTable(stats or {})
                net.Send(ply)
            end)
        else
            -- Send empty stats if no database
            net.Start("lottery_player_stats")
            net.WriteTable({})
            net.Send(ply)
        end
    end)
    
    -- Handle leaderboard request
    net.Receive("Lottery_RequestLeaderboard", function(len, ply)
        local board_type = net.ReadString()
        
        if LOTTERY.Database then
            LOTTERY.Database:GetLeaderboard(board_type, 100, function(data)
                self:SendLargeData("Lottery_Leaderboard", data or {}, ply)
            end)
        else
            self:SendLargeData("Lottery_Leaderboard", {}, ply)
        end
    end)
    
    -- Handle calendar request
    net.Receive("Lottery_RequestCalendar", function(len, ply)
        net.Start("Lottery_SendCalendar")
        net.WriteTable(LOTTERY.State.scheduled_lotteries)
        net.WriteTable(LOTTERY.State.active_lotteries)
        net.Send(ply)
    end)
end

-- Maintenance check to ensure all lotteries are properly scheduled
function LOTTERY.Server:MaintenanceCheck()
    if not LOTTERY.Types then return end
    
    for type_id, config in pairs(LOTTERY.Types) do
        -- Check if this lottery type is scheduled
        local is_scheduled = timer.Exists("LotteryStart_" .. type_id) or 
                           timer.Exists("LotteryNotify_" .. type_id) or
                           LOTTERY.State.active_lotteries[type_id]
        
        if not is_scheduled then
            print("[Lottery] Re-scheduling missing lottery: " .. type_id)
            self:ScheduleLottery(type_id, math.random(60, config.interval))
        end
    end
end

-- Schedule a specific lottery type
function LOTTERY.Server:ScheduleLottery(lottery_type, delay)
    if not LOTTERY.Types then
        print("[Lottery] ERROR: Cannot schedule lottery - LOTTERY.Types is nil!")
        return
    end
    
    local config = LOTTERY.Types[lottery_type]
    if not config then 
        print("[Lottery] ERROR: Unknown lottery type: " .. tostring(lottery_type))
        return 
    end
    
    -- Check VIP restrictions
    if config.vip_only then
        local vipCount = 0
        for _, ply in pairs(player.GetAll()) do
            if self:IsVIP(ply) then vipCount = vipCount + 1 end
        end
        if vipCount < config.min_players then
            -- Reschedule for later
            timer.Create("LotterySchedule_" .. lottery_type, delay + 1800, 1, function()
                self:ScheduleLottery(lottery_type, config.interval)
            end)
            return
        end
    end
    
    -- Clean up any existing timers
    timer.Remove("LotteryNotify_" .. lottery_type)
    timer.Remove("LotteryStart_" .. lottery_type)
    
    -- Schedule notification (5 minutes before)
    if delay > 300 then
        timer.Create("LotteryNotify_" .. lottery_type, delay - 300, 1, function()
            self:SendNotification("upcoming", {
                type = lottery_type,
                name = config.name,
                time_left = 300,
                icon = config.icon
            })
            if LOTTERY.Effects then
                LOTTERY.Effects:PlaySoundToAll("COUNTDOWN")
            end
        end)
    end
    
    -- Schedule lottery start
    timer.Create("LotteryStart_" .. lottery_type, delay, 1, function()
        self:StartLottery(lottery_type)
    end)
    
    LOTTERY.State.scheduled_lotteries[lottery_type] = CurTime() + delay
    print("[Lottery] Scheduled " .. config.name .. " to start in " .. math.floor(delay/60) .. " minutes")
end

-- Enhanced lottery start
function LOTTERY.Server:StartLottery(lottery_type)
    if not LOTTERY.Types then
        print("[Lottery] ERROR: Cannot start lottery - LOTTERY.Types is nil!")
        return
    end
    
    local config = LOTTERY.Types[lottery_type]
    if not config then 
        print("[Lottery] ERROR: Cannot start unknown lottery type: " .. tostring(lottery_type))
        return 
    end
    
    print("[Lottery] Starting lottery: " .. lottery_type)
    
    -- Ensure State and active_lotteries exist
    LOTTERY.State = LOTTERY.State or {}
    LOTTERY.State.active_lotteries = LOTTERY.State.active_lotteries or {}
    
    -- Check player requirements
    local eligible_players = self:GetEligiblePlayers(lottery_type)
    if #eligible_players < config.min_players then
        print("[Lottery] Not enough eligible players: " .. #eligible_players .. "/" .. config.min_players)
        self:SendNotification("cancelled", {
            type = lottery_type,
            reason = "Not enough eligible players (" .. #eligible_players .. "/" .. config.min_players .. ")"
        })
        self:ScheduleLottery(lottery_type, config.interval)
        return
    end
    
    -- Create lottery instance
    local lottery = {
        type = lottery_type,
        config = config,
        participants = {},
        entries = {},
        prize_pool = config.base_prize,
        start_time = CurTime(),
        end_time = CurTime() + config.duration,
        drawing = false,
        enabled = true
    }
    
    -- Store the lottery in the state
    LOTTERY.State.active_lotteries[lottery_type] = lottery
    
    -- Debug output
    print("[Lottery] Lottery added to active_lotteries. Count: " .. table.Count(LOTTERY.State.active_lotteries))
    
    self:SendNotification("started", {
        type = lottery_type,
        name = config.name,
        duration = config.duration,
        icon = config.icon
    })
    
    if LOTTERY.Effects then
        LOTTERY.Effects:PlaySoundToAll("NOTIFICATION")
        LOTTERY.Effects:LotteryStartEffects(lottery_type)
    end
    
    self:UpdateAllClients()
    
    print("[Lottery] Started " .. config.name .. " - Duration: " .. config.duration .. " seconds")
    
    -- Auto-draw when time expires
    timer.Create("LotteryAutoDraw_" .. lottery_type, config.duration, 1, function()
        self:DrawWinner(lottery_type)
    end)
    
    -- Return the lottery object for debugging
    return lottery
end

-- Enhanced join lottery with VIP benefits
function LOTTERY.Server:JoinLottery(ply, lottery_type)
    if not IsValid(ply) then return false end
    
    local lottery = LOTTERY.State.active_lotteries[lottery_type]
    if not lottery then 
        DarkRP.notify(ply, 1, 4, "This lottery is not currently active!")
        return false 
    end
    
    -- Check if lottery is enabled
    if lottery.enabled == false then
        DarkRP.notify(ply, 1, 4, "This lottery is currently disabled!")
        return false
    end
    
    local config = lottery.config
    
    -- Check VIP restrictions
    if config.vip_only and not self:IsVIP(ply) then
        DarkRP.notify(ply, 1, 4, "This is a VIP-only lottery!")
        return false
    end
    
    -- Check if player already has max entries
    local current_entries = lottery.entries[ply:SteamID()] or 0
    local vip_info = self:GetVIPInfo(ply)
    local max_entries = config.max_entries_per_player + (vip_info.bonus_entries or 0)
    
    if current_entries >= max_entries then
        DarkRP.notify(ply, 1, 4, "You have reached the maximum entries for this lottery!")
        return false
    end
    
    -- Calculate cost with VIP discount
    local cost = config.entry_cost
    if vip_info.cost_reduction then
        cost = math.ceil(cost * (1 - vip_info.cost_reduction))
    end
    
    if not ply:canAfford(cost) then
        DarkRP.notify(ply, 1, 4, "You can't afford the lottery entry fee of $" .. DarkRP.formatMoney(cost) .. "!")
        return false
    end
    
    -- Process entry
    ply:addMoney(-cost)
    
    if not table.HasValue(lottery.participants, ply) then
        table.insert(lottery.participants, ply)
    end
    
    lottery.entries[ply:SteamID()] = current_entries + 1
    lottery.prize_pool = lottery.prize_pool + (cost * 0.8) -- 80% goes to prize pool
    
    -- Update database
    if LOTTERY.Database then
        LOTTERY.Database:UpdateParticipation(ply, cost)
    end
    
    local entries_text = lottery.entries[ply:SteamID()] == 1 and "entry" or "entries"
    DarkRP.notify(ply, 0, 4, string.format("You now have %d %s in the %s! (Cost: $%s)", 
        lottery.entries[ply:SteamID()], entries_text, config.name, DarkRP.formatMoney(cost)))
    
    self:UpdateAllClients()
    
    print("[Lottery] " .. ply:Name() .. " joined " .. config.name .. " (Entry #" .. lottery.entries[ply:SteamID()] .. ")")
    return true
end

-- Enhanced winner drawing with weighted entries
function LOTTERY.Server:DrawWinner(lottery_type)
    local lottery = LOTTERY.State.active_lotteries[lottery_type]
    if not lottery then return end
    
    if #lottery.participants == 0 then
        self:SendNotification("no_participants", {type = lottery_type})
        self:EndLottery(lottery_type)
        return
    end
    
    lottery.drawing = true
    self:UpdateAllClients()
    
    print("[Lottery] Drawing winner for " .. lottery.config.name .. " with " .. #lottery.participants .. " participants")
    
    -- Create weighted participant list
    local weighted_participants = {}
    for _, ply in pairs(lottery.participants) do
        if IsValid(ply) then
            local entries = lottery.entries[ply:SteamID()] or 1
            for i = 1, entries do
                table.insert(weighted_participants, ply)
            end
        end
    end
    
    if #weighted_participants == 0 then
        self:SendNotification("invalid_participants", {type = lottery_type})
        self:EndLottery(lottery_type)
        return
    end
    
    -- Start 3D ball animation using LOTTERY.Effects
    if LOTTERY.Effects then
        LOTTERY.Effects:StartBallAnimation(lottery_type, lottery.participants)
    end
    
    if LOTTERY.Effects then
        LOTTERY.Effects:PlaySoundToAll("DRAWING")
    end
    
    -- Draw winner after animation
    timer.Create("LotteryDrawing_" .. lottery_type, 8, 1, function()
        local winner = table.Random(weighted_participants)
        self:AnnounceWinner(lottery_type, winner)
    end)
end

-- Enhanced winner announcement
function LOTTERY.Server:AnnounceWinner(lottery_type, winner)
    local lottery = LOTTERY.State.active_lotteries[lottery_type]
    if not lottery or not IsValid(winner) then
        self:EndLottery(lottery_type)
        return
    end
    
    local prize = lottery.prize_pool
    winner:addMoney(prize)

    LOTTERY.State.global_stats.winners_today = (LOTTERY.State.global_stats.winners_today or 0) + 1
    
    -- Update global stats
    LOTTERY.State.global_stats.total_lotteries = LOTTERY.State.global_stats.total_lotteries + 1
    LOTTERY.State.global_stats.total_prizes_awarded = LOTTERY.State.global_stats.total_prizes_awarded + prize
    if prize > LOTTERY.State.global_stats.biggest_jackpot then
        LOTTERY.State.global_stats.biggest_jackpot = prize
    end
    
    -- Save to database
    if LOTTERY.Database then
        LOTTERY.Database:SaveLotteryResult(
            lottery_type, 
            winner, 
            prize, 
            #lottery.participants,
            table.Count(lottery.entries)
        )
    end
    
    -- Use LOTTERY.Effects for visual effects
    if LOTTERY.Effects then
        LOTTERY.Effects:AnnounceWinner(lottery_type, winner, prize)
    end
    
    -- Notify all players
    for _, ply in pairs(player.GetAll()) do
        DarkRP.notify(ply, 0, 8, string.format("🎉 %s won the %s! Prize: $%s! 🎉", 
            winner:Name(), lottery.config.name, DarkRP.formatMoney(prize)))
    end
    
    print("[Lottery] WINNER: " .. winner:Name() .. " won " .. lottery.config.name .. " - Prize: $" .. DarkRP.formatMoney(prize))
    
    self:EndLottery(lottery_type)
end

-- Send notification to all players
function LOTTERY.Server:SendNotification(type, data)
    net.Start("Lottery_ShowNotification")
    net.WriteString(type)
    net.WriteTable(data)
    net.Broadcast()
end

-- VIP system functions
function LOTTERY.Server:IsVIP(ply)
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

function LOTTERY.Server:GetVIPInfo(ply)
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

function LOTTERY.Server:GetEligiblePlayers(lottery_type)
    if not LOTTERY.Types then return {} end
    
    local config = LOTTERY.Types[lottery_type]
    if not config then return {} end
    
    local eligible = {}
    
    -- In debug mode or if there are no players, return a non-empty array
    if (LOTTERY.Config and LOTTERY.Config.DEBUG_MODE) or #player.GetAll() == 0 then
        print("[Lottery] Debug mode: Returning fake eligible players")
        return {"player1", "player2", "player3"} -- Just return something non-empty
    end
    
    for _, ply in pairs(player.GetAll()) do
        if IsValid(ply) then
            if config.vip_only then
                if self:IsVIP(ply) then
                    table.insert(eligible, ply)
                end
            else
                table.insert(eligible, ply)
            end
        end
    end
    
    return eligible
end

-- End lottery
function LOTTERY.Server:EndLottery(lottery_type)
    LOTTERY.State.active_lotteries[lottery_type] = nil
    LOTTERY.State.scheduled_lotteries[lottery_type] = nil
    
    timer.Remove("LotteryAutoDraw_" .. lottery_type)
    timer.Remove("LotteryDrawing_" .. lottery_type)
    
    self:UpdateAllClients()
    
    -- Schedule next lottery of this type
    if LOTTERY.Types and LOTTERY.Types[lottery_type] then
        local config = LOTTERY.Types[lottery_type]
        self:ScheduleLottery(lottery_type, config.interval)
    end
    
    print("[Lottery] Ended lottery: " .. lottery_type)
end

-- Helper function to send compressed data
function LOTTERY.Server:SendCompressedData(netMessage, data, recipient)
    local compressed = util.Compress(util.TableToJSON(data))
    local len = #compressed
    
    net.Start(netMessage)
    net.WriteUInt(len, 32)
    net.WriteData(compressed, len)
    
    if recipient then
        net.Send(recipient)
    else
        net.Broadcast()
    end
end

-- Helper function to send large data in chunks
function LOTTERY.Server:SendLargeData(netMessage, data, recipient, chunkSize)
    chunkSize = chunkSize or 50 -- Default chunk size
    
    local chunks = {}
    local count = 0
    local currentChunk = {}
    
    -- Split data into chunks
    for k, v in pairs(data) do
        table.insert(currentChunk, v)
        count = count + 1
        
        if count >= chunkSize then
            table.insert(chunks, currentChunk)
            currentChunk = {}
            count = 0
        end
    end
    
    -- Add the last chunk if it has any items
    if count > 0 then
        table.insert(chunks, currentChunk)
    end
    
    -- Send total number of chunks first
    net.Start(netMessage .. "_Info")
    net.WriteUInt(#chunks, 16)
    if recipient then
        net.Send(recipient)
    else
        net.Broadcast()
    end
    
    -- Send each chunk
    for i, chunk in ipairs(chunks) do
        timer.Simple(i * 0.1, function() -- Delay between chunks
            if not IsValid(recipient) then return end
            
            net.Start(netMessage .. "_Chunk")
            net.WriteUInt(i, 16) -- Chunk index
            net.WriteTable(chunk)
            net.Send(recipient)
        end)
    end
end

-- Enhanced client updates
function LOTTERY.Server:UpdateAllClients()
    -- Ensure State exists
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
    
    -- Debug output
    print("[Lottery] Updating all clients with " .. table.Count(LOTTERY.State.active_lotteries) .. " active lotteries")
    
    -- Only send essential data to reduce network usage
    local simplified_active_lotteries = {}
    
    for lottery_type, lottery_data in pairs(LOTTERY.State.active_lotteries) do
        -- Create a simplified version with only essential data
        simplified_active_lotteries[lottery_type] = {
            start_time = lottery_data.start_time,
            end_time = lottery_data.end_time,
            prize_pool = lottery_data.prize_pool,
            enabled = lottery_data.enabled,
            participant_count = #(lottery_data.participants or {})
        }
    end
    
    -- Send the simplified data
    net.Start("Lottery_UpdateStatus")
    net.WriteTable(simplified_active_lotteries)
    net.WriteTable(LOTTERY.State.scheduled_lotteries or {})
    net.WriteTable(LOTTERY.State.global_stats or {})
    net.Broadcast()
    
    print("[Lottery] Client update sent successfully")
end

-- Daily stats reset timer
timer.Create("LotteryResetDailyStats", 60, 0, function()
    local currentTime = os.date("*t")
    if currentTime.hour == 0 and currentTime.min == 0 then
        LOTTERY.State.global_stats.winners_today = 0
    end
end)

-- Debug command for admins
concommand.Add("lottery_debug", function(ply, cmd, args)
    if not IsValid(ply) or ply:IsAdmin() then
        print("=== LOTTERY DEBUG INFO ===")
        print("LOTTERY.Types loaded: " .. tostring(LOTTERY.Types ~= nil))
        if LOTTERY.Types then
            print("Lottery types count: " .. table.Count(LOTTERY.Types))
            for k, v in pairs(LOTTERY.Types) do
                print("  - " .. k .. ": " .. v.name)
            end
        end
        print("Active lotteries: " .. table.Count(LOTTERY.State.active_lotteries))
        print("Scheduled lotteries: " .. table.Count(LOTTERY.State.scheduled_lotteries))
        print("========================")
    end
end)

-- Initialize with proper delay
hook.Add("Initialize", "LotteryEnhancedInit", function()
    timer.Simple(3, function() -- Wait for all files to load
        if LOTTERY.Server then
            LOTTERY.Server:Initialize()
        else
            print("[Lottery] ERROR: LOTTERY.Server not found!")
        end
    end)
end)
