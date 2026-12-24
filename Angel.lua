-- c:\Users\capyb\mm2\mm2.lua
-- angel; hello kitty edition | MM2

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local Stats = game:GetService("Stats")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

local Unloaded = false
local Connections = {}
local WorldESPObjects = {}
local WorldHighlights = {}

local MAX_ESP_DISTANCE = 500

local function TrackConn(conn)
    table.insert(Connections, conn)
    return conn
end

local function DecodeBase64(data)
    if crypt and crypt.base64decode then
        return crypt.base64decode(data)
    elseif syn and syn.crypt and syn.crypt.base64 and syn.crypt.base64.decode then
        return syn.crypt.base64.decode(data)
    end
    local b = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    data = data:gsub("[^" .. b .. "=]", "")
    return (data:gsub(".", function(x)
        if x == "=" then return "" end
        local r, f = "", (b:find(x) - 1)
        for i = 6, 1, -1 do r = r .. (f % 2^i - f % 2^(i - 1) > 0 and "1" or "0") end
        return r
    end):gsub("%d%d%d?%d?%d?%d?%d?%d?", function(x)
        if #x ~= 8 then return "" end
        local c = 0
        for i = 1, 8 do c = c + (x:sub(i, i) == "1" and 2^(8 - i) or 0) end
        return string.char(c)
    end))
end

local function GetGuiParent()
    if gethui then
        return gethui()
    end
    local ok, cg = pcall(function()
        return CoreGui
    end)
    if ok and cg then
        return cg
    end
    return LocalPlayer:WaitForChild("PlayerGui")
end

-- ==========================================
-- ANGEL HELLO KITTY PINK UI ENGINE (610x485)
-- ==========================================
local Library = {
    Toggles = {},
    Options = {},
    Toggled = true,
    Unloaded = false,
    FontColor = Color3.fromRGB(20, 10, 18),
    MutedColor = Color3.fromRGB(68, 28, 56),
    MainColor = Color3.fromRGB(238, 166, 218),
    BackgroundColor = Color3.fromRGB(224, 128, 196),
    SidebarColor = Color3.fromRGB(224, 128, 196),
    ControlColor = Color3.fromRGB(246, 200, 234),
    AccentColor = Color3.fromRGB(214, 58, 142),
    OutlineColor = Color3.fromRGB(178, 72, 146),
    RiskColor = Color3.fromRGB(165, 18, 75),
    _unloadCallbacks = {},
    _activePopup = nil,
}
local Toggles = Library.Toggles
local Options = Library.Options

local UIScreen = Instance.new("ScreenGui")
UIScreen.Name = "AngelHelloKittyUI"
UIScreen.IgnoreGuiInset = true
UIScreen.ResetOnSpawn = false
UIScreen.DisplayOrder = 100
UIScreen.Parent = GetGuiParent()
Library.ScreenGui = UIScreen

-- Watermark (top-left Hello Kitty pill)
local WatermarkFrame = Instance.new("Frame")
WatermarkFrame.Name = "AngelWatermark"
WatermarkFrame.Size = UDim2.new(0, 210, 0, 22)
WatermarkFrame.Position = UDim2.new(0, 12, 0, 10)
WatermarkFrame.BackgroundColor3 = Library.BackgroundColor
WatermarkFrame.BorderSizePixel = 0
WatermarkFrame.Parent = UIScreen
Instance.new("UICorner", WatermarkFrame).CornerRadius = UDim.new(0, 6)
local wmStroke = Instance.new("UIStroke", WatermarkFrame)
wmStroke.Color = Library.AccentColor
wmStroke.Thickness = 1

local WatermarkLbl = Instance.new("TextLabel")
WatermarkLbl.Size = UDim2.new(1, -14, 1, 0)
WatermarkLbl.Position = UDim2.new(0, 7, 0, 0)
WatermarkLbl.BackgroundTransparency = 1
WatermarkLbl.Font = Enum.Font.GothamMedium
WatermarkLbl.TextSize = 11
WatermarkLbl.TextColor3 = Library.FontColor
WatermarkLbl.Text = "angel; | 60 fps | 0 ms"
WatermarkLbl.Parent = WatermarkFrame

function Library:SetWatermark(txt)
    WatermarkLbl.Text = tostring(txt):gsub("Angel", "angel;")
    WatermarkFrame.Size = UDim2.new(0, math.max(170, WatermarkLbl.TextBounds.X + 20), 0, 22)
end

function Library:SetWatermarkVisibility(v)
    WatermarkFrame.Visible = v
end

-- Notifications (top-right stack)
local NotifyHolder = Instance.new("Frame")
NotifyHolder.Size = UDim2.new(0, 270, 0, 260)
NotifyHolder.Position = UDim2.new(1, -284, 0, 14)
NotifyHolder.BackgroundTransparency = 1
NotifyHolder.Parent = UIScreen
local nLayout = Instance.new("UIListLayout", NotifyHolder)
nLayout.Padding = UDim.new(0, 5)
nLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right

function Library:Notify(msg, dur)
    if Unloaded then return end
    local card = Instance.new("Frame")
    card.Size = UDim2.new(0, 260, 0, 28)
    card.BackgroundColor3 = Library.MainColor
    card.BorderSizePixel = 0
    card.Parent = NotifyHolder
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 6)
    local st = Instance.new("UIStroke", card)
    st.Color = Library.AccentColor
    st.Thickness = 1

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -14, 1, 0)
    lbl.Position = UDim2.new(0, 8, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 11
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextTruncate = Enum.TextTruncate.AtEnd
    lbl.TextColor3 = Library.FontColor
    lbl.Text = tostring(msg)
    lbl.Parent = card

    task.delay(dur or 3, function()
        if card and card.Parent then card:Destroy() end
    end)
end

function Library:OnUnload(fn)
    table.insert(self._unloadCallbacks, fn)
end

function Library:Unload()
    for _, fn in ipairs(self._unloadCallbacks) do
        pcall(fn)
    end
    if UIScreen then UIScreen:Destroy() end
    self.Unloaded = true
end

local function CloseActivePopup()
    if Library._activePopup then
        Library._activePopup:Destroy()
        Library._activePopup = nil
    end
end

local function AttachColorPicker(parentRow, flag, cfg)
    local swatch
    local state = {
        Value = cfg.Default or Library.AccentColor,
        _cbs = {},
    }
    function state:OnChanged(fn) table.insert(self._cbs, fn) end
    function state:SetValueRGB(col)
        self.Value = col
        swatch.BackgroundColor3 = col
        for _, fn in ipairs(self._cbs) do pcall(fn, col) end
    end
    Options[flag] = state

    swatch = Instance.new("TextButton")
    swatch.Size = UDim2.new(0, 18, 0, 11)
    swatch.Position = UDim2.new(1, -22, 0.5, -5)
    swatch.BackgroundColor3 = state.Value
    swatch.Text = ""
    swatch.AutoButtonColor = false
    swatch.Parent = parentRow
    Instance.new("UICorner", swatch).CornerRadius = UDim.new(0, 3)
    local swStroke = Instance.new("UIStroke", swatch)
    swStroke.Color = Library.OutlineColor
    swStroke.Thickness = 1

    swatch.MouseButton1Click:Connect(function()
        CloseActivePopup()
        local pop = Instance.new("Frame")
        pop.Size = UDim2.new(0, 178, 0, 142)
        local ap = swatch.AbsolutePosition
        pop.Position = UDim2.fromOffset(math.clamp(ap.X - 150, 10, 1200), math.clamp(ap.Y + 16, 10, 800))
        pop.BackgroundColor3 = Library.MainColor
        pop.ZIndex = 60
        pop.Parent = UIScreen
        Instance.new("UICorner", pop).CornerRadius = UDim.new(0, 6)
        local ps = Instance.new("UIStroke", pop)
        ps.Color = Library.AccentColor
        ps.Thickness = 1
        Library._activePopup = pop

        local h, s, v = Color3.toHSV(state.Value)
        local svBox = Instance.new("TextButton")
        svBox.Size = UDim2.new(0, 130, 0, 96)
        svBox.Position = UDim2.new(0, 8, 0, 8)
        svBox.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
        svBox.Text = ""
        svBox.AutoButtonColor = false
        svBox.ZIndex = 61
        svBox.Parent = pop
        local gradW = Instance.new("UIGradient", svBox)
        gradW.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromHSV(h, 1, 1))

        local darkOverlay = Instance.new("Frame")
        darkOverlay.Size = UDim2.fromScale(1, 1)
        darkOverlay.BackgroundColor3 = Color3.new(0, 0, 0)
        darkOverlay.ZIndex = 62
        darkOverlay.Parent = svBox
        local gradB = Instance.new("UIGradient", darkOverlay)
        gradB.Rotation = 90
        gradB.Transparency = NumberSequence.new(1, 0)

        local hueBar = Instance.new("TextButton")
        hueBar.Size = UDim2.new(0, 16, 0, 96)
        hueBar.Position = UDim2.new(0, 146, 0, 8)
        hueBar.BackgroundColor3 = Color3.new(1, 1, 1)
        hueBar.Text = ""
        hueBar.AutoButtonColor = false
        hueBar.ZIndex = 61
        hueBar.Parent = pop
        local hGrad = Instance.new("UIGradient", hueBar)
        hGrad.Rotation = 90
        hGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
            ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
            ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 255, 255)),
            ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
            ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0)),
        })

        local closeP = Instance.new("TextButton")
        closeP.Size = UDim2.new(1, -16, 0, 22)
        closeP.Position = UDim2.new(0, 8, 0, 112)
        closeP.BackgroundColor3 = Library.BackgroundColor
        closeP.Font = Enum.Font.GothamMedium
        closeP.TextSize = 11
        closeP.TextColor3 = Library.FontColor
        closeP.Text = "done"
        closeP.ZIndex = 61
        closeP.Parent = pop
        Instance.new("UICorner", closeP).CornerRadius = UDim.new(0, 4)
        closeP.MouseButton1Click:Connect(CloseActivePopup)

        local function applyHSV()
            svBox.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
            gradW.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromHSV(h, 1, 1))
            state:SetValueRGB(Color3.fromHSV(h, s, v))
        end

        local dragSV, dragH = false, false
        svBox.InputBegan:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                dragSV = true
            end
        end)
        hueBar.InputBegan:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                dragH = true
            end
        end)
        local c1 = UserInputService.InputChanged:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then
                if dragSV and svBox.Parent then
                    s = math.clamp((inp.Position.X - svBox.AbsolutePosition.X) / svBox.AbsoluteSize.X, 0, 1)
                    v = 1 - math.clamp((inp.Position.Y - svBox.AbsolutePosition.Y) / svBox.AbsoluteSize.Y, 0, 1)
                    applyHSV()
                elseif dragH and hueBar.Parent then
                    h = math.clamp((inp.Position.Y - hueBar.AbsolutePosition.Y) / hueBar.AbsoluteSize.Y, 0, 1)
                    applyHSV()
                end
            end
        end)
        local c2 = UserInputService.InputEnded:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                dragSV, dragH = false, false
            end
        end)
        pop.AncestryChanged:Connect(function(_, p)
            if not p then c1:Disconnect() c2:Disconnect() end
        end)
    end)

    return state
end

local function AttachKeyPicker(parentRow, flag, cfg, toggleObj)
    local keyName = tostring(cfg.Default or "None")
    local state = {
        Value = keyName,
        Mode = cfg.Mode or "Hold",
        Toggled = false,
        Listening = false,
    }
    function state:GetState()
        if self.Value == "None" then return false end
        if self.Mode == "Toggle" then return self.Toggled end
        local kc = Enum.KeyCode[self.Value]
        return kc and UserInputService:IsKeyDown(kc) or false
    end
    Options[flag] = state

    local pill = Instance.new("TextButton")
    pill.Size = UDim2.new(0, 36, 0, 13)
    pill.Position = UDim2.new(1, -40, 0.5, -6)
    pill.BackgroundColor3 = Library.BackgroundColor
    pill.Font = Enum.Font.GothamMedium
    pill.TextSize = 10
    pill.TextColor3 = Library.FontColor
    pill.Text = "[" .. keyName .. "]"
    pill.Parent = parentRow
    Instance.new("UICorner", pill).CornerRadius = UDim.new(0, 4)
    local ps = Instance.new("UIStroke", pill)
    ps.Color = Library.OutlineColor
    ps.Thickness = 1

    pill.MouseButton1Click:Connect(function()
        state.Listening = true
        pill.Text = "[...]"
    end)

    TrackConn(UserInputService.InputBegan:Connect(function(inp, gp)
        if state.Listening and inp.UserInputType == Enum.UserInputType.Keyboard then
            state.Listening = false
            state.Value = inp.KeyCode.Name
            pill.Text = "[" .. state.Value .. "]"
            return
        end
        if not gp and inp.UserInputType == Enum.UserInputType.Keyboard and inp.KeyCode.Name == state.Value then
            if state.Mode == "Toggle" then
                state.Toggled = not state.Toggled
                if cfg.SyncToggleState and toggleObj then
                    toggleObj:SetValue(state.Toggled)
                end
            end
        end
    end))

    return state
end

