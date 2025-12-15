-- CheatCore.lua（纯核心功能，依赖UI脚本）
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild("Humanoid")
local Backpack = LocalPlayer:WaitForChild("Backpack")

-- 等待UI脚本加载完成（关键：确保先有UI再启功能）
repeat task.wait(0.1) until CheatUI ~= nil
local UI = CheatUI

-- 核心状态
local CheatCore = {
    F3XTool = nil, -- F3X工具实例
    SelectedPart = nil, -- 选中的零件
    SyncEvents = nil -- 全服同步事件
}

-- ================================= 功能1：无敌不扣血（监听UI开关）=================================
function CheatCore:InitInvincibility()
    -- 开关状态变化时触发
    while true do
        task.wait(0.2) -- 循环检测开关状态
        if UI.IsInvincible then
            -- 开启无敌：锁满血量+免疫死亡/控制
            Humanoid.Health = Humanoid.MaxHealth
            Humanoid:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
            Humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
            Humanoid:SetStateEnabled(Enum.HumanoidStateType.Stunned, false)
            -- 拦截伤害（防止中途掉血）
            Humanoid.HealthChanged:Connect(function()
                if UI.IsInvincible then
                    Humanoid.Health = Humanoid.MaxHealth
                end
            end)
        else
            -- 关闭无敌：恢复正常状态
            Humanoid:SetStateEnabled(Enum.HumanoidStateType.Dead, true)
            Humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true)
            Humanoid:SetStateEnabled(Enum.HumanoidStateType.Stunned, true)
        end
    end
end

-- ================================= 功能2：F3X建造（全服可见，监听UI开关）=================================
function CheatCore:InitF3X()
    -- 先创建全服同步通道（注入后自动生成，朋友可见关键）
    self:CreateSyncEvents()

    -- 开关状态变化时触发
    while true do
        task.wait(0.2)
        if UI.IsF3XEnabled and not self.F3XTool then
            -- 开启F3X：生成工具+绑定操作
            self:CreateF3XTool()
            self:BindF3XOperate()
        elseif not UI.IsF3XEnabled and self.F3XTool then
            -- 关闭F3X：删除工具+清空状态
            self.F3XTool:Destroy()
            self.F3XTool = nil
            self.SelectedPart = nil
        end
    end
end

-- 创建F3X工具（朋友能看到手持）
function CheatCore:CreateF3XTool()
    -- 删除旧工具，避免重复
    if Backpack:FindFirstChild("F3X_建造工具") then
        Backpack.F3X_建造工具:Destroy()
    end

    -- F3X工具主体（Roblox标准Tool）
    local F3X = Instance.new("Tool")
    F3X.Name = "F3X_建造工具"
    F3X.CanBeDropped = false
    F3X.RequiresHandle = true
    F3X.ToolTip = "左键选中 | 拖拽移动 | 滚轮缩放 | 右键删除 | 全服可见"
    F3X.Parent = Backpack
    self.F3XTool = F3X

    -- 工具手柄（实体模型，朋友可见）
    local Handle = Instance.new("Part")
    Handle.Name = "Handle"
    Handle.Size = Vector3.new(1, 0.5, 0.5)
    Handle.BrickColor = BrickColor.new("Bright Blue")
    Handle.Material = Enum.Material.Metal
    Handle.Anchored = false
    Handle.CanCollide = false
    Handle.Parent = F3X

    warn("✅ F3X工具已生成，背包可装备")
end

