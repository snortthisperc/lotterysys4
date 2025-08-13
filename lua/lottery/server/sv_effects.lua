-- sv_effects.lua - Enhanced effects system for the lottery
LOTTERY.Effects = LOTTERY.Effects or {}

-- Enhanced server-side effects system
function LOTTERY.Effects:Initialize()
    self:SetupNetworking()
    print("[Lottery] Effects system initialized!")
end

-- Setup networking
function LOTTERY.Effects:SetupNetworking()
    util.AddNetworkString("Lottery_SpawnConfetti")
    util.AddNetworkString("Lottery_PlaySound")
    util.AddNetworkString("Lottery_UpdateBalls")
    util.AddNetworkString("Lottery_StartDrawing")
    util.AddNetworkString("Lottery_WinnerEffect")
    util.AddNetworkString("Lottery_Winner")
    util.AddNetworkString("lottery_draw_result")
end

-- Enhanced confetti spawning
function LOTTERY.Effects:SpawnConfetti(winner, lottery_type)
    if not IsValid(winner) then return end
    
    local pos = winner:GetPos() + Vector(0, 0, 50)
    
    -- Send confetti effect to all players
    net.Start("Lottery_SpawnConfetti")
    net.WriteVector(pos)
    net.WriteEntity(winner)
    net.WriteString(lottery_type)
    net.Broadcast()
    
    -- Create server-side particle effects for better visibility
    local effectdata = EffectData()
    effectdata:SetOrigin(pos)
    effectdata:SetMagnitude(15)
    effectdata:SetScale(3)
    effectdata:SetRadius(8)
    util.Effect("balloon_pop", effectdata)
    
    -- Multiple confetti bursts
    for i = 1, 5 do
        timer.Simple(i * 0.5, function()
            if IsValid(winner) then
                local newPos = winner:GetPos() + Vector(
                    math.random(-50, 50), 
                    math.random(-50, 50), 
                    math.random(30, 80)
                )
                
                local effectdata2 = EffectData()
                effectdata2:SetOrigin(newPos)
                effectdata2:SetMagnitude(10)
                effectdata2:SetScale(2)
                util.Effect("balloon_pop", effectdata2)
            end
        end)
    end
    
    print("[Lottery] Spawned confetti effects for " .. winner:Name())
end

-- Play sound to all players
function LOTTERY.Effects:PlaySoundToAll(sound_type)
    if not LOTTERY.Config or not LOTTERY.Config.SOUNDS then return end
    
    local sound_file = LOTTERY.Config.SOUNDS[sound_type]
    if sound_file then
        net.Start("Lottery_PlaySound")
        net.WriteString(sound_file)
        net.Broadcast()
        
        print("[Lottery] Playing sound: " .. sound_file)
    end
end

