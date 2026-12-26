--[[
    BLOXPINS OF ROBLOXIA V5.0

    MAIN:
      WalkSpeed
      JumpPower
      Fly
      Noclip

    COMBAT AI:
      Auto Boss
      Auto Attack
      Auto Movement
      Auto Circle
      Smart Dodge
      Auto Defend
      Auto Dash
      Guest First

    MOBILE BUTTONS:
      Defend = Block (ImageButton)
      Dash = Dash (ImageButton)

    BRICK DUO:
      Guest priority 1
      Noob priority 2
]]

-- SERVICES

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Player = Players.LocalPlayer

-- RAYFIELD

local Rayfield = loadstring(game:HttpGet(
    "https://sirius.menu/rayfield"
))()

local Window = Rayfield:CreateWindow({
    Name = "BLOXPINS OF ROBLOXIA V5.0",
    LoadingTitle = "Bloxpin's script is the best!",
    LoadingSubtitle = "- Bloxpin",
    ConfigurationSaving = {
        Enabled = false
    }
})
print("[909090] Rayfield ready")

local Main = Window:CreateTab("Main")
print("[909090] Main tab created")

local Combat = Window:CreateTab("Combat AI")
print("[909090] Combat tab created")

local Outlaw = Window:CreateTab("Outlaw")
print("[909090] Outlaw tab created")

local Fun = Window:CreateTab("Fun")
print("[909090] Fun tab created")

local Visual = Window:CreateTab("Visual")
print("[909090] Visual tab created")

local Settings = Window:CreateTab("Settings")
print("[909090] Settings tab created")

-- CONFIGURATION

local Config = {
    WalkSpeed = 16,
    JumpPower = 50,
    FlySpeed = 60,

    AutoBoss = false,
    AutoAttack = false,
    AutoMove = false,
    AutoCircle = false,
    AutoDodge = false,
    AutoDefend = false,
    AutoDash = false,

    AttackRange = 12,
    DodgeDistance = 22,
    DodgeThreshold = 22,

    DefendRange = 9,
    DashRange = 20,

    GuestFirst = true,

    DefendCooldown = 0.9,
    DashCooldown = 1.2,

    AIInterval = 0.1
}

local OutlawNames = {
    "Bob",
    "Bloxpin",
    "Epicure",
    "Darkness",
    "Brick Duo",
    "Party.exe",
    "About Trees?",
    "TEABOT",
    "Builderman",
    "Stamper",
    "Bloxxer",
    "Mr. Bombastic",
    "C00lkidd",
    "Doom Gang",
    "Jasonoor"
}

local Character
local Humanoid
local Root

-- CHARACTER

local function UpdateCharacter(char)
    Character = char
    Humanoid = char:WaitForChild("Humanoid")
    Root = char:WaitForChild("HumanoidRootPart")

    Humanoid.WalkSpeed = Config.WalkSpeed
    Humanoid.UseJumpPower = true
    Humanoid.JumpPower = Config.JumpPower
end

if Player.Character then
    UpdateCharacter(Player.Character)
end

Player.CharacterAdded:Connect(UpdateCharacter)

-- MAIN: MOVEMENT

Main:CreateSlider({
    Name = "WalkSpeed",
    Range = {16, 200},
    Increment = 1,
    CurrentValue = 16,
    Callback = function(v)
        Config.WalkSpeed = v
        if Humanoid then
            Humanoid.WalkSpeed = v
        end
    end
})

Main:CreateSlider({
    Name = "JumpPower",
    Range = {50, 200},
    Increment = 5,
    CurrentValue = 50,
    Callback = function(v)
        Config.JumpPower = v
        if Humanoid then
            Humanoid.UseJumpPower = true
            Humanoid.JumpPower = v
        end
    end
})

Main:CreateSlider({
    Name = "Fly Speed",
    Range = {10, 150},
    Increment = 5,
    CurrentValue = 60,
    Callback = function(v)
        Config.FlySpeed = v
    end
})
-- FLY

local Flying = false
local FlyConnection

