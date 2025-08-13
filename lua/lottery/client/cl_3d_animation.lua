LOTTERY = LOTTERY or {}
LOTTERY.Animation = LOTTERY.Animation or {}

-- 3D Lottery Ball Animation System
local balls = {}
local animating = false
local animation_start = 0
local current_lottery_type = ""

function LOTTERY.Animation:Initialize()
    self.materials = {
        ball = Material("models/shiny"),
        glow = Material("sprites/light_glow02_add")
    }
    
    self.ball_colors = {
        Color(255, 100, 100), -- Red
        Color(100, 255, 100), -- Green  
        Color(100, 100, 255), -- Blue
        Color(255, 255, 100), -- Yellow
        Color(255, 100, 255), -- Magenta
        Color(100, 255, 255), -- Cyan
        Color(255, 150, 100), -- Orange
        Color(150, 100, 255)  -- Purple
    }
end

function LOTTERY.Animation:StartBallAnimation(lottery_type, participants)
    -- Ensure it reads from the correct table for settings
    if not LOTTERY.Config or not LOTTERY.Config.UI or not LOTTERY.Config.UI.ENABLE_3D_BALLS then return end
    
    current_lottery_type = lottery_type
    animating = true
    animation_start = CurTime()
    balls = {}
    
    -- Create balls for each participant
    for i, ply in pairs(participants) do
        if IsValid(ply) then
            local ball = {
                player = ply,
                name = ply:Name(),
                color = self.ball_colors[((i - 1) % #self.ball_colors) + 1],
                pos = Vector(0, 0, 0),
                vel = Vector(0, 0, 0),
                target_pos = Vector(0, 0, 0),
                rotation = Angle(0, 0, 0),
                scale = 1,
                glow_alpha = 255
            }
            table.insert(balls, ball)
        end
    end
    
    -- Initialize ball positions in a circle
    local radius = math.max(100, #balls * 15)
    for i, ball in pairs(balls) do
        local angle = (i - 1) * (360 / #balls)
        ball.pos = Vector(
            math.cos(math.rad(angle)) * radius,
            math.sin(math.rad(angle)) * radius,
            math.random(-50, 50)
        )
        ball.target_pos = ball.pos
    end
    
    self:StartDrawingHook()
end

function LOTTERY.Animation:StartDrawingHook()
    hook.Add("PostDrawOpaqueRenderables", "LotteryBallAnimation", function()
        self:RenderBalls()
    end)
    
    hook.Add("Think", "LotteryBallPhysics", function()
        self:UpdateBallPhysics()
    end)
end

function LOTTERY.Animation:UpdateBallPhysics()
    if not animating then return end
    
    local time_elapsed = CurTime() - animation_start
    local animation_phase = math.min(time_elapsed / 8, 1) -- 8 second animation
    
    for i, ball in pairs(balls) do
        -- Swirling motion
        local base_angle = (CurTime() * 50 + i * 45) % 360
        local radius = 150 * (1 - animation_phase * 0.3)
        
        ball.target_pos = Vector(
            math.cos(math.rad(base_angle)) * radius,
            math.sin(math.rad(base_angle)) * radius,
            math.sin(CurTime() * 2 + i) * 30
        )
        
        -- Smooth movement towards target
        ball.pos = LerpVector(0.1, ball.pos, ball.target_pos)
        
        -- Rotation
        ball.rotation = ball.rotation + Angle(2, 3, 1)
        
        -- Pulsing scale
        ball.scale = 1 + math.sin(CurTime() * 4 + i) * 0.2
        
        -- Glow effect
        ball.glow_alpha = 200 + math.sin(CurTime() * 6 + i) * 55
    end
    
    -- End animation
    if animation_phase >= 1 then
        self:EndAnimation()
    end
end

function LOTTERY.Animation:RenderBalls()
    if not animating or #balls == 0 then return end
    
    local center_pos = LocalPlayer():GetPos() + Vector(0, 0, 100)
    
    for _, ball in pairs(balls) do
        local world_pos = center_pos + ball.pos
        
        -- Render the ball
        render.SetMaterial(self.materials.ball)
        render.DrawSphere(world_pos, 8 * ball.scale, 20, 20, ball.color)
        
        -- Render glow effect
        render.SetMaterial(self.materials.glow)
        render.DrawSprite(world_pos, 25 * ball.scale, 25 * ball.scale, 
            Color(ball.color.r, ball.color.g, ball.color.b, ball.glow_alpha * 0.3))
        
        -- Render player name above ball
        local screen_pos = world_pos:ToScreen()
        if screen_pos.visible then
            local name_pos = world_pos + Vector(0, 0, 20)
            local name_screen = name_pos:ToScreen()
            
            if name_screen.visible then
                draw.SimpleTextOutlined(ball.name, "DermaDefault", 
                    name_screen.x, name_screen.y, 
                    Color(255, 255, 255, 255), 
                    TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER,
                    2, Color(0, 0, 0, 200))
            end
        end
        
        -- Particle trail
        if math.random() < 0.3 then
            local emitter = ParticleEmitter(world_pos)
            if emitter then
                local particle = emitter:Add("effects/spark", world_pos)
                if particle then
                    particle:SetVelocity(VectorRand() * 20)
                    particle:SetLifeTime(0)
                    particle:SetDieTime(1)
                    particle:SetStartAlpha(150)
                    particle:SetEndAlpha(0)
                    particle:SetStartSize(2)
                    particle:SetEndSize(0)
                    particle:SetColor(ball.color.r, ball.color.g, ball.color.b)
                end
                emitter:Finish()
            end
        end
    end
    
    -- Render center vortex effect
    local vortex_pos = center_pos
    render.SetMaterial(self.materials.glow)
    for i = 1, 5 do
        local size = 50 + i * 20
        local alpha = 100 - i * 15
        render.DrawSprite(vortex_pos, size, size, 
            Color(255, 255, 255, alpha * math.sin(CurTime() * 3)))
    end
end

function LOTTERY.Animation:EndAnimation()
    animating = false
    balls = {}
    
    hook.Remove("PostDrawOpaqueRenderables", "LotteryBallAnimation")
    hook.Remove("Think", "LotteryBallPhysics")
end

function LOTTERY.Animation:IsAnimating()
    return animating
end

-- Network receiver for ball updates
net.Receive("Lottery_UpdateBalls", function()
    local lottery_type = net.ReadString()
    local participants = net.ReadTable()
    
    LOTTERY.Animation:StartBallAnimation(lottery_type, participants)
end)

-- Initialize
hook.Add("Initialize", "LotteryAnimationInit", function()
    LOTTERY.Animation:Initialize()
end)

if Lottery and Lottery.UI then
    -- Connect animation system to new UI
    Lottery.Animation = LOTTERY.Animation
end