function Library:CreateWindow(cfg)
    local Main = Instance.new("Frame")
    Main.Name = "AngelMainFrame"
    Main.Size = UDim2.new(0, 610, 0, 485)
    Main.Position = UDim2.new(0.5, -305, 0.5, -242)
    Main.BackgroundColor3 = Library.BackgroundColor
    Main.BorderSizePixel = 0
    Main.Parent = UIScreen
    Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 8)
    local mainStroke = Instance.new("UIStroke", Main)
    mainStroke.Color = Library.OutlineColor
    mainStroke.Thickness = 1.2

    -- Left Sidebar (132px, matching yalex; layout)
    local Sidebar = Instance.new("Frame")
    Sidebar.Size = UDim2.new(0, 132, 1, 0)
    Sidebar.BackgroundColor3 = Library.SidebarColor
    Sidebar.BorderSizePixel = 0
    Sidebar.Parent = Main
    Instance.new("UICorner", Sidebar).CornerRadius = UDim.new(0, 8)

    local SideFix = Instance.new("Frame")
    SideFix.Size = UDim2.new(0, 10, 1, 0)
    SideFix.Position = UDim2.new(1, -10, 0, 0)
    SideFix.BackgroundColor3 = Library.SidebarColor
    SideFix.BorderSizePixel = 0
    SideFix.Parent = Sidebar

    local SideDivider = Instance.new("Frame")
    SideDivider.Size = UDim2.new(0, 1, 1, 0)
    SideDivider.Position = UDim2.new(1, 0, 0, 0)
    SideDivider.BackgroundColor3 = Library.OutlineColor
    SideDivider.BorderSizePixel = 0
    SideDivider.Parent = Sidebar

    -- Angel Hello Kitty Logo Header
    local BrandArea = Instance.new("Frame")
    BrandArea.Size = UDim2.new(1, 0, 0, 82)
    BrandArea.BackgroundTransparency = 1
    BrandArea.Parent = Sidebar

    local ANGEL_LOGO_B64 = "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"
    local logoImg = Instance.new("ImageLabel")
    logoImg.Name = "AngelLogo"
    logoImg.Size = UDim2.new(1, -10, 1, -6)
    logoImg.Position = UDim2.new(0, 5, 0, 4)
    logoImg.BackgroundTransparency = 1
    logoImg.ScaleType = Enum.ScaleType.Fit
    logoImg.Parent = BrandArea

    if writefile and getcustomasset then
        task.spawn(function()
            pcall(function()
                if not (isfile and isfile("angel_logo.png")) then
                    local dec = DecodeBase64
                    if dec then
                        writefile("angel_logo.png", dec(ANGEL_LOGO_B64))
                    end
                end
                logoImg.Image = getcustomasset("angel_logo.png")
            end)
        end)
    end

    -- Draggable Window via BrandArea
    do
        local dragging, dragStart, startPos = false, nil, nil
        BrandArea.InputBegan:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                dragStart = inp.Position
                startPos = Main.Position
            end
        end)
        TrackConn(UserInputService.InputChanged:Connect(function(inp)
            if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
                local d = inp.Position - dragStart
                Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
            end
        end))
        TrackConn(UserInputService.InputEnded:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end))
    end

    local SideNav = Instance.new("ScrollingFrame")
    SideNav.Size = UDim2.new(1, -12, 1, -236)
    SideNav.Position = UDim2.new(0, 6, 0, 84)
    SideNav.BackgroundTransparency = 1
    SideNav.BorderSizePixel = 0
    SideNav.ScrollBarThickness = 0
    SideNav.AutomaticCanvasSize = Enum.AutomaticSize.Y
    SideNav.CanvasSize = UDim2.new(0, 0, 0, 0)
    SideNav.Parent = Sidebar
    local sideLayout = Instance.new("UIListLayout", SideNav)
    sideLayout.Padding = UDim.new(0, 4)
    sideLayout.SortOrder = Enum.SortOrder.LayoutOrder

    -- Bottom-left utility bar (Search, Paint Brush, Cog icons)
    local ThemeCallbacks = {}
    local function RegisterTheme(fn)
        table.insert(ThemeCallbacks, fn)
    end
    local function ApplyTheme()
        Main.BackgroundColor3 = Library.BackgroundColor
        mainStroke.Color = Library.OutlineColor
        Sidebar.BackgroundColor3 = Library.SidebarColor
        SideFix.BackgroundColor3 = Library.SidebarColor
        SideDivider.BackgroundColor3 = Library.OutlineColor
        WatermarkFrame.BackgroundColor3 = Library.BackgroundColor
        wmStroke.Color = Library.OutlineColor
        WatermarkLbl.TextColor3 = Library.FontColor
        for _, fn in ipairs(ThemeCallbacks) do
            pcall(fn)
        end
    end

    local SearchIndex = {}
    Library.MenuKeybind = Enum.KeyCode.RightShift
    local ListeningMenuKey = false

    local melodyImg = Instance.new("ImageLabel")
    melodyImg.Size = UDim2.new(0, 108, 0, 108)
    melodyImg.Position = UDim2.new(0.5, -54, 1, -146)
    melodyImg.BackgroundTransparency = 1
    melodyImg.BorderSizePixel = 0
    melodyImg.ScaleType = Enum.ScaleType.Fit
    melodyImg.ZIndex = 3
    melodyImg.Parent = Sidebar
    if writefile and getcustomasset then
        task.spawn(function()
            pcall(function()
                if not (isfile and isfile("angel_melody_gh.png")) then
                    local imgData = game:HttpGet("https://raw.githubusercontent.com/capybarasacher-tech/Varg.lua/main/Niedlicher%20rosa%20H%C3%A4schen-Sticker.png")
                    if imgData and #imgData > 0 then
                        writefile("angel_melody_gh.png", imgData)
                    end
                end
                melodyImg.Image = getcustomasset("angel_melody_gh.png")
            end)
        end)
    end
    local BottomBar = Instance.new("Frame")
    BottomBar.Size = UDim2.new(1, 0, 0, 32)
    BottomBar.Position = UDim2.new(0, 0, 1, -34)
    BottomBar.BackgroundTransparency = 1
    BottomBar.Parent = Sidebar

    local function MakeBottomIconBtn(xOffset, iconId, fallbackTxt)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, 26, 0, 22)
        btn.Position = UDim2.new(0, xOffset, 0, 4)
        btn.BackgroundColor3 = Library.MainColor
        btn.Text = ""
        btn.AutoButtonColor = false
        btn.Parent = BottomBar
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)
        local bs = Instance.new("UIStroke", btn)
        bs.Color = Library.OutlineColor
        bs.Thickness = 1

        local ico = Instance.new("ImageLabel")
        ico.Size = UDim2.new(0, 14, 0, 14)
        ico.Position = UDim2.new(0.5, -7, 0.5, -7)
        ico.BackgroundTransparency = 1
        ico.Image = iconId
        ico.ImageColor3 = Library.FontColor
        ico.Parent = btn

        RegisterTheme(function()
            btn.BackgroundColor3 = Library.MainColor
            bs.Color = Library.OutlineColor
            ico.ImageColor3 = Library.FontColor
        end)
        return btn
    end

    local SearchIconBtn = MakeBottomIconBtn(18, "rbxassetid://10734943674", "S")
    local BrushIconBtn = MakeBottomIconBtn(52, "rbxassetid://10734910430", "P")
    local CogIconBtn = MakeBottomIconBtn(86, "rbxassetid://10734950309", "C")

    -- Right Content Area
    local ContentArea = Instance.new("Frame")
    ContentArea.Size = UDim2.new(1, -134, 1, -16)
    ContentArea.Position = UDim2.new(0, 134, 0, 8)
    ContentArea.BackgroundTransparency = 1
    ContentArea.Parent = Main

    -- Mobile Open / Close UI Button (draggable)
    local MobileToggleBtn = Instance.new("TextButton")
    MobileToggleBtn.Name = "AngelMobileToggle"
    MobileToggleBtn.Size = UDim2.new(0, 108, 0, 34)
    MobileToggleBtn.Position = UDim2.new(0.5, -54, 0, 12)
    MobileToggleBtn.BackgroundColor3 = Library.SidebarColor
    MobileToggleBtn.BorderSizePixel = 0
    MobileToggleBtn.Font = Enum.Font.GothamBold
    MobileToggleBtn.TextSize = 12
    MobileToggleBtn.TextColor3 = Library.FontColor
    MobileToggleBtn.Text = "Close UI"
    MobileToggleBtn.AutoButtonColor = true
    MobileToggleBtn.Active = true
    MobileToggleBtn.ZIndex = 100
    MobileToggleBtn.Parent = UIScreen

    local mtCorner = Instance.new("UICorner")
    mtCorner.CornerRadius = UDim.new(0, 10)
    mtCorner.Parent = MobileToggleBtn

    local mtStroke = Instance.new("UIStroke")
    mtStroke.Color = Library.OutlineColor
    mtStroke.Thickness = 1.6
    mtStroke.Parent = MobileToggleBtn

    local function RefreshMobileToggleBtn()
        MobileToggleBtn.Text = Library.Toggled and "Close UI" or "Open UI"
        MobileToggleBtn.BackgroundColor3 = Library.Toggled and Library.SidebarColor or Library.AccentColor
        MobileToggleBtn.TextColor3 = Library.FontColor
        mtStroke.Color = Library.OutlineColor
    end

    local function ToggleMainUI()
        Library.Toggled = not Library.Toggled
        Main.Visible = Library.Toggled
        if not Library.Toggled then CloseActivePopup() end
        RefreshMobileToggleBtn()
    end

    RegisterTheme(RefreshMobileToggleBtn)
    RefreshMobileToggleBtn()

    do
        local dragging, dragInput, dragStart, startPos, moved = false, nil, nil, nil, false
        MobileToggleBtn.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                moved = false
                dragInput = input
                dragStart = input.Position
                startPos = MobileToggleBtn.Position
            end
        end)
        TrackConn(UserInputService.InputChanged:Connect(function(input)
            if dragging and (input == dragInput or input.UserInputType == Enum.UserInputType.MouseMovement) then
                local delta = input.Position - dragStart
                if delta.Magnitude > 12 then
                    moved = true
                    MobileToggleBtn.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
                end
            end
        end))
        TrackConn(UserInputService.InputEnded:Connect(function(input)
            if dragging and (input == dragInput or input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
                if not moved then
                    ToggleMainUI()
                end
                dragging = false
                dragInput = nil
            end
        end))
    end

    TrackConn(UserInputService.InputBegan:Connect(function(inp, gp)
        if ListeningMenuKey and inp.UserInputType == Enum.UserInputType.Keyboard then
            ListeningMenuKey = false
            Library.MenuKeybind = inp.KeyCode
            return
        end
        if not gp and inp.KeyCode == Library.MenuKeybind then
            ToggleMainUI()
        end
    end))

    -- Utility Popup Panel Builder (Search / Paint Brush / Cog)
    local ActiveUtilPanel = nil
    local function CloseUtilPanel()
        if ActiveUtilPanel then
            ActiveUtilPanel:Destroy()
            ActiveUtilPanel = nil
        end
    end

    local function OpenUtilPanel(titleText, width, height)
        CloseActivePopup()
        CloseUtilPanel()
        local panel = Instance.new("Frame")
        panel.Size = UDim2.new(0, width, 0, height)
        panel.Position = UDim2.new(0, 140, 1, -(height + 12))
        panel.BackgroundColor3 = Library.MainColor
        panel.ZIndex = 45
        panel.Parent = Main
        Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 7)
        local ps = Instance.new("UIStroke", panel)
        ps.Color = Library.OutlineColor
        ps.Thickness = 1.2
        ActiveUtilPanel = panel

        local hdr = Instance.new("Frame")
        hdr.Size = UDim2.new(1, -12, 0, 22)
        hdr.Position = UDim2.new(0, 6, 0, 6)
        hdr.BackgroundColor3 = Library.BackgroundColor
        hdr.ZIndex = 46
        hdr.Parent = panel
        Instance.new("UICorner", hdr).CornerRadius = UDim.new(0, 4)
        local hs = Instance.new("UIStroke", hdr)
        hs.Color = Library.OutlineColor
        hs.Thickness = 1

        local tLbl = Instance.new("TextLabel")
        tLbl.Size = UDim2.new(1, -24, 1, 0)
        tLbl.Position = UDim2.new(0, 8, 0, 0)
        tLbl.BackgroundTransparency = 1
        tLbl.Font = Enum.Font.GothamBold
        tLbl.TextSize = 11
        tLbl.TextXAlignment = Enum.TextXAlignment.Left
        tLbl.TextColor3 = Library.FontColor
        tLbl.Text = titleText
        tLbl.ZIndex = 47
        tLbl.Parent = hdr

        local xBtn = Instance.new("TextButton")
        xBtn.Size = UDim2.new(0, 18, 0, 18)
        xBtn.Position = UDim2.new(1, -20, 0, 2)
        xBtn.BackgroundTransparency = 1
        xBtn.Font = Enum.Font.GothamBold
        xBtn.TextSize = 11
        xBtn.TextColor3 = Library.FontColor
        xBtn.Text = "x"
        xBtn.ZIndex = 47
        xBtn.Parent = hdr
        xBtn.MouseButton1Click:Connect(CloseUtilPanel)

        local body = Instance.new("ScrollingFrame")
        body.Size = UDim2.new(1, -12, 1, -36)
        body.Position = UDim2.new(0, 6, 0, 32)
        body.BackgroundTransparency = 1
        body.BorderSizePixel = 0
        body.ScrollBarThickness = 3
        body.ScrollBarImageColor3 = Library.AccentColor
        body.AutomaticCanvasSize = Enum.AutomaticSize.Y
        body.CanvasSize = UDim2.new(0, 0, 0, 0)
        body.ZIndex = 46
        body.Parent = panel
        local bl = Instance.new("UIListLayout", body)
        bl.Padding = UDim.new(0, 5)
        bl.SortOrder = Enum.SortOrder.LayoutOrder

        return panel, body
    end

    -- 1. SEARCH PANEL
    SearchIconBtn.MouseButton1Click:Connect(function()
        if ActiveUtilPanel and ActiveUtilPanel.Name == "AngelSearchPanel" then
            CloseUtilPanel()
            return
        end
        local panel, body = OpenUtilPanel("search features", 260, 270)
        panel.Name = "AngelSearchPanel"

        local sb = Instance.new("TextBox")
        sb.Size = UDim2.new(1, -2, 0, 22)
        sb.BackgroundColor3 = Library.ControlColor
        sb.Font = Enum.Font.Gotham
        sb.TextSize = 11
        sb.TextColor3 = Library.FontColor
        sb.PlaceholderColor3 = Library.MutedColor
        sb.PlaceholderText = "type a feature name..."
        sb.Text = ""
        sb.ZIndex = 47
        sb.Parent = body
        Instance.new("UICorner", sb).CornerRadius = UDim.new(0, 4)
        local sbs = Instance.new("UIStroke", sb)
        sbs.Color = Library.OutlineColor
        sbs.Thickness = 1

        local function renderSearch()
            for _, c in ipairs(body:GetChildren()) do
                if c:IsA("TextButton") then c:Destroy() end
            end
            local q = sb.Text:lower()
            local shown = 0
            for _, entry in ipairs(SearchIndex) do
                if q == "" or entry.name:lower():find(q, 1, true) then
                    shown = shown + 1
                    if shown > 35 then break end
                    local rBtn = Instance.new("TextButton")
                    rBtn.Size = UDim2.new(1, -2, 0, 20)
                    rBtn.BackgroundColor3 = Library.ControlColor
                    rBtn.Font = Enum.Font.Gotham
                    rBtn.TextSize = 11
                    rBtn.TextXAlignment = Enum.TextXAlignment.Left
                    rBtn.TextColor3 = Library.FontColor
                    rBtn.Text = string.format("  %s  [%s]", entry.name, entry.tabName:lower())
                    rBtn.ZIndex = 47
                    rBtn.Parent = body
                    Instance.new("UICorner", rBtn).CornerRadius = UDim.new(0, 4)
                    rBtn.MouseButton1Click:Connect(function()
                        if entry.selectTab then entry.selectTab() end
                        if entry.toggleObj then
                            entry.toggleObj:SetValue(not entry.toggleObj.Value)
                        end
                    end)
                end
            end
        end

        sb:GetPropertyChangedSignal("Text"):Connect(renderSearch)
        renderSearch()
    end)

    -- 2. PAINT BRUSH PANEL (UI CUSTOMIZER)
    BrushIconBtn.MouseButton1Click:Connect(function()
        if ActiveUtilPanel and ActiveUtilPanel.Name == "AngelBrushPanel" then
            CloseUtilPanel()
            return
        end
        local panel, body = OpenUtilPanel("ui customizer", 250, 265)
        panel.Name = "AngelBrushPanel"

        local presets = {
            { "hello kitty (soft pink)", { bg = Color3.fromRGB(224, 128, 196), main = Color3.fromRGB(238, 166, 218), ctrl = Color3.fromRGB(246, 200, 234), acc = Color3.fromRGB(214, 58, 142), font = Color3.fromRGB(20, 10, 18), out = Color3.fromRGB(178, 72, 146) } },
            { "pastel lavender", { bg = Color3.fromRGB(198, 170, 255), main = Color3.fromRGB(228, 212, 255), ctrl = Color3.fromRGB(245, 238, 255), acc = Color3.fromRGB(130, 85, 255), font = Color3.fromRGB(20, 12, 34), out = Color3.fromRGB(150, 115, 225) } },
            { "strawberry cream", { bg = Color3.fromRGB(255, 175, 195), main = Color3.fromRGB(255, 228, 236), ctrl = Color3.fromRGB(255, 246, 249), acc = Color3.fromRGB(235, 60, 110), font = Color3.fromRGB(32, 10, 18), out = Color3.fromRGB(220, 115, 145) } },
            { "dark berry", { bg = Color3.fromRGB(20, 12, 24), main = Color3.fromRGB(32, 20, 38), ctrl = Color3.fromRGB(24, 15, 28), acc = Color3.fromRGB(255, 148, 224), font = Color3.fromRGB(255, 240, 250), out = Color3.fromRGB(95, 50, 85) } },
        }

        for _, p in ipairs(presets) do
            local pBtn = Instance.new("TextButton")
            pBtn.Size = UDim2.new(1, -2, 0, 20)
            pBtn.BackgroundColor3 = Library.ControlColor
            pBtn.Font = Enum.Font.GothamMedium
            pBtn.TextSize = 11
            pBtn.TextColor3 = Library.FontColor
            pBtn.Text = p[1]
            pBtn.ZIndex = 47
            pBtn.Parent = body
            Instance.new("UICorner", pBtn).CornerRadius = UDim.new(0, 4)
            local pbs = Instance.new("UIStroke", pBtn)
            pbs.Color = Library.OutlineColor
            pbs.Thickness = 1
            pBtn.MouseButton1Click:Connect(function()
                local c = p[2]
                Library.BackgroundColor = c.bg
                Library.SidebarColor = c.bg
                Library.MainColor = c.main
                Library.ControlColor = c.ctrl
                Library.AccentColor = c.acc
                Library.FontColor = c.font
                Library.MutedColor = c.font:Lerp(c.main, 0.25)
                Library.OutlineColor = c.out
                ApplyTheme()
            end)
        end

        local function AddThemeColorRow(labelTxt, propKey)
            local row = Instance.new("Frame")
            row.Size = UDim2.new(1, -2, 0, 18)
            row.BackgroundTransparency = 1
            row.ZIndex = 47
            row.Parent = body

            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(1, -30, 1, 0)
            lbl.BackgroundTransparency = 1
            lbl.Font = Enum.Font.Gotham
            lbl.TextSize = 11
            lbl.TextXAlignment = Enum.TextXAlignment.Left
            lbl.TextColor3 = Library.FontColor
            lbl.Text = labelTxt
            lbl.ZIndex = 47
            lbl.Parent = row

            local cp = AttachColorPicker(row, "Theme_" .. propKey, { Default = Library[propKey] })
            cp:OnChanged(function(col)
                Library[propKey] = col
                if propKey == "BackgroundColor" then Library.SidebarColor = col end
                ApplyTheme()
            end)
        end

        AddThemeColorRow("background color", "BackgroundColor")
        AddThemeColorRow("card color", "MainColor")
        AddThemeColorRow("control color", "ControlColor")
        AddThemeColorRow("accent color", "AccentColor")
        AddThemeColorRow("text color", "FontColor")
        AddThemeColorRow("outline color", "OutlineColor")
    end)

    -- 3. COG PANEL (KEYBIND + WATERMARK + CONFIG SYSTEM)
    CogIconBtn.MouseButton1Click:Connect(function()
        if ActiveUtilPanel and ActiveUtilPanel.Name == "AngelCogPanel" then
            CloseUtilPanel()
            return
        end
        local panel, body = OpenUtilPanel("settings & configs", 260, 290)
        panel.Name = "AngelCogPanel"

        -- Menu Keybind Button
        local kbBtn = Instance.new("TextButton")
        kbBtn.Size = UDim2.new(1, -2, 0, 21)
        kbBtn.BackgroundColor3 = Library.ControlColor
        kbBtn.Font = Enum.Font.GothamMedium
        kbBtn.TextSize = 11
        kbBtn.TextColor3 = Library.FontColor
        kbBtn.Text = "toggle ui key: [" .. Library.MenuKeybind.Name .. "]"
        kbBtn.ZIndex = 47
        kbBtn.Parent = body
        Instance.new("UICorner", kbBtn).CornerRadius = UDim.new(0, 4)
        kbBtn.MouseButton1Click:Connect(function()
            ListeningMenuKey = true
            kbBtn.Text = "press any key..."
            local conn
            conn = UserInputService.InputBegan:Connect(function(inp)
                if inp.UserInputType == Enum.UserInputType.Keyboard then
                    conn:Disconnect()
                    task.defer(function()
                        kbBtn.Text = "toggle ui key: [" .. Library.MenuKeybind.Name .. "]"
                    end)
                end
            end)
        end)

        -- Watermark Toggle Button
        local wmBtn = Instance.new("TextButton")
        wmBtn.Size = UDim2.new(1, -2, 0, 21)
        wmBtn.BackgroundColor3 = Library.ControlColor
        wmBtn.Font = Enum.Font.GothamMedium
        wmBtn.TextSize = 11
        wmBtn.TextColor3 = Library.FontColor
        wmBtn.Text = "watermark: " .. (WatermarkFrame.Visible and "on" or "off")
        wmBtn.ZIndex = 47
        wmBtn.Parent = body
        Instance.new("UICorner", wmBtn).CornerRadius = UDim.new(0, 4)
        wmBtn.MouseButton1Click:Connect(function()
            WatermarkFrame.Visible = not WatermarkFrame.Visible
            wmBtn.Text = "watermark: " .. (WatermarkFrame.Visible and "on" or "off")
        end)

        -- Config System
        local cfgDir = "AngelMM2/configs"
        if makefolder and isfolder then
            pcall(function()
                if not isfolder("AngelMM2") then makefolder("AngelMM2") end
                if not isfolder(cfgDir) then makefolder(cfgDir) end
            end)
        end

        local cfgBox = Instance.new("TextBox")
        cfgBox.Size = UDim2.new(1, -2, 0, 21)
        cfgBox.BackgroundColor3 = Library.ControlColor
        cfgBox.Font = Enum.Font.Gotham
        cfgBox.TextSize = 11
        cfgBox.TextColor3 = Library.FontColor
        cfgBox.PlaceholderColor3 = Library.MutedColor
        cfgBox.PlaceholderText = "config name..."
        cfgBox.Text = "default"
        cfgBox.ZIndex = 47
        cfgBox.Parent = body
        Instance.new("UICorner", cfgBox).CornerRadius = UDim.new(0, 4)

        local HttpService = game:GetService("HttpService")
        local function SerializeConfig()
            local data = { Toggles = {}, Options = {} }
            for k, t in pairs(Toggles) do
                data.Toggles[k] = t.Value
            end
            for k, o in pairs(Options) do
                if typeof(o.Value) == "Color3" then
                    data.Options[k] = { __type = "Color3", r = o.Value.R, g = o.Value.G, b = o.Value.B }
                elseif type(o.Value) == "table" or type(o.Value) == "string" or type(o.Value) == "number" or type(o.Value) == "boolean" then
                    data.Options[k] = o.Value
                end
            end
            return HttpService:JSONEncode(data)
        end

        local function ApplyConfigJson(raw)
            local ok, data = pcall(function() return HttpService:JSONDecode(raw) end)
            if not ok or type(data) ~= "table" then return false end
            if type(data.Toggles) == "table" then
                for k, v in pairs(data.Toggles) do
                    if Toggles[k] and Toggles[k].SetValue then
                        Toggles[k]:SetValue(v)
                    end
                end
            end
            if type(data.Options) == "table" then
                for k, v in pairs(data.Options) do
                    local opt = Options[k]
                    if opt then
                        if type(v) == "table" and v.__type == "Color3" and opt.SetValueRGB then
                            opt:SetValueRGB(Color3.new(v.r, v.g, v.b))
                        elseif opt.SetValue then
                            opt:SetValue(v)
                        else
                            opt.Value = v
                        end
                    end
                end
            end
            return true
        end

        local function MakeCfgBtn(txt, col, fn)
            local b = Instance.new("TextButton")
            b.Size = UDim2.new(1, -2, 0, 20)
            b.BackgroundColor3 = Library.ControlColor
            b.Font = Enum.Font.GothamMedium
            b.TextSize = 11
            b.TextColor3 = col or Library.FontColor
            b.Text = txt
            b.ZIndex = 47
            b.Parent = body
            Instance.new("UICorner", b).CornerRadius = UDim.new(0, 4)
            b.MouseButton1Click:Connect(fn)
        end

        MakeCfgBtn("save config", Library.FontColor, function()
            if not writefile then Library:Notify("executor lacks writefile", 2.5) return end
            local name = cfgBox.Text:gsub("[^%w_%-]", "")
            if name == "" then name = "default" end
            writefile(cfgDir .. "/" .. name .. ".json", SerializeConfig())
            Library:Notify("saved config: " .. name, 2.5)
        end)

        MakeCfgBtn("load config", Library.FontColor, function()
            if not (readfile and isfile) then Library:Notify("executor lacks readfile", 2.5) return end
            local name = cfgBox.Text:gsub("[^%w_%-]", "")
            if name == "" then name = "default" end
            local path = cfgDir .. "/" .. name .. ".json"
            if isfile(path) and ApplyConfigJson(readfile(path)) then
                Library:Notify("loaded config: " .. name, 2.5)
            else
                Library:Notify("config not found: " .. name, 2.5)
            end
        end)

        MakeCfgBtn("delete config", Library.RiskColor, function()
            if not (delfile and isfile) then return end
            local name = cfgBox.Text:gsub("[^%w_%-]", "")
            local path = cfgDir .. "/" .. name .. ".json"
            if isfile(path) then
                delfile(path)
                Library:Notify("deleted config: " .. name, 2.5)
            end
        end)

        MakeCfgBtn("unload angel", Library.RiskColor, function()
            Library:Unload()
        end)
    end)

    local AllTabs = {}
    local SelectedTab = nil
    local AddedSectionHeaders = {}

    local function AddSidebarCategory(catText, order)
        if AddedSectionHeaders[catText] then return end
        AddedSectionHeaders[catText] = true
        local pill = Instance.new("Frame")
        pill.Size = UDim2.new(1, -8, 0, 20)
        pill.LayoutOrder = order
        pill.BackgroundColor3 = Library.MainColor
        pill.BorderSizePixel = 0
        pill.Parent = SideNav
        Instance.new("UICorner", pill).CornerRadius = UDim.new(0, 5)
        local ps = Instance.new("UIStroke", pill)
        ps.Color = Library.OutlineColor
        ps.Thickness = 1

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.fromScale(1, 1)
        lbl.BackgroundTransparency = 1
        lbl.Font = Enum.Font.GothamMedium
        lbl.TextSize = 11
        lbl.TextColor3 = Library.MutedColor
        lbl.Text = catText
        lbl.Parent = pill
    end

    local TabMeta = {
        Combat = { cat = "main", order = 10 },
        ESP = { cat = "visuals", order = 20 },
        Visuals = { cat = "visuals", order = 21 },
        ["Fun Stuff"] = { cat = "game", order = 30 },
    }
    local CatOrder = { main = 5, visuals = 15, game = 25 }

    local WindowObj = {}

    function WindowObj:AddTab(tabName)
        local meta = TabMeta[tabName] or { cat = "script", order = 50 }
        AddSidebarCategory(meta.cat, CatOrder[meta.cat] or 40)

        local tabBtn = Instance.new("TextButton")
        tabBtn.Size = UDim2.new(1, -8, 0, 20)
        tabBtn.LayoutOrder = meta.order
        tabBtn.BackgroundTransparency = 1
        tabBtn.Font = Enum.Font.GothamMedium
        tabBtn.TextSize = 12
        tabBtn.TextXAlignment = Enum.TextXAlignment.Left
        tabBtn.TextColor3 = Library.MutedColor
        tabBtn.Text = "  " .. tabName:lower()
        tabBtn.Parent = SideNav

        local page = Instance.new("ScrollingFrame")
        page.Size = UDim2.fromScale(1, 1)
        page.BackgroundTransparency = 1
        page.BorderSizePixel = 0
        page.ScrollBarThickness = 3
        page.ScrollBarImageColor3 = Library.AccentColor
        page.AutomaticCanvasSize = Enum.AutomaticSize.Y
        page.CanvasSize = UDim2.new(0, 0, 0, 0)
        page.Visible = false
        page.Parent = ContentArea

        local LeftCol = Instance.new("Frame")
        LeftCol.Size = UDim2.new(0.5, -10, 0, 0)
        LeftCol.Position = UDim2.new(0, 8, 0, 4)
        LeftCol.AutomaticSize = Enum.AutomaticSize.Y
        LeftCol.BackgroundTransparency = 1
        LeftCol.Parent = page
        local ll = Instance.new("UIListLayout", LeftCol)
        ll.Padding = UDim.new(0, 10)
        ll.SortOrder = Enum.SortOrder.LayoutOrder

        local RightCol = Instance.new("Frame")
        RightCol.Size = UDim2.new(0.5, -10, 0, 0)
        RightCol.Position = UDim2.new(0.5, 4, 0, 4)
        RightCol.AutomaticSize = Enum.AutomaticSize.Y
        RightCol.BackgroundTransparency = 1
        RightCol.Parent = page
        local rl = Instance.new("UIListLayout", RightCol)
        rl.Padding = UDim.new(0, 10)
        rl.SortOrder = Enum.SortOrder.LayoutOrder

        local function SelectTab()
            CloseActivePopup()
            local twInfo = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
            for _, t in ipairs(AllTabs) do
                t.Page.Visible = false
                t.Btn.Text = "  " .. t.Name:lower()
                game:GetService("TweenService"):Create(t.Btn, twInfo, { TextColor3 = Library.MutedColor }):Play()
            end
            page.Visible = true
            tabBtn.Text = "| " .. tabName:lower()
            game:GetService("TweenService"):Create(tabBtn, twInfo, { TextColor3 = Library.FontColor }):Play()
            SelectedTab = tabName
        end

        tabBtn.MouseButton1Click:Connect(SelectTab)
        table.insert(AllTabs, { Name = tabName, Btn = tabBtn, Page = page })
        if #AllTabs == 1 then SelectTab() end

        local TabObj = {}

        local function CreateGroupbox(colFrame, title)
            local box = Instance.new("Frame")
            box.Size = UDim2.new(1, 0, 0, 0)
            box.AutomaticSize = Enum.AutomaticSize.Y
            box.BackgroundColor3 = Library.MainColor
            box.BorderSizePixel = 0
            box.Parent = colFrame
            Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)
            local bs = Instance.new("UIStroke", box)
            bs.Color = Library.OutlineColor
            bs.Thickness = 1

            -- Centered Pill Title (yalex; style)
            local pill = Instance.new("Frame")
            pill.Size = UDim2.new(1, -16, 0, 20)
            pill.Position = UDim2.new(0, 8, 0, 7)
            pill.BackgroundColor3 = Library.BackgroundColor
            pill.Parent = box
            Instance.new("UICorner", pill).CornerRadius = UDim.new(0, 4)
            local ps = Instance.new("UIStroke", pill)
            ps.Color = Library.OutlineColor
            ps.Thickness = 1

            local titleLbl = Instance.new("TextLabel")
            titleLbl.Size = UDim2.fromScale(1, 1)
            titleLbl.BackgroundTransparency = 1
            titleLbl.Font = Enum.Font.GothamMedium
            titleLbl.TextSize = 11
            titleLbl.TextColor3 = Library.FontColor
            titleLbl.Text = title:lower()
            titleLbl.Parent = pill

            RegisterTheme(function()
                box.BackgroundColor3 = Library.MainColor
                bs.Color = Library.OutlineColor
                pill.BackgroundColor3 = Library.BackgroundColor
                ps.Color = Library.OutlineColor
                titleLbl.TextColor3 = Library.FontColor
            end)

            local Container = Instance.new("Frame")
            Container.Size = UDim2.new(1, -16, 0, 0)
            Container.Position = UDim2.new(0, 8, 0, 32)
            Container.AutomaticSize = Enum.AutomaticSize.Y
            Container.BackgroundTransparency = 1
            Container.Parent = box
            local cl = Instance.new("UIListLayout", Container)
            cl.Padding = UDim.new(0, 5)
            cl.SortOrder = Enum.SortOrder.LayoutOrder

            local padBottom = Instance.new("Frame")
            padBottom.Size = UDim2.new(1, 0, 0, 4)
            padBottom.LayoutOrder = 9999
            padBottom.BackgroundTransparency = 1
            padBottom.Parent = Container

            local GroupObj = { Container = Container }
            function GroupObj:Resize() end

            function GroupObj:AddToggle(flag, tCfg)
                local row = Instance.new("Frame")
                row.Size = UDim2.new(1, 0, 0, 18)
                row.BackgroundTransparency = 1
                row.Parent = Container

                local checkBtn = Instance.new("TextButton")
                checkBtn.Size = UDim2.new(0, 12, 0, 12)
                checkBtn.Position = UDim2.new(0, 0, 0.5, -6)
                checkBtn.Text = ""
                checkBtn.AutoButtonColor = false
                checkBtn.Parent = row
                Instance.new("UICorner", checkBtn).CornerRadius = UDim.new(0, 3)
                local cs = Instance.new("UIStroke", checkBtn)
                cs.Color = Library.OutlineColor
                cs.Thickness = 1

                local lbl = Instance.new("TextButton")
                lbl.Size = UDim2.new(1, -46, 1, 0)
                lbl.Position = UDim2.new(0, 18, 0, 0)
                lbl.BackgroundTransparency = 1
                lbl.Font = Enum.Font.Gotham
                lbl.TextSize = 11
                lbl.TextXAlignment = Enum.TextXAlignment.Left
                lbl.TextTruncate = Enum.TextTruncate.AtEnd
                lbl.Text = tostring(tCfg.Text or flag):lower()
                lbl.Parent = row

                local tState = {
                    Value = tCfg.Default == true,
                    _cbs = {},
                }
                local function Render()
                    local twInfo = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                    local ts = game:GetService("TweenService")
                    ts:Create(checkBtn, twInfo, { BackgroundColor3 = tState.Value and Library.AccentColor or Library.ControlColor }):Play()
                    ts:Create(lbl, twInfo, { TextColor3 = tState.Value and Library.FontColor or Library.MutedColor }):Play()
                end
                function tState:SetValue(v)
                    self.Value = v == true
                    Render()
                    if tCfg.Callback then pcall(tCfg.Callback, self.Value) end
                    for _, fn in ipairs(self._cbs) do pcall(fn, self.Value) end
                end
                function tState:OnChanged(fn) table.insert(self._cbs, fn) end
                Render()
                Toggles[flag] = tState
                table.insert(SearchIndex, { name = tostring(tCfg.Text or flag):lower(), tabName = tabName, selectTab = SelectTab, toggleObj = tState })
                RegisterTheme(function()
                    cs.Color = Library.OutlineColor
                    Render()
                end)

                local function toggle() tState:SetValue(not tState.Value) end
                checkBtn.MouseButton1Click:Connect(toggle)
                lbl.MouseButton1Click:Connect(toggle)

                local api = {}
                function api:AddColorPicker(cFlag, cCfg)
                    AttachColorPicker(row, cFlag, cCfg)
                    return api
                end
                function api:AddKeyPicker(kFlag, kCfg)
                    AttachKeyPicker(row, kFlag, kCfg, tState)
                    return api
                end
                return api
            end

            function GroupObj:AddSlider(flag, sCfg)
                local wrap = Instance.new("Frame")
                wrap.Size = UDim2.new(1, 0, 0, 26)
                wrap.BackgroundTransparency = 1
                wrap.Parent = Container

                local minV, maxV = sCfg.Min or 0, sCfg.Max or 100
                local round = sCfg.Rounding or 0
                local sState = { Value = sCfg.Default or minV, _cbs = {} }

                local lbl = Instance.new("TextLabel")
                lbl.Size = UDim2.new(1, 0, 0, 14)
                lbl.BackgroundTransparency = 1
                lbl.Font = Enum.Font.Gotham
                lbl.TextSize = 11
                lbl.TextXAlignment = Enum.TextXAlignment.Left
                lbl.RichText = true
                lbl.Parent = wrap

                local track = Instance.new("TextButton")
                track.Size = UDim2.new(1, 0, 0, 7)
                track.Position = UDim2.new(0, 0, 0, 16)
                track.BackgroundColor3 = Library.ControlColor
                track.Text = ""
                track.AutoButtonColor = false
                track.Parent = wrap
                Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)
                local ts = Instance.new("UIStroke", track)
                ts.Color = Library.OutlineColor
                ts.Thickness = 1

                local fill = Instance.new("Frame")
                fill.BackgroundColor3 = Library.AccentColor
                fill.BorderSizePixel = 0
                fill.Parent = track
                Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

                local function RenderSlider()
                    local pct = math.clamp((sState.Value - minV) / math.max(maxV - minV, 0.0001), 0, 1)
                    game:GetService("TweenService"):Create(fill, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = UDim2.fromScale(pct, 1) }):Play()
                    lbl.Text = string.format('<font color="#140A12">%s | </font><font color="#5A1646"><b>%s</b></font>', tostring(sCfg.Text or flag):lower(), tostring(sState.Value))
                end
                function sState:SetValue(val)
                    local mult = 10 ^ round
                    self.Value = math.clamp(math.floor(val * mult + 0.5) / mult, minV, maxV)
                    RenderSlider()
                    if sCfg.Callback then pcall(sCfg.Callback, self.Value) end
                    for _, fn in ipairs(self._cbs) do pcall(fn, self.Value) end
                end
                function sState:OnChanged(fn) table.insert(self._cbs, fn) end
                RenderSlider()
                Options[flag] = sState
                table.insert(SearchIndex, { name = tostring(sCfg.Text or flag):lower(), tabName = tabName, selectTab = SelectTab })
                RegisterTheme(function()
                    track.BackgroundColor3 = Library.ControlColor
                    ts.Color = Library.OutlineColor
                    fill.BackgroundColor3 = Library.AccentColor
                end)

                local dragging = false
                local function updateFromX(x)
                    local pct = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
                    sState:SetValue(minV + (maxV - minV) * pct)
                end
                track.InputBegan:Connect(function(inp)
                    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                        dragging = true
                        updateFromX(inp.Position.X)
                    end
                end)
                TrackConn(UserInputService.InputChanged:Connect(function(inp)
                    if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
                        updateFromX(inp.Position.X)
                    end
                end))
                TrackConn(UserInputService.InputEnded:Connect(function(inp)
                    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                        dragging = false
                    end
                end))
            end

            function GroupObj:AddDropdown(flag, dCfg)
                local wrap = Instance.new("Frame")
                wrap.Size = UDim2.new(1, 0, 0, 36)
                wrap.BackgroundTransparency = 1
                wrap.Parent = Container

                local lbl = Instance.new("TextLabel")
                lbl.Size = UDim2.new(1, 0, 0, 14)
                lbl.BackgroundTransparency = 1
                lbl.Font = Enum.Font.Gotham
                lbl.TextSize = 11
                lbl.TextXAlignment = Enum.TextXAlignment.Left
                lbl.TextColor3 = Library.MutedColor
                lbl.Text = tostring(dCfg.Text or flag):lower()
                lbl.Parent = wrap

                local vals = dCfg.Values or {}
                local isMulti = dCfg.Multi == true
                local dState = { _cbs = {} }

                if isMulti then
                    local map = {}
                    if type(dCfg.Default) == "table" then
                        for _, v in ipairs(dCfg.Default) do map[v] = true end
                    end
                    dState.Value = map
                else
                    local defIdx = type(dCfg.Default) == "number" and dCfg.Default or 1
                    dState.Value = vals[defIdx] or vals[1] or ""
                end

                local boxBtn = Instance.new("TextButton")
                boxBtn.Size = UDim2.new(1, 0, 0, 19)
                boxBtn.Position = UDim2.new(0, 0, 0, 16)
                boxBtn.BackgroundColor3 = Library.ControlColor
                boxBtn.Font = Enum.Font.Gotham
                boxBtn.TextSize = 11
                boxBtn.TextXAlignment = Enum.TextXAlignment.Left
                boxBtn.TextColor3 = Library.FontColor
                boxBtn.TextTruncate = Enum.TextTruncate.AtEnd
                boxBtn.Parent = wrap
                Instance.new("UICorner", boxBtn).CornerRadius = UDim.new(0, 4)
                local bs = Instance.new("UIStroke", boxBtn)
                bs.Color = Library.OutlineColor
                bs.Thickness = 1

                local function DisplayStr()
                    if isMulti then
                        local sel = {}
                        for _, v in ipairs(vals) do
                            if dState.Value[v] then table.insert(sel, v) end
                        end
                        return "  " .. (#sel > 0 and table.concat(sel, ", ") or "none")
                    end
                    return "  " .. tostring(dState.Value)
                end
                boxBtn.Text = DisplayStr()

                function dState:OnChanged(fn) table.insert(self._cbs, fn) end
                Options[flag] = dState
                table.insert(SearchIndex, { name = tostring(dCfg.Text or flag):lower(), tabName = tabName, selectTab = SelectTab })

                boxBtn.MouseButton1Click:Connect(function()
                    CloseActivePopup()
                    local pop = Instance.new("ScrollingFrame")
                    local ap = boxBtn.AbsolutePosition
                    pop.Size = UDim2.new(0, boxBtn.AbsoluteSize.X, 0, math.min(#vals * 20 + 6, 150))
                    pop.Position = UDim2.fromOffset(ap.X, ap.Y + 21)
                    pop.BackgroundColor3 = Library.MainColor
                    pop.ScrollBarThickness = 3
                    pop.ScrollBarImageColor3 = Library.AccentColor
                    pop.AutomaticCanvasSize = Enum.AutomaticSize.Y
                    pop.CanvasSize = UDim2.new(0, 0, 0, 0)
                    pop.ZIndex = 60
                    pop.Parent = UIScreen
                    Instance.new("UICorner", pop).CornerRadius = UDim.new(0, 4)
                    local ps = Instance.new("UIStroke", pop)
                    ps.Color = Library.AccentColor
                    ps.Thickness = 1
                    local pl = Instance.new("UIListLayout", pop)
                    pl.Padding = UDim.new(0, 2)
                    Library._activePopup = pop

                    for _, opt in ipairs(vals) do
                        local itemBtn = Instance.new("TextButton")
                        itemBtn.Size = UDim2.new(1, -4, 0, 18)
                        itemBtn.BackgroundTransparency = 1
                        itemBtn.Font = Enum.Font.Gotham
                        itemBtn.TextSize = 11
                        itemBtn.TextXAlignment = Enum.TextXAlignment.Left
                        itemBtn.ZIndex = 61
                        itemBtn.Parent = pop

                        local function refreshOpt()
                            local active = isMulti and dState.Value[opt] or (dState.Value == opt)
                            itemBtn.TextColor3 = active and Library.FontColor or Library.MutedColor
                            itemBtn.Font = active and Enum.Font.GothamBold or Enum.Font.Gotham
                            itemBtn.Text = (active and "  | " or "    ") .. tostring(opt)
                        end
                        refreshOpt()

                        itemBtn.MouseButton1Click:Connect(function()
                            if isMulti then
                                dState.Value[opt] = not dState.Value[opt]
                                refreshOpt()
                            else
                                dState.Value = opt
                                CloseActivePopup()
                            end
                            boxBtn.Text = DisplayStr()
                            for _, fn in ipairs(dState._cbs) do pcall(fn, dState.Value) end
                        end)
                    end
                end)
            end

            function GroupObj:AddInput(flag, iCfg)
                local wrap = Instance.new("Frame")
                wrap.Size = UDim2.new(1, 0, 0, 36)
                wrap.BackgroundTransparency = 1
                wrap.Parent = Container

                local lbl = Instance.new("TextLabel")
                lbl.Size = UDim2.new(1, 0, 0, 14)
                lbl.BackgroundTransparency = 1
                lbl.Font = Enum.Font.Gotham
                lbl.TextSize = 11
                lbl.TextXAlignment = Enum.TextXAlignment.Left
                lbl.TextColor3 = Library.MutedColor
                lbl.Text = tostring(iCfg.Text or flag):lower()
                lbl.Parent = wrap

                local tb = Instance.new("TextBox")
                tb.Size = UDim2.new(1, 0, 0, 19)
                tb.Position = UDim2.new(0, 0, 0, 16)
                tb.BackgroundColor3 = Library.ControlColor
                tb.Font = Enum.Font.Gotham
                tb.TextSize = 11
                tb.TextColor3 = Library.FontColor
                tb.PlaceholderColor3 = Library.MutedColor
                tb.PlaceholderText = iCfg.Placeholder or ""
                tb.Text = tostring(iCfg.Default or "")
                tb.ClearTextOnFocus = false
                tb.Parent = wrap
                Instance.new("UICorner", tb).CornerRadius = UDim.new(0, 4)
                local ts = Instance.new("UIStroke", tb)
                ts.Color = Library.OutlineColor
                ts.Thickness = 1

                local iState = { Value = tb.Text, _cbs = {} }
                function iState:OnChanged(fn) table.insert(self._cbs, fn) end
                Options[flag] = iState

                tb:GetPropertyChangedSignal("Text"):Connect(function()
                    iState.Value = tb.Text
                    for _, fn in ipairs(iState._cbs) do pcall(fn, iState.Value) end
                end)
            end

            function GroupObj:AddButton(bCfg)
                local btn = Instance.new("TextButton")
                btn.Size = UDim2.new(1, 0, 0, 21)
                btn.BackgroundColor3 = Library.ControlColor
                btn.Font = Enum.Font.GothamMedium
                btn.TextSize = 11
                btn.TextColor3 = Library.FontColor
                btn.Text = tostring(bCfg.Text or "button"):lower()
                btn.Parent = Container
                Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)
                local bs = Instance.new("UIStroke", btn)
                bs.Color = Library.OutlineColor
                bs.Thickness = 1

                btn.MouseEnter:Connect(function() bs.Color = Library.AccentColor end)
                btn.MouseLeave:Connect(function() bs.Color = Library.OutlineColor end)
                btn.MouseButton1Click:Connect(function()
                    if bCfg.Func then task.spawn(bCfg.Func) end
                end)
                table.insert(SearchIndex, { name = tostring(bCfg.Text or "button"):lower(), tabName = tabName, selectTab = SelectTab })
                RegisterTheme(function()
                    btn.BackgroundColor3 = Library.ControlColor
                    bs.Color = Library.OutlineColor
                    btn.TextColor3 = Library.FontColor
                end)
            end

            function GroupObj:AddLabel(text)
                local row = Instance.new("Frame")
                row.Size = UDim2.new(1, 0, 0, 16)
                row.BackgroundTransparency = 1
                row.Parent = Container

                local lbl = Instance.new("TextLabel")
                lbl.Size = UDim2.new(1, -28, 1, 0)
                lbl.BackgroundTransparency = 1
                lbl.Font = Enum.Font.Gotham
                lbl.TextSize = 11
                lbl.TextXAlignment = Enum.TextXAlignment.Left
                lbl.TextColor3 = Library.MutedColor
                lbl.Text = tostring(text):lower()
                lbl.Parent = row

                local api = {}
                function api:SetText(t) lbl.Text = tostring(t):lower() end
                function api:AddColorPicker(cFlag, cCfg)
                    AttachColorPicker(row, cFlag, cCfg)
                    return api
                end
                function api:AddKeyPicker(kFlag, kCfg)
                    AttachKeyPicker(row, kFlag, kCfg, nil)
                    return api
                end
                return api
            end

            function GroupObj:AddDivider()
                local div = Instance.new("Frame")
                div.Size = UDim2.new(1, 0, 0, 1)
                div.BackgroundColor3 = Library.OutlineColor
                div.BorderSizePixel = 0
                div.Parent = Container
            end

            return GroupObj
        end

        function TabObj:AddLeftGroupbox(title)
            return CreateGroupbox(LeftCol, title)
        end

        function TabObj:AddRightGroupbox(title)
            return CreateGroupbox(RightCol, title)
        end

        return TabObj
    end

    return WindowObj
end

local function HasTool(player, toolName)
    if not player then return false end
    local bp = player:FindFirstChild("Backpack")
    if bp and bp:FindFirstChild(toolName) then
        return true
    end
    local char = player.Character
    if char and char:FindFirstChild(toolName) then
        return true
    end
    return false
end

local function GetPlayerRole(player)
    if HasTool(player, "Knife") then
        return "Murderer"
    elseif HasTool(player, "Gun") then
        return "Sheriff"
    end
    return "Innocent"
end

local function FindMurderer()
    for _, plr in ipairs(Players:GetPlayers()) do
        if GetPlayerRole(plr) == "Murderer" then
            return plr
        end
    end
    return nil
end

local function FindSheriff()
    for _, plr in ipairs(Players:GetPlayers()) do
        if GetPlayerRole(plr) == "Sheriff" then
            return plr
        end
    end
    return nil
end

local function FindGunDrop()
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj.Name == "GunDrop" and obj:IsA("BasePart") then
            return obj
        end
    end
    return nil
end

local function IsRoundActive()
    return FindMurderer() ~= nil or FindSheriff() ~= nil or FindGunDrop() ~= nil
end

-- Window Setup
local Window = Library:CreateWindow({
    Title = "angel; hello kitty",
    Center = true,
    AutoShow = true,
})

local Tabs = {
    Combat = Window:AddTab("Combat"),
    ESP = Window:AddTab("ESP"),
    Visuals = Window:AddTab("Visuals"),
    FunStuff = Window:AddTab("Fun Stuff"),
}

-- ==========================================
-- FUN STUFF TAB
-- ==========================================
local FunLeft = Tabs.FunStuff:AddLeftGroupbox("Movement & Fun")

FunLeft:AddToggle("WallClimb", {
    Text = "Wall Stick (Walk on Walls)",
    Default = false,
    Tooltip = "Walk into a wall to stick to it and stand/walk on it like a floor ",
})

FunLeft:AddSlider("WallClimbSpeed", {
    Text = "Wall Stick Pull",
    Default = 40,
    Min = 15,
    Max = 90,
    Rounding = 0,
    Compact = true,
})

local FunRight = Tabs.FunStuff:AddRightGroupbox("Troll & Misc")

local UNFAIR_IMG_B64 = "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R0962aACiiigAooooAKKKKACiiigAooooAKKKKAPi/8A4KWf8f3gb/cvP5w18w19Pf8ABSz/AI/vA3+5efzhr5hoY0IaSlNJQM/XCiiigkKKKKACiiigAooooAKKKKACiiigAowKKKAAjjFAGKKKACqer2rXunz2sczQNLGUEijJXPfFXKKAPPx8P32LC+uahNGylbgySsfMGwqBjOOu0/8AAfc1MngCJfMEer3sayF22RsVUOxJ3DnjBIP/AAEV3VFAHAWngW6aGEXutXPnW961xFJG5L7Sirgse52kk4xljxTo/h/5aBU1/UUcptZ1c7iecMDnrz7jHHFd7RQBxUnghpLO3t38QaqXhkZjKJiGkBIwp+gGPxJ61BN4Cllg8hvEOo+WSGI3ZOVYkEEng8/mAa7yigDhZPAKlLLZrF3A9rDcR74flLea24nqcYPrnj86sXng6S5W0Q6xexxwQxRNGrnEmzdySTn+L17DOcCuyooA4C1+HVvbhFTU7lEXaGEY2bgFAwSD3xWx4O8P3ui3N+91qMt4k7r5XmOWYAA5Jzxk57egrp6KADFFFFABRRRQAYooooAKKKKACiiigAooooAKKKKACiiigAooooA+L/8AgpZ/x/eBv9y8/nDXzDX09/wUs/4/vA3+5efzhr5hoY0IaSlNJQM//9k="

local function DecodeBase64(data)
    if crypt and crypt.base64decode then
        return crypt.base64decode(data)
    elseif syn and syn.crypt and syn.crypt.base64 and syn.crypt.base64.decode then
        return syn.crypt.base64.decode(data)
    end
    local b = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    data = data:gsub("[^" .. b .. "=]", "")
    return (data:gsub(".", function(x)
        if x == "=" then return "" end
        local r, f = "", (b:find(x) - 1)
        for i = 6, 1, -1 do r = r .. (f % 2^i - f % 2^(i - 1) > 0 and "1" or "0") end
        return r
    end):gsub("%d%d%d?%d?%d?%d?%d?%d?", function(x)
        if #x ~= 8 then return "" end
        local c = 0
        for i = 1, 8 do c = c + (x:sub(i, i) == "1" and 2^(8 - i) or 0) end
        return string.char(c)
    end))
end

local UnfairRunning = false
FunRight:AddButton({
    Text = "Unfair",
    Func = function()
        if UnfairRunning then return end
        UnfairRunning = true
        task.spawn(function()
            local resolvedImg = ""
            if writefile and getcustomasset then
                pcall(function()
                    if not (isfile and isfile("angel_unfair.jpg")) then
                        writefile("angel_unfair.jpg", DecodeBase64(UNFAIR_IMG_B64))
                    end
                    resolvedImg = getcustomasset("angel_unfair.jpg")
                end)
            end

            local gui = Instance.new("ScreenGui")
            gui.Name = "AngelUnfairOverlay"
            gui.IgnoreGuiInset = true
            gui.DisplayOrder = 999999
            gui.ResetOnSpawn = false
            gui.Parent = GetGuiParent()

            local bg = Instance.new("Frame")
            bg.Size = UDim2.fromScale(1, 1)
            bg.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            bg.BorderSizePixel = 0
            bg.Parent = gui

            local img = Instance.new("ImageLabel")
            img.Size = UDim2.fromScale(1, 1)
            img.BackgroundTransparency = 1
            img.ScaleType = Enum.ScaleType.Fit
            img.Image = resolvedImg
            img.Parent = bg

            local alarm = Instance.new("Sound")
            alarm.Name = "AngelUnfairAlarm"
            alarm.SoundId = "rbxassetid://9114221580"
            alarm.Volume = 2
            alarm.PlaybackSpeed = 1.85
            alarm.Looped = true
            alarm.Parent = gui
            alarm:Play()

            task.wait(5)

            pcall(function() alarm:Stop() end)
            gui:Destroy()
            UnfairRunning = false
            LocalPlayer:Kick("Unfair Advantages")
        end)
    end,
})

local ClimbRayParams = RaycastParams.new()
ClimbRayParams.FilterType = Enum.RaycastFilterType.Exclude

local CurrentWallNormal = nil
local WallJumpRequested = false
local WallAttach, WallAntiGrav, WallAlign = nil, nil, nil
local WallWalkTrack = nil

local function StopWallWalkAnim()
    if WallWalkTrack then
        pcall(function() WallWalkTrack:Stop() end)
        WallWalkTrack = nil
    end
end

local function SetWallWalkAnim(char, hum, isMoving)
    if not isMoving then
        StopWallWalkAnim()
        return
    end
    if WallWalkTrack and WallWalkTrack.IsPlaying then return end

    local animObj = nil
    local animate = char:FindFirstChild("Animate")
    local walkFolder = animate and animate:FindFirstChild("walk")
    if walkFolder then
        animObj = walkFolder:FindFirstChildOfClass("Animation")
    end
    if not animObj then
        animObj = Instance.new("Animation")
        animObj.AnimationId = hum.RigType == Enum.HumanoidRigType.R15 and "rbxassetid://913402848" or "rbxassetid://180426354"
    end

    local animator = hum:FindFirstChildOfClass("Animator") or hum
    local ok, track = pcall(function()
        return animator:LoadAnimation(animObj)
    end)
    if ok and track then
        WallWalkTrack = track
        WallWalkTrack.Looped = true
        WallWalkTrack.Priority = Enum.AnimationPriority.Movement
        WallWalkTrack:Play()
    end
end

TrackConn(UserInputService.JumpRequest:Connect(function()
    if Toggles.WallClimb and Toggles.WallClimb.Value and CurrentWallNormal then
        WallJumpRequested = true
    end
end))

local function ReleaseWallStick()
    CurrentWallNormal = nil
    StopWallWalkAnim()
    if WallAntiGrav then WallAntiGrav.Enabled = false end
    if WallAlign then WallAlign.Enabled = false end
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if hrp then
        hrp.Anchored = false
    end
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.PlatformStand = false
        hum.AutoRotate = true
    end
end

local function EnsureWallForces(hrp)
    if WallAttach and WallAttach.Parent == hrp then return end
    if WallAttach then WallAttach:Destroy() end
    if WallAntiGrav then WallAntiGrav:Destroy() end
    if WallAlign then WallAlign:Destroy() end

    WallAttach = Instance.new("Attachment")
    WallAttach.Name = "AngelWallAttach"
    WallAttach.Parent = hrp

    WallAntiGrav = Instance.new("VectorForce")
    WallAntiGrav.Name = "AngelWallAntiGrav"
    WallAntiGrav.Attachment0 = WallAttach
    WallAntiGrav.RelativeTo = Enum.ActuatorRelativeTo.World
    WallAntiGrav.ApplyAtCenterOfMass = true
    WallAntiGrav.Enabled = false
    WallAntiGrav.Parent = hrp

    WallAlign = Instance.new("AlignOrientation")
    WallAlign.Name = "AngelWallAlign"
    WallAlign.Mode = Enum.OrientationAlignmentMode.OneAttachment
    WallAlign.Attachment0 = WallAttach
    WallAlign.MaxTorque = 1000000
    WallAlign.Responsiveness = 45
    WallAlign.Enabled = false
    WallAlign.Parent = hrp
end

Toggles.WallClimb:OnChanged(function(val)
    if not val then
        ReleaseWallStick()
    end
end)

-- ==========================================
-- COMBAT TAB
-- ==========================================
local CombatLeft = Tabs.Combat:AddLeftGroupbox("Murderer")

local KillAllRunning = false
local function RunKillAll()
    if KillAllRunning then return end
    if not IsRoundActive() then
        Library:Notify("Round is not active (Lobby) ", 2.5)
        return
    end
    if not HasTool(LocalPlayer, "Knife") then
        Library:Notify("You must be Murderer to use Kill All ", 2.5)
        return
    end

    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not root or not hum or hum.Health <= 0 then return end

    KillAllRunning = true

    local knife = char:FindFirstChild("Knife")
    if not knife then
        local bp = LocalPlayer:FindFirstChild("Backpack")
        local bpKnife = bp and bp:FindFirstChild("Knife")
        if bpKnife then
            hum:EquipTool(bpKnife)
            task.wait(0.1)
            knife = char:FindFirstChild("Knife")
        end
    end

    local frontCF = root.CFrame * CFrame.new(0, 0, -2.5)
    local broughtRoots = {}

    for _, plr in ipairs(Players:GetPlayers()) do
        if Unloaded or not IsRoundActive() then break end
        if plr ~= LocalPlayer then
            local tChar = plr.Character
            local tRoot = tChar and tChar:FindFirstChild("HumanoidRootPart")
            local tHum = tChar and tChar:FindFirstChildOfClass("Humanoid")
            if tRoot and tHum and tHum.Health > 0 then
                tRoot.Anchored = true
                tRoot.CanCollide = false
                tRoot.CFrame = frontCF
                table.insert(broughtRoots, tRoot)
            end
        end
    end

    local handle = knife and knife:FindFirstChild("Handle")
    for _ = 1, 3 do
        if Unloaded or not IsRoundActive() then break end
        for _, tRoot in ipairs(broughtRoots) do
            if tRoot and tRoot.Parent then
                tRoot.CFrame = root.CFrame * CFrame.new(0, 0, -2.5)
                if handle and firetouchinterest then
                    pcall(function()
                        firetouchinterest(handle, tRoot, 0)
                        firetouchinterest(handle, tRoot, 1)
                    end)
                end
            end
        end
        if knife and knife.Parent == char then
            pcall(function() knife:Activate() end)
        end
        task.wait(0.18)
    end

    for _, tRoot in ipairs(broughtRoots) do
        if tRoot and tRoot.Parent then
            tRoot.Anchored = false
        end
    end

    KillAllRunning = false
end

CombatLeft:AddButton({
    Text = "Kill All (Round Only) ",
    Func = function()
        task.spawn(RunKillAll)
    end,
})

CombatLeft:AddToggle("AutoKillAll", {
    Text = "Auto Kill All (Loop)",
    Default = false,
    Tooltip = "Teleports to all players when Murderer during an active round",
})

local CoinBox = Tabs.Combat:AddLeftGroupbox("Winter Coin Farm")

CoinBox:AddToggle("CoinFarm", {
    Text = "Winter Coin Farm (Under Map)",
    Default = false,
    Tooltip = "Flies under the map to the nearest Winter Coin / SnowToken until limit, then respawns",
})

CoinBox:AddSlider("CoinFarmSpeed", {
    Text = "Fly Speed",
    Default = 34,
    Min = 15,
    Max = 70,
    Rounding = 0,
    Compact = true,
})

CoinBox:AddSlider("CoinFarmLimit", {
    Text = "Coin Limit (Respawn)",
    Default = 40,
    Min = 10,
    Max = 50,
    Rounding = 0,
    Compact = true,
})

local CoinFarmStatus = CoinBox:AddLabel("Winter Coins: 0 / 40")

local TweenService = game:GetService("TweenService")
local FarmedCount = 0
local TouchedCoins = {}
local ActiveCoinTween = nil

local function FindCoinContainers()
    local list = {}
    for _, obj in ipairs(Workspace:GetDescendants()) do
        local n = obj.Name:lower()
        if n == "coincontainer" or n == "tokencontainer" or n == "wintercoins" or n == "snowtokens" then
            table.insert(list, obj)
        end
    end
    return list
end

local function GetCoinTouchPart(obj)
    if obj:IsA("BasePart") then
        if obj:GetAttribute("Collected") == true then return nil end
        local hasTouch = obj:FindFirstChildOfClass("TouchTransmitter") ~= nil
        local hasVisibleChild = false
        for _, d in ipairs(obj:GetChildren()) do
            if d:IsA("BasePart") and d.Transparency < 1 then
                hasVisibleChild = true
                break
            end
        end
        if hasTouch or obj.Transparency < 1 or hasVisibleChild then
            return obj
        end
    elseif obj:IsA("Model") then
        if obj:GetAttribute("Collected") == true then return nil end
        local touch = obj:FindFirstChildWhichIsA("TouchTransmitter", true)
        if touch and touch.Parent and touch.Parent:IsA("BasePart") then
            return touch.Parent
        end
        for _, d in ipairs(obj:GetDescendants()) do
            if d:IsA("BasePart") and d.Transparency < 1 then
                return d
            end
        end
    end
    return nil
end

local function FindNearestWinterCoin(hrp)
    local containers = FindCoinContainers()
    local nearest, bestDist = nil, math.huge

    for _, container in ipairs(containers) do
        for _, child in ipairs(container:GetChildren()) do
            local part = GetCoinTouchPart(child)
            if part and not TouchedCoins[part] then
                local d = (part.Position - hrp.Position).Magnitude
                if d < bestDist then
                    bestDist = d
                    nearest = part
                end
            end
        end
    end

    -- Fallback: scan Workspace directly for SnowToken / Coin_Server / WinterCoin
    if not nearest then
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("BasePart") and not TouchedCoins[obj] then
                local n = obj.Name:lower()
                if (n == "coin_server" or n:find("snowtoken") or n:find("wintercoin") or n:find("snowflake"))
                    and (obj:FindFirstChildOfClass("TouchTransmitter") or obj.Transparency < 1) then
                    local d = (obj.Position - hrp.Position).Magnitude
                    if d < bestDist then
                        bestDist = d
                        nearest = obj
                    end
                end
            end
        end
    end

    return nearest
end

local function ReadMM2CoinBag()
    local pgui = LocalPlayer:FindFirstChild("PlayerGui")
    local mainGui = pgui and pgui:FindFirstChild("MainGUI")
    if not mainGui then return nil end
    for _, d in ipairs(mainGui:GetDescendants()) do
        if d:IsA("TextLabel") then
            local n = d.Name:lower()
            local pn = d.Parent and d.Parent.Name:lower() or ""
            if n:find("coin") or n:find("token") or n:find("snow") or pn:find("coin") or pn:find("token") or pn:find("snow") then
                local num = tonumber(d.Text:match("^(%d+)%s*/%s*%d+$") or d.Text:match("^(%d+)$"))
                if num and num >= 0 and num <= 60 then
                    return num
                end
            end
        end
    end
    return nil
end

TrackConn(LocalPlayer.CharacterAdded:Connect(function()
    FarmedCount = 0
    table.clear(TouchedCoins)
    if ActiveCoinTween then
        pcall(function() ActiveCoinTween:Cancel() end)
        ActiveCoinTween = nil
    end
end))

-- Keep noclip active while Winter Coin Farm is flying under the map
TrackConn(RunService.Stepped:Connect(function()
    if Unloaded or not Toggles.CoinFarm or not Toggles.CoinFarm.Value then return end
    if not CachedRoundActive then return end
    local char = LocalPlayer.Character
    if not char then return end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            part.CanCollide = false
        end
    end
end))

task.spawn(function()
    while not Unloaded do
        if Toggles.CoinFarm.Value and CachedRoundActive then
            local char = LocalPlayer.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            local hum = char and char:FindFirstChildOfClass("Humanoid")

            if hrp and hum and hum.Health > 0 then
                local bagVal = ReadMM2CoinBag()
                local currentCoins = bagVal or FarmedCount
                local limit = Options.CoinFarmLimit.Value
                CoinFarmStatus:SetText(string.format("Winter Coins: %d / %d", currentCoins, limit))

                if currentCoins >= limit then
                    Library:Notify("Reached " .. limit .. " winter coins -- respawning!", 3)
                    hrp.Anchored = false
                    hum.Health = 0
                    FarmedCount = 0
                    table.clear(TouchedCoins)
                    task.wait(3)
                else
                    local nearest = FindNearestWinterCoin(hrp)

                    if nearest and nearest.Parent then
                        local underPos = nearest.Position - Vector3.new(0, 6.5, 0)
                        local dist = (underPos - hrp.Position).Magnitude
                        local dur = math.clamp(dist / Options.CoinFarmSpeed.Value, 0.08, 4)

                        hrp.Anchored = true
                        hrp.AssemblyLinearVelocity = Vector3.zero
                        ActiveCoinTween = TweenService:Create(
                            hrp,
                            TweenInfo.new(dur, Enum.EasingStyle.Linear),
                            { CFrame = CFrame.new(underPos) }
                        )
                        ActiveCoinTween:Play()
                        ActiveCoinTween.Completed:Wait()
                        ActiveCoinTween = nil

                        if not Unloaded and Toggles.CoinFarm.Value and nearest.Parent and hrp.Parent then
                            hrp.Anchored = false
                            hrp.AssemblyLinearVelocity = Vector3.zero
                            hrp.CFrame = CFrame.new(nearest.Position)
                            if firetouchinterest then
                                pcall(function()
                                    firetouchinterest(hrp, nearest, 0)
                                    firetouchinterest(hrp, nearest, 1)
                                end)
                            end
                            TouchedCoins[nearest] = true
                            FarmedCount = FarmedCount + 1
                            task.wait(0.14)
                            if hrp and hrp.Parent then
                                hrp.Anchored = true
                                hrp.CFrame = CFrame.new(nearest.Position - Vector3.new(0, 6.5, 0))
                            end
                        end
                    else
                        hrp.Anchored = false
                        task.wait(0.35)
                    end
                end
            else
                if hrp then hrp.Anchored = false end
                task.wait(0.35)
            end
        else
            if ActiveCoinTween then
                pcall(function() ActiveCoinTween:Cancel() end)
                ActiveCoinTween = nil
            end
            local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if hrp and not CurrentWallNormal then
                hrp.Anchored = false
            end
            CoinFarmStatus:SetText("Winter Coins: 0 / " .. tostring(Options.CoinFarmLimit.Value))
            task.wait(0.4)
        end
        task.wait(0.05)
    end
end)

local CombatRight = Tabs.Combat:AddRightGroupbox("Aimbot")

CombatRight:AddToggle("Aimbot", {
    Text = "Enable Aimbot",
    Default = false,
}):AddKeyPicker("AimbotKey", {
    Default = "Q",
    SyncToggleState = false,
    Mode = "Hold",
    Text = "Aimbot Key",
})

CombatRight:AddDropdown("AimbotTarget", {
    Values = { "Murderer", "Closest Player" },
    Default = 1,
    Multi = false,
    Text = "Target Mode",
})

CombatRight:AddDropdown("AimbotPart", {
    Values = { "Head", "HumanoidRootPart" },
    Default = 1,
    Multi = false,
    Text = "Target Part",
})

CombatRight:AddSlider("AimbotSmoothness", {
    Text = "Aimbot Smoothness",
    Default = 0.25,
    Min = 0.05,
    Max = 1.0,
    Rounding = 2,
    Compact = true,
})

CombatRight:AddToggle("MobileAimbotBtn", {
    Text = "Mobile Aimbot Button",
    Default = false,
    Tooltip = "Shows a cute draggable on-screen button to toggle Aimbot",
})

-- ==========================================
-- ESP TAB (LEFT: CONTROLS | RIGHT: 3D PREVIEW)
-- ==========================================
local EspLeft = Tabs.ESP:AddLeftGroupbox("ESP Settings (Round | 500m)")

EspLeft:AddToggle("NameESP", {
    Text = "Name ESP",
    Default = true,
}):AddColorPicker("NameESPColor", {
    Default = Color3.fromRGB(255, 244, 250),
    Title = "Name ESP Color",
})

EspLeft:AddToggle("BoxESP", {
    Text = "Box ESP",
    Default = true,
}):AddColorPicker("BoxESPColor", {
    Default = Color3.fromRGB(255, 168, 212),
    Title = "Box ESP Color",
})

EspLeft:AddToggle("HealthbarESP", {
    Text = "Healthbar ESP",
    Default = true,
}):AddColorPicker("HealthbarESPColor", {
    Default = Color3.fromRGB(165, 255, 200),
    Title = "Healthbar ESP Color",
})

EspLeft:AddToggle("DistanceESP", {
    Text = "Distance ESP (Studs)",
    Default = true,
}):AddColorPicker("DistanceESPColor", {
    Default = Color3.fromRGB(225, 205, 255),
    Title = "Distance ESP Color",
})

EspLeft:AddToggle("GunESP", {
    Text = "Gun Drop ESP",
    Default = true,
}):AddColorPicker("GunESPColor", {
    Default = Color3.fromRGB(150, 255, 210),
    Title = "Gun ESP Color",
})

EspLeft:AddDivider()

EspLeft:AddToggle("RoleESP", {
    Text = "Role ESP & Glow",
    Default = true,
    Tooltip = "Shows current MM2 role & glow on players and preview",
})

EspLeft:AddLabel("Murderer Color"):AddColorPicker("MurdererColor", {
    Default = Color3.fromRGB(255, 105, 135),
    Title = "Murderer Role Color",
})

EspLeft:AddLabel("Sheriff Color"):AddColorPicker("SheriffColor", {
    Default = Color3.fromRGB(130, 200, 255),
    Title = "Sheriff Role Color",
})

EspLeft:AddLabel("Innocent Color"):AddColorPicker("InnocentColor", {
    Default = Color3.fromRGB(255, 195, 228),
    Title = "Innocent Role Color",
})

EspLeft:AddToggle("EarlyRoleReveal", {
    Text = "Early Role Reveal",
    Default = false,
    Tooltip = "Notifies your role as soon as the server sends it (before the UI popup)",
})

local PosBox = Tabs.ESP:AddLeftGroupbox("ESP Positioning")

PosBox:AddDropdown("NamePos", {
    Values = { "Top", "Bottom", "Left", "Right" },
    Default = 1,
    Multi = false,
    Text = "Name Position",
})

PosBox:AddDropdown("RolePos", {
    Values = { "Top", "Bottom", "Left", "Right" },
    Default = 2,
    Multi = false,
    Text = "Role Position",
})

PosBox:AddDropdown("DistancePos", {
    Values = { "Top", "Bottom", "Left", "Right" },
    Default = 2,
    Multi = false,
    Text = "Distance Position",
})

PosBox:AddDropdown("HealthPos", {
    Values = { "Left", "Right", "Top", "Bottom" },
    Default = 1,
    Multi = false,
    Text = "Healthbar Side",
})

PosBox:AddDropdown("PreviewRole", {
    Values = { "Innocent", "Sheriff", "Murderer" },
    Default = 1,
    Multi = false,
    Text = "Preview Role",
})

-- ==========================================
-- ESP TAB RIGHT: 3D SPINNING AVATAR PREVIEW
-- ==========================================
local PreviewBox = Tabs.ESP:AddRightGroupbox("3D ESP Preview")
PreviewBox:AddLabel("Drag labels or use Positioning ")

local PreviewHolder = Instance.new("Frame")
PreviewHolder.Name = "AngelPreviewHolder"
PreviewHolder.Size = UDim2.new(1, 0, 0, 290)
PreviewHolder.LayoutOrder = 99
PreviewHolder.BackgroundColor3 = Color3.fromRGB(255, 148, 224)
PreviewHolder.BorderSizePixel = 0
PreviewHolder.ClipsDescendants = true
PreviewHolder.Parent = PreviewBox.Container

local PreviewStroke = Instance.new("UIStroke")
PreviewStroke.Color = Color3.fromRGB(92, 62, 86)
PreviewStroke.Thickness = 1
PreviewStroke.Parent = PreviewHolder

local PreviewCorner = Instance.new("UICorner")
PreviewCorner.CornerRadius = UDim.new(0, 4)
PreviewCorner.Parent = PreviewHolder

local Viewport = Instance.new("ViewportFrame")
Viewport.Name = "AvatarViewport"
Viewport.Size = UDim2.fromScale(1, 1)
Viewport.BackgroundTransparency = 1
Viewport.LightColor = Color3.fromRGB(255, 240, 248)
Viewport.Ambient = Color3.fromRGB(190, 165, 185)
Viewport.LightDirection = Vector3.new(-1, -1, -1)
Viewport.Parent = PreviewHolder

local PreviewWorld = Instance.new("WorldModel")
PreviewWorld.Parent = Viewport

local PreviewCam = Instance.new("Camera")
PreviewCam.FieldOfView = 40
PreviewCam.Parent = Viewport
Viewport.CurrentCamera = PreviewCam

local PreviewModel = nil
local PreviewCenterOffset = CFrame.new()
local PreviewSpinAngle = 0

local function BuildPreviewAvatar()
    if PreviewModel then
        PreviewModel:Destroy()
        PreviewModel = nil
    end

    local ok, rig = pcall(function()
        return Players:CreateHumanoidModelFromUserId(LocalPlayer.UserId)
    end)

    if not ok or not rig then
        local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
        if char then
            local prevArch = char.Archivable
            char.Archivable = true
            rig = char:Clone()
            char.Archivable = prevArch
        end
    end

    if rig then
        rig.Name = "AngelPreviewRig"
        for _, d in ipairs(rig:GetDescendants()) do
            if d:IsA("Script") or d:IsA("LocalScript") then
                d:Destroy()
            elseif d:IsA("BasePart") then
                d.Anchored = true
                d.CanCollide = false
            end
        end
        rig.Parent = PreviewWorld
        PreviewModel = rig

        local root = rig:FindFirstChild("HumanoidRootPart") or rig.PrimaryPart or rig:FindFirstChildWhichIsA("BasePart")
        if root then
            rig.PrimaryPart = root
        end

        local cf, size = rig:GetBoundingBox()
        PreviewCenterOffset = CFrame.new(-cf.Position) * rig:GetPivot()
        rig:PivotTo(PreviewCenterOffset)

        local dist = math.clamp(math.max(size.Y, size.X) * 1.35, 3.2, 12)
        PreviewCam.CFrame = CFrame.new(Vector3.new(0, 0, dist), Vector3.new(0, 0, 0))
    end
end

task.spawn(BuildPreviewAvatar)

PreviewBox:AddButton({
    Text = "Reload 3D Avatar ",
    Func = function()
        task.spawn(BuildPreviewAvatar)
    end,
})

local BoxFrame = Instance.new("Frame")
BoxFrame.Name = "PreviewBoxESP"
BoxFrame.Size = UDim2.new(0, 108, 0, 185)
BoxFrame.Position = UDim2.new(0.5, -54, 0.5, -92)
BoxFrame.BackgroundTransparency = 1
BoxFrame.ZIndex = 3
BoxFrame.Parent = PreviewHolder

local BoxOutline = Instance.new("UIStroke")
BoxOutline.Thickness = 1.5
BoxOutline.Color = Options.BoxESPColor.Value
BoxOutline.Parent = BoxFrame

local HealthBG = Instance.new("Frame")
HealthBG.Name = "PreviewHealthBG"
HealthBG.BackgroundColor3 = Color3.fromRGB(15, 10, 18)
HealthBG.BorderSizePixel = 0
HealthBG.ZIndex = 3
HealthBG.Parent = PreviewHolder

local HealthFill = Instance.new("Frame")
HealthFill.Name = "PreviewHealthFill"
HealthFill.BorderSizePixel = 0
HealthFill.Size = UDim2.fromScale(1, 0.85)
HealthFill.Position = UDim2.fromScale(0, 0.15)
HealthFill.ZIndex = 4
HealthFill.Parent = HealthBG

local function MakePreviewLabel(name, text)
    local lbl = Instance.new("TextLabel")
    lbl.Name = name
    lbl.Size = UDim2.new(0, 130, 0, 18)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 12
    lbl.Text = text
    lbl.TextStrokeTransparency = 0.35
    lbl.Active = true
    lbl.ZIndex = 5
    lbl.Parent = PreviewHolder
    return lbl
end

local PreviewNameLbl = MakePreviewLabel("PreviewName", LocalPlayer.Name)
local PreviewRoleLbl = MakePreviewLabel("PreviewRole", "[Innocent]")
local PreviewDistLbl = MakePreviewLabel("PreviewDist", "24 studs")

local CustomOffsets = { Name = nil, Role = nil, Dist = nil }

local function MakeDraggableLabel(lbl, key)
    local dragging = false
    local dragStart, startPos
    lbl.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = lbl.Position
        end
    end)
    TrackConn(UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStart
            local newPos = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
            lbl.Position = newPos
            CustomOffsets[key] = newPos
        end
    end))
    TrackConn(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end))
