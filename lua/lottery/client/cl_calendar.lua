-- This file is a legacy shim to open the new UI's calendar tab.
-- The old DFrame UI has been removed to prevent conflicts and improve performance.

hook.Add("OnPlayerChat", "LotteryCalendarCommand", function(ply, text)
    if ply ~= LocalPlayer() then return end

    text = string.lower(string.Trim(text))
    if text == "!calendar" or text == "/calendar" then
        if Lottery and Lottery.UI then
            Lottery.UI.CurrentTab = "calendar"
            if not Lottery.UI.IsOpen then
                Lottery.UI:Toggle()
            else
                Lottery.UI:RefreshContent()
            end
        end
        return true -- Suppress the chat message
    end
end)
