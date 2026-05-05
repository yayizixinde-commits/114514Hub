-- ============================================
-- ユニバーサル移動Script（OrionLib版）
-- クリックテレポート = ジャンプの左側のボタン
-- ============================================

local OrionLib = loadstring(game:HttpGet("https://raw.githubusercontent.com/BlizTBr/scripts/main/Orion%20X"))()

-- ============================================
-- サービス
-- ============================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local ContextActionService = game:GetService("ContextActionService")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera
local Mouse = LocalPlayer:GetMouse()

-- ============================================
-- 保存場所データ
-- ============================================
local SavedPositions = {
    ["場所1"] = nil,
    ["場所2"] = nil,
    ["場所3"] = nil,
    ["場所4"] = nil,
    ["場所5"] = nil,
}

-- ============================================
-- 設定
-- ============================================
local Config = {
    -- 飛行
    FlyEnabled = false,
    FlySpeed = 100,
    FlyBodyVelocity = nil,
    FlyBodyGyro = nil,
    
    -- 無限ジャンプ
    InfiniteJumpEnabled = false,
    
    -- スピード
    SpeedEnabled = false,
    SpeedValue = 50,
    OriginalSpeed = 16,
    
    -- ジャンプ力
    JumpPowerEnabled = false,
    JumpPowerValue = 100,
    OriginalJumpPower = 50,
    
    -- クリックテレポート（ジャンプの左側）
    ClickTeleportEnabled = false,
    TeleportHeight = 5,
    
    -- モバイル用ボタン
    MobileMode = false,
}

-- ============================================
-- 状態
-- ============================================
local State = {
    Connections = {},
    FlyConnection = nil,
    OriginalGravity = Workspace.Gravity,
    MobileGui = nil,
}

-- ============================================
-- ユーティリティ
-- ============================================
local function GetChar()
    return LocalPlayer.Character
end

local function GetRoot()
    local c = GetChar()
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function GetHum()
    local c = GetChar()
    return c and c:FindFirstChildOfClass("Humanoid")
end

local function GetPlayerRoot(player)
    local c = player and player.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function GetPlayerHum(player)
    local c = player and player.Character
    return c and c:FindFirstChildOfClass("Humanoid")
end

local function IsAlive(player)
    local h = GetPlayerHum(player)
    return h and h.Health > 0
end

local function Teleport(position)
    local root = GetRoot()
    if root then
        root.CFrame = CFrame.new(position)
    end
end

local function TeleportCFrame(cframe)
    local root = GetRoot()
    if root then
        root.CFrame = cframe
    end
end

-- ============================================
-- 飛行機能
-- ============================================
local function FlyUpdate()
    local root = GetRoot()
    local hum = GetHum()
    if not root or not hum then return end
    
    if not Config.FlyEnabled then
        if State.FlyBodyVelocity then
            State.FlyBodyVelocity:Destroy()
            State.FlyBodyVelocity = nil
        end
        if State.FlyBodyGyro then
            State.FlyBodyGyro:Destroy()
            State.FlyBodyGyro = nil
        end
        return
    end
    
    if not State.FlyBodyVelocity then
        State.FlyBodyVelocity = Instance.new("BodyVelocity")
        State.FlyBodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
        State.FlyBodyVelocity.Parent = root
    end
    
    if not State.FlyBodyGyro then
        State.FlyBodyGyro = Instance.new("BodyGyro")
        State.FlyBodyGyro.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
        State.FlyBodyGyro.Parent = root
    end
    
    local moveDirection = hum.MoveDirection
    local flySpeed = Config.FlySpeed * 10
    
    if moveDirection.Magnitude > 0 then
        State.FlyBodyVelocity.Velocity = moveDirection * flySpeed
        State.FlyBodyGyro.CFrame = CFrame.lookAt(root.Position, root.Position + moveDirection)
    else
        State.FlyBodyVelocity.Velocity = Vector3.zero
    end
    
    if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
        State.FlyBodyVelocity.Velocity = State.FlyBodyVelocity.Velocity + Vector3.new(0, flySpeed, 0)
    end
    if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
        State.FlyBodyVelocity.Velocity = State.FlyBodyVelocity.Velocity - Vector3.new(0, flySpeed, 0)
    end
    
    hum.UseJumpPower = false
    Workspace.Gravity = 0
