--[[
    WARNING: Heads up! This script has not been verified by ScriptBlox. Use at your own risk!
]]

-- Load Rayfield UI Library
local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
    Name = "AutoFarm UI",
    LoadingTitle = "AutoFarm",
    LoadingSubtitle = "by Script",
    ConfigurationSaving = {
        Enabled = false,
    },
    KeySystem = false,
})

local MainTab = Window:CreateTab("Main", 4483362458)
local InfoTab = Window:CreateTab("Info", 4483362458)

-- Status Label
local StatusLabel = MainTab:CreateLabel("Status: Initializing...")

-- AutoFarm Toggle
local AutoFarmToggle = MainTab:CreateToggle({
    Name = "AutoFarm",
    CurrentValue = true,
    Flag = "AutoFarmToggle",
    Callback = function(Value)
        getgenv().autofarm = Value
        StatusLabel:Set("Status: AutoFarm " .. (Value and "Enabled" or "Disabled"))
    end,
})

-- Rejoin / Re-run character button
MainTab:CreateButton({
    Name = "Setup Character",
    Callback = function()
        local Players = game:GetService("Players")
        local LocalPlayer = Players.LocalPlayer
        if LocalPlayer.Character then
            task.spawn(setupCharacter, LocalPlayer.Character)
            Rayfield:Notify({
                Title = "AutoFarm",
                Content = "Character setup triggered!",
                Duration = 3,
                Image = 4483362458,
            })
        else
            Rayfield:Notify({
                Title = "AutoFarm",
                Content = "No character found!",
                Duration = 3,
                Image = 4483362458,
            })
        end
    end,
})

-- Info Tab
InfoTab:CreateLabel("Admin Detection: Active")
InfoTab:CreateLabel("GUI Cleaner: Active")
InfoTab:CreateLabel("Auto-kills at Z >= 60000")
InfoTab:CreateParagraph({
    Title = "How It Works",
    Content = "This script teleports your character to the target position, applies a BodyForce to launch forward, and breaks joints when reaching Z >= 60000. It also removes unwanted GUIs and pauses if an admin joins."
})

-- =====================
-- Core Script Logic
-- =====================

getgenv().autofarm = true

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local MASS_SPAWN_DELETE = {
    "POTATO",
    "LabQuest",
    "PopUps",
    "CashGems",
    "Messages"
}

local ADMINS = {
    "w1zlm",
    "pizz4smoke",
    "thewatchcatviolation",
    "ElectrifiedSun",
    "tr1xist",
    "MrZ13596",
    "taketheldfs",
    "malfo232"
}

local function isAdmin(player)
    return table.find(ADMINS, player.Name) ~= nil
end

local function checkPlayers()
    for _, player in ipairs(Players:GetPlayers()) do
        if isAdmin(player) then
            getgenv().autofarm = false
            AutoFarmToggle:Set(false)
            StatusLabel:Set("Status: Paused (Admin Detected)")
            Rayfield:Notify({
                Title = "Admin Detected",
                Content = player.Name .. " is in the server. AutoFarm paused.",
                Duration = 5,
                Image = 4483362458,
            })
            break
        end
    end
end

local function onPlayerJoin(player)
    if isAdmin(player) then
        getgenv().autofarm = false
        AutoFarmToggle:Set(false)
        StatusLabel:Set("Status: Paused (Admin Detected)")
        Rayfield:Notify({
            Title = "Admin Joined",
            Content = player.Name .. " joined the server. AutoFarm paused.",
            Duration = 5,
            Image = 4483362458,
        })
    end
end

function setupCharacter(character)
    if not getgenv().autofarm then return end

    local root = character:WaitForChild("HumanoidRootPart")
    local targetPos = Vector3.new(112, 570, 129)
    local stuckPos = Vector3.new(101, 1366, 192)

    repeat
        root.CFrame = CFrame.new(targetPos)
        task.wait(0.1)
    until (stuckPos - root.Position).Magnitude > 100

    if root:FindFirstChildOfClass("BodyForce") then
        root:FindFirstChildOfClass("BodyForce"):Destroy()
    end

    local BodyForce = Instance.new("BodyForce")
    BodyForce.Force = Vector3.new(0, 2500, 50000)
    BodyForce.Parent = root

    StatusLabel:Set("Status: Farming...")

    while task.wait(0.5) do
        if not getgenv().autofarm then
            StatusLabel:Set("Status: Stopped")
            break
        end
        if root.Position.Z >= 60000 then
            character:BreakJoints()
            StatusLabel:Set("Status: Run Complete — Respawning")
            break
        end
    end
end

-- Init
if #Players:GetPlayers() > 1 then
    checkPlayers()
end

for _, v in ipairs(PlayerGui:GetChildren()) do
    if table.find(MASS_SPAWN_DELETE, v.Name) then
        v:Destroy()
    end
end

if LocalPlayer.Character then
    task.spawn(setupCharacter, LocalPlayer.Character)
end

Players.PlayerAdded:Connect(onPlayerJoin)
LocalPlayer.CharacterAdded:Connect(setupCharacter)
PlayerGui.ChildAdded:Connect(function(v)
    repeat task.wait() until v
    if table.find(MASS_SPAWN_DELETE, v.Name) then
        v:Destroy()
    end
end)

StatusLabel:Set("Status: AutoFarm Running")
