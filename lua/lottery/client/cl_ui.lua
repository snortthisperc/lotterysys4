-- cl_ui.lua - Modern Lottery System UI with sleek, minimalist design
-- Initialize the global Lottery table first
Lottery = Lottery or {}
Lottery.UI = Lottery.UI or {}
LOTTERY = LOTTERY or {}
LOTTERY.UI = LOTTERY.UI or {}

-- Modern color scheme with better contrast and visual hierarchy
local Colors = {
    Background = Color(18, 18, 24, 255),
    CardBg = Color(28, 28, 36, 255),
    CardBgHover = Color(35, 35, 45, 255),
    Sidebar = Color(22, 22, 30, 255),
    Primary = Color(79, 134, 247, 255),
    PrimaryHover = Color(99, 154, 255, 255),
    Success = Color(46, 213, 115, 255),
    Danger = Color(255, 71, 87, 255),
    Warning = Color(255, 168, 1, 255),
    TextPrimary = Color(255, 255, 255, 255),
    TextSecondary = Color(180, 180, 190, 255),
    Border = Color(40, 40, 50, 255),
    Highlight = Color(79, 134, 247, 100),
    Overlay = Color(0, 0, 0, 180),
    Accent1 = Color(111, 30, 255, 255),
    Accent2 = Color(255, 107, 129, 255),
    Gradient1 = Color(79, 134, 247, 255),
    Gradient2 = Color(111, 30, 255, 255)
}

-- Material icons
local Icons = {
    Dashboard = "icon16/chart_bar.png",
    Lotteries = "icon16/money.png",
    History = "icon16/book.png",
    Leaderboard = "icon16/star.png",
    Calendar = "icon16/calendar.png",
    Settings = "icon16/cog.png",
    Success = "icon16/tick.png",
    Error = "icon16/cross.png",
    Warning = "icon16/error.png",
    Info = "icon16/information.png",
    New = "icon16/add.png",
    Edit = "icon16/pencil.png",
    Delete = "icon16/delete.png",
    Refresh = "icon16/arrow_refresh.png",
    User = "icon16/user.png",
    Time = "icon16/clock.png",
    Prize = "icon16/money_add.png",
    Ticket = "icon16/tag_blue.png",
    Search = "icon16/magnifier.png",
    Filter = "icon16/application_view_list.png",
    Sort = "icon16/arrow_down.png",
    Close = "icon16/cross.png",
    Back = "icon16/arrow_left.png"
}

-- Enhanced animation system with easing functions
local Animations = {}

local EasingFunctions = {
    Linear = function(t) return t end,
    OutQuad = function(t) return 1 - (1 - t) * (1 - t) end,
    OutCubic = function(t) return 1 - math.pow(1 - t, 3) end,
    OutQuart = function(t) return 1 - math.pow(1 - t, 4) end,
    OutQuint = function(t) return 1 - math.pow(1 - t, 5) end,
    OutExpo = function(t) return t == 1 and 1 or 1 - math.pow(2, -10 * t) end,
    OutElastic = function(t)
        local c4 = (2 * math.pi) / 3
        return t == 0 and 0 or t == 1 and 1 or math.pow(2, -10 * t) * math.sin((t * 10 - 0.75) * c4) + 1
    end,
    OutBack = function(t)
        local c1 = 1.70158
        local c3 = c1 + 1
        return 1 + c3 * math.pow(t - 1, 3) + c1 * math.pow(t - 1, 2)
    end
}

local function CreateAnimation(target, property, endValue, duration, easing)
    if not target or (type(target) == "Panel" and not IsValid(target)) then return nil end
    local anim = {
        target = target, 
        property = property, 
        startValue = target[property] or 0,
        endValue = endValue, 
        duration = duration or 0.3, 
        startTime = CurTime(), 
        easing = easing or "OutQuart"
    }
    table.insert(Animations, anim)
    return anim
end

local function UpdateAnimations()
    for i = #Animations, 1, -1 do
        local anim = Animations[i]
        if not anim.target or (type(anim.target) == "Panel" and not IsValid(anim.target)) then
            table.remove(Animations, i)
            continue
        end
        local progress = math.Clamp((CurTime() - anim.startTime) / anim.duration, 0, 1)
        local easedProgress = EasingFunctions[anim.easing] and EasingFunctions[anim.easing](progress) or progress
        anim.target[anim.property] = Lerp(easedProgress, anim.startValue, anim.endValue)
        if progress >= 1 then table.remove(Animations, i) end
    end
end

-- Modern UI Framework
local LotteryUI = {}
LotteryUI.Frame = nil
LotteryUI.IsOpen = false
LotteryUI.CurrentTab = "dashboard"
LotteryUI.SoundEnabled = true
LotteryUI.CurrentPage = 1
LotteryUI.ItemsPerPage = 6
LotteryUI.TotalPages = 1
LotteryUI.FilterMap = "all"
LotteryUI.FilterState = "all"
LotteryUI.SearchQuery = ""
LotteryUI.SortBy = "newest"
LotteryUI.Theme = "dark" -- New theme option
LotteryUI.AnimationSpeed = 1.0 -- Animation speed multiplier
LotteryUI.BlurBackground = true -- Blur background option
LotteryUI.CardStyle = "modern" -- Card style option

-- Assign to global Lottery.UI for compatibility
Lottery.UI = LotteryUI

-- Enhanced utility functions
local function DrawRoundedBox(radius, x, y, w, h, color)
    draw.RoundedBox(radius, x, y, w, h, color)
end

local function DrawOutlinedRoundedBox(radius, x, y, w, h, color, thickness)
    surface.SetDrawColor(color)
    surface.DrawOutlinedRect(x, y, w, h, thickness or 1)
end

-- Draw a gradient box
local function DrawGradientBox(x, y, w, h, colorFrom, colorTo, horizontal)
    local vertices = {}
    
    if horizontal then
        vertices[1] = { x = x, y = y, u = 0, v = 0, color = colorFrom }
        vertices[2] = { x = x + w, y = y, u = 1, v = 0, color = colorTo }
        vertices[3] = { x = x + w, y = y + h, u = 1, v = 1, color = colorTo }
        vertices[4] = { x = x, y = y + h, u = 0, v = 1, color = colorFrom }
    else
        vertices[1] = { x = x, y = y, u = 0, v = 0, color = colorFrom }
        vertices[2] = { x = x + w, y = y, u = 1, v = 0, color = colorFrom }
        vertices[3] = { x = x + w, y = y + h, u = 1, v = 1, color = colorTo }
        vertices[4] = { x = x, y = y + h, u = 0, v = 1, color = colorTo }
    end
    
    surface.DrawPoly(vertices)
end

-- Draw a rounded gradient box
local function DrawRoundedGradientBox(radius, x, y, w, h, colorFrom, colorTo, horizontal)
    -- First draw a rounded box as mask
    render.SetStencilEnable(true)
    render.SetStencilWriteMask(255)
    render.SetStencilTestMask(255)
    render.SetStencilReferenceValue(1)
    render.SetStencilCompareFunction(STENCIL_ALWAYS)
    render.SetStencilPassOperation(STENCIL_REPLACE)
    render.SetStencilFailOperation(STENCIL_KEEP)
    render.SetStencilZFailOperation(STENCIL_KEEP)
    
    draw.RoundedBox(radius, x, y, w, h, Color(255, 255, 255))
    
    render.SetStencilCompareFunction(STENCIL_EQUAL)
    
    -- Draw gradient inside the mask
    DrawGradientBox(x, y, w, h, colorFrom, colorTo, horizontal)
    
    render.SetStencilEnable(false)
end