end

local function StartFly()
    if State.FlyConnection then
        State.FlyConnection:Disconnect()
    end
    State.FlyConnection = RunService.Heartbeat:Connect(FlyUpdate)
end

local function StopFly()
    if State.FlyConnection then
        State.FlyConnection:Disconnect()
        State.FlyConnection = nil
    end
    if State.FlyBodyVelocity then
        State.FlyBodyVelocity:Destroy()
        State.FlyBodyVelocity = nil
    end
    if State.FlyBodyGyro then
        State.FlyBodyGyro:Destroy()
        State.FlyBodyGyro = nil
    end
    Workspace.Gravity = State.OriginalGravity
    local hum = GetHum()
    if hum then
        hum.UseJumpPower = true
    end
end

local function ToggleFly(enabled)
    Config.FlyEnabled = enabled
    if enabled then
        StartFly()
    else
        StopFly()
    end
end

-- ============================================
-- 無限ジャンプ
-- ============================================
local function SetupInfiniteJump()
    if State.InfiniteJumpConnection then
        State.InfiniteJumpConnection:Disconnect()
    end
    State.InfiniteJumpConnection = UserInputService.JumpRequest:Connect(function()
        if Config.InfiniteJumpEnabled then
            local hum = GetHum()
            if hum then
                hum:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end
    end)
end

-- ============================================
-- スピード
-- ============================================
local function UpdateSpeed()
    local hum = GetHum()
    if not hum then return end
    
    if Config.SpeedEnabled then
        hum.WalkSpeed = Config.SpeedValue
    else
        hum.WalkSpeed = Config.OriginalSpeed
    end
end

local function SetupSpeedMonitor()
    if State.SpeedConnection then
        State.SpeedConnection:Disconnect()
    end
    State.SpeedConnection = RunService.Heartbeat:Connect(UpdateSpeed)
end

-- ============================================
-- ジャンプ力
-- ============================================
local function UpdateJumpPower()
    local hum = GetHum()
    if not hum then return end
    
    if Config.JumpPowerEnabled then
        hum.JumpPower = Config.JumpPowerValue
        hum.UseJumpPower = true
    else
        hum.JumpPower = Config.OriginalJumpPower
    end
end

local function SetupJumpPowerMonitor()
    if State.JumpPowerConnection then
        State.JumpPowerConnection:Disconnect()
    end
    State.JumpPowerConnection = RunService.Heartbeat:Connect(UpdateJumpPower)
end

-- ============================================
-- クリックテレポート（通常のマウスクリック）
-- ============================================
local function SetupClickTeleport()
    if State.ClickTeleportConnection then
        State.ClickTeleportConnection:Disconnect()
    end
    
    State.ClickTeleportConnection = UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        if not Config.ClickTeleportEnabled then return end
        
        -- 左クリックでテレポート
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            local target = Mouse.Hit
            if target then
                Teleport(target.Position + Vector3.new(0, Config.TeleportHeight, 0))
                OrionLib:MakeNotification({
                    Name = "テレポート",
                    Content = "クリックした場所へ移動",
                    Time = 1
                })
            end
        end
    end)
end

