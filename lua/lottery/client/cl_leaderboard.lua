-- This file is a legacy shim to open the new UI's leaderboard tab.
-- The old DFrame UI has been removed to prevent conflicts and improve performance.

hook.Add("OnPlayerChat", "LotteryLeaderboardCommand", function(ply, text)
    if ply ~= LocalPlayer() then return end

    text = string.lower(string.Trim(text))
    if text == "!leaderboard" or text == "/leaderboard" then
        if Lottery and Lottery.UI then
            Lottery.UI.CurrentTab = "leaderboard"
            if not Lottery.UI.IsOpen then
                Lottery.UI:Toggle()
            else
                Lottery.UI:RefreshContent()
            end
        end
        return true -- Suppress the chat message
    end
end)
