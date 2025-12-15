-- CheatUI.lua（纯UI脚本，无核心功能）
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer.PlayerGui

-- 全局UI状态（给核心脚本传值用）
CheatUI = {
    IsInvincible = false, -- 无敌开关状态
    IsF3XEnabled = false, -- F3X开关状态
    UIParent = nil -- UI根容器
}

-- 生成完整UI控制面板
function CheatUI:CreatePanel()
    -- 1. 主UI容器（ScreenGui）
    local CheatScreenGui = Instance.new("ScreenGui")
    CheatScreenGui.Name = "CheatControlUI"
    CheatScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    CheatScreenGui.Parent = PlayerGui
    self.UIParent = CheatScreenGui

    -- 2. 悬浮面板（可拖拽）
    local MainPanel = Instance.new("Frame")
    MainPanel.Name = "MainPanel"
    MainPanel.Size = UDim2.new(0, 300, 0, 200)
    MainPanel.Position = UDim2.new(0.05, 0, 0.1, 0)
    MainPanel.BackgroundColor3 = Color3.new(0.08, 0.08, 0.08)
    MainPanel.BackgroundTransparency = 0.2
    MainPanel.BorderColor3 = Color3.new(0.4, 0.8, 1)
    MainPanel.BorderSizePixel = 2
    MainPanel.CornerRadius = UDim.new(0, 10)
    MainPanel.Parent = CheatScreenGui

    -- 3. 标题栏（拖拽区域）
    local TitleBar = Instance.new("Frame")
    TitleBar.Name = "TitleBar"
    TitleBar.Size = UDim2.new(1, 0, 0, 40)
    TitleBar.BackgroundColor3 = Color3.new(0.2, 0.5, 0.8)
    TitleBar.CornerRadius = UDim.new(0, 8)
    TitleBar.Parent = MainPanel

    local TitleText = Instance.new("TextLabel")
    TitleText.Name = "TitleText"
    TitleText.Size = UDim2.new(1, 0, 1, 0)
    TitleText.BackgroundTransparency = 1
    TitleText.Text = " 私人游戏外挂控制面板"
    TitleText.TextColor3 = Color3.new(1, 1, 1)
    TitleText.TextScaled = true
    TitleText.TextXAlignment = Enum.TextXAlignment.Left
    TitleText.Font = Enum.Font.MontserratBold
    TitleText.Parent = TitleBar

    -- 4. 无敌开关按钮
    self.InvincibleBtn = Instance.new("TextButton")
    self.InvincibleBtn.Name = "InvincibleBtn"
    self.InvincibleBtn.Size = UDim2.new(0.9, 0, 0, 45)
    self.InvincibleBtn.Position = UDim2.new(0.05, 0, 0, 50)
    self.InvincibleBtn.BackgroundColor3 = Color3.new(0.3, 0.3, 0.3)
    self.InvincibleBtn.BorderColor3 = Color3.new(0.6, 0.6, 0.6)
    self.InvincibleBtn.BorderSizePixel = 1
    self.InvincibleBtn.CornerRadius = UDim.new(0, 6)
    self.InvincibleBtn.Text = "🔴 无敌模式 [未开启]"
    self.InvincibleBtn.TextColor3 = Color3.new(1, 1, 1)
    self.InvincibleBtn.TextScaled = true
    self.InvincibleBtn.Font = Enum.Font.Montserrat
    self.InvincibleBtn.Parent = MainPanel

    -- 5. F3X开关按钮
    self.F3XBtn = Instance.new("TextButton")
    self.F3XBtn.Name = "F3XBtn"
    self.F3XBtn.Size = UDim2.new(0.9, 0, 0, 45)
    self.F3XBtn.Position = UDim2.new(0.05, 0, 0, 105)
    self.F3XBtn.BackgroundColor3 = Color3.new(0.3, 0.3, 0.3)
    self.F3XBtn.BorderColor3 = Color3.new(0.6, 0.6, 0.6)
    self.F3XBtn.BorderSizePixel = 1
    self.F3XBtn.CornerRadius = UDim.new(0, 6)
    self.F3XBtn.Text = "🔴 F3X建造 [未开启]"
    self.F3XBtn.TextColor3 = Color3.new(1, 1, 1)
    self.F3XBtn.TextScaled = true
    self.F3XBtn.Font = Enum.Font.Montserrat
    self.F3XBtn.Parent = MainPanel

    -- 6. 状态提示框
    self.StatusText = Instance.new("TextLabel")
    self.StatusText.Name = "StatusText"
    self.StatusText.Size = UDim2.new(0.9, 0, 0, 35)
    self.StatusText.Position = UDim2.new(0.05, 0, 0, 160)
    self.StatusText.BackgroundTransparency = 1
    self.StatusText.Text = "✅ 外挂加载完成，点击按钮开启功能"
    self.StatusText.TextColor3 = Color3.new(0, 1, 0)
    self.StatusText.TextScaled = true
    self.StatusText.TextWrapped = true
    self.StatusText.Font = Enum.Font.MontserratLight
    self.StatusText.Parent = MainPanel

    -- 🔴 核心：面板拖拽逻辑
    local isDragging = false
    local dragStartPos = Vector2.new()
    local panelStartPos = MainPanel.Position

    TitleBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            isDragging = true
            dragStartPos = input.Position
            panelStartPos = MainPanel.Position
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if isDragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStartPos
            MainPanel.Position = UDim2.new(
                panelStartPos.X.Scale, panelStartPos.X.Offset + delta.X,
                panelStartPos.Y.Scale, panelStartPos.Y.Offset + delta.Y
            )
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            isDragging = false
        end
    end)

    -- 🔴 核心：开关点击事件（修改全局状态，给核心脚本监听）
    self.InvincibleBtn.MouseButton1Click:Connect(function()
        self.IsInvincible = not self.IsInvincible
        self:UpdateInvincibleBtn()
        self:UpdateStatus("无敌模式" .. (self.IsInvincible and "开启" or "关闭"))
    end)

    self.F3XBtn.MouseButton1Click:Connect(function()
        self.IsF3XEnabled = not self.IsF3XEnabled
        self:UpdateF3XBtn()
        self:UpdateStatus("F3X建造" .. (self.IsF3XEnabled and "开启（背包领工具）" or "关闭"))
    end)

    print("📱 UI面板加载完成，可拖拽移动")