-- ============================================
-- モバイル用ボタン（ジャンプの左側）
-- ============================================
local function CreateMobileTeleportButton()
    if State.MobileGui then
        State.MobileGui:Destroy()
    end
    
    local gui = Instance.new("ScreenGui")
    gui.Name = "MobileTeleport"
    gui.ResetOnSpawn = false
    gui.Parent = game:GetService("CoreGui")
    
    -- ジャンプボタンの位置を取得して、その左側に配置
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(0, 80, 0, 80)
    button.Position = UDim2.new(0.5, -180, 1, -100)  -- ジャンプの左側（仮）
    button.AnchorPoint = Vector2.new(0, 1)
    button.Text = "テレポート"
    button.TextColor3 = Color3.fromRGB(255, 255, 255)
    button.BackgroundColor3 = Color3.fromRGB(255, 105, 180)
    button.Font = Enum.Font.GothamBold
    button.TextSize = 14
    button.Parent = gui
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = button
    
    button.MouseButton1Click:Connect(function()
        if Config.ClickTeleportEnabled then
            local target = Mouse.Hit
            if target then
                Teleport(target.Position + Vector3.new(0, Config.TeleportHeight, 0))
            end
        end
    end)
    
    State.MobileGui = gui
end

-- ============================================
-- プレイヤーテレポート
-- ============================================
local function TeleportToPlayer(player)
    local root = GetPlayerRoot(player)
    if root then
        TeleportCFrame(root.CFrame + Vector3.new(0, Config.TeleportHeight, 0))
        return true
    end
    return false
end

local function GetPlayerList()
    local list = {}
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            table.insert(list, player.Name)
        end
    end
    return list
end

-- ============================================
-- 保存場所機能
-- ============================================
local function SavePosition(name)
    local root = GetRoot()
    if root then
        SavedPositions[name] = root.CFrame
        OrionLib:MakeNotification({
            Name = "保存",
            Content = name .. " に現在地を保存しました",
            Time = 2
        })
        return true
    end
    return false
end

local function LoadPosition(name)
    local pos = SavedPositions[name]
    if pos then
        TeleportCFrame(pos)
        OrionLib:MakeNotification({
            Name = "テレポート",
            Content = name .. " へ移動しました",
            Time = 2
        })
        return true
    else
        OrionLib:MakeNotification({
            Name = "エラー",
            Content = name .. " は未保存です",
            Time = 2
        })
        return false
    end
end

-- ============================================
-- 初期設定保存
-- ============================================
local function SaveOriginalValues()
    local hum = GetHum()
    if hum then
        Config.OriginalSpeed = hum.WalkSpeed
        Config.OriginalJumpPower = hum.JumpPower
    end
end

-- ============================================
-- クリーンアップ
-- ============================================
local function Cleanup()
    ToggleFly(false)
    Config.InfiniteJumpEnabled = false
    Config.SpeedEnabled = false
    Config.JumpPowerEnabled = false
    Config.ClickTeleportEnabled = false
    
    if State.InfiniteJumpConnection then
        State.InfiniteJumpConnection:Disconnect()
    end
    if State.SpeedConnection then
        State.SpeedConnection:Disconnect()
    end
    if State.JumpPowerConnection then
        State.JumpPowerConnection:Disconnect()
    end
    if State.ClickTeleportConnection then
        State.ClickTeleportConnection:Disconnect()
    end
    
    if State.MobileGui then
        State.MobileGui:Destroy()
        State.MobileGui = nil
    end
    
    local hum = GetHum()
    if hum then
        hum.WalkSpeed = Config.OriginalSpeed
        hum.JumpPower = Config.OriginalJumpPower
    end
end

-- ============================================
-- UI作成
-- ============================================
local Window = OrionLib:MakeWindow({
    Name = "ユニバーサル移動",
    HidePremium = false,
    SaveConfig = true,
    ConfigFolder = "UniversalMovement",
    IntroEnabled = true,
    IntroText = "クリックテレポート = ジャンプの左",
})

-- メインタブ
local MainTab = Window:MakeTab({
    Name = "移動",
    Icon = "rbxassetid://4483345998"
})

-- テレポートタブ
local TeleportTab = Window:MakeTab({
    Name = "テレポート",
    Icon = "rbxassetid://4483345998"
})