end

MakeDraggableLabel(PreviewNameLbl, "Name")
MakeDraggableLabel(PreviewRoleLbl, "Role")
MakeDraggableLabel(PreviewDistLbl, "Dist")

Options.NamePos:OnChanged(function() CustomOffsets.Name = nil end)
Options.RolePos:OnChanged(function() CustomOffsets.Role = nil end)
Options.DistancePos:OnChanged(function() CustomOffsets.Dist = nil end)

pcall(function()
    PreviewBox:Resize()
end)

local function GetSlotPosition(posName, stackIndex)
    local bx, by = BoxFrame.Position.X.Offset, BoxFrame.Position.Y.Offset
    local bw, bh = BoxFrame.Size.X.Offset, BoxFrame.Size.Y.Offset
    local cx = bx + (bw / 2) - 65

    if posName == "Top" then
        return UDim2.new(0.5, cx, 0.5, by - 20 - (stackIndex * 16)), Enum.TextXAlignment.Center
    elseif posName == "Bottom" then
        return UDim2.new(0.5, cx, 0.5, by + bh + 4 + (stackIndex * 16)), Enum.TextXAlignment.Center
    elseif posName == "Left" then
        return UDim2.new(0.5, bx - 138, 0.5, by + (stackIndex * 18)), Enum.TextXAlignment.Right
    else
        return UDim2.new(0.5, bx + bw + 8, 0.5, by + (stackIndex * 18)), Enum.TextXAlignment.Left
    end
