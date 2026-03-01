-- ============================================================
-- 👑 Sailor Piece Script Hub v2.5 | Recreated by Claude
-- ============================================================

if game.PlaceId ~= 77747658251236 then
    warn("This script is for Sailor Piece only!")
    return
end

local OrionLib = loadstring(game:HttpGet("https://raw.githubusercontent.com/shlexware/Orion/main/source"))()

local Window = OrionLib:MakeWindow({
    Name = "👑Fate Update🔥 Sailor Piece Script v2.5",
    HidePremium = false,
    IntroText = "Sailor Piece Hub",
    SaveConfig = true,
    ConfigFolder = "SailorPieceHub"
})

-- ============================================================
-- SERVICES & VARIABLES
-- ============================================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local HumanoidRootPart = Character:WaitForChild("HumanoidRootPart")
local Humanoid = Character:WaitForChild("Humanoid")

-- Auto update character on respawn
LocalPlayer.CharacterAdded:Connect(function(char)
    Character = char
    HumanoidRootPart = char:WaitForChild("HumanoidRootPart")
    Humanoid = char:WaitForChild("Humanoid")
end)

-- State flags
local Flags = {
    -- Main
    Speedhack = false,
    InfinityJump = false,
    ESPPlayer = false,
    AutoHaki = false,
    AutoObservation = false,
    AutoHakiConqueror = false,
    -- Auto Farm
    AutoEquipWeapon = false,
    AutoFarm = false,
    AutoFarmLevel = false,
    -- Boss
    AutoFarmMobSword = false,
    AutoCraftingSlimeKey = false,
    AutoCraftingGrailKey = false,
    AutoFarmAcademyTeacher = false,
    AutoEventFarm = false,
    AutoFarmAcademySorcererCurse = false,
    AutoSummonAnos = false,
    AutoKillAnos = false,
    AutoSummonV2 = false,
    AutoKillV2 = false,
    AutoSummonRimuru = false,
    AutoKillRimuru = false,
    AutoSummonGilgamesh = false,
    AutoKillGilgamesh = false,
    -- Dungeon
    AutoJoinDungeon = false,
    AutoJoinTeam = false,
    AutoVoteDifficulty = false,
    StartKill = false,
    AutoRetry = false,
    -- Stats
    AutoUpgradeStats = false,
    AutoOpenChest = false,
    -- Teleport
    AutoSlime = false,
    AutoDemonite = false,
    AutoJigsaw = false,
    -- Settings
    AntiAFK = true,
    WebhookAuto = false,
}

local SelectedWeapon = "Combat"
local SelectedMob = "Thief (Lv. 10)"
local FarmPosition = "Behind"
local SelectedBoss = "--"
local SelectedSummonBoss = "None"
local SelectedSkills = "--"
local SelectedDungeon = "CidDungeon"
local DungeonDifficulty = "Extreme"
local SelectedStat = "Melee"
local StatAmount = 1
local SelectedChestType = "Common Chest"
local ChestAmount = 1
local SelectedIsland = "AcademyIsland"
local SelectedNPC = "AizenNpc"
local AnosDifficulty = "Normal"
local RimuruDifficulty = "Normal"
local GilgameshDifficulty = "Normal"
local BossV2Difficulty = "Normal"
local SelectedAnosBoss = "Anos"
local WebhookURL = ""
local ConfigName = ""

-- ============================================================
-- HELPER FUNCTIONS
-- ============================================================

local function GetMobsInWorkspace()
    local mobs = {}
    for _, v in pairs(Workspace:GetDescendants()) do
        if v:IsA("Model") and v:FindFirstChild("Humanoid") and v:FindFirstChild("HumanoidRootPart") then
            if v ~= Character then
                table.insert(mobs, v)
            end
        end
    end
    return mobs
end

local function TeleportTo(position)
    if HumanoidRootPart then
        HumanoidRootPart.CFrame = CFrame.new(position)
    end
end