-- 保存場所タブ
local SaveTab = Window:MakeTab({
    Name = "保存場所",
    Icon = "rbxassetid://4483345998"
})

-- 設定タブ
local SettingsTab = Window:MakeTab({
    Name = "設定",
    Icon = "rbxassetid://4483345998"
})

-- ============================================
-- メインタブ
-- ============================================
MainTab:AddSection({Name = "✈️ 飛行"})

MainTab:AddToggle({
    Name = "飛行有効化",
    Default = false,
    Flag = "FlyEnabled",
    Save = true,
    Callback = function(v)
        ToggleFly(v)
    end
})

MainTab:AddSlider({
    Name = "飛行速度",
    Min = 10,
    Max = 500,
    Default = 100,
    Increment = 10,
    Flag = "FlySpeed",
    Save = true,
    Callback = function(v)
        Config.FlySpeed = v
    end
})

MainTab:AddSection({Name = "🦘 ジャンプ"})

MainTab:AddToggle({
    Name = "無限ジャンプ",
    Default = false,
    Flag = "InfiniteJump",
    Save = true,
    Callback = function(v)
        Config.InfiniteJumpEnabled = v
        SetupInfiniteJump()
    end
})

MainTab:AddToggle({
    Name = "ジャンプ力調整",
    Default = false,
    Flag = "JumpPowerEnabled",
    Save = true,
    Callback = function(v)
        Config.JumpPowerEnabled = v
        SetupJumpPowerMonitor()
        UpdateJumpPower()
    end
})

MainTab:AddSlider({
    Name = "ジャンプ力",
    Min = 20,
    Max = 500,
    Default = 100,
    Increment = 5,
    Flag = "JumpPowerValue",
    Save = true,
    Callback = function(v)
        Config.JumpPowerValue = v
        if Config.JumpPowerEnabled then
            UpdateJumpPower()
        end
    end
})

MainTab:AddSection({Name = "🏃 スピード"})

MainTab:AddToggle({
    Name = "スピード調整",
    Default = false,
    Flag = "SpeedEnabled",
    Save = true,
    Callback = function(v)
        Config.SpeedEnabled = v
        SetupSpeedMonitor()
        UpdateSpeed()
    end
})

MainTab:AddSlider({
    Name = "歩行速度",
    Min = 16,
    Max = 500,
    Default = 50,
    Increment = 5,
    Flag = "SpeedValue",
    Save = true,
    Callback = function(v)
        Config.SpeedValue = v
        if Config.SpeedEnabled then
            UpdateSpeed()
        end
    end
})

-- ============================================
-- テレポートタブ
-- ============================================
TeleportTab:AddSection({Name = "🔘 クリックテレポート（ジャンプの左）"})

TeleportTab:AddToggle({
    Name = "クリックテレポート有効化",
    Default = false,
    Flag = "ClickTeleportEnabled",
    Save = true,
    Callback = function(v)
        Config.ClickTeleportEnabled = v
        SetupClickTeleport()
    end
})

TeleportTab:AddSlider({
    Name = "テレポート高さオフセット",
    Min = 0,
    Max = 20,
    Default = 5,
    Increment = 1,
    Flag = "TeleportHeight",
    Save = true,
    Callback = function(v)
        Config.TeleportHeight = v
    end
})

TeleportTab:AddSection({Name = "👤 プレイヤーテレポート"})

local playerDropdown = TeleportTab:AddDropdown({
    Name = "テレポート対象",
    Default = "",
    Options = GetPlayerList(),
    Flag = "TargetPlayer",
    Save = false,
    Callback = function(v)
        Config.SelectedPlayer = v
    end
})

TeleportTab:AddButton({
    Name = "テレポート実行",
    Callback = function()
        if Config.SelectedPlayer then
            local player = Players:FindFirstChild(Config.SelectedPlayer)
            if player then
                TeleportToPlayer(player)
            end
        end
    end
})

