-- cl_lottery.lua - Fixed compatibility with new UI system

-- Initialize Lottery table if it doesn't exist
LOTTERY = LOTTERY or {}
LOTTERY.State = {
    active_lotteries = {},
    scheduled_lotteries = {},
    global_stats = {}
}
LOTTERY.History = {}
LOTTERY.Leaderboard = {}
LOTTERY.PlayerTickets = {} -- For storing the local player's ticket history
LOTTERY.Client = {}

net.Receive("Lottery_UpdateStatus", function()
    local active_lotteries = net.ReadTable()
    local scheduled_lotteries = net.ReadTable()
    local global_stats = net.ReadTable()
    
    print("[Lottery Client] Received lottery status update:")
    print("  Active lotteries: " .. table.Count(active_lotteries))
    
    for lottery_type, lottery_data in pairs(active_lotteries) do
        print("    - " .. lottery_type .. " (Prize: " .. lottery_data.prize_pool .. ", Ends: " .. os.date("%H:%M:%S", lottery_data.end_time) .. ")")
    end
    
    -- Update lottery data
    if LOTTERY then
        LOTTERY.State = LOTTERY.State or {}
        LOTTERY.State.active_lotteries = active_lotteries
        LOTTERY.State.scheduled_lotteries = scheduled_lotteries
        LOTTERY.State.global_stats = global_stats
    end
    
    -- Update UI if it's open
    if Lottery and Lottery.UI and Lottery.UI.IsOpen then
        Lottery.UI:RefreshContent()
    end
end)

net.Receive("Lottery_SendHistory", function()
    -- Assuming compressed data for optimization
    local len = net.ReadUInt(32)
    if len == 0 then LOTTERY.History = {}; return end
    local compressed = net.ReadData(len)
    LOTTERY.History = util.JSONToTable(util.Decompress(compressed)) or {}

    if Lottery and Lottery.UI and Lottery.UI.IsOpen and Lottery.UI.CurrentTab == "history" then
        Lottery.UI:RefreshContent()
    end
end)

-- Network message handlers
net.Receive("lottery_open_ui", function()
    if Lottery.UI and Lottery.UI.Open then
        Lottery.UI:Open()
    else
        -- Fallback to global function
        if OpenLotteryUI then
            OpenLotteryUI()
        end
    end
end)

net.Receive("lottery_close_ui", function()
    if Lottery.UI and Lottery.UI.Close then
        Lottery.UI:Close()
    else
        -- Fallback to global function
        if CloseLotteryUI then
            CloseLotteryUI()
        end
    end
end)

net.Receive("lottery_update_data", function()
    local data = net.ReadTable()
    
    -- Update lottery data
    for key, value in pairs(data) do
        Lottery[key] = value
    end
    
    -- Update UI if it exists and is visible
    if Lottery.UI and Lottery.UI.IsVisible and Lottery.UI:IsVisible() then
        if Lottery.UI.RefreshContent then
            Lottery.UI:RefreshContent()
        end
    end
end)

net.Receive("Lottery_SendLeaderboard", function()
    local board_type = net.ReadString()
    local data = net.ReadTable()
    LOTTERY.Leaderboard[board_type] = data

    if Lottery and Lottery.UI and Lottery.UI.IsOpen and Lottery.UI.CurrentTab == "leaderboard" then
        Lottery.UI:RefreshContent()
    end
end)

net.Receive("Lottery_SendCalendar", function()
    -- This message can be deprecated if UpdateStatus sends scheduled lotteries
    -- For now, we'll keep it for compatibility
    LOTTERY.State.scheduled_lotteries = net.ReadTable()
    -- active lotteries are handled by UpdateStatus

    if Lottery and Lottery.UI and Lottery.UI.IsOpen and Lottery.UI.CurrentTab == "calendar" then
        Lottery.UI:RefreshContent()
    end
end)

net.Receive("lottery_jackpot_update", function()
    local jackpot = net.ReadInt(32)
    Lottery.CurrentJackpot = jackpot
    
    -- Update UI jackpot display
    if Lottery.UI and Lottery.UI.UpdateJackpot then
        Lottery.UI:UpdateJackpot(jackpot)
    end
end)

