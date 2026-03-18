-- TREX ADMIN FINAL V2.6 (FULL DISCONNECT & RESET)
-- Developer: TrexY_n1
-- Keys: [L] Menu, [V] Fly, [X] Aimbot, [Q] Target, [Z] ESP

local Player = game:GetService("Players").LocalPlayer
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RS = game:GetService("RunService")
local Camera = workspace.CurrentCamera
local TweenService = game:GetService("TweenService")

local PlayerGui = Player:WaitForChild("PlayerGui")
if PlayerGui:FindFirstChild("TrexAdminHub") then PlayerGui.TrexAdminHub:Destroy() end

local ScreenGui = Instance.new("ScreenGui", PlayerGui)
ScreenGui.Name = "TrexAdminHub"; ScreenGui.ResetOnSpawn = false

-------------------------------------------------------------------------------
-- [SETTINGS & COLORS]
-------------------------------------------------------------------------------
local flying, noclip, infJump = false, false, false
local aimbotEnabled, espEnabled = false, false
local aimTarget = "Head"
local fSpeed, fovRadius = 100, 250
local selectedPlayer = nil
local banging = false
local bangAnim = nil
local bv, bg = nil, nil
local inputConnection = nil -- Tuş bağlantısını burada tutuyoruz

local clr_gri = Color3.fromRGB(25, 25, 25)
local clr_yesil = Color3.fromRGB(0, 255, 127)
local clr_mor = Color3.fromRGB(170, 0, 255)
local clr_tab_pasif = Color3.fromRGB(30, 30, 30)

-------------------------------------------------------------------------------
-- [FUNCTIONS]
-------------------------------------------------------------------------------
local function toggleESP(state)
    espEnabled = state
    for _, p in pairs(Players:GetPlayers()) do
        if p.Character then
            if p.Character:FindFirstChild("TREX_ESP") then p.Character.TREX_ESP:Destroy() end
            if p.Character:FindFirstChild("Head") and p.Character.Head:FindFirstChild("TREX_TAG") then p.Character.Head.TREX_TAG:Destroy() end
        end
    end
end

local function resetFeatures()
    flying = false
    noclip = false
    infJump = false
    aimbotEnabled = false
    banging = false
    toggleESP(false)
    if bv then bv:Destroy(); bv = nil end
    if bg then bg:Destroy(); bg = nil end
    if bangAnim then bangAnim:Stop(); bangAnim = nil end
    if Player.Character then
        local hum = Player.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = 16; hum.PlatformStand = false end
        for _, v in pairs(Player.Character:GetDescendants()) do if v:IsA("BasePart") then v.CanCollide = true end end
    end
    -- TUŞLARI TAMAMEN DEVRE DIŞI BIRAK
    if inputConnection then inputConnection:Disconnect(); inputConnection = nil end
end

local function updateStyle(button, state)
    if button and typeof(button) == "Instance" and button:IsA("TextButton") then
        local targetColor = state and clr_yesil or clr_gri
        TweenService:Create(button, TweenInfo.new(0.3), {BackgroundColor3 = targetColor}):Play()
    end
end

-------------------------------------------------------------------------------
-- [GUI SETUP]
-------------------------------------------------------------------------------
local MainFrame = Instance.new("Frame", ScreenGui)
MainFrame.Size = UDim2.new(0, 550, 0, 320); MainFrame.Position = UDim2.new(0.5, -275, 0.5, -160)
MainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 15); MainFrame.Active = true; MainFrame.Draggable = true; MainFrame.ClipsDescendants = true
Instance.new("UICorner", MainFrame); local MainStroke = Instance.new("UIStroke", MainFrame); MainStroke.Color = Color3.fromRGB(0, 255, 255)

local Header = Instance.new("Frame", MainFrame); Header.Size = UDim2.new(1, 0, 0, 45); Header.BackgroundColor3 = Color3.fromRGB(20, 20, 20); Instance.new("UICorner", Header)
local Title = Instance.new("TextLabel", Header); Title.Size = UDim2.new(0.5, 0, 1, 0); Title.Position = UDim2.new(0.04, 0, 0, 0); Title.Text = "TREX ADMIN <font color='#00FFFF'>V2.6</font>"; Title.RichText = true; Title.TextColor3 = Color3.new(1, 1, 1); Title.BackgroundTransparency = 1; Title.Font = "GothamBold"; Title.TextSize = 20; Title.TextXAlignment = "Left"