TeleportTab:AddButton({
    Name = "プレイヤーリスト更新",
    Callback = function()
        playerDropdown:Refresh(GetPlayerList(), true)
    end
})

-- ============================================
-- 保存場所タブ
-- ============================================
SaveTab:AddSection({Name = "💾 保存場所テレポート"})

for i = 1, 5 do
    local name = "場所" .. i
    SaveTab:AddButton({
        Name = name .. " に保存",
        Callback = (function(n)
            return function()
                SavePosition(n)
            end
        end)(name)
    })
    
    SaveTab:AddButton({
        Name = name .. " にテレポート",
        Callback = (function(n)
            return function()
                LoadPosition(n)
            end
        end)(name)
    })
end

-- ============================================
-- 設定タブ
-- ============================================
SettingsTab:AddSection({Name = "📱 モバイル設定"})

SettingsTab:AddToggle({
    Name = "モバイルモード",
    Default = false,
    Flag = "MobileMode",
    Save = true,
    Callback = function(v)
        Config.MobileMode = v
        if v then
            CreateMobileTeleportButton()
        else
            if State.MobileGui then
                State.MobileGui:Destroy()
                State.MobileGui = nil
            end
        end
    end
})

SettingsTab:AddSection({Name = "🔄 リセット"})

SettingsTab:AddButton({
    Name = "全保存場所クリア",
    Callback = function()
        for i = 1, 5 do
            SavedPositions["場所" .. i] = nil
        end
        OrionLib:MakeNotification({
            Name = "クリア",
            Content = "全保存場所を削除しました",
            Time = 2
        })
    end
})

SettingsTab:AddButton({
    Name = "設定リセット",
    Callback = function()
        Cleanup()
        Config.FlyEnabled = false
        Config.InfiniteJumpEnabled = false
        Config.SpeedEnabled = false
        Config.JumpPowerEnabled = false
        Config.ClickTeleportEnabled = false
        Config.MobileMode = false
        
        OrionLib:MakeNotification({
            Name = "リセット",
            Content = "全設定をリセットしました",
            Time = 2
        })
    end
})

-- ============================================
-- ステータス表示
-- ============================================
local statusLabel = MainTab:AddLabel("状態: 待機中")

task.spawn(function()
    while true do
        local status = ""
        if Config.FlyEnabled then status = status .. "✈️ " end
        if Config.InfiniteJumpEnabled then status = status .. "🦘 " end
        if Config.SpeedEnabled then status = status .. "🏃 " end
        if Config.JumpPowerEnabled then status = status .. "📈 " end
        if Config.ClickTeleportEnabled then status = status .. "🔘 " end
        
        if status == "" then
            status = "待機中"
        end
        statusLabel:Set("状態: " .. status)
        task.wait(1)
    end
end)

-- ============================================
-- プレイヤー追加/削除時のリスト更新
-- ============================================
Players.PlayerAdded:Connect(function()
    task.wait(0.5)
    playerDropdown:Refresh(GetPlayerList(), true)
end)

Players.PlayerRemoving:Connect(function()
    task.wait(0.5)
    playerDropdown:Refresh(GetPlayerList(), true)
end)

-- ============================================
-- キャラクター再生成時
-- ============================================
LocalPlayer.CharacterAdded:Connect(function()
    task.wait(0.5)
    if Config.FlyEnabled then
        ToggleFly(true)
    end
    if Config.SpeedEnabled then
        SetupSpeedMonitor()
    end
    if Config.JumpPowerEnabled then
        SetupJumpPowerMonitor()
    end
end)

-- ============================================
-- 初期化
-- ============================================
SaveOriginalValues()
SetupInfiniteJump()
SetupSpeedMonitor()
SetupJumpPowerMonitor()
SetupClickTeleport()

OrionLib:Init()

print("✅ ユニバーサル移動Script読み込み完了")
print("   - クリックテレポート: 左クリック（ジャンプの左側）")
print("   - モバイル: テレポートボタン表示")