end

local function GetRoleColor(role)
    if role == "Murderer" then
        return Options.MurdererColor.Value
    elseif role == "Sheriff" then
        return Options.SheriffColor.Value
    end
    return Options.InnocentColor.Value
end

-- ==========================================
-- VISUALS TAB (WORLD, CHARACTER, WEATHER, AUDIO, AURA)
-- ==========================================
local OriginalLighting = {
    Ambient = Lighting.Ambient,
    OutdoorAmbient = Lighting.OutdoorAmbient,
    Brightness = Lighting.Brightness,
    ClockTime = Lighting.ClockTime,
    FogColor = Lighting.FogColor,
    FogStart = Lighting.FogStart,
    FogEnd = Lighting.FogEnd,
}

local WorldBox = Tabs.Visuals:AddLeftGroupbox("World & Lighting")

WorldBox:AddToggle("AmbienceEnabled", {
    Text = "Ambience",
    Default = false,
}):AddColorPicker("AmbientColor", {
    Default = Color3.fromRGB(255, 195, 228),
    Title = "Ambient Color",
})

WorldBox:AddLabel("Outdoor Ambient"):AddColorPicker("OutdoorAmbientColor", {
    Default = Color3.fromRGB(220, 180, 225),
    Title = "Outdoor Ambient",
})

WorldBox:AddDivider()

WorldBox:AddToggle("AtmosphereEnabled", {
    Text = "Atmosphere",
    Default = false,
}):AddColorPicker("AtmosColor", {
    Default = Color3.fromRGB(255, 200, 230),
    Title = "Atmosphere Color",
})

WorldBox:AddLabel("Atmosphere Decay"):AddColorPicker("AtmosDecay", {
    Default = Color3.fromRGB(160, 120, 165),
    Title = "Atmosphere Decay",
})

WorldBox:AddSlider("AtmosDensity", {
    Text = "Atmosphere Density",
    Default = 0.35,
    Min = 0,
    Max = 1,
    Rounding = 2,
    Compact = true,
})

WorldBox:AddSlider("AtmosHaze", {
    Text = "Atmosphere Haze",
    Default = 2,
    Min = 0,
    Max = 10,
    Rounding = 1,
    Compact = true,
})

WorldBox:AddSlider("AtmosGlare", {
    Text = "Atmosphere Glare",
    Default = 0.2,
    Min = 0,
    Max = 10,
    Rounding = 1,
    Compact = true,
})

WorldBox:AddDivider()

WorldBox:AddToggle("SunRaysEnabled", {
    Text = "Sun Rays",
    Default = false,
})

WorldBox:AddSlider("SunRaysIntensity", {
    Text = "Sun Rays Intensity",
    Default = 0.25,
    Min = 0,
    Max = 1,
    Rounding = 2,
    Compact = true,
})

WorldBox:AddSlider("SunRaysSpread", {
    Text = "Sun Rays Spread",
    Default = 0.6,
    Min = 0,
    Max = 1,
    Rounding = 2,
    Compact = true,
})

WorldBox:AddDivider()

WorldBox:AddToggle("ColorCorrEnabled", {
    Text = "Color Correction",
    Default = false,
}):AddColorPicker("CCTintColor", {
    Default = Color3.fromRGB(255, 225, 240),
    Title = "Tint Color",
})

WorldBox:AddSlider("CCBrightness", {
    Text = "Brightness",
    Default = 0.05,
    Min = -1,
    Max = 1,
    Rounding = 2,
    Compact = true,
})

WorldBox:AddSlider("CCContrast", {
    Text = "Contrast",
    Default = 0.1,
    Min = -1,
    Max = 1,
    Rounding = 2,
    Compact = true,
})

WorldBox:AddSlider("CCSaturation", {
    Text = "Saturation",
    Default = 0.15,
    Min = -1,
    Max = 1,
    Rounding = 2,
    Compact = true,
})

WorldBox:AddDivider()

WorldBox:AddToggle("FogEnabled", {
    Text = "Custom Fog",
    Default = false,
}):AddColorPicker("FogColor", {
    Default = Color3.fromRGB(255, 200, 232),
    Title = "Fog Color",
})

WorldBox:AddSlider("FogStart", {
    Text = "Fog Start",
    Default = 0,
    Min = 0,
    Max = 500,
    Rounding = 0,
    Compact = true,
})

WorldBox:AddSlider("FogEnd", {
    Text = "Fog End",
    Default = 450,
    Min = 20,
    Max = 2000,
    Rounding = 0,
    Compact = true,
})

-- Lighting Instances (Angel-owned)
local AngelAtmos = Instance.new("Atmosphere")
AngelAtmos.Name = "AngelAtmosphere"

local AngelSunRays = Instance.new("SunRaysEffect")
AngelSunRays.Name = "AngelSunRays"

local AngelCC = Instance.new("ColorCorrectionEffect")
AngelCC.Name = "AngelColorCorrection"

local function ApplyWorldVisuals()
    if Unloaded then return end

    if Toggles.AmbienceEnabled.Value then
        Lighting.Ambient = Options.AmbientColor.Value
        Lighting.OutdoorAmbient = Options.OutdoorAmbientColor.Value
    else
        Lighting.Ambient = OriginalLighting.Ambient
        Lighting.OutdoorAmbient = OriginalLighting.OutdoorAmbient
    end

    if Toggles.AtmosphereEnabled.Value then
        AngelAtmos.Parent = Lighting
        AngelAtmos.Color = Options.AtmosColor.Value
        AngelAtmos.Decay = Options.AtmosDecay.Value
        AngelAtmos.Density = Options.AtmosDensity.Value
        AngelAtmos.Haze = Options.AtmosHaze.Value
        AngelAtmos.Glare = Options.AtmosGlare.Value
    else
        AngelAtmos.Parent = nil
    end

    if Toggles.SunRaysEnabled.Value then
        AngelSunRays.Parent = Lighting
        AngelSunRays.Intensity = Options.SunRaysIntensity.Value
        AngelSunRays.Spread = Options.SunRaysSpread.Value
    else
        AngelSunRays.Parent = nil
    end

    if Toggles.ColorCorrEnabled.Value then
        AngelCC.Parent = Lighting
        AngelCC.TintColor = Options.CCTintColor.Value
        AngelCC.Brightness = Options.CCBrightness.Value
        AngelCC.Contrast = Options.CCContrast.Value
        AngelCC.Saturation = Options.CCSaturation.Value
    else
        AngelCC.Parent = nil
    end

    if Toggles.FogEnabled.Value then
        Lighting.FogColor = Options.FogColor.Value
        Lighting.FogStart = Options.FogStart.Value
        Lighting.FogEnd = Options.FogEnd.Value
    else
        Lighting.FogColor = OriginalLighting.FogColor
        Lighting.FogStart = OriginalLighting.FogStart
        Lighting.FogEnd = OriginalLighting.FogEnd
    end
end

for _, flag in ipairs({ "AmbienceEnabled", "AtmosphereEnabled", "SunRaysEnabled", "ColorCorrEnabled", "FogEnabled" }) do
    Toggles[flag]:OnChanged(ApplyWorldVisuals)
end
for _, flag in ipairs({
    "AmbientColor", "OutdoorAmbientColor",
    "AtmosColor", "AtmosDecay", "AtmosDensity", "AtmosHaze", "AtmosGlare",
    "SunRaysIntensity", "SunRaysSpread",
    "CCTintColor", "CCBrightness", "CCContrast", "CCSaturation",
    "FogColor", "FogStart", "FogEnd",
}) do
    Options[flag]:OnChanged(ApplyWorldVisuals)
end

-- Weather & Background Noise (Left Groupbox)
local WeatherBox = Tabs.Visuals:AddLeftGroupbox("Weather & Ambience Audio")

WeatherBox:AddToggle("WeatherEnabled", {
    Text = "Weather",
    Default = false,
}):AddColorPicker("WeatherColor", {
    Default = Color3.fromRGB(255, 255, 255),
    Title = "Weather Color",
})

WeatherBox:AddDropdown("WeatherType", {
    Values = { "light rain", "rain", "snow" },
    Default = 2,
    Multi = false,
    Text = "Weather Type",
})

WeatherBox:AddSlider("WeatherRate", {
    Text = "Weather Rate %",
    Default = 100,
    Min = 1,
    Max = 100,
    Rounding = 0,
    Compact = true,
})

local weather_part = nil
local weather_particle = nil

local weather_types = {
    ["rain"] = {
        Speed = NumberRange.new(60, 60),
        LockedToPart = true,
        Rate = 600,
        Texture = "rbxassetid://1822883048",
        EmissionDirection = Enum.NormalId.Bottom,
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.25, 0.7842668294906616),
            NumberSequenceKeypoint.new(0.75, 0.7842668294906616),
            NumberSequenceKeypoint.new(1, 1),
        }),
        Lifetime = NumberRange.new(0.800000011920929, 0.800000011920929),
        LightEmission = 0.05000000074505806,
        LightInfluence = 0.8999999761581421,
        Orientation = Enum.ParticleOrientation.FacingCameraWorldUp,
        Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 10),
            NumberSequenceKeypoint.new(1, 10),
        }),
    },
    ["snow"] = {
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.7374999523162842),
            NumberSequenceKeypoint.new(0.973, 0.768750011920929),
            NumberSequenceKeypoint.new(1, 1),
        }),
        Texture = "http://www.roblox.com/asset/?id=99851851",
        SpreadAngle = Vector2.new(50, 50),
        Speed = NumberRange.new(30, 30),
        LightEmission = 0.5,
        Rate = 1000,
        EmissionDirection = Enum.NormalId.Bottom,
        Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.33096909523010254),
            NumberSequenceKeypoint.new(0.551, 0.40189146995544434),
            NumberSequenceKeypoint.new(1, 0.33096909523010254),
        }),
    },
    ["light rain"] = {
        LockedToPart = true,
        Rate = 500,
        Squash = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 3),
            NumberSequenceKeypoint.new(1, 3),
        }),
        LightInfluence = 0.30000001192092896,
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0),
            NumberSequenceKeypoint.new(0.435, 0),
            NumberSequenceKeypoint.new(1, 0),
        }),
        Texture = "rbxasset://textures/particles/sparkles_main.dds",
        Speed = NumberRange.new(30, 50),
        Lifetime = NumberRange.new(9, 9),
        LightEmission = 0.5,
        Brightness = 2,
        EmissionDirection = Enum.NormalId.Bottom,
        Orientation = Enum.ParticleOrientation.FacingCameraWorldUp,
        Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.20000000298023224),
            NumberSequenceKeypoint.new(1, 0.20000000298023224),
        }),
    },
}

local function RebuildWeather()
    if weather_part then
        weather_part:Destroy()
        weather_part = nil
        weather_particle = nil
    end
    if not Toggles.WeatherEnabled.Value then return end

    weather_part = Instance.new("Part")
    weather_part.Size = Vector3.new(40, 40, 85)
    weather_part.CanCollide = false
    weather_part.CanQuery = false
    weather_part.Massless = true
    weather_part.CastShadow = false
    weather_part.Transparency = 1
    weather_part.Anchored = true
    weather_part.Name = "AngelWeatherPart"
    weather_part.Parent = Workspace

    local wType = Options.WeatherType.Value
    local data = weather_types[wType]
    weather_particle = Instance.new("ParticleEmitter")
    for k, v in pairs(data) do
        weather_particle[k] = v
    end
    weather_particle.Rate = 1000 * (Options.WeatherRate.Value / 100)
    weather_particle.Color = ColorSequence.new(Options.WeatherColor.Value)
    weather_particle.Parent = weather_part
end

Toggles.WeatherEnabled:OnChanged(RebuildWeather)
Options.WeatherType:OnChanged(RebuildWeather)
Options.WeatherColor:OnChanged(function(c)
    if weather_particle then
        weather_particle.Color = ColorSequence.new(c)
    end
end)
Options.WeatherRate:OnChanged(function(val)
    local rate = 1000 * (val / 100)
    if weather_particle then
        weather_particle.Rate = rate
    end
    for k in pairs(weather_types) do
        weather_types[k].Rate = rate
    end
end)

WeatherBox:AddDivider()

WeatherBox:AddToggle("BgNoiseEnabled", {
    Text = "Background Noise",
    Default = false,
})

WeatherBox:AddDropdown("BgNoiseSound", {
    Values = { "windy winter", "thunderstorm", "light rain", "night", "day" },
    Default = 4,
    Multi = false,
    Text = "Noise Sound",
})

WeatherBox:AddSlider("BgNoiseVolume", {
    Text = "Noise Volume %",
    Default = 25,
    Min = 0,
    Max = 100,
    Rounding = 0,
    Compact = true,
})

local bgSounds = {
    ["windy winter"] = "rbxassetid://6046340391",
    ["light rain"] = "rbxassetid://18862087062",
    ["thunderstorm"] = "rbxassetid://4305545740",
    ["night"] = "rbxassetid://179507208",
    ["day"] = "rbxassetid://6189453706",
}
local activeBgSound = nil

local function UpdateBgNoise()
    if activeBgSound then
        activeBgSound:Destroy()
        activeBgSound = nil
    end
    if not Toggles.BgNoiseEnabled.Value then return end

    activeBgSound = Instance.new("Sound")
    activeBgSound.Name = "AngelBgNoise"
    activeBgSound.SoundId = bgSounds[Options.BgNoiseSound.Value]
    activeBgSound.Volume = Options.BgNoiseVolume.Value / 65
    activeBgSound.Looped = true
    activeBgSound.Parent = GetGuiParent()
    activeBgSound:Play()
end