local function StopFly()
    Flying = false

    if FlyConnection then
        FlyConnection:Disconnect()
        FlyConnection = nil
    end

    if Root then
        for _, name in ipairs({
            "909090_Fly",
            "909090_Gyro"
        }) do
            local obj = Root:FindFirstChild(name)
            if obj then
                obj:Destroy()
            end
        end
    end
end

local function StartFly()
    if not Root or not Humanoid then
        return
    end

    StopFly()
    Flying = true

    local BV = Instance.new("BodyVelocity")
    BV.Name = "909090_Fly"
    BV.MaxForce = Vector3.new(1e9, 1e9, 1e9)
    BV.Velocity = Vector3.zero
    BV.Parent = Root

    local BG = Instance.new("BodyGyro")
    BG.Name = "909090_Gyro"
    BG.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
    BG.CFrame = Root.CFrame
    BG.Parent = Root

    FlyConnection = RunService.RenderStepped:Connect(function()
        if not Flying or not Root or not Humanoid then
            return
        end

        local camera = Workspace.CurrentCamera
        local moveDir = Humanoid.MoveDirection

        -- horizontal: camera-relative, no drift when idle
        local horizontal = Vector3.zero
        if moveDir.Magnitude > 0.01 then
            local camCF = camera.CFrame
            local forward = Vector3.new(camCF.LookVector.X, 0, camCF.LookVector.Z)
            local right = Vector3.new(camCF.RightVector.X, 0, camCF.RightVector.Z)

            if forward.Magnitude > 0.01 then
                forward = forward.Unit
            end
            if right.Magnitude > 0.01 then
                right = right.Unit
            end

            horizontal =
                forward * moveDir.Z * Config.FlySpeed
                + right * moveDir.X * Config.FlySpeed
        end

        -- vertical: space up, left ctrl down
        local vertical = 0
        if UIS:IsKeyDown(Enum.KeyCode.Space) then
            vertical += 1
        end
        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then
            vertical -= 1
        end

        BV.Velocity = horizontal + Vector3.new(0, vertical * Config.FlySpeed, 0)
        BG.CFrame = camera.CFrame
    end)
end

Main:CreateToggle({
    Name = "Fly",
    CurrentValue = false,
    Callback = function(v)
        if v then
            StartFly()
        else
            StopFly()
        end
    end
})

-- NOCLIP

local NoclipConnection
local OriginalCollision = {}

local function SetNoclip(v)
    if NoclipConnection then
        NoclipConnection:Disconnect()
        NoclipConnection = nil
    end

    if v then
        NoclipConnection = RunService.Stepped:Connect(function()
            if not Character then
                return
            end

            for _, part in ipairs(Character:GetDescendants()) do
                if part:IsA("BasePart") then
                    if OriginalCollision[part] == nil then
                        OriginalCollision[part] = part.CanCollide
                    end

                    part.CanCollide = false
                end
            end
        end)
    else
        for part, old in pairs(OriginalCollision) do
            if part and part.Parent then
                part.CanCollide = old
            end
        end

        table.clear(OriginalCollision)
    end
end

Main:CreateToggle({
    Name = "Noclip",
    CurrentValue = false,
    Callback = SetNoclip
})

-- FAST BLOCK

local BlockEnabled = false

Main:CreateToggle({
    Name = "Fast Block",
    CurrentValue = false,
    Callback = function(v)
        BlockEnabled = v

        if not v then
            return
        end

        task.spawn(function()
            while BlockEnabled do
                local ok, err = pcall(function()
                    game:GetService("ReplicatedStorage").Events.Block:InvokeServer()
                end)

                if not ok then
                    warn("909090 Block failed: " .. tostring(err))
                end

                task.wait(0.1)
            end
        end)
    end
})

-- BOSS DISCOVERY