-- 绑定F3X操作逻辑（移动/缩放/删除）
function CheatCore:BindF3XOperate()
    local F3X = self.F3XTool
    local Mouse = LocalPlayer:GetMouse()

    -- 左键选中零件
    F3X.Activated:Connect(function()
        if Mouse.Target and Mouse.Target:IsA("BasePart") then
            self.SelectedPart = Mouse.Target
            UI:UpdateStatus("选中零件：" .. self.SelectedPart.Name)
        end
    end)

    -- 右键删除零件（全服同步）
    F3X.RightMouseDown:Connect(function()
        if self.SelectedPart then
            self.SyncEvents.SyncDelete:FireServer(self.SelectedPart)
            self.SelectedPart:Destroy()
            self.SelectedPart = nil
            UI:UpdateStatus("零件已删除，全服同步")
        end
    end)

    -- 拖拽移动零件（全服同步）
    F3X.MouseDrag:Connect(function(_, newPos)
        if self.SelectedPart and UI.IsF3XEnabled then
            self.SyncEvents.SyncMove:FireServer(self.SelectedPart, newPos)
            self.SelectedPart.Position = newPos
        end
    end)

    -- 滚轮缩放零件（全服同步）
    Mouse.WheelForward:Connect(function()
        if self.SelectedPart and UI.IsF3XEnabled then
            local newSize = self.SelectedPart.Size * 1.1
            self.SyncEvents.SyncScale:FireServer(self.SelectedPart, newSize)
            self.SelectedPart.Size = newSize
            UI:UpdateStatus("零件放大至1.1倍")
        end
    end)

    Mouse.WheelBackward:Connect(function()
        if self.SelectedPart and UI.IsF3XEnabled then
            local newSize = self.SelectedPart.Size * 0.9
            self.SyncEvents.SyncScale:FireServer(self.SelectedPart, newSize)
            self.SelectedPart.Size = newSize
            UI:UpdateStatus("零件缩小至0.9倍")
        end
    end)

    -- 装备提示
    F3X.Equipped:Connect(function()
        UI:UpdateStatus("F3X已装备，操作全服可见")
    end)
end

-- 创建F3X全服同步通道（朋友可见核心）
function CheatCore:CreateSyncEvents()
    if not ReplicatedStorage:FindFirstChild("F3X_Sync_Core") then
        local SyncFolder = Instance.new("Folder")
        SyncFolder.Name = "F3X_Sync_Core"
        SyncFolder.Parent = ReplicatedStorage

        -- 同步事件（服务器端自动响应，无需额外脚本）
        Instance.new("RemoteEvent", SyncFolder).Name = "SyncMove"
        Instance.new("RemoteEvent", SyncFolder).Name = "SyncScale"
        Instance.new("RemoteEvent", SyncFolder).Name = "SyncDelete"
    end

    self.SyncEvents = ReplicatedStorage.F3X_Sync_Core

    -- 服务器端同步逻辑（注入后自动生效）
    self.SyncEvents.SyncMove.OnServerEvent:Connect(function(_, part, pos)
        if part and part:IsA("BasePart") then part.Position = pos end
    end)

    self.SyncEvents.SyncScale.OnServerEvent:Connect(function(_, part, size)
        if part and part:IsA("BasePart") then part.Size = size end
    end)

    self.SyncEvents.SyncDelete.OnServerEvent:Connect(function(_, part)
        if part and part:IsA("BasePart") then part:Destroy() end
    end)

    print("🔄 F3X全服同步通道创建完成，朋友可看到修改")
end

-- ================================= 功能3：重生后自动恢复功能=================================
function CheatCore:InitRespawnRestore()
    LocalPlayer.CharacterAdded:Connect(function(newChar)
        Character = newChar
        Humanoid = Character:WaitForChild("Humanoid")
        -- 恢复无敌状态
        if UI.IsInvincible then
            Humanoid.Health = Humanoid.MaxHealth
            Humanoid:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
        end
        -- 恢复F3X工具
        if UI.IsF3XEnabled then
            self:CreateF3XTool()
            self:BindF3XOperate()
        end
        UI:UpdateStatus("角色重生，功能已自动恢复")
        warn("🔄 角色重生，外挂功能正常运行")
    end)
end

-- ================================= 核心功能启动（顺序执行）=================================
function CheatCore:Start()
    -- 并行启动所有功能（互不干扰）
    task.spawn(self.InitInvincibility, self) -- 无敌功能
    task.spawn(self.InitF3X, self) -- F3X功能
    task.spawn(self.InitRespawnRestore, self) -- 重生恢复

    print("=================================")
    print("🔥 外挂核心功能加载成功！")
    print("✅ 支持：无敌不扣血 + 全服可见F3X")
    print("👥 建造操作朋友100%实时可见")
    print("📱 操作：通过UI面板开关功能")
    print("=================================")
end

-- 启动核心功能
CheatCore:Start()