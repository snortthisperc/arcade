-- Initialize ARCADE table first
ARCADE = ARCADE or {}
ARCADE.UI = ARCADE.UI or {}
ARCADE.UI.Materials = {}
ARCADE.UI.HexPattern = {}
ARCADE.UI.Bubbles = {}

-- Futuristic fonts
surface.CreateFont("ArcadeTitleFuture", {
    font = "Roboto Condensed",
    extended = false,
    size = 48,
    weight = 900,
    antialias = true,
})

surface.CreateFont("ArcadeHeaderFuture", {
    font = "Roboto Condensed",
    extended = false,
    size = 28,
    weight = 800,
    antialias = true,
})

surface.CreateFont("ArcadeTextFuture", {
    font = "Roboto",
    extended = false,
    size = 16,
    weight = 500,
    antialias = true,
})

surface.CreateFont("ArcadeTextBoldFuture", {
    font = "Roboto",
    extended = false,
    size = 16,
    weight = 700,
    antialias = true,
})

-- Enhanced material loading function with better error handling
function ARCADE.UI:LoadMaterial(path)
    if not path or path == "" then return nil end
    
    if self.Materials[path] then
        return self.Materials[path]
    end
    
    local mat = Material(path, "smooth")
    if mat and not mat:IsError() then
        self.Materials[path] = mat
        return mat
    end
    
    -- Try alternative paths
    local altPaths = {
        "materials/" .. path .. ".png",
        "materials/" .. path .. ".jpg",
        path .. ".png",
        path .. ".jpg"
    }
    
    for _, altPath in ipairs(altPaths) do
        mat = Material(altPath, "smooth")
        if mat and not mat:IsError() then
            self.Materials[path] = mat
            return mat
        end
    end
    
    self.Materials[path] = nil
    return nil
end