local function GetBosses()
    local bosses = {}

    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("Model") then
            local name = string.lower(obj.Name)

            if name:find("guest") or name:find("noob") then
                local hum = obj:FindFirstChildOfClass("Humanoid")
                local root = obj:FindFirstChild("HumanoidRootPart")

                if hum and root and hum.Health > 0 then
                    table.insert(bosses, {
                        Model = obj,
                        Humanoid = hum,
                        Root = root,
                        Name = name,
                        Health = hum.Health
                    })
                end
            end
        end
    end

    return bosses
end

-- TARGET PRIORITY

local function GetTarget()
    local bosses = GetBosses()

    if Config.GuestFirst then
        for _, boss in ipairs(bosses) do
            if boss.Name:find("guest") then
                return boss
            end
        end

        for _, boss in ipairs(bosses) do
            if boss.Name:find("noob") then
                return boss
            end
        end
    end

    return bosses[1]
end

-- ATTACK BUTTON

local AttackEnabled = false

local function FindAttackButton()
    local gui = Player:FindFirstChild("PlayerGui")
    if not gui then
        return nil
    end

    for _, obj in ipairs(gui:GetDescendants()) do
        if obj:IsA("TextButton") or obj:IsA("ImageButton") then
            if obj.Visible then
                local text = string.lower(obj.Name)

                if obj:IsA("TextButton") then
                    text = text .. " " .. string.lower(obj.Text)
                end

                if text:find("attack") then
                    return obj
                end
            end
        end
    end

    return nil
end

local function ToggleAttack()
    local button = FindAttackButton()

    if not button then
        warn("909090: Attack button not found")
        return false
    end

    local success = pcall(function()
        button:Activate()
    end)

    if success then
        AttackEnabled = not AttackEnabled
        return true
    end

    return false
end

local function SetAttack(state)
    if AttackEnabled == state then
        return
    end

    ToggleAttack()
end

-- MOBILE DEFEND AND DASH V4.3

local LastDefend = 0
local LastDash = 0

local function FindMobileActionButton(action)
    local gui = Player:FindFirstChild("PlayerGui")
    if not gui then
        return nil
    end

    local mainGui = gui:FindFirstChild("MainGUI", true)

    local targetName

    if action == "Defend" then
        targetName = "Block"
    elseif action == "Dash" then
        targetName = "Dash"
    else
        return nil
    end

    -- Screenshots show Block and Dash are ImageButtons
    -- directly parented to MainGUI.

    if mainGui then
        local button = mainGui:FindFirstChild(targetName)

        if button and button:IsA("ImageButton") then
            return button
        end
    end

    -- Fallback search

    for _, obj in ipairs(gui:GetDescendants()) do
        if obj.Name == targetName
            and obj:IsA("ImageButton") then
            return obj
        end
    end

    return nil
end

local function ActivateMobileAction(action)
    local now = os.clock()

    if action == "Defend" then
        if now - LastDefend < Config.DefendCooldown then
            return false
        end
    elseif action == "Dash" then
        if now - LastDash < Config.DashCooldown then
            return false
        end
    end

    local button = FindMobileActionButton(action)

    if not button then
        warn("909090 V4.3: " .. action .. " button not found")
        return false
    end

    local success, err = pcall(function()
        button:Activate()
    end)

    if not success then
        warn(
            "909090 V4.3: " ..
            action ..
            " failed: " ..
            tostring(err)
        )
        return false
    end

    if action == "Defend" then
        LastDefend = now
    else
        LastDash = now
    end

    return true
end

-- THREAT DETECTION

local PreviousPositions = {}
local DodgeUntil = 0
local CurrentThreat = "None"

