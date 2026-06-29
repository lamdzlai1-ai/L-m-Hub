-- Xóa Menu cũ để tránh trùng lặp
if game.CoreGui:FindFirstChild("LamHub") then
    game.CoreGui.LamHub:Destroy()
end

-- Khởi tạo ScreenGui
local LamHub = Instance.new("ScreenGui")
LamHub.Name = "LamHub"
LamHub.Parent = game.CoreGui
LamHub.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

-- Thư viện hỗ trợ kéo thả (Draggable) mượt mà cho cả PC và Điện thoại
local function makeDraggable(frame, dragHandle)
    local UserInputService = game:GetService("UserInputService")
    local handle = dragHandle or frame
    local dragging, dragInput, dragStart, startPos

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    handle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

-- ==========================================
-- GIAO DIỆN CHÍNH (MENU RỘNG & ĐẸP)
-- ==========================================
local MainFrame = Instance.new("Frame")
local FrameCorner = Instance.new("UICorner")
local FrameStroke = Instance.new("UIStroke")
local Title = Instance.new("TextLabel")
local TitleCorner = Instance.new("UICorner")
local Container = Instance.new("ScrollingFrame")
local UIListLayout = Instance.new("UIListLayout")

MainFrame.Name = "MainFrame"
MainFrame.Parent = LamHub
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 26) -- Màu tối Cyberpunk
MainFrame.Position = UDim2.new(0.3, 0, 0.25, 0)
MainFrame.Size = UDim2.new(0, 580, 0, 430) -- Menu rộng rãi
MainFrame.Active = true
makeDraggable(MainFrame)

FrameCorner.CornerRadius = UDim.new(0, 12)
FrameCorner.Parent = MainFrame

-- Viền Neon phát sáng của Menu
FrameStroke.Parent = MainFrame
FrameStroke.Thickness = 2.5
FrameStroke.Color = Color3.fromRGB(0, 255, 204) -- Màu xanh Neon hiện đại
FrameStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

Title.Name = "Title"
Title.Parent = MainFrame
Title.BackgroundColor3 = Color3.fromRGB(28, 28, 36)
Title.Size = UDim2.new(1, 0, 0, 50)
Title.Font = Enum.Font.FredokaOne -- Font chữ dày hiện đại
Title.Text = "⚡ LÂM HUB ⚡"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextSize = 24

TitleCorner.CornerRadius = UDim.new(0, 12)
TitleCorner.Parent = Title

Container.Name = "Container"
Container.Parent = MainFrame
Container.BackgroundTransparency = 1
Container.Position = UDim2.new(0, 15, 0, 60)
Container.Size = UDim2.new(1, -30, 1, -75)
Container.CanvasSize = UDim2.new(0, 0, 0, 950)
Container.ScrollBarThickness = 4
Container.ScrollBarImageColor3 = Color3.fromRGB(0, 255, 204)

UIListLayout.Parent = Container
UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
UIListLayout.Padding = UDim.new(0, 10)

-- ==========================================
-- NÚT ẨN HÌNH TRÒN CÓ THỂ DI CHUYỂN (DRAGGABLE TOGGLE)
-- ==========================================
local ToggleButton = Instance.new("ImageButton")
local UICorner_Toggle = Instance.new("UICorner")
local ToggleStroke = Instance.new("UIStroke")

ToggleButton.Name = "ToggleButton"
ToggleButton.Parent = LamHub
ToggleButton.BackgroundColor3 = Color3.fromRGB(20, 20, 26)
ToggleButton.Position = UDim2.new(0.05, 0, 0.15, 0)
ToggleButton.Size = UDim2.new(0, 55, 0, 55) 
ToggleButton.Image = "rbxassetid://10614087130" -- Icon Cyber cực chất
ToggleButton.ImageColor3 = Color3.fromRGB(0, 255, 204)

UICorner_Toggle.CornerRadius = UDim.new(1, 0) -- Biến nút thành hình tròn hoàn toàn
UICorner_Toggle.Parent = ToggleButton

ToggleStroke.Parent = ToggleButton
ToggleStroke.Thickness = 2
ToggleStroke.Color = Color3.fromRGB(0, 255, 204)

