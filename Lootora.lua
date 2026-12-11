-- ==========================================
-- KEY SYSTEM LOADER
-- ==========================================

local API_BASE = "https://key.fortunecat.site"
local MAIN_SCRIPT_URL = "https://raw.githubusercontent.com/ntduong16042009-oss/Lootora/refs/heads/main/LootoraHub.lua"
local SAVE_FILE = "SavedKey.txt"

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local httpRequest = (syn and syn.request)
    or (http and http.request)
    or http_request
    or (fluxus and fluxus.request)
    or request

if not httpRequest then
    warn("[KeySystem] Thiết bị chưa hỗ trợ gửi yêu cầu mạng.")
    return
end

local function GetDeviceUUID()
    local ok, clientId = pcall(function()
        return RbxAnalyticsService:GetClientId()
    end)
    if ok and clientId and #clientId > 5 then
        return tostring(clientId)
    end
    local lp = Players.LocalPlayer
    return tostring(lp and lp.UserId or 0) .. "_fallback"
end

local DEVICE_UUID = GetDeviceUUID()

local function PostAPI(endpoint, payload)
    local ok, response = pcall(function()
        return httpRequest({
            Url = API_BASE .. endpoint,
            Method = "POST",
            Headers = {
                ["Content-Type"] = "application/json"
            },
            Body = HttpService:JSONEncode(payload)
        })
    end)

    if ok and response and response.Body then
        local decodeOk, data = pcall(function()
            return HttpService:JSONDecode(response.Body)
        end)
        if decodeOk and type(data) == "table" then
            return data
        end
    end
    return { success = false, message = "CONNECTION_ERROR" }
end

local function RunMainScript()
    print("[KeySystem] Đang khởi động hệ thống...")
    local ok, err = pcall(function()
        loadstring(game:HttpGet(MAIN_SCRIPT_URL))()
    end)
    if not ok then
        warn("[KeySystem] Lỗi tải dữ liệu: " .. tostring(err))
    end
end

local parentGui = (gethui and gethui()) or CoreGui
if parentGui:FindFirstChild("KeySystemUI") then
    parentGui.KeySystemUI:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "KeySystemUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = parentGui