local CloseBtn = Instance.new("TextButton", Header); CloseBtn.Size = UDim2.new(0, 35, 0, 35); CloseBtn.Position = UDim2.new(1, -40, 0, 5); CloseBtn.Text = "×"; CloseBtn.TextColor3 = Color3.fromRGB(255, 80, 80); CloseBtn.BackgroundTransparency = 1; CloseBtn.TextSize = 30
local MinBtn = Instance.new("TextButton", Header); MinBtn.Size = UDim2.new(0, 35, 0, 35); MinBtn.Position = UDim2.new(1, -75, 0, 5); MinBtn.Text = "-"; MinBtn.TextColor3 = Color3.new(1, 1, 1); MinBtn.BackgroundTransparency = 1; MinBtn.TextSize = 35

local OpenBtn = Instance.new("TextButton", ScreenGui); OpenBtn.Size = UDim2.new(0, 80, 0, 35); OpenBtn.Position = UDim2.new(1, -90, 1, -45); OpenBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 20); OpenBtn.Text = "OPEN"; OpenBtn.TextColor3 = Color3.fromRGB(0, 255, 255); OpenBtn.Visible = false; Instance.new("UICorner", OpenBtn); OpenBtn.Font = "GothamBold"; local OpenStroke = Instance.new("UIStroke", OpenBtn); OpenStroke.Color = Color3.fromRGB(0, 255, 255)

local ConfirmFrame = Instance.new("Frame", MainFrame); ConfirmFrame.Size = UDim2.new(1, 0, 1, 0); ConfirmFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 10); ConfirmFrame.ZIndex = 5000; ConfirmFrame.Visible = false; Instance.new("UICorner", ConfirmFrame)
local ConfirmTitle = Instance.new("TextLabel", ConfirmFrame); ConfirmTitle.Size = UDim2.new(1, 0, 0.4, 0); ConfirmTitle.Position = UDim2.new(0,0,0.1,0); ConfirmTitle.Text = "TREX ADMIN'den çıkmak istiyor musunuz?"; ConfirmTitle.TextColor3 = Color3.new(1,1,1); ConfirmTitle.Font = "GothamBold"; ConfirmTitle.TextSize = 18; ConfirmTitle.BackgroundTransparency = 1; ConfirmTitle.ZIndex = 5001
local YesBtn = Instance.new("TextButton", ConfirmFrame); YesBtn.Size = UDim2.new(0.35, 0, 0, 45); YesBtn.Position = UDim2.new(0.12, 0, 0.6, 0); YesBtn.Text = "EVET"; YesBtn.BackgroundColor3 = Color3.fromRGB(180, 0, 0); YesBtn.TextColor3 = Color3.new(1, 1, 1); YesBtn.Font = "GothamBold"; YesBtn.ZIndex = 5002; Instance.new("UICorner", YesBtn)
local NoBtn = Instance.new("TextButton", ConfirmFrame); NoBtn.Size = UDim2.new(0.35, 0, 0, 45); NoBtn.Position = UDim2.new(0.53, 0, 0.6, 0); NoBtn.Text = "HAYIR"; NoBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40); NoBtn.TextColor3 = Color3.new(1, 1, 1); NoBtn.Font = "GothamBold"; NoBtn.ZIndex = 5002; Instance.new("UICorner", NoBtn)

CloseBtn.MouseButton1Click:Connect(function() ConfirmFrame.Visible = true end)
NoBtn.MouseButton1Click:Connect(function() ConfirmFrame.Visible = false end)
MinBtn.MouseButton1Click:Connect(function() MainFrame.Visible = false; OpenBtn.Visible = true end)
OpenBtn.MouseButton1Click:Connect(function() MainFrame.Visible = true; OpenBtn.Visible = false end)
YesBtn.MouseButton1Click:Connect(function() resetFeatures(); ScreenGui:Destroy() end)

-------------------------------------------------------------------------------
-- [SIDEBAR & PAGES]
-------------------------------------------------------------------------------
local Sidebar = Instance.new("Frame", MainFrame); Sidebar.Size = UDim2.new(0, 140, 1, -45); Sidebar.Position = UDim2.new(0, 0, 0, 45); Sidebar.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
local SidebarLayout = Instance.new("UIListLayout", Sidebar); SidebarLayout.Padding = UDim.new(0, 5); SidebarLayout.HorizontalAlignment = "Center"; Instance.new("UIPadding", Sidebar).PaddingTop = UDim.new(0, 10)

local pages = {}
local tabButtons = {}