-- Helper function to draw material with fallback
function ARCADE.UI:DrawMaterialOrFallback(material, x, y, w, h, fallbackText, fallbackColor)
    if material then
        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(material)
        surface.DrawTexturedRect(x, y, w, h)
        return true
    else
        -- Fallback design
        draw.RoundedBox(8, x, y, w, h, fallbackColor or Color(100, 200, 255, 200))
        if fallbackText then
            draw.SimpleText(fallbackText, "ArcadeHeaderFuture", x + w/2, y + h/2, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        return false
    end
end

-- Bubble system (restored)
function ARCADE.UI:CreateBubble()
    return {
        x = math.random(-50, ScrW() + 50),
        y = ScrH() + 50,
        vx = math.random(-30, 30),
        vy = math.random(-120, -60),
        size = math.random(15, 45),
        life = math.random(8, 15),
        maxLife = math.random(8, 15),
        alpha = math.random(30, 80),
        pulseSpeed = math.random(1, 3),
        time = 0
    }
end

function ARCADE.UI:UpdateBubbles()
    if not self.Bubbles then
        self.Bubbles = {}
        return
    end

    local frameTime = FrameTime()

    for i = #self.Bubbles, 1, -1 do
        local bubble = self.Bubbles[i]
        if bubble then
            bubble.x = bubble.x + bubble.vx * frameTime
            bubble.y = bubble.y + bubble.vy * frameTime
            bubble.life = bubble.life - frameTime
            bubble.time = bubble.time + frameTime
            
            -- Pulsing effect
            bubble.currentAlpha = bubble.alpha + math.sin(bubble.time * bubble.pulseSpeed) * 20

            if bubble.life <= 0 or bubble.y < -100 then
                table.remove(self.Bubbles, i)
            end
        end
    end

    -- Spawn new bubbles
    if #self.Bubbles < 20 and math.random() < 0.15 then
        table.insert(self.Bubbles, self:CreateBubble())
    end
end

function ARCADE.UI:DrawBubbles()
    if not self.Bubbles then return end

    for _, bubble in ipairs(self.Bubbles) do
        if bubble and bubble.currentAlpha > 0 then
            -- Outer glow
            surface.SetDrawColor(100, 200, 255, bubble.currentAlpha * 0.3)
            surface.DrawOutlinedCircle(bubble.x, bubble.y, bubble.size + 3, 2)
            
            -- Main bubble
            surface.SetDrawColor(150, 220, 255, bubble.currentAlpha)
            surface.DrawOutlinedCircle(bubble.x, bubble.y, bubble.size, 1)
            
            -- Inner highlight
            surface.SetDrawColor(200, 240, 255, bubble.currentAlpha * 0.6)
            surface.DrawOutlinedCircle(bubble.x - bubble.size * 0.3, bubble.y - bubble.size * 0.3, bubble.size * 0.3, 1)
        end
    end
end

-- Hexagonal pattern system
function ARCADE.UI:CreateHex()
    return {
        x = math.random(0, ScrW()),
        y = math.random(0, ScrH()),
        size = math.random(30, 80),
        rotation = math.random(0, 360),
        rotSpeed = math.random(-30, 30),
        alpha = math.random(10, 40),
        pulseSpeed = math.random(1, 3),
        time = 0
    }
end

function ARCADE.UI:UpdateHexPattern()
    if not self.HexPattern then
        self.HexPattern = {}
        return
    end

    local frameTime = FrameTime()

    for _, hex in ipairs(self.HexPattern) do
        if hex then
            hex.rotation = hex.rotation + hex.rotSpeed * frameTime
            hex.time = hex.time + frameTime
            hex.alpha = math.abs(math.sin(hex.time * hex.pulseSpeed)) * 30 + 10
        end
    end
end

function ARCADE.UI:DrawHexagon(x, y, size, rotation, alpha)
    local points = {}
    for i = 0, 5 do
        local angle = math.rad(rotation + i * 60)
        table.insert(points, {
            x = x + math.cos(angle) * size,
            y = y + math.sin(angle) * size
        })
    end
    
    surface.SetDrawColor(100, 200, 255, alpha)
    surface.DrawPoly(points)
end

function ARCADE.UI:DrawHexPattern()
    if not self.HexPattern then return end

    for _, hex in ipairs(self.HexPattern) do
        if hex then
            self:DrawHexagon(hex.x, hex.y, hex.size, hex.rotation, hex.alpha)
        end
    end
end

-- Initialize both patterns
ARCADE.UI.HexPattern = {}
for i = 1, 12 do
    table.insert(ARCADE.UI.HexPattern, ARCADE.UI:CreateHex())
end

ARCADE.UI.Bubbles = {}
for i = 1, 15 do
    local bubble = ARCADE.UI:CreateBubble()
    bubble.y = math.random(0, ScrH())
    table.insert(ARCADE.UI.Bubbles, bubble)
end

-- Placeholder functions to prevent errors
function ARCADE:GetPlayerData(ply)
    return {
        coins = 1000,
        gamesPlayed = 0,
        totalWins = 0
    }
end

function ARCADE:GetGameByID(gameID)
    if not self.Config or not self.Config.Games then
        return {
            id = gameID,
            name = "Test Game",
            cost = 10,
            description = "A test game"
        }
    end
    
    for _, game in ipairs(self.Config.Games) do
        if game.id == gameID then
            return game
        end
    end
    
    return nil
end

-- Initialize Config if it doesn't exist
ARCADE.Config = ARCADE.Config or {}
ARCADE.Config.Games = ARCADE.Config.Games or {
    {
        id = "test_game_1",
        name = "Test Game 1",
        description = "A sample game for testing",
        cost = 10,
        enabled = true,
        icon = "arcade/games/test1"
    },
    {
        id = "test_game_2",
        name = "Test Game 2", 
        description = "Another sample game",
        cost = 25,
        enabled = true,
        icon = "arcade/games/test2"
    }
}

-- Main UI Panel with completely new design
local PANEL = {}

function PANEL:Init()
    self:SetSize(ScrW(), ScrH())
    self:SetPos(0, 0)
    self:SetTitle("")
    self:SetDraggable(false)
    self:ShowCloseButton(false)
    self:MakePopup()

    self.currentPage = "games"
    self.animationTime = 0
    self.slideAnim = 0
    self.targetSlide = 0
    self.playerData = ARCADE:GetPlayerData(LocalPlayer())

    self:CreateInterface()
end

function PANEL:CreateInterface()
    -- Top navigation bar
    self.navbar = vgui.Create("DPanel", self)
    self.navbar:SetSize(ScrW(), 80)
    self.navbar:SetPos(0, 0)
    
    local mainPanel = self
    
    self.navbar.Paint = function(s, w, h)
        -- Gradient background
        for i = 0, h do
            local alpha = (1 - i/h) * 120
            surface.SetDrawColor(0, 0, 0, alpha)
            surface.DrawRect(0, i, w, 1)
        end
        
        -- Title
        draw.SimpleText("ARCADE SYSTEM", "ArcadeTitleFuture", 50, h/2, Color(100, 200, 255, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        
        -- Coins display
        local coins = 0
        if IsValid(mainPanel) and mainPanel.playerData then
            coins = mainPanel.playerData.coins or 0
        end
        
        local coinText = "💰 " .. string.Comma(coins) .. " COINS"
        local coinW = surface.GetTextSize(coinText)
        
        draw.RoundedBox(25, w - coinW - 80, h/2 - 20, coinW + 60, 40, Color(255, 193, 7, 200))
        draw.SimpleText(coinText, "ArcadeTextBoldFuture", w - 50, h/2, Color(0, 0, 0), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        
        -- Close button
        draw.RoundedBox(20, w - 50, h/2 - 20, 40, 40, Color(255, 69, 58, 200))
        draw.SimpleText("✕", "ArcadeHeaderFuture", w - 30, h/2, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    
    self.navbar.OnMousePressed = function(s, keyCode)
        if keyCode == MOUSE_LEFT then
            local x, y = s:CursorPos()
            if x > s:GetWide() - 50 then
                mainPanel:Close()
            end
        end
    end

    -- Tab navigation
    self.tabContainer = vgui.Create("DPanel", self)
    self.tabContainer:SetSize(ScrW(), 60)
    self.tabContainer:SetPos(0, 80)
    
    self.tabContainer.Paint = function(s, w, h)
        surface.SetDrawColor(0, 0, 0, 100)
        surface.DrawRect(0, 0, w, h)
        
        surface.SetDrawColor(100, 200, 255, 50)
        surface.DrawRect(0, h-2, w, 2)
    end

    self:CreateTabs()
    self:CreateContentPages()
end

function PANEL:CreateTabs()
    local tabs = {
        {text = "🎮 GAMES", page = "games", color = Color(100, 200, 255), icon = "arcade/ui/icons/games"},
        {text = "🛒 SHOP", page = "shop", color = Color(255, 193, 7), icon = "arcade/ui/icons/shop"},
        {text = "📊 STATS", page = "stats", color = Color(52, 199, 89), icon = "arcade/ui/icons/stats"},
        {text = "⚙️ SETTINGS", page = "settings", color = Color(142, 142, 147), icon = "arcade/ui/icons/settings"}
    }

    local tabWidth = ScrW() / #tabs
    local mainPanel = self

    for i, tab in ipairs(tabs) do
        local tabBtn = vgui.Create("DButton", self.tabContainer)
        tabBtn:SetSize(tabWidth, 60)
        tabBtn:SetPos((i-1) * tabWidth, 0)
        tabBtn:SetText("")
        tabBtn.hoverAnim = 0

        tabBtn.Paint = function(s, w, h)
            if s:IsHovered() then
                s.hoverAnim = math.Approach(s.hoverAnim, 1, FrameTime() * 8)
            else
                s.hoverAnim = math.Approach(s.hoverAnim, 0, FrameTime() * 8)
            end

            local isActive = IsValid(mainPanel) and mainPanel.currentPage == tab.page
            
            if isActive then
                surface.SetDrawColor(tab.color.r, tab.color.g, tab.color.b, 150)
                surface.DrawRect(0, 0, w, h)
                
                surface.SetDrawColor(tab.color.r, tab.color.g, tab.color.b, 255)
                surface.DrawRect(0, h-4, w, 4)
            elseif s.hoverAnim > 0 then
                surface.SetDrawColor(255, 255, 255, s.hoverAnim * 30)
                surface.DrawRect(0, 0, w, h)
            end

            -- Try to load custom icon
            local iconMat = ARCADE.UI:LoadMaterial(tab.icon)
            if iconMat then
                surface.SetDrawColor(255, 255, 255, 255)
                surface.SetMaterial(iconMat)
                surface.DrawTexturedRect(w/2 - 16, h/2 - 25, 32, 32)
                
                -- Text below icon
                local textColor = isActive and Color(255, 255, 255) or Color(200, 200, 200)
                draw.SimpleText(string.gsub(tab.text, "🎮 ", ""):gsub("🛒 ", ""):gsub("📊 ", ""):gsub("⚙️ ", ""), "ArcadeTextFuture", w/2, h/2 + 15, textColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            else
                -- Fallback to emoji + text
                local textColor = isActive and Color(255, 255, 255) or Color(200, 200, 200)
                draw.SimpleText(tab.text, "ArcadeTextBoldFuture", w/2, h/2, textColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end

        tabBtn.DoClick = function()
            mainPanel:SwitchPage(tab.page)
        end
    end
end

function PANEL:CreateContentPages()
    -- Main content area
    self.contentArea = vgui.Create("DPanel", self)
    self.contentArea:SetSize(ScrW(), ScrH() - 140)
    self.contentArea:SetPos(0, 140)
    self.contentArea.Paint = function() end

    self:CreateGamesPage()
    self:CreateShopPage()
    self:CreateStatsPage()
end

function PANEL:CreateGamesPage()
    self.gamesPage = vgui.Create("DScrollPanel", self.contentArea)
    self.gamesPage:SetSize(self.contentArea:GetWide(), self.contentArea:GetTall())
    self.gamesPage:SetPos(0, 0)

    -- Custom scrollbar
    local sbar = self.gamesPage:GetVBar()
    sbar:SetHideButtons(true)
    sbar.Paint = function(s, w, h)
        draw.RoundedBox(8, 0, 0, w, h, Color(0, 0, 0, 100))
    end
    sbar.btnGrip.Paint = function(s, w, h)
        draw.RoundedBox(8, 2, 0, w-4, h, Color(100, 200, 255, 200))
    end

    if not ARCADE or not ARCADE.Config or not ARCADE.Config.Games then
        local errorPanel = vgui.Create("DPanel", self.gamesPage)
        errorPanel:SetSize(600, 200)
        errorPanel:SetPos(ScrW()/2 - 300, 100)
        errorPanel.Paint = function(s, w, h)
            draw.RoundedBox(15, 0, 0, w, h, Color(0, 0, 0, 150))
            draw.SimpleText("🎮 NO GAMES AVAILABLE", "ArcadeHeaderFuture", w/2, h/2, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        return
    end

    -- Games in a flowing grid
    local gameW, gameH = 320, 240
    local padding = 30
    local startX = 50
    local cols = math.floor((ScrW() - startX * 2) / (gameW + padding))

    for i, game in ipairs(ARCADE.Config.Games) do
        if game.enabled then
            local row = math.floor((i-1) / cols)
            local col = (i-1) % cols

            local gameCard = vgui.Create("DPanel", self.gamesPage)
            gameCard:SetSize(gameW, gameH)
            gameCard:SetPos(startX + col * (gameW + padding), 30 + row * (gameH + padding))
            gameCard.hoverAnim = 0
            gameCard.glowAnim = 0

            local mainPanel = self

            gameCard.Paint = function(s, w, h)
                if s:IsHovered() then
                    s.hoverAnim = math.Approach(s.hoverAnim, 1, FrameTime() * 6)
                    s.glowAnim = math.Approach(s.glowAnim, 1, FrameTime() * 4)
                else
                    s.hoverAnim = math.Approach(s.hoverAnim, 0, FrameTime() * 6)
                    s.glowAnim = math.Approach(s.glowAnim, 0, FrameTime() * 4)
                end

                -- Outer glow effect
                if s.glowAnim > 0 then
                    for i = 1, 5 do
                        local alpha = (s.glowAnim * 30) / i
                        draw.RoundedBox(15, -i*2, -i*2, w + i*4, h + i*4, Color(100, 200, 255, alpha))
                    end
                end

                -- Main card
                local cardColor = Color(20, 25, 35, 200 + s.hoverAnim * 55)
                draw.RoundedBox(15, 0, 0, w, h, cardColor)

                -- Header section
                draw.RoundedBoxEx(15, 0, 0, w, 80, Color(100, 200, 255, 100), true, true, false, false)
                
                -- Game icon area - try to load custom image first
                local iconSize = 60
                local iconX, iconY = w/2 - iconSize/2, 10
                
                local gameMat = nil
                if game.icon then
                    gameMat = ARCADE.UI:LoadMaterial(game.icon)
                end
                
                if not ARCADE.UI:DrawMaterialOrFallback(gameMat, iconX, iconY, iconSize, iconSize, "🎮", Color(255, 255, 255, 200)) then
                    -- Fallback already drawn by the function
                end

                -- Game details
                draw.SimpleText(game.name, "ArcadeTextBoldFuture", w/2, 110, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                draw.SimpleText(game.description, "ArcadeTextFuture", w/2, 135, Color(180, 180, 180), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

                -- Animated cost display
                local costY = h - 50 + math.sin(CurTime() * 2) * 2
                local costText = "🪙 " .. game.cost .. " COINS"
                local costW = surface.GetTextSize(costText)
                
                draw.RoundedBox(20, w/2 - costW/2 - 20, costY - 15, costW + 40, 30, Color(255, 193, 7, 255))
                draw.SimpleText(costText, "ArcadeTextBoldFuture", w/2, costY, Color(0, 0, 0), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

                -- Play button on hover
                if s.hoverAnim > 0.5 then
                    local btnAlpha = (s.hoverAnim - 0.5) * 2 * 255
                    draw.RoundedBox(15, w/2 - 40, h/2 + 20, 80, 35, Color(52, 199, 89, btnAlpha))
                    draw.SimpleText("PLAY", "ArcadeTextBoldFuture", w/2, h/2 + 37, Color(255, 255, 255, btnAlpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
            end

            gameCard.OnMousePressed = function(s, keyCode)
                if keyCode == MOUSE_LEFT then
                    mainPanel:PlayGame(game.id)
                end
            end
        end
    end
end

function PANEL:CreateShopPage()
    self.shopPage = vgui.Create("DScrollPanel", self.contentArea)
    self.shopPage:SetSize(self.contentArea:GetWide(), self.contentArea:GetTall())
    self.shopPage:SetPos(0, 0)
    self.shopPage:SetVisible(false)

    -- Custom scrollbar
    local sbar = self.shopPage:GetVBar()
    sbar:SetHideButtons(true)
    sbar.Paint = function(s, w, h)
        draw.RoundedBox(8, 0, 0, w, h, Color(0, 0, 0, 100))
    end
    sbar.btnGrip.Paint = function(s, w, h)
        draw.RoundedBox(8, 2, 0, w-4, h, Color(255, 193, 7, 200))
    end

    local packages = {
        {coins = 10, cost = 1000, popular = false, color = Color(100, 200, 255), icon = "arcade/ui/shop/small_pack"},
        {coins = 50, cost = 4500, popular = true, color = Color(255, 193, 7), icon = "arcade/ui/shop/medium_pack"},
        {coins = 100, cost = 8000, popular = false, color = Color(52, 199, 89), icon = "arcade/ui/shop/large_pack"},
        {coins = 500, cost = 35000, popular = false, color = Color(255, 69, 58), icon = "arcade/ui/shop/mega_pack"}
    }

    for i, pkg in ipairs(packages) do
        local row = math.floor((i-1) / 2)
        local col = (i-1) % 2

        local shopCard = vgui.Create("DButton", self.shopPage)
        shopCard:SetSize(500, 160)
        shopCard:SetPos(100 + col * 550, 50 + row * 200)
        shopCard:SetText("")
        shopCard.hoverAnim = 0
        shopCard.pulseAnim = 0

        shopCard.Paint = function(s, w, h)
            if s:IsHovered() then
                s.hoverAnim = math.Approach(s.hoverAnim, 1, FrameTime() * 6)
            else
                s.hoverAnim = math.Approach(s.hoverAnim, 0, FrameTime() * 6)
            end

            s.pulseAnim = s.pulseAnim + FrameTime() * 3

            -- Pulsing border for popular items
            if pkg.popular then
                local pulseAlpha = math.abs(math.sin(s.pulseAnim)) * 100 + 50
                draw.RoundedBox(20, -3, -3, w+6, h+6, Color(255, 193, 7, pulseAlpha))
            end

            -- Main card
            local cardAlpha = 180 + s.hoverAnim * 75
            draw.RoundedBox(20, 0, 0, w, h, Color(30, 35, 45, cardAlpha))

            -- Popular badge
            if pkg.popular then
                draw.RoundedBoxEx(15, 0, 0, 120, 40, Color(255, 69, 58), true, false, false, false)
                draw.SimpleText("🔥 POPULAR", "ArcadeTextBoldFuture", 60, 20, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end

            -- Coin icon with glow - try custom image first
            local iconSize = 80
            local iconX, iconY = 40, h/2 - iconSize/2
            
            if s.hoverAnim > 0 then
                draw.RoundedBox(iconSize/2, iconX - 5, iconY - 5, iconSize + 10, iconSize + 10, Color(pkg.color.r, pkg.color.g, pkg.color.b, s.hoverAnim * 100))
            end
            
            local shopMat = ARCADE.UI:LoadMaterial(pkg.icon)
            if not ARCADE.UI:DrawMaterialOrFallback(shopMat, iconX, iconY, iconSize, iconSize, "💰", pkg.color) then
                -- Fallback already drawn
            end

            -- Package info
            draw.SimpleText(pkg.coins .. " COINS", "ArcadeHeaderFuture", 150, h/2 - 20, Color(255, 255, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText("$" .. string.Comma(pkg.cost), "ArcadeTextFuture", 150, h/2 + 10, Color(180, 180, 180), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

            -- Buy button
            local btnW, btnH = 100, 50
            local btnX, btnY = w - btnW - 30, h/2 - btnH/2
            
            draw.RoundedBox(25, btnX, btnY, btnW, btnH, Color(52, 199, 89, 200 + s.hoverAnim * 55))
            draw.SimpleText("BUY", "ArcadeTextBoldFuture", btnX + btnW/2, btnY + btnH/2, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        shopCard.DoClick = function()
            -- Placeholder for shop functionality
            print("[ARCADE] Attempting to buy " .. pkg.coins .. " coins for $" .. pkg.cost)
        end
    end
end

function PANEL:CreateStatsPage()
    self.statsPage = vgui.Create("DPanel", self.contentArea)
    self.statsPage:SetSize(self.contentArea:GetWide(), self.contentArea:GetTall())
    self.statsPage:SetPos(0, 0)
    self.statsPage:SetVisible(false)

    self.statsPage.Paint = function(s, w, h)
        -- Futuristic stats display
        draw.RoundedBox(20, w/2 - 300, h/2 - 150, 600, 300, Color(20, 25, 35, 200))
        
        draw.SimpleText("📊 STATISTICS", "ArcadeHeaderFuture", w/2, h/2 - 100, Color(52, 199, 89), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Advanced statistics coming soon...", "ArcadeTextFuture", w/2, h/2 - 50, Color(180, 180, 180), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        
        -- Animated loading bars
        local barY = h/2
        for i = 1, 3 do
            local progress = math.abs(math.sin(CurTime() * 2 + i)) * 200
            draw.RoundedBox(10, w/2 - 200, barY + i * 30, 400, 20, Color(40, 40, 40))
            draw.RoundedBox(10, w/2 - 200, barY + i * 30, progress, 20, Color(52, 199, 89, 150))
        end
    end
end

function PANEL:SwitchPage(page)
    if self.currentPage == page then return end
    self.currentPage = page

    if IsValid(self.gamesPage) then self.gamesPage:SetVisible(false) end
    if IsValid(self.shopPage) then self.shopPage:SetVisible(false) end
    if IsValid(self.statsPage) then self.statsPage:SetVisible(false) end

    if page == "games" and IsValid(self.gamesPage) then
        self.gamesPage:SetVisible(true)
    elseif page == "shop" and IsValid(self.shopPage) then
        self.shopPage:SetVisible(true)
    elseif page == "stats" and IsValid(self.statsPage) then
        self.statsPage:SetVisible(true)
    end
end

function PANEL:PlayGame(gameID)
    local game = ARCADE:GetGameByID(gameID)
    if not game then
        Derma_Message("Game not found!", "Error", "OK")
        return
    end

    if not self.playerData then
        Derma_Message("Player data not loaded yet, please try again!", "Error", "OK")
        return
    end

    if self.playerData.coins < game.cost then
        Derma_Message("Not enough coins! You need " .. game.cost .. " coins to play this game.", "Insufficient Coins", "OK")
        return
    end

    -- Send network message if available
    if net then
        net.Start("ARCADE_PlayGame")
        net.WriteString(gameID)
        net.SendToServer()
    else
        print("[ARCADE] Network not available - simulating game play for: " .. game.name)
    end

    self:Close()
end

function PANEL:Think()
    if not self.animationTime then self.animationTime = 0 end
    self.animationTime = self.animationTime + FrameTime()

    -- Update both animation systems
    if ARCADE.UI and ARCADE.UI.UpdateHexPattern then
        ARCADE.UI:UpdateHexPattern()
    end
    
    if ARCADE.UI and ARCADE.UI.UpdateBubbles then
        ARCADE.UI:UpdateBubbles()
    end
end

function PANEL:Paint(w, h)
    -- Enhanced background blur
    Derma_DrawBackgroundBlur(self, self.m_fCreateTime)
    Derma_DrawBackgroundBlur(self, self.m_fCreateTime)

    -- Animated gradient background
    for i = 0, h, 4 do
        local alpha = math.abs(math.sin((i/h + CurTime()) * 2)) * 20 + 40
        surface.SetDrawColor(0, 10, 20, alpha)
        surface.DrawRect(0, i, w, 4)
    end

    -- Draw hexagonal pattern (background layer)
    if ARCADE.UI and ARCADE.UI.DrawHexPattern then
        ARCADE.UI:DrawHexPattern()
    end
    
    -- Draw bubbles (foreground layer)
    if ARCADE.UI and ARCADE.UI.DrawBubbles then
        ARCADE.UI:DrawBubbles()
    end
end

function PANEL:OnRemove()
    if ARCADE.UI then
        ARCADE.UI.HexPattern = {}
        ARCADE.UI.Bubbles = {}
    end
end

vgui.Register("ArcadeMainMenu", PANEL, "DFrame")

-- Main ARCADE functions
function ARCADE:OpenUI()
    if IsValid(self.UI) then
        self.UI:Remove()
    end
    self.UI = nil

    self.UI = vgui.Create("ArcadeMainMenu")

    if not IsValid(self.UI) then
        print("[ARCADE] Failed to create UI panel!")
        return
    end
    
    print("[ARCADE] UI opened successfully!")
end

-- Network receivers (with safety checks)
if net then
    net.Receive("ARCADE_OpenUI", function()
        if ARCADE and ARCADE.OpenUI then
            ARCADE:OpenUI()
        else
            print("[ARCADE] Error: ARCADE.OpenUI not available!")
        end
    end)
else
    print("[ARCADE] Warning: Network library not available")
end

-- Console command
concommand.Add("arcade_open", function()
    if ARCADE and ARCADE.OpenUI then
        ARCADE:OpenUI()
    else
        print("[ARCADE] Error: ARCADE system not properly initialized!")
    end
end)

-- Chat command
hook.Add("OnPlayerChat", "ARCADE_ChatCommand", function(ply, text)
    if ply == LocalPlayer() and string.lower(text) == "!arcade" then
        if ARCADE and ARCADE.OpenUI then
            ARCADE:OpenUI()
            return true
        else
            print("[ARCADE] Error: ARCADE system not available!")
        end
    end
end)

-- Debug command to test the UI
concommand.Add("arcade_test", function()
    print("[ARCADE] Testing UI system...")
    print("ARCADE table exists:", ARCADE ~= nil)
    print("ARCADE.OpenUI exists:", ARCADE and ARCADE.OpenUI ~= nil)
    print("ARCADE.Config exists:", ARCADE and ARCADE.Config ~= nil)
    
    if ARCADE and ARCADE.OpenUI then
        ARCADE:OpenUI()
        print("[ARCADE] Test UI opened!")
    else
        print("[ARCADE] Test failed - system not ready!")
    end
end)

print("[ARCADE] Client UI system loaded successfully!")