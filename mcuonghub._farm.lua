-- [[ MENU HACK GROW A GARDEN BY MCUONGHUB ]] --
local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

-- Xóa Menu cũ nếu có để tránh trùng lặp khi chạy lại
if CoreGui:FindFirstChild("McuongHubGarden") then
    CoreGui.McuongHubGarden:Destroy()
end

-- Tạo Giao diện (UI Frame)
local ScreenGui = Instance.new("ScreenGui", CoreGui)
ScreenGui.Name = "McuongHubGarden"

local MainFrame = Instance.new("Frame", ScreenGui)
MainFrame.Size = UDim2.new(0, 240, 0, 210)
MainFrame.Position = UDim2.new(0, 30, 0, 100)
MainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
MainFrame.BorderColor3 = Color3.fromRGB(0, 255, 0)
MainFrame.BorderSizePixel = 2
MainFrame.Active = true
MainFrame.Draggable = true -- Bạn có thể kéo menu này di chuyển quanh màn hình

local Title = Instance.new("TextLabel", MainFrame)
Title.Size = UDim2.new(1, 0, 0, 35)
Title.Text = "⚡ mcuonghub ⚡"
Title.TextSize = 16
Title.Font = Enum.Font.Code
Title.TextColor3 = Color3.fromRGB(0, 255, 0)
Title.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
Title.BorderColor3 = Color3.fromRGB(0, 255, 0)

-- Biến trạng thái bật/tắt hack
local _G = _G or {}
_G.isGodMode = false
_G.isAutoHarvest = false

-- Hàm hỗ trợ tạo nút bấm nhanh (Neon Style)
local function createButton(text, yPos, callback)
    local Btn = Instance.new("TextButton", MainFrame)
    Btn.Size = UDim2.new(1, -20, 0, 32)
    Btn.Position = UDim2.new(0, 10, 0, yPos)
    Btn.Text = text
    Btn.Font = Enum.Font.SourceSansBold
    Btn.TextSize = 14
    Btn.TextColor3 = Color3.fromRGB(0, 255, 0)
    Btn.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    Btn.BorderColor3 = Color3.fromRGB(0, 255, 0)
    
    Btn.MouseButton1Click:Connect(callback)
    return Btn
end

--- ==================== CÁC CHỨC NĂNG HACK ==================== ---

-- 1. Nút cộng điểm (Thử nghiệm tăng Stats)
createButton("➕ Thêm +1000 Điểm", 50, function()
    local leaderstats = LocalPlayer:FindFirstChild("leaderstats")
    if leaderstats then
        local score = leaderstats:FindFirstChild("Score") or leaderstats:FindFirstChild("Coins") or leaderstats:FindFirstChild("Money")
        if score then 
            score.Value = score.Value + 1000 
        else
            print("Không tìm thấy giá trị điểm số phù hợp trong leaderstats!")
        end
    else
        print("Không tìm thấy thư mục leaderstats!")
    end
end)

-- 2. Nút Bật/Tắt Bất tử nước (Khóa nước 100%)
local godBtn
godBtn = createButton("🛡️ Bất Tử Nước: OFF", 100, function()
    _G.isGodMode = not _G.isGodMode
    if _G.isGodMode then
        godBtn.Text = "🛡️ Bất Tử Nước: ON"
        godBtn.BackgroundColor3 = Color3.fromRGB(0, 100, 0)
    else
        godBtn.Text = "🛡️ Bất Tử Nước: OFF"
        godBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    end
end)

-- 3. Nút Bật/Tắt Auto Thu Hoạch & Trồng Cây
local autoBtn
autoBtn = createButton("🤖 Auto Thu Hoạch: OFF", 150, function()
    _G.isAutoHarvest = not _G.isAutoHarvest
    if _G.isAutoHarvest then
        autoBtn.Text = "🤖 Auto Thu Hoạch: ON"
        autoBtn.BackgroundColor3 = Color3.fromRGB(0, 100, 0)
    else
        autoBtn.Text = "🤖 Auto Thu Hoạch: OFF"
        autoBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    end
end)

--- ==================== VÒNG LẶP THỰC THI (LOOP) ==================== ---
task.spawn(function()
    while task.wait(1) do
        -- Kiểm tra xem người dùng có tắt Menu chưa, nếu xóa menu thì dừng vòng lặp
        if not ScreenGui or not ScreenGui.Parent then break end
        
        -- Quét toàn bộ mô hình đất trong khu vườn (Tùy biến cấu trúc theo game Grow a Garden)
        local Garden = workspace:FindFirstChild("Plots") or workspace:FindFirstChild("Garden") or workspace:FindFirstChild("PlayerPlots")
        
        if Garden then
            for _, plot in pairs(Garden:GetChildren()) do
                -- Tính năng khóa nước 100%
                if _G.isGodMode and plot:FindFirstChild("Water") then
                    pcall(function() plot.Water.Value = 100 end)
                end
                
                -- Tính năng tự động thu hoạch cây chín
                if _G.isAutoHarvest then
                    local stage = plot:FindFirstChild("Stage") or plot:FindFirstChild("Growth")
                    -- Nếu cây đạt cấp tối đa (ví dụ là 4 hoặc chín) thì kích hoạt thu hoạch
                    if stage and (stage.Value == 4 or stage.Value == "Ripe") then
                        local harvestRemote = game:GetService("ReplicatedStorage"):FindFirstChild("Harvest") or plot:FindFirstChild("HarvestEvent")
                        if harvestRemote and harvestRemote:IsA("RemoteEvent") then
                            harvestRemote:FireServer(plot)
                        end
                    end
                end
            end
        end
    end
end)