local function CreatePage()
    local f = Instance.new("ScrollingFrame", MainFrame); f.Size = UDim2.new(1, -160, 1, -60); f.Position = UDim2.new(0, 150, 0, 55); f.BackgroundTransparency = 1; f.Visible = false; f.AutomaticCanvasSize = Enum.AutomaticSize.Y; f.ScrollBarThickness = 2
    Instance.new("UIListLayout", f).Padding = UDim.new(0, 8); table.insert(pages, f); return f
end

local CreditsContainer = CreatePage(); local MainContainer = CreatePage(); local AimContainer = CreatePage(); local TPContainer = CreatePage()

local function createTab(name, page)
    local b = Instance.new("TextButton", Sidebar); b.Size = UDim2.new(0.9, 0, 0, 40); b.Text = name; b.Font = "GothamBold"; b.TextSize = 12; b.TextColor3 = Color3.new(1,1,1); b.BackgroundColor3 = clr_tab_pasif; Instance.new("UICorner", b)
    tabButtons[name] = b
    b.MouseButton1Click:Connect(function()
        for _,p in pairs(pages) do p.Visible = false end
        for _,btn in pairs(tabButtons) do TweenService:Create(btn, TweenInfo.new(0.3), {BackgroundColor3 = clr_tab_pasif}):Play() end
        page.Visible = true
        TweenService:Create(b, TweenInfo.new(0.3), {BackgroundColor3 = clr_mor}):Play()
    end)
end

createTab("CREDITS", CreditsContainer); createTab("MAIN MENU", MainContainer); createTab("AIMBOT", AimContainer); createTab("TELEPORT", TPContainer)
CreditsContainer.Visible = true; tabButtons["CREDITS"].BackgroundColor3 = clr_mor

local function createBtn(txt, cb, parent)
    local b = Instance.new("TextButton", parent); b.Size = UDim2.new(1, -10, 0, 40); b.Text = txt; b.BackgroundColor3 = clr_gri; b.TextColor3 = Color3.new(1,1,1); b.Font = "GothamBold"; b.TextSize = 14; Instance.new("UICorner", b)
    b.MouseButton1Click:Connect(function() cb(b) end); return b
end

-------------------------------------------------------------------------------
-- [CONTENT SETUP]
-------------------------------------------------------------------------------
local function createInfo(txt, parent)
    local l = Instance.new("TextLabel", parent); l.Size = UDim2.new(1, -10, 0, 45); l.BackgroundColor3 = Color3.fromRGB(20, 20, 20); l.TextColor3 = Color3.new(1,1,1); l.Font = "GothamBold"; l.TextSize = 15; l.Text = txt; Instance.new("UICorner", l)
    local s = Instance.new("UIStroke", l); s.Color = clr_mor; s.Thickness = 1.2; return l
end
createInfo("Owner & Developer: TrexY_n1", CreditsContainer); createInfo("Discord: trexrr", CreditsContainer); createInfo("Version: 2.6 Stable", CreditsContainer)

local InputRow = Instance.new("Frame", MainContainer); InputRow.Size = UDim2.new(1, -10, 0, 50); InputRow.BackgroundTransparency = 1
local FS = Instance.new("TextBox", InputRow); FS.Size = UDim2.new(0.48, 0, 1, 0); FS.Text = "Fly: 100"; FS.BackgroundColor3 = clr_gri; FS.TextColor3 = Color3.new(1, 1, 1); Instance.new("UICorner", FS); FS.Font = "GothamBold"; FS.TextSize = 16
local WS = Instance.new("TextBox", InputRow); WS.Size = UDim2.new(0.48, 0, 1, 0); WS.Position = UDim2.new(0.52, 0, 0, 0); WS.Text = "Walk: 16"; WS.BackgroundColor3 = clr_gri; WS.TextColor3 = Color3.new(1, 1, 1); Instance.new("UICorner", WS); WS.Font = "GothamBold"; WS.TextSize = 16

createBtn("RESET SPEEDS", function() fSpeed = 100; FS.Text = "Fly: 100"; if Player.Character then Player.Character.Humanoid.WalkSpeed = 16; WS.Text = "Walk: 16" end end, MainContainer)
local FlyBtn = createBtn("TOGGLE FLY (V)", function(b) flying = not flying; updateStyle(b, flying) end, MainContainer)
local NoclipBtn = createBtn("Noclip (Walls)", function(b) noclip = not noclip; updateStyle(b, noclip) end, MainContainer)
local InfJumpBtn = createBtn("Infinite Jump", function(b) infJump = not infJump; updateStyle(b, infJump) end, MainContainer)

