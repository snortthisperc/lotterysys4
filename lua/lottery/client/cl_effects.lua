LOTTERY.Effects = LOTTERY.Effects or {}

-- Enhanced client-side effects
net.Receive("Lottery_SpawnConfetti", function()
    local pos = net.ReadVector()
    local winner = net.ReadEntity()
    local lottery_type = net.ReadString()
    
    LOTTERY.Effects:SpawnEnhancedConfetti(pos, winner, lottery_type)
end)

net.Receive("Lottery_PlaySound", function()
    local sound_file = net.ReadString()
    surface.PlaySound(sound_file)
end)

LOTTERY.Effects = LOTTERY.Effects or {}

function LOTTERY.Effects:SpawnEnhancedConfetti(pos, winner, lottery_type)
    -- Ensure it reads from the correct table
    local config = LOTTERY.Types and LOTTERY.Types[lottery_type]
    if not config then return end
    
    -- Multiple confetti bursts with lottery-specific colors
    for i = 1, 8 do
        timer.Simple(i * 0.3, function()
            local effectPos = pos + Vector(
                math.random(-80, 80), 
                math.random(-80, 80), 
                math.random(0, 50)
            )
            
            -- Enhanced particle effect
            local emitter = ParticleEmitter(effectPos)
            if emitter then
                for j = 1, 30 do
                    local particle = emitter:Add("effects/spark", effectPos)
                    if particle then
                        particle:SetVelocity(Vector(
                            math.random(-300, 300),
                            math.random(-300, 300),
                            math.random(200, 500)
                        ))
                        particle:SetLifeTime(0)
                        particle:SetDieTime(4)
                        particle:SetStartAlpha(255)
                        particle:SetEndAlpha(0)
                        particle:SetStartSize(math.random(3, 8))
                        particle:SetEndSize(0)
                        
                        -- Use lottery type colors
                        particle:SetColor(config.color.r, config.color.g, config.color.b)
                        particle:SetGravity(Vector(0, 0, -250))
                        particle:SetAirResistance(80)
                        particle:SetBounce(0.3)
                    end
                end
                emitter:Finish()
            end
        end)
    end
    
    -- Screen effects for winner
    if IsValid(winner) and winner == LocalPlayer() then
        self:WinnerScreenEffect(lottery_type)
    end
    
    -- Sound effect
    surface.PlaySound(LOTTERY.Config.SOUNDS.WINNER)
end

function LOTTERY.Effects:WinnerScreenEffect(lottery_type)
    local config = LOTTERY.Types and LOTTERY.Types[lottery_type] or {}
    
    -- Enhanced screen flash with lottery colors
    local flashTime = 0
    hook.Add("HUDPaint", "LotteryWinnerFlash", function()
        flashTime = flashTime + FrameTime()
        
        if flashTime < 3 then
            -- Pulsing effect with lottery colors
            local alpha = math.sin(flashTime * 8) * 30 + 40
            local color = config.color or Color(255, 215, 0)
            
            surface.SetDrawColor(color.r, color.g, color.b, alpha)
            surface.DrawRect(0, 0, ScrW(), ScrH())
            
            -- Sparkle effects
            for i = 1, 10 do
                local x = math.random(0, ScrW())
                local y = math.random(0, ScrH())
                local size = math.random(5, 15)
                local sparkle_alpha = math.sin(flashTime * 10 + i) * 100 + 155
                
                surface.SetDrawColor(255, 255, 255, sparkle_alpha)
                surface.DrawRect(x, y, size, size)
            end
            
            -- Show winner text in new UI style
            if Lottery and Lottery.UI then
                local textColor = Color(255, 255, 255, math.sin(flashTime * 4) * 55 + 200)
                draw.SimpleText("YOU WON!", "LotteryFont_Large", ScrW()/2, ScrH()/2 - 40, textColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        else
            hook.Remove("HUDPaint", "LotteryWinnerFlash")
        end
    end)
end

if Lottery and Lottery.UI then
    -- Connect effects to new UI
    Lottery.Effects = LOTTERY.Effects
end