-- Modern Button Component with hover and click effects
local function CreateModernButton(parent, text, x, y, w, h, callback, style)
    style = style or {}
    local btn = vgui.Create("DButton", parent)
    btn:SetPos(x, y); btn:SetSize(w, h); btn:SetText("")
    btn.HoverAlpha = 0; btn.PressAlpha = 0
    btn.TextColor = style.textColor or Colors.TextPrimary
    btn.BackgroundColor = style.backgroundColor or Colors.Primary
    btn.BorderRadius = style.borderRadius or 6
    btn.Icon = style.icon
    btn.IconSize = style.iconSize or 16
    btn.IconOffset = style.iconOffset or 0
    btn.Gradient = style.gradient
    
    btn.Paint = function(self, w, h)
        if self.Gradient then
            DrawRoundedGradientBox(self.BorderRadius, 0, 0, w, h, Colors.Gradient1, Colors.Gradient2, true)
        else
            DrawRoundedBox(self.BorderRadius, 0, 0, w, h, self.BackgroundColor)
        end
        
        if self.HoverAlpha > 0 then 
            DrawRoundedBox(self.BorderRadius, 0, 0, w, h, Color(255, 255, 255, self.HoverAlpha * 30)) 
        end
        
        if self.PressAlpha > 0 then 
            DrawRoundedBox(self.BorderRadius, 0, 0, w, h, Color(0, 0, 0, self.PressAlpha * 30)) 
        end
        
        if self.Icon then
            surface.SetDrawColor(255, 255, 255, 255)
            surface.SetMaterial(Material(self.Icon))
            surface.DrawTexturedRect(self.IconOffset + 10, h/2 - self.IconSize/2, self.IconSize, self.IconSize)
            draw.SimpleText(text, "LotteryFont_Medium", self.IconOffset + 20 + self.IconSize, h/2, self.TextColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        else
            draw.SimpleText(text, "LotteryFont_Medium", w/2, h/2, self.TextColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
    
    btn.OnCursorEntered = function(self) 
        CreateAnimation(self, "HoverAlpha", 1, 0.2 / LotteryUI.AnimationSpeed) 
        if LotteryUI.SoundEnabled then surface.PlaySound("ui/buttonrollover.wav") end 
    end
    
    btn.OnCursorExited = function(self) 
        CreateAnimation(self, "HoverAlpha", 0, 0.2 / LotteryUI.AnimationSpeed) 
    end
    
    btn.DoClick = function(self)
        CreateAnimation(self, "PressAlpha", 1, 0.1 / LotteryUI.AnimationSpeed)
        timer.Simple(0.1 / LotteryUI.AnimationSpeed, function() 
            if IsValid(self) then 
                CreateAnimation(self, "PressAlpha", 0, 0.2 / LotteryUI.AnimationSpeed) 
            end 
        end)
        
        if LotteryUI.SoundEnabled then surface.PlaySound("ui/buttonclick.wav") end
        if callback then callback() end
    end
    
    return btn
end

-- Modern Input Field Component with focus effects
local function CreateModernTextEntry(parent, placeholder, x, y, w, h, numeric)
    local entry = vgui.Create("DTextEntry", parent)
    entry:SetPos(x, y); entry:SetSize(w, h); entry:SetText(""); entry:SetPlaceholderText(placeholder); entry:SetFont("LotteryFont_Medium")
    entry.BorderColor = Colors.Border
    entry.FocusAlpha = 0
    if numeric then entry:SetNumeric(true) end
    
    entry.Paint = function(self, w, h)
        DrawRoundedBox(6, 0, 0, w, h, Colors.CardBg)
        
        -- Focus animation
        if self.FocusAlpha > 0 then
            surface.SetDrawColor(Colors.Primary.r, Colors.Primary.g, Colors.Primary.b, self.FocusAlpha * 255)
            surface.DrawOutlinedRect(0, 0, w, h, 2)
        else
            surface.SetDrawColor(self.BorderColor)
            surface.DrawOutlinedRect(0, 0, w, h, 1)
        end
        
        self:DrawTextEntryText(Colors.TextPrimary, Colors.Primary, Colors.TextPrimary)
    end
    
    entry.OnGetFocus = function(self) 
        CreateAnimation(self, "FocusAlpha", 1, 0.2 / LotteryUI.AnimationSpeed)
    end
    
    entry.OnLoseFocus = function(self) 
        CreateAnimation(self, "FocusAlpha", 0, 0.2 / LotteryUI.AnimationSpeed)
    end
    
    return entry
end

-- Sidebar Button Component with active state and animations
local function CreateSidebarButton(parent, text, icon, tabId, y)
    local btn = vgui.Create("DButton", parent)
    btn:SetPos(10, y); btn:SetSize(180, 46); btn:SetText("")
    btn.HoverAlpha = 0; btn.IsActive = (LotteryUI.CurrentTab == tabId)
    btn.ActiveAlpha = btn.IsActive and 1 or 0
    
    btn.Paint = function(self, w, h)
        -- Background for active or hovered state
        if self.ActiveAlpha > 0 then
            DrawRoundedBox(6, 0, 0, w, h, Color(
                Lerp(self.ActiveAlpha, Colors.CardBg.r, Colors.Primary.r),
                Lerp(self.ActiveAlpha, Colors.CardBg.g, Colors.Primary.g),
                Lerp(self.ActiveAlpha, Colors.CardBg.b, Colors.Primary.b),
                Lerp(self.ActiveAlpha, 0, 50)
            ))
            
            -- Left indicator bar
            surface.SetDrawColor(Colors.Primary)
            surface.DrawRect(0, h/2 - 12, 4, 24)
        elseif self.HoverAlpha > 0 then
            DrawRoundedBox(6, 0, 0, w, h, Color(Colors.Primary.r, Colors.Primary.g, Colors.Primary.b, self.HoverAlpha * 20))
        end
        
        -- Icon
        if icon then
            local iconColor = self.IsActive and Colors.Primary or Colors.TextSecondary
            surface.SetDrawColor(iconColor.r, iconColor.g, iconColor.b, 255)
            surface.SetMaterial(Material(icon))
            surface.DrawTexturedRect(20, h/2 - 8, 16, 16)
        end
        
        -- Text
        local textColor = self.IsActive and Colors.Primary or Colors.TextSecondary
        draw.SimpleText(text, "LotteryFont_Medium", 50, h/2, textColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    
    btn.OnCursorEntered = function(self) 
        if not self.IsActive then 
            CreateAnimation(self, "HoverAlpha", 1, 0.2 / LotteryUI.AnimationSpeed) 
        end
        if LotteryUI.SoundEnabled then surface.PlaySound("ui/buttonrollover.wav") end 
    end
    
    btn.OnCursorExited = function(self) 
        if not self.IsActive then 
            CreateAnimation(self, "HoverAlpha", 0, 0.2 / LotteryUI.AnimationSpeed) 
        end 
    end
    
    btn.DoClick = function(self)
        if LotteryUI.SoundEnabled then surface.PlaySound("ui/buttonclick.wav") end
        
        -- Update all sidebar buttons
        for _, child in pairs(parent:GetChildren()) do
            if child.IsActive ~= nil then
                child.IsActive = false
                CreateAnimation(child, "ActiveAlpha", 0, 0.3 / LotteryUI.AnimationSpeed)
            end
        end
        
        -- Set this button as active
        self.IsActive = true
        CreateAnimation(self, "ActiveAlpha", 1, 0.3 / LotteryUI.AnimationSpeed)
        LotteryUI.CurrentTab = tabId
        LotteryUI:RefreshContent()
    end
    
    if btn.IsActive then
        CreateAnimation(btn, "ActiveAlpha", 1, 0.3 / LotteryUI.AnimationSpeed)
    end
    
    return btn
end

-- Modern Dropdown Component
local function CreateModernDropdown(parent, x, y, w, h, options, defaultValue, onChange)
    local dropdown = vgui.Create("DComboBox", parent)
    dropdown:SetPos(x, y); dropdown:SetSize(w, h); dropdown:SetValue(defaultValue or "Select..."); dropdown:SetFont("LotteryFont_Medium"); dropdown:SetTextColor(Colors.TextPrimary)
    
    for k, v in pairs(options) do dropdown:AddChoice(v, k) end
    
    dropdown.Paint = function(self, w, h)
        DrawRoundedBox(6, 0, 0, w, h, Colors.CardBg)
        DrawOutlinedRoundedBox(6, 0, 0, w, h, Colors.Border, 1)
        
        -- Draw dropdown arrow
        surface.SetDrawColor(Colors.TextSecondary)
        surface.DrawLine(w - 20, h/2 - 3, w - 15, h/2 + 3)
        surface.DrawLine(w - 15, h/2 + 3, w - 10, h/2 - 3)
    end
    
    if onChange then dropdown.OnSelect = function(self, index, text, data) onChange(data, text) end end
    
    return dropdown
end

-- Card Component with hover effects and animations
local function CreateCard(parent, x, y, w, h, content)
    local card = vgui.Create("DPanel", parent)
    card:SetPos(x, y); card:SetSize(w, h)
    card.HoverAlpha = 0
    card.ScaleOffset = 0
    
    card.Paint = function(self, w, h)
        local offset = self.ScaleOffset
        
        -- Scale effect on hover
        if offset > 0 then
            x, y = self:LocalToScreen(0, 0)
            render.SetScissorRect(x - offset, y - offset, x + w + offset*2, y + h + offset*2, true)
        end
        
        -- Background with hover effect
        DrawRoundedBox(8, -offset, -offset, w + offset*2, h + offset*2, Colors.CardBg)
        
        if self.HoverAlpha > 0 then
            DrawRoundedBox(8, -offset, -offset, w + offset*2, h + offset*2, 
                Color(Colors.Primary.r, Colors.Primary.g, Colors.Primary.b, self.HoverAlpha * 20))
            
            -- Subtle border on hover
            surface.SetDrawColor(Colors.Primary.r, Colors.Primary.g, Colors.Primary.b, self.HoverAlpha * 100)
            surface.DrawOutlinedRect(-offset, -offset, w + offset*2, h + offset*2, 1)
        end
        
        if offset > 0 then
            render.SetScissorRect(0, 0, 0, 0, false)
        end
    end
    
    card.OnCursorEntered = function(self)
        CreateAnimation(self, "HoverAlpha", 1, 0.2 / LotteryUI.AnimationSpeed)
        CreateAnimation(self, "ScaleOffset", 2, 0.2 / LotteryUI.AnimationSpeed)
    end
    
    card.OnCursorExited = function(self)
        CreateAnimation(self, "HoverAlpha", 0, 0.2 / LotteryUI.AnimationSpeed)
        CreateAnimation(self, "ScaleOffset", 0, 0.2 / LotteryUI.AnimationSpeed)
    end
    
    if content then content(card) end
    
    return card
end

-- Badge Component
local function CreateBadge(parent, text, x, y, color)
    local badge = vgui.Create("DPanel", parent)
    badge:SetPos(x, y); badge:SetSize(70, 24)
    badge.Paint = function(self, w, h)
        DrawRoundedBox(12, 0, 0, w, h, color or Colors.Primary)
        draw.SimpleText(text, "LotteryFont_Small", w/2, h/2, Colors.TextPrimary, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    return badge
end

-- Tooltip Component
local function CreateTooltip(parent, text)
    parent.OnCursorEntered = function(self)
        if self._originalEntered then self:_originalEntered() end
        
        local x, y = self:LocalToScreen(0, 0)
        local tooltip = vgui.Create("DPanel")
        tooltip:SetSize(200, 40)
        tooltip:SetPos(x, y - 45)
        tooltip.Paint = function(self, w, h)
            DrawRoundedBox(6, 0, 0, w, h, Colors.CardBg)
            draw.SimpleText(text, "LotteryFont_Small", w/2, h/2, Colors.TextPrimary, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            
            -- Draw little arrow pointing down
            surface.SetDrawColor(Colors.CardBg)
            draw.NoTexture()
            surface.DrawPoly({
                {x = w/2 - 8, y = h},
                {x = w/2 + 8, y = h},
                {x = w/2, y = h + 8}
            })
        end
        
        self._tooltip = tooltip
    end
    
    parent.OnCursorExited = function(self)
        if self._originalExited then self:_originalExited() end
        
        if IsValid(self._tooltip) then
            self._tooltip:Remove()
        end
    end
    
    parent._originalEntered = parent.OnCursorEntered
    parent._originalExited = parent.OnCursorExited
end

-- Main UI Creation with blur effect and animations
function LotteryUI:Create()
    if IsValid(self.Frame) then self.Frame:Remove() end
    
    self.Frame = vgui.Create("DFrame")
    self.Frame:SetSize(1280, 800)
    self.Frame:Center()
    self.Frame:SetTitle("")
    self.Frame:SetDraggable(true)
    self.Frame:ShowCloseButton(false)
    self.Frame:MakePopup()
    self.Frame.BackgroundAlpha = 0
    self.Frame.ContentAlpha = 0
    
    CreateAnimation(self.Frame, "BackgroundAlpha", 255, 0.5 / self.AnimationSpeed)
    CreateAnimation(self.Frame, "ContentAlpha", 255, 0.7 / self.AnimationSpeed, "OutExpo")
    
    self.Frame.Paint = function(self, w, h)
        -- Background with blur effect
        Derma_DrawBackgroundBlur(self, 0)
        draw.RoundedBox(8, 0, 0, w, h, Color(Colors.Background.r, Colors.Background.g, Colors.Background.b, self.BackgroundAlpha))
        
        -- Header bar
        DrawRoundedBox(0, 200, 0, w - 200, 60, Colors.CardBg)
        
        -- Header title with subtle animation
        local titleX = 220 + math.sin(CurTime() * 2) * 2
        draw.SimpleText("Lottery System", "LotteryFont_Large", titleX, 30, Colors.TextPrimary, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        
        -- Current time
        local timeStr = os.date("%H:%M:%S", os.time())
        draw.SimpleText(timeStr, "LotteryFont_Medium", w - 20, 30, Colors.TextSecondary, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end
    
    -- Close button with hover effect
    local closeBtn = CreateModernButton(self.Frame, "", self.Frame:GetWide() - 50, 15, 30, 30, 
        function() self:Close() end, 
        {backgroundColor = Colors.Danger, borderRadius = 15}
    )
    closeBtn.Paint = function(self, w, h)
        DrawRoundedBox(15, 0, 0, w, h, Colors.Danger)
        
        if self.HoverAlpha > 0 then 
            DrawRoundedBox(15, 0, 0, w, h, Color(255, 255, 255, self.HoverAlpha * 30)) 
        end
        
        -- X icon
        surface.SetDrawColor(Colors.TextPrimary)
        surface.DrawLine(10, 10, w - 10, h - 10)
        surface.DrawLine(w - 10, 10, 10, h - 10)
    end
    
    -- Content panel with fade-in animation
    self.ContentPanel = vgui.Create("DPanel", self.Frame)
    self.ContentPanel:SetPos(200, 60)
    self.ContentPanel:SetSize(self.Frame:GetWide() - 200, self.Frame:GetTall() - 60)
    self.ContentPanel.Paint = function(self, w, h) 
        draw.RoundedBox(0, 0, 0, w, h, Colors.Background) 
    end
    self.ContentPanel.Alpha = 0
    CreateAnimation(self.ContentPanel, "Alpha", 255, 0.5 / self.AnimationSpeed, "OutExpo")
    
    self:CreateSidebar()
    self:RefreshContent()
    self.IsOpen = true
end

-- Create sidebar with modern styling
function LotteryUI:CreateSidebar()
    if IsValid(self.Sidebar) then self.Sidebar:Remove() end
    
    self.Sidebar = vgui.Create("DPanel", self.Frame)
    self.Sidebar:SetPos(0, 0)
    self.Sidebar:SetSize(200, self.Frame:GetTall())
    self.Sidebar.Paint = function(self, w, h) 
        draw.RoundedBox(0, 0, 0, w, h, Colors.Sidebar) 
    end
    
    -- Logo panel with subtle animation
    local logoPanel = vgui.Create("DPanel", self.Sidebar)
    logoPanel:SetPos(0, 0)
    logoPanel:SetSize(200, 60)
    logoPanel.Paint = function(self, w, h)
        draw.RoundedBox(0, 0, 0, w, h, Colors.CardBg)
        
        -- Animated logo
        local pulseSize = 16 + math.sin(CurTime() * 2) * 2
        local iconX = 30 - pulseSize/2 + 8
        local iconY = h/2 - pulseSize/2
        
        -- Glow effect
        surface.SetDrawColor(Colors.Primary.r, Colors.Primary.g, Colors.Primary.b, 50 + math.sin(CurTime() * 2) * 20)
        surface.SetMaterial(Material("icon16/money_add.png"))
        surface.DrawTexturedRect(iconX - 2, iconY - 2, pulseSize + 4, pulseSize + 4)
        
        -- Icon
        surface.SetDrawColor(Colors.Primary)
        surface.SetMaterial(Material("icon16/money_add.png"))
        surface.DrawTexturedRect(iconX, iconY, pulseSize, pulseSize)
        
        -- Text
        draw.SimpleText("LOTTERY", "LotteryFont_Medium", 100, h/2, Colors.TextPrimary, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    
    -- Navigation items with improved spacing and organization
    local navItems = {
        {text = "Dashboard", icon = Icons.Dashboard, id = "dashboard"},
        {text = "Active Lotteries", icon = Icons.Lotteries, id = "lotteries"},
        {text = "History", icon = Icons.History, id = "history"},
        {text = "Leaderboard", icon = Icons.Leaderboard, id = "leaderboard"},
        {text = "Calendar", icon = Icons.Calendar, id = "calendar"},
        {text = "Settings", icon = Icons.Settings, id = "settings"}
    }
    
    for i, item in ipairs(navItems) do 
        CreateSidebarButton(self.Sidebar, item.text, item.icon, item.id, 70 + (i-1) * 56) 
    end
    
    -- User info panel
    local userPanel = vgui.Create("DPanel", self.Sidebar)
    userPanel:SetPos(10, self.Sidebar:GetTall() - 100)
    userPanel:SetSize(180, 60)
    userPanel.Paint = function(self, w, h)
        DrawRoundedBox(6, 0, 0, w, h, Colors.CardBg)
        
        -- Avatar circle
        local avatarSize = 40
        local avatarX = 15
        local avatarY = h/2 - avatarSize/2
        
        -- Draw avatar background
        draw.RoundedBox(avatarSize/2, avatarX, avatarY, avatarSize, avatarSize, Colors.Primary)
        
        -- User icon
        surface.SetDrawColor(Colors.TextPrimary)
        surface.SetMaterial(Material(Icons.User))
        surface.DrawTexturedRect(avatarX + avatarSize/2 - 8, avatarY + avatarSize/2 - 8, 16, 16)
        
        -- Player name
        local name = LocalPlayer():Nick()
        if #name > 12 then name = string.sub(name, 1, 10) .. "..." end
        draw.SimpleText(name, "LotteryFont_Medium", avatarX + avatarSize + 10, h/2 - 8, Colors.TextPrimary, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        
        -- Player money if DarkRP exists
        if DarkRP then
            local money = DarkRP.formatMoney(LocalPlayer():getDarkRPVar("money") or 0)
            draw.SimpleText(money, "LotteryFont_Small", avatarX + avatarSize + 10, h/2 + 8, Colors.Success, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end
    
    -- Version info
    local versionPanel = vgui.Create("DPanel", self.Sidebar)
    versionPanel:SetPos(10, self.Sidebar:GetTall() - 30)
    versionPanel:SetSize(180, 20)
    versionPanel.Paint = function(self, w, h) 
        draw.SimpleText("Lottery System v2.0", "LotteryFont_Small", w/2, h/2, Colors.TextSecondary, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) 
    end
end

-- Content Management with tab system
function LotteryUI:RefreshContent()
    if not IsValid(self.ContentPanel) then return end
    
    -- Fade out current content
    for _, child in pairs(self.ContentPanel:GetChildren()) do
        if IsValid(child) then
            local alpha = child.Alpha or 255
            CreateAnimation(child, "Alpha", 0, 0.2 / self.AnimationSpeed)
            timer.Simple(0.2 / self.AnimationSpeed, function()
                if IsValid(child) then child:Remove() end
            end)
        end
    end
    
    -- Wait for fade out, then create new content
    timer.Simple(0.25 / self.AnimationSpeed, function()
        if not IsValid(self.ContentPanel) then return end
        
        -- Create new content based on current tab
        if self.CurrentTab == "dashboard" then self:CreateDashboardTab()
        elseif self.CurrentTab == "lotteries" then self:CreateLotteriesTab()
        elseif self.CurrentTab == "history" then self:CreateHistoryTab()
        elseif self.CurrentTab == "leaderboard" then self:CreateLeaderboardTab()
        elseif self.CurrentTab == "calendar" then self:CreateCalendarTab()
        elseif self.CurrentTab == "settings" then self:CreateSettingsTab()
        end
    end)
end

-- Data Fetching Functions
function LotteryUI:GetGlobalStats()
    local stats = {active_lotteries = 0, total_prize_pool = 0, tickets_sold = 0, winners_today = 0}
    if not LOTTERY or not LOTTERY.State then return stats end
    
    if LOTTERY.State.active_lotteries then
        stats.active_lotteries = table.Count(LOTTERY.State.active_lotteries)
        for _, lottery in pairs(LOTTERY.State.active_lotteries) do
            stats.total_prize_pool = stats.total_prize_pool + (lottery.prize_pool or 0)
            if lottery.entries then 
                for _, entries in pairs(lottery.entries) do 
                    stats.tickets_sold = stats.tickets_sold + entries 
                end 
            end
        end
    end
    
    if LOTTERY.State.global_stats then 
        stats.winners_today = LOTTERY.State.global_stats.winners_today or 0 
    end
    
    return stats
end

function LotteryUI:GetFilteredLotteries()
    local allLotteries = {}
    if not LOTTERY or not LOTTERY.State or not LOTTERY.State.active_lotteries then return {} end
    
    for lottery_type, lottery_data in pairs(LOTTERY.State.active_lotteries) do
        local config = LOTTERY.Types and LOTTERY.Types[lottery_type] or {}
        table.insert(allLotteries, {
            id = lottery_type, 
            name = config.name or lottery_type, 
            enabled = lottery_data.enabled ~= false,
            created = os.date("%Y-%m-%d %H:%M", lottery_data.start_time or 0), 
            prize = lottery_data.prize_pool or 0,
            entry_cost = config.entry_cost or 0, 
            time_left = (lottery_data.end_time or 0) - CurTime(),
            map = game.GetMap(), 
            participants = lottery_data.participant_count or 0, 
            vip_only = config.vip_only or false,
            warning = (lottery_data.end_time or 0) - CurTime() < 300 and "Ending soon" or nil
        })
    end
    
    local filtered = {}
    for _, lottery in ipairs(allLotteries) do
        local matchesMap = self.FilterMap == "all" or lottery.map == self.FilterMap
        local matchesState = self.FilterState == "all" or 
                            (self.FilterState == "enabled" and lottery.enabled) or 
                            (self.FilterState == "disabled" and not lottery.enabled)
        local matchesSearch = self.SearchQuery == "" or 
                             string.find(string.lower(lottery.name or ""), string.lower(self.SearchQuery or ""))
        
        if matchesMap and matchesState and matchesSearch then 
            table.insert(filtered, lottery) 
        end
    end
    
    table.sort(filtered, function(a, b)
        if self.SortBy == "prize_high" then return (a.prize or 0) > (b.prize or 0)
        elseif self.SortBy == "prize_low" then return (a.prize or 0) < (b.prize or 0)
        elseif self.SortBy == "oldest" then return (a.created or "") < (b.created or "")
        else return (a.created or "") > (b.created or "") end
    end)
    
    return filtered
end

function LotteryUI:GetLotteryHistory() 
    return LOTTERY and LOTTERY.History or {} 
end

function LotteryUI:GetLeaderboardData(type) 
    return LOTTERY and LOTTERY.Leaderboard and LOTTERY.Leaderboard[type] or {} 
end

function LotteryUI:GetScheduledLotteries()
    local scheduledLotteries = {}
    if not LOTTERY or not LOTTERY.State or not LOTTERY.State.scheduled_lotteries then return {} end
    
    for lottery_type, start_time in pairs(LOTTERY.State.scheduled_lotteries) do
        local config = LOTTERY.Types and LOTTERY.Types[lottery_type] or {}
        table.insert(scheduledLotteries, {
            id = lottery_type, 
            name = config.name or lottery_type, 
            start_time = start_time,
            time_until = start_time - CurTime(), 
            prize = config.base_prize or 0,
            entry_cost = config.entry_cost or 0, 
            map = game.GetMap()
        })
    end
    
    return scheduledLotteries
end

-- Dashboard Tab with modern card layout and animations
function LotteryUI:CreateDashboardTab()
    local panel = self.ContentPanel
    
    -- Header with search and actions
    local headerPanel = vgui.Create("DPanel", panel)
    headerPanel:SetPos(20, 20)
    headerPanel:SetSize(panel:GetWide() - 40, 60)
    headerPanel.Alpha = 0
    CreateAnimation(headerPanel, "Alpha", 255, 0.5 / self.AnimationSpeed, "OutExpo")
    
    headerPanel.Paint = function(self, w, h)
        draw.RoundedBox(8, 0, 0, w, h, Colors.CardBg)
        draw.SimpleText("Dashboard", "LotteryFont_Large", 20, h/2, Color(Colors.TextPrimary.r, Colors.TextPrimary.g, Colors.TextPrimary.b, self.Alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText("Overview of the lottery system", "LotteryFont_Medium", 220, h/2, Color(Colors.TextSecondary.r, Colors.TextSecondary.g, Colors.TextSecondary.b, self.Alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    
    -- Stats cards with animations
    local stats = self:GetGlobalStats()
    local statCards = {
        {title = "Active Lotteries", value = tostring(stats.active_lotteries), icon = Icons.Lotteries, color = Colors.Primary},
        {title = "Total Prize Pool", value = DarkRP and DarkRP.formatMoney(stats.total_prize_pool) or "$" .. stats.total_prize_pool, icon = Icons.Prize, color = Colors.Success},
        {title = "Tickets Sold Today", value = tostring(stats.tickets_sold), icon = Icons.Ticket, color = Colors.Warning},
        {title = "Winners Today", value = tostring(stats.winners_today), icon = Icons.Leaderboard, color = Colors.Danger}
    }
    
    for i, stat in ipairs(statCards) do
        local x = 20 + ((i-1) % 2) * (panel:GetWide()/2 - 15)
        local y = 100 + math.floor((i-1) / 2) * 100
        
        local card = vgui.Create("DPanel", panel)
        card:SetPos(x, y)
        card:SetSize(panel:GetWide()/2 - 40, 80)
        card.Alpha = 0
        card.SlideOffset = 50
        
        -- Staggered animations
        CreateAnimation(card, "Alpha", 255, 0.5 / self.AnimationSpeed, "OutExpo")
        CreateAnimation(card, "SlideOffset", 0, 0.6 / self.AnimationSpeed, "OutBack")
        
        card.Paint = function(self, w, h)
            local xOffset = self.SlideOffset
            
            draw.RoundedBox(8, 0, 0, w, h, Colors.CardBg)
            
            -- Icon with glow effect
            local iconSize = 24
            local iconX = 20
            local iconY = h/2 - iconSize/2
            
            -- Glow
            surface.SetDrawColor(stat.color.r, stat.color.g, stat.color.b, 50 + math.sin(CurTime() * 2) * 20)
            surface.SetMaterial(Material(stat.icon))
            surface.DrawTexturedRect(iconX - 2, iconY - 2, iconSize + 4, iconSize + 4)
            
            -- Icon
            surface.SetDrawColor(stat.color.r, stat.color.g, stat.color.b, self.Alpha)
            surface.SetMaterial(Material(stat.icon))
            surface.DrawTexturedRect(iconX, iconY, iconSize, iconSize)
            
            -- Text
            draw.SimpleText(stat.title, "LotteryFont_Medium", 60, 25, Color(Colors.TextSecondary.r, Colors.TextSecondary.g, Colors.TextSecondary.b, self.Alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(stat.value, "LotteryFont_Large", 60, 55, Color(Colors.TextPrimary.r, Colors.TextPrimary.g, Colors.TextPrimary.b, self.Alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end
    
    -- Recent activity panel with animated entries
    local activityPanel = vgui.Create("DPanel", panel)
    activityPanel:SetPos(20, 300)
    activityPanel:SetSize(panel:GetWide() - 40, 200)
    activityPanel.Alpha = 0
    CreateAnimation(activityPanel, "Alpha", 255, 0.6 / self.AnimationSpeed, "OutExpo")
    
    activityPanel.Paint = function(self, w, h)
        draw.RoundedBox(8, 0, 0, w, h, Colors.CardBg)
        draw.SimpleText("Recent Activity", "LotteryFont_Medium", 20, 20, Color(Colors.TextPrimary.r, Colors.TextPrimary.g, Colors.TextPrimary.b, self.Alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    
    -- Modern activity list
    local activityList = vgui.Create("DListView", activityPanel)
    activityList:SetPos(20, 50)
    activityList:SetSize(activityPanel:GetWide() - 40, 140)
    activityList:SetMultiSelect(false)
    activityList:AddColumn("Time")
    activityList:AddColumn("Player")
    activityList:AddColumn("Action")
    activityList:AddColumn("Lottery")
    
    -- Style the list
    activityList.Paint = function(self, w, h)
        draw.RoundedBox(6, 0, 0, w, h, Colors.Background)
    end
    
    -- Override header paint
    for _, column in pairs(activityList.Columns) do
        column.Header:SetTextColor(Colors.TextPrimary)
        column.Header.Paint = function(self, w, h)
            draw.RoundedBox(0, 0, 0, w, h, Colors.CardBg)
        end
    end
    
    local history = self:GetLotteryHistory()
    if history and #history > 0 then
        for i = 1, math.min(5, #history) do
            local entry = history[i]
            local line = activityList:AddLine(
                os.date("%H:%M", entry.timestamp or 0),
                entry.winner_name or "N/A",
                "Won " .. (DarkRP and DarkRP.formatMoney(entry.prize_amount or 0) or "$" .. (entry.prize_amount or 0)),
                entry.lottery_type or "Unknown"
            )
            
            -- Style the line
            line.Paint = function(self, w, h)
                if self:IsSelected() then
                    draw.RoundedBox(0, 0, 0, w, h, Color(Colors.Primary.r, Colors.Primary.g, Colors.Primary.b, 50))
                elseif self:IsHovered() then
                    draw.RoundedBox(0, 0, 0, w, h, Color(Colors.Primary.r, Colors.Primary.g, Colors.Primary.b, 20))
                elseif self.m_iID % 2 == 1 then
                    draw.RoundedBox(0, 0, 0, w, h, Color(Colors.Background.r + 10, Colors.Background.g + 10, Colors.Background.b + 10))
                end
            end
            
            -- Style the columns
            for _, column in pairs(line.Columns) do
                column:SetTextColor(Colors.TextPrimary)
            end
        end
    else
        local line = activityList:AddLine("--", "No recent activity", "", "")
        line.Paint = function(self, w, h)
            draw.RoundedBox(0, 0, 0, w, h, Color(Colors.Background.r + 10, Colors.Background.g + 10, Colors.Background.b + 10))
        end
        
        for _, column in pairs(line.Columns) do
            column:SetTextColor(Colors.TextSecondary)
        end
    end
    
    -- Upcoming draws panel
    local drawsPanel = vgui.Create("DPanel", panel)
    drawsPanel:SetPos(20, 520)
    drawsPanel:SetSize(panel:GetWide() - 40, panel:GetTall() - 540)
    drawsPanel.Alpha = 0
    CreateAnimation(drawsPanel, "Alpha", 255, 0.7 / self.AnimationSpeed, "OutExpo")
    
    drawsPanel.Paint = function(self, w, h)
        draw.RoundedBox(8, 0, 0, w, h, Colors.CardBg)
        draw.SimpleText("Upcoming Draws", "LotteryFont_Medium", 20, 20, Color(Colors.TextPrimary.r, Colors.TextPrimary.g, Colors.TextPrimary.b, self.Alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    
    -- Modern draws list
    local drawsList = vgui.Create("DListView", drawsPanel)
    drawsList:SetPos(20, 50)
    drawsList:SetSize(drawsPanel:GetWide() - 40, drawsPanel:GetTall() - 60)
    drawsList:SetMultiSelect(false)
    drawsList:AddColumn("Lottery")
    drawsList:AddColumn("Time Remaining")
    drawsList:AddColumn("Prize Pool")
    drawsList:AddColumn("Entries")
    
    -- Style the list
    drawsList.Paint = function(self, w, h)
        draw.RoundedBox(6, 0, 0, w, h, Colors.Background)
    end
    
    -- Override header paint
    for _, column in pairs(drawsList.Columns) do
        column.Header:SetTextColor(Colors.TextPrimary)
        column.Header.Paint = function(self, w, h)
            draw.RoundedBox(0, 0, 0, w, h, Colors.CardBg)
        end
    end
    
    local scheduled = self:GetScheduledLotteries()
    if scheduled and #scheduled > 0 then
        table.sort(scheduled, function(a, b) return (a.time_until or 0) < (b.time_until or 0) end)
        for i = 1, math.min(5, #scheduled) do
            local lottery = scheduled[i]
            local line = drawsList:AddLine(
                lottery.name or "Unknown",
                Lottery.FormatTime(lottery.time_until or 0),
                DarkRP and DarkRP.formatMoney(lottery.prize or 0) or "$" .. (lottery.prize or 0),
                "0"
            )
            
            -- Style the line
            line.Paint = function(self, w, h)
                if self:IsSelected() then
                    draw.RoundedBox(0, 0, 0, w, h, Color(Colors.Primary.r, Colors.Primary.g, Colors.Primary.b, 50))
                elseif self:IsHovered() then
                    draw.RoundedBox(0, 0, 0, w, h, Color(Colors.Primary.r, Colors.Primary.g, Colors.Primary.b, 20))
                elseif self.m_iID % 2 == 1 then
                    draw.RoundedBox(0, 0, 0, w, h, Color(Colors.Background.r + 10, Colors.Background.g + 10, Colors.Background.b + 10))
                end
            end
            
            -- Style the columns
            for _, column in pairs(line.Columns) do
                column:SetTextColor(Colors.TextPrimary)
            end
        end
    else
        local line = drawsList:AddLine("No upcoming draws", "--", "--", "--")
        line.Paint = function(self, w, h)
            draw.RoundedBox(0, 0, 0, w, h, Color(Colors.Background.r + 10, Colors.Background.g + 10, Colors.Background.b + 10))
        end
        
        for _, column in pairs(line.Columns) do
            column:SetTextColor(Colors.TextSecondary)
        end
    end
    
    -- Refresh button with animation
    local refreshBtn = CreateModernButton(headerPanel, "Refresh", headerPanel:GetWide() - 120, 15, 100, 30, function()
        if LOTTERY.Client and LOTTERY.Client.RequestData then LOTTERY.Client:RequestData() end
        
        -- Show refresh animation
        local notification = vgui.Create("DPanel")
        notification:SetSize(200, 40)
        notification:SetPos(ScrW() / 2 - 100, ScrH() - 100)
        notification.Alpha = 0
        notification.LifeTime = CurTime() + 2
        
        CreateAnimation(notification, "Alpha", 255, 0.3 / self.AnimationSpeed)
        
        notification.Paint = function(self, w, h)
            local timeLeft = self.LifeTime - CurTime()
            if timeLeft <= 0 then
                CreateAnimation(self, "Alpha", 0, 0.3 / LotteryUI.AnimationSpeed)
                timer.Simple(0.3 / LotteryUI.AnimationSpeed, function()
                    if IsValid(self) then self:Remove() end
                end)
                return
            end
            
            draw.RoundedBox(8, 0, 0, w, h, Color(Colors.Primary.r, Colors.Primary.g, Colors.Primary.b, self.Alpha))
            
            -- Spinner animation
            local centerX, centerY = w - 30, h/2
            local radius = 8
            local segments = 8
            local startAngle = (CurTime() * 360) % 360
            
            for i = 0, segments - 1 do
                local angle = math.rad(startAngle + i * (360 / segments))
                local alpha = 255 - (i * (255 / segments))
                
                surface.SetDrawColor(255, 255, 255, alpha * (self.Alpha / 255))
                surface.DrawRect(
                    centerX + math.cos(angle) * radius - 2,
                    centerY + math.sin(angle) * radius - 2,
                    4, 4
                )
            end
            
            draw.SimpleText("Refreshing dashboard...", "LotteryFont_Medium", 20, h/2, Color(255, 255, 255, self.Alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        
        timer.Simple(0.5 / self.AnimationSpeed, function() 
            if IsValid(self) then self:RefreshContent() end 
        end)
    end, {backgroundColor = Colors.Primary, icon = Icons.Refresh, iconOffset = 5})
    
    -- Create lottery button for admins
    if LocalPlayer():IsAdmin() then
        local createBtn = CreateModernButton(headerPanel, "New Lottery", headerPanel:GetWide() - 250, 15, 120, 30, function()
            self:CreateNewLottery()
        end, {backgroundColor = Colors.Success, icon = Icons.New, iconOffset = 5})
    end
end

-- Lotteries Tab with modern card grid and filters
function LotteryUI:CreateLotteriesTab()
    local panel = self.ContentPanel
    
    -- Header with search and filters
    local headerPanel = vgui.Create("DPanel", panel)
    headerPanel:SetPos(20, 20)
    headerPanel:SetSize(panel:GetWide() - 40, 60)
    headerPanel.Alpha = 0
    CreateAnimation(headerPanel, "Alpha", 255, 0.5 / self.AnimationSpeed, "OutExpo")
    
    headerPanel.Paint = function(self, w, h)
        draw.RoundedBox(8, 0, 0, w, h, Colors.CardBg)
        draw.SimpleText("Active Lotteries", "LotteryFont_Large", 20, h/2, Color(Colors.TextPrimary.r, Colors.TextPrimary.g, Colors.TextPrimary.b, self.Alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    
    -- Search box
    local searchBox = CreateModernTextEntry(headerPanel, "Search lotteries...", 220, 15, 200, 30)
    searchBox.OnChange = function(self)
        LotteryUI.SearchQuery = self:GetValue()
        LotteryUI:RefreshLotteries()
    end
    
    -- Filter dropdown
    local filterOptions = {
        ["all"] = "All States",
        ["enabled"] = "Enabled Only",
        ["disabled"] = "Disabled Only"
    }
    
    local filterDropdown = CreateModernDropdown(headerPanel, 430, 15, 150, 30, filterOptions, "All States", function(value)
        LotteryUI.FilterState = value
        LotteryUI:RefreshLotteries()
    end)
    
    -- Sort dropdown
    local sortOptions = {
        ["newest"] = "Newest First",
        ["oldest"] = "Oldest First",
        ["prize_high"] = "Highest Prize",
        ["prize_low"] = "Lowest Prize"
    }
    
    local sortDropdown = CreateModernDropdown(headerPanel, 590, 15, 150, 30, sortOptions, "Newest First", function(value)
        LotteryUI.SortBy = value
        LotteryUI:RefreshLotteries()
    end)
    
    -- Refresh button
    local refreshBtn = CreateModernButton(headerPanel, "Refresh", headerPanel:GetWide() - 120, 15, 100, 30, function()
        if LOTTERY.Client and LOTTERY.Client.RequestData then LOTTERY.Client:RequestData() end
        
        -- Show refresh animation
        local notification = vgui.Create("DPanel")
        notification:SetSize(200, 40)
        notification:SetPos(ScrW() / 2 - 100, ScrH() - 100)
        notification.Alpha = 0
        notification.LifeTime = CurTime() + 2
        
        CreateAnimation(notification, "Alpha", 255, 0.3 / self.AnimationSpeed)
        
        notification.Paint = function(self, w, h)
            local timeLeft = self.LifeTime - CurTime()
            if timeLeft <= 0 then
                CreateAnimation(self, "Alpha", 0, 0.3 / LotteryUI.AnimationSpeed)
                timer.Simple(0.3 / LotteryUI.AnimationSpeed, function()
                    if IsValid(self) then self:Remove() end
                end)
                return
            end
            
            draw.RoundedBox(8, 0, 0, w, h, Color(Colors.Primary.r, Colors.Primary.g, Colors.Primary.b, self.Alpha))
            
            -- Spinner animation
            local centerX, centerY = w - 30, h/2
            local radius = 8
            local segments = 8
            local startAngle = (CurTime() * 360) % 360
            
            for i = 0, segments - 1 do
                local angle = math.rad(startAngle + i * (360 / segments))
                local alpha = 255 - (i * (255 / segments))
                
                surface.SetDrawColor(255, 255, 255, alpha * (self.Alpha / 255))
                surface.DrawRect(
                    centerX + math.cos(angle) * radius - 2,
                    centerY + math.sin(angle) * radius - 2,
                    4, 4
                )
            end
            
            draw.SimpleText("Refreshing lotteries...", "LotteryFont_Medium", 20, h/2, Color(255, 255, 255, self.Alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        
        timer.Simple(0.5 / self.AnimationSpeed, function() 
            if IsValid(self) then self:RefreshLotteries() end 
        end)
    end, {backgroundColor = Colors.Primary, icon = Icons.Refresh, iconOffset = 5})
    
    -- Lottery container with scroll
    self.LotteryContainer = vgui.Create("DScrollPanel", panel)
    self.LotteryContainer:SetPos(20, 90)
    self.LotteryContainer:SetSize(panel:GetWide() - 40, panel:GetTall() - 150)
    self.LotteryContainer.Paint = function() end
    
    -- Custom scrollbar
    local scrollbar = self.LotteryContainer:GetVBar()
    scrollbar:SetWide(8)
    
    function scrollbar:Paint(w, h)
        draw.RoundedBox(4, 0, 0, w, h, Color(Colors.Background.r + 10, Colors.Background.g + 10, Colors.Background.b + 10))
    end
    
    function scrollbar.btnUp:Paint(w, h)
        draw.RoundedBox(4, 2, 2, w-4, h-4, Colors.CardBg)
    end
    
    function scrollbar.btnDown:Paint(w, h)
        draw.RoundedBox(4, 2, 2, w-4, h-4, Colors.CardBg)
    end
    
    function scrollbar.btnGrip:Paint(w, h)
        draw.RoundedBox(4, 2, 0, w-4, h, Colors.Primary)
    end
    
    -- Request data if needed
    if not LOTTERY.State or not LOTTERY.State.active_lotteries then 
        if LOTTERY.Client and LOTTERY.Client.RequestData then 
            LOTTERY.Client:RequestData() 
        end 
    end
    
    self:RefreshLotteries()
    
    -- Pagination controls
    local paginationPanel = vgui.Create("DPanel", panel)
    paginationPanel:SetPos(panel:GetWide() / 2 - 100, panel:GetTall() - 50)
    paginationPanel:SetSize(200, 40)
    paginationPanel.Paint = function() end
    
    local prevBtn = CreateModernButton(paginationPanel, "<", 0, 5, 40, 30, function()
        if LotteryUI.CurrentPage > 1 then
            LotteryUI.CurrentPage = LotteryUI.CurrentPage - 1
            LotteryUI:RefreshLotteries()
        end
    end, {backgroundColor = Colors.CardBg})
    
    local pageLabel = vgui.Create("DLabel", paginationPanel)
    pageLabel:SetPos(50, 5)
    pageLabel:SetSize(100, 30)
    pageLabel:SetFont("LotteryFont_Medium")
    pageLabel:SetTextColor(Colors.TextPrimary)
    pageLabel:SetContentAlignment(5) -- Center
    
    local nextBtn = CreateModernButton(paginationPanel, ">", 160, 5, 40, 30, function()
        if LotteryUI.CurrentPage < LotteryUI.TotalPages then
            LotteryUI.CurrentPage = LotteryUI.CurrentPage + 1
            LotteryUI:RefreshLotteries()
        end
    end, {backgroundColor = Colors.CardBg})
    
    -- Update page label
    local function UpdatePageLabel()
        pageLabel:SetText("Page " .. LotteryUI.CurrentPage .. " of " .. LotteryUI.TotalPages)
    end
    
    -- Initial update
    UpdatePageLabel()
    
    -- Create lottery button for admins
    if LocalPlayer():IsAdmin() then
        local createBtn = CreateModernButton(headerPanel, "New Lottery", headerPanel:GetWide() - 250, 15, 120, 30, function()
            self:CreateNewLottery()
        end, {backgroundColor = Colors.Success, icon = Icons.New, iconOffset = 5})
    end
end

-- Modern Lottery Card Component
local function CreateLotteryCard(parent, data, x, y)
    local card = vgui.Create("DPanel", parent)
    card:SetPos(x, y)
    card:SetSize(380, 220)
    card.HoverAlpha = 0
    card.ScaleOffset = 0
    card.Data = data
    card.Alpha = 0
    card.SlideOffset = 50
    
    -- Staggered animations
    CreateAnimation(card, "Alpha", 255, 0.5 / LotteryUI.AnimationSpeed, "OutExpo")
    CreateAnimation(card, "SlideOffset", 0, 0.6 / LotteryUI.AnimationSpeed, "OutBack")
    
    card.Paint = function(self, w, h)
        local xOffset = self.SlideOffset
        local offset = self.ScaleOffset
        
        -- Scale effect on hover
        if offset > 0 then
            x, y = self:LocalToScreen(0, 0)
            render.SetScissorRect(x - offset, y - offset, x + w + offset*2, y + h + offset*2, true)
        end
        
        -- Background with hover effect
        DrawRoundedBox(8, -offset, -offset, w + offset*2, h + offset*2, Colors.CardBg)
        
        if self.HoverAlpha > 0 then
            DrawRoundedBox(8, -offset, -offset, w + offset*2, h + offset*2, 
                Color(Colors.Primary.r, Colors.Primary.g, Colors.Primary.b, self.HoverAlpha * 20))
            
            -- Subtle border on hover
            surface.SetDrawColor(Colors.Primary.r, Colors.Primary.g, Colors.Primary.b, self.HoverAlpha * 100)
            surface.DrawOutlinedRect(-offset, -offset, w + offset*2, h + offset*2, 1)
        end
        
        -- Get real lottery data from server
        local lotteryName = data.type and string.upper(data.type) .. " LOTTERY" or "LOTTERY"
        local isActive = data.active and data.endTime and data.endTime > CurTime()
        local timeLeft = data.endTime and math.max(0, data.endTime - CurTime()) or 0
        local participantCount = data.entries and table.Count(data.entries) or 0
        local ticketPrice = data.ticketPrice or data.entry_cost or 100
        
        -- Calculate real prize pool
        local prizePool = data.prizePool or 0
        if prizePool == 0 and data.entries then
            for steamID, tickets in pairs(data.entries) do
                prizePool = prizePool + (tickets * ticketPrice)
            end
        end
        
        -- Check if player has already joined
        local playerSteamID = LocalPlayer():SteamID()
        local playerJoined = data.entries and data.entries[playerSteamID] ~= nil
        local playerTickets = data.entries and data.entries[playerSteamID] or 0
        
        -- Title with alpha animation
        draw.SimpleText(lotteryName, "LotteryFont_Medium", 20, 20, 
            Color(Colors.TextPrimary.r, Colors.TextPrimary.g, Colors.TextPrimary.b, self.Alpha), 
            TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        
        -- Status indicator with real data
        local statusColor = isActive and Colors.Success or Colors.Danger
        local statusText = isActive and "ACTIVE" or "ENDED"
        
        -- Special status for ending soon
        if isActive and timeLeft < 300 and timeLeft > 0 then
            local pulse = math.sin(CurTime() * 4) * 0.5 + 0.5
            statusColor = Color(
                Lerp(pulse, Colors.Warning.r, Colors.Danger.r),
                Lerp(pulse, Colors.Warning.g, Colors.Danger.g),
                Lerp(pulse, Colors.Warning.b, Colors.Danger.b)
            )
            statusText = "ENDING SOON"
        end
        
        draw.RoundedBox(12, w - 110, 15, 95, 30, 
            Color(statusColor.r, statusColor.g, statusColor.b, self.Alpha))
        draw.SimpleText(statusText, "LotteryFont_Small", w - 62, 30, 
            Color(Colors.TextPrimary.r, Colors.TextPrimary.g, Colors.TextPrimary.b, self.Alpha), 
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        
        -- Creation/Start time
        local startTime = data.startTime and os.date("%m/%d %H:%M", data.startTime) or "Unknown"
        draw.SimpleText("Started: " .. startTime, "LotteryFont_Small", 20, 50, 
            Color(Colors.TextSecondary.r, Colors.TextSecondary.g, Colors.TextSecondary.b, self.Alpha), 
            TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        
        -- Prize pool with icon
        surface.SetDrawColor(Colors.Primary.r, Colors.Primary.g, Colors.Primary.b, self.Alpha)
        surface.SetMaterial(Material(Icons.Prize))
        surface.DrawTexturedRect(20, 75, 16, 16)
        
        local prizeText = DarkRP and DarkRP.formatMoney(prizePool) or "$" .. string.Comma(prizePool)
        draw.SimpleText("Prize Pool: " .. prizeText, "LotteryFont_Medium", 45, 83, 
            Color(Colors.Primary.r, Colors.Primary.g, Colors.Primary.b, self.Alpha), 
            TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        
        -- Entry cost with icon
        surface.SetDrawColor(Colors.TextSecondary.r, Colors.TextSecondary.g, Colors.TextSecondary.b, self.Alpha)
        surface.SetMaterial(Material(Icons.Ticket))
        surface.DrawTexturedRect(20, 105, 16, 16)
        
        local costText = DarkRP and DarkRP.formatMoney(ticketPrice) or "$" .. string.Comma(ticketPrice)
        draw.SimpleText("Entry Cost: " .. costText, "LotteryFont_Small", 45, 113, 
            Color(Colors.TextSecondary.r, Colors.TextSecondary.g, Colors.TextSecondary.b, self.Alpha), 
            TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        
        -- Participants with icon
        surface.SetDrawColor(Colors.TextSecondary.r, Colors.TextSecondary.g, Colors.TextSecondary.b, self.Alpha)
        surface.SetMaterial(Material(Icons.User))
        surface.DrawTexturedRect(20, 135, 16, 16)
        
        local participantText = participantCount .. " player" .. (participantCount == 1 and "" or "s")
        if playerJoined then
            participantText = participantText .. " (You: " .. playerTickets .. " ticket" .. (playerTickets == 1 and "" or "s") .. ")"
        end
        
        draw.SimpleText("Players: " .. participantText, "LotteryFont_Small", 45, 143, 
            Color(Colors.TextSecondary.r, Colors.TextSecondary.g, Colors.TextSecondary.b, self.Alpha), 
            TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        
        -- Time remaining with icon and pulsing effect for low time
        local timeColor = Colors.TextSecondary
        if timeLeft > 0 and timeLeft < 300 then
            local pulse = math.abs(math.sin(CurTime() * 3)) * 0.5 + 0.5
            timeColor = Color(
                Lerp(pulse, Colors.TextSecondary.r, Colors.Warning.r),
                Lerp(pulse, Colors.TextSecondary.g, Colors.Warning.g),
                Lerp(pulse, Colors.TextSecondary.b, Colors.Warning.b)
            )
        end
        
        surface.SetDrawColor(timeColor.r, timeColor.g, timeColor.b, self.Alpha)
        surface.SetMaterial(Material(Icons.Time))
        surface.DrawTexturedRect(200, 105, 16, 16)
        
        local timeText = "ENDED"
        if timeLeft > 0 then
            timeText = Lottery.FormatTime(timeLeft)
        elseif not data.endTime then
            timeText = "No time limit"
        end
        
        draw.SimpleText("Time: " .. timeText, "LotteryFont_Small", 225, 113, 
            Color(timeColor.r, timeColor.g, timeColor.b, self.Alpha), 
            TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        
        -- Winner announcement if lottery ended
        if not isActive and data.winner then
            local winnerName = data.winner.name or "Unknown"
            local winAmount = data.winner.amount or prizePool
            
            draw.RoundedBox(6, 200, 135, 160, 25, 
                Color(Colors.Success.r, Colors.Success.g, Colors.Success.b, self.Alpha * 0.8))
            
            local winText = winnerName .. " won " .. (DarkRP and DarkRP.formatMoney(winAmount) or "$" .. string.Comma(winAmount))
            draw.SimpleText("Winner: " .. winText, "LotteryFont_Small", 280, 147, 
                Color(Colors.TextPrimary.r, Colors.TextPrimary.g, Colors.TextPrimary.b, self.Alpha), 
                TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        
        -- Warning messages
        local warningMsg = nil
        if not isActive and timeLeft <= 0 then
            warningMsg = "LOTTERY ENDED"
        elseif not isActive then
            warningMsg = "NOT ACTIVE"
        elseif timeLeft < 60 and timeLeft > 0 then
            warningMsg = "ENDING SOON!"
        elseif playerJoined then
            warningMsg = "ALREADY JOINED"
        end
        
        if warningMsg then
            local pulse = math.abs(math.sin(CurTime() * 3)) * 0.5 + 0.5
            local warningColor = Color(
                Lerp(pulse, Colors.Danger.r * 0.7, Colors.Danger.r),
                Lerp(pulse, Colors.Danger.g * 0.7, Colors.Danger.g),
                Lerp(pulse, Colors.Danger.b * 0.7, Colors.Danger.b),
                self.Alpha
            )
            
            draw.RoundedBox(6, w/2 - 80, h - 45, 160, 35, warningColor)
            draw.SimpleText(warningMsg, "LotteryFont_Medium", w/2, h - 27, 
                Color(Colors.TextPrimary.r, Colors.TextPrimary.g, Colors.TextPrimary.b, self.Alpha), 
                TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        
        -- VIP/Premium indicator
        if data.type == "premium" or data.vip_only then
            local vipColor = Color(138, 43, 226, self.Alpha)
            draw.RoundedBox(6, w - 60, 55, 45, 25, vipColor)
            draw.SimpleText("VIP", "LotteryFont_Small", w - 37, 67, 
                Color(Colors.TextPrimary.r, Colors.TextPrimary.g, Colors.TextPrimary.b, self.Alpha), 
                TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        
        -- Lottery type indicator
        if data.type then
            local typeColors = {
                daily = Colors.Primary,
                mega = Color(255, 215, 0), -- Gold
                speed = Colors.Danger,
                premium = Color(138, 43, 226), -- Purple
            }
            
            local typeColor = typeColors[data.type] or Colors.Accent1
            draw.RoundedBox(4, 200, 75, 4, 20, Color(typeColor.r, typeColor.g, typeColor.b, self.Alpha))
        end
        
        if offset > 0 then
            render.SetScissorRect(0, 0, 0, 0, false)
        end
    end
    
    card.OnCursorEntered = function(self)
        CreateAnimation(self, "HoverAlpha", 1, 0.2 / LotteryUI.AnimationSpeed)
        CreateAnimation(self, "ScaleOffset", 2, 0.2 / LotteryUI.AnimationSpeed)
    end
    
    card.OnCursorExited = function(self)
        CreateAnimation(self, "HoverAlpha", 0, 0.2 / LotteryUI.AnimationSpeed)
        CreateAnimation(self, "ScaleOffset", 0, 0.2 / LotteryUI.AnimationSpeed)
    end
    
    -- Action buttons with real functionality
    local isActive = data.active and data.endTime and data.endTime > CurTime()
    local playerJoined = data.entries and data.entries[LocalPlayer():SteamID()] ~= nil
    
    -- Join button
    local joinBtn = CreateModernButton(card, playerJoined and "JOINED" or "JOIN", 20, 170, 100, 35, function()
        if not playerJoined and isActive then
            -- Send join request to server
            net.Start("Lottery_JoinLottery")
            net.WriteString(data.type or "unknown")
            net.SendToServer()
        end
    end, {
        backgroundColor = playerJoined and Colors.TextSecondary or (isActive and Colors.Primary or Colors.Danger),
        gradient = not playerJoined and isActive
    })
    
    -- Disable join button if already joined or lottery ended
    if playerJoined or not isActive then
        joinBtn:SetEnabled(false)
    end
    
    -- Info/Details button
    local infoBtn = CreateModernButton(card, "DETAILS", 130, 170, 100, 35, function()
        LotteryUI:ShowLotteryDetails(data)
    end, {backgroundColor = Colors.CardBg, textColor = Colors.Primary})
    
    -- Admin toggle button (only for admins)
    if LocalPlayer():IsAdmin() or LocalPlayer():IsSuperAdmin() then
        local toggleBtn = CreateModernButton(card, isActive and "END" or "START", 240, 170, 120, 35, function()
            -- Send admin command to server
            net.Start("Lottery_AdminToggle")
            net.WriteString(data.type or "unknown")
            net.WriteBool(not isActive)
            net.SendToServer()
        end, {backgroundColor = isActive and Colors.Danger or Colors.Success})
    else
        -- Reposition buttons for non-admins
        joinBtn:SetPos(70, 170)
        infoBtn:SetPos(190, 170)
    end
    
    return card
end


-- Refresh lottery cards with animations
function LotteryUI:RefreshLotteries()
    if not IsValid(self.LotteryContainer) then return end
    
    -- Clear with fade-out animation
    for _, child in pairs(self.LotteryContainer:GetChildren()) do
        if IsValid(child) then
            CreateAnimation(child, "Alpha", 0, 0.2 / self.AnimationSpeed)
            timer.Simple(0.2 / self.AnimationSpeed, function()
                if IsValid(child) then child:Remove() end
            end)
        end
    end
    
    -- Wait for fade out, then create new cards
    timer.Simple(0.25 / self.AnimationSpeed, function()
        if not IsValid(self.LotteryContainer) then return end
        
        -- Get lottery data (filtered and sorted)
        local lotteries = self:GetFilteredLotteries()
        
        -- Calculate pagination
        local totalItems = #lotteries
        self.TotalPages = math.max(1, math.ceil(totalItems / self.ItemsPerPage))
        self.CurrentPage = math.Clamp(self.CurrentPage, 1, self.TotalPages)
        
        -- Display current page
        local startIndex = (self.CurrentPage - 1) * self.ItemsPerPage + 1
        local endIndex = math.min(startIndex + self.ItemsPerPage - 1, totalItems)
        
        -- Create cards with staggered animations
        for i = startIndex, endIndex do
            local lottery = lotteries[i]
            if lottery then
                local col = (i - startIndex) % 3
                local row = math.floor((i - startIndex) / 3)
                local x = col * 400 + 10
                local y = row * 240 + 10
                
                -- Stagger the creation for a cascade effect
                timer.Simple((i - startIndex) * 0.05 / self.AnimationSpeed, function()
                    if IsValid(self.LotteryContainer) then
                        CreateLotteryCard(self.LotteryContainer, lottery, x, y)
                    end
                end)
            end
        end
        
        -- Show message if no lotteries found
        if #lotteries == 0 then
            local noLotteriesPanel = vgui.Create("DPanel", self.LotteryContainer)
            noLotteriesPanel:SetPos(0, 0)
            noLotteriesPanel:SetSize(self.LotteryContainer:GetWide(), 200)
            noLotteriesPanel.Alpha = 0
            CreateAnimation(noLotteriesPanel, "Alpha", 255, 0.5 / self.AnimationSpeed)
            
            noLotteriesPanel.Paint = function(self, w, h)
                draw.RoundedBox(8, 0, 0, w, h, Colors.CardBg)
                
                -- Empty state illustration
                local centerX, centerY = w/2, h/2 - 20
                local radius = 40
                
                -- Draw ticket icon
                surface.SetDrawColor(Colors.TextSecondary.r, Colors.TextSecondary.g, Colors.TextSecondary.b, self.Alpha * 0.5)
                surface.SetMaterial(Material(Icons.Ticket))
                surface.DrawTexturedRect(centerX - 32, centerY - 32, 64, 64)
                
                draw.SimpleText("No lotteries found", "LotteryFont_Large", w/2, h/2 + 40, 
                    Color(Colors.TextSecondary.r, Colors.TextSecondary.g, Colors.TextSecondary.b, self.Alpha), 
                    TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                
                draw.SimpleText("Try adjusting your filters or create a new lottery", "LotteryFont_Medium", w/2, h/2 + 70, 
                    Color(Colors.TextSecondary.r, Colors.TextSecondary.g, Colors.TextSecondary.b, self.Alpha * 0.7), 
                    TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end
        
        -- Update pagination controls
        if IsValid(panel) then
            local pageLabel = panel:GetChildren()[5]:GetChildren()[2] -- Get the page label
            if IsValid(pageLabel) then
                pageLabel:SetText("Page " .. self.CurrentPage .. " of " .. self.TotalPages)
            end
        end
    end)
end

-- History Tab with timeline visualization
function LotteryUI:CreateHistoryTab()
    local panel = self.ContentPanel
    
    -- Header
    local headerPanel = vgui.Create("DPanel", panel)
    headerPanel:SetPos(20, 20)
    headerPanel:SetSize(panel:GetWide() - 40, 60)
    headerPanel.Alpha = 0
    CreateAnimation(headerPanel, "Alpha", 255, 0.5 / self.AnimationSpeed, "OutExpo")
    
    headerPanel.Paint = function(self, w, h)
        draw.RoundedBox(8, 0, 0, w, h, Colors.CardBg)
        draw.SimpleText("Lottery History", "LotteryFont_Large", 20, h/2, 
            Color(Colors.TextPrimary.r, Colors.TextPrimary.g, Colors.TextPrimary.b, self.Alpha), 
            TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    
    -- Refresh button
    local refreshBtn = CreateModernButton(headerPanel, "Refresh", headerPanel:GetWide() - 120, 15, 100, 30, function()
        if LOTTERY.Client and LOTTERY.Client.RequestHistory then 
            LOTTERY.Client:RequestHistory() 
        end
        
        -- Show refresh animation
        local notification = vgui.Create("DPanel")
        notification:SetSize(200, 40)
        notification:SetPos(ScrW() / 2 - 100, ScrH() - 100)
        notification.Alpha = 0
        notification.LifeTime = CurTime() + 2
        
        CreateAnimation(notification, "Alpha", 255, 0.3 / self.AnimationSpeed)
        
        notification.Paint = function(self, w, h)
            local timeLeft = self.LifeTime - CurTime()
            if timeLeft <= 0 then
                CreateAnimation(self, "Alpha", 0, 0.3 / LotteryUI.AnimationSpeed)
                timer.Simple(0.3 / LotteryUI.AnimationSpeed, function()
                    if IsValid(self) then self:Remove() end
                end)
                return
            end
            
            draw.RoundedBox(8, 0, 0, w, h, Color(Colors.Primary.r, Colors.Primary.g, Colors.Primary.b, self.Alpha))
            
            -- Spinner animation
            local centerX, centerY = w - 30, h/2
            local radius = 8
            local segments = 8
            local startAngle = (CurTime() * 360) % 360
            
            for i = 0, segments - 1 do
                local angle = math.rad(startAngle + i * (360 / segments))
                local alpha = 255 - (i * (255 / segments))
                
                surface.SetDrawColor(255, 255, 255, alpha * (self.Alpha / 255))
                surface.DrawRect(
                    centerX + math.cos(angle) * radius - 2,
                    centerY + math.sin(angle) * radius - 2,
                    4, 4
                )
            end
            
            draw.SimpleText("Refreshing history...", "LotteryFont_Medium", 20, h/2, Color(255, 255, 255, self.Alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        
        timer.Simple(0.5 / self.AnimationSpeed, function() 
            if IsValid(self) then self:RefreshHistoryContent() end 
        end)
    end, {backgroundColor = Colors.Primary, icon = Icons.Refresh, iconOffset = 5})
    
    -- Filter options
    local filterPanel = vgui.Create("DPanel", panel)
    filterPanel:SetPos(20, 90)
    filterPanel:SetSize(panel:GetWide() - 40, 50)
    filterPanel.Alpha = 0
    CreateAnimation(filterPanel, "Alpha", 255, 0.6 / self.AnimationSpeed, "OutExpo")
    
    filterPanel.Paint = function(self, w, h)
        draw.RoundedBox(8, 0, 0, w, h, Colors.CardBg)
    end
    
    -- Search box
    local searchBox = CreateModernTextEntry(filterPanel, "Search history...", 20, 10, 200, 30)
    
    -- Date filter
    local dateOptions = {
        ["all"] = "All Time",
        ["today"] = "Today",
        ["week"] = "This Week",
        ["month"] = "This Month"
    }
    
    local dateDropdown = CreateModernDropdown(filterPanel, 230, 10, 150, 30, dateOptions, "All Time")
    
    -- Sort options
    local sortOptions = {
        ["newest"] = "Newest First",
        ["oldest"] = "Oldest First",
        ["prize_high"] = "Highest Prize",
        ["prize_low"] = "Lowest Prize"
    }
    
    local sortDropdown = CreateModernDropdown(filterPanel, 390, 10, 150, 30, sortOptions, "Newest First")
    
    -- History container
    self.HistoryContainer = vgui.Create("DPanel", panel)
    self.HistoryContainer:SetPos(20, 150)
    self.HistoryContainer:SetSize(panel:GetWide() - 40, panel:GetTall() - 170)
    self.HistoryContainer.Paint = function() end
    
    -- Request history data if needed
    if not LOTTERY.History then 
        if LOTTERY.Client and LOTTERY.Client.RequestHistory then 
            LOTTERY.Client:RequestHistory() 
        end 
    end
    
    self:RefreshHistoryContent()
end

-- Refresh history content with modern styling
function LotteryUI:RefreshHistoryContent()
    if not IsValid(self.HistoryContainer) then return end
    
    -- Clear with fade-out animation
    for _, child in pairs(self.HistoryContainer:GetChildren()) do
        if IsValid(child) then
            CreateAnimation(child, "Alpha", 0, 0.2 / self.AnimationSpeed)
            timer.Simple(0.2 / self.AnimationSpeed, function()
                if IsValid(child) then child:Remove() end
            end)
        end
    end
    
    -- Wait for fade out, then create new content
    timer.Simple(0.25 / self.AnimationSpeed, function()
        if not IsValid(self.HistoryContainer) then return end
        
        -- Modern results list with custom styling
        local resultsList = vgui.Create("DListView", self.HistoryContainer)
        resultsList:SetPos(0, 0)
        resultsList:SetSize(self.HistoryContainer:GetWide(), self.HistoryContainer:GetTall())
        resultsList:SetMultiSelect(false)
        resultsList:AddColumn("Date")
        resultsList:AddColumn("Lottery")
        resultsList:AddColumn("Winner")
        resultsList:AddColumn("Prize")
        resultsList:AddColumn("Participants")
        
        -- Style the list
        resultsList.Paint = function(self, w, h)
            draw.RoundedBox(8, 0, 0, w, h, Colors.Background)
        end
        
        -- Override header paint
        for _, column in pairs(resultsList.Columns) do
            column.Header:SetTextColor(Colors.TextPrimary)
            column.Header.Paint = function(self, w, h)
                draw.RoundedBox(0, 0, 0, w, h, Colors.CardBg)
            end
        end
        
        local history = self:GetLotteryHistory()
        if history and #history > 0 then
            for i, entry in ipairs(history) do
                local line = resultsList:AddLine(
                    os.date("%Y-%m-%d %H:%M", entry.timestamp or 0),
                    entry.lottery_type or "Unknown",
                    entry.winner_name or "N/A",
                    DarkRP and DarkRP.formatMoney(entry.prize_amount or 0) or "$" .. (entry.prize_amount or 0),
                    tostring(entry.participants or 0)
                )
                
                -- Style the line
                line.Paint = function(self, w, h)
                    if self:IsSelected() then
                        draw.RoundedBox(0, 0, 0, w, h, Color(Colors.Primary.r, Colors.Primary.g, Colors.Primary.b, 50))
                    elseif self:IsHovered() then
                        draw.RoundedBox(0, 0, 0, w, h, Color(Colors.Primary.r, Colors.Primary.g, Colors.Primary.b, 20))
                    elseif self.m_iID % 2 == 1 then
                        draw.RoundedBox(0, 0, 0, w, h, Color(Colors.Background.r + 10, Colors.Background.g + 10, Colors.Background.b + 10))
                    end
                end
                
                -- Style the columns
                for _, column in pairs(line.Columns) do
                    column:SetTextColor(Colors.TextPrimary)
                end
                
                -- Highlight recent entries
                if entry.timestamp and (os.time() - entry.timestamp) < 86400 then -- Last 24 hours
                    line.Columns[1]:SetTextColor(Colors.Primary)
                end
            end
        else
            local line = resultsList:AddLine("No history available", "", "", "", "")
            line.Paint = function(self, w, h)
                draw.RoundedBox(0, 0, 0, w, h, Color(Colors.Background.r + 10, Colors.Background.g + 10, Colors.Background.b + 10))
            end
            
            for _, column in pairs(line.Columns) do
                column:SetTextColor(Colors.TextSecondary)
            end
        end
        
        -- Add double-click action to show details
        resultsList.DoDoubleClick = function(_, _, line)
            local lotteryType = line:GetValue(2)
            local winnerName = line:GetValue(3)
            local prize = line:GetValue(4)
            
            -- Create detail popup
            local detailFrame = vgui.Create("DFrame")
            detailFrame:SetSize(500, 400)
            detailFrame:Center()
            detailFrame:SetTitle("")
            detailFrame:MakePopup()
            detailFrame:SetDraggable(true)
            detailFrame:ShowCloseButton(false)
            detailFrame.Alpha = 0
            CreateAnimation(detailFrame, "Alpha", 255, 0.3 / LotteryUI.AnimationSpeed)
            
            detailFrame.Paint = function(self, w, h)
                Derma_DrawBackgroundBlur(self, 0)
                draw.RoundedBox(8, 0, 0, w, h, Color(Colors.Background.r, Colors.Background.g, Colors.Background.b, self.Alpha))
                
                -- Header
                draw.RoundedBox(8, 0, 0, w, 50, Color(Colors.CardBg.r, Colors.CardBg.g, Colors.CardBg.b, self.Alpha))
                draw.SimpleText("Lottery Details", "LotteryFont_Large", 20, 25, Color(Colors.TextPrimary.r, Colors.TextPrimary.g, Colors.TextPrimary.b, self.Alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            
            -- Close button
            local closeBtn = CreateModernButton(detailFrame, "", detailFrame:GetWide() - 40, 10, 30, 30, function()
                CreateAnimation(detailFrame, "Alpha", 0, 0.2 / LotteryUI.AnimationSpeed)
                timer.Simple(0.2 / LotteryUI.AnimationSpeed, function()
                    if IsValid(detailFrame) then detailFrame:Close() end
                end)
            end, {backgroundColor = Colors.Danger, borderRadius = 15})
            
            closeBtn.Paint = function(self, w, h)
                DrawRoundedBox(15, 0, 0, w, h, Colors.Danger)
                
                if self.HoverAlpha > 0 then 
                    DrawRoundedBox(15, 0, 0, w, h, Color(255, 255, 255, self.HoverAlpha * 30)) 
                end
                
                -- X icon
                surface.SetDrawColor(Colors.TextPrimary)
                surface.DrawLine(10, 10, w - 10, h - 10)
                surface.DrawLine(w - 10, 10, 10, h - 10)
            end
            
            -- Content
            local content = vgui.Create("DPanel", detailFrame)
            content:SetPos(20, 60)
            content:SetSize(detailFrame:GetWide() - 40, detailFrame:GetTall() - 80)
            content.Paint = function() end
            
            -- Winner info card
            local winnerCard = vgui.Create("DPanel", content)
            winnerCard:SetPos(0, 0)
            winnerCard:SetSize(content:GetWide(), 100)
            winnerCard.Alpha = 0
            CreateAnimation(winnerCard, "Alpha", 255, 0.4 / LotteryUI.AnimationSpeed, "OutExpo")
            
            winnerCard.Paint = function(self, w, h)
                draw.RoundedBox(8, 0, 0, w, h, Color(Colors.CardBg.r, Colors.CardBg.g, Colors.CardBg.b, self.Alpha))
                
                -- Trophy icon
                surface.SetDrawColor(Colors.Primary.r, Colors.Primary.g, Colors.Primary.b, self.Alpha)
                surface.SetMaterial(Material(Icons.Leaderboard))
                surface.DrawTexturedRect(20, h/2 - 16, 32, 32)
                
                -- Winner name
                draw.SimpleText("Winner:", "LotteryFont_Medium", 70, h/2 - 15, Color(Colors.TextSecondary.r, Colors.TextSecondary.g, Colors.TextSecondary.b, self.Alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(winnerName, "LotteryFont_Large", 70, h/2 + 15, Color(Colors.TextPrimary.r, Colors.TextPrimary.g, Colors.TextPrimary.b, self.Alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                
                -- Prize amount
                draw.SimpleText("Prize:", "LotteryFont_Medium", w - 20, h/2 - 15, Color(Colors.TextSecondary.r, Colors.TextSecondary.g, Colors.TextSecondary.b, self.Alpha), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                draw.SimpleText(prize, "LotteryFont_Large", w - 20, h/2 + 15, Color(Colors.Success.r, Colors.Success.g, Colors.Success.b, self.Alpha), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
            
            -- Lottery info card
            local lotteryCard = vgui.Create("DPanel", content)
            lotteryCard:SetPos(0, 110)
            lotteryCard:SetSize(content:GetWide(), 100)
            lotteryCard.Alpha = 0
            CreateAnimation(lotteryCard, "Alpha", 255, 0.5 / LotteryUI.AnimationSpeed, "OutExpo")
            
            lotteryCard.Paint = function(self, w, h)
                draw.RoundedBox(8, 0, 0, w, h, Color(Colors.CardBg.r, Colors.CardBg.g, Colors.CardBg.b, self.Alpha))
                
                -- Lottery icon
                surface.SetDrawColor(Colors.Primary.r, Colors.Primary.g, Colors.Primary.b, self.Alpha)
                surface.SetMaterial(Material(Icons.Lotteries))
                surface.DrawTexturedRect(20, h/2 - 16, 32, 32)
                
                -- Lottery type
                draw.SimpleText("Lottery Type:", "LotteryFont_Medium", 70, h/2 - 15, Color(Colors.TextSecondary.r, Colors.TextSecondary.g, Colors.TextSecondary.b, self.Alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(lotteryType, "LotteryFont_Large", 70, h/2 + 15, Color(Colors.TextPrimary.r, Colors.TextPrimary.g, Colors.TextPrimary.b, self.Alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                
                -- Date
                draw.SimpleText("Date:", "LotteryFont_Medium", w - 20, h/2 - 15, Color(Colors.TextSecondary.r, Colors.TextSecondary.g, Colors.TextSecondary.b, self.Alpha), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                draw.SimpleText(line:GetValue(1), "LotteryFont_Medium", w - 20, h/2 + 15, Color(Colors.TextPrimary.r, Colors.TextPrimary.g, Colors.TextPrimary.b, self.Alpha), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
            
            -- Participants info
            local participantsCard = vgui.Create("DPanel", content)
            participantsCard:SetPos(0, 220)
            participantsCard:SetSize(content:GetWide(), 100)
            participantsCard.Alpha = 0
            CreateAnimation(participantsCard, "Alpha", 255, 0.6 / LotteryUI.AnimationSpeed, "OutExpo")
            
            participantsCard.Paint = function(self, w, h)
                draw.RoundedBox(8, 0, 0, w, h, Color(Colors.CardBg.r, Colors.CardBg.g, Colors.CardBg.b, self.Alpha))
                
                -- Users icon
                surface.SetDrawColor(Colors.Primary.r, Colors.Primary.g, Colors.Primary.b, self.Alpha)
                surface.SetMaterial(Material(Icons.User))
                surface.DrawTexturedRect(20, h/2 - 16, 32, 32)
                
                -- Participants count
                draw.SimpleText("Participants:", "LotteryFont_Medium", 70, h/2 - 15, Color(Colors.TextSecondary.r, Colors.TextSecondary.g, Colors.TextSecondary.b, self.Alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(line:GetValue(5), "LotteryFont_Large", 70, h/2 + 15, Color(Colors.TextPrimary.r, Colors.TextPrimary.g, Colors.TextPrimary.b, self.Alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                
                -- Win chance
                local participants = tonumber(line:GetValue(5)) or 1
                local winChance = math.Round(100 / participants, 2)
                draw.SimpleText("Win Chance:", "LotteryFont_Medium", w - 20, h/2 - 15, Color(Colors.TextSecondary.r, Colors.TextSecondary.g, Colors.TextSecondary.b, self.Alpha), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
                draw.SimpleText(winChance .. "%", "LotteryFont_Large", w - 20, h/2 + 15, Color(Colors.Primary.r, Colors.Primary.g, Colors.Primary.b, self.Alpha), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
        end
    end)
end

-- Leaderboard Tab with modern visualization
function LotteryUI:CreateLeaderboardTab()
    local panel = self.ContentPanel
    
    -- Header
    local headerPanel = vgui.Create("DPanel", panel)
    headerPanel:SetPos(20, 20)
    headerPanel:SetSize(panel:GetWide() - 40, 60)
    headerPanel.Alpha = 0
    CreateAnimation(headerPanel, "Alpha", 255, 0.5 / self.AnimationSpeed, "OutExpo")
    
    headerPanel.Paint = function(self, w, h)
        draw.RoundedBox(8, 0, 0, w, h, Colors.CardBg)
        draw.SimpleText("Leaderboard", "LotteryFont_Large", 20, h/2, 
            Color(Colors.TextPrimary.r, Colors.TextPrimary.g, Colors.TextPrimary.b, self.Alpha), 
            TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    
    -- Refresh button
    local refreshBtn = CreateModernButton(headerPanel, "Refresh", headerPanel:GetWide() - 120, 15, 100, 30, function()
        if LOTTERY.Client and LOTTERY.Client.RequestLeaderboard then 
            LOTTERY.Client:RequestLeaderboard("wins") 
        end
        
        -- Show refresh animation
        local notification = vgui.Create("DPanel")
        notification:SetSize(200, 40)
        notification:SetPos(ScrW() / 2 - 100, ScrH() - 100)
        notification.Alpha = 0
        notification.LifeTime = CurTime() + 2
        
        CreateAnimation(notification, "Alpha", 255, 0.3 / self.AnimationSpeed)
        
        notification.Paint = function(self, w, h)
            local timeLeft = self.LifeTime - CurTime()
            if timeLeft <= 0 then
                CreateAnimation(self, "Alpha", 0, 0.3 / LotteryUI.AnimationSpeed)
                timer.Simple(0.3 / LotteryUI.AnimationSpeed, function()
                    if IsValid(self) then self:Remove() end
                end)
                return
            end
            
            draw.RoundedBox(8, 0, 0, w, h, Color(Colors.Primary.r, Colors.Primary.g, Colors.Primary.b, self.Alpha))
            
            -- Spinner animation
            local centerX, centerY = w - 30, h/2
            local radius = 8
            local segments = 8
            local startAngle = (CurTime() * 360) % 360
            
            for i = 0, segments - 1 do
                local angle = math.rad(startAngle + i * (360 / segments))
                local alpha = 255 - (i * (255 / segments))
                
                surface.SetDrawColor(255, 255, 255, alpha * (self.Alpha / 255))
                surface.DrawRect(
                    centerX + math.cos(angle) * radius - 2,
                    centerY + math.sin(angle) * radius - 2,
                    4, 4
                )
            end
            
            draw.SimpleText("Refreshing leaderboard...", "LotteryFont_Medium", 20, h/2, Color(255, 255, 255, self.Alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        
        timer.Simple(0.5 / self.AnimationSpeed, function() 
            if IsValid(self) then self:RefreshLeaderboardContent() end 
        end)
    end, {backgroundColor = Colors.Primary, icon = Icons.Refresh, iconOffset = 5})
    
    -- Leaderboard type selector
    local typeOptions = {
        ["wins"] = "Most Wins",
        ["earnings"] = "Highest Earnings",
        ["tickets"] = "Most Tickets Purchased"
    }
    
    local typeDropdown = CreateModernDropdown(headerPanel, 220, 15, 200, 30, typeOptions, "Most Wins", function(value)
        if LOTTERY.Client and LOTTERY.Client.RequestLeaderboard then 
            LOTTERY.Client:RequestLeaderboard(value) 
        end
        
        timer.Simple(0.5 / self.AnimationSpeed, function() 
            if IsValid(self) then self:RefreshLeaderboardContent() end 
        end)
    end)
    
    -- Leaderboard container
    self.LeaderboardContainer = vgui.Create("DPanel", panel)
    self.LeaderboardContainer:SetPos(20, 90)
    self.LeaderboardContainer:SetSize(panel:GetWide() - 40, panel:GetTall() - 110)
    self.LeaderboardContainer.Paint = function() end
    
    -- Request leaderboard data if needed
    if not LOTTERY.Leaderboard or not LOTTERY.Leaderboard["wins"] then
        if LOTTERY.Client and LOTTERY.Client.RequestLeaderboard then
            LOTTERY.Client:RequestLeaderboard("wins")
        end
    end
    
    self:RefreshLeaderboardContent()
end

-- Refresh leaderboard content with modern styling and animations
function LotteryUI:RefreshLeaderboardContent()
    if not IsValid(self.LeaderboardContainer) then return end
    
    -- Clear with fade-out animation
    for _, child in pairs(self.LeaderboardContainer:GetChildren()) do
        if IsValid(child) then
            CreateAnimation(child, "Alpha", 0, 0.2 / self.AnimationSpeed)
            timer.Simple(0.2 / self.AnimationSpeed, function()
                if IsValid(child) then child:Remove() end
            end)
        end
    end
    
    -- Wait for fade out, then create new content
    timer.Simple(0.25 / self.AnimationSpeed, function()
        if not IsValid(self.LeaderboardContainer) then return end
        
        -- Top 3 winners panel
        local topWinnersPanel = vgui.Create("DPanel", self.LeaderboardContainer)
        topWinnersPanel:SetPos(0, 0)
        topWinnersPanel:SetSize(self.LeaderboardContainer:GetWide(), 200)
        topWinnersPanel.Alpha = 0
        CreateAnimation(topWinnersPanel, "Alpha", 255, 0.5 / self.AnimationSpeed, "OutExpo")
        
        topWinnersPanel.Paint = function(self, w, h)
            draw.RoundedBox(8, 0, 0, w, h, Colors.CardBg)
            draw.SimpleText("Top Winners", "LotteryFont_Medium", 20, 20, 
                Color(Colors.TextPrimary.r, Colors.TextPrimary.g, Colors.TextPrimary.b, self.Alpha), 
                TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        
        -- Get leaderboard data
        local leaderboardData = self:GetLeaderboardData("wins")
        
        -- Create podium for top 3
        if leaderboardData and #leaderboardData > 0 then
            -- Calculate positions for the podium
            local podiumWidth = topWinnersPanel:GetWide() - 40
            local podiumPositions = {
                { x = podiumWidth / 2, y = 120, height = 140, place = 1 }, -- 1st place (center)
                { x = podiumWidth / 4, y = 140, height = 100, place = 2 }, -- 2nd place (left)
                { x = 3 * podiumWidth / 4, y = 160, height = 80, place = 3 }  -- 3rd place (right)
            }
            
            -- Draw up to 3 winners on the podium
            for i = 1, math.min(3, #leaderboardData) do
                local entry = leaderboardData[i]
                local pos = podiumPositions[i]
                
                -- Create winner panel with staggered animation
                timer.Simple((i-1) * 0.1 / self.AnimationSpeed, function()
                    if not IsValid(topWinnersPanel) then return end
                    
                    local winnerPanel = vgui.Create("DPanel", topWinnersPanel)
                    winnerPanel:SetPos(pos.x - 60, pos.y - pos.height)
                    winnerPanel:SetSize(120, pos.height)
                    winnerPanel.Alpha = 0
                    winnerPanel.SlideOffset = 50
                    CreateAnimation(winnerPanel, "Alpha", 255, 0.5 / self.AnimationSpeed, "OutExpo")
                    CreateAnimation(winnerPanel, "SlideOffset", 0, 0.6 / self.AnimationSpeed, "OutBack")
                    
                    winnerPanel.Paint = function(self, w, h)
                        local yOffset = self.SlideOffset
                        
                        -- Podium
                        local podiumHeight = 30
                        local podiumColor = i == 1 and Colors.Primary or (i == 2 and Color(120, 120, 120) or Color(160, 100, 60))
                        draw.RoundedBox(4, 0, h - podiumHeight + yOffset, w, podiumHeight, 
                            Color(podiumColor.r, podiumColor.g, podiumColor.b, self.Alpha))
                        
                        -- Place number
                        draw.SimpleText("#" .. pos.place, "LotteryFont_Large", w/2, h - podiumHeight/2 + yOffset, 
                            Color(Colors.TextPrimary.r, Colors.TextPrimary.g, Colors.TextPrimary.b, self.Alpha), 
                            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                        
                        -- Avatar circle
                        local avatarSize = 60
                        local avatarY = h - podiumHeight - avatarSize - 10 + yOffset
                        
                        draw.RoundedBox(avatarSize/2, w/2 - avatarSize/2, avatarY, avatarSize, avatarSize, 
                            Color(Colors.CardBg.r + 20, Colors.CardBg.g + 20, Colors.CardBg.b + 20, self.Alpha))
                        
                        -- User icon
                        surface.SetDrawColor(Colors.TextPrimary.r, Colors.TextPrimary.g, Colors.TextPrimary.b, self.Alpha)
                        surface.SetMaterial(Material(Icons.User))
                        surface.DrawTexturedRect(w/2 - 16, avatarY + avatarSize/2 - 16, 32, 32)
                        
                        -- Player name
                        local name = entry.name or "Unknown"
                        if #name > 12 then name = string.sub(name, 1, 10) .. "..." end
                        draw.SimpleText(name, "LotteryFont_Medium", w/2, avatarY - 10, 
                            Color(Colors.TextPrimary.r, Colors.TextPrimary.g, Colors.TextPrimary.b, self.Alpha), 
                            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                        
                        -- Stats
                        local statsY = avatarY - 40
                        draw.SimpleText("Wins: " .. (entry.times_won or 0), "LotteryFont_Small", w/2, statsY, 
                            Color(Colors.TextSecondary.r, Colors.TextSecondary.g, Colors.TextSecondary.b, self.Alpha), 
                            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                        
                        local earnings = DarkRP and DarkRP.formatMoney(entry.total_winnings or 0) or "$" .. (entry.total_winnings or 0)
                        draw.SimpleText(earnings, "LotteryFont_Small", w/2, statsY - 20, 
                            Color(Colors.Success.r, Colors.Success.g, Colors.Success.b, self.Alpha), 
                            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                    end
                end)
            end
        end
        
        -- Full leaderboard list
        local listPanel = vgui.Create("DPanel", self.LeaderboardContainer)
        listPanel:SetPos(0, 210)
        listPanel:SetSize(self.LeaderboardContainer:GetWide(), self.LeaderboardContainer:GetTall() - 210)
        listPanel.Alpha = 0
        CreateAnimation(listPanel, "Alpha", 255, 0.6 / self.AnimationSpeed, "OutExpo")
        
        listPanel.Paint = function(self, w, h)
            draw.RoundedBox(8, 0, 0, w, h, Colors.CardBg)
            draw.SimpleText("Full Leaderboard", "LotteryFont_Medium", 20, 20, 
                Color(Colors.TextPrimary.r, Colors.TextPrimary.g, Colors.TextPrimary.b, self.Alpha), 
                TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        
        -- Modern leaderboard list
        local list = vgui.Create("DListView", listPanel)
        list:SetPos(20, 50)
        list:SetSize(listPanel:GetWide() - 40, listPanel:GetTall() - 70)
        list:SetMultiSelect(false)
        list:AddColumn("Rank")
        list:AddColumn("Player")
        list:AddColumn("Wins")
        list:AddColumn("Total Winnings")
        
        -- Style the list
        list.Paint = function(self, w, h)
            draw.RoundedBox(6, 0, 0, w, h, Colors.Background)
        end
        
        -- Override header paint
        for _, column in pairs(list.Columns) do
            column.Header:SetTextColor(Colors.TextPrimary)
            column.Header.Paint = function(self, w, h)
                draw.RoundedBox(0, 0, 0, w, h, Colors.CardBg)
            end
        end
        
        if leaderboardData and #leaderboardData > 0 then
            for i, entry in ipairs(leaderboardData) do
                local line = list:AddLine(
                    "#" .. i,
                    entry.name or "Unknown",
                    tostring(entry.times_won or 0),
                    DarkRP and DarkRP.formatMoney(entry.total_winnings or 0) or "$" .. (entry.total_winnings or 0)
                )
                
                -- Style the line
                line.Paint = function(self, w, h)
                    if i <= 3 then
                        local podiumColors = {
                            Colors.Primary,
                            Color(120, 120, 120),
                            Color(160, 100, 60)
                        }
                        draw.RoundedBox(0, 0, 0, w, h, Color(podiumColors[i].r, podiumColors[i].g, podiumColors[i].b, 30))
                    elseif self:IsSelected() then
                        draw.RoundedBox(0, 0, 0, w, h, Color(Colors.Primary.r, Colors.Primary.g, Colors.Primary.b, 50))
                    elseif self:IsHovered() then
                        draw.RoundedBox(0, 0, 0, w, h, Color(Colors.Primary.r, Colors.Primary.g, Colors.Primary.b, 20))
                    elseif self.m_iID % 2 == 1 then
                        draw.RoundedBox(0, 0, 0, w, h, Color(Colors.Background.r + 10, Colors.Background.g + 10, Colors.Background.b + 10))
                    end
                end
                
                -- Style the columns
                for _, column in pairs(line.Columns) do
                    column:SetTextColor(Colors.TextPrimary)
                end
                
                -- Highlight top 3
                if i <= 3 then
                    line.Columns[1]:SetTextColor(i == 1 and Colors.Primary or (i == 2 and Color(180, 180, 180) or Color(200, 140, 100)))
                    line.Columns[1]:SetFont("LotteryFont_Medium")
                end
            end
        else
            local line = list:AddLine("-", "No data available", "-", "-")
            line.Paint = function(self, w, h)
                draw.RoundedBox(0, 0, 0, w, h, Color(Colors.Background.r + 10, Colors.Background.g + 10, Colors.Background.b + 10))
            end
            
            for _, column in pairs(line.Columns) do
                column:SetTextColor(Colors.TextSecondary)
            end
        end
    end)
end

-- Calendar Tab with visual schedule
function LotteryUI:CreateCalendarTab()
    local panel = self.ContentPanel
    
    -- Header
    local headerPanel = vgui.Create("DPanel", panel)
    headerPanel:SetPos(20, 20)
    headerPanel:SetSize(panel:GetWide() - 40, 60)
    headerPanel.Alpha = 0
    CreateAnimation(headerPanel, "Alpha", 255, 0.5 / self.AnimationSpeed, "OutExpo")
    
    headerPanel.Paint = function(self, w, h)
        draw.RoundedBox(8, 0, 0, w, h, Colors.CardBg)
        draw.SimpleText("Lottery Calendar", "LotteryFont_Large", 20, h/2, 
            Color(Colors.TextPrimary.r, Colors.TextPrimary.g, Colors.TextPrimary.b, self.Alpha), 
            TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        
        -- Current date
        local dateStr = os.date("%A, %B %d, %Y", os.time())
        draw.SimpleText(dateStr, "LotteryFont_Medium", w - 20, h/2, 
            Color(Colors.TextSecondary.r, Colors.TextSecondary.g, Colors.TextSecondary.b, self.Alpha), 
            TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end
    
    -- Refresh button
    local refreshBtn = CreateModernButton(headerPanel, "Refresh", headerPanel:GetWide() - 120, 15, 100, 30, function()
        if LOTTERY.Client and LOTTERY.Client.RequestCalendar then
            LOTTERY.Client:RequestCalendar()
        end
        
        -- Show refresh animation
        local notification = vgui.Create("DPanel")
        notification:SetSize(200, 40)
        notification:SetPos(ScrW() / 2 - 100, ScrH() - 100)
        notification.Alpha = 0
        notification.LifeTime = CurTime() + 2
        
        CreateAnimation(notification, "Alpha", 255, 0.3 / self.AnimationSpeed)
        
        notification.Paint = function(self, w, h)
            local timeLeft = self.LifeTime - CurTime()
            if timeLeft <= 0 then
                CreateAnimation(self, "Alpha", 0, 0.3 / LotteryUI.AnimationSpeed)
                timer.Simple(0.3 / LotteryUI.AnimationSpeed, function()
                    if IsValid(self) then self:Remove() end
                end)
                return
            end
            
            draw.RoundedBox(8, 0, 0, w, h, Color(Colors.Primary.r, Colors.Primary.g, Colors.Primary.b, self.Alpha))
            
            -- Spinner animation
            local centerX, centerY = w - 30, h/2
            local radius = 8
            local segments = 8
            local startAngle = (CurTime() * 360) % 360
            
            for i = 0, segments - 1 do
                local angle = math.rad(startAngle + i * (360 / segments))
                local alpha = 255 - (i * (255 / segments))
                
                surface.SetDrawColor(255, 255, 255, alpha * (self.Alpha / 255))
                surface.DrawRect(
                    centerX + math.cos(angle) * radius - 2,
                    centerY + math.sin(angle) * radius - 2,
                    4, 4
                )
            end
            
            draw.SimpleText("Refreshing calendar...", "LotteryFont_Medium", 20, h/2, Color(255, 255, 255, self.Alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        
        timer.Simple(0.5 / self.AnimationSpeed, function() 
            if IsValid(self) then self:RefreshContent() end 
        end)
    end, {backgroundColor = Colors.Primary, icon = Icons.Refresh, iconOffset = 5})
    
    -- Upcoming lotteries panel
    local upcomingPanel = vgui.Create("DPanel", panel)
    upcomingPanel:SetPos(20, 90)
    upcomingPanel:SetSize(panel:GetWide() - 40, 200)
    upcomingPanel.Alpha = 0
    CreateAnimation(upcomingPanel, "Alpha", 255, 0.6 / self.AnimationSpeed, "OutExpo")
    
    upcomingPanel.Paint = function(self, w, h)
        draw.RoundedBox(8, 0, 0, w, h, Colors.CardBg)
        draw.SimpleText("Upcoming Lotteries", "LotteryFont_Medium", 20, 20, 
            Color(Colors.TextPrimary.r, Colors.TextPrimary.g, Colors.TextPrimary.b, self.Alpha), 
            TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    
    -- Timeline visualization for upcoming lotteries
    local timelinePanel = vgui.Create("DPanel", upcomingPanel)
    timelinePanel:SetPos(20, 50)
    timelinePanel:SetSize(upcomingPanel:GetWide() - 40, 130)
    timelinePanel.Paint = function() end
    
    -- Get scheduled lotteries
    local scheduled = self:GetScheduledLotteries()
    if scheduled and #scheduled > 0 then
        -- Sort by time
        table.sort(scheduled, function(a, b) return (a.time_until or 0) < (b.time_until or 0) end)
        
        -- Find the earliest and latest times for scaling
        local earliestTime = math.huge
        local latestTime = 0
        
        for _, lottery in ipairs(scheduled) do
            earliestTime = math.min(earliestTime, lottery.time_until or 0)
            latestTime = math.max(latestTime, lottery.time_until or 0)
        end
        
        -- Ensure we have a reasonable range
        if latestTime - earliestTime < 3600 then -- Less than 1 hour range
            latestTime = earliestTime + 3600
        end
        
        -- Create timeline
        local timeline = vgui.Create("DPanel", timelinePanel)
        timeline:SetPos(0, 0)
        timeline:SetSize(timelinePanel:GetWide(), 40)
        timeline.Alpha = 0
        CreateAnimation(timeline, "Alpha", 255, 0.7 / self.AnimationSpeed, "OutExpo")
        
        timeline.Paint = function(self, w, h)
            -- Draw timeline line
            surface.SetDrawColor(Colors.Border.r, Colors.Border.g, Colors.Border.b, self.Alpha)
            surface.DrawLine(0, h/2, w, h/2)
            
            -- Draw "now" marker
            local nowX = 0
            surface.SetDrawColor(Colors.Primary.r, Colors.Primary.g, Colors.Primary.b, self.Alpha)
            surface.DrawRect(nowX - 2, h/2 - 10, 4, 20)
            draw.SimpleText("Now", "LotteryFont_Small", nowX, h/2 - 15, 
                Color(Colors.Primary.r, Colors.Primary.g, Colors.Primary.b, self.Alpha), 
                TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            
            -- Draw time markers
            local timeRange = latestTime - earliestTime
            local markerCount = 4
            
            for i = 1, markerCount do
                local markerTime = earliestTime + (timeRange * i / markerCount)
                local markerX = w * i / markerCount
                
                surface.SetDrawColor(Colors.TextSecondary.r, Colors.TextSecondary.g, Colors.TextSecondary.b, self.Alpha * 0.5)
                surface.DrawLine(markerX, h/2 - 5, markerX, h/2 + 5)
                
                local timeText = "+" .. Lottery.FormatTime(markerTime)
                draw.SimpleText(timeText, "LotteryFont_Small", markerX, h/2 + 15, 
                    Color(Colors.TextSecondary.r, Colors.TextSecondary.g, Colors.TextSecondary.b, self.Alpha), 
                    TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end
        
        -- Add lottery markers to timeline
        for i, lottery in ipairs(scheduled) do
            if i > 5 then break end -- Limit to 5 for clarity
            
            -- Calculate position on timeline
            local timeRange = latestTime - earliestTime
            local position = (lottery.time_until - earliestTime) / timeRange
            local markerX = position * timelinePanel:GetWide()
            
            -- Create marker with staggered animation
            timer.Simple(0.2 + i * 0.1 / self.AnimationSpeed, function()
                if not IsValid(timelinePanel) then return end
                
                local marker = vgui.Create("DPanel", timelinePanel)
                marker:SetPos(markerX - 15, 40)
                marker:SetSize(30, 80)
                marker.Alpha = 0
                marker.SlideOffset = 20
                CreateAnimation(marker, "Alpha", 255, 0.5 / self.AnimationSpeed, "OutExpo")
                CreateAnimation(marker, "SlideOffset", 0, 0.6 / self.AnimationSpeed, "OutBack")
                
                marker.Paint = function(self, w, h)
                    local yOffset = self.SlideOffset
                    
                    -- Connecting line
                    surface.SetDrawColor(Colors.Primary.r, Colors.Primary.g, Colors.Primary.b, self.Alpha * 0.7)
                    surface.DrawLine(w/2, 0, w/2, 20 + yOffset)
                    
                    -- Marker dot
                    draw.RoundedBox(5, w/2 - 5, 0, 10, 10, 
                        Color(Colors.Primary.r, Colors.Primary.g, Colors.Primary.b, self.Alpha))
                    
                    -- Card background
                    draw.RoundedBox(6, 0, 20 + yOffset, w, h - 20, 
                        Color(Colors.CardBg.r + 10, Colors.CardBg.g + 10, Colors.CardBg.b + 10, self.Alpha))
                    
                    -- Lottery name (abbreviated if needed)
                    local name = lottery.name or "Unknown"
                    if #name > 10 then name = string.sub(name, 1, 8) .. "..." end
                    
                    draw.SimpleText(name, "LotteryFont_Small", w/2, 30 + yOffset, 
                        Color(Colors.TextPrimary.r, Colors.TextPrimary.g, Colors.TextPrimary.b, self.Alpha), 
                        TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                    
                    -- Time until
                    local timeText = Lottery.FormatTime(lottery.time_until or 0)
                    draw.SimpleText(timeText, "LotteryFont_Small", w/2, 50 + yOffset, 
                        Color(Colors.Primary.r, Colors.Primary.g, Colors.Primary.b, self.Alpha), 
                        TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                    
                    -- Prize
                    local prizeText = DarkRP and DarkRP.formatMoney(lottery.prize or 0) or "$" .. (lottery.prize or 0)
                    if #prizeText > 10 then prizeText = string.sub(prizeText, 1, 8) .. "..." end
                    
                    draw.SimpleText(prizeText, "LotteryFont_Small", w/2, 70 + yOffset, 
                        Color(Colors.Success.r, Colors.Success.g, Colors.Success.b, self.Alpha), 
                        TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
                
                -- Add tooltip with full details
                marker:SetTooltip(lottery.name .. "\n" .. 
                                 "Starts in: " .. Lottery.FormatTime(lottery.time_until or 0) .. "\n" ..
                                 "Prize: " .. (DarkRP and DarkRP.formatMoney(lottery.prize or 0) or "$" .. (lottery.prize or 0)) .. "\n" ..
                                 "Entry: " .. (DarkRP and DarkRP.formatMoney(lottery.entry_cost or 0) or "$" .. (lottery.entry_cost or 0)))
            end)
        end
    else
        -- No scheduled lotteries message
        local noScheduledPanel = vgui.Create("DPanel", timelinePanel)
        noScheduledPanel:SetPos(0, 0)
        noScheduledPanel:SetSize(timelinePanel:GetWide(), timelinePanel:GetTall())
        noScheduledPanel.Alpha = 0
        CreateAnimation(noScheduledPanel, "Alpha", 255, 0.7 / self.AnimationSpeed, "OutExpo")
        
        noScheduledPanel.Paint = function(self, w, h)
            -- Empty state illustration
            local centerX, centerY = w/2, h/2
            
            -- Draw calendar icon
            surface.SetDrawColor(Colors.TextSecondary.r, Colors.TextSecondary.g, Colors.TextSecondary.b, self.Alpha * 0.5)
            surface.SetMaterial(Material(Icons.Calendar))
            surface.DrawTexturedRect(centerX - 32, centerY - 32, 64, 64)
            
            draw.SimpleText("No upcoming lotteries scheduled", "LotteryFont_Medium", w/2, h - 20, 
                Color(Colors.TextSecondary.r, Colors.TextSecondary.g, Colors.TextSecondary.b, self.Alpha), 
                TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
    
    -- Weekly schedule grid
    local schedulePanel = vgui.Create("DPanel", panel)
    schedulePanel:SetPos(20, 300)
    schedulePanel:SetSize(panel:GetWide() - 40, panel:GetTall() - 320)
    schedulePanel.Alpha = 0
    CreateAnimation(schedulePanel, "Alpha", 255, 0.7 / self.AnimationSpeed, "OutExpo")
    
    schedulePanel.Paint = function(self, w, h)
        draw.RoundedBox(8, 0, 0, w, h, Colors.CardBg)
        draw.SimpleText("Weekly Schedule", "LotteryFont_Medium", 20, 20, 
            Color(Colors.TextPrimary.r, Colors.TextPrimary.g, Colors.TextPrimary.b, self.Alpha), 
            TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    
    -- Days of the week with modern styling
    local days = {"Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"}
    local dayWidth = (schedulePanel:GetWide() - 40) / 7
    
    for i, day in ipairs(days) do
        -- Highlight current day
        local isToday = os.date("%A") == day
        local bgColor = isToday and Colors.Primary or Colors.CardBg
        local textColor = isToday and Colors.TextPrimary or Colors.TextSecondary
        
        -- Day header with staggered animation
        timer.Simple(0.7 + i * 0.05 / self.AnimationSpeed, function()
            if not IsValid(schedulePanel) then return end
            
            local dayPanel = vgui.Create("DPanel", schedulePanel)
            dayPanel:SetPos(20 + (i-1) * dayWidth, 50)
            dayPanel:SetSize(dayWidth - 10, 40)
            dayPanel.Alpha = 0
            dayPanel.SlideOffset = 20
            CreateAnimation(dayPanel, "Alpha", 255, 0.5 / self.AnimationSpeed, "OutExpo")
            CreateAnimation(dayPanel, "SlideOffset", 0, 0.6 / self.AnimationSpeed, "OutBack")
            
            dayPanel.Paint = function(self, w, h)
                local yOffset = self.SlideOffset
                
                draw.RoundedBox(6, 0, yOffset, w, h - yOffset, 
                    Color(bgColor.r, bgColor.g, bgColor.b, self.Alpha))
                
                draw.SimpleText(day, "LotteryFont_Medium", w/2, h/2 + yOffset/2, 
                    Color(textColor.r, textColor.g, textColor.b, self.Alpha), 
                    TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end)
        
        -- Schedule slots for each day
        local slotsPanel = vgui.Create("DPanel", schedulePanel)
        slotsPanel:SetPos(20 + (i-1) * dayWidth, 100)
        slotsPanel:SetSize(dayWidth - 10, schedulePanel:GetTall() - 120)
        slotsPanel.Alpha = 0
        CreateAnimation(slotsPanel, "Alpha", 255, 0.8 / self.AnimationSpeed, "OutExpo")
        
        slotsPanel.Paint = function(self, w, h)
            draw.RoundedBox(6, 0, 0, w, h, 
                Color(Colors.Background.r + 5, Colors.Background.g + 5, Colors.Background.b + 5, self.Alpha))
            
            -- Time slots
            local slotCount = 6
            local slotHeight = h / slotCount
            
            for j = 1, slotCount do
                local y = (j-1) * slotHeight
                
                -- Slot divider
                if j > 1 then
                    surface.SetDrawColor(Colors.Border.r, Colors.Border.g, Colors.Border.b, self.Alpha * 0.5)
                    surface.DrawLine(5, y, w - 5, y)
                end
                
                -- Time label
                local hour = 6 + (j-1) * 3 -- Starting from 6 AM, every 3 hours
                local timeStr = hour < 12 and hour .. " AM" or (hour == 12 and "12 PM" or (hour - 12) .. " PM")
                
                draw.SimpleText(timeStr, "LotteryFont_Small", 10, y + 15, 
                    Color(Colors.TextSecondary.r, Colors.TextSecondary.g, Colors.TextSecondary.b, self.Alpha * 0.7), 
                    TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
        end
        
        -- Add real lottery events from server data using actual lottery system
        if isToday then
            -- Validate slotsPanel exists and is valid before proceeding
            if not IsValid(slotsPanel) then
                return
            end
            
            -- Store reference to prevent it from being garbage collected
            local parentPanel = slotsPanel
            
            -- Defer all panel creation to avoid layout conflicts
            timer.Simple(0, function()
                if not IsValid(parentPanel) then return end
                
                -- Clear existing children safely
                for _, child in pairs(parentPanel:GetChildren()) do
                    if IsValid(child) then
                        child:Remove()
                    end
                end
                
                local todayEvents = {}
                local eventSlot = 1
                
                -- Get real active lotteries from your lottery system
                if LOTTERY and LOTTERY.ActiveLotteries then
                    for lotteryId, lotteryData in pairs(LOTTERY.ActiveLotteries) do
                        -- Check if lottery is active and for today
                        if lotteryData.active and lotteryData.start_time then
                            local lotteryDate = os.date("*t", lotteryData.start_time)
                            local today = os.date("*t")
                            
                            if lotteryDate.day == today.day and lotteryDate.month == today.month and lotteryDate.year == today.year then
                                -- Get lottery type configuration
                                local lotteryType = LOTTERY.GetLotteryType and LOTTERY.GetLotteryType(lotteryData.type)
                                if lotteryType then
                                    table.insert(todayEvents, {
                                        id = lotteryId,
                                        type = lotteryData.type,
                                        data = lotteryData,
                                        config = lotteryType,
                                        slot = eventSlot
                                    })
                                    eventSlot = eventSlot + 1
                                    
                                    -- Limit to 4 events per day to fit in calendar
                                    if eventSlot > 4 then break end
                                end
                            end
                        end
                    end
                end
                
                -- If no active lotteries, show scheduled ones from config
                if #todayEvents == 0 and LOTTERY and LOTTERY.Config then
                    local currentTime = os.time()
                    local currentHour = tonumber(os.date("%H"))
                    
                    -- Check each lottery type for scheduled times
                    if LOTTERY.Config.LotteryTypes then
                        for typeName, typeConfig in pairs(LOTTERY.Config.LotteryTypes) do
                            if typeConfig.enabled and typeConfig.schedule then
                                -- Check if this lottery type is scheduled for today
                                local todayWday = tonumber(os.date("%w")) -- 0 = Sunday, 1 = Monday, etc.
                                
                                if typeConfig.schedule.days and typeConfig.schedule.days[todayWday] then
                                    -- Check scheduled hours
                                    if typeConfig.schedule.hours then
                                        for _, hour in ipairs(typeConfig.schedule.hours) do
                                            if hour >= currentHour then
                                                table.insert(todayEvents, {
                                                    type = typeName,
                                                    config = typeConfig,
                                                    scheduled_hour = hour,
                                                    slot = eventSlot,
                                                    is_scheduled = true
                                                })
                                                eventSlot = eventSlot + 1
                                                if eventSlot > 4 then break end
                                            end
                                        end
                                    end
                                end
                            end
                            if eventSlot > 4 then break end
                        end
                    end
                end
                
                -- Create a container panel to hold all events
                local containerPanel = vgui.Create("DPanel", parentPanel)
                if not IsValid(containerPanel) then return end
                
                containerPanel:Dock(FILL)
                containerPanel.Paint = function() end -- Transparent
                
                -- Create event panels for real lottery data
                for k, event in ipairs(todayEvents) do
                    timer.Simple(k * 0.05, function()
                        if not IsValid(containerPanel) or not IsValid(parentPanel) then return end
                        
                        local eventPanel = vgui.Create("DPanel", containerPanel)
                        if not IsValid(eventPanel) then return end
                        
                        -- Calculate position based on container size
                        local containerHeight = containerPanel:GetTall()
                        local slotHeight = math.max(50, containerHeight / 6)
                        local yPos = (event.slot - 1) * slotHeight + 5
                        
                        eventPanel:SetPos(5, yPos)
                        eventPanel:SetSize(containerPanel:GetWide() - 10, slotHeight - 10)
                        eventPanel.FadeAlpha = 0
                        eventPanel.SlideOffset = 20
                        eventPanel.eventData = event
                        
                        -- Animation
                        timer.Simple(0.5 + k * 0.1, function()
                            if not IsValid(eventPanel) then return end
                            
                            local animTime = 0.5
                            local startTime = SysTime()
                            
                            local function animatePanel()
                                if not IsValid(eventPanel) then return end
                                
                                local elapsed = SysTime() - startTime
                                local progress = math.min(elapsed / animTime, 1)
                                
                                -- Easing function
                                local eased = 1 - math.pow(1 - progress, 3)
                                
                                eventPanel.FadeAlpha = eased * 255
                                eventPanel.SlideOffset = (1 - eased) * 20
                                
                                if progress < 1 then
                                    timer.Simple(0.01, animatePanel)
                                end
                            end
                            
                            animatePanel()
                        end)
                        
                        eventPanel.Paint = function(pnl, w, h)
                            if not IsValid(pnl) or not pnl.eventData then return end
                            
                            local xOffset = pnl.SlideOffset or 0
                            local eventData = pnl.eventData
                            local config = eventData.config
                            local fadeAlpha = pnl.FadeAlpha or 255
                            
                            -- Safe color handling
                            local eventColor = {r = 100, g = 150, b = 255}
                            if config and config.ui_color and type(config.ui_color) == "table" then
                                eventColor = config.ui_color
                            else
                                local typeColors = {
                                    daily = {r = 100, g = 150, b = 255},
                                    weekly = {r = 255, g = 215, b = 0},
                                    instant = {r = 255, g = 100, b = 100},
                                    jackpot = {r = 138, g = 43, b = 226},
                                }
                                eventColor = typeColors[eventData.type] or eventColor
                            end
                            
                            local colorR = math.Clamp(tonumber(eventColor.r) or 100, 0, 255)
                            local colorG = math.Clamp(tonumber(eventColor.g) or 150, 0, 255)
                            local colorB = math.Clamp(tonumber(eventColor.b) or 255, 0, 255)
                            
                            local bgAlpha = eventData.is_scheduled and 0.1 or 0.2
                            local borderAlpha = eventData.is_scheduled and 0.6 or 1.0
                            
                            local finalBgAlpha = math.Clamp(fadeAlpha * bgAlpha, 0, 255)
                            local finalBorderAlpha = math.Clamp(fadeAlpha * borderAlpha, 0, 255)
                            
                            -- Draw background
                            surface.SetDrawColor(colorR, colorG, colorB, finalBgAlpha)
                            surface.DrawRect(xOffset, 0, w - xOffset, h)
                            
                            -- Draw border
                            surface.SetDrawColor(colorR, colorG, colorB, finalBorderAlpha)
                            surface.DrawRect(xOffset, 0, 4, h)
                            
                            -- Event name
                            local eventName = (config and config.name) or (string.upper(eventData.type) .. " LOTTERY")
                            if eventData.is_scheduled then
                                eventName = eventName .. " (" .. string.format("%02d:00", eventData.scheduled_hour) .. ")"
                            end
                            
                            surface.SetFont("DermaDefault")
                            surface.SetTextColor(255, 255, 255, fadeAlpha)
                            surface.SetTextPos(15 + xOffset, h/2 - 10)
                            surface.DrawText(eventName)
                            
                            -- Prize amount
                            local prizeAmount = 0
                            if eventData.data then
                                prizeAmount = eventData.data.prize_pool or 0
                                if prizeAmount == 0 and eventData.data.entries then
                                    local totalTickets = 0
                                    for playerId, playerData in pairs(eventData.data.entries) do
                                        totalTickets = totalTickets + (playerData.tickets or 1)
                                    end
                                    local ticketPrice = (config and config.ticket_price) or 100
                                    prizeAmount = totalTickets * ticketPrice
                                end
                                if config and config.prize_multiplier then
                                    prizeAmount = prizeAmount * config.prize_multiplier
                                end
                            else
                                prizeAmount = (config and config.base_prize) or 1000
                            end
                            
                            local prizeText = "$" .. string.Comma(prizeAmount)
                            local prizeLabel = eventData.is_scheduled and "Base Prize: " or "Current Pool: "
                            
                            surface.SetTextColor(0, 255, 0, fadeAlpha)
                            surface.SetTextPos(15 + xOffset, h/2 + 5)
                            surface.DrawText(prizeLabel .. prizeText)
                        end
                        
                        -- Click handler
                        eventPanel.OnMousePressed = function(pnl, keyCode)
                            if keyCode == MOUSE_LEFT and IsValid(pnl) and pnl.eventData then
                                if pnl.eventData.data and pnl.eventData.data.active then
                                    if LOTTERY and LOTTERY.JoinLottery then
                                        LOTTERY.JoinLottery(pnl.eventData.id)
                                    end
                                end
                            end
                        end
                    end)
                end
            end)
            
        elseif i == (os.date("*t").wday % 7) + 1 then
            -- Tomorrow's events
            if not IsValid(slotsPanel) then return end
            
            timer.Simple(0.1, function()
                if not IsValid(slotsPanel) then return end
                
                local tomorrowEvents = {}
                
                if LOTTERY and LOTTERY.Config and LOTTERY.Config.LotteryTypes then
                    local tomorrowWday = (tonumber(os.date("%w")) + 1) % 7
                    
                    for typeName, typeConfig in pairs(LOTTERY.Config.LotteryTypes) do
                        if typeConfig.enabled and typeConfig.schedule then
                            if typeConfig.schedule.days and typeConfig.schedule.days[tomorrowWday] then
                                if typeConfig.schedule.hours then
                                    for _, hour in ipairs(typeConfig.schedule.hours) do
                                        table.insert(tomorrowEvents, {
                                            type = typeName,
                                            config = typeConfig,
                                            hour = hour
                                        })
                                    end
                                end
                            end
                        end
                    end
                end
                
                if #tomorrowEvents > 0 then
                    local eventPanel = vgui.Create("DPanel", slotsPanel)
                    if not IsValid(eventPanel) then return end
                    
                    eventPanel:SetPos(5, slotsPanel:GetTall() / 3)
                    eventPanel:SetSize(slotsPanel:GetWide() - 10, 50)
                    eventPanel.FadeAlpha = 0
                    eventPanel.SlideOffset = 20
                    eventPanel.tomorrowEvents = tomorrowEvents
                    
                    -- Simple animation
                    timer.Simple(0.5, function()
                        if not IsValid(eventPanel) then return end
                        
                        local animTime = 0.5
                        local startTime = SysTime()
                        
                        local function animatePanel()
                            if not IsValid(eventPanel) then return end
                            
                            local elapsed = SysTime() - startTime
                            local progress = math.min(elapsed / animTime, 1)
                            local eased = 1 - math.pow(1 - progress, 3)
                            
                            eventPanel.FadeAlpha = eased * 255
                            eventPanel.SlideOffset = (1 - eased) * 20
                            
                            if progress < 1 then
                                timer.Simple(0.01, animatePanel)
                            end
                        end
                        
                        animatePanel()
                    end)
                    
                    eventPanel.Paint = function(pnl, w, h)
                        if not IsValid(pnl) then return end
                        
                        local xOffset = pnl.SlideOffset or 0
                        local fadeAlpha = pnl.FadeAlpha or 255
                        
                        -- Draw background
                        surface.SetDrawColor(255, 165, 0, fadeAlpha * 0.2)
                        surface.DrawRect(xOffset, 0, w - xOffset, h)
                        
                        surface.SetDrawColor(255, 165, 0, fadeAlpha)
                        surface.DrawRect(xOffset, 0, 4, h)
                        
                        local eventCount = #(pnl.tomorrowEvents or {})
                        local eventText = eventCount .. " Event" .. (eventCount == 1 and "" or "s") .. " Tomorrow"
                        
                        surface.SetFont("DermaDefault")
                        surface.SetTextColor(255, 255, 255, fadeAlpha)
                        surface.SetTextPos(15 + xOffset, h/2 - 10)
                        surface.DrawText(eventText)
                        
                        local totalPrize = 0
                        for _, event in ipairs(pnl.tomorrowEvents or {}) do
                            totalPrize = totalPrize + (event.config.base_prize or 1000)
                        end
                        
                        local prizeText = "$" .. string.Comma(totalPrize)
                        surface.SetTextColor(0, 255, 0, fadeAlpha)
                        surface.SetTextPos(15 + xOffset, h/2 + 5)
                        surface.DrawText("Est. Prizes: " .. prizeText)
                    end
                end
            end)
        end
    end
end


function LotteryUI:UpdateLotteryData(lotteryType, lotteryData)
    -- Update your existing lottery cards with real server data
    if IsValid(self.lotteriesScroll) then
        -- Find and update the specific lottery card
        for _, child in pairs(self.lotteriesScroll:GetChildren()) do
            if child.lotteryType == lotteryType then
                child.lotteryData = lotteryData
                -- Trigger repaint
                child:InvalidateLayout(true)
            end
        end
    end
end


-- Settings Tab with modern controls and sections
function LotteryUI:CreateSettingsTab()
    local panel = self.ContentPanel
    
    -- Header
    local headerPanel = vgui.Create("DPanel", panel)
    headerPanel:SetPos(20, 20)
    headerPanel:SetSize(panel:GetWide() - 40, 60)
    headerPanel.Alpha = 0
    CreateAnimation(headerPanel, "Alpha", 255, 0.5 / self.AnimationSpeed, "OutExpo")
    
    headerPanel.Paint = function(self, w, h)
        draw.RoundedBox(8, 0, 0, w, h, Colors.CardBg)
        draw.SimpleText("Settings", "LotteryFont_Large", 20, h/2, 
            Color(Colors.TextPrimary.r, Colors.TextPrimary.g, Colors.TextPrimary.b, self.Alpha), 
            TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    
    -- Settings container with scroll
    local settingsContainer = vgui.Create("DScrollPanel", panel)
    settingsContainer:SetPos(20, 90)
    settingsContainer:SetSize(panel:GetWide() - 40, panel:GetTall() - 110)
    
    -- Custom scrollbar
    local scrollbar = settingsContainer:GetVBar()
    scrollbar:SetWide(8)
    
    function scrollbar:Paint(w, h)
        draw.RoundedBox(4, 0, 0, w, h, Color(Colors.Background.r + 10, Colors.Background.g + 10, Colors.Background.b + 10))
    end
    
    function scrollbar.btnUp:Paint(w, h)
        draw.RoundedBox(4, 2, 2, w-4, h-4, Colors.CardBg)
    end
    
    function scrollbar.btnDown:Paint(w, h)
        draw.RoundedBox(4, 2, 2, w-4, h-4, Colors.CardBg)
    end
    
    function scrollbar.btnGrip:Paint(w, h)
        draw.RoundedBox(4, 2, 0, w-4, h, Colors.Primary)
    end
    
    -- Settings categories with modern styling
    local categories = {
        {
            name = "Interface Settings",
            icon = Icons.Settings,
            settings = {
                {type = "checkbox", name = "Enable Sound Effects", var = "SoundEnabled", default = true},
                {type = "checkbox", name = "Show Notifications", var = "ShowNotifications", default = true},
                {type = "slider", name = "Animation Speed", var = "AnimationSpeed", min = 0.5, max = 2, default = 1, decimals = 1},
                {type = "dropdown", name = "Theme", var = "Theme", options = {
                    ["dark"] = "Dark Theme",
                    ["light"] = "Light Theme",
                    ["contrast"] = "High Contrast"
                }, default = "dark"},
                {type = "checkbox", name = "Blur Background", var = "BlurBackground", default = true}
            }
        },
        {
            name = "Notification Settings",
            icon = Icons.Info,
            settings = {
                {type = "checkbox", name = "Draw Notifications", var = "DrawNotifications", default = true},
                {type = "checkbox", name = "Draw Winners", var = "DrawWinnerNotifications", default = true},
                {type = "checkbox", name = "New Lotteries", var = "NewLotteryNotifications", default = true},
                {type = "checkbox", name = "Ticket Purchase Confirmations", var = "TicketConfirmations", default = true},
                {type = "dropdown", name = "Notification Position", var = "NotificationPosition", options = {
                    ["top_right"] = "Top Right",
                    ["top_left"] = "Top Left",
                    ["bottom_right"] = "Bottom Right",
                    ["bottom_left"] = "Bottom Left",
                    ["center"] = "Center"
                }, default = "bottom_right"}
            }
        }
    }
    
    -- Add admin settings if player is admin
    if LocalPlayer():IsAdmin() then
        table.insert(categories, {
            name = "Admin Settings",
            icon = Icons.User,
            settings = {
                {type = "checkbox", name = "Auto-Start Lotteries", var = "AutoStartLotteries", default = true},
                {type = "checkbox", name = "Log Admin Actions", var = "LogAdminActions", default = true},
                {type = "slider", name = "Default Prize Multiplier", var = "PrizeMultiplier", min = 0.5, max = 2, default = 1, decimals = 1},
                {type = "dropdown", name = "Default Lottery Duration", var = "DefaultDuration", options = {
                    ["300"] = "5 Minutes",
                    ["600"] = "10 Minutes",
                    ["1800"] = "30 Minutes",
                    ["3600"] = "1 Hour",
                    ["7200"] = "2 Hours",
                    ["14400"] = "4 Hours",
                    ["86400"] = "1 Day"
                }, default = "3600"}
            }
        })
    end
    
    local yOffset = 10
    for i, category in ipairs(categories) do
        -- Category header with icon and animation
        local categoryPanel = vgui.Create("DPanel", settingsContainer)
        categoryPanel:SetPos(10, yOffset)
        categoryPanel:SetSize(settingsContainer:GetWide() - 20, 50)
        categoryPanel.Alpha = 0
        categoryPanel.SlideOffset = 50
        
        -- Staggered animation
        timer.Simple(i * 0.1 / self.AnimationSpeed, function()
            if not IsValid(categoryPanel) then return end
            CreateAnimation(categoryPanel, "Alpha", 255, 0.5 / self.AnimationSpeed, "OutExpo")
            CreateAnimation(categoryPanel, "SlideOffset", 0, 0.6 / self.AnimationSpeed, "OutBack")
        end)
        
        categoryPanel.Paint = function(self, w, h)
            local xOffset = self.SlideOffset
            
            draw.RoundedBox(8, xOffset, 0, w - xOffset, h, Colors.CardBg)
            
            -- Icon
            if category.icon then
                surface.SetDrawColor(Colors.Primary.r, Colors.Primary.g, Colors.Primary.b, self.Alpha)
                surface.SetMaterial(Material(category.icon))
                surface.DrawTexturedRect(20 + xOffset, h/2 - 12, 24, 24)
            end
            
            -- Category name
            draw.SimpleText(category.name, "LotteryFont_Medium", 55 + xOffset, h/2, 
                Color(Colors.Primary.r, Colors.Primary.g, Colors.Primary.b, self.Alpha), 
                TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        
        yOffset = yOffset + 60
        
        -- Settings
        for j, setting in ipairs(category.settings) do
            local settingHeight = 50
            
            local settingPanel = vgui.Create("DPanel", settingsContainer)
            settingPanel:SetPos(20, yOffset)
            settingPanel:SetSize(settingsContainer:GetWide() - 40, settingHeight)
            settingPanel.Alpha = 0
            settingPanel.SlideOffset = 50
            
            -- Staggered animation
            timer.Simple((i * 0.1 + j * 0.05) / self.AnimationSpeed, function()
                if not IsValid(settingPanel) then return end
                CreateAnimation(settingPanel, "Alpha", 255, 0.5 / self.AnimationSpeed, "OutExpo")
                CreateAnimation(settingPanel, "SlideOffset", 0, 0.6 / self.AnimationSpeed, "OutBack")
            end)
            
            settingPanel.Paint = function(self, w, h)
                local xOffset = self.SlideOffset
                
                draw.RoundedBox(6, xOffset, 0, w - xOffset, h, 
                    Color(Colors.Background.r + 10, Colors.Background.g + 10, Colors.Background.b + 10, self.Alpha))
                
                draw.SimpleText(setting.name, "LotteryFont_Medium", 15 + xOffset, h/2, 
                    Color(Colors.TextPrimary.r, Colors.TextPrimary.g, Colors.TextPrimary.b, self.Alpha), 
                    TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            
            -- Create appropriate control based on setting type
            if setting.type == "checkbox" then
                -- Modern toggle switch
                local checkbox = vgui.Create("DButton", settingPanel)
                checkbox:SetPos(settingPanel:GetWide() - 70, 10)
                checkbox:SetSize(60, 30)
                checkbox:SetText("")
                checkbox.Checked = LotteryUI[setting.var] != nil and LotteryUI[setting.var] or setting.default
                checkbox.Alpha = 0
                checkbox.ToggleOffset = checkbox.Checked and 30 or 0
                
                -- Animation
                timer.Simple((i * 0.1 + j * 0.05 + 0.1) / self.AnimationSpeed, function()
                    if not IsValid(checkbox) then return end
                    CreateAnimation(checkbox, "Alpha", 255, 0.5 / self.AnimationSpeed, "OutExpo")
                end)
                
                checkbox.Paint = function(self, w, h)
                    -- Track background
                    local bgColor = self.Checked and Colors.Primary or Colors.Border
                    draw.RoundedBox(h/2, 0, 0, w, h, 
                        Color(bgColor.r, bgColor.g, bgColor.b, self.Alpha))
                    
                    -- Toggle handle
                    draw.RoundedBox(h/2 - 4, self.ToggleOffset, 4, h - 8, 
                        Color(Colors.TextPrimary.r, Colors.TextPrimary.g, Colors.TextPrimary.b, self.Alpha))
                end
                
                checkbox.DoClick = function(self)
                    self.Checked = not self.Checked
                    LotteryUI[setting.var] = self.Checked
                    
                    -- Animate toggle
                    CreateAnimation(self, "ToggleOffset", self.Checked and 30 or 0, 0.2 / LotteryUI.AnimationSpeed, "OutBack")
                    
                    -- Save setting
                    cookie.Set("lottery_" .. setting.var, self.Checked and "1" or "0")
                    
                    -- Play sound
                    if LotteryUI.SoundEnabled then
                        surface.PlaySound("ui/buttonclick.wav")
                    end
                end
            elseif setting.type == "slider" then
                -- Modern slider
                local slider = vgui.Create("DNumSlider", settingPanel)
                slider:SetPos(settingPanel:GetWide() / 2, 0)
                slider:SetSize(settingPanel:GetWide() / 2 - 20, settingHeight)
                slider:SetMin(setting.min)
                slider:SetMax(setting.max)
                slider:SetValue(LotteryUI[setting.var] or setting.default)
                slider:SetDecimals(setting.decimals or 1)
                slider.Alpha = 0
                
                -- Animation
                timer.Simple((i * 0.1 + j * 0.05 + 0.1) / self.AnimationSpeed, function()
                    if not IsValid(slider) then return end
                    CreateAnimation(slider, "Alpha", 255, 0.5 / self.AnimationSpeed, "OutExpo")
                end)
                
                -- Style the slider
                slider.Label:SetTextColor(Colors.TextSecondary)
                slider.TextArea:SetTextColor(Colors.TextPrimary)
                
                -- Override slider paint
                slider.Slider.Paint = function(self, w, h)
                    draw.RoundedBox(h/2, 0, h/2 - 2, w, 4, Colors.Border)
                    draw.RoundedBox(h/2, 0, h/2 - 2, self:GetSlideX(), 4, Colors.Primary)
                end
                
                -- Override knob paint
                slider.Slider.Knob.Paint = function(self, w, h)
                    draw.RoundedBox(h/2, 0, 0, w, h, Colors.Primary)
                    draw.RoundedBox(h/2 - 2, 2, 2, w - 4, h - 4, Colors.TextPrimary)
                end
                
                slider.OnValueChanged = function(self, val)
                    LotteryUI[setting.var] = val
                    cookie.Set("lottery_" .. setting.var, tostring(val))
                end
            elseif setting.type == "dropdown" then
                -- Modern dropdown
                local dropdown = vgui.Create("DComboBox", settingPanel)
                dropdown:SetPos(settingPanel:GetWide() / 2, 10)
                dropdown:SetSize(settingPanel:GetWide() / 2 - 20, 30)
                dropdown:SetValue(setting.options[LotteryUI[setting.var]] or setting.options[setting.default])
                dropdown:SetTextColor(Colors.TextPrimary)
                dropdown.Alpha = 0
                
                -- Animation
                timer.Simple((i * 0.1 + j * 0.05 + 0.1) / self.AnimationSpeed, function()
                    if not IsValid(dropdown) then return end
                    CreateAnimation(dropdown, "Alpha", 255, 0.5 / self.AnimationSpeed, "OutExpo")
                end)
                
                -- Add options
                for k, v in pairs(setting.options) do
                    dropdown:AddChoice(v, k)
                end
                
                -- Style the dropdown
                dropdown.Paint = function(self, w, h)
                    draw.RoundedBox(6, 0, 0, w, h, Colors.CardBg)
                    draw.OutlinedRoundedBox(6, 0, 0, w, h, Colors.Border, 1)
                    
                    -- Draw dropdown arrow
                    surface.SetDrawColor(Colors.TextSecondary)
                    surface.DrawLine(w - 20, h/2 - 3, w - 15, h/2 + 3)
                    surface.DrawLine(w - 15, h/2 + 3, w - 10, h/2 - 3)
                end
                
                dropdown.OnSelect = function(self, index, text, data)
                    LotteryUI[setting.var] = data
                    cookie.Set("lottery_" .. setting.var, data)
                end
            end
            
            yOffset = yOffset + settingHeight + 10
        end
        
        yOffset = yOffset + 20
    end
    
    -- Save and reset buttons
    local buttonPanel = vgui.Create("DPanel", settingsContainer)
    buttonPanel:SetPos(10, yOffset)
    buttonPanel:SetSize(settingsContainer:GetWide() - 20, 60)
    buttonPanel.Paint = function() end
    
    -- Save button
    local saveBtn = CreateModernButton(buttonPanel, "Save Settings", buttonPanel:GetWide() - 300, 10, 140, 40, function()
        self:SaveSettings()
    end, {backgroundColor = Colors.Success, gradient = true})
    
    -- Reset button
    local resetBtn = CreateModernButton(buttonPanel, "Reset to Defaults", buttonPanel:GetWide() - 150, 10, 140, 40, function()
        self:ResetSettings()
    end, {backgroundColor = Colors.Danger})
    
    yOffset = yOffset + 70
end

-- Action functions with improved feedback
function LotteryUI:JoinLottery(lotteryId)
    if net then
        -- Show joining animation
        local notification = vgui.Create("DPanel")
        notification:SetSize(200, 40)
        notification:SetPos(ScrW() / 2 - 100, ScrH() - 100)
        notification.Alpha = 0
        notification.LifeTime = CurTime() + 2
        
        CreateAnimation(notification, "Alpha", 255, 0.3 / self.AnimationSpeed)
        
        notification.Paint = function(self, w, h)
            local timeLeft = self.LifeTime - CurTime()
            if timeLeft <= 0 then
                CreateAnimation(self, "Alpha", 0, 0.3 / LotteryUI.AnimationSpeed)
                timer.Simple(0.3 / LotteryUI.AnimationSpeed, function()
                    if IsValid(self) then self:Remove() end
                end)
                return
            end
            
            draw.RoundedBox(8, 0, 0, w, h, Color(Colors.Primary.r, Colors.Primary.g, Colors.Primary.b, self.Alpha))
            
            -- Spinner animation
            local centerX, centerY = w - 30, h/2
            local radius = 8
            local segments = 8
            local startAngle = (CurTime() * 360) % 360
            
            for i = 0, segments - 1 do
                local angle = math.rad(startAngle + i * (360 / segments))
                local alpha = 255 - (i * (255 / segments))
                
                surface.SetDrawColor(255, 255, 255, alpha * (self.Alpha / 255))
                surface.DrawRect(
                    centerX + math.cos(angle) * radius - 2,
                    centerY + math.sin(angle) * radius - 2,
                    4, 4
                )
            end
            
            draw.SimpleText("Joining lottery...", "LotteryFont_Medium", 20, h/2, Color(255, 255, 255, self.Alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        
        -- Send network message
        net.Start("Lottery_JoinLottery")
        net.WriteString(lotteryId)
        net.SendToServer()
    end
end

function LotteryUI:ShowLotteryInfo(lotteryId)
    local lotteryData = LOTTERY and LOTTERY.State and LOTTERY.State.active_lotteries and LOTTERY.State.active_lotteries[lotteryId]
    if not lotteryData then
        -- Show error notification
        notification.AddLegacy("Lottery information not available.", NOTIFY_ERROR, 3)
        return
    end
    
    -- Create info panel with modern design
    local infoFrame = vgui.Create("DFrame")
    infoFrame:SetSize(600, 500)
    infoFrame:Center()
    infoFrame:SetTitle("")
    infoFrame:MakePopup()
    infoFrame:SetDraggable(true)
    infoFrame:ShowCloseButton(false)
    infoFrame.Alpha = 0
    infoFrame.ScaleOffset = 0.1
    
    -- Animations
    CreateAnimation(infoFrame, "Alpha", 255, 0.3 / self.AnimationSpeed, "OutExpo")
    CreateAnimation(infoFrame, "ScaleOffset", 0, 0.4 / self.AnimationSpeed, "OutBack")
    
    infoFrame.Paint = function(self, w, h)
        -- Scale animation
        local scale = 1 - self.ScaleOffset
        local newW, newH = w * scale, h * scale
        local x, y = (w - newW) / 2, (h - newH) / 2
        
        -- Blur background
        Derma_DrawBackgroundBlur(self, 0)
        
        -- Background
        draw.RoundedBox(8, x, y, newW, newH, Color(Colors.Background.r, Colors.Background.g, Colors.Background.b, self.Alpha))
        
        -- Header
        draw.RoundedBox(8, x, y, newW, 60, Color(Colors.CardBg.r, Colors.CardBg.g, Colors.CardBg.b, self.Alpha))
        
        -- Title
        local config = LOTTERY.Types and LOTTERY.Types[lotteryId] or {}
        local title = config.name or lotteryId
        draw.SimpleText("Lottery Information", "LotteryFont_Large", x + 20, y + 30, Color(Colors.TextPrimary.r, Colors.TextPrimary.g, Colors.TextPrimary.b, self.Alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(title, "LotteryFont_Medium", x + newW - 20, y + 30, Color(Colors.Primary.r, Colors.Primary.g, Colors.Primary.b, self.Alpha), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end
    
    -- Close button
    local closeBtn = CreateModernButton(infoFrame, "", infoFrame:GetWide() - 50, 15, 30, 30, function()
        -- Close animation
        CreateAnimation(infoFrame, "Alpha", 0, 0.2 / self.AnimationSpeed)
        CreateAnimation(infoFrame, "ScaleOffset", 0.1, 0.2 / self.AnimationSpeed, "OutQuad")
        
        timer.Simple(0.2 / self.AnimationSpeed, function()
            if IsValid(infoFrame) then infoFrame:Remove() end
        end)
    end, {backgroundColor = Colors.Danger, borderRadius = 15})
    
    closeBtn.Paint = function(self, w, h)
        DrawRoundedBox(15, 0, 0, w, h, Colors.Danger)
        
        if self.HoverAlpha > 0 then 
            DrawRoundedBox(15, 0, 0, w, h, Color(255, 255, 255, self.HoverAlpha * 30)) 
        end
        
        -- X icon
        surface.SetDrawColor(Colors.TextPrimary)
        surface.DrawLine(10, 10, w - 10, h - 10)
        surface.DrawLine(w - 10, 10, 10, h - 10)
    end
    
    -- Create scrollable content
    local scroll = vgui.Create("DScrollPanel", infoFrame)
    scroll:SetPos(20, 70)
    scroll:SetSize(infoFrame:GetWide() - 40, infoFrame:GetTall() - 80)
    
    -- Custom scrollbar
    local scrollbar = scroll:GetVBar()
    scrollbar:SetWide(8)
    
    function scrollbar:Paint(w, h)
        draw.RoundedBox(4, 0, 0, w, h, Color(Colors.Background.r + 10, Colors.Background.g + 10, Colors.Background.b + 10))
    end
    
    function scrollbar.btnUp:Paint(w, h)
        draw.RoundedBox(4, 2, 2, w-4, h-4, Colors.CardBg)
    end
    
    function scrollbar.btnDown:Paint(w, h)
        draw.RoundedBox(4, 2, 2, w-4, h-4, Colors.CardBg)
    end
    
    function scrollbar.btnGrip:Paint(w, h)
        draw.RoundedBox(4, 2, 0, w-4, h, Colors.Primary)
    end
    
    -- Get lottery configuration
    local config = LOTTERY.Types and LOTTERY.Types[lotteryId] or {}
    
    -- Main info card
    local mainInfoCard = vgui.Create("DPanel", scroll)
    mainInfoCard:SetPos(0, 0)
    mainInfoCard:SetSize(scroll:GetWide(), 120)
    mainInfoCard.Alpha = 0
    mainInfoCard.SlideOffset = 50
    
    -- Animation
    CreateAnimation(mainInfoCard, "Alpha", 255, 0.5 / self.AnimationSpeed, "OutExpo")
    CreateAnimation(mainInfoCard, "SlideOffset", 0, 0.6 / self.AnimationSpeed, "OutBack")
    
    mainInfoCard.Paint = function(self, w, h)
        local yOffset = self.SlideOffset
        
        draw.RoundedBox(8, 0, yOffset, w, h - yOffset, Color(Colors.CardBg.r, Colors.CardBg.g, Colors.CardBg.b, self.Alpha))
        
        -- Status indicator
        local statusColor = lotteryData.enabled ~= false and Colors.Success or Colors.Danger
        local statusText = lotteryData.enabled ~= false and "Enabled" or "Disabled"
        
        draw.RoundedBox(6, w - 100, 15 + yOffset, 80, 30, Color(statusColor.r, statusColor.g, statusColor.b, self.Alpha))
        draw.SimpleText(statusText, "LotteryFont_Medium", w - 60, 30 + yOffset, Color(Colors.TextPrimary.r, Colors.TextPrimary.g, Colors.TextPrimary.b, self.Alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        
        -- Prize pool with icon and animation
        local prizeText = DarkRP and DarkRP.formatMoney(lotteryData.prize_pool or 0) or "$" .. (lotteryData.prize_pool or 0)
        local pulseAmount = math.sin(CurTime() * 2) * 0.1 + 1
        
        surface.SetDrawColor(Colors.Success.r, Colors.Success.g, Colors.Success.b, self.Alpha)
        surface.SetMaterial(Material(Icons.Prize))
        surface.DrawTexturedRect(20, 20 + yOffset, 32, 32)
        
        draw.SimpleText("Prize Pool", "LotteryFont_Medium", 60, 20 + yOffset, Color(Colors.TextSecondary.r, Colors.TextSecondary.g, Colors.TextSecondary.b, self.Alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(prizeText, "LotteryFont_Large", 60, 45 + yOffset, Color(Colors.Success.r, Colors.Success.g, Colors.Success.b, self.Alpha * pulseAmount), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        
        -- Time remaining with icon
        local timeLeft = lotteryData.end_time and (lotteryData.end_time - CurTime()) or 0
        local timeColor = timeLeft < 300 and Colors.Warning or Colors.TextSecondary
        
        surface.SetDrawColor(timeColor.r, timeColor.g, timeColor.b, self.Alpha)
        surface.SetMaterial(Material(Icons.Time))
        surface.DrawTexturedRect(20, 70 + yOffset, 32, 32)
        
        draw.SimpleText("Time Remaining", "LotteryFont_Medium", 60, 70 + yOffset, Color(Colors.TextSecondary.r, Colors.TextSecondary.g, Colors.TextSecondary.b, self.Alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(Lottery.FormatTime(timeLeft), "LotteryFont_Large", 60, 95 + yOffset, Color(timeColor.r, timeColor.g, timeColor.b, self.Alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        
        -- Participants with icon
        surface.SetDrawColor(Colors.TextSecondary.r, Colors.TextSecondary.g, Colors.TextSecondary.b, self.Alpha)
        surface.SetMaterial(Material(Icons.User))
        surface.DrawTexturedRect(w/2 + 20, 70 + yOffset, 32, 32)
        
        draw.SimpleText("Participants", "LotteryFont_Medium", w/2 + 60, 70 + yOffset, Color(Colors.TextSecondary.r, Colors.TextSecondary.g, Colors.TextSecondary.b, self.Alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(tostring(lotteryData.participant_count or 0), "LotteryFont_Large", w/2 + 60, 95 + yOffset, Color(Colors.TextPrimary.r, Colors.TextPrimary.g, Colors.TextPrimary.b, self.Alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end
    
    -- Details card
    local detailsCard = vgui.Create("DPanel", scroll)
    detailsCard:SetPos(0, 130)
    detailsCard:SetSize(scroll:GetWide(), 200)
    detailsCard.Alpha = 0
    detailsCard.SlideOffset = 50
    
    -- Animation with delay
    timer.Simple(0.1 / self.AnimationSpeed, function()
        if IsValid(detailsCard) then
            CreateAnimation(detailsCard, "Alpha", 255, 0.5 / self.AnimationSpeed, "OutExpo")
            CreateAnimation(detailsCard, "SlideOffset", 0, 0.6 / self.AnimationSpeed, "OutBack")
        end
    end)
    
    detailsCard.Paint = function(self, w, h)
        local yOffset = self.SlideOffset
        
        draw.RoundedBox(8, 0, yOffset, w, h - yOffset, Color(Colors.CardBg.r, Colors.CardBg.g, Colors.CardBg.b, self.Alpha))
        draw.SimpleText("Lottery Details", "LotteryFont_Medium", 20, 20 + yOffset, Color(Colors.TextPrimary.r, Colors.TextPrimary.g, Colors.TextPrimary.b, self.Alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    
    -- Add lottery details in a modern list
    local detailsList = vgui.Create("DListLayout", detailsCard)
    detailsList:SetPos(20, 40)
    detailsList:SetSize(detailsCard:GetWide() - 40, detailsCard:GetTall() - 60)
    
    -- Add info rows with staggered animations
    local detailItems = {
        {title = "Name", value = config.name or lotteryId},
        {title = "Type", value = lotteryId},
        {title = "Entry Cost", value = DarkRP and DarkRP.formatMoney(config.entry_cost or 0) or "$" .. (config.entry_cost or 0)},
        {title = "Max Entries Per Player", value = tostring(config.max_entries_per_player or 0)},
        {title = "Minimum Players", value = tostring(config.min_players or 0)},
        {title = "VIP Only", value = config.vip_only and "Yes" or "No", color = config.vip_only and Color(138, 43, 226) or nil}
    }
    
    for i, item in ipairs(detailItems) do
        timer.Simple((0.1 + i * 0.05) / self.AnimationSpeed, function()
            if not IsValid(detailsList) then return end
            
            local panel = vgui.Create("DPanel")
            panel:SetTall(40)
            panel:Dock(TOP)
            panel:DockMargin(0, 0, 0, 10)
            panel.Alpha = 0
            panel.SlideOffset = 30
            
            CreateAnimation(panel, "Alpha", 255, 0.4 / self.AnimationSpeed, "OutExpo")
            CreateAnimation(panel, "SlideOffset", 0, 0.5 / self.AnimationSpeed, "OutBack")
            
            panel.Paint = function(self, w, h)
                local xOffset = self.SlideOffset
                
                draw.RoundedBox(6, xOffset, 0, w - xOffset, h, 
                    Color(Colors.Background.r + 10, Colors.Background.g + 10, Colors.Background.b + 10, self.Alpha))
                
                draw.SimpleText(item.title, "LotteryFont_Medium", 15 + xOffset, h/2, 
                    Color(Colors.TextSecondary.r, Colors.TextSecondary.g, Colors.TextSecondary.b, self.Alpha), 
                    TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                
                local valueColor = item.color or Colors.TextPrimary
                draw.SimpleText(item.value, "LotteryFont_Medium", w - 15 - xOffset, h/2, 
                    Color(valueColor.r, valueColor.g, valueColor.b, self.Alpha), 
                    TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
            
            detailsList:Add(panel)
        end)
    end
    
    -- Participants card
    local participantsCard = vgui.Create("DPanel", scroll)
    participantsCard:SetPos(0, 340)
    participantsCard:SetSize(scroll:GetWide(), 200)
    participantsCard.Alpha = 0
    participantsCard.SlideOffset = 50
    
    -- Animation with delay
    timer.Simple(0.2 / self.AnimationSpeed, function()
        if IsValid(participantsCard) then
            CreateAnimation(participantsCard, "Alpha", 255, 0.5 / self.AnimationSpeed, "OutExpo")
            CreateAnimation(participantsCard, "SlideOffset", 0, 0.6 / self.AnimationSpeed, "OutBack")
        end
    end)
    
    participantsCard.Paint = function(self, w, h)
        local yOffset = self.SlideOffset
        
        draw.RoundedBox(8, 0, yOffset, w, h - yOffset, Color(Colors.CardBg.r, Colors.CardBg.g, Colors.CardBg.b, self.Alpha))
        draw.SimpleText("Participants", "LotteryFont_Medium", 20, 20 + yOffset, Color(Colors.TextPrimary.r, Colors.TextPrimary.g, Colors.TextPrimary.b, self.Alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        
        -- If no participants
        if not lotteryData.entries or table.Count(lotteryData.entries or {}) == 0 then
            draw.SimpleText("No participants yet", "LotteryFont_Medium", w/2, h/2 + yOffset, 
                Color(Colors.TextSecondary.r, Colors.TextSecondary.g, Colors.TextSecondary.b, self.Alpha), 
                TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
    
    -- Participants list
    if lotteryData.entries and table.Count(lotteryData.entries) > 0 then
        local participantsList = vgui.Create("DListView", participantsCard)
        participantsList:SetPos(20, 50)
        participantsList:SetSize(participantsCard:GetWide() - 40, participantsCard:GetTall() - 70)
        participantsList:SetMultiSelect(false)
        participantsList:AddColumn("Player")
        participantsList:AddColumn("Tickets")
        participantsList:AddColumn("Win Chance")
        
        -- Style the list
        participantsList.Paint = function(self, w, h)
            draw.RoundedBox(6, 0, 0, w, h, Colors.Background)
        end
        
        -- Override header paint
        for _, column in pairs(participantsList.Columns) do
            column.Header:SetTextColor(Colors.TextPrimary)
            column.Header.Paint = function(self, w, h)
                draw.RoundedBox(0, 0, 0, w, h, Colors.CardBg)
            end
        end
        
        -- Calculate total tickets
        local totalTickets = 0
        for _, tickets in pairs(lotteryData.entries) do
            totalTickets = totalTickets + tickets
        end
        
        -- Add participants
        local i = 0
        for steamID, tickets in pairs(lotteryData.entries) do
            i = i + 1
            local playerName = "Player " .. i -- In a real implementation, you'd get the actual player name
            local winChance = math.Round((tickets / totalTickets) * 100, 2) .. "%"
            
            local line = participantsList:AddLine(playerName, tickets, winChance)
            
            -- Style the line
            line.Paint = function(self, w, h)
                if self:IsSelected() then
                    draw.RoundedBox(0, 0, 0, w, h, Color(Colors.Primary.r, Colors.Primary.g, Colors.Primary.b, 50))
                elseif self:IsHovered() then
                    draw.RoundedBox(0, 0, 0, w, h, Color(Colors.Primary.r, Colors.Primary.g, Colors.Primary.b, 20))
                elseif self.m_iID % 2 == 1 then
                    draw.RoundedBox(0, 0, 0, w, h, Color(Colors.Background.r + 10, Colors.Background.g + 10, Colors.Background.b + 10))
                end
            end
            
            -- Style the columns
            for _, column in pairs(line.Columns) do
                column:SetTextColor(Colors.TextPrimary)
            end
        end
    end
    
    -- Action buttons
    local buttonsPanel = vgui.Create("DPanel", scroll)
    buttonsPanel:SetPos(0, 550)
    buttonsPanel:SetSize(scroll:GetWide(), 60)
    buttonsPanel.Paint = function() end
    
    -- Join button
    local joinBtn = CreateModernButton(buttonsPanel, "Join Lottery", 0, 10, 180, 40, function()
        self:JoinLottery(lotteryId)
        
        -- Close animation
        CreateAnimation(infoFrame, "Alpha", 0, 0.2 / self.AnimationSpeed)
        CreateAnimation(infoFrame, "ScaleOffset", 0.1, 0.2 / self.AnimationSpeed, "OutQuad")
        
        timer.Simple(0.2 / self.AnimationSpeed, function()
            if IsValid(infoFrame) then infoFrame:Remove() end
        end)
    end, {backgroundColor = Colors.Primary, gradient = true})
    
    -- Toggle button for admins
    if LocalPlayer():IsAdmin() then
        local toggleText = lotteryData.enabled ~= false and "Disable Lottery" or "Enable Lottery"
        local toggleColor = lotteryData.enabled ~= false and Colors.Danger or Colors.Success
        
        local toggleBtn = CreateModernButton(buttonsPanel, toggleText, buttonsPanel:GetWide() - 180, 10, 180, 40, function()
            self:ToggleLottery(lotteryId, lotteryData.enabled == false)
            
            -- Close animation
            CreateAnimation(infoFrame, "Alpha", 0, 0.2 / self.AnimationSpeed)
            CreateAnimation(infoFrame, "ScaleOffset", 0.1, 0.2 / self.AnimationSpeed, "OutQuad")
            
            timer.Simple(0.2 / self.AnimationSpeed, function()
                if IsValid(infoFrame) then infoFrame:Remove() end
            end)
        end, {backgroundColor = toggleColor})
    end
end

function LotteryUI:ToggleLottery(lotteryId, enabled)
    if net then
        -- Show toggling animation
        local notification = vgui.Create("DPanel")
        notification:SetSize(250, 40)
        notification:SetPos(ScrW() / 2 - 125, ScrH() - 100)
        notification.Alpha = 0
        notification.LifeTime = CurTime() + 2
        
        CreateAnimation(notification, "Alpha", 255, 0.3 / self.AnimationSpeed)
        
        notification.Paint = function(self, w, h)
            local timeLeft = self.LifeTime - CurTime()
            if timeLeft <= 0 then
                CreateAnimation(self, "Alpha", 0, 0.3 / LotteryUI.AnimationSpeed)
                timer.Simple(0.3 / LotteryUI.AnimationSpeed, function()
                    if IsValid(self) then self:Remove() end
                end)
                return
            end
            
            local bgColor = enabled and Colors.Success or Colors.Danger
            draw.RoundedBox(8, 0, 0, w, h, Color(bgColor.r, bgColor.g, bgColor.b, self.Alpha))
            
            -- Spinner animation
            local centerX, centerY = w - 30, h/2
            local radius = 8
            local segments = 8
            local startAngle = (CurTime() * 360) % 360
            
            for i = 0, segments - 1 do
                local angle = math.rad(startAngle + i * (360 / segments))
                local alpha = 255 - (i * (255 / segments))
                
                surface.SetDrawColor(255, 255, 255, alpha * (self.Alpha / 255))
                surface.DrawRect(
                    centerX + math.cos(angle) * radius - 2,
                    centerY + math.sin(angle) * radius - 2,
                    4, 4
                )
            end
            
            local actionText = enabled and "Enabling lottery: " or "Disabling lottery: "
            draw.SimpleText(actionText .. lotteryId, "LotteryFont_Medium", 20, h/2, Color(255, 255, 255, self.Alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        
        -- Send network message
        net.Start("lottery_toggle")
        net.WriteString(lotteryId)
        net.WriteBool(enabled)
        net.SendToServer()
        
        timer.Simple(0.5 / self.AnimationSpeed, function() 
            if IsValid(self) then self:RefreshLotteries() end 
        end)
    end
end

-- Settings management with improved feedback
function LotteryUI:SaveSettings()
    -- Show saving animation
    local notification = vgui.Create("DPanel")
    notification:SetSize(200, 40)
    notification:SetPos(ScrW() / 2 - 100, ScrH() - 100)
    notification.Alpha = 0
    notification.LifeTime = CurTime() + 2
    
    CreateAnimation(notification, "Alpha", 255, 0.3 / self.AnimationSpeed)
    
    notification.Paint = function(self, w, h)
        local timeLeft = self.LifeTime - CurTime()
        if timeLeft <= 0 then
            CreateAnimation(self, "Alpha", 0, 0.3 / LotteryUI.AnimationSpeed)
            timer.Simple(0.3 / LotteryUI.AnimationSpeed, function()
                if IsValid(self) then self:Remove() end
            end)
            return
        end
        
        draw.RoundedBox(8, 0, 0, w, h, Color(Colors.Success.r, Colors.Success.g, Colors.Success.b, self.Alpha))
        
        -- Check mark animation
        local centerX, centerY = w - 30, h/2
        local progress = math.min(1, (2 - timeLeft) * 2) -- 0 to 1 over 0.5 seconds
        
        if progress > 0 then
            surface.SetDrawColor(255, 255, 255, self.Alpha)
            
            -- Draw check mark with animation
            local size = 16
            local startX, startY = centerX - size/2, centerY
            local midX, midY = centerX - size/4, centerY + size/4
            local endX, endY = centerX + size/2, centerY - size/3
            
            -- First part of check mark
            if progress <= 0.5 then
                local subProgress = progress * 2 -- 0 to 1
                surface.DrawLine(
                    startX, 
                    startY, 
                    startX + (midX - startX) * subProgress, 
                    startY + (midY - startY) * subProgress
                )
            else
                surface.DrawLine(startX, startY, midX, midY)
                
                -- Second part of check mark
                local subProgress = (progress - 0.5) * 2 -- 0 to 1
                surface.DrawLine(
                    midX, 
                    midY, 
                    midX + (endX - midX) * subProgress, 
                    midY + (endY - midY) * subProgress
                )
            end
        end
        
        draw.SimpleText("Settings saved", "LotteryFont_Medium", 20, h/2, Color(255, 255, 255, self.Alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    
    -- Save settings to cookies
    for var, value in pairs(self) do
        if type(value) == "boolean" or type(value) == "number" or type(value) == "string" then
            cookie.Set("lottery_" .. var, tostring(value))
        end
    end
end

function LotteryUI:ResetSettings()
    -- Show confirmation dialog
    local confirmFrame = vgui.Create("DFrame")
    confirmFrame:SetSize(400, 200)
    confirmFrame:Center()
    confirmFrame:SetTitle("")
    confirmFrame:MakePopup()
    confirmFrame:SetDraggable(true)
    confirmFrame:ShowCloseButton(false)
    confirmFrame.Alpha = 0
    confirmFrame.ScaleOffset = 0.1
    
    -- Animations
    CreateAnimation(confirmFrame, "Alpha", 255, 0.3 / self.AnimationSpeed, "OutExpo")
    CreateAnimation(confirmFrame, "ScaleOffset", 0, 0.4 / self.AnimationSpeed, "OutBack")
    
    confirmFrame.Paint = function(self, w, h)
        -- Scale animation
        local scale = 1 - self.ScaleOffset
        local newW, newH = w * scale, h * scale
        local x, y = (w - newW) / 2, (h - newH) / 2
        
        -- Blur background
        Derma_DrawBackgroundBlur(self, 0)
        
        -- Background
        draw.RoundedBox(8, x, y, newW, newH, Color(Colors.Background.r, Colors.Background.g, Colors.Background.b, self.Alpha))
        
        -- Header
        draw.RoundedBox(8, x, y, newW, 50, Color(Colors.CardBg.r, Colors.CardBg.g, Colors.CardBg.b, self.Alpha))
        draw.SimpleText("Confirm Reset", "LotteryFont_Large", x + 20, y + 25, Color(Colors.TextPrimary.r, Colors.TextPrimary.g, Colors.TextPrimary.b, self.Alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        
        -- Warning icon
        surface.SetDrawColor(Colors.Warning.r, Colors.Warning.g, Colors.Warning.b, self.Alpha)
        surface.SetMaterial(Material(Icons.Warning))
        surface.DrawTexturedRect(x + newW - 40, y + 25 - 8, 16, 16)
        
        -- Message
        draw.SimpleText("Are you sure you want to reset all settings", "LotteryFont_Medium", x + newW/2, y + 80, Color(Colors.TextPrimary.r, Colors.TextPrimary.g, Colors.TextPrimary.b, self.Alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("to their default values?", "LotteryFont_Medium", x + newW/2, y + 105, Color(Colors.TextPrimary.r, Colors.TextPrimary.g, Colors.TextPrimary.b, self.Alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    
    -- Close button
    local closeBtn = CreateModernButton(confirmFrame, "", confirmFrame:GetWide() - 50, 10, 30, 30, function()
        -- Close animation
        CreateAnimation(confirmFrame, "Alpha", 0, 0.2 / self.AnimationSpeed)
        CreateAnimation(confirmFrame, "ScaleOffset", 0.1, 0.2 / self.AnimationSpeed, "OutQuad")
        
        timer.Simple(0.2 / self.AnimationSpeed, function()
            if IsValid(confirmFrame) then confirmFrame:Remove() end
        end)
    end, {backgroundColor = Colors.Danger, borderRadius = 15})
    
    closeBtn.Paint = function(self, w, h)
        DrawRoundedBox(15, 0, 0, w, h, Colors.Danger)
        
        if self.HoverAlpha > 0 then 
            DrawRoundedBox(15, 0, 0, w, h, Color(255, 255, 255, self.HoverAlpha * 30)) 
        end
        
        -- X icon
        surface.SetDrawColor(Colors.TextPrimary)
        surface.DrawLine(10, 10, w - 10, h - 10)
        surface.DrawLine(w - 10, 10, 10, h - 10)
    end
    
    -- Cancel button
    local cancelBtn = CreateModernButton(confirmFrame, "Cancel", 50, 150, 140, 40, function()
        -- Close animation
        CreateAnimation(confirmFrame, "Alpha", 0, 0.2 / self.AnimationSpeed)
        CreateAnimation(confirmFrame, "ScaleOffset", 0.1, 0.2 / self.AnimationSpeed, "OutQuad")
        
        timer.Simple(0.2 / self.AnimationSpeed, function()
            if IsValid(confirmFrame) then confirmFrame:Remove() end
        end)
    end, {backgroundColor = Colors.CardBg})
    
    -- Reset button
    local resetBtn = CreateModernButton(confirmFrame, "Reset", confirmFrame:GetWide() - 190, 150, 140, 40, function()
        -- Default values
        self.SoundEnabled = true
        self.ShowNotifications = true
        self.DrawNotifications = true
        self.DrawWinnerNotifications = true
        self.NewLotteryNotifications = true
        self.TicketConfirmations = true
        self.AutoStartLotteries = true
        self.LogAdminActions = true
        self.PrizeMultiplier = 1
        self.AnimationSpeed = 1.0
        self.BlurBackground = true
        self.Theme = "dark"
        self.CardStyle = "modern"
        self.NotificationPosition = "bottom_right"
        
        -- Delete cookies
        for var, _ in pairs(self) do
            if type(self[var]) == "boolean" or type(self[var]) == "number" or type(self[var]) == "string" then
                cookie.Delete("lottery_" .. var)
            end
        end
        
        -- Close animation
        CreateAnimation(confirmFrame, "Alpha", 0, 0.2 / self.AnimationSpeed)
        CreateAnimation(confirmFrame, "ScaleOffset", 0.1, 0.2 / self.AnimationSpeed, "OutQuad")
        
        timer.Simple(0.2 / self.AnimationSpeed, function()
            if IsValid(confirmFrame) then confirmFrame:Remove() end
            
            -- Show reset notification
            local notification = vgui.Create("DPanel")
            notification:SetSize(250, 40)
            notification:SetPos(ScrW() / 2 - 125, ScrH() - 100)
            notification.Alpha = 0
            notification.LifeTime = CurTime() + 2
            
            CreateAnimation(notification, "Alpha", 255, 0.3 / self.AnimationSpeed)
            
            notification.Paint = function(self, w, h)
                local timeLeft = self.LifeTime - CurTime()
                if timeLeft <= 0 then
                    CreateAnimation(self, "Alpha", 0, 0.3 / LotteryUI.AnimationSpeed)
                    timer.Simple(0.3 / LotteryUI.AnimationSpeed, function()
                        if IsValid(self) then self:Remove() end
                    end)
                    return
                end
                
                draw.RoundedBox(8, 0, 0, w, h, Color(Colors.Primary.r, Colors.Primary.g, Colors.Primary.b, self.Alpha))
                draw.SimpleText("Settings reset to defaults", "LotteryFont_Medium", w/2, h/2, Color(255, 255, 255, self.Alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            
            -- Refresh content
            self:RefreshContent()
        end)
    end, {backgroundColor = Colors.Danger})
end

function LotteryUI:LoadSettings()
    local vars = {
        "SoundEnabled", "ShowNotifications", "DrawNotifications", 
        "DrawWinnerNotifications", "NewLotteryNotifications", "TicketConfirmations",
        "AutoStartLotteries", "LogAdminActions", "PrizeMultiplier", "AnimationSpeed",
        "BlurBackground", "Theme", "CardStyle", "NotificationPosition"
    }
    
    for _, var in ipairs(vars) do
        local value = cookie.GetString("lottery_" .. var)
        
        if value then
            if value == "true" or value == "1" then
                self[var] = true
            elseif value == "false" or value == "0" then
                self[var] = false
            elseif tonumber(value) then
                self[var] = tonumber(value)
            else
                self[var] = value
            end
        end
    end
end

function LotteryUI:Close()
    if IsValid(self.Frame) then
        -- Close animation
        CreateAnimation(self.Frame, "BackgroundAlpha", 0, 0.3 / self.AnimationSpeed)
        CreateAnimation(self.Frame, "ContentAlpha", 0, 0.2 / self.AnimationSpeed)
        
        timer.Simple(0.3 / self.AnimationSpeed, function()
            if IsValid(self.Frame) then
                self.Frame:Remove()
            end
        end)
    end
    self.IsOpen = false
end

-- Compatibility functions for cl_lottery.lua
function LotteryUI:Open()
    self:Create()
end

function LotteryUI:Toggle()
    if self.IsOpen and IsValid(self.Frame) then
        self:Close()
    else
        self:Create()
    end
end

function LotteryUI:IsVisible()
    return self.IsOpen and IsValid(self.Frame)
end

function LotteryUI:ShowNotification(type, data)
    if not self.ShowNotifications then return end
    
    local message = ""
    local notifyType = NOTIFY_GENERIC
    local icon = Icons.Info
    local color = Colors.Primary
    
    if type == "upcoming" then
        message = data.name .. " lottery starting in " .. Lottery.FormatTime(data.time_left)
        icon = Icons.Calendar
        color = Colors.Primary
    elseif type == "started" then
        message = data.name .. " lottery has started!"
        notifyType = NOTIFY_HINT
        icon = Icons.Lotteries
        color = Colors.Success
    elseif type == "joined" then
        message = "You joined the " .. data.name .. " lottery"
        notifyType = NOTIFY_HINT
        icon = Icons.Ticket
        color = Colors.Primary
    elseif type == "winner" then
        message = "Congratulations! You won " .. (DarkRP and DarkRP.formatMoney(data.prize) or "$" .. data.prize) .. " in the " .. data.name .. " lottery!"
        notifyType = NOTIFY_HINT
        icon = Icons.Leaderboard
        color = Colors.Success
    elseif type == "error" then
        message = data.message or "An error occurred"
        notifyType = NOTIFY_ERROR
        icon = Icons.Error
        color = Colors.Danger
    end
    
    -- Create custom notification
    if self.DrawNotifications then
        local notification = vgui.Create("DPanel")
        notification:SetSize(300, 60)
        
        -- Position based on setting
        local pos = self.NotificationPosition or "bottom_right"
        if pos == "top_right" then
            notification:SetPos(ScrW() - 320, 20)
        elseif pos == "top_left" then
            notification:SetPos(20, 20)
        elseif pos == "bottom_left" then
            notification:SetPos(20, ScrH() - 80)
        elseif pos == "center" then
            notification:SetPos(ScrW()/2 - 150, ScrH()/2 - 30)
        else -- bottom_right default
            notification:SetPos(ScrW() - 320, ScrH() - 80)
        end
        
        notification.Alpha = 0
        notification.LifeTime = CurTime() + 5
        notification.Progress = 0
        
        CreateAnimation(notification, "Alpha", 255, 0.3 / self.AnimationSpeed, "OutExpo")
        
        notification.Paint = function(self, w, h)
            local timeLeft = self.LifeTime - CurTime()
            if timeLeft <= 0 then
                CreateAnimation(self, "Alpha", 0, 0.3 / LotteryUI.AnimationSpeed)
                timer.Simple(0.3 / LotteryUI.AnimationSpeed, function()
                    if IsValid(self) then self:Remove() end
                end)
                return
            end
            
            -- Update progress
            self.Progress = 1 - (timeLeft / 5)
            
            -- Background with gradient
            DrawRoundedGradientBox(8, 0, 0, w, h, color, Color(color.r * 0.7, color.g * 0.7, color.b * 0.7, self.Alpha), true)
            
            -- Icon
            surface.SetDrawColor(255, 255, 255, self.Alpha)
            surface.SetMaterial(Material(icon))
            surface.DrawTexturedRect(15, h/2 - 12, 24, 24)
            
            -- Message
            draw.SimpleText(message, "LotteryFont_Medium", 50, h/2, Color(255, 255, 255, self.Alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            
            -- Progress bar
            draw.RoundedBox(2, 0, h - 4, w, 4, Color(0, 0, 0, 50))
            draw.RoundedBox(2, 0, h - 4, w * self.Progress, 4, Color(255, 255, 255, 200))
        end
        
        -- Close button
        local closeBtn = vgui.Create("DButton", notification)
        closeBtn:SetPos(notification:GetWide() - 30, 5)
        closeBtn:SetSize(20, 20)
        closeBtn:SetText("")
        closeBtn.Paint = function(self, w, h)
            surface.SetDrawColor(255, 255, 255, notification.Alpha * 0.8)
            surface.DrawLine(5, 5, w - 5, h - 5)
            surface.DrawLine(w - 5, 5, 5, h - 5)
        end
        closeBtn.DoClick = function()
            CreateAnimation(notification, "Alpha", 0, 0.2 / LotteryUI.AnimationSpeed)
            timer.Simple(0.2 / LotteryUI.AnimationSpeed, function()
                if IsValid(notification) then notification:Remove() end
            end)
        end
    else
        -- Fall back to default notification system
        notification.AddLegacy(message, notifyType, 5)
    end
    
    if self.SoundEnabled then
        surface.PlaySound("ui/buttonclick.wav")
    end
end

-- Create New Lottery function with modern design
function LotteryUI:CreateNewLottery()
    -- Create new lottery dialog with modern theme
    local frame = vgui.Create("DFrame")
    frame:SetSize(700, 550)
    frame:Center()
    frame:SetTitle("")
    frame:MakePopup()
    frame:SetDraggable(true)
    frame:ShowCloseButton(false)
    frame.Alpha = 0
    frame.ScaleOffset = 0.1
    
    -- Animations
    CreateAnimation(frame, "Alpha", 255, 0.3 / self.AnimationSpeed, "OutExpo")
    CreateAnimation(frame, "ScaleOffset", 0, 0.4 / self.AnimationSpeed, "OutBack")
    
    -- Frame styling
    frame.Paint = function(self, w, h)
        -- Scale animation
        local scale = 1 - self.ScaleOffset
        local newW, newH = w * scale, h * scale
        local x, y = (w - newW) / 2, (h - newH) / 2
        
        -- Blur background
        Derma_DrawBackgroundBlur(self, 0)
        
        -- Background
        draw.RoundedBox(8, x, y, newW, newH, Color(Colors.Background.r, Colors.Background.g, Colors.Background.b, self.Alpha))
        
        -- Header
        draw.RoundedBox(8, x, y, newW, 60, Color(Colors.CardBg.r, Colors.CardBg.g, Colors.CardBg.b, self.Alpha))
        draw.SimpleText("Create New Lottery", "LotteryFont_Large", x + 20, y + 30, Color(Colors.TextPrimary.r, Colors.TextPrimary.g, Colors.TextPrimary.b, self.Alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    
    -- Close button
    local closeBtn = CreateModernButton(frame, "", frame:GetWide() - 50, 15, 30, 30, function()
        -- Close animation
        CreateAnimation(frame, "Alpha", 0, 0.2 / self.AnimationSpeed)
        CreateAnimation(frame, "ScaleOffset", 0.1, 0.2 / self.AnimationSpeed, "OutQuad")
        
        timer.Simple(0.2 / self.AnimationSpeed, function()
            if IsValid(frame) then frame:Close() end
        end)
    end, {backgroundColor = Colors.Danger, borderRadius = 15})
    
    closeBtn.Paint = function(self, w, h)
        DrawRoundedBox(15, 0, 0, w, h, Colors.Danger)
        
        if self.HoverAlpha > 0 then 
            DrawRoundedBox(15, 0, 0, w, h, Color(255, 255, 255, self.HoverAlpha * 30)) 
        end
        
        -- X icon
        surface.SetDrawColor(Colors.TextPrimary)
        surface.DrawLine(10, 10, w - 10, h - 10)
        surface.DrawLine(w - 10, 10, 10, h - 10)
    end
    
    -- Main content area with tabs
    local content = vgui.Create("DPanel", frame)
    content:SetPos(20, 70)
    content:SetSize(frame:GetWide() - 40, frame:GetTall() - 130)
    content.Paint = function() end
    
    -- Create tabs
    local tabs = vgui.Create("DPanel", content)
    tabs:SetPos(0, 0)
    tabs:SetSize(content:GetWide(), 40)
    tabs.Paint = function() end
    
    local tabButtons = {}
    local tabPanels = {}
    local tabNames = {"Basic Info", "Advanced", "Appearance"}
    
    for i, name in ipairs(tabNames) do
        local tabBtn = vgui.Create("DButton", tabs)
        tabBtn:SetPos((i-1) * (content:GetWide() / #tabNames), 0)
        tabBtn:SetSize(content:GetWide() / #tabNames, 40)
        tabBtn:SetText("")
        tabBtn.Active = i == 1
        tabBtn.HoverAlpha = 0
        tabBtn.Alpha = 0
        
        -- Animation
        CreateAnimation(tabBtn, "Alpha", 255, 0.5 / self.AnimationSpeed, "OutExpo")
        
        tabBtn.Paint = function(self, w, h)
            local textColor = self.Active and Colors.Primary or Colors.TextSecondary
            local alpha = self.Alpha
            
            -- Bottom border
            surface.SetDrawColor(Colors.Border.r, Colors.Border.g, Colors.Border.b, alpha)
            surface.DrawRect(0, h - 2, w, 2)
            
            -- Active indicator
            if self.Active then
                surface.SetDrawColor(Colors.Primary.r, Colors.Primary.g, Colors.Primary.b, alpha)
                surface.DrawRect(0, h - 2, w, 2)
            end
            
            -- Hover effect
            if self.HoverAlpha > 0 and not self.Active then
                surface.SetDrawColor(Colors.Primary.r, Colors.Primary.g, Colors.Primary.b, self.HoverAlpha * 50)
                surface.DrawRect(0, h - 2, w, 2)
            end
            
            -- Text
            draw.SimpleText(name, "LotteryFont_Medium", w/2, h/2, Color(textColor.r, textColor.g, textColor.b, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        
        tabBtn.OnCursorEntered = function(self)
            if not self.Active then
                CreateAnimation(self, "HoverAlpha", 1, 0.2 / LotteryUI.AnimationSpeed)
            end
        end
        
        tabBtn.OnCursorExited = function(self)
            if not self.Active then
                CreateAnimation(self, "HoverAlpha", 0, 0.2 / LotteryUI.AnimationSpeed)
            end
        end
        
        tabBtn.DoClick = function(self)
            -- Update tab states
            for j, btn in ipairs(tabButtons) do
                btn.Active = (j == i)
                if j == i then
                    CreateAnimation(tabPanels[j], "Alpha", 255, 0.3 / LotteryUI.AnimationSpeed, "OutExpo")
                    tabPanels[j]:SetVisible(true)
                else
                    CreateAnimation(tabPanels[j], "Alpha", 0, 0.2 / LotteryUI.AnimationSpeed)
                    timer.Simple(0.2 / LotteryUI.AnimationSpeed, function()
                        if IsValid(tabPanels[j]) then
                            tabPanels[j]:SetVisible(false)
                        end
                    end)
                end
            end
            
            if LotteryUI.SoundEnabled then
                surface.PlaySound("ui/buttonclick.wav")
            end
        end
        
        table.insert(tabButtons, tabBtn)
        
        -- Create tab panel
        local tabPanel = vgui.Create("DPanel", content)
        tabPanel:SetPos(0, 50)
        tabPanel:SetSize(content:GetWide(), content:GetTall() - 50)
        tabPanel:SetVisible(i == 1)
        tabPanel.Alpha = i == 1 and 255 or 0
        tabPanel.Paint = function() end
        
        table.insert(tabPanels, tabPanel)
    end
    
    -- Form fields
    local fieldValues = {}
    
    -- Basic Info Tab (Tab 1)
    local basicFields = {
        {
            id = "type",
            label = "Lottery ID",
            placeholder = "Enter unique ID (e.g. 'special_event')",
            tooltip = "A unique identifier for this lottery type",
            type = "text",
            required = true
        },
        {
            id = "name",
            label = "Display Name",
            placeholder = "Enter display name (e.g. 'Special Event')",
            tooltip = "The name shown to players",
            type = "text",
            required = true
        },
        {
            id = "duration",
            label = "Active Duration",
            placeholder = "How long players can enter (in seconds)",
            tooltip = "How long the lottery will be open for entries",
            type = "number",
            default = 3600,
            min = 60,
            timeDisplay = true,
            required = true
        },
        {
            id = "interval",
            label = "Repeat Interval",
            placeholder = "Time between lottery starts (in seconds)",
            tooltip = "How often this lottery will run",
            type = "number",
            default = 86400,
            min = 300,
            timeDisplay = true,
            required = true
        },
        {
            id = "cost",
            label = "Entry Cost",
            placeholder = "Cost per ticket",
            tooltip = "How much each ticket costs",
            type = "number",
            default = 1000,
            min = 1,
            moneyDisplay = true,
            required = true
        },
        {
            id = "prize",
            label = "Base Prize",
            placeholder = "Starting prize pool",
            tooltip = "The minimum prize pool",
            type = "number",
            default = 10000,
            min = 100,
            moneyDisplay = true,
            required = true
        }
    }
    
    -- Advanced Tab (Tab 2)
    local advancedFields = {
        {
            id = "min_players",
            label = "Minimum Players",
            placeholder = "Minimum players required",
            tooltip = "Lottery won't start without this many players",
            type = "number",
            default = 2,
            min = 1
        },
        {
            id = "max_entries",
            label = "Max Entries Per Player",
            placeholder = "Maximum tickets per player",
            tooltip = "How many tickets each player can buy",
            type = "number",
            default = 5,
            min = 1
        },
        {
            id = "vip_only",
            label = "VIP Only",
            tooltip = "Only VIP players can join this lottery",
            type = "checkbox",
            default = false
        },
        {
            id = "auto_start",
            label = "Auto Start",
            tooltip = "Automatically start this lottery when the server starts",
            type = "checkbox",
            default = true
        },
        {
            id = "announce_winners",
            label = "Announce Winners",
            tooltip = "Broadcast winner announcements to all players",
            type = "checkbox",
            default = true
        },
        {
            id = "prize_multiplier",
            label = "Prize Multiplier",
            tooltip = "Multiply the prize by this amount for each player",
            type = "slider",
            default = 1.0,
            min = 0.1,
            max = 5.0,
            decimals = 1
        }
    }
    
    -- Create form fields for Basic Info tab
    local yOffset = 10
    for i, field in ipairs(basicFields) do
        -- Initialize default value
        fieldValues[field.id] = field.default
        
        -- Field container with animation
        local fieldPanel = vgui.Create("DPanel", tabPanels[1])
        fieldPanel:SetPos(0, yOffset)
        fieldPanel:SetSize(tabPanels[1]:GetWide(), 70)
        fieldPanel.Alpha = 0
        fieldPanel.SlideOffset = 30
        
        -- Staggered animation
        timer.Simple(i * 0.05 / LotteryUI.AnimationSpeed, function()
            if not IsValid(fieldPanel) then return end
            CreateAnimation(fieldPanel, "Alpha", 255, 0.4 / LotteryUI.AnimationSpeed, "OutExpo")
            CreateAnimation(fieldPanel, "SlideOffset", 0, 0.5 / LotteryUI.AnimationSpeed, "OutBack")
        end)
        
        fieldPanel.Paint = function(self, w, h)
            local xOffset = self.SlideOffset
            
            -- Label
            draw.SimpleText(field.label, "LotteryFont_Medium", xOffset, 15, 
                Color(Colors.TextPrimary.r, Colors.TextPrimary.g, Colors.TextPrimary.b, self.Alpha), 
                TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            
            -- Required indicator
            if field.required then
                draw.SimpleText("*", "LotteryFont_Medium", xOffset + surface.GetTextSize(field.label) + 5, 15, 
                    Color(Colors.Danger.r, Colors.Danger.g, Colors.Danger.b, self.Alpha), 
                    TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
            
            -- Tooltip
            if field.tooltip then
                draw.SimpleText("[i]", "LotteryFont_Medium", w - 20 - xOffset, 15, 
                    Color(Colors.TextSecondary.r, Colors.TextSecondary.g, Colors.TextSecondary.b, self.Alpha), 
                    TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
        end
        
        -- Create appropriate input control
        if field.type == "text" or field.type == "number" then
            local input = vgui.Create("DTextEntry", fieldPanel)
            input:SetPos(0, 35)
            input:SetSize(fieldPanel:GetWide(), 30)
            input:SetPlaceholderText(field.placeholder)
            input:SetFont("LotteryFont_Medium")
            input:SetTextColor(Colors.TextPrimary)
            input.Alpha = 0
            
            -- Animation
            timer.Simple((i * 0.05 + 0.1) / LotteryUI.AnimationSpeed, function()
                if not IsValid(input) then return end
                CreateAnimation(input, "Alpha", 255, 0.4 / LotteryUI.AnimationSpeed)
            end)
            
            input.Paint = function(self, w, h)
                draw.RoundedBox(6, 0, 0, w, h, Colors.CardBg)
                
                -- Border
                if self:HasFocus() then
                    surface.SetDrawColor(Colors.Primary)
                    surface.DrawOutlinedRect(0, 0, w, h, 2)
                else
                    surface.SetDrawColor(Colors.Border)
                    surface.DrawOutlinedRect(0, 0, w, h, 1)
                end
                
                -- Text
                self:DrawTextEntryText(Colors.TextPrimary, Colors.Primary, Colors.TextPrimary)
                
                -- Placeholder
                if self:GetValue() == "" and not self:HasFocus() then
                    draw.SimpleText(self:GetPlaceholderText(), self:GetFont(), 5, h/2, 
                        Color(Colors.TextSecondary.r, Colors.TextSecondary.g, Colors.TextSecondary.b, self.Alpha * 0.7), 
                        TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                end
            end
            
            if field.type == "number" then
                input:SetNumeric(true)
                if field.default then
                    input:SetValue(field.default)
                end
            end
            
            input.OnChange = function(self)
                local value = self:GetValue()
                if field.type == "number" then
                    value = tonumber(value) or 0
                    if field.min and value < field.min then
                        value = field.min
                        self:SetValue(value)
                    end
                end
                
                fieldValues[field.id] = value
                
                -- Update preview if available
                if UpdatePreview then UpdatePreview() end
            end
            
            -- Add tooltip
            if field.tooltip then
                CreateTooltip(fieldPanel, field.tooltip)
            end
            
            -- Add time or money display for certain fields
            if field.timeDisplay or field.moneyDisplay then
                local displayLabel = vgui.Create("DLabel", fieldPanel)
                displayLabel:SetPos(fieldPanel:GetWide() - 200, 35)
                displayLabel:SetSize(190, 30)
                displayLabel:SetFont("LotteryFont_Medium")
                displayLabel:SetTextColor(Colors.TextSecondary)
                displayLabel:SetContentAlignment(6) -- Right align
                
                local function UpdateDisplayLabel()
                    local value = tonumber(input:GetValue()) or 0
                    
                    if field.timeDisplay then
                        local timeStr = Lottery.FormatTime(value)
                        displayLabel:SetText("(" .. timeStr .. ")")
                    elseif field.moneyDisplay and DarkRP then
                        displayLabel:SetText("(" .. DarkRP.formatMoney(value) .. ")")
                    end
                end
                
                input.OnChange = function(self)
                    local value = self:GetValue()
                    if field.type == "number" then
                        value = tonumber(value) or 0
                        if field.min and value < field.min then
                            value = field.min
                            self:SetValue(value)
                        end
                    end
                    
                    fieldValues[field.id] = value
                    UpdateDisplayLabel()
                    
                    -- Update preview if available
                    if UpdatePreview then UpdatePreview() end
                end
                
                -- Initial update
                UpdateDisplayLabel()
            end
        end
        
        yOffset = yOffset + 80
    end
    
    -- Create form fields for Advanced tab
    yOffset = 10
    for i, field in ipairs(advancedFields) do
        -- Initialize default value
        fieldValues[field.id] = field.default
        
        -- Field container with animation
        local fieldPanel = vgui.Create("DPanel", tabPanels[2])
        fieldPanel:SetPos(0, yOffset)
        fieldPanel:SetSize(tabPanels[2]:GetWide(), field.type == "slider" and 80 or 60)
        fieldPanel.Alpha = 0
        fieldPanel.SlideOffset = 30
        
        -- Animation will be triggered when tab is shown
        fieldPanel.Paint = function(self, w, h)
            local xOffset = self.SlideOffset
            
            -- Label
            draw.SimpleText(field.label, "LotteryFont_Medium", xOffset, 15, 
                Color(Colors.TextPrimary.r, Colors.TextPrimary.g, Colors.TextPrimary.b, self.Alpha), 
                TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            
            -- Tooltip
            if field.tooltip then
                draw.SimpleText("[i]", "LotteryFont_Medium", w - 20 - xOffset, 15, 
                    Color(Colors.TextSecondary.r, Colors.TextSecondary.g, Colors.TextSecondary.b, self.Alpha), 
                    TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
        end
        
        -- Create appropriate control based on field type
        if field.type == "number" then
            local input = vgui.Create("DTextEntry", fieldPanel)
            input:SetPos(0, 35)
            input:SetSize(fieldPanel:GetWide() / 2, 30)
            input:SetPlaceholderText(field.placeholder)
            input:SetFont("LotteryFont_Medium")
            input:SetTextColor(Colors.TextPrimary)
            input:SetNumeric(true)
            
            if field.default then
                input:SetValue(field.default)
            end
            
            input.Paint = function(self, w, h)
                draw.RoundedBox(6, 0, 0, w, h, Colors.CardBg)
                
                -- Border
                if self:HasFocus() then
                    surface.SetDrawColor(Colors.Primary)
                    surface.DrawOutlinedRect(0, 0, w, h, 2)
                else
                    surface.SetDrawColor(Colors.Border)
                    surface.DrawOutlinedRect(0, 0, w, h, 1)
                end
                
                -- Text
                self:DrawTextEntryText(Colors.TextPrimary, Colors.Primary, Colors.TextPrimary)
                
                -- Placeholder
                if self:GetValue() == "" and not self:HasFocus() then
                    draw.SimpleText(self:GetPlaceholderText(), self:GetFont(), 5, h/2, 
                        Color(Colors.TextSecondary.r, Colors.TextSecondary.g, Colors.TextSecondary.b, fieldPanel.Alpha * 0.7), 
                        TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                end
            end
            
            input.OnChange = function(self)
                local value = tonumber(self:GetValue()) or 0
                if field.min and value < field.min then
                    value = field.min
                    self:SetValue(value)
                end
                
                fieldValues[field.id] = value
            end
            
            -- Add tooltip
            if field.tooltip then
                CreateTooltip(fieldPanel, field.tooltip)
            end
        elseif field.type == "checkbox" then
            -- Modern toggle switch
            local checkbox = vgui.Create("DButton", fieldPanel)
            checkbox:SetPos(fieldPanel:GetWide() - 70, 0)
            checkbox:SetSize(60, 30)
            checkbox:SetText("")
            checkbox.Checked = field.default or false
            checkbox.ToggleOffset = checkbox.Checked and 30 or 0
            
            checkbox.Paint = function(self, w, h)
                -- Track background
                local bgColor = self.Checked and Colors.Primary or Colors.Border
                draw.RoundedBox(h/2, 0, 0, w, h, 
                    Color(bgColor.r, bgColor.g, bgColor.b, fieldPanel.Alpha))
                
                -- Toggle handle
                draw.RoundedBox(h/2 - 4, self.ToggleOffset, 4, h - 8, 
                    Color(Colors.TextPrimary.r, Colors.TextPrimary.g, Colors.TextPrimary.b, fieldPanel.Alpha))
            end
            
            checkbox.DoClick = function(self)
                self.Checked = not self.Checked
                fieldValues[field.id] = self.Checked
                
                -- Animate toggle
                CreateAnimation(self, "ToggleOffset", self.Checked and 30 or 0, 0.2 / LotteryUI.AnimationSpeed, "OutBack")
                
                -- Play sound
                if LotteryUI.SoundEnabled then
                    surface.PlaySound("ui/buttonclick.wav")
                end
            end
            
            -- Add tooltip
            if field.tooltip then
                CreateTooltip(fieldPanel, field.tooltip)
            end
        elseif field.type == "slider" then
            -- Modern slider
            local slider = vgui.Create("DNumSlider", fieldPanel)
            slider:SetPos(0, 35)
            slider:SetSize(fieldPanel:GetWide(), 40)
            slider:SetMin(field.min or 0)
            slider:SetMax(field.max or 10)
            slider:SetValue(field.default or 0)
            slider:SetDecimals(field.decimals or 0)
            
            -- Style the slider
            slider.Label:SetTextColor(Colors.TextSecondary)
            slider.TextArea:SetTextColor(Colors.TextPrimary)
            
            -- Override slider paint
            slider.Slider.Paint = function(self, w, h)
                draw.RoundedBox(h/2, 0, h/2 - 2, w, 4, 
                    Color(Colors.Border.r, Colors.Border.g, Colors.Border.b, fieldPanel.Alpha))
                draw.RoundedBox(h/2, 0, h/2 - 2, self:GetSlideX(), 4, 
                    Color(Colors.Primary.r, Colors.Primary.g, Colors.Primary.b, fieldPanel.Alpha))
            end
            
            -- Override knob paint
            slider.Slider.Knob.Paint = function(self, w, h)
                draw.RoundedBox(h/2, 0, 0, w, h, 
                    Color(Colors.Primary.r, Colors.Primary.g, Colors.Primary.b, fieldPanel.Alpha))
                draw.RoundedBox(h/2 - 2, 2, 2, w - 4, h - 4, 
                    Color(Colors.TextPrimary.r, Colors.TextPrimary.g, Colors.TextPrimary.b, fieldPanel.Alpha))
            end
            
            slider.OnValueChanged = function(self, val)
                fieldValues[field.id] = val
            end
            
            -- Add tooltip
            if field.tooltip then
                CreateTooltip(fieldPanel, field.tooltip)
            end
        end
        
        yOffset = yOffset + (field.type == "slider" and 90 or 70)
    end
    
    -- Appearance Tab (Tab 3)
    local appearancePanel = tabPanels[3]
    
    -- Color picker for lottery
    local colorLabel = vgui.Create("DLabel", appearancePanel)
    colorLabel:SetPos(20, 20)
    colorLabel:SetText("Lottery Color:")
    colorLabel:SetFont("LotteryFont_Medium")
    colorLabel:SetTextColor(Colors.TextPrimary)
    colorLabel.Alpha = 0
    
    local colorMixer = vgui.Create("DColorMixer", appearancePanel)
    colorMixer:SetPos(20, 50)
    colorMixer:SetSize(appearancePanel:GetWide() - 40, 200)
    colorMixer:SetPalette(true)
    colorMixer:SetAlphaBar(false)
    colorMixer:SetWangs(true)
    colorMixer:SetColor(Color(52, 152, 219))
    colorMixer.Alpha = 0
    
    -- Icon selection
    local iconLabel = vgui.Create("DLabel", appearancePanel)
    iconLabel:SetPos(20, 270)
    iconLabel:SetText("Lottery Icon:")
    iconLabel:SetFont("LotteryFont_Medium")
    iconLabel:SetTextColor(Colors.TextPrimary)
    iconLabel.Alpha = 0
    
    local iconOptions = {
        ["icon16/money.png"] = "Money",
        ["icon16/money_add.png"] = "Money Add",
        ["icon16/money_delete.png"] = "Money Delete",
        ["icon16/star.png"] = "Star",
        ["icon16/award_star_gold_1.png"] = "Gold Star",
        ["icon16/coins.png"] = "Coins",
        ["icon16/ruby.png"] = "Ruby",
        ["icon16/heart.png"] = "Heart",
        ["icon16/lightning.png"] = "Lightning",
        ["icon16/wand.png"] = "Magic Wand"
    }
    
    local iconList = vgui.Create("DIconLayout", appearancePanel)
    iconList:SetPos(20, 300)
    iconList:SetSize(appearancePanel:GetWide() - 40, 150)
    iconList:SetSpaceX(10)
    iconList:SetSpaceY(10)
    iconList.Alpha = 0
    
    local selectedIcon = "icon16/money.png"
    
    for icon, name in pairs(iconOptions) do
        local iconBtn = iconList:Add("DButton")
        iconBtn:SetSize(80, 80)
        iconBtn:SetText("")
        iconBtn.Selected = (icon == selectedIcon)
        iconBtn.HoverAlpha = 0
        
        iconBtn.Paint = function(self, w, h)
            -- Background
            local bgColor = self.Selected and Colors.Primary or Colors.CardBg
            draw.RoundedBox(6, 0, 0, w, h, 
                Color(bgColor.r, bgColor.g, bgColor.b, iconList.Alpha))
            
            -- Hover effect
            if self.HoverAlpha > 0 and not self.Selected then
                draw.RoundedBox(6, 0, 0, w, h, 
                    Color(Colors.Primary.r, Colors.Primary.g, Colors.Primary.b, self.HoverAlpha * 30 * (iconList.Alpha / 255)))
            end
            
            -- Icon
            surface.SetDrawColor(255, 255, 255, iconList.Alpha)
            surface.SetMaterial(Material(icon))
            surface.DrawTexturedRect(w/2 - 16, h/2 - 16, 32, 32)
            
            -- Name
            draw.SimpleText(name, "LotteryFont_Small", w/2, h - 10, 
                Color(Colors.TextSecondary.r, Colors.TextSecondary.g, Colors.TextSecondary.b, iconList.Alpha), 
                TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        
        iconBtn.OnCursorEntered = function(self)
            if not self.Selected then
                CreateAnimation(self, "HoverAlpha", 1, 0.2 / LotteryUI.AnimationSpeed)
            end
        end
        
        iconBtn.OnCursorExited = function(self)
            if not self.Selected then
                CreateAnimation(self, "HoverAlpha", 0, 0.2 / LotteryUI.AnimationSpeed)
            end
        end
        
        iconBtn.DoClick = function(self)
            -- Update selection
            for _, child in pairs(iconList:GetChildren()) do
                child.Selected = false
            end
            self.Selected = true
            selectedIcon = icon
            
            if LotteryUI.SoundEnabled then
                surface.PlaySound("ui/buttonclick.wav")
            end
        end
    end
    
    -- Animation for appearance tab
    tabButtons[3].DoClick = function(self)
        -- Update tab states
        for j, btn in ipairs(tabButtons) do
            btn.Active = (j == 3)
            if j == 3 then
                CreateAnimation(tabPanels[j], "Alpha", 255, 0.3 / LotteryUI.AnimationSpeed, "OutExpo")
                tabPanels[j]:SetVisible(true)
                
                -- Animate appearance tab elements
                CreateAnimation(colorLabel, "Alpha", 255, 0.4 / LotteryUI.AnimationSpeed, "OutExpo")
                CreateAnimation(colorMixer, "Alpha", 255, 0.5 / LotteryUI.AnimationSpeed, "OutExpo")
                CreateAnimation(iconLabel, "Alpha", 255, 0.6 / LotteryUI.AnimationSpeed, "OutExpo")
                CreateAnimation(iconList, "Alpha", 255, 0.7 / LotteryUI.AnimationSpeed, "OutExpo")
            else
                CreateAnimation(tabPanels[j], "Alpha", 0, 0.2 / LotteryUI.AnimationSpeed)
                timer.Simple(0.2 / LotteryUI.AnimationSpeed, function()
                    if IsValid(tabPanels[j]) then
                        tabPanels[j]:SetVisible(false)
                    end
                end)
            end
        end
        
        if LotteryUI.SoundEnabled then
            surface.PlaySound("ui/buttonclick.wav")
        end
    end
    
    -- Preview card
    local previewPanel = vgui.Create("DPanel", frame)
    previewPanel:SetPos(frame:GetWide() - 220, frame:GetTall() - 240)
    previewPanel:SetSize(200, 160)
    previewPanel.Alpha = 0
    
    -- Animation
    CreateAnimation(previewPanel, "Alpha", 255, 0.6 / self.AnimationSpeed, "OutExpo")
    
    previewPanel.Paint = function(self, w, h)
        draw.SimpleText("Preview", "LotteryFont_Medium", w/2, -20, 
            Color(Colors.TextSecondary.r, Colors.TextSecondary.g, Colors.TextSecondary.b, self.Alpha), 
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    
    -- Preview card
    local previewCard = vgui.Create("DPanel", previewPanel)
    previewCard:SetPos(0, 0)
    previewCard:SetSize(previewPanel:GetWide(), previewPanel:GetTall())
    
    -- Update preview function
    function UpdatePreview()
        previewCard.Paint = function(self, w, h)
            -- Card background
            draw.RoundedBox(8, 0, 0, w, h, Colors.CardBg)
            
            -- Border
            surface.SetDrawColor(Colors.Border)
            surface.DrawOutlinedRect(0, 0, w, h, 1)
            
            -- Title
            local name = fieldValues["name"] or "New Lottery"
            draw.SimpleText(name, "LotteryFont_Medium", 15, 15, Colors.TextPrimary)
            
            -- Status indicator
            local statusColor = Colors.Success
            local statusText = "Enabled"
            
            draw.RoundedBox(4, w - 85, 15, 70, 25, statusColor)
            draw.SimpleText(statusText, "LotteryFont_Small", w - 50, 27, Colors.TextPrimary, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            
            -- Details
            local cost = fieldValues["cost"] or 1000
            local prize = fieldValues["prize"] or 10000
            local duration = fieldValues["duration"] or 3600
            
            local costText = DarkRP and DarkRP.formatMoney(cost) or "$" .. cost
            local prizeText = DarkRP and DarkRP.formatMoney(prize) or "$" .. prize
            
            -- Format time values
            local function FormatTime(seconds)
                if seconds >= 86400 then
                    return math.floor(seconds / 86400) .. " days"
                elseif seconds >= 3600 then
                    return math.floor(seconds / 3600) .. " hours"
                elseif seconds >= 60 then
                    return math.floor(seconds / 60) .. " minutes"
                else
                    return seconds .. " seconds"
                end
            end
            
            -- Icon
            surface.SetDrawColor(colorMixer:GetColor())
            surface.SetMaterial(Material(selectedIcon))
            surface.DrawTexturedRect(15, 50, 16, 16)
            
            draw.SimpleText("Entry: " .. costText, "LotteryFont_Small", 40, 58, Colors.TextSecondary, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText("Prize: " .. prizeText, "LotteryFont_Medium", 15, 85, colorMixer:GetColor(), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText("Duration: " .. FormatTime(duration), "LotteryFont_Small", 15, 110, Colors.TextSecondary, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            
            -- VIP indicator
            if fieldValues["vip_only"] then
                draw.RoundedBox(4, 10, h - 40, w - 20, 30, Color(138, 43, 226))
                draw.SimpleText("VIP Only", "LotteryFont_Small", w/2, h - 25, Colors.TextPrimary, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end
    end
    
    -- Initialize preview
    UpdatePreview()
    
    -- Action buttons
    local buttonsPanel = vgui.Create("DPanel", frame)
    buttonsPanel:SetPos(20, frame:GetTall() - 60)
    buttonsPanel:SetSize(frame:GetWide() - 40, 40)
    buttonsPanel.Paint = function() end
    
    -- Cancel button
    local cancelBtn = CreateModernButton(buttonsPanel, "Cancel", 0, 0, 140, 40, function()
        -- Close animation
        CreateAnimation(frame, "Alpha", 0, 0.2 / self.AnimationSpeed)
        CreateAnimation(frame, "ScaleOffset", 0.1, 0.2 / self.AnimationSpeed, "OutQuad")
        
        timer.Simple(0.2 / self.AnimationSpeed, function()
            if IsValid(frame) then frame:Close() end
        end)
    end, {backgroundColor = Colors.CardBg})
    
    -- Create button
    local createBtn = CreateModernButton(buttonsPanel, "Create Lottery", buttonsPanel:GetWide() - 160, 0, 160, 40, function()
        -- Validate inputs
        local lotteryType = fieldValues["type"]
        local name = fieldValues["name"]
        local duration = tonumber(fieldValues["duration"])
        local interval = tonumber(fieldValues["interval"])
        local cost = tonumber(fieldValues["cost"])
        local prize = tonumber(fieldValues["prize"])
        local min_players = tonumber(fieldValues["min_players"]) or 2
        local max_entries = tonumber(fieldValues["max_entries"]) or 5
        local vip_only = fieldValues["vip_only"] or false
        local color = colorMixer:GetColor()
        
        -- Validation
        if not lotteryType or lotteryType == "" then
            notification.AddLegacy("Please enter a lottery ID", NOTIFY_ERROR, 3)
            return
        end
        
        if not name or name == "" then
            notification.AddLegacy("Please enter a display name", NOTIFY_ERROR, 3)
            return
        end
        
        if not duration or duration < 60 then
            notification.AddLegacy("Duration must be at least 60 seconds", NOTIFY_ERROR, 3)
            return
        end
        
        if not interval or interval < duration then
            notification.AddLegacy("Interval must be greater than duration", NOTIFY_ERROR, 3)
            return
        end
        
        if not cost or cost < 1 then
            notification.AddLegacy("Entry cost must be at least 1", NOTIFY_ERROR, 3)
            return
        end
        
        if not prize or prize < cost then
            notification.AddLegacy("Base prize must be at least equal to entry cost", NOTIFY_ERROR, 3)
            return
        end
        
        -- Show creating animation
        local notification = vgui.Create("DPanel")
        notification:SetSize(250, 40)
        notification:SetPos(ScrW() / 2 - 125, ScrH() - 100)
        notification.Alpha = 0
        notification.LifeTime = CurTime() + 3
        
        CreateAnimation(notification, "Alpha", 255, 0.3 / self.AnimationSpeed)
        
        notification.Paint = function(self, w, h)
            local timeLeft = self.LifeTime - CurTime()
            if timeLeft <= 0 then
                CreateAnimation(self, "Alpha", 0, 0.3 / LotteryUI.AnimationSpeed)
                timer.Simple(0.3 / LotteryUI.AnimationSpeed, function()
                    if IsValid(self) then self:Remove() end
                end)
                return
            end
            
            draw.RoundedBox(8, 0, 0, w, h, Color(Colors.Success.r, Colors.Success.g, Colors.Success.b, self.Alpha))
            
            -- Spinner animation
            local centerX, centerY = w - 30, h/2
            local radius = 8
            local segments = 8
            local startAngle = (CurTime() * 360) % 360
            
            for i = 0, segments - 1 do
                local angle = math.rad(startAngle + i * (360 / segments))
                local alpha = 255 - (i * (255 / segments))
                
                surface.SetDrawColor(255, 255, 255, alpha * (self.Alpha / 255))
                surface.DrawRect(
                    centerX + math.cos(angle) * radius - 2,
                    centerY + math.sin(angle) * radius - 2,
                    4, 4
                )
            end
            
            draw.SimpleText("Creating lottery: " .. name, "LotteryFont_Medium", 20, h/2, Color(255, 255, 255, self.Alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        
        -- Send to server
        net.Start("lottery_create")
        net.WriteString(lotteryType)
        net.WriteString(name)
        net.WriteUInt(duration, 32)
        net.WriteUInt(interval, 32)
        net.WriteUInt(cost, 32)
        net.WriteUInt(prize, 32)
        net.WriteUInt(min_players, 16)
        net.WriteUInt(max_entries, 16)
        net.WriteBool(vip_only)
        net.WriteColor(color)
        net.SendToServer()
        
        -- Close animation
        CreateAnimation(frame, "Alpha", 0, 0.2 / self.AnimationSpeed)
        CreateAnimation(frame, "ScaleOffset", 0.1, 0.2 / self.AnimationSpeed, "OutQuad")
        
        timer.Simple(0.2 / self.AnimationSpeed, function()
            if IsValid(frame) then frame:Close() end
        end)
    end, {backgroundColor = Colors.Success, gradient = true})
end

-- Utility function for time formatting
function Lottery.FormatTime(seconds)
    if not seconds then return "00:00" end
    
    local hours = math.floor(seconds / 3600)
    local minutes = math.floor((seconds % 3600) / 60)
    local secs = math.floor(seconds % 60)
    
    if hours > 0 then
        return string.format("%02d:%02d:%02d", hours, minutes, secs)
    else
        return string.format("%02d:%02d", minutes, secs)
    end
end

-- Helper function for drawing outlined rounded boxes
function draw.OutlinedRoundedBox(bordersize, x, y, w, h, color, thickness)
    thickness = thickness or 1
    draw.RoundedBox(bordersize, x, y, w, h, color)
    draw.RoundedBox(bordersize, x + thickness, y + thickness, w - thickness * 2, h - thickness * 2, Colors.CardBg)
end

-- Modern fonts
surface.CreateFont("LotteryFont_Small", {
    font = "Roboto",
    size = 16,
    weight = 400,
    antialias = true
})

surface.CreateFont("LotteryFont_Medium", {
    font = "Roboto",
    size = 20,
    weight = 500,
    antialias = true
})

surface.CreateFont("LotteryFont_Large", {
    font = "Roboto",
    size = 28,
    weight = 700,
    antialias = true
})

-- Initialize
function LotteryUI:Initialize()
    self:LoadSettings()
    print("[Lottery] Modern UI System Initialized!")
end

-- Animation and update hook
hook.Add("Think", "LotteryUI_UpdateAnimations", function()
    UpdateAnimations()
end)

-- Initialize global variables
Lottery.CurrentJackpot = Lottery.CurrentJackpot or 0
Lottery.NextDraw = Lottery.NextDraw or 0
Lottery.PlayerTickets = Lottery.PlayerTickets or {}
Lottery.History = Lottery.History or {}
Lottery.Leaderboard = Lottery.Leaderboard or {}

-- Console command to open UI
concommand.Add("lottery_open", function()
    LotteryUI:Open()
end)

-- Chat command hook
hook.Add("OnPlayerChat", "LotteryUI_ChatCommands", function(ply, text, teamChat, isDead)
    if ply == LocalPlayer() then
        local lower = string.lower(text)
        if lower == "!lottery" or lower == "/lottery" then
            LotteryUI:Toggle()
            return true
        end
    end
end)

-- Network message handlers
if net then
    net.Receive("Lottery_ShowNotification", function()
        local type = net.ReadString()
        local data = net.ReadTable()
        
        if LotteryUI and LotteryUI.ShowNotification then
            LotteryUI:ShowNotification(type, data)
        end
    end)
    
    net.Receive("Lottery_UpdateStatus", function()
        local lotteryType = net.ReadString()
        local lotteryData = net.ReadTable()
        
        -- Update the real lottery data in your existing structure
        if LOTTERY.UI and LOTTERY.UI.interface then
            -- Update your existing lottery display with real data
            LOTTERY.UI.interface:UpdateLotteryData(lotteryType, lotteryData)
        end
    end)
    
    net.Receive("Lottery_JoinLottery", function()
        -- This is just a placeholder for the network message
        -- The actual implementation would be in your server code
    end)
end

-- Initialize on game load
hook.Add("Initialize", "LotteryUIInit", function()
    timer.Simple(1, function()
        LotteryUI:Initialize()
    end)
end)

print("[LOTTERY] Modern UI System Loaded Successfully!")