local function GetThreat(target)
    if not target or not Root then
        return "None"
    end

    local bossRoot = target.Root
    local distance = (Root.Position - bossRoot.Position).Magnitude

    local bossVelocity = bossRoot.AssemblyLinearVelocity
    local playerVelocity = Root.AssemblyLinearVelocity

    local towardPlayer = Root.Position - bossRoot.Position

    if distance > 35 then
        PreviousPositions[target.Model] = {
            Position = bossRoot.Position,
            Time = os.clock()
        }

        return "None"
    end

    if towardPlayer.Magnitude > 0.01 then
        local direction = towardPlayer.Unit

        local relativeVelocity =
            bossVelocity - playerVelocity

        local closingSpeed =
            relativeVelocity:Dot(direction)

        if closingSpeed > 2 then
            local timeToContact = distance / closingSpeed

            if timeToContact < 0.9 then
                return "Incoming"
            end
        end
    end

    local now = os.clock()
    local previous = PreviousPositions[target.Model]

    if previous then
        local elapsed = math.max(now - previous.Time, 0.01)

        local movement =
            (bossRoot.Position - previous.Position).Magnitude

        local movementSpeed = movement / elapsed

        if movementSpeed > 20 and distance < 18 then
            PreviousPositions[target.Model] = {
                Position = bossRoot.Position,
                Time = now
            }

            return "Rapid Movement"
        end
    end

    PreviousPositions[target.Model] = {
        Position = bossRoot.Position,
        Time = now
    }

    return "None"
end

-- ADAPTIVE MOVEMENT

local function MoveAI(target, dodging)
    if not Root or not Humanoid or not target then
        return
    end

    local bossPosition = target.Root.Position
    local myPosition = Root.Position
    local offset = myPosition - bossPosition

    if offset.Magnitude < 0.01 then
        return
    end

    local away = offset.Unit
    local side = Vector3.new(-away.Z, 0, away.X)

    if dodging then
        Humanoid:MoveTo(
            myPosition
            + away * Config.DodgeDistance
            + side * 8
        )

        return
    end

    local destination =
        bossPosition + away * Config.AttackRange

    if Config.AutoCircle then
        destination += side * 8
    end

    Humanoid:MoveTo(destination)
end

-- AI LOOP

local AIEnabled = false

local function StopAI()
    AIEnabled = false

    if AttackEnabled then
        SetAttack(false)
    end

    if Humanoid then
        Humanoid:Move(Vector3.zero)
    end

    CurrentThreat = "None"
end

local function StartAI()
    if AIEnabled then
        return
    end

    AIEnabled = true

    task.spawn(function()
        while AIEnabled do
            if Config.AutoBoss
                or Config.AutoDefend
                or Config.AutoDash then

                local target = GetTarget()

                if target and Root then
                    if Config.AutoBoss and Config.AutoAttack then
                        SetAttack(true)
                    else
                        SetAttack(false)
                    end

                    local threat = GetThreat(target)
                    CurrentThreat = threat

                    local distance =
                        (Root.Position - target.Root.Position).Magnitude

                    local incoming = threat ~= "None"

                    -- AUTO DEFEND

                    if Config.AutoDefend
                        and distance <= Config.DefendRange then

                        ActivateMobileAction("Defend")

                    -- AUTO DASH

                    elseif Config.AutoDash
                        and (
                            incoming
                            or distance <= Config.DashRange
                        ) then

                        ActivateMobileAction("Dash")
                    end

                    -- SMART DODGE

                    if Config.AutoDodge and incoming then
                        DodgeUntil = os.clock() + 0.8
                    end

                    local dodging =
                        Config.AutoDodge
                        and os.clock() < DodgeUntil

                    -- AUTO MOVEMENT

                    if Config.AutoBoss and Config.AutoMove then
                        MoveAI(target, dodging)
                    end

                else
                    SetAttack(false)
                    CurrentThreat = "None"
                end
            else
                SetAttack(false)
            end

            task.wait(Config.AIInterval)
        end
    end)
end

-- AI REFRESH

local function RefreshAI()
    if Config.AutoBoss
        or Config.AutoDefend
        or Config.AutoDash then

        StartAI()
    else
        StopAI()
    end
end

-- COMBAT GUI

Combat:CreateToggle({
    Name = "Auto Boss",
    CurrentValue = false,
    Callback = function(v)
        Config.AutoBoss = v
        RefreshAI()
    end
})

Combat:CreateToggle({
    Name = "Auto Attack",
    CurrentValue = false,
    Callback = function(v)
        Config.AutoAttack = v
    end
})

