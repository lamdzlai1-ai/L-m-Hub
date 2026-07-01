-- ULTIMATE GHOST MENU (TÀNG HÌNH + VÔ HẠN NHẢY + KHÔNG XUYÊN TƯỜNG + FIX CHẾT KẸT)
local Player = game.Players.LocalPlayer
local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")

-- Xóa Menu cũ nếu có
if CoreGui:FindFirstChild("GhostMenuGui") then
    CoreGui.GhostMenuGui:Destroy()
end

-- Tạo giao diện Menu
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "GhostMenuGui"
ScreenGui.Parent = CoreGui

local ToggleButton = Instance.new("TextButton")
ToggleButton.Parent = ScreenGui
ToggleButton.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
ToggleButton.Position = UDim2.new(0.05, 0, 0.4, 0)
ToggleButton.Size = UDim2.new(0, 150, 0, 50)
ToggleButton.Font = Enum.Font.SourceSansBold
ToggleButton.Text = "Ghost Menu: OFF"
ToggleButton.TextColor3 = Color3.fromRGB(255, 75, 75)
ToggleButton.TextSize = 16
ToggleButton.Active = true
ToggleButton.Draggable = true 

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 10)
UICorner.Parent = ToggleButton

local isInvisible = false
local RealChar = nil
local GhostChar = nil
local JumpConnection = nil 
local DeathConnection = nil 

local function TurnOffGhost(shouldTeleport)
    isInvisible = false
    ToggleButton.Text = "Ghost Menu: OFF"
    ToggleButton.TextColor3 = Color3.fromRGB(255, 75, 75)
    
    if JumpConnection then JumpConnection:Disconnect(); JumpConnection = nil end
    if DeathConnection then DeathConnection:Disconnect(); DeathConnection = nil end
    
    local currentPos = nil
    if GhostChar then
        if GhostChar:FindFirstChild("HumanoidRootPart") then
            currentPos = GhostChar.HumanoidRootPart.CFrame
        end
        GhostChar:Destroy()
        GhostChar = nil
    end
    
    if RealChar then
        RealChar.Parent = Workspace
        Player.Character = RealChar
        Workspace.CurrentCamera.CameraSubject = RealChar:FindFirstChild("Humanoid")
        
        if shouldTeleport and currentPos and RealChar:FindFirstChild("HumanoidRootPart") then
            RealChar.HumanoidRootPart.CFrame = currentPos
        else
            Player:LoadCharacter()
        end
    else
        Player:LoadCharacter()
    end
end

local function ToggleInvisibility()
    if not isInvisible then
        RealChar = Player.Character
        if not RealChar or not RealChar:FindFirstChild("HumanoidRootPart") or not RealChar:FindFirstChild("Humanoid") then return end
        
        isInvisible = true
        ToggleButton.Text = "Ghost Menu: ON"
        ToggleButton.TextColor3 = Color3.fromRGB(75, 255, 75)
        
        -- BƯỚC 1: TẠO BÓNG MA (GIỮ NGUYÊN VA CHẠM ĐỂ CHẠM TƯỜNG)
        RealChar.Archivable = true
        GhostChar = RealChar:Clone()
        RealChar.Archivable = false
        
        for _, v in pairs(GhostChar:GetDescendants()) do
            if v:IsA("BasePart") then
                if v.Name ~= "HumanoidRootPart" then
                    v.Material = Enum.Material.ForceField
                    v.Color = Color3.fromRGB(100, 200, 255)
                    v.Transparency = 0.3
                else
                    v.Transparency = 1
                end
                -- BẬT VA CHẠM: Để bóng ma va chạm bình thường với mọi khối, mọi bức tường
                v.CanCollide = true 
            elseif v:IsA("Decal") then
                v.Transparency = 0.5
            end
        end
        
        -- Mờ vũ khí khi lấy ra
        GhostChar.ChildAdded:Connect(function(child)
            if child:IsA("Tool") then
                for _, v in pairs(child:GetDescendants()) do
                    if v:IsA("BasePart") then
                        v.Material = Enum.Material.ForceField
                        v.Color = Color3.fromRGB(100, 200, 255)
                        v.Transparency = 0.3
                        v.CanCollide = true
                    end
                end
            end
        end)

        -- BƯỚC 2: THEO DÕI SỰ KIỆN CHẾT
        local realHumanoid = RealChar:FindFirstChild("Humanoid")
        local ghostHumanoid = GhostChar:FindFirstChild("Humanoid")
        
        local function onDeath()
            if isInvisible then TurnOffGhost(false) end
        end
        
        if realHumanoid then DeathConnection = realHumanoid.Died:Connect(onDeath) end
        if ghostHumanoid then ghostHumanoid.Died:Connect(onDeath) end

        -- BƯỚC 3: GIẤU XÁC THẬT KHỎI SERVER
        RealChar.Parent = Lighting
        
        -- BƯỚC 4: ĐƯA BÓNG MA VÀO ĐIỀU KHIỂN
        GhostChar.Parent = Workspace
        Player.Character = GhostChar 
        Workspace.CurrentCamera.CameraSubject = ghostHumanoid
        
        if ghostHumanoid then
            ghostHumanoid.WalkSpeed = 35 -- Tốc độ chạy nhanh 35
        end

        -- BƯỚC 5: CHỨC NĂNG VÔ HẠN NHẢY
        JumpConnection = UserInputService.JumpRequest:Connect(function()
            if isInvisible and GhostChar and ghostHumanoid then
                ghostHumanoid:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end)
        
    else
        TurnOffGhost(true)
    end
end

ToggleButton.MouseButton1Click:Connect(ToggleInvisibility)