local AimStatusBtn = createBtn("AIMBOT: OFF [X]", function(b) aimbotEnabled = not aimbotEnabled; b.Text = "AIMBOT: "..(aimbotEnabled and "ON [X]" or "OFF [X]"); updateStyle(b, aimbotEnabled) end, AimContainer)
local TargetBtn = createBtn("TARGET: HEAD [Q]", function(b) aimTarget = (aimTarget == "Head") and "HumanoidRootPart" or "Head"; b.Text = "TARGET: "..(aimTarget == "Head" and "HEAD [Q]" or "TORSO [Q]") end, AimContainer)
local EspStatusBtn = createBtn("ESP: OFF [Z]", function(b) toggleESP(not espEnabled); b.Text = "ESP: "..(espEnabled and "ON [Z]" or "OFF [Z]"); updateStyle(b, espEnabled) end, AimContainer)

local DropMain = createBtn("Select Player ▼", function() end, TPContainer)
local DropList = Instance.new("ScrollingFrame", TPContainer); DropList.Size = UDim2.new(1,-10,0,120); DropList.Visible = false; DropList.BackgroundColor3 = Color3.fromRGB(20,20,20); DropList.ScrollBarThickness = 2; DropList.AutomaticCanvasSize = Enum.AutomaticSize.Y; Instance.new("UIListLayout", DropList).Padding = UDim.new(0, 2)
DropMain.MouseButton1Click:Connect(function() DropList.Visible = not DropList.Visible; if DropList.Visible then for _,v in pairs(DropList:GetChildren()) do if v:IsA("TextButton") then v:Destroy() end end; for _,p in pairs(Players:GetPlayers()) do if p ~= Player then createBtn(p.DisplayName, function() selectedPlayer = p; DropMain.Text = p.DisplayName; DropList.Visible = false end, DropList) end end end end)
createBtn("TELEPORT TO PLAYER", function() if selectedPlayer and selectedPlayer.Character and selectedPlayer.Character:FindFirstChild("HumanoidRootPart") then Player.Character.HumanoidRootPart.CFrame = selectedPlayer.Character.HumanoidRootPart.CFrame end end, TPContainer)
local BangBtn = createBtn("BANG: OFF", function(b) if not selectedPlayer then return end; banging = not banging; b.Text = "BANG: " .. (banging and "ON" or "OFF"); updateStyle(b, banging); if banging then local hum = Player.Character:FindFirstChildOfClass("Humanoid"); local anim = Instance.new("Animation"); anim.AnimationId = "rbxassetid://148840338"; bangAnim = hum:LoadAnimation(anim); bangAnim:Play(.1, 1, 1); bangAnim:AdjustSpeed(3) else if bangAnim then bangAnim:Stop() end end end, TPContainer)