Toggles.BgNoiseEnabled:OnChanged(UpdateBgNoise)
Options.BgNoiseSound:OnChanged(function(val)
    if activeBgSound then
        activeBgSound.SoundId = bgSounds[val]
        activeBgSound:Stop()
        activeBgSound:Play()
    end
end)
Options.BgNoiseVolume:OnChanged(function(val)
    if activeBgSound then
        activeBgSound.Volume = val / 65
    end
end)

-- ==========================================
-- VISUALS RIGHT: CHARACTER MATERIAL & AURA
-- ==========================================
local CharBox = Tabs.Visuals:AddRightGroupbox("Character Material")

CharBox:AddToggle("CharMaterial", {
    Text = "Character Material",
    Default = false,
}):AddColorPicker("CharMatColor", {
    Default = Color3.fromRGB(255, 168, 212),
    Title = "Character Material Color",
})

CharBox:AddDropdown("CharMatType", {
    Values = { "ForceField", "Glow", "Water" },
    Default = 1,
    Multi = false,
    Text = "Material Style",
})

CharBox:AddSlider("CharMatTransp", {
    Text = "Water / Glass Transparency",
    Default = 0.35,
    Min = 0,
    Max = 0.85,
    Rounding = 2,
    Compact = true,
})

local SavedCharParts = {}
local SavedCharClothing = {}
local SavedCharDecals = {}
local SavedSurfaceApps = {}
local WaterRippleTextures = {}
local CharMatHighlight = nil

local function ClearWaterRipples()
    for _, tex in ipairs(WaterRippleTextures) do
        if tex and tex.Parent then
            tex:Destroy()
        end
    end
    table.clear(WaterRippleTextures)
end

local function RestoreCharacterMaterial()
    ClearWaterRipples()
    for part, data in pairs(SavedCharParts) do
        if part and part.Parent then
            part.Material = data.Material
            part.Color = data.Color
            part.Reflectance = data.Reflectance
            part.Transparency = data.Transparency
            part.CastShadow = data.CastShadow
            if part:IsA("MeshPart") and data.TextureID ~= nil then
                part.TextureID = data.TextureID
            end
        end
    end
    table.clear(SavedCharParts)

    for item, origTex in pairs(SavedCharClothing) do
        if item and item.Parent then
            if item:IsA("Shirt") then
                item.ShirtTemplate = origTex
            elseif item:IsA("Pants") then
                item.PantsTemplate = origTex
            elseif item:IsA("ShirtGraphic") then
                item.Graphic = origTex
            end
        end
    end
    table.clear(SavedCharClothing)

    for decal, origTransp in pairs(SavedCharDecals) do
        if decal and decal.Parent then
            decal.Transparency = origTransp
        end
    end
    table.clear(SavedCharDecals)

    for sa, origParent in pairs(SavedSurfaceApps) do
        if sa and origParent and origParent.Parent then
            sa.Parent = origParent
        end
    end
    table.clear(SavedSurfaceApps)

    if CharMatHighlight then
        CharMatHighlight:Destroy()
        CharMatHighlight = nil
    end
end

local function ApplyCharacterMaterial()
    local char = LocalPlayer.Character
    if not char then return end

    if not Toggles.CharMaterial.Value then
        RestoreCharacterMaterial()
        return
    end

    local style = Options.CharMatType.Value
    local col = Options.CharMatColor.Value
    local waterTransp = Options.CharMatTransp.Value

    -- Restore clothing/decals & ripples first if switching away from Water
    if style ~= "Water" then
        ClearWaterRipples()
        for item, origTex in pairs(SavedCharClothing) do
            if item and item.Parent then
                if item:IsA("Shirt") then item.ShirtTemplate = origTex
                elseif item:IsA("Pants") then item.PantsTemplate = origTex
                elseif item:IsA("ShirtGraphic") then item.Graphic = origTex end
            end
        end
        table.clear(SavedCharClothing)
        for decal, origTransp in pairs(SavedCharDecals) do
            if decal and decal.Parent then decal.Transparency = origTransp end
        end
        table.clear(SavedCharDecals)
        for sa, origParent in pairs(SavedSurfaceApps) do
            if sa and origParent and origParent.Parent then sa.Parent = origParent end
        end
        table.clear(SavedSurfaceApps)
    end

    for _, desc in ipairs(char:GetDescendants()) do
        if desc:IsA("BasePart") and desc.Name ~= "HumanoidRootPart" then
            if not SavedCharParts[desc] then
                SavedCharParts[desc] = {
                    Material = desc.Material,
                    Color = desc.Color,
                    Reflectance = desc.Reflectance,
                    Transparency = desc.Transparency,
                    CastShadow = desc.CastShadow,
                    TextureID = desc:IsA("MeshPart") and desc.TextureID or nil,
                }
            end

            if style == "ForceField" then
                desc.Material = Enum.Material.ForceField
                desc.Color = col
                desc.Reflectance = 0.35
                desc.Transparency = 0.15
                desc.CastShadow = SavedCharParts[desc].CastShadow
                if desc:IsA("MeshPart") and SavedCharParts[desc].TextureID ~= nil then
                    desc.TextureID = SavedCharParts[desc].TextureID
                end
            elseif style == "Glow" then
                desc.Material = Enum.Material.Neon
                desc.Color = col
                desc.Reflectance = 0
                desc.Transparency = 0
                desc.CastShadow = SavedCharParts[desc].CastShadow
                if desc:IsA("MeshPart") and SavedCharParts[desc].TextureID ~= nil then
                    desc.TextureID = SavedCharParts[desc].TextureID
                end
            elseif style == "Water" then
                desc.Material = Enum.Material.Glass
                desc.Color = col
                desc.Reflectance = 1
                desc.Transparency = waterTransp
                desc.CastShadow = false
                if desc:IsA("MeshPart") then
                    desc.TextureID = ""
                end
                if not desc:FindFirstChild("AngelWaterRipple_Top") then
                    for _, face in ipairs({ Enum.NormalId.Top, Enum.NormalId.Front, Enum.NormalId.Back, Enum.NormalId.Left, Enum.NormalId.Right }) do
                        local tex = Instance.new("Texture")
                        tex.Name = "AngelWaterRipple_" .. face.Name
                        tex.Face = face
                        tex.Texture = "rbxasset://textures/water/normal_01.dds"
                        tex.Color3 = col:Lerp(Color3.fromRGB(255, 255, 255), 0.85)
                        tex.Transparency = 0.38
                        tex.StudsPerTileU = 1.4
                        tex.StudsPerTileV = 1.4
                        tex.Parent = desc
                        table.insert(WaterRippleTextures, tex)
                    end
                end
            end
        elseif style == "Water" then
            if desc:IsA("Shirt") then
                if not SavedCharClothing[desc] then SavedCharClothing[desc] = desc.ShirtTemplate end
                desc.ShirtTemplate = ""
            elseif desc:IsA("Pants") then
                if not SavedCharClothing[desc] then SavedCharClothing[desc] = desc.PantsTemplate end
                desc.PantsTemplate = ""
            elseif desc:IsA("ShirtGraphic") then
                if not SavedCharClothing[desc] then SavedCharClothing[desc] = desc.Graphic end
                desc.Graphic = ""
            elseif desc:IsA("Decal") then
                if not SavedCharDecals[desc] then SavedCharDecals[desc] = desc.Transparency end
                desc.Transparency = 1
            elseif desc:IsA("SurfaceAppearance") then
                if not SavedSurfaceApps[desc] then SavedSurfaceApps[desc] = desc.Parent end
                desc.Parent = nil
            end
        end
    end

    if style == "ForceField" or style == "Water" then
        if not CharMatHighlight or CharMatHighlight.Parent ~= char then
            if CharMatHighlight then CharMatHighlight:Destroy() end
            CharMatHighlight = Instance.new("Highlight")
            CharMatHighlight.Name = "AngelCharMatHL"
            CharMatHighlight.DepthMode = Enum.HighlightDepthMode.Occluded
            CharMatHighlight.Parent = char
        end
        if style == "Water" then
            CharMatHighlight.FillTransparency = 1
            CharMatHighlight.OutlineTransparency = 0.15
            CharMatHighlight.OutlineColor = col:Lerp(Color3.fromRGB(255, 255, 255), 0.75)
        else
            CharMatHighlight.FillTransparency = 0.72
            CharMatHighlight.OutlineTransparency = 0.1
            CharMatHighlight.FillColor = col
            CharMatHighlight.OutlineColor = col:Lerp(Color3.fromRGB(255, 255, 255), 0.5)
        end
    elseif CharMatHighlight then
        CharMatHighlight:Destroy()
        CharMatHighlight = nil
    end
end

Toggles.CharMaterial:OnChanged(ApplyCharacterMaterial)
Options.CharMatColor:OnChanged(ApplyCharacterMaterial)
Options.CharMatType:OnChanged(ApplyCharacterMaterial)
Options.CharMatTransp:OnChanged(ApplyCharacterMaterial)

-- Particle Aura (ported from snippet)
local AuraBox = Tabs.Visuals:AddRightGroupbox("Character Aura")

local effect_names = {
    "Beams", "Celestial", "Circulation", "Electricity", "Flow", "Fog", "Gate",
    "Gemini", "Godly", "Halo", "Heavenly", "Leaves", "Light", "Mist",
    "Radiance", "Reflection", "Ribbon", "Ring", "Ropes", "Sakura Whirl",
    "Sakura", "Slashes", "Smoke", "Specs", "Sun", "Tornado", "Triangles",
    "Uplift", "Void", "Waterfall", "Whirl", "Wings",
}

AuraBox:AddToggle("ParticleAura", {
    Text = "Character Effects (Aura)",
    Default = false,
}):AddColorPicker("AuraColor", {
    Default = Color3.fromRGB(133, 220, 255),
    Title = "Aura Color",
})

AuraBox:AddDropdown("AuraParticles", {
    Values = effect_names,
    Default = { "Wings" },
    Multi = true,
    Text = "Aura Particles",
})

local particle_auras = {}
local aura_states = {}

local function FetchAuraTemplate(name)
    if particle_auras[name] then return particle_auras[name] end
    if not (writefile and getcustomasset and delfile) then return nil end
    local ok, result = pcall(function()
        local url = "https://raw.githubusercontent.com/cardsense0/yalex/main/fx/" .. name:gsub(" ", "%%20") .. ".rbxm"
        local data = game:HttpGet(url)
        local temp_name = "angel_aura_" .. tostring(math.random(1000000, 9999999)) .. ".rbxm"
        writefile(temp_name, data)
        local obj = game:GetObjects(getcustomasset(temp_name))[1]
        delfile(temp_name)
        return obj
    end)
    if ok and result then
        particle_auras[name] = result
        return result
    end
    return nil
end

local ground_auras = {
    ["Light"] = true, ["Radiance"] = true, ["Sakura Whirl"] = true,
    ["Tornado"] = true, ["Void"] = true, ["Whirl"] = true,
}

local function ClearAuraState(char)
    local st = aura_states[char]
    if not st then return end
    for _, p in ipairs(st.particles) do
        if p then p:Destroy() end
    end
    table.clear(st.particles)
    if st.render_conn then
        st.render_conn:Disconnect()
        st.render_conn = nil
    end
end

local function ApplyCharacterAura(char)
    if not char then return end
    if not aura_states[char] then
        aura_states[char] = { particles = {}, render_conn = nil }
        aura_states[char].cleanup_conn = char.AncestryChanged:Connect(function(_, parent)
            if not parent then
                ClearAuraState(char)
                if aura_states[char] and aura_states[char].cleanup_conn then
                    aura_states[char].cleanup_conn:Disconnect()
                end
                aura_states[char] = nil
            end
        end)
    end

    ClearAuraState(char)
    if not Toggles.ParticleAura.Value then return end

    local selected = Options.AuraParticles.Value
    local active_names = {}
    for name, isOn in pairs(selected) do
        if isOn then
            table.insert(active_names, name)
        end
    end
    if #active_names == 0 then return end

    local part_map = {}
    for _, part in ipairs(char:GetChildren()) do
        if part:IsA("BasePart") then
            part_map[part.Name:lower()] = part
        end
    end

    local function find_matching_part(target_name)
        local target_lower = target_name:lower()
        if part_map[target_lower] then return part_map[target_lower] end
        local keywords = {
            ["head"] = { "head" },
            ["torso"] = { "torso", "upper torso", "lower torso", "uppertorso", "lowertorso" },
            ["humanoidrootpart"] = { "humanoidrootpart", "root" },
            ["lefthand"] = { "left hand", "lefthand" },
            ["righthand"] = { "right hand", "righthand" },
            ["leftarm"] = { "left arm", "leftupperarm", "leftlowerarm" },
            ["rightarm"] = { "right arm", "rightupperarm", "rightlowerarm" },
            ["leftleg"] = { "left leg", "leftupperleg", "leftlowerleg" },
            ["rightleg"] = { "right leg", "rightupperleg", "rightlowerleg" },
        }
        for key, aliases in pairs(keywords) do
            if target_lower:find(key) then
                for _, alias in ipairs(aliases) do
                    if part_map[alias] then return part_map[alias] end
                end
            end
        end
        return nil
    end

    local state = aura_states[char]
    local ground_parts = {}
    local color_value = Options.AuraColor.Value
    local color_seq = ColorSequence.new(color_value)

    for _, name in ipairs(active_names) do
        local template = FetchAuraTemplate(name)
        if template then
            local cloned = template:Clone()
            local is_ground = ground_auras[name]

            for _, d in ipairs(cloned:GetDescendants()) do
                if d:IsA("PointLight") then
                    d.Color = color_value
                elseif d:IsA("ParticleEmitter") or d:IsA("Beam") or d:IsA("Trail") then
                    d.Color = color_seq
                end
            end

            for _, part in ipairs(cloned:GetChildren()) do
                local local_part = find_matching_part(part.Name)
                if local_part then
                    local target_parent = local_part
                    if is_ground then
                        local proxy_part = Instance.new("Part")
                        proxy_part.Anchored = true
                        proxy_part.CanCollide = false
                        proxy_part.CanQuery = false
                        proxy_part.Transparency = 1
                        proxy_part.Size = Vector3.new(0, 0, 0)
                        proxy_part.CFrame = CFrame.new(local_part.Position)
                        proxy_part.Parent = Workspace.Terrain
                        table.insert(state.particles, proxy_part)
                        table.insert(ground_parts, { part = proxy_part, target = local_part })
                        target_parent = proxy_part
                    end

                    for _, child in ipairs(part:GetChildren()) do
                        child.Name = "AngelAuraFX"
                        child.Parent = target_parent
                        if is_ground and child:IsA("Attachment") then
                            child.Position = Vector3.new(child.Position.X, 0, child.Position.Z)
                        end
                        table.insert(state.particles, child)
                    end
                end
            end
            cloned:Destroy()
        end
    end

    if #ground_parts > 0 then
        state.render_conn = RunService.RenderStepped:Connect(function()
            local root_part = char:FindFirstChild("HumanoidRootPart")
            if not root_part then return end
            local humanoid = char:FindFirstChildOfClass("Humanoid")
            local hip_height = (humanoid and humanoid.RigType == Enum.HumanoidRigType.R15) and humanoid.HipHeight or 2
            local floor_y = root_part.Position.Y - (root_part.Size.Y / 2 + hip_height)

            for _, data in ipairs(ground_parts) do
                if data.target and data.target.Parent then
                    data.part.CFrame = CFrame.new(data.target.Position.X, floor_y + 0.05, data.target.Position.Z)
                end
            end
        end)
    end
end

Toggles.ParticleAura:OnChanged(function()
    if LocalPlayer.Character then
        task.spawn(ApplyCharacterAura, LocalPlayer.Character)
    end
end)
Options.AuraColor:OnChanged(function()
    if Toggles.ParticleAura.Value and LocalPlayer.Character then
        task.spawn(ApplyCharacterAura, LocalPlayer.Character)
    end
end)
Options.AuraParticles:OnChanged(function()
    if Toggles.ParticleAura.Value and LocalPlayer.Character then
        task.spawn(ApplyCharacterAura, LocalPlayer.Character)
    end
end)

TrackConn(LocalPlayer.CharacterAdded:Connect(function(char)
    task.wait(0.35)
    if Unloaded then return end
    if Toggles.CharMaterial.Value then
        ApplyCharacterMaterial()
    end
    if Toggles.ParticleAura.Value then
        ApplyCharacterAura(char)
    end
    if Toggles.AnimPlayer.Value then
        task.spawn(PlaySelectedAnimation)
    end
    if Toggles.AutoCharSpoof and Toggles.AutoCharSpoof.Value then
        task.spawn(ApplyTargetAvatar, Options.CharUsername.Value)
    end
    if Toggles.HeadlessEnabled and Toggles.HeadlessEnabled.Value then
        task.spawn(ApplyHeadless, true)
    end
    if ReapplyCustomAccessories then
        task.spawn(ReapplyCustomAccessories)
    end
end))

-- Animation Player (Visuals Right)
local AnimBox = Tabs.Visuals:AddRightGroupbox("Animation Player")

AnimBox:AddToggle("AnimPlayer", {
    Text = "Animation Player",
    Default = false,
})

AnimBox:AddDropdown("AnimChoice", {
    Values = {
        "sleep", "floss", "hype",
        "Pinky Up! - KATSEYE",
        "KATSEYE - Animal",
        "Gameboy - KATSEYE",
        "KATSEYE - Debut",
        "KATSEYE - Gabriela",
        "KATSEYE - TOUCH",
        "1", "2", "3", "4", "5", "6", "7", "8", "9", "10",
        "custom",
    },
    Default = 1,
    Multi = false,
    Text = "Animation",
})

AnimBox:AddInput("AnimAssetId", {
    Default = "15609995579",
    Numeric = true,
    Finished = true,
    Text = "Custom Asset ID",
    Placeholder = "Asset ID...",
})

local AnimPresets = {
    sleep = "rbxassetid://10714360343",
    floss = "rbxassetid://10714340543",
    hype = "rbxassetid://10714369624",
    ["Pinky Up! - KATSEYE"] = "rbxassetid://123144218857765",
    ["KATSEYE - Animal"] = "rbxassetid://90163227826837",
    ["Gameboy - KATSEYE"] = "rbxassetid://117453574553102",
    ["KATSEYE - Debut"] = "rbxassetid://87052392132964",
    ["KATSEYE - Gabriela"] = "rbxassetid://130762480372207",
    ["KATSEYE - TOUCH"] = "rbxassetid://122956922882462",
    ["1"] = "rbxassetid://133908514354521",
    ["2"] = "rbxassetid://77017926307035",
    ["3"] = "rbxassetid://122624487269599",
    ["4"] = "rbxassetid://70888470847518",
    ["5"] = "rbxassetid://73546311987477",
    ["6"] = "rbxassetid://79687715577021",
    ["7"] = "rbxassetid://115585907602167",
    ["8"] = "rbxassetid://120364604970794",
    ["9"] = "rbxassetid://83283288134574",
    ["10"] = "rbxassetid://112153137737330",
}

local ActiveAnimObj = nil
local ActiveAnimTrack = nil

local function StopAnimationPlayer()
    if ActiveAnimTrack then
        pcall(function() ActiveAnimTrack:Stop() end)
        ActiveAnimTrack = nil
    end
    if ActiveAnimObj then
        ActiveAnimObj:Destroy()
        ActiveAnimObj = nil
    end
end

local KeyframeSequenceProvider = game:GetService("KeyframeSequenceProvider")

local function ResolvePlayableAnimId(rawId)
    local ok, objs = pcall(function()
        return game:GetObjects(rawId)
    end)
    if ok and type(objs) == "table" and objs[1] then
        local rootObj = objs[1]
        local kfs = rootObj:IsA("KeyframeSequence") and rootObj or rootObj:FindFirstChildWhichIsA("KeyframeSequence", true)
        if kfs then
            local kOk, hashId = pcall(function()
                return KeyframeSequenceProvider:RegisterKeyframeSequence(kfs)
            end)
            rootObj:Destroy()
            if kOk and hashId then
                return hashId
            end
        else
            local innerAnim = rootObj:IsA("Animation") and rootObj or rootObj:FindFirstChildWhichIsA("Animation", true)
            local innerId = innerAnim and innerAnim.AnimationId
            rootObj:Destroy()
            if innerId and innerId ~= "" then
                return innerId
            end
        end
    end
    return rawId
end

function PlaySelectedAnimation()
    StopAnimationPlayer()
    if not Toggles.AnimPlayer.Value or Unloaded then return end

    if not LocalPlayer:HasAppearanceLoaded() then
        LocalPlayer.CharacterAppearanceLoaded:Wait()
    end
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum then return end

    local choice = Options.AnimChoice.Value
    local rawId = AnimPresets[choice] or ("rbxassetid://" .. tostring(Options.AnimAssetId.Value))
    local playableId = ResolvePlayableAnimId(rawId)

    ActiveAnimObj = Instance.new("Animation")
    ActiveAnimObj.AnimationId = playableId

    local animator = hum:FindFirstChildOfClass("Animator") or hum
    local ok, track = pcall(function()
        return animator:LoadAnimation(ActiveAnimObj)
    end)
    if ok and track then
        ActiveAnimTrack = track
        ActiveAnimTrack.Priority = Enum.AnimationPriority.Action
        ActiveAnimTrack.Looped = true
        ActiveAnimTrack:Play()
        task.delay(0.6, function()
            if ActiveAnimTrack == track and track.Length == 0 then
                Library:Notify("Animation '" .. choice .. "' is private/blocked by Roblox on this game ", 3.5)
            end
        end)
    else
        Library:Notify("Failed to load animation '" .. choice .. "' ", 3)
    end
end

Toggles.AnimPlayer:OnChanged(function(val)
    if val then
        task.spawn(PlaySelectedAnimation)
    else
        StopAnimationPlayer()
    end
end)

Options.AnimChoice:OnChanged(function()
    if Toggles.AnimPlayer.Value then
        task.spawn(PlaySelectedAnimation)
    end
end)

Options.AnimAssetId:OnChanged(function(val)
    if #tostring(val) > 6 and Toggles.AnimPlayer.Value and Options.AnimChoice.Value == "custom" then
        task.spawn(PlaySelectedAnimation)
    end
end)

-- Killfeed (Visuals Right)
local KillfeedBox = Tabs.Visuals:AddRightGroupbox("Killfeed")

KillfeedBox:AddToggle("KillfeedEnabled", {
    Text = "Killfeed (Round Only)",
    Default = false,
    Tooltip = "Shows who died, to whom, and how (Knife / Shot / Respawn)",
})

KillfeedBox:AddSlider("KillfeedDuration", {
    Text = "Entry Duration (s)",
    Default = 5,
    Min = 2,
    Max = 12,
    Rounding = 0,
    Compact = true,
})

local KillfeedGui = Instance.new("ScreenGui")
KillfeedGui.Name = "AngelKillfeed"
KillfeedGui.IgnoreGuiInset = true
KillfeedGui.ResetOnSpawn = false
KillfeedGui.DisplayOrder = 40
KillfeedGui.Parent = GetGuiParent()

local KillfeedHolder = Instance.new("Frame")
KillfeedHolder.Size = UDim2.new(0, 310, 0, 260)
KillfeedHolder.Position = UDim2.new(1, -326, 0, 56)
KillfeedHolder.BackgroundTransparency = 1
KillfeedHolder.Parent = KillfeedGui

local kfLayout = Instance.new("UIListLayout")
kfLayout.SortOrder = Enum.SortOrder.LayoutOrder
kfLayout.Padding = UDim.new(0, 4)
kfLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
kfLayout.Parent = KillfeedHolder

local kfCounter = 0

