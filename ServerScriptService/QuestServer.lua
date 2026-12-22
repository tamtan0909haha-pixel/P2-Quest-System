
--========================================
-- QUEST SYSTEM - SERVER
-- Quản lý nhiệm vụ, EXP, Beli và quái vật
--========================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local NPC = workspace:WaitForChild("QuestNPC")
local Enemies = workspace:WaitForChild("Enemies")

-- CẤU HÌNH NHIỆM VỤ
local QUEST_NAME = "Bandit Hunter"
local REQUIRED_KILLS = 5

local REWARD_EXP = 500
local REWARD_BELI = 1000

-- Tạo RemoteEvents
local QuestUpdate = Instance.new("RemoteEvent")
QuestUpdate.Name = "QuestUpdate"
QuestUpdate.Parent = ReplicatedStorage

local GetQuestState = Instance.new("RemoteFunction")
GetQuestState.Name = "GetQuestState"
GetQuestState.Parent = ReplicatedStorage

-- Lưu trạng thái nhiệm vụ của từng người chơi
local QuestData = {}

--========================================
-- LEADERSTATS
--========================================

Players.PlayerAdded:Connect(function(player)

    local leaderstats = Instance.new("Folder")
    leaderstats.Name = "leaderstats"
    leaderstats.Parent = player

    local EXP = Instance.new("IntValue")
    EXP.Name = "EXP"
    EXP.Value = 0
    EXP.Parent = leaderstats

    local Beli = Instance.new("IntValue")
    Beli.Name = "Beli"
    Beli.Value = 0
    Beli.Parent = leaderstats

    QuestData[player] = {
        Active = false,
        Kills = 0
    }

end)

Players.PlayerRemoving:Connect(function(player)
    QuestData[player] = nil
end)

--========================================
-- GỬI THÔNG TIN QUEST ĐẾN CLIENT
--========================================

local function UpdateQuest(player, message)

    local data = QuestData[player]
    if not data then return end

    QuestUpdate:FireClient(
        player,
        message,
        data.Kills,
        REQUIRED_KILLS
    )

end

GetQuestState.OnServerInvoke = function(player)

    local data = QuestData[player]

    if not data then
        return "NONE", 0, REQUIRED_KILLS
    end

    if data.Active then
        return "ACTIVE", data.Kills, REQUIRED_KILLS
    end

    return "NONE", 0, REQUIRED_KILLS

end

--========================================
-- NHẬN NHIỆM VỤ TỪ NPC
--========================================

local root = NPC:WaitForChild("HumanoidRootPart")

local prompt = root:FindFirstChildOfClass("ProximityPrompt")

if not prompt then

    prompt = Instance.new("ProximityPrompt")
    prompt.Parent = root

end

prompt.ActionText = "Nhận nhiệm vụ"
prompt.ObjectText = "Quest Giver"
prompt.KeyboardKeyCode = Enum.KeyCode.E
prompt.HoldDuration = 0.5
prompt.MaxActivationDistance = 10

prompt.Triggered:Connect(function(player)

    local data = QuestData[player]
    if not data then return end

    if data.Active then
        UpdateQuest(player, "ALREADY_ACTIVE")
        return
    end

    data.Active = true
    data.Kills = 0

    UpdateQuest(player, "ACCEPTED")

end)

--========================================
-- KIỂM TRA QUÁI VẬT BỊ TIÊU DIỆT
--========================================

local function HookEnemy(enemy)

    if not enemy:IsA("Model") then return end

    local humanoid = enemy:FindFirstChildOfClass("Humanoid")
    if not humanoid then return end

    -- Không kết nối cùng một quái vật hai lần
    if humanoid:GetAttribute("QuestHooked") then return end

    humanoid:SetAttribute("QuestHooked", true)

    humanoid.Died:Connect(function()

        -- Kiểm tra người chơi gây sát thương cuối
        local creator = humanoid:FindFirstChild("creator")

        if not creator or not creator:IsA("ObjectValue") then
            return
        end

        local killer = creator.Value

        if not killer or not killer:IsA("Player") then
            return
        end

        local data = QuestData[killer]

        if not data or not data.Active then
            return
        end

        -- Cộng số quái đã tiêu diệt
        data.Kills += 1

        if data.Kills >= REQUIRED_KILLS then

            data.Kills = REQUIRED_KILLS
            data.Active = false

            -- Trao thưởng trên SERVER
            local stats = killer:FindFirstChild("leaderstats")

            if stats then

                local exp = stats:FindFirstChild("EXP")
                local beli = stats:FindFirstChild("Beli")

                if exp then
                    exp.Value += REWARD_EXP
                end

                if beli then
                    beli.Value += REWARD_BELI
                end

            end

            UpdateQuest(killer, "COMPLETED")

        else

            UpdateQuest(killer, "PROGRESS")

        end

    end)

end

-- Kết nối các quái vật hiện có
for _, enemy in ipairs(Enemies:GetChildren()) do
    HookEnemy(enemy)
end

-- Kết nối quái vật được tạo thêm
Enemies.ChildAdded:Connect(function(enemy)

    task.wait(0.1)
    HookEnemy(enemy)

end)

print("[QUEST SYSTEM] Server loaded successfully!")