Combat:CreateToggle({
    Name = "Auto Movement",
    CurrentValue = false,
    Callback = function(v)
        Config.AutoMove = v
    end
})

Combat:CreateToggle({
    Name = "Auto Circle",
    CurrentValue = false,
    Callback = function(v)
        Config.AutoCircle = v
    end
})

Combat:CreateToggle({
    Name = "Smart Dodge",
    CurrentValue = false,
    Callback = function(v)
        Config.AutoDodge = v
    end
})

Combat:CreateToggle({
    Name = "Auto Defend",
    CurrentValue = false,
    Callback = function(v)
        Config.AutoDefend = v
        RefreshAI()
    end
})

Combat:CreateToggle({
    Name = "Auto Dash",
    CurrentValue = false,
    Callback = function(v)
        Config.AutoDash = v
        RefreshAI()
    end
})

Combat:CreateToggle({
    Name = "Guest First",
    CurrentValue = true,
    Callback = function(v)
        Config.GuestFirst = v
    end
})

Combat:CreateButton({
    Name = "Find Current Boss",
    Callback = function()
        local target = GetTarget()

        Rayfield:Notify({
            Title = "909090",
            Content = target and
                ("Target: " .. target.Name) or
                "No recognized boss found",
            Duration = 4
        })
    end
})


local SelectedOutlaw = ""

local function Notify(title, message)
    Rayfield:Notify({
        Title = title,
        Content = message,
        Duration = 4
    })
end

local function ValidateOutlaw(name)
    name = string.lower(name:match("^%s*(.-)%s*$"))

    for _, allowed in ipairs(OutlawNames) do
        if string.lower(allowed) == name then
            return allowed
        end
    end

    return nil
end

Outlaw:CreateInput({
    Name = "Enter Outlaw Name",
    PlaceholderText = "Type a boss name...",
    RemoveTextAfterFocusLost = false,
    Callback = function(value)
        SelectedOutlaw = value
    end
})

Outlaw:CreateDropdown({
    Name = "Available Outlaws",
    Options = OutlawNames,
    CurrentOption = {},
    MultipleOptions = false,
    Callback = function(option)
        SelectedOutlaw = option[1] or ""
    end
})

Outlaw:CreateButton({
    Name = "Spawn an Outlaw",
    Callback = function()
        local valid = ValidateOutlaw(SelectedOutlaw)

        if not valid then
            Notify("909090", "Invalid Outlaw name.")
            return
        end

        local ok, err = pcall(function()
            game:GetService("ReplicatedStorage").Events.SecretBoss:InvokeServer(valid)
        end)

        if ok then
            Notify("909090", "Spawn requested: " .. valid)
        else
            warn("909090 Spawn failed: " .. tostring(err))
            Notify("909090", "Spawn failed. Check console (F9).")
        end
    end
})

Fun:CreateButton({
    Name = "Bloxpin Dialogue",
    Callback = function()
        local ok, err = pcall(function()
            firesignal(game:GetService("ReplicatedStorage").Events.Dialogue.OnClientEvent, "Bloxpin_1")
        end)

        if not ok then
            warn("909090 Dialogue failed: " .. tostring(err))
            Notify("909090", "Dialogue failed. Check console (F9).")
        end
    end
})

Fun:CreateButton({
    Name = "Purchase Radar",
    Callback = function()
        local ok, result = pcall(function()
            return game:GetService("ReplicatedStorage").Events.PurchaseItem:InvokeServer("Radar", "Item")
        end)

        if ok then
            Notify("909090", "Radar purchase sent.")
        else
            warn("909090 Purchase failed: " .. tostring(result))
            Notify("909090", "Purchase failed. Check console (F9).")
        end
    end
})

-- VISUAL: PLAYER ESP

local ESPEnabled = false
local ESPObjects = {}      -- [player] = {hl, tag, label, fill, humanoid, head, hpConn}
local ESPConnections = {}  -- global connections
local ESPPlayerConns = {}  -- [player] = {connections}

