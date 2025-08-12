-- swinging.client.lua

local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")

local swinging = false
local rope = nil
local attachment0 = nil
local attachment1 = nil
local heartbeatConnection = nil

local function createRope(targetPosition)
    local rootPart = character:FindFirstChild("HumanoidRootPart")
    if not rootPart then return end

    attachment0 = Instance.new("Attachment")
    attachment0.Parent = rootPart

    attachment1 = Instance.new("Attachment")
    attachment1.Position = targetPosition
    attachment1.Parent = workspace.Terrain

    rope = Instance.new("RopeConstraint")
    rope.Attachment0 = attachment0
    rope.Attachment1 = attachment1
    rope.Length = (rootPart.Position - targetPosition).Magnitude
    rope.Visible = true
    rope.Color = BrickColor.new("White")
    rope.Thickness = 0.1
    rope.Parent = workspace

    heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
        local rootPart = character:FindFirstChild("HumanoidRootPart")
        if not rootPart then return end

        local moveDirection = humanoid.MoveDirection
        if moveDirection.Magnitude > 0 then
            -- Apply a force based on player input to allow for swing control
            local force = moveDirection * 200 
            rootPart.AssemblyLinearVelocity += force * dt
        end
    end)
end

local function removeRope()
    if heartbeatConnection then
        heartbeatConnection:Disconnect()
        heartbeatConnection = nil
    end

    local rootPart = character:FindFirstChild("HumanoidRootPart")
    if rootPart then
        local velocity = rootPart.AssemblyLinearVelocity
        local boost = Vector3.new(velocity.X, 0, velocity.Z).Unit * 50 + Vector3.new(0, 20, 0)
        rootPart.AssemblyLinearVelocity += boost
    end
    if rope then
        rope:Destroy()
        rope = nil
    end
    if attachment0 then
        attachment0:Destroy()
        attachment0 = nil
    end
    if attachment1 then
        attachment1:Destroy()
        attachment1 = nil
    end
end

local function onInputBegan(input, gameProcessed)
    if gameProcessed then return end

    if input.KeyCode == Enum.KeyCode.Q or input.KeyCode == Enum.KeyCode.E then
        if not swinging then
            local mouseRay = player:GetMouse().UnitRay
            local raycastParams = RaycastParams.new()
            raycastParams.FilterDescendantsInstances = {character}
            raycastParams.FilterType = Enum.RaycastFilterType.Blacklist
            local raycastResult = workspace:Raycast(mouseRay.Origin, mouseRay.Direction * 1000, raycastParams)

            if raycastResult and CollectionService:HasTag(raycastResult.Instance, "Swingable") then
                swinging = true
                createRope(raycastResult.Position)
            end
        end
    end
end

local function onInputEnded(input)
    if input.KeyCode == Enum.KeyCode.Q or input.KeyCode == Enum.KeyCode.E then
        if swinging then
            swinging = false
            removeRope()
        end
    end
end

UserInputService.InputBegan:Connect(onInputBegan)
UserInputService.InputEnded:Connect(onInputEnded)