net.Receive("lottery_next_draw_update", function()
    local nextDraw = net.ReadFloat()
    Lottery.NextDraw = nextDraw
    
    -- Update UI next draw display
    if Lottery.UI and Lottery.UI.UpdateNextDraw then
        Lottery.UI:UpdateNextDraw(nextDraw)
    end
end)

net.Receive("lottery_ticket_result", function()
    local success = net.ReadBool()
    local message = net.ReadString()
    local ticketData = net.ReadTable()
    
    if success then
        -- Add ticket to player's tickets
        Lottery.PlayerTickets = Lottery.PlayerTickets or {}
        table.insert(Lottery.PlayerTickets, ticketData)
        
        -- Show success notification
        if Lottery.UI and Lottery.UI.ShowNotification then
            Lottery.UI:ShowNotification(message, "success")
        else
            chat.AddText(Color(0, 255, 0), "[LOTTERY] " .. message)
        end
    else
        -- Show error notification
        if Lottery.UI and Lottery.UI.ShowNotification then
            Lottery.UI:ShowNotification(message, "error")
        else
            chat.AddText(Color(255, 0, 0), "[LOTTERY] " .. message)
        end
    end
end)

net.Receive("lottery_draw_result", function()
    local drawData = net.ReadTable()
    
    -- Store draw result
    Lottery.LastDraw = drawData
    
    -- Show draw animation if UI is open
    if Lottery.UI and Lottery.UI.IsVisible and Lottery.UI:IsVisible() then
        if Lottery.UI.ShowDrawAnimation then
            Lottery.UI:ShowDrawAnimation(drawData)
        end
    end
    
    -- Show notification for winners
    if drawData.winners and #drawData.winners > 0 then
        for _, winner in ipairs(drawData.winners) do
            if winner.steamid == LocalPlayer():SteamID() then
                local message = "Congratulations! You won " .. (DarkRP and DarkRP.formatMoney(winner.prize) or "$" .. winner.prize) .. "!"
                if Lottery.UI and Lottery.UI.ShowNotification then
                    Lottery.UI:ShowNotification(message, "success")
                else
                    chat.AddText(Color(255, 215, 0), "[LOTTERY] " .. message)
                end
                break
            end
        end
    end
end)

net.Receive("lottery_history_data", function()
    local historyData = net.ReadTable()
    Lottery.History = historyData
    
    -- Update history tab if it's currently open
    if Lottery.UI and Lottery.UI.CurrentTab == "history" and Lottery.UI.RefreshContent then
        Lottery.UI:RefreshContent()
    end
end)

net.Receive("lottery_leaderboard_data", function()
    local leaderboardData = net.ReadTable()
    Lottery.Leaderboard = leaderboardData
    
    -- Update leaderboard tab if it's currently open
    if Lottery.UI and Lottery.UI.CurrentTab == "leaderboard" and Lottery.UI.RefreshContent then
        Lottery.UI:RefreshContent()
    end
end)

net.Receive("lottery_player_stats", function()
    local stats = net.ReadTable()
    Lottery.PlayerStats = stats
    
    -- Update UI if needed
    if Lottery.UI and Lottery.UI.IsVisible and Lottery.UI:IsVisible() then
        if Lottery.UI.UpdatePlayerStats then
            Lottery.UI:UpdatePlayerStats(stats)
        end
    end
end)

-- Request initial data when player spawns
hook.Add("InitPostEntity", "Lottery_RequestInitialData", function()
    timer.Simple(2, function() -- Small delay to ensure everything is loaded
        net.Start("lottery_request_initial_data")
        net.SendToServer()
    end)
end)