local function ESPClear(plr)
    local o = ESPObjects[plr]
    if not o then return end
    if o.hpConn then o.hpConn:Disconnect() end
    if o.hl then o.hl:Destroy() end
    if o.tag then o.tag:Destroy() end
    ESPObjects[plr] = nil
end

local function ESPUpdateHP(o)
    local hum = o.humanoid
    local pct = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
    o.fill.Size = UDim2.fromScale(pct, 1)
    o.fill.BackgroundColor3 =
        Color3.fromRGB(255, 50, 50):Lerp(Color3.fromRGB(50, 255, 80), pct)
end

local function ESPApply(plr, char)
    ESPClear(plr)
    if not char or not ESPEnabled then return end

    local head = char:WaitForChild("Head", 5)
    local hum = char:WaitForChild("Humanoid", 5)
    if not (head and hum) or not ESPEnabled then return end

    local hl = Instance.new("Highlight")
    hl.Name = "909090_ESP_Highlight"
    hl.FillColor = Color3.fromRGB(255, 60, 60)
    hl.OutlineColor = Color3.new(1, 1, 1)
    hl.FillTransparency = 0.5
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Parent = char

    local tag = Instance.new("BillboardGui")
    tag.Name = "909090_ESP_Tag"
    tag.Size = UDim2.fromOffset(120, 36)
    tag.StudsOffset = Vector3.new(0, 2.5, 0)
    tag.AlwaysOnTop = true
    tag.Adornee = head
    tag.Parent = head

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 0, 18)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.new(1, 1, 1)
    label.TextStrokeTransparency = 0
    label.TextScaled = true
    label.Text = plr.DisplayName
    label.Parent = tag

    local barBg = Instance.new("Frame")
    barBg.Size = UDim2.new(0.8, 0, 0, 6)
    barBg.Position = UDim2.new(0.1, 0, 0, 24)
    barBg.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    barBg.BorderSizePixel = 0
    barBg.Parent = tag

    local fill = Instance.new("Frame")
    fill.Size = UDim2.fromScale(1, 1)
    fill.BorderSizePixel = 0
    fill.Parent = barBg

    local o = {
        hl = hl, tag = tag, label = label, fill = fill,
        humanoid = hum, head = head, player = plr
    }
    o.hpConn = hum.HealthChanged:Connect(function()
        ESPUpdateHP(o)
    end)

    ESPObjects[plr] = o
    ESPUpdateHP(o)
end

local function ESPAddPlayer(plr)
    if plr == Player or ESPPlayerConns[plr] then return end

    ESPPlayerConns[plr] = {
        plr.CharacterAdded:Connect(function(char)
            ESPApply(plr, char)
        end),
        plr.CharacterRemoving:Connect(function()
            ESPClear(plr)
        end)
    }

    if plr.Character then
        task.spawn(ESPApply, plr, plr.Character)
    end
end

local function ESPRemovePlayer(plr)
    ESPClear(plr)
    if ESPPlayerConns[plr] then
        for _, c in ipairs(ESPPlayerConns[plr]) do
            c:Disconnect()
        end
        ESPPlayerConns[plr] = nil
    end
end

local function SetESP(state)
    ESPEnabled = state

    if state then
        for _, plr in ipairs(Players:GetPlayers()) do
            ESPAddPlayer(plr)
        end

        table.insert(ESPConnections, Players.PlayerAdded:Connect(ESPAddPlayer))
        table.insert(ESPConnections, Players.PlayerRemoving:Connect(ESPRemovePlayer))

        -- distance readout
        table.insert(ESPConnections, RunService.RenderStepped:Connect(function()
            if not Root then return end
            for _, o in pairs(ESPObjects) do
                if o.head and o.head.Parent then
                    local dist = (o.head.Position - Root.Position).Magnitude
                    o.label.Text = string.format(
                        "%s [%dm]", o.player.DisplayName, math.floor(dist)
                    )
                end
            end
        end))
    else
        for _, c in ipairs(ESPConnections) do
            c:Disconnect()
        end
        table.clear(ESPConnections)

        for plr in pairs(ESPPlayerConns) do
            ESPRemovePlayer(plr)
        end
        for plr in pairs(ESPObjects) do
            ESPClear(plr)
        end
    end