-- Popup Loading mượt mà khi xác thực thành công và khởi động
local function ShowLoadingPopup(onComplete)
    local LoadOverlay = Instance.new("Frame")
    LoadOverlay.Name = "LoadingOverlay"
    LoadOverlay.Size = UDim2.new(1, 0, 1, 0)
    LoadOverlay.BackgroundColor3 = Color3.fromRGB(6, 9, 18)
    LoadOverlay.BackgroundTransparency = 1
    LoadOverlay.BorderSizePixel = 0
    LoadOverlay.ZIndex = 20
    LoadOverlay.Parent = ScreenGui

    TweenService:Create(
        LoadOverlay,
        TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        { BackgroundTransparency = 0.35 }
    ):Play()

    local LoadCard = Instance.new("Frame")
    LoadCard.Name = "LoadingCard"
    LoadCard.Size = UDim2.new(0, 340, 0, 156)
    LoadCard.Position = UDim2.new(0.5, -170, 0.5, -62)
    LoadCard.BackgroundColor3 = Color3.fromRGB(16, 23, 42)
    LoadCard.BackgroundTransparency = 1
    LoadCard.BorderSizePixel = 0
    LoadCard.ZIndex = 21
    LoadCard.Parent = LoadOverlay

    Instance.new("UICorner", LoadCard).CornerRadius = UDim.new(0, 8)
    local cardStroke = Instance.new("UIStroke")
    cardStroke.Color = Color3.fromRGB(92, 132, 255)
    cardStroke.Thickness = 1.5
    cardStroke.Parent = LoadCard

    TweenService:Create(
        LoadCard,
        TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
        {
            Position = UDim2.new(0.5, -170, 0.5, -78),
            BackgroundTransparency = 0
        }
    ):Play()

    -- Vòng xoay pixel/hình học mượt
    local SpinnerHolder = Instance.new("Frame")
    SpinnerHolder.Size = UDim2.new(0, 28, 0, 28)
    SpinnerHolder.Position = UDim2.new(0.5, -14, 0, 20)
    SpinnerHolder.BackgroundTransparency = 1
    SpinnerHolder.ZIndex = 22
    SpinnerHolder.Parent = LoadCard

    local SpinnerRing = Instance.new("Frame")
    SpinnerRing.Size = UDim2.new(1, 0, 1, 0)
    SpinnerRing.BackgroundColor3 = Color3.fromRGB(10, 15, 29)
    SpinnerRing.BorderSizePixel = 0
    SpinnerRing.ZIndex = 22
    SpinnerRing.Parent = SpinnerHolder
    Instance.new("UICorner", SpinnerRing).CornerRadius = UDim.new(0, 6)

    local spinStroke = Instance.new("UIStroke")
    spinStroke.Color = Color3.fromRGB(122, 168, 255)
    spinStroke.Thickness = 2
    spinStroke.Parent = SpinnerRing

    local LoadTitle = Instance.new("TextLabel")
    LoadTitle.Size = UDim2.new(1, -28, 0, 24)
    LoadTitle.Position = UDim2.new(0, 14, 0, 56)
    LoadTitle.BackgroundTransparency = 1
    LoadTitle.Text = "KEY HỢP LỆ - ĐANG TẢI..."
    LoadTitle.TextColor3 = Color3.fromRGB(238, 243, 255)
    LoadTitle.Font = Enum.Font.Arcade
    LoadTitle.TextSize = 14
    LoadTitle.ZIndex = 22
    LoadTitle.Parent = LoadCard

    local LoadSub = Instance.new("TextLabel")
    LoadSub.Size = UDim2.new(1, -28, 0, 20)
    LoadSub.Position = UDim2.new(0, 14, 0, 82)
    LoadSub.BackgroundTransparency = 1
    LoadSub.Text = "Đang đồng bộ dữ liệu phiên làm việc"
    LoadSub.TextColor3 = Color3.fromRGB(150, 168, 204)
    LoadSub.Font = Enum.Font.Code
    LoadSub.TextSize = 12
    LoadSub.ZIndex = 22
    LoadSub.Parent = LoadCard

    -- Thanh tiến trình
    local BarBg = Instance.new("Frame")
    BarBg.Size = UDim2.new(1, -36, 0, 10)
    BarBg.Position = UDim2.new(0, 18, 1, -30)
    BarBg.BackgroundColor3 = Color3.fromRGB(9, 13, 24)
    BarBg.BorderSizePixel = 0
    BarBg.ZIndex = 22
    BarBg.Parent = LoadCard
    Instance.new("UICorner", BarBg).CornerRadius = UDim.new(0, 4)

    local barStroke = Instance.new("UIStroke")
    barStroke.Color = Color3.fromRGB(45, 65, 118)
    barStroke.Thickness = 1
    barStroke.Parent = BarBg

    local BarFill = Instance.new("Frame")
    BarFill.Size = UDim2.new(0, 0, 1, 0)
    BarFill.BackgroundColor3 = Color3.fromRGB(92, 132, 255)
    BarFill.BorderSizePixel = 0
    BarFill.ZIndex = 23
    BarFill.Parent = BarBg
    Instance.new("UICorner", BarFill).CornerRadius = UDim.new(0, 4)

    local angle = 0
    local spinConn = RunService.RenderStepped:Connect(function(dt)
        angle = (angle + dt * 260) % 360
        SpinnerRing.Rotation = angle
    end)

    task.spawn(function()
        local steps = {
            { 0.35, "Đang kiểm tra trạng thái thiết bị..." },
            { 0.72, "Đang chuẩn bị tài nguyên..." },
            { 1.00, "Hoàn tất! Đang mở giao diện..." }
        }
        for _, step in ipairs(steps) do
            LoadSub.Text = step[2]
            local tw = TweenService:Create(
                BarFill,
                TweenInfo.new(0.32, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
                { Size = UDim2.new(step[1], 0, 1, 0) }
            )
            tw:Play()
            tw.Completed:Wait()
        end

        task.wait(0.2)
        if spinConn then
            spinConn:Disconnect()
        end

        local outTween = TweenService:Create(
            LoadOverlay,
            TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
            { BackgroundTransparency = 1 }
        )
        TweenService:Create(
            LoadCard,
            TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
            { BackgroundTransparency = 1, Position = UDim2.new(0.5, -170, 0.5, -66) }
        ):Play()
        outTween:Play()
        outTween.Completed:Wait()

        ScreenGui:Destroy()
        if onComplete then
            onComplete()
        end
    end)
end

local function TriggerVerifiedLaunch(keyToSave)
    if keyToSave and writefile then
        pcall(function()
            writefile(SAVE_FILE, keyToSave)
        end)
    end

    local mainFrame = ScreenGui:FindFirstChild("MainFrame")
    if mainFrame then
        local hideTween = TweenService:Create(
            mainFrame,
            TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
            {
                Size = UDim2.new(0, 340, 0, 190),
                Position = UDim2.new(0.5, -170, 0.5, -95)
            }
        )
        hideTween:Play()
        hideTween.Completed:Connect(function()
            mainFrame.Visible = false
            ShowLoadingPopup(RunMainScript)
        end)
    else
        ShowLoadingPopup(RunMainScript)
    end
end

-- 1. KIỂM TRA TỰ ĐỘNG
local deviceCheck = PostAPI("/api/device/verify", {
    device_uuid = DEVICE_UUID
})

if deviceCheck.success == true then
    ShowLoadingPopup(RunMainScript)
    return
end

if isfile and readfile and isfile(SAVE_FILE) then
    local savedKey = readfile(SAVE_FILE):gsub("%s+", "")
    if #savedKey > 0 then
        local keyCheck = PostAPI("/api/key/verify", {
            key = savedKey,
            device_uuid = DEVICE_UUID
        })
        if keyCheck.success == true then
            ShowLoadingPopup(RunMainScript)
            return
        end
    end
end

-- 2. GIAO DIỆN POPUP NHẬP KEY (PHONG CÁCH PIXEL NHẸ & ĐỒNG BỘ)
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 360, 0, 210)
MainFrame.Position = UDim2.new(0.5, -180, 0.5, -90)
MainFrame.BackgroundColor3 = Color3.fromRGB(16, 23, 42)
MainFrame.BackgroundTransparency = 1
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 8)
local UIStroke = Instance.new("UIStroke")
UIStroke.Color = Color3.fromRGB(92, 132, 255)
UIStroke.Thickness = 1.5
UIStroke.Parent = MainFrame