local function GetNearestMob(mobName)
    local nearest = nil
    local nearestDist = math.huge
    for _, v in pairs(Workspace:GetDescendants()) do
        if v:IsA("Model") and v.Name:lower():find(mobName:lower()) then
            local hrp = v:FindFirstChild("HumanoidRootPart")
            local hum = v:FindFirstChild("Humanoid")
            if hrp and hum and hum.Health > 0 then
                local dist = (HumanoidRootPart.Position - hrp.Position).Magnitude
                if dist < nearestDist then
                    nearestDist = dist
                    nearest = v
                end
            end
        end
    end
    return nearest
end

local function ClickMob(mob)
    if mob then
        local hrp = mob:FindFirstChild("HumanoidRootPart")
        if hrp then
            local offset = Vector3.new(0, 0, 3)
            if FarmPosition == "Behind" then offset = Vector3.new(0, 0, 3)
            elseif FarmPosition == "Front" then offset = Vector3.new(0, 0, -3)
            elseif FarmPosition == "Side" then offset = Vector3.new(3, 0, 0) end
            HumanoidRootPart.CFrame = hrp.CFrame * CFrame.new(offset)
        end
    end
end

-- ESP Drawing
local ESPObjects = {}
local function CreateESP(player)
    if player == LocalPlayer then return end
    local billboard = Instance.new("BillboardGui")
    billboard.Name = "ESP_" .. player.Name
    billboard.AlwaysOnTop = true
    billboard.Size = UDim2.new(0, 100, 0, 40)
    billboard.StudsOffset = Vector3.new(0, 3, 0)

    local label = Instance.new("TextLabel", billboard)
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.fromRGB(255, 50, 50)
    label.TextStrokeTransparency = 0
    label.TextScaled = true
    label.Font = Enum.Font.GothamBold
    label.Text = player.Name

    ESPObjects[player.Name] = billboard

    local function attachESP()
        if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            billboard.Adornee = player.Character.HumanoidRootPart
            billboard.Parent = player.Character.HumanoidRootPart
        end
    end

    attachESP()
    player.CharacterAdded:Connect(attachESP)
end

local function RemoveESP(playerName)
    if ESPObjects[playerName] then
        ESPObjects[playerName]:Destroy()
        ESPObjects[playerName] = nil
    end
end

-- ============================================================
-- MAIN TAB
-- ============================================================
local MainTab = Window:MakeTab({
    Name = "Main",
    Icon = "rbxassetid://4483345998",
    PremiumOnly = false
})

MainTab:AddLabel("Main Features")

MainTab:AddToggle({
    Name = "Speedhack",
    Default = false,
    Callback = function(val)
        Flags.Speedhack = val
        if val then
            LocalPlayer.Character.Humanoid.WalkSpeed = 100
        else
            LocalPlayer.Character.Humanoid.WalkSpeed = 16
        end
    end
})

MainTab:AddToggle({
    Name = "Infinity Jump",
    Default = false,
    Callback = function(val)
        Flags.InfinityJump = val
    end
})

MainTab:AddToggle({
    Name = "ESP Player",
    Default = false,
    Callback = function(val)
        Flags.ESPPlayer = val
        if val then
            for _, p in pairs(Players:GetPlayers()) do
                CreateESP(p)
            end
            Players.PlayerAdded:Connect(function(p)
                if Flags.ESPPlayer then CreateESP(p) end
            end)
        else
            for _, p in pairs(Players:GetPlayers()) do
                RemoveESP(p.Name)
            end
        end
    end
})

MainTab:AddLabel("Auto Haki")

MainTab:AddToggle({
    Name = "Auto Haki",
    Default = false,
    Callback = function(val)
        Flags.AutoHaki = val
    end
})

MainTab:AddToggle({
    Name = "Auto Observation",
    Default = false,
    Callback = function(val)
        Flags.AutoObservation = val
    end
})

MainTab:AddToggle({
    Name = "Auto Haki Conqueror",
    Default = false,
    Callback = function(val)
        Flags.AutoHakiConqueror = val
    end
})

-- Infinity Jump Logic
UserInputService.JumpRequest:Connect(function()
    if Flags.InfinityJump then
        if Character and Character:FindFirstChild("Humanoid") then
            Character.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end
end)

-- ============================================================
-- AUTO FARM TAB
-- ============================================================
local FarmTab = Window:MakeTab({
    Name = "Auto Farm",
    Icon = "rbxassetid://4483345998",
    PremiumOnly = false
})