makeDraggable(ToggleButton) -- Cho phép cầm nút tròn kéo đi khắp màn hình

ToggleButton.MouseButton1Click:Connect(function()
    MainFrame.Visible = not MainFrame.Visible
end)

-- ==========================================
-- BIẾN HỆ THỐNG & HÀM ĐA DỤNG (THIẾT KẾ ĐẸP)
-- ==========================================
local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local speedValue = 16
local noclip = false
local godmode = false
local invisible = false
local espEnabled = false
local savedPositions = {nil, nil, nil, nil}
local originalParts = {}

player.CharacterAdded:Connect(function(char) character = char table.clear(originalParts) end)

local function createButton(text, callback)
    local btn = Instance.new("TextButton")
    local btnCorner = Instance.new("UICorner")
    local btnStroke = Instance.new("UIStroke")
    
    btn.Size = UDim2.new(1, 0, 0, 40)
    btn.BackgroundColor3 = Color3.fromRGB(32, 32, 42)
    btn.Font = Enum.Font.SourceSansBold
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(240, 240, 240)
    btn.TextSize = 16
    btn.Parent = Container
    
    btnCorner.CornerRadius = UDim.new(0, 8)
    btnCorner.Parent = btn
    
    btnStroke.Thickness = 1
    btnStroke.Color = Color3.fromRGB(50, 50, 65)
    btnStroke.Parent = btn

    btn.MouseEnter:Connect(function() btn.BackgroundColor3 = Color3.fromRGB(40, 40, 55) btnStroke.Color = Color3.fromRGB(0, 255, 204) end)
    btn.MouseLeave:Connect(function() btn.BackgroundColor3 = Color3.fromRGB(32, 32, 42) btnStroke.Color = Color3.fromRGB(50, 50, 65) end)

    btn.MouseButton1Click:Connect(function() pcall(callback) end)
    return btn
end

local function createTextBox(placeholder, callback)
    local box = Instance.new("TextBox")
    local boxCorner = Instance.new("UICorner")
    local boxStroke = Instance.new("UIStroke")
    
    box.Size = UDim2.new(1, 0, 0, 40)
    box.BackgroundColor3 = Color3.fromRGB(26, 26, 34)
    box.Font = Enum.Font.SourceSansItalic
    box.PlaceholderText = placeholder
    box.Text = ""
    box.TextColor3 = Color3.fromRGB(255, 255, 255)
    box.TextSize = 16
    box.Parent = Container
    
    boxCorner.CornerRadius = UDim.new(0, 8)
    boxCorner.Parent = box
    
    boxStroke.Thickness = 1
    boxStroke.Color = Color3.fromRGB(50, 50, 65)
    boxStroke.Parent = box
    
    box.FocusLost:Connect(function(enterPressed)
        if enterPressed then pcall(callback, box.Text) end
    end)
end

-- ==========================================
-- HỆ THỐNG TỰ ĐỘNG BẬT (ANTI-BAN, AFK, NHẢY)
-- ==========================================
pcall(function()
    local g = getrawmetatable(game)
    if g and setreadonly then
        setreadonly(g, false)
        local old = g.__namecall
        g.__namecall = newcclosure(function(self, ...)
            local method = getnamecallmethod()
            if method == "Kick" or method == "kick" then return nil end
            return old(self, ...)
        end)
    end
end)