end

Visual:CreateToggle({
    Name = "Player ESP",
    CurrentValue = false,
    Callback = SetESP
})

-- VISUAL: OUTLAW ESP (auto-updating)

local OutlawESPEnabled = false
local OutlawESPNamesOnly = false -- true = only listed names at top level of Enemies
local OutlawESPGen = 0
local OutlawESPObjects = {}      -- [model] = {hl, tag, label, fill, humanoid, anchor, model, hpConn}
local OutlawESPConns = {}
local OutlawNameSet = {}

for _, n in ipairs(OutlawNames) do
    OutlawNameSet[string.lower(n)] = true
end
OutlawNameSet["guest"] = true
OutlawNameSet["noob"] = true

local function OutlawESPClear(model)
    local o = OutlawESPObjects[model]
    if not o then return end
    if o.hpConn then o.hpConn:Disconnect() end
    if o.hl then o.hl:Destroy() end
    if o.tag then o.tag:Destroy() end
    OutlawESPObjects[model] = nil
end

local function OutlawESPUpdateHP(o)
    local hum = o.humanoid
    local pct = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
    o.fill.Size = UDim2.fromScale(pct, 1)
    o.fill.BackgroundColor3 =
        Color3.fromRGB(255, 50, 50):Lerp(Color3.fromRGB(50, 255, 80), pct)
end

local function OutlawESPApply(model, hum)
    if OutlawESPObjects[model] or not OutlawESPEnabled then return end
    if Players:GetPlayerFromCharacter(model) then return end

    local anchor = model:FindFirstChild("Head")
        or model:FindFirstChild("HumanoidRootPart")
        or model:WaitForChild("HumanoidRootPart", 2)
        or model:FindFirstChildWhichIsA("BasePart")

    if not anchor or OutlawESPObjects[model]
        or not OutlawESPEnabled or not model.Parent then
        return
    end

    local hl = Instance.new("Highlight")
    hl.Name = "909090_OutlawESP_Highlight"
    hl.FillColor = Color3.fromRGB(255, 150, 0)
    hl.OutlineColor = Color3.new(1, 1, 1)
    hl.FillTransparency = 0.5
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Parent = model

    local tag = Instance.new("BillboardGui")
    tag.Name = "909090_OutlawESP_Tag"
    tag.Size = UDim2.fromOffset(140, 36)
    tag.StudsOffset = Vector3.new(0, 3, 0)
    tag.AlwaysOnTop = true
    tag.Adornee = anchor
    tag.Parent = anchor

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 0, 18)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.fromRGB(255, 190, 80)
    label.TextStrokeTransparency = 0
    label.TextScaled = true
    label.Text = model.Name
    label.Parent = tag

    local barBg = Instance.new("Frame")
    barBg.Size = UDim2.new(0.8, 0, 0, 6)
    barBg.Position = UDim2.new(0.1, 0, 0, 24)
    barBg.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    barBg.BorderSizePixel = 0
    barBg.Parent = tag

    local fill = Instance.new("Frame")
    fill.Size = UDim2.fromScale(1, 1)
    fill.BorderSizePixel = 0
    fill.Parent = barBg

    local o = {
        hl = hl, tag = tag, label = label, fill = fill,
        humanoid = hum, anchor = anchor, model = model
    }
    o.hpConn = hum.HealthChanged:Connect(function()
        OutlawESPUpdateHP(o)
    end)

    OutlawESPObjects[model] = o
    OutlawESPUpdateHP(o)

    model.AncestryChanged:Connect(function(_, parent)
        if not parent then
            OutlawESPClear(model)
        end
    end)
end

local function OutlawESPCheck(hum, enemies)
    local model = hum.Parent
    if not (model and model:IsA("Model")) then return end

    if OutlawESPNamesOnly
        and model.Parent == enemies
        and not OutlawNameSet[string.lower(model.Name)] then
        return
    end

    task.spawn(OutlawESPApply, model, hum)