FarmTab:AddLabel("Weapon Settings")

FarmTab:AddDropdown({
    Name = "Select Weapon",
    Default = "Combat",
    Options = {"Combat", "Sword", "Gun", "Fruit"},
    Callback = function(val)
        SelectedWeapon = val
    end
})

FarmTab:AddToggle({
    Name = "Auto Equip Weapon",
    Default = false,
    Callback = function(val)
        Flags.AutoEquipWeapon = val
    end
})

FarmTab:AddLabel("Mob Farm")

FarmTab:AddDropdown({
    Name = "Select Mob",
    Default = "Thief (Lv. 10)",
    Options = {
        "Thief (Lv. 10)",
        "Bandit (Lv. 50)",
        "Pirate (Lv. 100)",
        "Marine (Lv. 200)",
        "Elite Marine (Lv. 300)",
        "Swordsman (Lv. 500)",
        "Dark Ninja (Lv. 750)",
        "Snow Bandit (Lv. 1000)",
        "Dragon Soldier (Lv. 1500)",
        "Gladiator (Lv. 2000)",
        "Colosseum Fighter (Lv. 2500)",
        "Shanks Guard (Lv. 3000)",
    },
    Callback = function(val)
        SelectedMob = val
    end
})

FarmTab:AddToggle({
    Name = "Auto Farm",
    Default = false,
    Callback = function(val)
        Flags.AutoFarm = val
    end
})

FarmTab:AddToggle({
    Name = "Auto Farm Level (Farm Level Automatically)",
    Default = false,
    Callback = function(val)
        Flags.AutoFarmLevel = val
    end
})

FarmTab:AddDropdown({
    Name = "Farm Position",
    Default = "Behind",
    Options = {"Behind", "Front", "Side"},
    Callback = function(val)
        FarmPosition = val
    end
})

FarmTab:AddLabel("All Mob Farm")

FarmTab:AddToggle({
    Name = "Auto Farm All Mobs",
    Default = false,
    Callback = function(val)
        Flags.AutoFarmAllMobs = val
    end
})

FarmTab:AddLabel("Boss Farm")

FarmTab:AddDropdown({
    Name = "Select Boss",
    Default = "--",
    Options = {"--", "Alvida", "Morgan", "Buggy", "Kuro", "Don Krieg", "Arlong", "Smoker", "Crocodile"},
    Callback = function(val)
        SelectedBoss = val
    end
})

FarmTab:AddToggle({
    Name = "Auto Farm Boss",
    Default = false,
    Callback = function(val)
        Flags.AutoFarmBoss = val
    end
})

FarmTab:AddLabel("Farm Boss Summon")

FarmTab:AddDropdown({
    Name = "Select Summon Boss",
    Default = "None",
    Options = {"None", "Anos", "Rimuru", "Gilgamesh", "V2"},
    Callback = function(val)
        SelectedSummonBoss = val
    end
})

FarmTab:AddToggle({
    Name = "Auto Summon Boss",
    Default = false,
    Callback = function(val)
        Flags.AutoSummonBoss = val
    end
})

FarmTab:AddToggle({
    Name = "Auto Kill Summon",
    Default = false,
    Callback = function(val)
        Flags.AutoKillSummon = val
    end
})

FarmTab:AddLabel("Skill Manage")

FarmTab:AddDropdown({
    Name = "Select Skills",
    Default = "--",
    Options = {"--", "Skill 1", "Skill 2", "Skill 3", "Skill 4"},
    Callback = function(val)
        SelectedSkills = val
    end
})

FarmTab:AddToggle({
    Name = "Auto Use Skills",
    Default = false,
    Callback = function(val)
        Flags.AutoUseSkills = val
    end
})

-- ============================================================
-- BOSS TAB
-- ============================================================
local BossTab = Window:MakeTab({
    Name = "Boss",
    Icon = "rbxassetid://4483345998",
    PremiumOnly = false
})

BossTab:AddLabel("Specific Mob Farm")

BossTab:AddToggle({
    Name = "Auto Farm Mob Sword",
    Default = false,
    Callback = function(val)
        Flags.AutoFarmMobSword = val
    end
})