TweenService:Create(
    MainFrame,
    TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
    {
        Size = UDim2.new(0, 390, 0, 236),
        Position = UDim2.new(0.5, -195, 0.5, -118),
        BackgroundTransparency = 0
    }
):Play()

-- Thanh trên cùng đồng bộ
local HeaderBar = Instance.new("Frame")
HeaderBar.Size = UDim2.new(1, 0, 0, 44)
HeaderBar.BackgroundColor3 = Color3.fromRGB(22, 31, 56)
HeaderBar.BorderSizePixel = 0
HeaderBar.Parent = MainFrame
Instance.new("UICorner", HeaderBar).CornerRadius = UDim.new(0, 8)

local HeaderDivider = Instance.new("Frame")
HeaderDivider.Size = UDim2.new(1, 0, 0, 1)
HeaderDivider.Position = UDim2.new(0, 0, 1, -1)
HeaderDivider.BackgroundColor3 = Color3.fromRGB(42, 60, 108)
HeaderDivider.BorderSizePixel = 0
HeaderDivider.Parent = HeaderBar

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -54, 1, 0)
Title.Position = UDim2.new(0, 16, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "KEY SYSTEM"
Title.TextColor3 = Color3.fromRGB(240, 245, 255)
Title.Font = Enum.Font.Arcade
Title.TextSize = 15
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = HeaderBar

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 28, 0, 28)
CloseBtn.Position = UDim2.new(1, -36, 0.5, -14)
CloseBtn.BackgroundColor3 = Color3.fromRGB(34, 45, 76)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 120, 120)
CloseBtn.Font = Enum.Font.Arcade
CloseBtn.TextSize = 13
CloseBtn.AutoButtonColor = false
CloseBtn.Parent = HeaderBar
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 6)