-------------------------------------------------------------------------------
-- [CORE LOOPS]
-------------------------------------------------------------------------------
RS.Stepped:Connect(function()
    if not ScreenGui or not ScreenGui.Parent then return end
    if noclip and Player.Character then for _, v in pairs(Player.Character:GetDescendants()) do if v:IsA("BasePart") then v.CanCollide = false end end end
    if banging and selectedPlayer and selectedPlayer.Character and selectedPlayer.Character:FindFirstChild("HumanoidRootPart") then
        local myRoot = Player.Character:FindFirstChild("HumanoidRootPart")
        if myRoot then myRoot.CFrame = selectedPlayer.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 1.1) end
    end
    if flying and Player.Character and Player.Character:FindFirstChild("HumanoidRootPart") then
        local root = Player.Character.HumanoidRootPart
        if not bv then bv = Instance.new("BodyVelocity", root); bv.MaxForce = Vector3.new(1,1,1)*10^7 end
        if not bg then bg = Instance.new("BodyGyro", root); bg.MaxTorque = Vector3.new(1,1,1)*10^7 end
        local cam = Camera.CFrame; local dir = Vector3.new(0,0,0)
        if UIS:IsKeyDown(Enum.KeyCode.W) then dir = dir + cam.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.S) then dir = dir - cam.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) then dir = dir + cam.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.A) then dir = dir - cam.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.new(0,1,0) end
        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then dir = dir + Vector3.new(0,-1,0) end
        bv.Velocity = dir.Magnitude > 0 and dir.Unit * fSpeed or Vector3.new(0,0,0); bg.CFrame = cam
        Player.Character.Humanoid.PlatformStand = true
    else
        if bv then bv:Destroy(); bv = nil end if bg then bg:Destroy(); bg = nil end
        if not banging and Player.Character and Player.Character:FindFirstChild("Humanoid") then Player.Character.Humanoid.PlatformStand = false end
    end
    
    if espEnabled then
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= Player and p.Character and p.Character:FindFirstChild("Humanoid") and p.Character.Humanoid.Health > 0 then
                local teamColor = (p.Team == Player.Team) and Color3.fromRGB(0, 150, 255) or Color3.fromRGB(255, 0, 0)
                local high = p.Character:FindFirstChild("TREX_ESP") or Instance.new("Highlight", p.Character)
                high.Name = "TREX_ESP"; high.FillColor = teamColor; high.OutlineColor = Color3.new(1,1,1)
                local head = p.Character:FindFirstChild("Head")
                if head then
                    local tag = head:FindFirstChild("TREX_TAG") or Instance.new("BillboardGui", head)
                    tag.Name = "TREX_TAG"; tag.Size = UDim2.new(0, 200, 0, 50); tag.AlwaysOnTop = true; tag.ExtentsOffset = Vector3.new(0, 3, 0)
                    local label = tag:FindFirstChild("TextLabel") or Instance.new("TextLabel", tag)
                    label.Size = UDim2.new(1, 0, 1, 0); label.BackgroundTransparency = 1; label.Font = "GothamBold"; label.TextSize = 14; label.TextColor3 = teamColor
                    label.Text = p.DisplayName .. " (@" .. p.Name .. ")"; if not label:FindFirstChild("UIStroke") then Instance.new("UIStroke", label).Thickness = 1.5 end
                end
            end
        end
    end
end)

RS.RenderStepped:Connect(function()
    if aimbotEnabled and UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
        local target = nil; local dist = fovRadius
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= Player and p.Character and p.Character:FindFirstChild("Humanoid") and p.Character.Humanoid.Health > 0 then
                local part = p.Character:FindFirstChild(aimTarget)
                if part then local pos, onScreen = Camera:WorldToViewportPoint(part.Position); if onScreen then local m = (Vector2.new(pos.X, pos.Y) - UIS:GetMouseLocation()).Magnitude; if m < dist then target = part; dist = m end end end
            end
        end
        if target then Camera.CFrame = CFrame.new(Camera.CFrame.Position, target.Position) end
    end
end)

-------------------------------------------------------------------------------
-- [INPUT CONNECTION]
-------------------------------------------------------------------------------
inputConnection = UIS.InputBegan:Connect(function(i, g)
    if g then return end
    
    if i.KeyCode == Enum.KeyCode.L then 
        MainFrame.Visible = not MainFrame.Visible; OpenBtn.Visible = false;
    end
    
    if i.KeyCode == Enum.KeyCode.V then 
        flying = not flying; updateStyle(FlyBtn, flying) 
    end
    
    if i.KeyCode == Enum.KeyCode.X then 
        aimbotEnabled = not aimbotEnabled; 
        AimStatusBtn.Text = "AIMBOT: "..(aimbotEnabled and "ON [X]" or "OFF [X]"); 
        updateStyle(AimStatusBtn, aimbotEnabled) 
    end
    
    if i.KeyCode == Enum.KeyCode.Q then 
        aimTarget = (aimTarget == "Head") and "HumanoidRootPart" or "Head"; 
        TargetBtn.Text = "TARGET: "..(aimTarget == "Head" and "HEAD [Q]" or "TORSO [Q]") 
    end
    
    if i.KeyCode == Enum.KeyCode.Z then 
        toggleESP(not espEnabled); 
        EspStatusBtn.Text = "ESP: "..(espEnabled and "ON [Z]" or "OFF [Z]"); 
        updateStyle(EspStatusBtn, espEnabled) 
    end
    
    if i.KeyCode == Enum.KeyCode.Space and infJump then 
        if Player.Character then Player.Character.Humanoid:ChangeState(3) end 
    end
end)

FS.FocusLost:Connect(function() fSpeed = tonumber(FS.Text:match("%d+")) or 100; FS.Text = "Fly: "..fSpeed end)
WS.FocusLost:Connect(function() if Player.Character then Player.Character.Humanoid.WalkSpeed = tonumber(WS.Text:match("%d+")) or 16; WS.Text = "Walk: "..Player.Character.Humanoid.WalkSpeed end end)

print("TREX ADMIN V2.6: DISCONNECT BUG FIXED")