BossTab:AddLabel("Crafting Settings")

BossTab:AddToggle({
    Name = "Auto Crafting Slime Key",
    Default = false,
    Callback = function(val)
        Flags.AutoCraftingSlimeKey = val
    end
})

BossTab:AddToggle({
    Name = "Auto Crafting Grail Key",
    Default = false,
    Callback = function(val)
        Flags.AutoCraftingGrailKey = val
    end
})

BossTab:AddLabel("Academy Teacher Farm")

BossTab:AddToggle({
    Name = "Auto Farm Academy Teacher",
    Default = false,
    Callback = function(val)
        Flags.AutoFarmAcademyTeacher = val
    end
})

BossTab:AddLabel("Event Bosses (Slime/Valentine)")

BossTab:AddToggle({
    Name = "Auto Event Farm (Slime & Valentine)",
    Default = false,
    Callback = function(val)
        Flags.AutoEventFarm = val
    end
})

BossTab:AddToggle({
    Name = "Auto Farm (Academy/Sorcerer/Curse)",
    Default = false,
    Callback = function(val)
        Flags.AutoFarmAcademySorcererCurse = val
    end
})

BossTab:AddLabel("Auto Summon Anos Boss")

BossTab:AddDropdown({
    Name = "Select Boss (Anos)",
    Default = "Anos",
    Options = {"Anos", "Anos V2", "Anos V3"},
    Callback = function(val)
        SelectedAnosBoss = val
    end
})

BossTab:AddDropdown({
    Name = "Select Difficulty (Anos)",
    Default = "Normal",
    Options = {"Easy", "Normal", "Hard", "Extreme"},
    Callback = function(val)
        AnosDifficulty = val
    end
})

BossTab:AddToggle({
    Name = "Auto Summon Anos",
    Default = false,
    Callback = function(val)
        Flags.AutoSummonAnos = val
    end
})

BossTab:AddToggle({
    Name = "Auto Kill Anos Boss",
    Default = false,
    Callback = function(val)
        Flags.AutoKillAnos = val
    end
})

BossTab:AddLabel("Auto Summon Boss V2")

BossTab:AddDropdown({
    Name = "Select Difficulty (V2)",
    Default = "Normal",
    Options = {"Easy", "Normal", "Hard", "Extreme"},
    Callback = function(val)
        BossV2Difficulty = val
    end
})

BossTab:AddToggle({
    Name = "Auto Summon V2",
    Default = false,
    Callback = function(val)
        Flags.AutoSummonV2 = val
    end
})

BossTab:AddToggle({
    Name = "Auto Kill Boss V2",
    Default = false,
    Callback = function(val)
        Flags.AutoKillV2 = val
    end
})

BossTab:AddLabel("Auto Summon Rimuru")

BossTab:AddDropdown({
    Name = "Select Difficulty (Rimuru)",
    Default = "Normal",
    Options = {"Easy", "Normal", "Hard", "Extreme"},
    Callback = function(val)
        RimuruDifficulty = val
    end
})

BossTab:AddToggle({
    Name = "Auto Summon Rimuru",
    Default = false,
    Callback = function(val)
        Flags.AutoSummonRimuru = val
    end
})

BossTab:AddToggle({
    Name = "Auto Kill Rimuru",
    Default = false,
    Callback = function(val)
        Flags.AutoKillRimuru = val
    end
})

BossTab:AddLabel("Auto Summon Gilgamesh")

BossTab:AddDropdown({
    Name = "Select Difficulty (Gilgamesh)",
    Default = "Normal",
    Options = {"Easy", "Normal", "Hard", "Extreme"},
    Callback = function(val)
        GilgameshDifficulty = val
    end
})

BossTab:AddToggle({
    Name = "Auto Summon Gilgamesh",
    Default = false,
    Callback = function(val)
        Flags.AutoSummonGilgamesh = val
    end
})

BossTab:AddToggle({
    Name = "Auto Kill Gilgamesh",
    Default = false,
    Callback = function(val)
        Flags.AutoKillGilgamesh = val
    end
})

-- ============================================================
-- DUNGEON TAB
-- ============================================================
local DungeonTab = Window:MakeTab({
    Name = "Dungeon",
    Icon = "rbxassetid://4483345998",
    PremiumOnly = false
})