-- Send 3D ball animation data
function LOTTERY.Effects:StartBallAnimation(lottery_type, participants)
    if not participants or #participants == 0 then return end
    
    -- Create a simplified version of participants to send
    local simplified_participants = {}
    for _, ply in ipairs(participants) do
        if IsValid(ply) then
            table.insert(simplified_participants, {
                name = ply:Name(),
                steamid = ply:SteamID()
            })
        end
    end
    
    net.Start("Lottery_StartDrawing")
    net.WriteString(lottery_type)
    net.WriteTable(simplified_participants)
    net.Broadcast()
    
    print("[Lottery] Started ball animation for " .. lottery_type .. " with " .. #simplified_participants .. " participants")
end

-- Update ball positions during drawing
function LOTTERY.Effects:UpdateBalls(lottery_type, participants)
    if not participants or #participants == 0 then return end
    
    -- Create a simplified version of participants to send
    local simplified_participants = {}
    for _, ply in ipairs(participants) do
        if IsValid(ply) then
            table.insert(simplified_participants, {
                name = ply:Name(),
                steamid = ply:SteamID()
            })
        end
    end
    
    net.Start("Lottery_UpdateBalls")
    net.WriteString(lottery_type)
    net.WriteTable(simplified_participants)
    net.Broadcast()
end

-- Create winner announcement effects
function LOTTERY.Effects:AnnounceWinner(lottery_type, winner, prize)
    if not IsValid(winner) then return end
    
    -- Spawn confetti
    self:SpawnConfetti(winner, lottery_type)
    
    -- Play winner sound
    self:PlaySoundToAll("WINNER")
    
    -- Create screen flash effect for winner
    net.Start("Lottery_WinnerEffect")
    net.WriteString(lottery_type)
    net.Send(winner)
    
    -- Send winner data to all clients for UI
    net.Start("Lottery_Winner")
    net.WriteString(lottery_type)
    net.WriteEntity(winner)
    net.WriteInt(prize, 32)
    net.WriteTable(LOTTERY.Types[lottery_type] or {})
    net.Broadcast()
    
    -- Send draw result for new UI
    net.Start("lottery_draw_result")
    net.WriteTable({
        lottery_type = lottery_type,
        winners = {
            {
                steamid = winner:SteamID(),
                name = winner:Name(),
                prize = prize
            }
        },
        time = os.time()
    })
    net.Broadcast()
    
    print("[Lottery] Announced winner: " .. winner:Name() .. " for " .. lottery_type)
end

-- Environmental effects based on lottery type
function LOTTERY.Effects:CreateEnvironmentalEffects(lottery_type)
    local config = LOTTERY.Types and LOTTERY.Types[lottery_type]
    if not config then return end
    
    -- Different effects based on lottery type
    if lottery_type == "mega" then
        -- Golden particle effects around spawn
        for _, ply in pairs(player.GetAll()) do
            if IsValid(ply) then
                local pos = ply:GetPos()
                local effectdata = EffectData()
                effectdata:SetOrigin(pos + Vector(0, 0, 100))
                effectdata:SetMagnitude(5)
                effectdata:SetScale(1)
                util.Effect("GoldSpark", effectdata)
            end
        end
    elseif lottery_type == "vip_exclusive" then
        -- Purple VIP effects
        for _, ply in pairs(player.GetAll()) do
            if IsValid(ply) and self:IsVIP(ply) then
                local pos = ply:GetPos()
                local effectdata = EffectData()
                effectdata:SetOrigin(pos + Vector(0, 0, 50))
                effectdata:SetMagnitude(3)
                util.Effect("balloon_pop", effectdata)
            end
        end
    end
end

-- Countdown effects
function LOTTERY.Effects:CountdownEffect(lottery_type, seconds_left)
    if seconds_left <= 10 and seconds_left > 0 then
        -- Play countdown sound
        self:PlaySoundToAll("COUNTDOWN")
        
        -- Visual countdown effects
        for _, ply in pairs(player.GetAll()) do
            if IsValid(ply) then
                ply:ScreenFade(SCREENFADE.IN, Color(255, 255, 0, 30), 0.5, 0)
            end
        end
    end
end

-- Lottery start effects
function LOTTERY.Effects:LotteryStartEffects(lottery_type)
    local config = LOTTERY.Types and LOTTERY.Types[lottery_type]
    if not config then return end
    
    -- Play notification sound
    self:PlaySoundToAll("NOTIFICATION")
    
    -- Create visual effects based on lottery type
    self:CreateEnvironmentalEffects(lottery_type)
    
    -- Screen notification effect
    for _, ply in pairs(player.GetAll()) do
        if IsValid(ply) then
            local color = config.color or Color(255, 255, 255)
            ply:ScreenFade(SCREENFADE.IN, Color(color.r, color.g, color.b, 20), 1, 0)
        end
    end
    
    print("[Lottery] Created start effects for " .. lottery_type)
end

-- Helper function to check VIP status
function LOTTERY.Effects:IsVIP(ply)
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

-- Initialize effects system when server is ready
hook.Add("Initialize", "LotteryEffectsInit", function()
    timer.Simple(2, function() -- Wait for other systems to initialize first
        if LOTTERY.Effects then
            LOTTERY.Effects:Initialize()
        end
    end)
end)
