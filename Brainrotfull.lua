local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local lp = Players.LocalPlayer
local keywords = {"God", "Secreto", "Mythic", "Legendary"}
local espActive, antiActive, autoStealActive, flyEnabled = false, false, false, false

-- Funções
local function activateESP()
    espActive = not espActive
    for _, obj in ipairs(workspace:GetDescendants()) do
        if espActive then
            for _, kw in ipairs(keywords) do
                if string.find(string.lower(obj.Name), string.lower(kw)) then
                    if obj:IsA("Model") or obj:IsA("Part") then
                        if not obj:FindFirstChild("ESP_Highlight") then
                            local h = Instance.new("Highlight")
                            h.Name = "ESP_Highlight"
                            h.FillColor = Color3.fromRGB(255, 0, 0)
                            h.FillTransparency = 0.2
                            h.OutlineColor = Color3.new(1,1,1)
                            h.OutlineTransparency = 0
                            h.Adornee = obj
                            h.Parent = obj
                        end
                    end
                end
            end
        else
            if obj:IsA("Model") or obj:IsA("Part") then
                local h = obj:FindFirstChild("ESP_Highlight")
                if h then h:Destroy() end
            end
        end
    end
end

local function teleportToRare()
    local char = lp.Character or lp.CharacterAdded:Wait()
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    for _, obj in ipairs(workspace:GetDescendants()) do
        for _, kw in ipairs(keywords) do
            if string.find(string.lower(obj.Name), string.lower(kw)) then
                local target = obj:IsA("Model") and obj:FindFirstChild("HumanoidRootPart") or obj
                if target and target:IsA("BasePart") then
                    hrp.CFrame = target.CFrame + Vector3.new(0, 5, 0)
                    return
                end
            end
        end
    end
end

local function activateAntiRagdoll()
    antiActive = not antiActive
    if antiActive then
        RunService.Stepped:Connect(function()
            local char = lp.Character
            if char then
                for _, part in ipairs(char:GetDescendants()) do
                    if part:IsA("BallSocketConstraint") or part:IsA("HingeConstraint") then
                        part:Destroy()
                    end
                end
                local humanoid = char:FindFirstChildOfClass("Humanoid")
                if humanoid and humanoid:GetState() == Enum.HumanoidStateType.Ragdoll then
                    humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
                end
            end
        end)
    end
end

local function toggleAutoSteal()
    autoStealActive = not autoStealActive
    if autoStealActive then
        RunService.RenderStepped:Connect(function()
            for _, p in ipairs(workspace:GetDescendants()) do
                if p:IsA("ProximityPrompt") and p.MaxActivationDistance > 0 then
                    fireproximityprompt(p)
                end
            end
        end)
    end
end

local function setSpeed()
    local char = lp.Character or lp.CharacterAdded:Wait()
    local hum = char:WaitForChild("Humanoid")
    hum.WalkSpeed = 100
end

local function activateFly()
    flyEnabled = not flyEnabled
end

-- GUI
local gui = Instance.new("ScreenGui", lp:WaitForChild("PlayerGui"))
local frame = Instance.new("Frame", gui)
frame.Size = UDim2.new(0, 200, 0, 250)
frame.Position = UDim2.new(0, 20, 0, 100)
frame.BackgroundColor3 = Color3.fromRGB(35,35,35)

local buttons = {
    {"ESP", activateESP},
    {"Teleport", teleportToRare},
    {"Anti-Ragdoll", activateAntiRagdoll},
    {"Auto Steal", toggleAutoSteal},
    {"Fly (E)", activateFly},
}
for i, btn in ipairs(buttons) do
    local b = Instance.new("TextButton", frame)
    b.Size = UDim2.new(0, 180, 0, 30)
    b.Position = UDim2.new(0, 10, 0, 10 + 40*(i-1))
    b.Text = btn[1]
    b.TextColor3 = Color3.new(1,1,1)
    b.BackgroundColor3 = Color3.fromRGB(50,50,50)
    b.MouseButton1Click:Connect(btn[2])
end

setSpeed()
UserInputService.InputBegan:Connect(function(input, gpe)
    if not gpe and input.KeyCode == Enum.KeyCode.E then
        activateFly()
    end
end)

RunService.Stepped:Connect(function()
    if flyEnabled then
        local char = lp.Character or lp.CharacterAdded:Wait()
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if hrp then
            local bg = hrp:FindFirstChildOfClass("BodyGyro") or Instance.new("BodyGyro", hrp)
            local bv = hrp:FindFirstChildOfClass("BodyVelocity") or Instance.new("BodyVelocity", hrp)
            bg.P, bg.maxTorque = 9e4, Vector3.new(9e9,9e9,9e9)
            bg.CFrame = workspace.CurrentCamera.CFrame
            bv.maxForce = Vector3.new(9e9,9e9,9e9)
            local move = Vector3.new()
            local cam = workspace.CurrentCamera.CFrame
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += cam.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= cam.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= cam.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += cam.RightVector end
            bv.Velocity = move.Unit * 60
        end
    end
end)