end

-- 更新无敌按钮样式
function CheatUI:UpdateInvincibleBtn()
    if self.IsInvincible then
        self.InvincibleBtn.Text = "🟢 无敌模式 [已开启]"
        self.InvincibleBtn.BackgroundColor3 = Color3.new(0.2, 0.6, 0.2)
        self.InvincibleBtn.BorderColor3 = Color3.new(0.4, 1, 0.4)
    else
        self.InvincibleBtn.Text = "🔴 无敌模式 [未开启]"
        self.InvincibleBtn.BackgroundColor3 = Color3.new(0.3, 0.3, 0.3)
        self.InvincibleBtn.BorderColor3 = Color3.new(0.6, 0.6, 0.6)
    end
end

-- 更新F3X按钮样式
function CheatUI:UpdateF3XBtn()
    if self.IsF3XEnabled then
        self.F3XBtn.Text = "🟢 F3X建造 [已开启]"
        self.F3XBtn.BackgroundColor3 = Color3.new(0.2, 0.6, 0.2)
        self.F3XBtn.BorderColor3 = Color3.new(0.4, 1, 0.4)
    else
        self.F3XBtn.Text = "🔴 F3X建造 [未开启]"
        self.F3XBtn.BackgroundColor3 = Color3.new(0.3, 0.3, 0.3)
        self.F3XBtn.BorderColor3 = Color3.new(0.6, 0.6, 0.6)
    end
end

-- 更新状态提示
function CheatUI:UpdateStatus(text)
    self.StatusText.Text = (self.IsInvincible and "🔥 " or "🔴 ") .. (self.IsF3XEnabled and "🔧 " or "") .. text
end

-- 初始化UI（调用即生成面板）
CheatUI:CreatePanel()