local function PushKillfeedEntry(killerName, methodText, victimName, accentColor)
    if Unloaded or not Toggles.KillfeedEnabled.Value then return end

    kfCounter = kfCounter + 1
    local row = Instance.new("Frame")
    row.Name = "KF_" .. kfCounter
    row.LayoutOrder = -kfCounter
    row.Size = UDim2.new(0, 300, 0, 24)
    row.BackgroundColor3 = Library.BackgroundColor
    row.BorderSizePixel = 1
    row.BorderColor3 = Library.OutlineColor
    row.Parent = KillfeedHolder

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(0, 3, 1, 0)
    bar.BackgroundColor3 = accentColor
    bar.BorderSizePixel = 0
    bar.Parent = row

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -12, 1, 0)
    lbl.Position = UDim2.new(0, 8, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.Code
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextColor3 = Library.FontColor
    lbl.TextTruncate = Enum.TextTruncate.AtEnd
    if killerName then
        lbl.Text = string.format("%s [%s] %s", killerName, methodText, victimName)
    else
        lbl.Text = string.format("%s [%s]", victimName, methodText)
    end
    lbl.Parent = row

    -- Keep at most 6 entries visible
    local rows = {}
    for _, c in ipairs(KillfeedHolder:GetChildren()) do
        if c:IsA("Frame") then table.insert(rows, c) end
    end
    if #rows > 6 then
        table.sort(rows, function(a, b) return a.LayoutOrder < b.LayoutOrder end)
        for i = 7, #rows do
            rows[i]:Destroy()
        end
    end

    local life = Options.KillfeedDuration.Value
    task.delay(life, function()
        if row and row.Parent then
            row:Destroy()
        end
    end)
end

local function HookKillfeedPlayer(plr)
    local function hookChar(char)
        if not char then return end
        local hum = char:WaitForChild("Humanoid", 5)
        if not hum then return end
        TrackConn(hum.Died:Connect(function()
            if Unloaded or not Toggles.KillfeedEnabled.Value or not IsRoundActive() then return end

            local victimRole = GetPlayerRole(plr)
            local creatorTag = hum:FindFirstChild("creator")
            local taggedKiller = (creatorTag and creatorTag:IsA("ObjectValue") and creatorTag.Value and creatorTag.Value:IsA("Player")) and creatorTag.Value or nil

            if taggedKiller then
                local kRole = GetPlayerRole(taggedKiller)
                if kRole == "Murderer" then
                    PushKillfeedEntry(taggedKiller.Name, "Knife", plr.Name, Color3.fromRGB(255, 105, 135))
                elseif kRole == "Sheriff" or HasTool(taggedKiller, "Gun") then
                    PushKillfeedEntry(taggedKiller.Name, "Shot", plr.Name, Color3.fromRGB(130, 200, 255))
                else
                    PushKillfeedEntry(taggedKiller.Name, "Killed", plr.Name, Library.AccentColor)
                end
                return
            end

            if victimRole == "Murderer" then
                local sher = FindSheriff()
                if sher and sher ~= plr then
                    PushKillfeedEntry(sher.Name, "Shot", plr.Name, Color3.fromRGB(130, 200, 255))
                else
                    PushKillfeedEntry(nil, "Shot / Died", plr.Name, Color3.fromRGB(130, 200, 255))
                end
                return
            end

            local murd = FindMurderer()
            local vRoot = char:FindFirstChild("HumanoidRootPart")
            local mRoot = murd and murd.Character and murd.Character:FindFirstChild("HumanoidRootPart")
            if murd and murd ~= plr and vRoot and mRoot and (vRoot.Position - mRoot.Position).Magnitude <= 35 then
                PushKillfeedEntry(murd.Name, "Knife", plr.Name, Color3.fromRGB(255, 105, 135))
            elseif murd and murd ~= plr and HasTool(murd, "Knife") and vRoot and mRoot and (vRoot.Position - mRoot.Position).Magnitude <= 85 then
                PushKillfeedEntry(murd.Name, "Knife Throw", plr.Name, Color3.fromRGB(255, 145, 165))
            else
                PushKillfeedEntry(nil, "Respawn / Reset", plr.Name, Color3.fromRGB(200, 185, 205))
            end
        end))
    end

    if plr.Character then
        task.spawn(hookChar, plr.Character)
    end
    TrackConn(plr.CharacterAdded:Connect(hookChar))
end

for _, plr in ipairs(Players:GetPlayers()) do
    HookKillfeedPlayer(plr)
end
TrackConn(Players.PlayerAdded:Connect(HookKillfeedPlayer))

-- Client-Sided Avatar Changer (Visuals Left for visibility)
local CharSpoofBox = Tabs.Visuals:AddLeftGroupbox("Avatar Changer (Client)")

CharSpoofBox:AddInput("CharUsername", {
    Default = "",
    Numeric = false,
    Finished = false,
    Text = "Target Username",
    Placeholder = "Enter Roblox username...",
})

CharSpoofBox:AddToggle("AutoCharSpoof", {
    Text = "Auto Apply on Respawn",
    Default = false,
})

local OriginalUserId = LocalPlayer.UserId

local function ApplyRigAppearance(char, userId)
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum then return false end

    local mOk, refModel = pcall(function()
        return Players:CreateHumanoidModelFromUserId(userId)
    end)
    if not mOk or not refModel then return false end

    -- Clear current appearance items
    for _, child in ipairs(char:GetChildren()) do
        if child:IsA("Accessory") or child:IsA("Shirt") or child:IsA("Pants")
            or child:IsA("ShirtGraphic") or child:IsA("BodyColors") or child:IsA("CharacterMesh") then
            child:Destroy()
        end
    end

    -- Swap R15 MeshPart geometry, textures, sizes, attachments & Motor6D joints
    for _, refPart in ipairs(refModel:GetChildren()) do
        if refPart:IsA("BasePart") and refPart.Name ~= "HumanoidRootPart" then
            local charPart = char:FindFirstChild(refPart.Name)
            if charPart and charPart:IsA("BasePart") then
                for _, d in ipairs(charPart:GetChildren()) do
                    if d:IsA("SurfaceAppearance") or d:IsA("WrapLayer") or d:IsA("WrapTarget") then
                        d:Destroy()
                    end
                end
                if refPart:IsA("MeshPart") and charPart:IsA("MeshPart") then
                    pcall(function() charPart:ApplyMesh(refPart) end)
                    charPart.TextureID = refPart.TextureID
                end
                charPart.Size = refPart.Size
                charPart.Color = refPart.Color
                for _, d in ipairs(refPart:GetChildren()) do
                    if d:IsA("SurfaceAppearance") or d:IsA("WrapTarget") then
                        d:Clone().Parent = charPart
                    elseif d:IsA("Attachment") then
                        local charAtt = charPart:FindFirstChild(d.Name)
                        if charAtt and charAtt:IsA("Attachment") then
                            charAtt.CFrame = d.CFrame
                        else
                            d:Clone().Parent = charPart
                        end
                    elseif d:IsA("Motor6D") then
                        local charMotor = charPart:FindFirstChild(d.Name)
                        if charMotor and charMotor:IsA("Motor6D") then
                            charMotor.C0 = d.C0
                            charMotor.C1 = d.C1
                        end
                    end
                end
            end
        end
    end

    -- Sync Humanoid scale values & HipHeight from reference rig
    local refHum = refModel:FindFirstChildOfClass("Humanoid")
    if refHum then
        hum.HipHeight = refHum.HipHeight
        for _, scaleName in ipairs({ "BodyDepthScale", "BodyHeightScale", "BodyWidthScale", "HeadScale", "BodyProportionScale", "BodyTypeScale" }) do
            local rVal = refHum:FindFirstChild(scaleName)
            local cVal = hum:FindFirstChild(scaleName)
            if rVal and cVal and rVal:IsA("NumberValue") and cVal:IsA("NumberValue") then
                cVal.Value = rVal.Value
            end
        end
    end

    -- Apply clothing, body colors, and character meshes
    for _, child in ipairs(refModel:GetChildren()) do
        if child:IsA("Shirt") or child:IsA("Pants") or child:IsA("ShirtGraphic")
            or child:IsA("BodyColors") or child:IsA("CharacterMesh") then
            child:Clone().Parent = char
        end
    end

    -- Apply limb colors directly so R15/R6 updates immediately
    local refBC = refModel:FindFirstChildOfClass("BodyColors")
    if refBC then
        local limbMap = {
            Head = refBC.HeadColor3,
            Torso = refBC.TorsoColor3,
            UpperTorso = refBC.TorsoColor3,
            LowerTorso = refBC.TorsoColor3,
            ["Left Arm"] = refBC.LeftArmColor3,
            LeftUpperArm = refBC.LeftArmColor3,
            LeftLowerArm = refBC.LeftArmColor3,
            LeftHand = refBC.LeftArmColor3,
            ["Right Arm"] = refBC.RightArmColor3,
            RightUpperArm = refBC.RightArmColor3,
            RightLowerArm = refBC.RightArmColor3,
            RightHand = refBC.RightArmColor3,
            ["Left Leg"] = refBC.LeftLegColor3,
            LeftUpperLeg = refBC.LeftLegColor3,
            LeftLowerLeg = refBC.LeftLegColor3,
            LeftFoot = refBC.LeftLegColor3,
            ["Right Leg"] = refBC.RightLegColor3,
            RightUpperLeg = refBC.RightLegColor3,
            RightLowerLeg = refBC.RightLegColor3,
            RightFoot = refBC.RightLegColor3,
        }
        for partName, col in pairs(limbMap) do
            local p = char:FindFirstChild(partName)
            if p and p:IsA("BasePart") then
                p.Color = col
            end
        end
    end

    -- Re-weld and attach accessories directly to matching character attachments
    for _, child in ipairs(refModel:GetChildren()) do
        if child:IsA("Accessory") then
            local accClone = child:Clone()
            local handle = accClone:FindFirstChild("Handle")
            if handle then
                for _, w in ipairs(handle:GetChildren()) do
                    if w:IsA("Weld") or w:IsA("WeldConstraint") or w:IsA("Motor6D") then
                        w:Destroy()
                    end
                end
                handle.Anchored = false
                handle.CanCollide = false
                handle.Massless = true

                local isLayered = handle:FindFirstChildOfClass("WrapLayer") ~= nil
                local attached = false
                if isLayered then
                    attached = pcall(function() hum:AddAccessory(accClone) end)
                end
                if not attached then
                    for _, accAtt in ipairs(handle:GetChildren()) do
                        if accAtt:IsA("Attachment") then
                            local charAtt = char:FindFirstChild(accAtt.Name, true)
                            if charAtt and charAtt:IsA("Attachment") and charAtt.Parent and charAtt.Parent:IsA("BasePart") then
                                accClone.Parent = char
                                handle.CFrame = charAtt.WorldCFrame * accAtt.CFrame:Inverse()
                                local weld = Instance.new("WeldConstraint")
                                weld.Part0 = charAtt.Parent
                                weld.Part1 = handle
                                weld.Parent = handle
                                attached = true
                                break
                            end
                        end
                    end
                    if not attached then
                        pcall(function() hum:AddAccessory(accClone) end)
                    end
                end
            end
        end
    end

    -- Copy face texture
    local charHead = char:FindFirstChild("Head")
    local refHead = refModel:FindFirstChild("Head")
    if charHead and refHead then
        local oldFace = charHead:FindFirstChild("face") or charHead:FindFirstChildOfClass("Decal")
        local newFace = refHead:FindFirstChild("face") or refHead:FindFirstChildOfClass("Decal")
        if oldFace and newFace then
            oldFace.Texture = newFace.Texture
        end
    end

    refModel:Destroy()
    return true
end

function ApplyTargetAvatar(username)
    local name = tostring(username or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if name == "" then
        Library:Notify("Enter a Roblox username first ", 2.5)
        return
    end

    local ok, userId = pcall(function()
        return Players:GetUserIdFromNameAsync(name)
    end)
    if not ok or not userId then
        Library:Notify("User '" .. name .. "' not found ", 3)
        return
    end

    local char = LocalPlayer.Character
    if not char then return end

    if ApplyRigAppearance(char, userId) then
        Library:Notify("Applied " .. name .. "'s avatar (Client) ", 3)
    else
        Library:Notify("Could not apply avatar for '" .. name .. "' ", 3)
    end
end

CharSpoofBox:AddButton({
    Text = "Apply Avatar ",
    Func = function()
        task.spawn(ApplyTargetAvatar, Options.CharUsername.Value)
    end,
})

CharSpoofBox:AddButton({
    Text = "Reset Avatar ",
    Func = function()
        task.spawn(function()
            if LocalPlayer.Character and ApplyRigAppearance(LocalPlayer.Character, OriginalUserId) then
                Library:Notify("Reset to your original avatar ", 2.5)
            end
        end)
    end,
})

local AccBox = Tabs.Visuals:AddLeftGroupbox("Headless & Accessories")

AccBox:AddToggle("HeadlessEnabled", {
    Text = "Headless",
    Default = false,
})

AccBox:AddDivider()

AccBox:AddInput("CustomAccId", {
    Default = "",
    Numeric = true,
    Finished = false,
    Text = "Accessory ID",
    Placeholder = "Enter Roblox Accessory ID...",
})

local SavedCustomAccIds = {}
local SpawnedCustomAccs = {}
local SavedHeadless = {}

local function ClearCustomAccessories(clearIds)
    for _, acc in ipairs(SpawnedCustomAccs) do
        if acc and acc.Parent then
            acc:Destroy()
        end
    end
    table.clear(SpawnedCustomAccs)
    if clearIds then
        table.clear(SavedCustomAccIds)
    end
end

local function AttachCustomAccessory(char, accTemplate)
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum then return false end

    local accClone = accTemplate:Clone()
    accClone.Name = "AngelCustomAcc"
    local handle = accClone:FindFirstChild("Handle")
    if not handle or not handle:IsA("BasePart") then
        accClone:Destroy()
        return false
    end

    for _, w in ipairs(handle:GetChildren()) do
        if w:IsA("Weld") or w:IsA("WeldConstraint") or w:IsA("Motor6D") then
            w:Destroy()
        end
    end
    handle.Anchored = false
    handle.CanCollide = false
    handle.Massless = true

    local isLayered = handle:FindFirstChildOfClass("WrapLayer") ~= nil
    if isLayered then
        local ok = pcall(function() hum:AddAccessory(accClone) end)
        if ok then
            table.insert(SpawnedCustomAccs, accClone)
            return true
        end
    end

    for _, accAtt in ipairs(handle:GetChildren()) do
        if accAtt:IsA("Attachment") then
            local charAtt = char:FindFirstChild(accAtt.Name, true)
            if charAtt and charAtt:IsA("Attachment") and charAtt.Parent and charAtt.Parent:IsA("BasePart") then
                accClone.Parent = char
                handle.CFrame = charAtt.WorldCFrame * accAtt.CFrame:Inverse()
                local weld = Instance.new("WeldConstraint")
                weld.Part0 = charAtt.Parent
                weld.Part1 = handle
                weld.Parent = handle
                table.insert(SpawnedCustomAccs, accClone)
                return true
            end
        end
    end

    -- Fallback: let Humanoid attach it
    local ok = pcall(function() hum:AddAccessory(accClone) end)
    if ok then
        table.insert(SpawnedCustomAccs, accClone)
        return true
    end
    accClone:Destroy()
    return false
end

local function LoadAccessoryById(rawId, trackId)
    local idStr = tostring(rawId or ""):gsub("%D", "")
    if idStr == "" then
        Library:Notify("Enter an Accessory ID first ", 2.5)
        return
    end

    local char = LocalPlayer.Character
    if not char then return end

    local ok, objs = pcall(function()
        return game:GetObjects("rbxassetid://" .. idStr)
    end)
    if not ok or type(objs) ~= "table" or not objs[1] then
        Library:Notify("Failed to load accessory ID " .. idStr .. " ", 3)
        return
    end

    local rootObj = objs[1]
    local found = {}
    if rootObj:IsA("Accessory") then
        table.insert(found, rootObj)
    else
        for _, d in ipairs(rootObj:GetDescendants()) do
            if d:IsA("Accessory") then
                table.insert(found, d)
            end
        end
    end

    local count = 0
    for _, acc in ipairs(found) do
        if AttachCustomAccessory(char, acc) then
            count = count + 1
        end
    end
    rootObj:Destroy()

    if count > 0 then
        if trackId then
            table.insert(SavedCustomAccIds, idStr)
        end
        Library:Notify("Loaded accessory " .. idStr .. " ", 2.5)
    else
        Library:Notify("No valid Accessory found in ID " .. idStr .. " ", 3)
    end
end

function ReapplyCustomAccessories()
    ClearCustomAccessories(false)
    for _, idStr in ipairs(SavedCustomAccIds) do
        LoadAccessoryById(idStr, false)
    end
end

AccBox:AddButton({
    Text = "Add Accessory ",
    Func = function()
        task.spawn(LoadAccessoryById, Options.CustomAccId.Value, true)
    end,
})

AccBox:AddButton({
    Text = "Clear Accessories ",
    Func = function()
        ClearCustomAccessories(true)
        Library:Notify("Cleared custom accessories ", 2.5)
    end,
})

-- Fake Stuff HUD (Visuals Left)
local FakeStuffBox = Tabs.Visuals:AddLeftGroupbox("Fake Inventory")
local FakeStuffGui = nil
local SpawnedFakeInvItems = {}
local SpawnedFakeTools = {}
local FakeProfileEntries = {}
local FakeAddedNames = {}
local FakeAddedIds = {}

local function ClearFakeInventory()
    for _, item in ipairs(SpawnedFakeInvItems) do
        if item and item.Parent then
            item:Destroy()
        end
    end
    table.clear(SpawnedFakeInvItems)

    FakeEquippedGun = nil
    FakeEquippedKnife = nil
    if RestoreReskinnedTools then RestoreReskinnedTools() end
    for _, tool in ipairs(SpawnedFakeTools) do
        if tool and tool.Parent then
            tool:Destroy()
        end
    end
    table.clear(SpawnedFakeTools)

    for _, entry in ipairs(FakeProfileEntries) do
        if entry.tbl and entry.key ~= nil then
            entry.tbl[entry.key] = entry.prev
        end
    end
    table.clear(FakeProfileEntries)

    -- Also remove any MM2-rendered cards for fake items inside PlayerGui.MainGUI
    local pgui = LocalPlayer:FindFirstChild("PlayerGui")
    local mainGui = pgui and pgui:FindFirstChild("MainGUI")
    local invRoot = mainGui and (mainGui:FindFirstChild("Inventory", true) or mainGui)
    if invRoot then
        for _, d in ipairs(invRoot:GetDescendants()) do
            if d:IsA("GuiObject") and d.Name:sub(1, 10) == "AngelFake_" then
                d:Destroy()
            elseif d:IsA("TextLabel") and FakeAddedNames[d.Text] then
                local card = d.Parent
                while card and card.Parent and not card.Parent:FindFirstChildOfClass("UIGridLayout") do
                    card = card.Parent
                end
                if card and card.Parent and card.Parent:FindFirstChildOfClass("UIGridLayout") then
                    card:Destroy()
                end
            end
        end
    end

    table.clear(FakeAddedNames)
    table.clear(FakeAddedIds)
end

local RarityColors = {
    Ancient = Color3.fromRGB(255, 85, 115),
    Godly = Color3.fromRGB(255, 110, 175),
    Chroma = Color3.fromRGB(165, 225, 255),
    Vintage = Color3.fromRGB(255, 215, 110),
    Unique = Color3.fromRGB(255, 165, 90),
    Legendary = Color3.fromRGB(215, 85, 95),
    Rare = Color3.fromRGB(95, 200, 130),
    Uncommon = Color3.fromRGB(100, 175, 255),
    Common = Color3.fromRGB(185, 185, 195),
}

local function NormalizeImageId(raw, useThumb)
    if not raw then return "" end
    local s = tostring(raw)
    if useThumb then
        local num = s:match("(%d+)$")
        if num then
            return "rbxthumb://type=Asset&id=" .. num .. "&w=150&h=150"
        end
    end
    if s:match("^rbxassetid://") or s:match("^rbxthumb://") or s:match("^http") or s:match("^rbxasset://") then
        return s
    elseif s:match("^%d+$") then
        return "rbxthumb://type=Asset&id=" .. s .. "&w=150&h=150"
    end
    return s
end

local function CollectMM2Catalog()
    local catalog = {
        Weapons = {},
        Guns = {},
        Pets = {},
        Effects = {},
    }
    local seen = {}

    local function AddItem(cat, name, img, rarity, useThumb, rawId)
        if not name or name == "" then return end
        local key = cat .. ":" .. name
        if seen[key] then return end
        seen[key] = true
        table.insert(catalog[cat], {
            Id = tostring(rawId or name:gsub("[%s']", "")),
            Name = tostring(name),
            Image = NormalizeImageId(img, useThumb),
            Rarity = tostring(rarity or "Godly"),
            Category = cat,
        })
    end

    local function ScanTable(tbl, modLower, depth)
        if depth > 3 or type(tbl) ~= "table" then return end
        for k, v in pairs(tbl) do
            if type(v) == "table" then
                local itemName = v.ItemName or v.Name or (type(k) == "string" and k or nil)
                local img = v.Image or v.Icon or v.Texture
                local itemType = tostring(v.ItemType or v.Type or ""):lower()
                local rawKey = type(k) == "string" and k or nil

                if itemName and img and tostring(img) ~= "" then
                    if itemType:find("gun") then
                        AddItem("Guns", itemName, img, v.Rarity, false, rawKey)
                    elseif itemType:find("knife") or itemType:find("weapon") or modLower:find("weapon") then
                        AddItem("Weapons", itemName, img, v.Rarity, false, rawKey)
                    elseif itemType:find("pet") or modLower:find("pet") then
                        AddItem("Pets", itemName, img, v.Rarity, false, rawKey)
                    elseif itemType:find("effect") or modLower:find("effect") then
                        AddItem("Effects", itemName, img, v.Rarity, false, rawKey)
                    end
                else
                    ScanTable(v, modLower, depth + 1)
                end
            end
        end
    end

    -- Scan ReplicatedStorage Database modules safely
    local rs = game:GetService("ReplicatedStorage")
    local db = rs:FindFirstChild("Database")
    local scanRoot = db or rs
    for _, mod in ipairs(scanRoot:GetDescendants()) do
        if mod:IsA("ModuleScript") then
            local ok, tbl = pcall(require, mod)
            if ok and type(tbl) == "table" then
                ScanTable(tbl, mod.Name:lower(), 1)
            end
        end
    end

    -- Curated fallback MM2 items (rendered via rbxthumb so all IDs display cleanly)
    local fallback = {
        Weapons = {
            { "Nik's Scythe", "3767346893", "Unique" },
            { "Traveler's Axe", "15155551531", "Ancient" },
            { "Vampire's Axe", "107625836062626", "Ancient" },
            { "Harvester", "7747460328", "Ancient" },
            { "Icepiercer", "11874477176", "Ancient" },
            { "Icewing", "2636535212", "Ancient" },
            { "Elderwood Scythe", "4184062052", "Ancient" },
            { "Batwing", "2424234383", "Ancient" },
            { "Corrupt", "160257971", "Unique" },
            { "Sakura", "12420808762", "Godly" },
            { "Heartblade", "6369931325", "Godly" },
            { "Candy", "338938983", "Godly" },
            { "Chroma Candleflame", "7747461580", "Chroma" },
        },
        Guns = {
            { "Gingerscope", "15654241634", "Ancient" },
            { "Swirly Gun", "8313507943", "Godly" },
            { "Luger", "160258148", "Godly" },
            { "Chroma Darkbringer", "4614873124", "Chroma" },
            { "Chroma Lightbringer", "4614873915", "Chroma" },
            { "Blossom", "12420809500", "Godly" },
            { "Sugar", "338939041", "Godly" },
            { "Laser", "160258086", "Godly" },
        },
        Pets = {
            { "Chroma Fire Dog", "3411898723", "Chroma" },
            { "Chroma Fire Bunny", "3411898431", "Chroma" },
            { "Chroma Fire Bat", "3411898120", "Chroma" },
            { "Icey", "2636535558", "Godly" },
            { "Ghosty", "4184062538", "Godly" },
            { "Pumpkin", "2424234764", "Godly" },
        },
        Effects = {
            { "Dual Wield", "160258233", "Legendary" },
            { "Rainbow", "160258311", "Legendary" },
            { "Heartify", "6369931801", "Godly" },
            { "Electric", "160258271", "Rare" },
            { "Snowflake", "2636535901", "Rare" },
            { "Fire", "160258199", "Common" },
        },
    }

    for cat, list in pairs(fallback) do
        for _, entry in ipairs(list) do
            AddItem(cat, entry[1], entry[2], entry[3], true)
        end
    end

    return catalog
end

local function IsActuallyVisible(obj)
    local cur = obj
    while cur and cur:IsA("GuiBase2d") do
        if cur:IsA("GuiObject") and not cur.Visible then
            return false
        elseif cur:IsA("ScreenGui") and not cur.Enabled then
            return false
        end
        cur = cur.Parent
    end
    return true
end

local function FindInventoryContainer(category)
    local pgui = LocalPlayer:FindFirstChild("PlayerGui")
    if not pgui then return nil, nil end
    local mainGui = pgui:FindFirstChild("MainGUI")
    if not mainGui then return nil, nil end

    -- 1. Best: find the live visible container holding Default Knife / Default Gun or active UIGridLayout inside Inventory
    local invGui = mainGui:FindFirstChild("Inventory", true)
    local searchRoot = invGui or mainGui

    local fallbackTemplate = nil
    for _, d in ipairs(searchRoot:GetDescendants()) do
        if d:IsA("TextLabel") and (d.Text == "Default Knife" or d.Text == "Default Gun") then
            local card = d.Parent
            while card and card.Parent and not card.Parent:FindFirstChildOfClass("UIGridLayout") do
                card = card.Parent
            end
            if card and card.Parent and card.Parent:FindFirstChildOfClass("UIGridLayout") then
                fallbackTemplate = card
                if IsActuallyVisible(card.Parent) then
                    return card.Parent, card
                end
            end
        end
    end

    -- 2. Next: any visible UIGridLayout inside Inventory (e.g. Pets / Effects tab currently open)
    for _, d in ipairs(searchRoot:GetDescendants()) do
        if d:IsA("UIGridLayout") and d.Parent and d.Parent:IsA("GuiObject") then
            if IsActuallyVisible(d.Parent) and d.Parent.AbsoluteSize.X > 100 then
                return d.Parent, fallbackTemplate
            end
        end
    end

    -- 3. Fallback: first UIGridLayout under matching category name
    local folderName = (category == "Weapons" or category == "Guns") and "Weapons" or category
    local sec = searchRoot:FindFirstChild(folderName, true) or searchRoot
    local grid = sec:FindFirstChildWhichIsA("UIGridLayout", true)
    if grid and grid.Parent and grid.Parent:IsA("GuiObject") then
        return grid.Parent, fallbackTemplate
    end

    return nil, fallbackTemplate
end

local function InjectIntoMM2Profile(item)
    local sectionKey = (item.Category == "Weapons" or item.Category == "Guns") and "Weapons" or item.Category
    local itemId = item.Id or item.Name:gsub("[%s']", "")
    local injected = false

    local function TryInjectProfile(tbl)
        if type(tbl) ~= "table" then return end
        local w = rawget(tbl, "Weapons")
        local p = rawget(tbl, "Pets")
        local e = rawget(tbl, "Effects")
        if type(w) == "table" and type(rawget(w, "Owned")) == "table" and (type(p) == "table" or type(e) == "table") then
            local sec = rawget(tbl, sectionKey)
            local owned = type(sec) == "table" and rawget(sec, "Owned")
            if type(owned) == "table" then
                if owned[itemId] == nil then
                    table.insert(FakeProfileEntries, { tbl = owned, key = itemId, prev = nil })
                    owned[itemId] = 1
                elseif type(owned[itemId]) == "number" then
                    table.insert(FakeProfileEntries, { tbl = owned, key = itemId, prev = owned[itemId] })
                    owned[itemId] = owned[itemId] + 1
                end
                injected = true
            end
        end
    end

    if getgc then
        local ok, gc = pcall(getgc, true)
        if ok and type(gc) == "table" then
            for _, obj in ipairs(gc) do
                if type(obj) == "table" then
                    TryInjectProfile(obj)
                end
            end
        end
    end

    local rs = game:GetService("ReplicatedStorage")
    for _, modName in ipairs({ "ProfileData", "PlayerData" }) do
        local mod = rs:FindFirstChild(modName, true)
        if mod and mod:IsA("ModuleScript") then
            local ok, tbl = pcall(require, mod)
            if ok and type(tbl) == "table" then
                TryInjectProfile(tbl)
            end
        end
    end

    return injected
end

local FakeEquippedGun = nil
local FakeEquippedKnife = nil

local R15R6Limbs = {
    HumanoidRootPart = true, Head = true, Torso = true, UpperTorso = true, LowerTorso = true,
    ["Left Arm"] = true, ["Right Arm"] = true, ["Left Leg"] = true, ["Right Leg"] = true,
    LeftUpperArm = true, LeftLowerArm = true, LeftHand = true,
    RightUpperArm = true, RightLowerArm = true, RightHand = true,
    LeftUpperLeg = true, LeftLowerLeg = true, LeftFoot = true,
    RightUpperLeg = true, RightLowerLeg = true, RightFoot = true,
}

local function ClassifyHolder(obj)
    if not obj or obj:IsA("Tool") or obj.Name:sub(1, 5) == "Angel" then return nil end
    if R15R6Limbs[obj.Name] then return nil end
    if not (obj:IsA("Model") or obj:IsA("Accessory") or obj:IsA("BasePart")) then return nil end

    local lower = obj.Name:lower()
    if lower:find("gun") or lower:find("revolver") or lower:find("luger") or lower:find("blaster") then
        return "Gun"
    elseif lower:find("knife") or lower:find("scythe") or lower:find("axe") or lower:find("blade") or lower:find("sword") or lower:find("weapon") then
        return "Knife"
    end
    if FakeEquippedGun and (obj.Name == FakeEquippedGun.Id or obj.Name == FakeEquippedGun.Name) then
        return "Gun"
    elseif FakeEquippedKnife and (obj.Name == FakeEquippedKnife.Id or obj.Name == FakeEquippedKnife.Name) then
        return "Knife"
    end

    -- Fallback: detect MM2 holstered weapon by which limb it is welded to
    if not obj:IsA("Accessory") then
        for _, d in ipairs(obj:GetDescendants()) do
            if d:IsA("Weld") or d:IsA("WeldConstraint") or d:IsA("Motor6D") then
                local p0 = d.Part0 and d.Part0.Name or ""
                local p1 = d.Part1 and d.Part1.Name or ""
                if p0 == "RightUpperLeg" or p1 == "RightUpperLeg" or p0 == "Right Leg" or p1 == "Right Leg" then
                    return "Gun"
                elseif p0 == "UpperTorso" or p1 == "UpperTorso" or p0 == "Torso" or p1 == "Torso" then
                    return "Knife"
                end
            end
        end
    end

    return nil
end

local function RestoreReskinnedTools()
    for _, container in ipairs({ LocalPlayer:FindFirstChild("Backpack"), LocalPlayer.Character }) do
        if container then
            for _, obj in ipairs(container:GetDescendants()) do
                if (obj:IsA("Tool") and (obj.Name == "Gun" or obj.Name == "Knife")) or ClassifyHolder(obj) then
                    local targetPart = obj:IsA("BasePart") and obj or obj:FindFirstChild("Handle") or obj:FindFirstChildWhichIsA("BasePart", true)
                    if targetPart then
                        local fakeModel = targetPart:FindFirstChild("AngelFakeSkin")
                        if fakeModel then fakeModel:Destroy() end
                        targetPart.Transparency = 0
                        for _, d in ipairs(obj:GetDescendants()) do
                            if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" and d.Name ~= "AngelFakeSkin" then
                                d.Transparency = 0
                            end
                        end
                    end
                end
            end
        end
    end
end

local function BuildSkinPart(skinItem, fallbackSize, isGun, targetCFrame)
    local rs = game:GetService("ReplicatedStorage")
    local foundModel = rs:FindFirstChild(skinItem.Id or skinItem.Name, true) or rs:FindFirstChild(skinItem.Name, true)
    local skinPart = nil

    if foundModel then
        local clone = foundModel:Clone()
        if clone:IsA("Tool") and clone:FindFirstChild("Handle") then
            skinPart = clone.Handle:Clone()
            skinPart.CFrame = targetCFrame
            clone:Destroy()
        elseif clone:IsA("BasePart") then
            skinPart = clone
            skinPart.CFrame = targetCFrame
        elseif clone:IsA("Model") then
            clone:PivotTo(targetCFrame)
            local primary = clone.PrimaryPart or clone:FindFirstChildWhichIsA("BasePart", true)
            if primary then
                skinPart = primary
                for _, p in ipairs(clone:GetDescendants()) do
                    if p:IsA("BasePart") and p ~= primary then
                        p.Anchored = false
                        p.CanCollide = false
                        p.Massless = true
                        local w = Instance.new("WeldConstraint")
                        w.Part0 = primary
                        w.Part1 = p
                        w.Parent = p
                        p.Parent = primary
                    end
                end
            end
        end
    end

    if not skinPart then
        skinPart = Instance.new("Part")
        skinPart.Size = fallbackSize
        skinPart.CFrame = targetCFrame
        local mesh = Instance.new("SpecialMesh")
        mesh.MeshType = Enum.MeshType.FileMesh
        if isGun then
            mesh.MeshId = "rbxassetid://4372594"
            mesh.TextureId = "rbxassetid://4372589"
        else
            mesh.MeshId = "rbxassetid://121944778"
            mesh.TextureId = "rbxassetid://121944805"
        end
        mesh.Parent = skinPart
    end

    skinPart.Name = "AngelFakeSkin"
    skinPart.Anchored = false
    skinPart.CanCollide = false
    skinPart.Massless = true
    return skinPart
end

local function ApplySkinToHolder(holderObj)
    local kind = ClassifyHolder(holderObj)
    if not kind then return end
    local isGun = (kind == "Gun")

    local skinItem = isGun and FakeEquippedGun or FakeEquippedKnife
    if not skinItem then return end

    local basePart = holderObj:IsA("BasePart") and holderObj or holderObj:FindFirstChild("Handle") or holderObj:FindFirstChildWhichIsA("BasePart", true)
    if not basePart then return end

    local oldFake = basePart:FindFirstChild("AngelFakeSkin")
    if oldFake then oldFake:Destroy() end

    -- Hide original holstered gun/knife parts
    if holderObj:IsA("BasePart") then
        holderObj.Transparency = 1
    end
    for _, d in ipairs(holderObj:GetDescendants()) do
        if d:IsA("BasePart") or d:IsA("Decal") then
            d.Transparency = 1
        end
    end

    local skinPart = BuildSkinPart(skinItem, basePart.Size, isGun, basePart.CFrame)
    skinPart.Parent = basePart

    local weld = Instance.new("WeldConstraint")
    weld.Part0 = basePart
    weld.Part1 = skinPart
    weld.Parent = skinPart
end

local function ApplySkinToRealTool(tool)
    if not tool or not tool:IsA("Tool") then return end
    local isGun = (tool.Name == "Gun")
    local skinItem = (isGun and FakeEquippedGun) or (tool.Name == "Knife" and FakeEquippedKnife)
    if not skinItem then return end

    local handle = tool:FindFirstChild("Handle") or tool:WaitForChild("Handle", 2)
    if not handle or not handle:IsA("BasePart") then return end

    local oldFake = handle:FindFirstChild("AngelFakeSkin")
    if oldFake then oldFake:Destroy() end

    tool.TextureId = skinItem.Image

    handle.Transparency = 1
    for _, d in ipairs(handle:GetDescendants()) do
        if d:IsA("BasePart") or d:IsA("Decal") then
            d.Transparency = 1
        end
    end

    local skinPart = BuildSkinPart(skinItem, handle.Size, isGun, handle.CFrame)
    skinPart.Parent = handle

    local weld = Instance.new("WeldConstraint")
    weld.Part0 = handle
    weld.Part1 = skinPart
    weld.Parent = skinPart
end

local function EquipFakeSkin(item)
    if item.Category == "Guns" then
        FakeEquippedGun = item
    elseif item.Category == "Weapons" then
        FakeEquippedKnife = item
    else
        return
    end

    -- Update real Gun/Knife AND holstered weapon displays anywhere inside Backpack/Character
    for _, container in ipairs({ LocalPlayer:FindFirstChild("Backpack"), LocalPlayer.Character }) do
        if container then
            for _, obj in ipairs(container:GetDescendants()) do
                if obj:IsA("Tool") and (obj.Name == "Gun" or obj.Name == "Knife") then
                    task.spawn(ApplySkinToRealTool, obj)
                elseif ClassifyHolder(obj) then
                    task.spawn(ApplySkinToHolder, obj)
                end
            end
        end
    end
    Library:Notify("Equipped '" .. item.Name .. "' on holder & round tool (Client)", 2.5)
end

local function HookToolContainer(container)
    if not container then return end
    TrackConn(container.DescendantAdded:Connect(function(child)
        if child:IsA("Tool") and (child.Name == "Gun" or child.Name == "Knife") then
            task.spawn(ApplySkinToRealTool, child)
        elseif ClassifyHolder(child) then
            task.spawn(ApplySkinToHolder, child)
        end
    end))
end

HookToolContainer(LocalPlayer:FindFirstChild("Backpack"))
HookToolContainer(LocalPlayer.Character)
TrackConn(LocalPlayer.CharacterAdded:Connect(function(char)
    HookToolContainer(char)
    task.defer(function()
        HookToolContainer(LocalPlayer:FindFirstChild("Backpack"))
    end)
end))

local function AddFakeItemToInventory(item)
    local injected = InjectIntoMM2Profile(item)
    EquipFakeSkin(item)
    local container, fallbackTemplate = FindInventoryContainer(item.Category)
    if not container then
        if injected then
            Library:Notify("Added & equipped '" .. item.Name .. "' (Client)!", 2.5)
        else
            Library:Notify("Equipped '" .. item.Name .. "' for round! Open Inventory to view card", 2.5)
        end
        return
    end

    -- Clone an existing MM2 item card if present so styling matches natively
    local template = nil
    for _, child in ipairs(container:GetChildren()) do
        if (child:IsA("Frame") or child:IsA("ImageButton") or child:IsA("TextButton")) and not child:IsA("UILayout") then
            template = child
            break
        end
    end
    template = template or fallbackTemplate

    local card
    if template then
        card = template:Clone()
        card.Name = "AngelFake_" .. item.Name
        card.LayoutOrder = -100
        for _, d in ipairs(card:GetDescendants()) do
            if d:IsA("GuiButton") then
                d.Active = false
                d.AutoButtonColor = false
                if d:IsA("ImageButton") and d.Image ~= "" then
                    d.Image = item.Image
                end
            elseif d:IsA("LocalScript") or d:IsA("Script") then
                d:Destroy()
            elseif d:IsA("ImageLabel") and (d.Name:lower():find("item") or d.Name:lower():find("icon") or d.Parent == card) then
                if d.Image ~= "" then
                    d.Image = item.Image
                end
            elseif d:IsA("TextLabel") and (d.Name:lower():find("name") or d.Name:lower():find("title")) then
                d.Text = item.Name
            end
        end
        if card:IsA("GuiButton") then
            card.Active = false
            card.AutoButtonColor = false
            if card:IsA("ImageButton") then
                card.Image = item.Image
            end
        end
        local itemNameLbl = card:FindFirstChild("ItemName", true)
        if itemNameLbl and itemNameLbl:IsA("TextLabel") then
            itemNameLbl.Text = item.Name
        end
        local iconLbl = card:FindFirstChild("Icon", true) or card:FindFirstChild("Image", true)
        if iconLbl and (iconLbl:IsA("ImageLabel") or iconLbl:IsA("ImageButton")) then
            iconLbl.Image = item.Image
        end
    else
        card = Instance.new("Frame")
        card.Name = "AngelFake_" .. item.Name
        card.LayoutOrder = -100
        card.Size = UDim2.new(0, 90, 0, 90)
        card.BackgroundColor3 = Color3.fromRGB(36, 26, 40)
        card.BorderSizePixel = 0

        local cCorner = Instance.new("UICorner")
        cCorner.CornerRadius = UDim.new(0, 6)
        cCorner.Parent = card

        local cStroke = Instance.new("UIStroke")
        cStroke.Color = RarityColors[item.Rarity] or Color3.fromRGB(255, 168, 212)
        cStroke.Thickness = 1.5
        cStroke.Parent = card

        local pic = Instance.new("ImageLabel")
        pic.Size = UDim2.new(0.8, 0, 0.7, 0)
        pic.Position = UDim2.new(0.1, 0, 0.05, 0)
        pic.BackgroundTransparency = 1
        pic.ScaleType = Enum.ScaleType.Fit
        pic.Image = item.Image
        pic.Parent = card

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -6, 0.24, 0)
        lbl.Position = UDim2.new(0, 3, 0.75, 0)
        lbl.BackgroundTransparency = 1
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 11
        lbl.TextColor3 = Color3.fromRGB(255, 244, 250)
        lbl.TextScaled = true
        lbl.Text = item.Name
        lbl.Parent = card
    end

    card.Visible = true
    card.Parent = container

    -- Clicking the fake inventory card equips the client-sided tool
    if item.Category == "Weapons" or item.Category == "Guns" then
        local clickCatcher = Instance.new("TextButton")
        clickCatcher.Name = "AngelEquipCatcher"
        clickCatcher.Size = UDim2.fromScale(1, 1)
        clickCatcher.BackgroundTransparency = 1
        clickCatcher.Text = ""
        clickCatcher.ZIndex = 10
        clickCatcher.Parent = card
        clickCatcher.MouseButton1Click:Connect(function()
            EquipFakeSkin(item)
        end)
    end

    table.insert(SpawnedFakeInvItems, card)
    FakeAddedNames[item.Name] = true
    FakeAddedIds[item.Id or item.Name] = true
    Library:Notify("Added & equipped client '" .. item.Name .. "'!", 2.5)
end

local function OpenFakeStuffHud()
    if FakeStuffGui then
        FakeStuffGui.Enabled = not FakeStuffGui.Enabled
        return
    end

    local catalog = CollectMM2Catalog()
    local activeCategory = "Weapons"

    FakeStuffGui = Instance.new("ScreenGui")
    FakeStuffGui.Name = "AngelFakeStuffHUD"
    FakeStuffGui.IgnoreGuiInset = true
    FakeStuffGui.ResetOnSpawn = false
    FakeStuffGui.DisplayOrder = 50
    FakeStuffGui.Parent = GetGuiParent()

    -- Linoria-style outer window
    local Main = Instance.new("Frame")
    Main.Size = UDim2.new(0, 490, 0, 400)
    Main.Position = UDim2.new(0.5, -245, 0.5, -200)
    Main.BackgroundColor3 = Library.BackgroundColor
    Main.BorderSizePixel = 1
    Main.BorderColor3 = Color3.fromRGB(0, 0, 0)
    Main.Parent = FakeStuffGui

    local mStroke = Instance.new("UIStroke")
    mStroke.Color = Library.OutlineColor
    mStroke.Thickness = 1
    mStroke.Parent = Main

    local TopAccent = Instance.new("Frame")
    TopAccent.Size = UDim2.new(1, 0, 0, 2)
    TopAccent.BackgroundColor3 = Library.AccentColor
    TopAccent.BorderSizePixel = 0
    TopAccent.ZIndex = 3
    TopAccent.Parent = Main

    -- Draggable Linoria Header
    local Header = Instance.new("Frame")
    Header.Size = UDim2.new(1, 0, 0, 26)
    Header.Position = UDim2.new(0, 0, 0, 2)
    Header.BackgroundColor3 = Library.MainColor
    Header.BorderSizePixel = 1
    Header.BorderColor3 = Library.OutlineColor
    Header.Parent = Main

    local Title = Instance.new("TextLabel")
    Title.Size = UDim2.new(1, -34, 1, 0)
    Title.Position = UDim2.new(0, 8, 0, 0)
    Title.BackgroundTransparency = 1
    Title.Font = Enum.Font.Code
    Title.TextSize = 14
    Title.TextXAlignment = Enum.TextXAlignment.Left
    Title.TextColor3 = Library.FontColor
    Title.Text = "Angel | Fake Stuff"
    Title.Parent = Header

    local CloseBtn = Instance.new("TextButton")
    CloseBtn.Size = UDim2.new(0, 20, 0, 18)
    CloseBtn.Position = UDim2.new(1, -24, 0, 4)
    CloseBtn.BackgroundColor3 = Library.BackgroundColor
    CloseBtn.BorderSizePixel = 1
    CloseBtn.BorderColor3 = Library.OutlineColor
    CloseBtn.Font = Enum.Font.Code
    CloseBtn.TextSize = 13
    CloseBtn.TextColor3 = Library.AccentColor
    CloseBtn.Text = "X"
    CloseBtn.Parent = Header
    CloseBtn.MouseButton1Click:Connect(function()
        FakeStuffGui.Enabled = false
    end)

    -- Drag header
    do
        local dragging, dragStart, startPos = false, nil, nil
        Header.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                dragStart = input.Position
                startPos = Main.Position
            end
        end)
        TrackConn(UserInputService.InputChanged:Connect(function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                local d = input.Position - dragStart
                Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
            end
        end))
        TrackConn(UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end))
    end

    -- Category Tabs (Linoria flat tab style)
    local TabBar = Instance.new("Frame")
    TabBar.Size = UDim2.new(1, -16, 0, 24)
    TabBar.Position = UDim2.new(0, 8, 0, 34)
    TabBar.BackgroundTransparency = 1
    TabBar.Parent = Main

    local tabLayout = Instance.new("UIListLayout")
    tabLayout.FillDirection = Enum.FillDirection.Horizontal
    tabLayout.Padding = UDim.new(0, 6)
    tabLayout.Parent = TabBar

    local SearchBox = Instance.new("TextBox")
    SearchBox.Size = UDim2.new(1, -16, 0, 22)
    SearchBox.Position = UDim2.new(0, 8, 0, 64)
    SearchBox.BackgroundColor3 = Library.MainColor
    SearchBox.BorderSizePixel = 1
    SearchBox.BorderColor3 = Library.OutlineColor
    SearchBox.Font = Enum.Font.Code
    SearchBox.TextSize = 13
    SearchBox.TextColor3 = Library.FontColor
    SearchBox.PlaceholderColor3 = Color3.fromRGB(165, 135, 155)
    SearchBox.PlaceholderText = "Search..."
    SearchBox.Text = ""
    SearchBox.Parent = Main

    local GridScroll = Instance.new("ScrollingFrame")
    GridScroll.Size = UDim2.new(1, -16, 1, -100)
    GridScroll.Position = UDim2.new(0, 8, 0, 92)
    GridScroll.BackgroundColor3 = Library.MainColor
    GridScroll.BorderSizePixel = 1
    GridScroll.BorderColor3 = Library.OutlineColor
    GridScroll.ScrollBarThickness = 4
    GridScroll.ScrollBarImageColor3 = Library.AccentColor
    GridScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    GridScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    GridScroll.Parent = Main

    local Grid = Instance.new("UIGridLayout")
    Grid.CellSize = UDim2.new(0, 102, 0, 112)
    Grid.CellPadding = UDim2.new(0, 8, 0, 8)
    Grid.SortOrder = Enum.SortOrder.LayoutOrder
    Grid.Parent = GridScroll

    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0, 8)
    pad.PaddingLeft = UDim.new(0, 8)
    pad.PaddingRight = UDim.new(0, 8)
    pad.PaddingBottom = UDim.new(0, 8)
    pad.Parent = GridScroll

    local tabButtons = {}
    local function RenderCategory()
        for _, child in ipairs(GridScroll:GetChildren()) do
            if child:IsA("TextButton") then
                child:Destroy()
            end
        end

        local query = SearchBox.Text:lower()
        local list = catalog[activeCategory] or {}
        for _, item in ipairs(list) do
            if query == "" or item.Name:lower():find(query, 1, true) then
                local btn = Instance.new("TextButton")
                btn.BackgroundColor3 = Library.ControlColor
                btn.BorderSizePixel = 1
                btn.BorderColor3 = Library.OutlineColor
                btn.Text = ""
                btn.AutoButtonColor = true
                btn.Parent = GridScroll

                local stroke = Instance.new("UIStroke")
                stroke.Color = RarityColors[item.Rarity] or Library.OutlineColor
                stroke.Thickness = 1
                stroke.Parent = btn

                local pic = Instance.new("ImageLabel")
                pic.Size = UDim2.new(0.8, 0, 0.62, 0)
                pic.Position = UDim2.new(0.1, 0, 0.06, 0)
                pic.BackgroundTransparency = 1
                pic.ScaleType = Enum.ScaleType.Fit
                pic.Image = item.Image
                pic.Parent = btn

                local nameLbl = Instance.new("TextLabel")
                nameLbl.Size = UDim2.new(1, -6, 0.28, 0)
                nameLbl.Position = UDim2.new(0, 3, 0.69, 0)
                nameLbl.BackgroundTransparency = 1
                nameLbl.Font = Enum.Font.Code
                nameLbl.TextSize = 12
                nameLbl.TextWrapped = true
                nameLbl.TextColor3 = Library.FontColor
                nameLbl.Text = item.Name
                nameLbl.Parent = btn

                btn.MouseButton1Click:Connect(function()
                    AddFakeItemToInventory(item)
                end)
            end
        end
    end

    for _, catName in ipairs({ "Weapons", "Guns", "Pets", "Effects" }) do
        local tBtn = Instance.new("TextButton")
        tBtn.Size = UDim2.new(0, 114, 1, 0)
        tBtn.BackgroundColor3 = (catName == activeCategory) and Library.MainColor or Library.BackgroundColor
        tBtn.BorderSizePixel = 1
        tBtn.BorderColor3 = (catName == activeCategory) and Library.AccentColor or Library.OutlineColor
        tBtn.TextColor3 = (catName == activeCategory) and Library.AccentColor or Library.FontColor
        tBtn.Font = Enum.Font.Code
        tBtn.TextSize = 13
        tBtn.Text = catName
        tBtn.Parent = TabBar
        tabButtons[catName] = tBtn

        tBtn.MouseButton1Click:Connect(function()
            activeCategory = catName
            for name, b in pairs(tabButtons) do
                local sel = (name == activeCategory)
                b.BackgroundColor3 = sel and Library.MainColor or Library.BackgroundColor
                b.BorderColor3 = sel and Library.AccentColor or Library.OutlineColor
                b.TextColor3 = sel and Library.AccentColor or Library.FontColor
            end
            RenderCategory()
        end)
    end

    SearchBox:GetPropertyChangedSignal("Text"):Connect(RenderCategory)
    RenderCategory()
