
--========================================
-- QUEST SYSTEM - CLIENT UI
-- Tự động tạo giao diện nhiệm vụ
--========================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer

local QuestUpdate = ReplicatedStorage:WaitForChild("QuestUpdate")
local GetQuestState = ReplicatedStorage:WaitForChild("GetQuestState")

local gui = script.Parent

gui.ResetOnSpawn = false

--========================================
-- TẠO GIAO DIỆN
--========================================

local frame = Instance.new("Frame")
frame.Name = "QuestFrame"
frame.Size = UDim2.new(0, 280, 0, 135)
frame.Position = UDim2.new(1, -300, 0, 100)
frame.BackgroundColor3 = Color3.fromRGB(25, 28, 38)
frame.BorderSizePixel = 0
frame.Visible = false
frame.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = frame

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(255, 190, 60)
stroke.Thickness = 2
stroke.Parent = frame

-- Tiêu đề
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -20, 0, 35)
title.Position = UDim2.new(0, 10, 0, 8)
title.BackgroundTransparency = 1
title.Text = "QUEST: BANDIT HUNTER"
title.TextColor3 = Color3.fromRGB(255, 195, 65)
title.TextSize = 17
title.Font = Enum.Font.GothamBold
title.Parent = frame

-- Mô tả
local description = Instance.new("TextLabel")
description.Size = UDim2.new(1, -20, 0, 25)
description.Position = UDim2.new(0, 10, 0, 45)
description.BackgroundTransparency = 1
description.Text = "Defeat 5 Bandits"
description.TextColor3 = Color3.fromRGB(230, 230, 230)
description.TextSize = 14
description.Font = Enum.Font.Gotham
description.Parent = frame

-- Tiến trình
local progress = Instance.new("TextLabel")
progress.Size = UDim2.new(1, -20, 0, 25)
progress.Position = UDim2.new(0, 10, 0, 75)
progress.BackgroundTransparency = 1
progress.Text = "Progress: 0/5"
progress.TextColor3 = Color3.fromRGB(100, 220, 130)
progress.TextSize = 15
progress.Font = Enum.Font.GothamBold
progress.Parent = frame

-- Phần thưởng
local reward = Instance.new("TextLabel")
reward.Size = UDim2.new(1, -20, 0, 20)
reward.Position = UDim2.new(0, 10, 0, 105)
reward.BackgroundTransparency = 1
reward.Text = "500 EXP | 1000 Beli"
reward.TextColor3 = Color3.fromRGB(255, 210, 100)
reward.TextSize = 12
reward.Font = Enum.Font.Gotham
reward.Parent = frame

--========================================
-- CẬP NHẬT GIAO DIỆN
--========================================

local function UpdateUI(status, kills, required)

    if status == "ACCEPTED" then

        frame.Visible = true
        title.Text = "QUEST: BANDIT HUNTER"
        description.Text = "Defeat 5 Bandits"
        progress.Text = "Progress: 0/5"

    elseif status == "ALREADY_ACTIVE" then

        frame.Visible = true
        description.Text = "You already have this quest!"

    elseif status == "PROGRESS" then

        frame.Visible = true
        description.Text = "Defeat 5 Bandits"
        progress.Text = "Progress: " .. kills .. "/" .. required

    elseif status == "COMPLETED" then

        frame.Visible = true
        title.Text = "QUEST COMPLETED!"
        description.Text = "You defeated all Bandits!"
        progress.Text = "5/5 - Completed!"

        reward.Text = "+500 EXP | +1000 Beli"

        task.delay(5, function()
            frame.Visible = false
        end)

    end

end

-- Nhận thông báo từ server
QuestUpdate.OnClientEvent:Connect(UpdateUI)

-- Khôi phục trạng thái giao diện khi vào game
local success, status, kills, required = pcall(function()
    return GetQuestState:InvokeServer()
end)

if success and status == "ACTIVE" then
    frame.Visible = true
    UpdateUI("PROGRESS", kills, required)
end

print("[QUEST SYSTEM] Client loaded successfully!")