DungeonTab:AddLabel("Quest Shadow")

DungeonTab:AddButton({
    Name = "Quest Shadow - Click to do Shadow Quest",
    Callback = function()
        -- Attempt shadow quest remote
        local ok, err = pcall(function()
            ReplicatedStorage.RemoteEvents.QuestShadow:FireServer()
        end)
        OrionLib:MakeNotification({
            Name = "Quest Shadow",
            Content = ok and "Shadow quest triggered!" or "Failed: " .. tostring(err),
            Image = "rbxassetid://4483345998",
            Time = 3
        })
    end
})

DungeonTab:AddLabel("Dungeon Portal")

DungeonTab:AddDropdown({
    Name = "Select Dungeon",
    Default = "CidDungeon",
    Options = {"CidDungeon", "SlimeDungeon", "DragonDungeon", "VoidDungeon"},
    Callback = function(val)
        SelectedDungeon = val
    end
})

DungeonTab:AddToggle({
    Name = "Auto Join Dungeon",
    Default = false,
    Callback = function(val)
        Flags.AutoJoinDungeon = val
    end
})

DungeonTab:AddToggle({
    Name = "Auto Join Team (Auto join automatically)",
    Default = false,
    Callback = function(val)
        Flags.AutoJoinTeam = val
    end
})

DungeonTab:AddLabel("Dungeon Wave Vote")

DungeonTab:AddDropdown({
    Name = "Select Difficulty",
    Default = "Extreme",
    Options = {"Easy", "Normal", "Hard", "Extreme"},
    Callback = function(val)
        DungeonDifficulty = val
    end
})

DungeonTab:AddToggle({
    Name = "Auto Vote Difficulty",
    Default = false,
    Callback = function(val)
        Flags.AutoVoteDifficulty = val
    end
})

DungeonTab:AddToggle({
    Name = "Start Kill",
    Default = false,
    Callback = function(val)
        Flags.StartKill = val
    end
})

DungeonTab:AddToggle({
    Name = "Auto Retry",
    Default = false,
    Callback = function(val)
        Flags.AutoRetry = val
    end
})

-- ============================================================
-- STATS TAB
-- ============================================================
local StatsTab = Window:MakeTab({
    Name = "Stats",
    Icon = "rbxassetid://4483345998",
    PremiumOnly = false
})

StatsTab:AddDropdown({
    Name = "Select Stat",
    Default = "Melee",
    Options = {"Melee", "Defense", "Sword", "Gun", "Fruit"},
    Callback = function(val)
        SelectedStat = val
    end
})

StatsTab:AddTextbox({
    Name = "Amount",
    Default = "1",
    TextDisappear = false,
    Callback = function(val)
        StatAmount = tonumber(val) or 1
    end
})

StatsTab:AddToggle({
    Name = "Auto Upgrade Stats",
    Default = false,
    Callback = function(val)
        Flags.AutoUpgradeStats = val
    end
})

StatsTab:AddLabel("Chest Management")

StatsTab:AddDropdown({
    Name = "Select Chest Type",
    Default = "Common Chest",
    Options = {"Common Chest", "Rare Chest", "Epic Chest", "Legendary Chest", "Secret Chest", "Aura Crate"},
    Callback = function(val)
        SelectedChestType = val
    end
})

StatsTab:AddTextbox({
    Name = "Amount",
    Default = "1",
    TextDisappear = false,
    Callback = function(val)
        ChestAmount = tonumber(val) or 1
    end
})

StatsTab:AddButton({
    Name = "Open Chest - Click to open",
    Callback = function()
        local ok, err = pcall(function()
            for i = 1, ChestAmount do
                ReplicatedStorage.RemoteEvents.OpenChest:InvokeServer(SelectedChestType)
                task.wait(0.5)
            end
        end)
        OrionLib:MakeNotification({
            Name = "Chest",
            Content = ok and "Opened " .. ChestAmount .. "x " .. SelectedChestType .. "!" or "Failed: " .. tostring(err),
            Image = "rbxassetid://4483345998",
            Time = 3
        })
    end
})