end

FakeStuffBox:AddButton({
    Text = "Fake Stuff",
    Func = OpenFakeStuffHud,
})

FakeStuffBox:AddButton({
    Text = "Clear Fake Inventory",
    Func = function()
        ClearFakeInventory()
        Library:Notify("Cleared fake inventory items", 2.5)
    end,
})

local function RestoreHeadless()
    for obj, data in pairs(SavedHeadless) do
        if obj and obj.Parent then
            if obj:IsA("BasePart") or obj:IsA("Decal") then
                obj.Transparency = data.Transparency
            end
            if obj:IsA("MeshPart") and data.MeshId then
                pcall(function() obj.MeshId = data.MeshId end)
            end
        end
    end
    table.clear(SavedHeadless)
end

function ApplyHeadless(enabled)
    RestoreHeadless()
    if not enabled then return end

    local char = LocalPlayer.Character
    local head = char and char:FindFirstChild("Head")
    if not head then return end

    SavedHeadless[head] = {
        Transparency = head.Transparency,
        MeshId = head:IsA("MeshPart") and head.MeshId or nil,
    }

    local ok, objs = pcall(function()
        return game:GetObjects("rbxassetid://15093053680")
    end)
    if ok and type(objs) == "table" and objs[1] then
        local refHead = objs[1]:IsA("MeshPart") and objs[1] or objs[1]:FindFirstChildWhichIsA("MeshPart", true)
        if refHead and head:IsA("MeshPart") then
            pcall(function() head:ApplyMesh(refHead) end)
        end
        objs[1]:Destroy()
    end

    head.Transparency = 1
    for _, d in ipairs(head:GetChildren()) do
        if d:IsA("Decal") then
            SavedHeadless[d] = { Transparency = d.Transparency }
            d.Transparency = 1
        end
    end
end

Toggles.HeadlessEnabled:OnChanged(function(val)
    task.spawn(ApplyHeadless, val)
end)

-- ==========================================
-- IN-WORLD ESP CONTAINER (PLAYERS + GUN)
-- ==========================================
local WorldESPGui = Instance.new("ScreenGui")
WorldESPGui.Name = "AngelWorldESP"
WorldESPGui.IgnoreGuiInset = true
WorldESPGui.ResetOnSpawn = false
WorldESPGui.Parent = GetGuiParent()

local GunESPLabel = Instance.new("TextLabel")
GunESPLabel.Name = "AngelGunESP"
GunESPLabel.Size = UDim2.new(0, 170, 0, 18)
GunESPLabel.BackgroundTransparency = 1
GunESPLabel.Font = Enum.Font.GothamBold
GunESPLabel.TextSize = 13
GunESPLabel.TextStrokeTransparency = 0.35
GunESPLabel.Visible = false
GunESPLabel.Parent = WorldESPGui

local GunHighlight = nil

local function GetOrCreateWorldEntry(player)
    if WorldESPObjects[player] then
        return WorldESPObjects[player]
    end

    local holder = Instance.new("Frame")
    holder.Name = player.Name .. "_ESP"
    holder.BackgroundTransparency = 1
    holder.Size = UDim2.fromScale(1, 1)
    holder.Visible = false
    holder.Parent = WorldESPGui

    local box = Instance.new("Frame")
    box.Name = "Box"
    box.BackgroundTransparency = 1
    box.Parent = holder

    local stroke = Instance.new("UIStroke")
    stroke.Thickness = 1.5
    stroke.Parent = box

    local hpBg = Instance.new("Frame")
    hpBg.Name = "HealthBG"
    hpBg.BackgroundColor3 = Color3.fromRGB(15, 10, 18)
    hpBg.BorderSizePixel = 0
    hpBg.Parent = holder

    local hpFill = Instance.new("Frame")
    hpFill.Name = "HealthFill"
    hpFill.BorderSizePixel = 0
    hpFill.Parent = hpBg

    local function MakeWorldLbl(name)
        local l = Instance.new("TextLabel")
        l.Name = name
        l.Size = UDim2.new(0, 160, 0, 16)
        l.BackgroundTransparency = 1
        l.Font = Enum.Font.GothamBold
        l.TextSize = 12
        l.TextStrokeTransparency = 0.35
        l.Parent = holder
        return l
    end

    local entry = {
        Holder = holder,
        Box = box,
        Stroke = stroke,
        HpBg = hpBg,
        HpFill = hpFill,
        NameLbl = MakeWorldLbl("Name"),
        RoleLbl = MakeWorldLbl("Role"),
        DistLbl = MakeWorldLbl("Dist"),
    }
    WorldESPObjects[player] = entry
    return entry
end

TrackConn(Players.PlayerRemoving:Connect(function(player)
    if WorldESPObjects[player] then
        WorldESPObjects[player].Holder:Destroy()
        WorldESPObjects[player] = nil
    end
    if WorldHighlights[player] then
        WorldHighlights[player]:Destroy()
        WorldHighlights[player] = nil
    end
end))

-- ==========================================
-- MOBILE AIMBOT BUTTON + STATE CACHE
-- ==========================================
local MobileAimbotActive = false

local MobileGui = Instance.new("ScreenGui")
MobileGui.Name = "AngelMobileControls"
MobileGui.IgnoreGuiInset = true
MobileGui.ResetOnSpawn = false
MobileGui.Parent = GetGuiParent()

local MobileBtn = Instance.new("TextButton")
MobileBtn.Name = "AngelAimbotBtn"
MobileBtn.Size = UDim2.new(0, 118, 0, 40)
MobileBtn.Position = UDim2.new(0.82, 0, 0.55, 0)
MobileBtn.BackgroundColor3 = Color3.fromRGB(36, 26, 40)
MobileBtn.BorderSizePixel = 0
MobileBtn.Font = Enum.Font.GothamBold
MobileBtn.TextSize = 13
MobileBtn.TextColor3 = Color3.fromRGB(255, 244, 250)
MobileBtn.Text = "Aimbot: OFF"
MobileBtn.Visible = false
MobileBtn.AutoButtonColor = true
MobileBtn.Parent = MobileGui

local MobileCorner = Instance.new("UICorner")
MobileCorner.CornerRadius = UDim.new(0, 10)
MobileCorner.Parent = MobileBtn