end

local function SetOutlawESP(state)
    OutlawESPEnabled = state
    OutlawESPGen += 1
    local gen = OutlawESPGen

    if state then
        task.spawn(function()
            local currentFolder
            local addedConn

            while OutlawESPEnabled and gen == OutlawESPGen do
                local assets = Workspace:FindFirstChild("GameAssets")
                local enemies = assets and assets:FindFirstChild("Enemies")

                -- (re)connect if the folder appears or gets replaced
                if enemies ~= currentFolder then
                    if addedConn then
                        addedConn:Disconnect()
                        addedConn = nil
                    end
                    currentFolder = enemies

                    if enemies then
                        addedConn = enemies.DescendantAdded:Connect(function(d)
                            if OutlawESPEnabled and d:IsA("Humanoid") then
                                OutlawESPCheck(d, enemies)
                            end
                        end)
                    end
                end

                -- rescan every second as a safety net
                if enemies then
                    for _, d in ipairs(enemies:GetDescendants()) do
                        if d:IsA("Humanoid") then
                            OutlawESPCheck(d, enemies)
                        end
                    end
                end

                -- drop anything that left the workspace
                for model in pairs(OutlawESPObjects) do
                    if not model:IsDescendantOf(Workspace) then
                        OutlawESPClear(model)
                    end
                end

                task.wait(1)
            end

            if addedConn then
                addedConn:Disconnect()
            end
        end)

        table.insert(OutlawESPConns, RunService.RenderStepped:Connect(function()
            if not Root then return end
            for _, o in pairs(OutlawESPObjects) do
                if o.anchor and o.anchor.Parent then
                    local dist = (o.anchor.Position - Root.Position).Magnitude
                    o.label.Text = string.format(
                        "%s [%dm]", o.model.Name, math.floor(dist)
                    )
                end
            end
        end))
    else
        for _, c in ipairs(OutlawESPConns) do
            c:Disconnect()
        end
        table.clear(OutlawESPConns)

        for model in pairs(OutlawESPObjects) do
            OutlawESPClear(model)
        end
    end
end

Visual:CreateToggle({
    Name = "Outlaw ESP",
    CurrentValue = false,
    Callback = SetOutlawESP
})

-- SETTINGS

Settings:CreateSlider({
    Name = "Attack Range",
    Range = {5, 35},
    Increment = 1,
    CurrentValue = 12,
    Callback = function(v)
        Config.AttackRange = v
    end
})

Settings:CreateSlider({
    Name = "Dodge Distance",
    Range = {5, 40},
    Increment = 1,
    CurrentValue = 22,
    Callback = function(v)
        Config.DodgeDistance = v
    end
})

Settings:CreateSlider({
    Name = "Threat Sensitivity",
    Range = {5, 60},
    Increment = 1,
    CurrentValue = 22,
    Callback = function(v)
        Config.DodgeThreshold = v
    end
})

Settings:CreateSlider({
    Name = "Defend Range",
    Range = {5, 20},
    Increment = 1,
    CurrentValue = 9,
    Callback = function(v)
        Config.DefendRange = v
    end
})

Settings:CreateSlider({
    Name = "Dash Range",
    Range = {5, 35},
    Increment = 1,
    CurrentValue = 20,
    Callback = function(v)
        Config.DashRange = v
    end
})

Settings:CreateButton({
    Name = "Stop All",
    Callback = function()
        Config.AutoBoss = false
        Config.AutoAttack = false
        Config.AutoMove = false
        Config.AutoCircle = false
        Config.AutoDodge = false
        Config.AutoDefend = false
        Config.AutoDash = false

        StopAI()
        StopFly()
        SetNoclip(false)

        Rayfield:Notify({
            Title = "Notification",
            Content = "automation stopped.",
            Duration = 3
        })
    end
})

-- STARTUP

Rayfield:Notify({
    Title = "Bloxpin's Notice",
    Content = "Main, Combat AI, Outlaw, Fun, Visual and mobile actions loaded.",
    Duration = 5
})