CloseBtn.MouseEnter:Connect(function()
    TweenService:Create(CloseBtn, TweenInfo.new(0.15), { BackgroundColor3 = Color3.fromRGB(165, 45, 55) }):Play()
end)
CloseBtn.MouseLeave:Connect(function()
    TweenService:Create(CloseBtn, TweenInfo.new(0.15), { BackgroundColor3 = Color3.fromRGB(34, 45, 76) }):Play()
end)
CloseBtn.MouseButton1Click:Connect(function()
    local tw = TweenService:Create(
        MainFrame,
        TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
        { BackgroundTransparency = 1, Size = UDim2.new(0, 350, 0, 200) }
    )
    tw:Play()
    tw.Completed:Connect(function()
        ScreenGui:Destroy()
    end)
end)

-- Ô nhập Key
local KeyInput = Instance.new("TextBox")
KeyInput.Size = UDim2.new(1, -32, 0, 42)
KeyInput.Position = UDim2.new(0, 16, 0, 58)
KeyInput.BackgroundColor3 = Color3.fromRGB(10, 15, 29)
KeyInput.PlaceholderText = "Nhập Key (VD: KEY-123-456-789)..."
KeyInput.PlaceholderColor3 = Color3.fromRGB(115, 132, 168)
KeyInput.Text = ""
KeyInput.TextColor3 = Color3.fromRGB(130, 174, 255)
KeyInput.Font = Enum.Font.Code
KeyInput.TextSize = 14
KeyInput.ClearTextOnFocus = false
KeyInput.Parent = MainFrame
Instance.new("UICorner", KeyInput).CornerRadius = UDim.new(0, 6)

local inputStroke = Instance.new("UIStroke")
inputStroke.Color = Color3.fromRGB(46, 65, 114)
inputStroke.Thickness = 1
inputStroke.Parent = KeyInput

KeyInput.Focused:Connect(function()
    TweenService:Create(inputStroke, TweenInfo.new(0.18), { Color = Color3.fromRGB(115, 155, 255), Thickness = 1.5 }):Play()
end)
KeyInput.FocusLost:Connect(function()
    TweenService:Create(inputStroke, TweenInfo.new(0.18), { Color = Color3.fromRGB(46, 65, 114), Thickness = 1 }):Play()
end)

-- Dòng trạng thái
local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(1, -32, 0, 38)
StatusLabel.Position = UDim2.new(0, 16, 0, 108)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = "Bấm GET KEY để nhận liên kết."
StatusLabel.TextColor3 = Color3.fromRGB(162, 178, 212)
StatusLabel.Font = Enum.Font.Code
StatusLabel.TextSize = 12
StatusLabel.TextWrapped = true
StatusLabel.Parent = MainFrame

-- Nút GET KEY
local GetKeyBtn = Instance.new("TextButton")
GetKeyBtn.Size = UDim2.new(0.5, -22, 0, 42)
GetKeyBtn.Position = UDim2.new(0, 16, 1, -58)
GetKeyBtn.BackgroundColor3 = Color3.fromRGB(32, 45, 78)
GetKeyBtn.Text = "GET KEY"
GetKeyBtn.TextColor3 = Color3.fromRGB(235, 242, 255)
GetKeyBtn.Font = Enum.Font.Arcade
GetKeyBtn.TextSize = 13
GetKeyBtn.AutoButtonColor = false
GetKeyBtn.Parent = MainFrame
Instance.new("UICorner", GetKeyBtn).CornerRadius = UDim.new(0, 6)
local getStroke = Instance.new("UIStroke")
getStroke.Color = Color3.fromRGB(68, 94, 158)
getStroke.Thickness = 1
getStroke.Parent = GetKeyBtn

-- Nút CHECK KEY
local CheckKeyBtn = Instance.new("TextButton")
CheckKeyBtn.Size = UDim2.new(0.5, -22, 0, 42)
CheckKeyBtn.Position = UDim2.new(0.5, 6, 1, -58)
CheckKeyBtn.BackgroundColor3 = Color3.fromRGB(92, 132, 255)
CheckKeyBtn.Text = "CHECK KEY"
CheckKeyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CheckKeyBtn.Font = Enum.Font.Arcade
CheckKeyBtn.TextSize = 13
CheckKeyBtn.AutoButtonColor = false
CheckKeyBtn.Parent = MainFrame
Instance.new("UICorner", CheckKeyBtn).CornerRadius = UDim.new(0, 6)