local MobileStroke = Instance.new("UIStroke")
MobileStroke.Color = Color3.fromRGB(255, 148, 224)
MobileStroke.Thickness = 1.8
MobileStroke.Parent = MobileBtn

local function RefreshMobileBtn()
    MobileBtn.Visible = Toggles.MobileAimbotBtn.Value
    if MobileAimbotActive then
        MobileBtn.Text = "Aimbot: ON"
        MobileBtn.BackgroundColor3 = Color3.fromRGB(255, 148, 224)
        MobileBtn.TextColor3 = Color3.fromRGB(30, 18, 34)
    else
        MobileBtn.Text = "Aimbot: OFF"
        MobileBtn.BackgroundColor3 = Color3.fromRGB(36, 26, 40)
        MobileBtn.TextColor3 = Color3.fromRGB(255, 244, 250)
    end
end

Toggles.MobileAimbotBtn:OnChanged(RefreshMobileBtn)

do
    local dragging, dragStart, startPos, moved = false, nil, nil, false
    MobileBtn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            moved = false
            dragStart = input.Position
            startPos = MobileBtn.Position
        end
    end)
    TrackConn(UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            if delta.Magnitude > 6 then
                moved = true
                MobileBtn.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
            end
        end
    end))
    TrackConn(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            if dragging and not moved then
                MobileAimbotActive = not MobileAimbotActive
                RefreshMobileBtn()
            end
            dragging = false
        end
    end))
end

-- Cached Round & Role State (updated at 4 Hz to prevent FPS lag)
local CachedRoundActive = false
local CachedMurderer = nil
local CachedGunDrop = nil
local CachedRoles = {}
local EarlyNotifiedRound = false

local function NotifyEarlyRole(roleName)
    if Unloaded or not Toggles.EarlyRoleReveal or not Toggles.EarlyRoleReveal.Value then return end
    if EarlyNotifiedRound then return end
    EarlyNotifiedRound = true
    Library:Notify("Early Role: " .. roleName, 4)
end

local function HookEarlyBackpack(bp)
    if not bp then return end
    TrackConn(bp.ChildAdded:Connect(function(child)
        if child.Name == "Knife" then
            NotifyEarlyRole("MURDERER")
        elseif child.Name == "Gun" then
            NotifyEarlyRole("SHERIFF")
        end
    end))
end

HookEarlyBackpack(LocalPlayer:FindFirstChild("Backpack"))
TrackConn(LocalPlayer.CharacterAdded:Connect(function()
    EarlyNotifiedRound = false
    task.defer(function()
        HookEarlyBackpack(LocalPlayer:FindFirstChild("Backpack"))
    end)
end))

task.spawn(function()
    local rs = game:GetService("ReplicatedStorage")
    local roleRemote = rs:FindFirstChild("RoleSelect", true)
    if roleRemote and roleRemote:IsA("RemoteEvent") then
        TrackConn(roleRemote.OnClientEvent:Connect(function(arg1)
            if type(arg1) == "string" then
                NotifyEarlyRole(arg1:upper())
            elseif type(arg1) == "table" then
                local entry = arg1[LocalPlayer.Name]
                local r = type(entry) == "table" and entry.Role or entry
                if type(r) == "string" then
                    NotifyEarlyRole(r:upper())
                end
            else
                task.defer(function()
                    NotifyEarlyRole(GetPlayerRole(LocalPlayer):upper())
                end)
            end
        end))
    end
end)

TrackConn(Workspace.DescendantAdded:Connect(function(obj)
    if obj.Name == "GunDrop" and obj:IsA("BasePart") then
        CachedGunDrop = obj
    end
end))
TrackConn(Workspace.DescendantRemoving:Connect(function(obj)
    if obj == CachedGunDrop then
        CachedGunDrop = nil
    end
end))

task.spawn(function()
    CachedGunDrop = FindGunDrop()
    while not Unloaded do
        local murd, sher = nil, nil
        for _, plr in ipairs(Players:GetPlayers()) do
            local r = GetPlayerRole(plr)
            CachedRoles[plr] = r
            if r == "Murderer" then murd = plr
            elseif r == "Sheriff" then sher = plr end
        end
        if CachedGunDrop and not CachedGunDrop.Parent then
            CachedGunDrop = nil
        end
        CachedMurderer = murd
        CachedRoundActive = (murd ~= nil) or (sher ~= nil) or (CachedGunDrop ~= nil)
        if not CachedRoundActive then
            EarlyNotifiedRound = false
        end

        -- Update Highlights at 4 Hz instead of every frame
        local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if CachedGunDrop and CachedRoundActive and Toggles.GunESP.Value and myRoot
            and (myRoot.Position - CachedGunDrop.Position).Magnitude <= MAX_ESP_DISTANCE then
            if not GunHighlight or GunHighlight.Parent ~= CachedGunDrop then
                if GunHighlight then GunHighlight:Destroy() end
                GunHighlight = Instance.new("Highlight")
                GunHighlight.Name = "AngelGunGlow"
                GunHighlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                GunHighlight.FillTransparency = 0.35
                GunHighlight.OutlineColor = Color3.fromRGB(255, 255, 255)
                GunHighlight.Parent = CachedGunDrop
            end
            GunHighlight.FillColor = Options.GunESPColor.Value
        elseif GunHighlight then
            GunHighlight:Destroy()
            GunHighlight = nil
        end

        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer then
                local char = plr.Character
                local root = char and char:FindFirstChild("HumanoidRootPart")
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                local dist = (myRoot and root) and (myRoot.Position - root.Position).Magnitude or math.huge
                local inRange = CachedRoundActive and (dist <= MAX_ESP_DISTANCE)
                local hl = char and char:FindFirstChild("AngelRoleGlow")

                if char and inRange and Toggles.RoleESP.Value and hum and hum.Health > 0 then
                    if not hl then
                        hl = Instance.new("Highlight")
                        hl.Name = "AngelRoleGlow"
                        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                        hl.FillTransparency = 0.55
                        hl.OutlineTransparency = 0.1
                        hl.OutlineColor = Color3.fromRGB(255, 245, 250)
                        hl.Parent = char
                        WorldHighlights[plr] = hl
                    end
                    hl.FillColor = GetRoleColor(CachedRoles[plr] or "Innocent")
                elseif hl then
                    hl:Destroy()
                    WorldHighlights[plr] = nil
                end
            end
        end

        if Toggles.AutoKillAll.Value and not KillAllRunning and CachedRoundActive and HasTool(LocalPlayer, "Knife") then
            task.spawn(RunKillAll)
        end

        task.wait(0.25)
    end
end)

-- ==========================================
-- MAIN RENDER LOOP (LIGHTWEIGHT)
-- ==========================================
TrackConn(RunService.RenderStepped:Connect(function(dt)
    if Unloaded then return end

    -- 1. Weather follow camera
    if weather_part and Camera then
        weather_part.CFrame = CFrame.new(Camera.CFrame.Position) + Vector3.new(0, 20, 0)
    end

    -- 1a. Wall Stick / Walk on Walls (Fun Stuff)
    if Toggles.WallClimb.Value then
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hrp and hum and hum.Health > 0 then
            EnsureWallForces(hrp)
            ClimbRayParams.FilterDescendantsInstances = { char }

            if (hum.Jump or WallJumpRequested) and CurrentWallNormal then
                WallJumpRequested = false
                hrp.AssemblyLinearVelocity = hrp.AssemblyLinearVelocity + CurrentWallNormal * 42 + Vector3.new(0, 18, 0)
                ReleaseWallStick()
            else
                WallJumpRequested = false
                local hit = nil
                if CurrentWallNormal then
                    hit = Workspace:Raycast(hrp.Position, -CurrentWallNormal * 5.0, ClimbRayParams)
                    if not hit then
                        hit = Workspace:Raycast(hrp.Position, hrp.CFrame.LookVector * 3.8, ClimbRayParams)
                    end
                elseif hum.MoveDirection.Magnitude > 0.05 then
                    local fwdHit = Workspace:Raycast(hrp.Position, hrp.CFrame.LookVector * 3.4, ClimbRayParams)
                    if fwdHit and fwdHit.Instance and fwdHit.Instance.CanCollide and math.abs(fwdHit.Normal.Y) < 0.72 then
                        hit = fwdHit
                    end
                end

                if hit and hit.Instance and hit.Instance.CanCollide then
                    if CurrentWallNormal and hit.Normal.Y > 0.78 then
                        -- Walked back onto flat floor
                        ReleaseWallStick()
                    else
                        CurrentWallNormal = hit.Normal
                        hum.PlatformStand = true
                        hum.AutoRotate = false
                        hrp.Anchored = true

                        local up = CurrentWallNormal
                        local camCF = Camera and Camera.CFrame or hrp.CFrame

                        -- Read input (WASD + Mobile thumbstick via MoveDirection)
                        local fwdIn, rightIn = 0, 0
                        if UserInputService:IsKeyDown(Enum.KeyCode.W) then fwdIn = fwdIn + 1 end
                        if UserInputService:IsKeyDown(Enum.KeyCode.S) then fwdIn = fwdIn - 1 end
                        if UserInputService:IsKeyDown(Enum.KeyCode.D) then rightIn = rightIn + 1 end
                        if UserInputService:IsKeyDown(Enum.KeyCode.A) then rightIn = rightIn - 1 end

                        if math.abs(fwdIn) < 0.01 and math.abs(rightIn) < 0.01 and hum.MoveDirection.Magnitude > 0.05 then
                            local camFlatFwd = Vector3.new(camCF.LookVector.X, 0, camCF.LookVector.Z)
                            local camFlatRight = Vector3.new(camCF.RightVector.X, 0, camCF.RightVector.Z)
                            if camFlatFwd.Magnitude > 0.01 then
                                fwdIn = hum.MoveDirection:Dot(camFlatFwd.Unit)
                            end
                            if camFlatRight.Magnitude > 0.01 then
                                rightIn = hum.MoveDirection:Dot(camFlatRight.Unit)
                            end
                        end

                        -- W = up the wall, S = down the wall, A/D = left/right along the wall
                        local wallUp = Vector3.yAxis - up * up.Y
                        if wallUp.Magnitude < 0.05 then
                            wallUp = camCF.LookVector - up * camCF.LookVector:Dot(up)
                        end
                        wallUp = wallUp.Unit

                        local wallRight = camCF.RightVector - up * camCF.RightVector:Dot(up)
                        if wallRight.Magnitude < 0.05 then
                            wallRight = wallUp:Cross(up)
                        end
                        wallRight = wallRight.Unit

                        local wallMove = wallUp * fwdIn + wallRight * rightIn
                        local footOffset = (hum.HipHeight > 0 and hum.HipHeight or 2) + (hrp.Size.Y * 0.5)
                        local snapPos = hit.Position + up * footOffset
                        hrp.AssemblyLinearVelocity = Vector3.zero
                        hrp.AssemblyAngularVelocity = Vector3.zero

                        if wallMove.Magnitude > 0.05 then
                            local dir = wallMove.Unit
                            local speed = math.max(hum.WalkSpeed, 16) * (Options.WallClimbSpeed.Value / 40)
                            local nextPos = snapPos + dir * (speed * dt)
                            hrp.CFrame = CFrame.lookAt(nextPos, nextPos + dir, up)
                            SetWallWalkAnim(char, hum, true)
                        else
                            local look = hrp.CFrame.LookVector
                            local proj = look - up * look:Dot(up)
                            if proj.Magnitude < 0.01 then
                                proj = wallUp
                            end
                            local fwd = proj.Unit
                            hrp.CFrame = CFrame.lookAt(snapPos, snapPos + fwd, up)
                            SetWallWalkAnim(char, hum, false)
                        end
                    end
                elseif CurrentWallNormal then
                    ReleaseWallStick()
                end
            end
        else
            ReleaseWallStick()
        end
    end

    -- 1b. Animate flowing Water character material (traveling wave reactive to movement)
    if Toggles.CharMaterial.Value and Options.CharMatType.Value == "Water" then
        local t = os.clock()
        local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        local moveSpeed = hrp and hrp.AssemblyLinearVelocity.Magnitude or 0
        local waveSpeed = 3.0 + (moveSpeed * 0.28)
        local baseCol = Options.CharMatColor.Value
        local crestCol = baseCol:Lerp(Color3.fromRGB(255, 255, 255), 0.5)
        local baseTransp = Options.CharMatTransp.Value

        local idx = 0
        for part in pairs(SavedCharParts) do
            if part and part.Parent then
                idx = idx + 1
                local wave = 0.5 + 0.5 * math.sin(t * waveSpeed - idx * 0.75)
                part.Reflectance = 0.35 + (0.65 * wave)
                part.Color = baseCol:Lerp(crestCol, wave * 0.65)
                part.Transparency = math.clamp(baseTransp + (0.14 * (0.5 - wave)), 0.05, 0.85)
            end
        end
    end

    -- 2. Spin 3D Preview Avatar & Overlays (only while ESP Preview is visible)
    if PreviewHolder.AbsoluteSize.Y > 10 and IsActuallyVisible(PreviewHolder) then
        if PreviewModel then
            PreviewSpinAngle = (PreviewSpinAngle + dt * 1.15) % (math.pi * 2)
            PreviewModel:PivotTo(CFrame.Angles(0, PreviewSpinAngle, 0) * PreviewCenterOffset)
        end

        local pRole = Options.PreviewRole.Value
        local pRoleColor = GetRoleColor(pRole)

        if Toggles.RoleESP.Value then
            Viewport.LightColor = pRoleColor
            Viewport.Ambient = pRoleColor:Lerp(Color3.fromRGB(255, 255, 255), 0.35)
        else
            Viewport.LightColor = Color3.fromRGB(255, 240, 248)
            Viewport.Ambient = Color3.fromRGB(190, 165, 185)
        end

        BoxFrame.Visible = Toggles.BoxESP.Value
        BoxOutline.Color = Options.BoxESPColor.Value

        HealthBG.Visible = Toggles.HealthbarESP.Value
        HealthFill.BackgroundColor3 = Options.HealthbarESPColor.Value
        local hSide = Options.HealthPos.Value
        local bx, by = BoxFrame.Position.X.Offset, BoxFrame.Position.Y.Offset
        local bw, bh = BoxFrame.Size.X.Offset, BoxFrame.Size.Y.Offset

        if hSide == "Left" then
            HealthBG.Size = UDim2.new(0, 4, 0, bh)
            HealthBG.Position = UDim2.new(0.5, bx - 8, 0.5, by)
            HealthFill.Size = UDim2.fromScale(1, 0.85)
            HealthFill.Position = UDim2.fromScale(0, 0.15)
        elseif hSide == "Right" then
            HealthBG.Size = UDim2.new(0, 4, 0, bh)
            HealthBG.Position = UDim2.new(0.5, bx + bw + 4, 0.5, by)
            HealthFill.Size = UDim2.fromScale(1, 0.85)
            HealthFill.Position = UDim2.fromScale(0, 0.15)
        elseif hSide == "Top" then
            HealthBG.Size = UDim2.new(0, bw, 0, 4)
            HealthBG.Position = UDim2.new(0.5, bx, 0.5, by - 7)
            HealthFill.Size = UDim2.fromScale(0.85, 1)
            HealthFill.Position = UDim2.fromScale(0, 0)
        else
            HealthBG.Size = UDim2.new(0, bw, 0, 4)
            HealthBG.Position = UDim2.new(0.5, bx, 0.5, by + bh + 3)
            HealthFill.Size = UDim2.fromScale(0.85, 1)
            HealthFill.Position = UDim2.fromScale(0, 0)
        end

        local stackCounts = { Top = 0, Bottom = 0, Left = 0, Right = 0 }

        PreviewNameLbl.Visible = Toggles.NameESP.Value
        PreviewNameLbl.TextColor3 = Options.NameESPColor.Value
        if Toggles.NameESP.Value then
            if CustomOffsets.Name then
                PreviewNameLbl.Position = CustomOffsets.Name
            else
                local side = Options.NamePos.Value
                local pos, align = GetSlotPosition(side, stackCounts[side])
                PreviewNameLbl.Position = pos
                PreviewNameLbl.TextXAlignment = align
                stackCounts[side] = stackCounts[side] + 1
            end
        end

        PreviewRoleLbl.Visible = Toggles.RoleESP.Value
        PreviewRoleLbl.Text = "[" .. pRole .. "]"
        PreviewRoleLbl.TextColor3 = pRoleColor
        if Toggles.RoleESP.Value then
            if CustomOffsets.Role then
                PreviewRoleLbl.Position = CustomOffsets.Role
            else
                local side = Options.RolePos.Value
                local pos, align = GetSlotPosition(side, stackCounts[side])
                PreviewRoleLbl.Position = pos
                PreviewRoleLbl.TextXAlignment = align
                stackCounts[side] = stackCounts[side] + 1
            end
        end

        PreviewDistLbl.Visible = Toggles.DistanceESP.Value
        PreviewDistLbl.TextColor3 = Options.DistanceESPColor.Value
        if Toggles.DistanceESP.Value then
            if CustomOffsets.Dist then
                PreviewDistLbl.Position = CustomOffsets.Dist
            else
                local side = Options.DistancePos.Value
                local pos, align = GetSlotPosition(side, stackCounts[side])
                PreviewDistLbl.Position = pos
                PreviewDistLbl.TextXAlignment = align
                stackCounts[side] = stackCounts[side] + 1
            end
        end
    end

    -- 3. Combat Aimbot (Keybind or Mobile Button)
    if Toggles.Aimbot.Value and (Options.AimbotKey:GetState() or MobileAimbotActive) and Camera then
        local targetPlr = nil
        if Options.AimbotTarget.Value == "Murderer" then
            targetPlr = CachedMurderer
            if targetPlr == LocalPlayer then targetPlr = nil end
        else
            local bestDist = math.huge
            local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if myRoot then
                for _, plr in ipairs(Players:GetPlayers()) do
                    if plr ~= LocalPlayer and plr.Character then
                        local r = plr.Character:FindFirstChild("HumanoidRootPart")
                        local h = plr.Character:FindFirstChildOfClass("Humanoid")
                        if r and h and h.Health > 0 then
                            local d = (r.Position - myRoot.Position).Magnitude
                            if d < bestDist then
                                bestDist = d
                                targetPlr = plr
                            end
                        end
                    end
                end
            end
        end

        if targetPlr and targetPlr.Character then
            local part = targetPlr.Character:FindFirstChild(Options.AimbotPart.Value)
                or targetPlr.Character:FindFirstChild("HumanoidRootPart")
            local hum = targetPlr.Character:FindFirstChildOfClass("Humanoid")
            if part and hum and hum.Health > 0 then
                local goalCF = CFrame.new(Camera.CFrame.Position, part.Position)
                Camera.CFrame = Camera.CFrame:Lerp(goalCF, Options.AimbotSmoothness.Value)
            end
        end
    end

    -- 4. Live In-World 2D ESP (Round Only + <= 500 Studs)
    local roundActive = CachedRoundActive
    local myChar = LocalPlayer.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")

    local gun = roundActive and CachedGunDrop or nil
    if gun and gun.Parent and Toggles.GunESP.Value and myRoot and Camera then
        local gunDist = (myRoot.Position - gun.Position).Magnitude
        if gunDist <= MAX_ESP_DISTANCE then
            local sp, onScreen = Camera:WorldToViewportPoint(gun.Position + Vector3.new(0, 1.5, 0))
            if onScreen and sp.Z > 0 then
                GunESPLabel.Visible = true
                GunESPLabel.Position = UDim2.fromOffset(sp.X - 85, sp.Y - 9)
                GunESPLabel.Text = string.format("Gun Drop [%dm]", math.floor(gunDist))
                GunESPLabel.TextColor3 = Options.GunESPColor.Value
            else
                GunESPLabel.Visible = false
            end
        else
            GunESPLabel.Visible = false
        end
    else
        GunESPLabel.Visible = false
    end

    local any2DESP = Toggles.BoxESP.Value or Toggles.HealthbarESP.Value or Toggles.NameESP.Value or Toggles.RoleESP.Value or Toggles.DistanceESP.Value
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            local entry = GetOrCreateWorldEntry(plr)
            if not roundActive or not any2DESP or not myRoot or not Camera then
                entry.Holder.Visible = false
            else
                local char = plr.Character
                local root = char and char:FindFirstChild("HumanoidRootPart")
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                local distStuds = root and (myRoot.Position - root.Position).Magnitude or math.huge

                if char and root and hum and hum.Health > 0 and distStuds <= MAX_ESP_DISTANCE then
                    local topPos, onScreenTop = Camera:WorldToViewportPoint(root.Position + Vector3.new(0, 3, 0))
                    local botPos, onScreenBot = Camera:WorldToViewportPoint(root.Position - Vector3.new(0, 3.2, 0))

                    if (onScreenTop or onScreenBot) and topPos.Z > 0 then
                        entry.Holder.Visible = true
                        local height = math.abs(botPos.Y - topPos.Y)
                        local width = height * 0.58
                        local x = topPos.X - width / 2
                        local y = topPos.Y

                        entry.Box.Visible = Toggles.BoxESP.Value
                        entry.Box.Position = UDim2.fromOffset(x, y)
                        entry.Box.Size = UDim2.fromOffset(width, height)
                        entry.Stroke.Color = Options.BoxESPColor.Value

                        local hpPct = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
                        entry.HpBg.Visible = Toggles.HealthbarESP.Value
                        entry.HpFill.BackgroundColor3 = Options.HealthbarESPColor.Value
                        local side = Options.HealthPos.Value
                        if side == "Left" then
                            entry.HpBg.Position = UDim2.fromOffset(x - 6, y)
                            entry.HpBg.Size = UDim2.fromOffset(3, height)
                            entry.HpFill.Size = UDim2.fromScale(1, hpPct)
                            entry.HpFill.Position = UDim2.fromScale(0, 1 - hpPct)
                        elseif side == "Right" then
                            entry.HpBg.Position = UDim2.fromOffset(x + width + 3, y)
                            entry.HpBg.Size = UDim2.fromOffset(3, height)
                            entry.HpFill.Size = UDim2.fromScale(1, hpPct)
                            entry.HpFill.Position = UDim2.fromScale(0, 1 - hpPct)
                        elseif side == "Top" then
                            entry.HpBg.Position = UDim2.fromOffset(x, y - 6)
                            entry.HpBg.Size = UDim2.fromOffset(width, 3)
                            entry.HpFill.Size = UDim2.fromScale(hpPct, 1)
                            entry.HpFill.Position = UDim2.fromScale(0, 0)
                        else
                            entry.HpBg.Position = UDim2.fromOffset(x, y + height + 3)
                            entry.HpBg.Size = UDim2.fromOffset(width, 3)
                            entry.HpFill.Size = UDim2.fromScale(hpPct, 1)
                            entry.HpFill.Position = UDim2.fromScale(0, 0)
                        end

                        local role = CachedRoles[plr] or "Innocent"
                        local roleColor = GetRoleColor(role)
                        local wCounts = { Top = 0, Bottom = 0, Left = 0, Right = 0 }
                        local function PlaceWorldLabel(lbl, active, text, color, posChoice)
                            lbl.Visible = active
                            if not active then return end
                            lbl.Text = text
                            lbl.TextColor3 = color
                            local idx = wCounts[posChoice]
                            wCounts[posChoice] = idx + 1
                            if posChoice == "Top" then
                                lbl.Position = UDim2.fromOffset(x + width / 2 - 80, y - 18 - (idx * 15))
                                lbl.TextXAlignment = Enum.TextXAlignment.Center
                            elseif posChoice == "Bottom" then
                                lbl.Position = UDim2.fromOffset(x + width / 2 - 80, y + height + 4 + (idx * 15))
                                lbl.TextXAlignment = Enum.TextXAlignment.Center
                            elseif posChoice == "Left" then
                                lbl.Position = UDim2.fromOffset(x - 166, y + (idx * 16))
                                lbl.TextXAlignment = Enum.TextXAlignment.Right
                            else
                                lbl.Position = UDim2.fromOffset(x + width + 6, y + (idx * 16))
                                lbl.TextXAlignment = Enum.TextXAlignment.Left
                            end
                        end

                        PlaceWorldLabel(entry.NameLbl, Toggles.NameESP.Value, plr.Name, Options.NameESPColor.Value, Options.NamePos.Value)
                        PlaceWorldLabel(entry.RoleLbl, Toggles.RoleESP.Value, "[" .. role .. "]", roleColor, Options.RolePos.Value)
                        PlaceWorldLabel(entry.DistLbl, Toggles.DistanceESP.Value, math.floor(distStuds) .. " studs", Options.DistanceESPColor.Value, Options.DistancePos.Value)
                    else
                        entry.Holder.Visible = false
                    end
                else
                    entry.Holder.Visible = false
                end
            end
        end
    end
end))

-- Watermark Updater
local FrameCount, LastTick = 0, os.clock()
TrackConn(RunService.RenderStepped:Connect(function()
    if Unloaded then return end
    FrameCount = FrameCount + 1
    local now = os.clock()
    if now - LastTick >= 1 then
        local fps = math.floor(FrameCount / (now - LastTick))
        local ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())
        Library:SetWatermark(string.format("Angel | %d fps | %d ms", fps, ping))
        FrameCount = 0
        LastTick = now
    end
end))

Library:SetWatermarkVisibility(true)

Library:OnUnload(function()
    Unloaded = true
    for _, conn in ipairs(Connections) do
        if conn then conn:Disconnect() end
    end
    table.clear(Connections)

    if WorldESPGui then WorldESPGui:Destroy() end
    if MobileGui then MobileGui:Destroy() end
    if KillfeedGui then KillfeedGui:Destroy() end
    if FakeStuffGui then FakeStuffGui:Destroy() end
    ClearFakeInventory()
    if GunHighlight then GunHighlight:Destroy() end
    for _, hl in pairs(WorldHighlights) do
        if hl then hl:Destroy() end
    end
    table.clear(WorldHighlights)
    table.clear(WorldESPObjects)

    if weather_part then weather_part:Destroy() end
    if activeBgSound then activeBgSound:Destroy() end
    if AngelAtmos then AngelAtmos:Destroy() end
    if AngelSunRays then AngelSunRays:Destroy() end
    if AngelCC then AngelCC:Destroy() end

    Lighting.Ambient = OriginalLighting.Ambient
    Lighting.OutdoorAmbient = OriginalLighting.OutdoorAmbient
    Lighting.FogColor = OriginalLighting.FogColor
    Lighting.FogStart = OriginalLighting.FogStart
    Lighting.FogEnd = OriginalLighting.FogEnd

    RestoreCharacterMaterial()
    ClearCustomAccessories(true)
    RestoreHeadless()
    ReleaseWallStick()
    if WallAttach then WallAttach:Destroy() end
    if WallAntiGrav then WallAntiGrav:Destroy() end
    if WallAlign then WallAlign:Destroy() end
    StopAnimationPlayer()
    if LocalPlayer.Character then
        ClearAuraState(LocalPlayer.Character)
    end

    Library.Unloaded = true
end)

Library:Notify("Angel loaded -- stay cute <3", 4)
