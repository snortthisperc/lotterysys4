-- sv_admin.lua - Admin commands and management for the lottery system
LOTTERY.Admin = LOTTERY.Admin or {}
LOTTERY = LOTTERY or {}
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


-- Admin commands and management
function LOTTERY.Admin:Initialize()
    self:CreateCommands()
    self:SetupNetworking()
    print("[Lottery] Admin system initialized!")
end

-- Create admin console commands
function LOTTERY.Admin:CreateCommands()
    -- Start a specific lottery type
    concommand.Add("lottery_start", function(ply, cmd, args)
        if not self:IsAdmin(ply) then return end
        
        local lottery_type = args[1]
        if not lottery_type then
            self:SendMessage(ply, "Usage: lottery_start <type>")
            self:SendMessage(ply, "Available types: " .. table.concat(table.GetKeys(LOTTERY.Types or {}), ", "))
            return
        end
        
        if not LOTTERY.Types or not LOTTERY.Types[lottery_type] then
            self:SendMessage(ply, "Invalid lottery type: " .. lottery_type)
            return
        end
        
        if LOTTERY.State.active_lotteries[lottery_type] then
            self:SendMessage(ply, "Lottery " .. lottery_type .. " is already active!")
            return
        end
        
        LOTTERY.Server:StartLottery(lottery_type)
        self:SendMessage(ply, "Started lottery: " .. LOTTERY.Types[lottery_type].name)
        
        -- Log admin action
        self:LogAction(ply, "Started lottery: " .. lottery_type)
    end)
    
    -- Stop a specific lottery
    concommand.Add("lottery_stop", function(ply, cmd, args)
        if not self:IsAdmin(ply) then return end
        
        local lottery_type = args[1]
        if not lottery_type then
            self:SendMessage(ply, "Usage: lottery_stop <type>")
            return
        end
        
        if not LOTTERY.State.active_lotteries[lottery_type] then
            self:SendMessage(ply, "Lottery " .. lottery_type .. " is not active!")
            return
        end
        
        LOTTERY.Server:EndLottery(lottery_type)
        self:SendMessage(ply, "Stopped lottery: " .. lottery_type)
        
        -- Log admin action
        self:LogAction(ply, "Stopped lottery: " .. lottery_type)
    end)
    
    -- Force draw winner for active lottery
    concommand.Add("lottery_draw", function(ply, cmd, args)
        if not self:IsAdmin(ply) then return end
        
        local lottery_type = args[1]
        if not lottery_type then
            self:SendMessage(ply, "Usage: lottery_draw <type>")
            return
        end
        
        if not LOTTERY.State.active_lotteries[lottery_type] then
            self:SendMessage(ply, "Lottery " .. lottery_type .. " is not active!")
            return
        end
        
        LOTTERY.Server:DrawWinner(lottery_type)
        self:SendMessage(ply, "Drawing winner for: " .. lottery_type)
        
        -- Log admin action
        self:LogAction(ply, "Force drew winner for: " .. lottery_type)
    end)
    
    -- List all active lotteries
    concommand.Add("lottery_list", function(ply, cmd, args)
        if not self:IsAdmin(ply) then return end
        
        self:SendMessage(ply, "=== ACTIVE LOTTERIES ===")
        local count = 0
        for lottery_type, lottery in pairs(LOTTERY.State.active_lotteries) do
            count = count + 1
            local time_left = math.max(0, lottery.end_time - CurTime())
            local participants = #lottery.participants
            
            self:SendMessage(ply, string.format("%s: %d participants, %d seconds left", 
                lottery_type, participants, math.floor(time_left)))
        end
        
        if count == 0 then
            self:SendMessage(ply, "No active lotteries")
        end
        
        self:SendMessage(ply, "=== SCHEDULED LOTTERIES ===")
        count = 0
        for lottery_type, start_time in pairs(LOTTERY.State.scheduled_lotteries) do
            count = count + 1
            local time_until = math.max(0, start_time - CurTime())
            
            self:SendMessage(ply, string.format("%s: starts in %d seconds", 
                lottery_type, math.floor(time_until)))
        end
        
        if count == 0 then
            self:SendMessage(ply, "No scheduled lotteries")
        end
    end)
    
    -- Add player to lottery (admin override)
    concommand.Add("lottery_add_player", function(ply, cmd, args)
        if not self:IsAdmin(ply) then return end
        
        local target_name = args[1]
        local lottery_type = args[2]
        
        if not target_name or not lottery_type then
            self:SendMessage(ply, "Usage: lottery_add_player <player> <lottery_type>")
            return
        end
        
        local target = self:FindPlayer(target_name)
        if not target then
            self:SendMessage(ply, "Player not found: " .. target_name)
            return
        end
        
        if not LOTTERY.State.active_lotteries[lottery_type] then
            self:SendMessage(ply, "Lottery not active: " .. lottery_type)
            return
        end
        
        -- Force add player without cost
        local lottery = LOTTERY.State.active_lotteries[lottery_type]
        if not table.HasValue(lottery.participants, target) then
            table.insert(lottery.participants, target)
        end
        
        local current_entries = lottery.entries[target:SteamID()] or 0
        lottery.entries[target:SteamID()] = current_entries + 1
        
        LOTTERY.Server:UpdateAllClients()
        
        self:SendMessage(ply, string.format("Added %s to %s lottery", target:Name(), lottery_type))
        DarkRP.notify(target, 0, 4, "An admin added you to the " .. lottery_type .. " lottery!")
        
        -- Log admin action
        self:LogAction(ply, string.format("Added %s to %s lottery", target:Name(), lottery_type))
    end)
    
    -- Remove player from lottery
    concommand.Add("lottery_remove_player", function(ply, cmd, args)
        if not self:IsAdmin(ply) then return end
        
        local target_name = args[1]
        local lottery_type = args[2]
        
        if not target_name or not lottery_type then
            self:SendMessage(ply, "Usage: lottery_remove_player <player> <lottery_type>")
            return
        end
        
        local target = self:FindPlayer(target_name)
        if not target then
            self:SendMessage(ply, "Player not found: " .. target_name)
            return
        end
        
        if not LOTTERY.State.active_lotteries[lottery_type] then
            self:SendMessage(ply, "Lottery not active: " .. lottery_type)
            return
        end
        
        local lottery = LOTTERY.State.active_lotteries[lottery_type]
        
        -- Remove from participants
        for i, participant in pairs(lottery.participants) do
            if participant == target then
                table.remove(lottery.participants, i)
                break
            end
        end
        
        -- Remove entries
        lottery.entries[target:SteamID()] = nil
        
        LOTTERY.Server:UpdateAllClients()
        
        self:SendMessage(ply, string.format("Removed %s from %s lottery", target:Name(), lottery_type))
        DarkRP.notify(target, 1, 4, "An admin removed you from the " .. lottery_type .. " lottery!")
        
        -- Log admin action
        self:LogAction(ply, string.format("Removed %s from %s lottery", target:Name(), lottery_type))
    end)
    
    concommand.Add("lottery_debug_state", function(ply, cmd, args)
    if not IsValid(ply) or ply:IsAdmin() then
        print("=== LOTTERY STATE DEBUG ===")
        print("LOTTERY exists: " .. tostring(LOTTERY ~= nil))
        print("LOTTERY.State exists: " .. tostring(LOTTERY.State ~= nil))
        
        if LOTTERY and LOTTERY.State then
            print("Active lotteries: " .. table.Count(LOTTERY.State.active_lotteries or {}))
            print("Scheduled lotteries: " .. table.Count(LOTTERY.State.scheduled_lotteries or {}))
            
            print("\nActive lotteries details:")
            for lottery_type, lottery_data in pairs(LOTTERY.State.active_lotteries or {}) do
                print("  - " .. lottery_type .. ":")
                print("    Prize pool: $" .. (lottery_data.prize_pool or 0))
                print("    Participants: " .. #(lottery_data.participants or {}))
                print("    End time: " .. os.date("%H:%M:%S", lottery_data.end_time or 0))
                print("    Enabled: " .. tostring(lottery_data.enabled ~= false))
            end
        end
        print("===========================")
    end
end)

    concommand.Add("lottery_test_network", function(ply, cmd, args)
    if not IsValid(ply) or ply:IsAdmin() then
        print("[Lottery] Testing network communication...")
        
        -- Create a test lottery
        local test_lottery = {
            test_lottery = {
                start_time = CurTime(),
                end_time = CurTime() + 300,
                prize_pool = 5000,
                enabled = true,
                participant_count = 3
            }
        }
        
        -- Send test data
        net.Start("Lottery_UpdateStatus")
        net.WriteTable(test_lottery)
        net.WriteTable({}) -- Empty scheduled lotteries
        net.WriteTable({}) -- Empty global stats
        net.Broadcast()
        
        print("[Lottery] Test data sent. Check client console for reception.")
    end
end)

    -- Set lottery prize pool
    concommand.Add("lottery_set_prize", function(ply, cmd, args)
        if not self:IsAdmin(ply) then return end
        
        local lottery_type = args[1]
        local prize = tonumber(args[2])
        
        if not lottery_type or not prize then
            self:SendMessage(ply, "Usage: lottery_set_prize <lottery_type> <amount>")
            return
        end
        
        if not LOTTERY.State.active_lotteries[lottery_type] then
            self:SendMessage(ply, "Lottery not active: " .. lottery_type)
            return
        end
        
        LOTTERY.State.active_lotteries[lottery_type].prize_pool = prize
        LOTTERY.Server:UpdateAllClients()
        
        self:SendMessage(ply, string.format("Set %s prize pool to $%s", lottery_type, DarkRP.formatMoney(prize)))
        
        -- Log admin action
        self:LogAction(ply, string.format("Set %s prize to $%s", lottery_type, DarkRP.formatMoney(prize)))
    end)
    
    -- Reset lottery system
    concommand.Add("lottery_reset", function(ply, cmd, args)
        if not self:IsAdmin(ply) then return end
        
        -- Stop all active lotteries
        for lottery_type, _ in pairs(LOTTERY.State.active_lotteries) do
            LOTTERY.Server:EndLottery(lottery_type)
        end
        
        -- Clear all timers
        for lottery_type, _ in pairs(LOTTERY.Types or {}) do
            timer.Remove("LotteryStart_" .. lottery_type)
            timer.Remove("LotteryNotify_" .. lottery_type)
            timer.Remove("LotteryAutoDraw_" .. lottery_type)
            timer.Remove("LotteryDrawing_" .. lottery_type)
        end
        
        -- Reset state
        LOTTERY.State.active_lotteries = {}
        LOTTERY.State.scheduled_lotteries = {}
        
        -- Reinitialize
        timer.Simple(1, function()
            LOTTERY.Server:Initialize()
        end)
        
        self:SendMessage(ply, "Lottery system reset and reinitialized!")
        
        -- Log admin action
        self:LogAction(ply, "Reset lottery system")
    end)
    
    -- View lottery statistics
    concommand.Add("lottery_stats", function(ply, cmd, args)
        if not self:IsAdmin(ply) then return end
        
        self:SendMessage(ply, "=== LOTTERY STATISTICS ===")
        local stats = LOTTERY.State.global_stats
        self:SendMessage(ply, "Total Lotteries: " .. (stats.total_lotteries or 0))
        self:SendMessage(ply, "Total Prizes Awarded: $" .. DarkRP.formatMoney(stats.total_prizes_awarded or 0))
        self:SendMessage(ply, "Biggest Jackpot: $" .. DarkRP.formatMoney(stats.biggest_jackpot or 0))
        
        -- Database stats if available
        if LOTTERY.Database then
            LOTTERY.Database:GetGlobalStats(function(db_stats)
                if db_stats then
                    self:SendMessage(ply, "=== DATABASE STATISTICS ===")
                    self:SendMessage(ply, "Total Players Participated: " .. (db_stats.total_players or 0))
                    self:SendMessage(ply, "Average Prize: $" .. DarkRP.formatMoney(db_stats.average_prize or 0))
                    self:SendMessage(ply, "Most Active Player: " .. (db_stats.most_active_player or "None"))
                end
            end)
        end
    end)
    
    -- Schedule specific lottery
    concommand.Add("lottery_schedule", function(ply, cmd, args)
        if not self:IsAdmin(ply) then return end
        
        local lottery_type = args[1]
        local delay = tonumber(args[2]) or 60
        
        if not lottery_type then
            self:SendMessage(ply, "Usage: lottery_schedule <type> [delay_seconds]")
            return
        end
        
        if not LOTTERY.Types or not LOTTERY.Types[lottery_type] then
            self:SendMessage(ply, "Invalid lottery type: " .. lottery_type)
            return
        end
        
        LOTTERY.Server:ScheduleLottery(lottery_type, delay)
        self:SendMessage(ply, string.format("Scheduled %s to start in %d seconds", lottery_type, delay))
        
        -- Log admin action
        self:LogAction(ply, string.format("Scheduled %s for %d seconds", lottery_type, delay))
    end)
end

-- Setup networking for admin panel
function LOTTERY.Admin:SetupNetworking()
    util.AddNetworkString("Lottery_AdminPanel")
    util.AddNetworkString("Lottery_AdminAction")
    util.AddNetworkString("Lottery_AdminData")
    util.AddNetworkString("lottery_admin_action")
    
    net.Receive("lottery_admin_action", function(len, ply)
        if not self:IsAdmin(ply) then return end
        
        local action = net.ReadString()
        local data = net.ReadTable()
        
        self:HandleAdminAction(ply, action, data)
    end)
end

-- Handle admin panel actions
function LOTTERY.Admin:HandleAdminAction(ply, action, data)
    if action == "start_lottery" then
        if LOTTERY.Types and LOTTERY.Types[data.type] then
            LOTTERY.Server:StartLottery(data.type)
            self:SendMessage(ply, "Started lottery: " .. data.type)
            self:LogAction(ply, "Started lottery via UI: " .. data.type)
        end
        
    elseif action == "stop_lottery" then
        if LOTTERY.State.active_lotteries[data.type] then
            LOTTERY.Server:EndLottery(data.type)
            self:SendMessage(ply, "Stopped lottery: " .. data.type)
            self:LogAction(ply, "Stopped lottery via UI: " .. data.type)
        end
        
    elseif action == "draw_winner" then
        if LOTTERY.State.active_lotteries[data.type] then
            LOTTERY.Server:DrawWinner(data.type)
            self:SendMessage(ply, "Drawing winner for: " .. data.type)
            self:LogAction(ply, "Force drew winner via UI: " .. data.type)
        end
        
    elseif action == "set_prize" then
        if LOTTERY.State.active_lotteries[data.type] and data.amount then
            LOTTERY.State.active_lotteries[data.type].prize_pool = data.amount
            LOTTERY.Server:UpdateAllClients()
            self:SendMessage(ply, "Set prize for " .. data.type .. " to $" .. DarkRP.formatMoney(data.amount))
            self:LogAction(ply, "Set prize via UI: " .. data.type .. " = $" .. DarkRP.formatMoney(data.amount))
        end
    end
end

-- Send admin panel data
function LOTTERY.Admin:SendAdminData(ply)
    if not self:IsAdmin(ply) then return end
    
    local data = {
        active_lotteries = LOTTERY.State.active_lotteries,
        scheduled_lotteries = LOTTERY.State.scheduled_lotteries,
        global_stats = LOTTERY.State.global_stats,
        lottery_types = LOTTERY.Types or {}
    }
    
    net.Start("Lottery_AdminData")
    net.WriteTable(data)
    net.Send(ply)
end

-- Utility functions
function LOTTERY.Admin:IsAdmin(ply)
    if not IsValid(ply) then return true end -- Console
    return ply:IsAdmin() or ply:IsSuperAdmin()
end

function LOTTERY.Admin:SendMessage(ply, message)
    if IsValid(ply) then
        ply:ChatPrint("[Lottery Admin] " .. message)
    else
        print("[Lottery Admin] " .. message)
    end
end

function LOTTERY.Admin:FindPlayer(name)
    name = string.lower(name)
    
    for _, ply in pairs(player.GetAll()) do
        if string.lower(ply:Name()) == name then
            return ply
        end
    end
    
    -- Try partial match
    for _, ply in pairs(player.GetAll()) do
        if string.find(string.lower(ply:Name()), name, 1, true) then
            return ply
        end
    end
    
    return nil
end

function LOTTERY.Admin:LogAction(ply, action)
    local player_name = IsValid(ply) and ply:Name() or "Console"
    local log_message = string.format("[%s] %s: %s", 
        os.date("%Y-%m-%d %H:%M:%S"), player_name, action)
    
    print("[Lottery Admin] " .. log_message)
    
    -- Save to file if needed
    if LOTTERY.Config and LOTTERY.Config.LOG_ADMIN_ACTIONS then
        file.Append("lottery_admin_log.txt", log_message .. "\n")
    end
    
    -- Save to database if available
    if LOTTERY.Database and LOTTERY.Database.LogAdminAction then
        LOTTERY.Database:LogAdminAction(ply, action)
    end
end

-- Chat command for admin panel
hook.Add("PlayerSay", "LotteryAdminCommands", function(ply, text)
    if not LOTTERY.Admin:IsAdmin(ply) then return end
    
    text = string.lower(string.Trim(text))
    
    if text == "!lotteryadmin" or text == "/lotteryadmin" then
        -- Open admin panel
        net.Start("Lottery_AdminPanel")
        net.Send(ply)
        
        LOTTERY.Admin:SendAdminData(ply)
        return ""
    end
end)

-- Help command
concommand.Add("lottery_help", function(ply, cmd, args)
    if not LOTTERY.Admin:IsAdmin(ply) then return end
    
    LOTTERY.Admin:SendMessage(ply, "=== LOTTERY ADMIN COMMANDS ===")
    LOTTERY.Admin:SendMessage(ply, "lottery_start <type> - Start a lottery")
    LOTTERY.Admin:SendMessage(ply, "lottery_stop <type> - Stop a lottery")
    LOTTERY.Admin:SendMessage(ply, "lottery_draw <type> - Force draw winner")
    LOTTERY.Admin:SendMessage(ply, "lottery_list - List all lotteries")
    LOTTERY.Admin:SendMessage(ply, "lottery_add_player <player> <type> - Add player to lottery")
    LOTTERY.Admin:SendMessage(ply, "lottery_remove_player <player> <type> - Remove player")
    LOTTERY.Admin:SendMessage(ply, "lottery_set_prize <type> <amount> - Set prize pool")
    LOTTERY.Admin:SendMessage(ply, "lottery_schedule <type> [delay] - Schedule lottery")
    LOTTERY.Admin:SendMessage(ply, "lottery_reset - Reset entire system")
    LOTTERY.Admin:SendMessage(ply, "lottery_stats - View statistics")
    LOTTERY.Admin:SendMessage(ply, "lottery_debug - Debug information")
    LOTTERY.Admin:SendMessage(ply, "Chat: !lotteryadmin - Open admin panel")
    LOTTERY.Admin:SendMessage(ply, "Available types: " .. table.concat(table.GetKeys(LOTTERY.Types or {}), ", "))
end)

-- Initialize admin system with proper delay
hook.Add("Initialize", "LotteryAdminInit", function()
    timer.Simple(3, function() -- Wait for other systems to initialize first
        if LOTTERY.Admin then
            LOTTERY.Admin:Initialize()
        end
    end)
end)