GetKeyBtn.MouseEnter:Connect(function()
    TweenService:Create(GetKeyBtn, TweenInfo.new(0.15), { BackgroundColor3 = Color3.fromRGB(44, 62, 106) }):Play()
end)
GetKeyBtn.MouseLeave:Connect(function()
    TweenService:Create(GetKeyBtn, TweenInfo.new(0.15), { BackgroundColor3 = Color3.fromRGB(32, 45, 78) }):Play()
end)

CheckKeyBtn.MouseEnter:Connect(function()
    TweenService:Create(CheckKeyBtn, TweenInfo.new(0.15), { BackgroundColor3 = Color3.fromRGB(112, 148, 255) }):Play()
end)
CheckKeyBtn.MouseLeave:Connect(function()
    TweenService:Create(CheckKeyBtn, TweenInfo.new(0.15), { BackgroundColor3 = Color3.fromRGB(92, 132, 255) }):Play()
end)

local function SetStatus(text, color)
    StatusLabel.Text = text
    StatusLabel.TextColor3 = color
    StatusLabel.TextTransparency = 0.35
    TweenService:Create(StatusLabel, TweenInfo.new(0.18), { TextTransparency = 0 }):Play()
end

local isBusy = false

GetKeyBtn.MouseButton1Click:Connect(function()
    if isBusy then return end
    isBusy = true
    SetStatus("Đang tạo liên kết lấy key...", Color3.fromRGB(255, 212, 110))

    task.spawn(function()
        local res = PostAPI("/api/getkey/init", {
            device_uuid = DEVICE_UUID
        })

        if res.success and res.url then
            if setclipboard then
                setclipboard(res.url)
                SetStatus("Đã sao chép liên kết. Mở trình duyệt để hoàn tất.", Color3.fromRGB(72, 214, 138))
            else
                KeyInput.Text = res.url
                SetStatus("Sao chép liên kết trong ô nhập và mở bằng trình duyệt.", Color3.fromRGB(72, 214, 138))
            end
        else
            SetStatus("Lỗi hệ thống lấy key, vui lòng thử lại sau.", Color3.fromRGB(240, 98, 98))
        end
        isBusy = false
    end)
end)

CheckKeyBtn.MouseButton1Click:Connect(function()
    if isBusy then return end
    local enteredKey = KeyInput.Text:gsub("%s+", ""):upper()

    if #enteredKey < 10 then
        SetStatus("Vui lòng nhập đúng định dạng Key (KEY-XXX-XXX-XXX).", Color3.fromRGB(240, 98, 98))
        return
    end

    isBusy = true
    SetStatus("Đang xác thực Key...", Color3.fromRGB(255, 212, 110))

    task.spawn(function()
        local res = PostAPI("/api/key/verify", {
            key = enteredKey,
            device_uuid = DEVICE_UUID
        })

        if res.success == true then
            SetStatus("Xác thực thành công...", Color3.fromRGB(72, 214, 138))
            task.wait(0.25)
            TriggerVerifiedLaunch(enteredKey)
        else
            local errMap = {
                INVALID_KEY_FORMAT = "Sai định dạng Key. Vui lòng nhập KEY-XXX-XXX-XXX.",
                KEY_NOT_FOUND = "Key không tồn tại hoặc không hợp lệ.",
                KEY_EXPIRED = "Key đã hết hạn. Vui lòng bấm GET KEY để lấy key mới.",
                KEY_REVOKED = "Key này đã bị vô hiệu hóa.",
                DEVICE_MISMATCH = "Key này đã gắn với thiết bị khác."
            }
            SetStatus(errMap[res.message] or "Lỗi hệ thống lấy key, vui lòng thử lại sau.", Color3.fromRGB(240, 98, 98))
            isBusy = false
        end
    end)
end)
