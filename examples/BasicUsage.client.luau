
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local AnimationController = require(
    ReplicatedStorage:WaitForChild("AnimationController")
)

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local animator = humanoid:WaitForChild("Animator")

local controller = AnimationController.new(animator)

-- Replace these IDs with your own published animations.
controller:Load("AnimationA", 123456789)
controller:Load("AnimationB", 987654321)

local connection = UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end

    if input.KeyCode == Enum.KeyCode.Q then
        controller:Play("AnimationA", 0.2, 1)

    elseif input.KeyCode == Enum.KeyCode.E then
        controller:Play("AnimationB", 0.2, 1)

    elseif input.KeyCode == Enum.KeyCode.R then
        controller:Stop(0.2)
    end
end)

script.Destroying:Connect(function()
    connection:Disconnect()
    controller:Destroy()
end)