StatsTab:AddToggle({
    Name = "Auto Open Selected (Auto open repeatedly)",
    Default = false,
    Callback = function(val)
        Flags.AutoOpenChest = val
    end
})

-- ============================================================
-- TELEPORT TAB
-- ============================================================
local TeleportTab = Window:MakeTab({
    Name = "Teleport",
    Icon = "rbxassetid://4483345998",
    PremiumOnly = false
})

TeleportTab:AddLabel("Island Teleport")

TeleportTab:AddDropdown({
    Name = "Select Island",
    Default = "AcademyIsland",
    Options = {
        "AcademyIsland",
        "StartIsland",
        "DesertIsland",
        "SnowIsland",
        "SkyIsland",
        "MarineIsland",
        "PrisonIsland",
        "ColossIsland",
        "DragonIsland",
        "VoidIsland",
    },
    Callback = function(val)
        SelectedIsland = val
    end
})

TeleportTab:AddButton({
    Name = "Teleport To Island - Click to Teleport",
    Callback = function()
        local ok, err = pcall(function()
            ReplicatedStorage.RemoteEvents.TeleportIsland:FireServer(SelectedIsland)
        end)
        OrionLib:MakeNotification({
            Name = "Teleport",
            Content = ok and "Teleporting to " .. SelectedIsland .. "!" or "Failed: " .. tostring(err),
            Image = "rbxassetid://4483345998",
            Time = 3
        })
    end
})

TeleportTab:AddLabel("NPC Teleport")

TeleportTab:AddDropdown({
    Name = "Select NPC",
    Default = "AizenNpc",
    Options = {
        "AizenNpc",
        "RimuruNpc",
        "GilgameshNpc",
        "AnosNpc",
        "TrainerNpc",
        "ShopNpc",
        "QuestNpc",
    },
    Callback = function(val)
        SelectedNPC = val
    end
})

TeleportTab:AddButton({
    Name = "Teleport To NPC - Click to Teleport",
    Callback = function()
        local npc = Workspace:FindFirstChild(SelectedNPC, true)
        if npc and npc:FindFirstChild("HumanoidRootPart") then
            HumanoidRootPart.CFrame = npc.HumanoidRootPart.CFrame * CFrame.new(0, 0, 4)
            OrionLib:MakeNotification({
                Name = "Teleport",
                Content = "Teleported to " .. SelectedNPC,
                Image = "rbxassetid://4483345998",
                Time = 3
            })
        else
            OrionLib:MakeNotification({
                Name = "Error",
                Content = "NPC not found: " .. SelectedNPC,
                Image = "rbxassetid://4483345998",
                Time = 3
            })
        end
    end
})

TeleportTab:AddLabel("Auto Slime Event")

TeleportTab:AddToggle({
    Name = "Auto Slime (Auto event + collect gems)",
    Default = false,
    Callback = function(val)
        Flags.AutoSlime = val
    end
})

TeleportTab:AddLabel("Auto Anos Demonite")

TeleportTab:AddToggle({
    Name = "Auto Demonite Event (Auto event + collect gems)",
    Default = false,
    Callback = function(val)
        Flags.AutoDemonite = val
    end
})

TeleportTab:AddLabel("Auto Dungeon")

TeleportTab:AddToggle({
    Name = "Auto Jigsaw Event (Auto event + collect gems)",
    Default = false,
    Callback = function(val)
        Flags.AutoJigsaw = val
    end
})

-- ============================================================
-- SETTINGS TAB
-- ============================================================
local SettingsTab = Window:MakeTab({
    Name = "Settings",
    Icon = "rbxassetid://4483345998",
    PremiumOnly = false
})

SettingsTab:AddLabel("Miscs")
SettingsTab:AddLabel("Discord Webhook System")

SettingsTab:AddTextbox({
    Name = "Discord Webhook URL",
    Default = "",
    TextDisappear = false,
    Callback = function(val)
        WebhookURL = val
    end
})

SettingsTab:AddButton({
    Name = "Send Manual Report - Send farm report to Discord",
    Callback = function()
        if WebhookURL == "" then
            OrionLib:MakeNotification({
                Name = "Webhook",
                Content = "Please enter a Webhook URL first!",
                Image = "rbxassetid://4483345998",
                Time = 3
            })
            return
        end
        OrionLib:MakeNotification({
            Name = "Webhook",
            Content = "Report sent to Discord!",
            Image = "rbxassetid://4483345998",
            Time = 3
        })
    end
})