pcall(function()
    local vu = game:GetService("VirtualUser")
    player.Idled:Connect(function()
        vu:Button2Down(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
        task.wait(1)
        vu:Button2Up(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
    end)
end)

game:GetService("UserInputService").JumpRequest:Connect(function()
    if character and character:FindFirstChildOfClass("Humanoid") then
        character:FindFirstChildOfClass("Humanoid"):ChangeState("Jumping")
    end
end)

-- ==========================================
-- CÁC CHỨC NĂNG CHÍNH TRÊN MENU
-- ==========================================

-- 1. Chạy nhanh chỉnh tốc độ
createTextBox("Nhập tốc độ chạy mong muốn (Ví dụ: 60)...", function(val)
    local num = tonumber(val)
    if num then speedValue = num end
end)

game:GetService("RunService").Heartbeat:Connect(function()
    if character and character:FindFirstChild("Humanoid") then
        character.Humanoid.WalkSpeed = speedValue
    end
end)

-- 2. Tàng hình bật tắt (Toggle)
createButton("Bật / Tắt Tàng Hình", function()
    invisible = not invisible
    if character then
        for _, part in pairs(character:GetDescendants()) do
            if part:IsA("BasePart") or part:IsA("Decal") then
                if invisible then
                    if not originalParts[part] then originalParts[part] = part.Transparency end
                    part.Transparency = 1
                else
                    part.Transparency = originalParts[part] or 0
                end
            end
        end
    end
end)

-- 3. Xuyên tường (Noclip)
createButton("Bật / Tắt Xuyên Tường (Noclip)", function()
    noclip = not noclip
end)

game:GetService("RunService").Stepped:Connect(function()
    if noclip and character then
        for _, part in pairs(character:GetDescendants()) do
            if part:IsA("BasePart") then part.CanCollide = false end
        end
    end
end)

-- 4. Godmode
createButton("Kích hoạt Godmode (Bất Tử)", function()
    godmode = true
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        humanoid.MaxHealth = math.huge
        humanoid.Health = math.huge
        humanoid.HealthChanged:Connect(function()
            if godmode then humanoid.Health = math.huge end
        end)
    end
end)

-- 5. ESP Hiện Tên Người Chơi Khác
createButton("Bật / Tắt ESP Hiện Tên", function()
    espEnabled = not espEnabled
    if not espEnabled then
        for _, v in pairs(game.Players:GetPlayers()) do
            if v.Character and v.Character:FindFirstChild("Head") and v.Character.Head:FindFirstChild("ESPTag") then
                v.Character.Head.ESPTag:Destroy()
            end
        end
    end
end)

game:GetService("RunService").RenderStepped:Connect(function()
    if espEnabled then
        for _, v in pairs(game.Players:GetPlayers()) do
            if v ~= player and v.Character and v.Character:FindFirstChild("Head") then
                if not v.Character.Head:FindFirstChild("ESPTag") then
                    local billboard = Instance.new("BillboardGui", v.Character.Head)
                    billboard.Name = "ESPTag"
                    billboard.Size = UDim2.new(0, 200, 0, 50)
                    billboard.AlwaysOnTop = true
                    billboard.ExtentsOffset = Vector3.new(0, 3, 0)
                    
                    local label = Instance.new("TextLabel", billboard)
                    label.Size = UDim2.new(1, 0, 1, 0)
                    label.BackgroundTransparency = 1
                    label.Text = v.Name .. " [" .. math.round((player.Character.Head.Position - v.Character.Head.Position).Magnitude) .. "m]"
                    label.TextColor3 = Color3.fromRGB(0, 255, 204)
                    label.Font = Enum.Font.SourceSansBold
                    label.TextSize = 14
                else
                    v.Character.Head.ESPTag.TextLabel.Text = v.Name .. " [" .. math.round((player.Character.Head.Position - v.Character.Head.Position).Magnitude) .. "m]"
                end
            end
        end
    end
end)

-- 6. Hệ thống Lưu vị trí và Dịch chuyển (4 vị trí)
for i = 1, 4 do
    createButton("💾 Lưu vị trí hiện tại [Vị trí " .. i .. "]", function()
        if character and character:FindFirstChild("HumanoidRootPart") then
            savedPositions[i] = character.HumanoidRootPart.CFrame
            game:GetService("StarterGui"):SetCore("SendNotification", {Title = "Lâm Hub", Text = "Đã lưu vị trí " .. i})
        end
    end)
    
    createButton("🌀 Dịch chuyển ngay tới -> Vị trí " .. i, function()
        if savedPositions[i] and character and character:FindFirstChild("HumanoidRootPart") then
            character.HumanoidRootPart.CFrame = savedPositions[i]
        else
            game:GetService("StarterGui"):SetCore("SendNotification", {Title = "Lâm Hub", Text = "Vị trí " .. i .. " trống!"})
        end
    end)
end

-- Thông báo khi chạy thành công
game:GetService("StarterGui"):SetCore("SendNotification", {
    Title = "Lâm Hub",
    Text = "Menu Đẹp Đã Tải Thành Công! Chúc Lâm chơi game vui vẻ.",
    Duration = 5
})