-- Chat command handling (backup in case UI doesn't handle it)
hook.Add("OnPlayerChat", "LotteryCommands", function(ply, text, teamChat, isDead)
    if ply ~= LocalPlayer() then return end
    
    local lower = string.lower(text)
    if lower == "!lottery" or lower == "/lottery" then
        if Lottery and Lottery.UI and Lottery.UI.Toggle then
            Lottery.UI:Toggle()
        elseif LOTTERY.UI and LOTTERY.UI.Toggle then
            LOTTERY.UI:Toggle()
        end
        return true
    end
end)

-- Add this compatibility layer to bridge between the two UI systems
if Lottery and Lottery.UI then
    -- Map LOTTERY.UI functions to Lottery.UI
    LOTTERY.UI.Toggle = function()
        Lottery.UI:Toggle()
    end
    
    LOTTERY.UI.ShowNotification = function(type, data)
        Lottery.UI:ShowNotification(type, data)
    end
    
    LOTTERY.UI.UpdateDisplay = function()
        if Lottery.UI.IsVisible and Lottery.UI:IsVisible() then
            Lottery.UI:RefreshContent()
        end
    end
end

-- Console commands
concommand.Add("lottery", function()
    if Lottery.UI and Lottery.UI.Open then
        Lottery.UI:Open()
    elseif OpenLotteryUI then
        OpenLotteryUI()
    end
end)

concommand.Add("lottery_close", function()
    if Lottery.UI and Lottery.UI.Close then
        Lottery.UI:Close()
    elseif CloseLotteryUI then
        CloseLotteryUI()
    end
end)

concommand.Add("lottery_stats", function()
    net.Start("lottery_request_player_stats")
    net.SendToServer()
end)

-- Utility functions
function Lottery.FormatMoney(amount)
    if DarkRP and DarkRP.formatMoney then
        return DarkRP.formatMoney(amount)
    else
        return "$" .. string.Comma(amount)
    end
end

function Lottery.FormatTime(seconds)
    local hours = math.floor(seconds / 3600)
    local minutes = math.floor((seconds % 3600) / 60)
    local secs = math.floor(seconds % 60)
    
    if hours > 0 then
        return string.format("%02d:%02d:%02d", hours, minutes, secs)
    else
        return string.format("%02d:%02d", minutes, secs)
    end
end

function LOTTERY.Client:RequestData()
    if util.NetworkStringToID("Lottery_RequestStatus") > 0 then
        net.Start("Lottery_RequestStatus")
        net.SendToServer()
    end
end

-- Create sample data for testing when network is not available
function LOTTERY.Client:CreateSampleData()
    print("[Lottery] Creating sample data for testing")
    
    -- Sample active lotteries
    if not LOTTERY.State then LOTTERY.State = {} end
    LOTTERY.State.active_lotteries = {
        ["quick"] = {
            start_time = os.time() - 300,
            end_time = os.time() + 300,
            prize_pool = 2500,
            enabled = true,
            participants = {},
            entries = {}
        },
        ["daily"] = {
            start_time = os.time() - 1800,
            end_time = os.time() + 1800,
            prize_pool = 15000,
            enabled = true,
            participants = {},
            entries = {}
        }
    }
    
    -- Sample scheduled lotteries
    LOTTERY.State.scheduled_lotteries = {
        ["weekly"] = os.time() + 3600,
        ["mega"] = os.time() + 7200
    }
    
    -- Sample global stats
    LOTTERY.State.global_stats = {
        total_lotteries = 25,
        total_prizes_awarded = 150000,
        biggest_jackpot = 50000,
        winners_today = 3
    }
    
    -- Notify UI to refresh
    if LOTTERY.UI and LOTTERY.UI.UpdateDisplay then
        LOTTERY.UI:UpdateDisplay()
    end
end

-- Request player stats
function LOTTERY.Client:RequestPlayerStats()
    if net then
        net.Start("lottery_request_player_stats")
        net.SendToServer()
    end
end

-- Request history data
function LOTTERY.Client:RequestHistory()
    if util.NetworkStringToID("lottery_request_history") > 0 then
        net.Start("lottery_request_history")
        net.SendToServer()
    end
end

-- Request leaderboard data
function LOTTERY.Client:RequestLeaderboard(board_type)
    if util.NetworkStringToID("Lottery_RequestLeaderboard") > 0 then
        net.Start("Lottery_RequestLeaderboard")
        net.WriteString(board_type or "wins")
        net.SendToServer()
    end
end

-- Request calendar data
function LOTTERY.Client:RequestCalendar()
    if net then
        net.Start("Lottery_RequestCalendar")
        net.SendToServer()
    end
end

-- Initialize data requests
hook.Add("InitPostEntity", "LotteryDataInit", function()
    timer.Simple(2, function()
        if LOTTERY.Client.RequestData then LOTTERY.Client:RequestData() end
        if LOTTERY.Client.RequestHistory then LOTTERY.Client:RequestHistory() end
        if LOTTERY.Client.RequestLeaderboard then LOTTERY.Client:RequestLeaderboard("wins") end
    end)
end)

-- Initialize
print("[LOTTERY] Client system loaded successfully!")