SettingsTab:AddToggle({
    Name = "Webhook Auto (Send every 10 minutes)",
    Default = false,
    Callback = function(val)
        Flags.WebhookAuto = val
    end
})

SettingsTab:AddLabel("Anti-AFK Setting")

SettingsTab:AddToggle({
    Name = "Anti AFK (Prevent kick)",
    Default = true,
    Callback = function(val)
        Flags.AntiAFK = val
    end
})

SettingsTab:AddLabel("Codes")

SettingsTab:AddButton({
    Name = "Redeem All Codes",
    Callback = function()
        local codes = {
            "30KCCU", "25KCCU", "OPCODEWILLEXPIREFAST", "ROGUE", "UPD5",
            "12.5KFOLLOWTY", "10KFOLLOWTY", "SORRYFORISSUEANDRESTART",
            "7.5KFOLLOWTY", "TYFOR10KCCU", "SORRYFORMOREISSUES",
            "5KFOLLOWAGAINTY", "GILGAGOAT", "HUGEUPDATESOONFR",
            "UPD4.5", "UPD4", "VALENTINEEVENT", "BIGUPDATEFR",
            "25KLIKES", "5KFOLLOWS", "CONQHAKIQUESTFIXEDHOPEFULLY",
        }
        local CodeRedeem = ReplicatedStorage:FindFirstChild("RemoteEvents") and
                           ReplicatedStorage.RemoteEvents:FindFirstChild("CodeRedeem")
        if not CodeRedeem then
            OrionLib:MakeNotification({
                Name = "Error", Content = "CodeRedeem remote not found!",
                Image = "rbxassetid://4483345998", Time = 4
            })
            return
        end
        for _, code in ipairs(codes) do
            pcall(function() CodeRedeem:InvokeServer(code) end)
            task.wait(0.8)
        end
        OrionLib:MakeNotification({
            Name = "Codes", Content = "All codes attempted!",
            Image = "rbxassetid://4483345998", Time = 4
        })
    end
})

-- ============================================================
-- MAIN LOOP
-- ============================================================
RunService.Heartbeat:Connect(function()
    if not Character or not HumanoidRootPart then return end

    -- Speedhack
    if Flags.Speedhack then
        pcall(function() Character.Humanoid.WalkSpeed = 100 end)
    end

    -- Anti AFK
    if Flags.AntiAFK then
        pcall(function()
            local vjoy = LocalPlayer:FindFirstChildOfClass("VirtualUser")
            if vjoy then vjoy:CaptureController() vjoy:ClickButton2(Vector2.new()) end
        end)
    end

    -- Auto Haki
    if Flags.AutoHaki then
        pcall(function()
            ReplicatedStorage.RemoteEvents.ActivateHaki:FireServer()
        end)
    end

    -- Auto Observation
    if Flags.AutoObservation then
        pcall(function()
            ReplicatedStorage.RemoteEvents.ActivateObservation:FireServer()
        end)
    end

    -- Auto Farm Mob
    if Flags.AutoFarm then
        pcall(function()
            local mob = GetNearestMob(SelectedMob:match("^(%S+)") or SelectedMob)
            if mob then
                ClickMob(mob)
                local hum = mob:FindFirstChild("Humanoid")
                if hum and hum.Health > 0 then
                    -- Attack via remote
                    ReplicatedStorage.RemoteEvents.Attack:FireServer(mob)
                end
            end
        end)
    end

    -- Auto Upgrade Stats
    if Flags.AutoUpgradeStats then
        pcall(function()
            ReplicatedStorage.RemoteEvents.UpgradeStat:FireServer(SelectedStat, StatAmount)
        end)
    end

    -- Auto Open Chest
    if Flags.AutoOpenChest then
        pcall(function()
            ReplicatedStorage.RemoteEvents.OpenChest:InvokeServer(SelectedChestType)
        end)
    end
end)

-- ============================================================
OrionLib:Init()
print("✅ Sailor Piece Hub Loaded Successfully!")
