-- c:\Users\capyb\MommysRequest\Angel.lua
-- Cute Pink LinoriaLib UI ("Angel ♡") for Roblox Luau

if not game:IsLoaded() then
    game.Loaded:Wait()
end

if type(getgenv) == "function" then
    local env = getgenv()
    if type(env.AngelUnload) == "function" then
        pcall(env.AngelUnload)
    end
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")
local Lighting = game:GetService("Lighting")
local MaterialService = (type(cloneref) == "function" and cloneref(game:GetService("MaterialService"))) or game:GetService("MaterialService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local SoundService = (type(cloneref) == "function" and cloneref(game:GetService("SoundService"))) or game:GetService("SoundService")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- Cozy Muted Cute Pink Palette (easy on the eyes)
local CutePinkTheme = {
    BackgroundColor = Color3.fromRGB(34, 22, 30),    -- Deep plum-rose base
    MainColor = Color3.fromRGB(46, 30, 40),          -- Soft rosewood groupboxes
    AccentColor = Color3.fromRGB(235, 138, 178),     -- Dusty sakura pink
    OutlineColor = Color3.fromRGB(84, 52, 72),       -- Muted mauve border
    FontColor = Color3.fromRGB(252, 232, 242),       -- Soft blush-white text
    Black = Color3.fromRGB(20, 12, 18),              -- Deep plum outer border
}

-- ==========================================
-- CUSTOM NATIVE ANGEL UI LIBRARY (MOBILE + PC)
-- ==========================================
Toggles = {}
Options = {}

local Library = {
    Unloaded = false,
    ScreenGui = nil,
    ToggleKeybind = nil,
    BackgroundColor = CutePinkTheme.BackgroundColor,
    MainColor = CutePinkTheme.MainColor,
    AccentColor = CutePinkTheme.AccentColor,
    OutlineColor = CutePinkTheme.OutlineColor,
    FontColor = CutePinkTheme.FontColor,
    Black = CutePinkTheme.Black,
    _unloadCallbacks = {},
    _internalConns = {},
    _mainFrame = nil,
    _watermark = nil,
    _watermarkText = nil,
    _notifyHolder = nil,
}

local function GetSafeGuiParent()
    if type(gethui) == "function" then
        local ok, res = pcall(gethui)
        if ok and res then
            return res
        end
    end
    return CoreGui
end

local function AddCorner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 8)
    c.Parent = parent
    return c
end

local function AddStroke(parent, color, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color or CutePinkTheme.OutlineColor
    s.Thickness = thickness or 1
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = parent
    return s
end

local function BindTap(btn, callback)
    local downPos = nil
    local conn1 = btn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            downPos = input.Position
        end
    end)
    local conn2 = btn.InputEnded:Connect(function(input)
        if downPos and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = (input.Position - downPos).Magnitude
            downPos = nil
            if delta <= 14 then
                callback()
            end
        end
    end)
    table.insert(Library._internalConns, conn1)
    table.insert(Library._internalConns, conn2)
end

function Library:GetDarkerColor(col)
    return Color3.new(col.R * 0.75, col.G * 0.75, col.B * 0.75)
end

function Library:UpdateColorsUsingRegistry()
    -- Palette is live-bound in AngelUI
end

function Library:OnUnload(fn)
    table.insert(self._unloadCallbacks, fn)
end

function Library:Unload()
    if self.Unloaded then
        return
    end
    self.Unloaded = true
    for _, conn in ipairs(self._internalConns) do
        pcall(function()
            conn:Disconnect()
        end)
    end
    table.clear(self._internalConns)
    for _, fn in ipairs(self._unloadCallbacks) do
        pcall(fn)
    end
    if self.ScreenGui then
        pcall(function()
            self.ScreenGui:Destroy()
        end)
    end
end

function Library:Toggle()
    if self._mainFrame then
        self._mainFrame.Visible = not self._mainFrame.Visible
    end
end

function Library:SetWatermarkVisibility(visible)
    if self._watermark then
        self._watermark.Visible = visible and true or false
    end
end

function Library:SetWatermark(text)
    if self._watermarkText then
        self._watermarkText.Text = tostring(text)
    end
end

function Library:Notify(text, duration)
    if not self._notifyHolder then
        return
    end
    local toast = Instance.new("Frame")
    toast.Size = UDim2.new(0, 260, 0, 34)
    toast.BackgroundColor3 = CutePinkTheme.MainColor
    toast.BorderSizePixel = 0
    toast.Parent = self._notifyHolder
    AddCorner(toast, 8)
    AddStroke(toast, CutePinkTheme.AccentColor, 1.2)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -16, 1, 0)
    lbl.Position = UDim2.new(0, 8, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.GothamSemibold
    lbl.TextSize = 12
    lbl.TextColor3 = CutePinkTheme.FontColor
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextTruncate = Enum.TextTruncate.AtEnd
    lbl.Text = tostring(text)
    lbl.Parent = toast

    task.delay(duration or 3, function()
        if toast and toast.Parent then
            toast:Destroy()
        end
    end)
end

function Library:CreateWindow(cfg)
    local gui = Instance.new("ScreenGui")
    gui.Name = "AngelCustomUI"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 1000
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    pcall(function()
        gui.Parent = GetSafeGuiParent()
    end)
    if not gui.Parent then
        gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
    end
    self.ScreenGui = gui

    -- Watermark
    local wm = Instance.new("Frame")
    wm.Name = "Watermark"
    wm.Size = UDim2.new(0, 260, 0, 26)
    wm.Position = UDim2.new(0, 14, 0, 14)
    wm.AutomaticSize = Enum.AutomaticSize.X
    wm.BackgroundColor3 = CutePinkTheme.BackgroundColor
    wm.BorderSizePixel = 0
    wm.Visible = false
    wm.Parent = gui
    AddCorner(wm, 8)
    AddStroke(wm, CutePinkTheme.AccentColor, 1.2)

    local wmPad = Instance.new("UIPadding")
    wmPad.PaddingLeft = UDim.new(0, 10)
    wmPad.PaddingRight = UDim.new(0, 10)
    wmPad.Parent = wm

    local wmLbl = Instance.new("TextLabel")
    wmLbl.Size = UDim2.new(0, 0, 1, 0)
    wmLbl.AutomaticSize = Enum.AutomaticSize.X
    wmLbl.BackgroundTransparency = 1
    wmLbl.Font = Enum.Font.GothamSemibold
    wmLbl.TextSize = 12
    wmLbl.TextColor3 = CutePinkTheme.FontColor
    wmLbl.Text = "୨୧ Angel ♡ ୨୧"
    wmLbl.Parent = wm

    self._watermark = wm
    self._watermarkText = wmLbl

    -- Notifications
    local nh = Instance.new("Frame")
    nh.Name = "Notifications"
    nh.Size = UDim2.new(0, 270, 0, 300)
    nh.Position = UDim2.new(1, -284, 0, 14)
    nh.BackgroundTransparency = 1
    nh.Parent = gui
    local nhLayout = Instance.new("UIListLayout")
    nhLayout.Padding = UDim.new(0, 6)
    nhLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
    nhLayout.Parent = nh
    self._notifyHolder = nh

    -- Main Window Frame
    local main = Instance.new("Frame")
    main.Name = "MainWindow"
    main.Size = UDim2.new(0, 560, 0, 440)
    main.Position = UDim2.new(0.5, -280, 0.5, -220)
    main.BackgroundColor3 = CutePinkTheme.BackgroundColor
    main.BorderSizePixel = 0
    main.Active = true
    main.Visible = (cfg.AutoShow ~= false)
    main.Parent = gui
    AddCorner(main, 12)
    AddStroke(main, CutePinkTheme.AccentColor, 1.5)
    self._mainFrame = main

    -- Top Title Bar (draggable on Mouse & Touch)
    local topBar = Instance.new("Frame")
    topBar.Name = "TopBar"
    topBar.Size = UDim2.new(1, 0, 0, 38)
    topBar.BackgroundColor3 = CutePinkTheme.MainColor
    topBar.BorderSizePixel = 0
    topBar.Active = true
    topBar.Parent = main
    AddCorner(topBar, 12)

    local topCover = Instance.new("Frame")
    topCover.Size = UDim2.new(1, 0, 0, 12)
    topCover.Position = UDim2.new(0, 0, 1, -12)
    topCover.BackgroundColor3 = CutePinkTheme.MainColor
    topCover.BorderSizePixel = 0
    topCover.Parent = topBar

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(1, -50, 1, 0)
    titleLbl.Position = UDim2.new(0, 14, 0, 0)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.TextSize = 14
    titleLbl.TextColor3 = CutePinkTheme.AccentColor
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.Text = cfg.Title or "୨୧ Angel ♡ ୨୧"
    titleLbl.Parent = topBar

    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 30, 0, 26)
    closeBtn.Position = UDim2.new(1, -36, 0.5, -13)
    closeBtn.BackgroundColor3 = CutePinkTheme.BackgroundColor
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 13
    closeBtn.TextColor3 = CutePinkTheme.FontColor
    closeBtn.Text = "✕"
    closeBtn.AutoButtonColor = false
    closeBtn.Parent = topBar
    AddCorner(closeBtn, 6)
    AddStroke(closeBtn, CutePinkTheme.OutlineColor, 1)
    BindTap(closeBtn, function()
        Library:Toggle()
    end)

    -- Window Dragging (Mouse & Touch)
    do
        local activeDrag = nil
        local dragStart, startPos
        table.insert(Library._internalConns, topBar.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                activeDrag = input
                dragStart = input.Position
                startPos = main.Position
            end
        end))
        table.insert(Library._internalConns, UserInputService.InputChanged:Connect(function(input)
            if not activeDrag then return end
            if input == activeDrag or (activeDrag.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement) then
                local delta = input.Position - dragStart
                main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
            end
        end))
        table.insert(Library._internalConns, UserInputService.InputEnded:Connect(function(input)
            if activeDrag and input == activeDrag then
                activeDrag = nil
            end
        end))
    end

    -- Horizontal Scrollable Tab Bar
    local tabBar = Instance.new("ScrollingFrame")
    tabBar.Name = "TabBar"
    tabBar.Size = UDim2.new(1, -20, 0, 34)
    tabBar.Position = UDim2.new(0, 10, 0, 44)
    tabBar.BackgroundTransparency = 1
    tabBar.ScrollBarThickness = 0
    tabBar.AutomaticCanvasSize = Enum.AutomaticSize.X
    tabBar.CanvasSize = UDim2.new(0, 0, 0, 0)
    tabBar.ScrollingDirection = Enum.ScrollingDirection.X
    tabBar.Parent = main

    local tabLayout = Instance.new("UIListLayout")
    tabLayout.FillDirection = Enum.FillDirection.Horizontal
    tabLayout.Padding = UDim.new(0, 6)
    tabLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    tabLayout.Parent = tabBar

    -- Pages Container
    local pagesFolder = Instance.new("Frame")
    pagesFolder.Name = "Pages"
    pagesFolder.Size = UDim2.new(1, -20, 1, -90)
    pagesFolder.Position = UDim2.new(0, 10, 0, 82)
    pagesFolder.BackgroundTransparency = 1
    pagesFolder.Parent = main

    -- Keybind listener for ToggleKeybind & all KeyPickers
    table.insert(Library._internalConns, UserInputService.InputBegan:Connect(function(input, gp)
        if gp then return end
        if Library.ToggleKeybind and input.KeyCode.Name == Library.ToggleKeybind.Value then
            Library:Toggle()
        end
    end))

    local WindowObj = {}
    local firstTab = true
    local tabButtons = {}
    local tabPages = {}

    local function SelectTab(tabBtn, page)
        for _, b in ipairs(tabButtons) do
            b.BackgroundColor3 = CutePinkTheme.MainColor
            b.TextColor3 = CutePinkTheme.FontColor
        end
        for _, p in ipairs(tabPages) do
            p.Visible = false
        end
        tabBtn.BackgroundColor3 = CutePinkTheme.AccentColor
        tabBtn.TextColor3 = CutePinkTheme.Black
        page.Visible = true
    end

    function WindowObj:AddTab(name)
        local tabBtn = Instance.new("TextButton")
        tabBtn.Size = UDim2.new(0, 92, 0, 28)
        tabBtn.BackgroundColor3 = CutePinkTheme.MainColor
        tabBtn.Font = Enum.Font.GothamSemibold
        tabBtn.TextSize = 12
        tabBtn.TextColor3 = CutePinkTheme.FontColor
        tabBtn.Text = name
        tabBtn.AutoButtonColor = false
        tabBtn.Parent = tabBar
        AddCorner(tabBtn, 7)
        AddStroke(tabBtn, CutePinkTheme.OutlineColor, 1)

        local page = Instance.new("Frame")
        page.Name = name
        page.Size = UDim2.new(1, 0, 1, 0)
        page.BackgroundTransparency = 1
        page.Visible = false
        page.Parent = pagesFolder

        local function MakeCol(xScale, xOffset)
            local col = Instance.new("ScrollingFrame")
            col.Size = UDim2.new(0.5, -5, 1, 0)
            col.Position = UDim2.new(xScale, xOffset, 0, 0)
            col.BackgroundTransparency = 1
            col.ScrollBarThickness = 3
            col.ScrollBarImageColor3 = CutePinkTheme.AccentColor
            col.AutomaticCanvasSize = Enum.AutomaticSize.Y
            col.CanvasSize = UDim2.new(0, 0, 0, 0)
            col.BorderSizePixel = 0
            col.Parent = page

            local lay = Instance.new("UIListLayout")
            lay.Padding = UDim.new(0, 8)
            lay.SortOrder = Enum.SortOrder.LayoutOrder
            lay.Parent = col

            local pad = Instance.new("UIPadding")
            pad.PaddingBottom = UDim.new(0, 8)
            pad.Parent = col
            return col
        end

        local leftCol = MakeCol(0, 0)
        local rightCol = MakeCol(0.5, 5)

        table.insert(tabButtons, tabBtn)
        table.insert(tabPages, page)

        BindTap(tabBtn, function()
            SelectTab(tabBtn, page)
        end)

        if firstTab then
            firstTab = false
            SelectTab(tabBtn, page)
        end

        local TabObj = {}

        local function CreateGroupbox(parentCol, title)
            local box = Instance.new("Frame")
            box.Size = UDim2.new(1, -2, 0, 0)
            box.AutomaticSize = Enum.AutomaticSize.Y
            box.BackgroundColor3 = CutePinkTheme.MainColor
            box.BorderSizePixel = 0
            box.Parent = parentCol
            AddCorner(box, 9)
            AddStroke(box, CutePinkTheme.OutlineColor, 1)

            local lay = Instance.new("UIListLayout")
            lay.Padding = UDim.new(0, 6)
            lay.SortOrder = Enum.SortOrder.LayoutOrder
            lay.Parent = box

            local pad = Instance.new("UIPadding")
            pad.PaddingTop = UDim.new(0, 8)
            pad.PaddingBottom = UDim.new(0, 8)
            pad.PaddingLeft = UDim.new(0, 8)
            pad.PaddingRight = UDim.new(0, 8)
            pad.Parent = box

            local hdr = Instance.new("TextLabel")
            hdr.Size = UDim2.new(1, 0, 0, 18)
            hdr.BackgroundTransparency = 1
            hdr.Font = Enum.Font.GothamBold
            hdr.TextSize = 12
            hdr.TextColor3 = CutePinkTheme.AccentColor
            hdr.TextXAlignment = Enum.TextXAlignment.Left
            hdr.Text = title
            hdr.LayoutOrder = 0
            hdr.Parent = box

            local order = 0
            local function nextOrder()
                order = order + 1
                return order
            end

            local GroupObj = {}

            local function AttachPickers(rowFrame, rightSlot)
                local PickerMixin = {}

                function PickerMixin:AddKeyPicker(kpId, kpCfg)
                    local kp = {
                        Value = kpCfg.Default or "E",
                        Mode = kpCfg.Mode or "Toggle",
                        State = false,
                        _callbacks = {},
                        _clickCallbacks = {},
                    }

                    local keyBtn = Instance.new("TextButton")
                    keyBtn.Size = UDim2.new(0, 44, 0, 20)
                    keyBtn.BackgroundColor3 = CutePinkTheme.BackgroundColor
                    keyBtn.Font = Enum.Font.GothamSemibold
                    keyBtn.TextSize = 10
                    keyBtn.TextColor3 = CutePinkTheme.FontColor
                    keyBtn.Text = "[" .. kp.Value .. "]"
                    keyBtn.AutoButtonColor = false
                    keyBtn.Parent = rightSlot
                    AddCorner(keyBtn, 5)
                    AddStroke(keyBtn, CutePinkTheme.OutlineColor, 1)

                    local binding = false
                    BindTap(keyBtn, function()
                        binding = true
                        keyBtn.Text = "[...]"
                    end)

                    table.insert(Library._internalConns, UserInputService.InputBegan:Connect(function(input, gp)
                        if binding and input.UserInputType == Enum.UserInputType.Keyboard then
                            binding = false
                            kp.Value = input.KeyCode.Name
                            keyBtn.Text = "[" .. kp.Value .. "]"
                            return
                        end
                        if gp then return end
                        if input.KeyCode.Name == kp.Value then
                            if kp.Mode == "Hold" then
                                kp.State = true
                            elseif kp.Mode == "Toggle" then
                                kp.State = not kp.State
                                if kpCfg.SyncToggleState and PickerMixin.SetValue then
                                    PickerMixin:SetValue(kp.State)
                                end
                            end
                            for _, fn in ipairs(kp._clickCallbacks) do
                                pcall(fn, kp.State)
                            end
                        end
                    end))

                    table.insert(Library._internalConns, UserInputService.InputEnded:Connect(function(input)
                        if kp.Mode == "Hold" and input.KeyCode.Name == kp.Value then
                            kp.State = false
                        end
                    end))

                    function kp:GetState()
                        if kp.Mode == "Always" then return true end
                        return kp.State
                    end

                    function kp:OnClick(fn)
                        table.insert(kp._clickCallbacks, fn)
                    end

                    function kp:SetValue(tbl)
                        if type(tbl) == "table" and tbl[1] then
                            kp.Value = tbl[1]
                            keyBtn.Text = "[" .. kp.Value .. "]"
                        end
                    end

                    Options[kpId] = kp
                    return PickerMixin
                end

                function PickerMixin:AddColorPicker(cpId, cpCfg)
                    local cp = {
                        Value = cpCfg.Default or CutePinkTheme.AccentColor,
                        Transparency = cpCfg.Transparency or 0,
                        _callbacks = {},
                    }
                    if cpCfg.Callback then
                        table.insert(cp._callbacks, cpCfg.Callback)
                    end

                    local swatch = Instance.new("TextButton")
                    swatch.Size = UDim2.new(0, 22, 0, 20)
                    swatch.BackgroundColor3 = cp.Value
                    swatch.Text = ""
                    swatch.AutoButtonColor = false
                    swatch.Parent = rightSlot
                    AddCorner(swatch, 5)
                    AddStroke(swatch, CutePinkTheme.OutlineColor, 1)

                    local paletteFrame = nil
                    local presetColors = {
                        Color3.fromRGB(235, 138, 178),
                        Color3.fromRGB(255, 185, 220),
                        Color3.fromRGB(255, 110, 150),
                        Color3.fromRGB(255, 255, 255),
                        Color3.fromRGB(160, 240, 185),
                        Color3.fromRGB(133, 220, 255),
                        Color3.fromRGB(185, 145, 255),
                        Color3.fromRGB(255, 215, 120),
                    }

                    function cp:SetValueRGB(col)
                        cp.Value = col
                        swatch.BackgroundColor3 = col
                        for _, fn in ipairs(cp._callbacks) do
                            task.spawn(fn, col)
                        end
                    end

                    function cp:OnChanged(fn)
                        table.insert(cp._callbacks, fn)
                    end

                    BindTap(swatch, function()
                        if paletteFrame and paletteFrame.Parent then
                            paletteFrame:Destroy()
                            paletteFrame = nil
                            return
                        end
                        paletteFrame = Instance.new("Frame")
                        paletteFrame.Size = UDim2.new(1, 0, 0, 34)
                        paletteFrame.BackgroundColor3 = CutePinkTheme.BackgroundColor
                        paletteFrame.LayoutOrder = rowFrame.LayoutOrder + 0.1
                        paletteFrame.Parent = box
                        AddCorner(paletteFrame, 6)
                        AddStroke(paletteFrame, CutePinkTheme.OutlineColor, 1)

                        local pl = Instance.new("UIListLayout")
                        pl.FillDirection = Enum.FillDirection.Horizontal
                        pl.Padding = UDim.new(0, 5)
                        pl.HorizontalAlignment = Enum.HorizontalAlignment.Center
                        pl.VerticalAlignment = Enum.VerticalAlignment.Center
                        pl.Parent = paletteFrame

                        for _, pCol in ipairs(presetColors) do
                            local cBtn = Instance.new("TextButton")
                            cBtn.Size = UDim2.new(0, 20, 0, 20)
                            cBtn.BackgroundColor3 = pCol
                            cBtn.Text = ""
                            cBtn.AutoButtonColor = false
                            cBtn.Parent = paletteFrame
                            AddCorner(cBtn, 5)
                            BindTap(cBtn, function()
                                cp:SetValueRGB(pCol)
                                if paletteFrame then
                                    paletteFrame:Destroy()
                                    paletteFrame = nil
                                end
                            end)
                        end
                    end)

                    Options[cpId] = cp
                    return PickerMixin
                end

                return PickerMixin
            end

            function GroupObj:AddDivider()
                local div = Instance.new("Frame")
                div.Size = UDim2.new(1, 0, 0, 1)
                div.BackgroundColor3 = CutePinkTheme.OutlineColor
                div.BorderSizePixel = 0
                div.LayoutOrder = nextOrder()
                div.Parent = box
            end

            function GroupObj:AddLabel(text, doesWrap)
                local row = Instance.new("Frame")
                row.Size = UDim2.new(1, 0, 0, doesWrap and 32 or 22)
                row.BackgroundTransparency = 1
                row.LayoutOrder = nextOrder()
                row.Parent = box

                local lbl = Instance.new("TextLabel")
                lbl.Size = UDim2.new(1, -60, 1, 0)
                lbl.BackgroundTransparency = 1
                lbl.Font = Enum.Font.Gotham
                lbl.TextSize = 12
                lbl.TextColor3 = CutePinkTheme.FontColor
                lbl.TextWrapped = doesWrap and true or false
                lbl.TextXAlignment = Enum.TextXAlignment.Left
                lbl.Text = text
                lbl.Parent = row

                local rightSlot = Instance.new("Frame")
                rightSlot.Size = UDim2.new(0, 56, 1, 0)
                rightSlot.Position = UDim2.new(1, -56, 0, 0)
                rightSlot.BackgroundTransparency = 1
                rightSlot.Parent = row
                local rl = Instance.new("UIListLayout")
                rl.FillDirection = Enum.FillDirection.Horizontal
                rl.HorizontalAlignment = Enum.HorizontalAlignment.Right
                rl.VerticalAlignment = Enum.VerticalAlignment.Center
                rl.Padding = UDim.new(0, 4)
                rl.Parent = rightSlot

                return AttachPickers(row, rightSlot)
            end

            function GroupObj:AddToggle(id, tCfg)
                local toggle = {
                    Value = tCfg.Default or false,
                    _callbacks = {},
                }
                if tCfg.Callback then
                    table.insert(toggle._callbacks, tCfg.Callback)
                end

                local row = Instance.new("TextButton")
                row.Size = UDim2.new(1, 0, 0, 28)
                row.BackgroundColor3 = CutePinkTheme.BackgroundColor
                row.Text = ""
                row.AutoButtonColor = false
                row.LayoutOrder = nextOrder()
                row.Parent = box
                AddCorner(row, 6)

                local check = Instance.new("Frame")
                check.Size = UDim2.new(0, 16, 0, 16)
                check.Position = UDim2.new(0, 6, 0.5, -8)
                check.BorderSizePixel = 0
                check.Parent = row
                AddCorner(check, 4)
                AddStroke(check, CutePinkTheme.OutlineColor, 1)

                local lbl = Instance.new("TextLabel")
                lbl.Size = UDim2.new(1, -86, 1, 0)
                lbl.Position = UDim2.new(0, 28, 0, 0)
                lbl.BackgroundTransparency = 1
                lbl.Font = Enum.Font.GothamSemibold
                lbl.TextSize = 12
                lbl.TextColor3 = CutePinkTheme.FontColor
                lbl.TextXAlignment = Enum.TextXAlignment.Left
                lbl.TextTruncate = Enum.TextTruncate.AtEnd
                lbl.Text = tCfg.Text or id
                lbl.Parent = row

                local rightSlot = Instance.new("Frame")
                rightSlot.Size = UDim2.new(0, 56, 1, 0)
                rightSlot.Position = UDim2.new(1, -60, 0, 0)
                rightSlot.BackgroundTransparency = 1
                rightSlot.Parent = row
                local rl = Instance.new("UIListLayout")
                rl.FillDirection = Enum.FillDirection.Horizontal
                rl.HorizontalAlignment = Enum.HorizontalAlignment.Right
                rl.VerticalAlignment = Enum.VerticalAlignment.Center
                rl.Padding = UDim.new(0, 4)
                rl.Parent = rightSlot

                local function updateVisual()
                    check.BackgroundColor3 = toggle.Value and CutePinkTheme.AccentColor or CutePinkTheme.MainColor
                end

                function toggle:SetValue(v)
                    toggle.Value = v and true or false
                    updateVisual()
                    for _, fn in ipairs(toggle._callbacks) do
                        task.spawn(fn, toggle.Value)
                    end
                end

                function toggle:OnChanged(fn)
                    table.insert(toggle._callbacks, fn)
                end

                updateVisual()
                BindTap(row, function()
                    toggle:SetValue(not toggle.Value)
                end)

                Toggles[id] = toggle
                local mixin = AttachPickers(row, rightSlot)
                mixin.SetValue = function(_, v) toggle:SetValue(v) end
                mixin.OnChanged = function(_, fn) toggle:OnChanged(fn) end
                return mixin
            end

            function GroupObj:AddButton(bCfg)
                local btn = Instance.new("TextButton")
                btn.Size = UDim2.new(1, 0, 0, 28)
                btn.BackgroundColor3 = CutePinkTheme.BackgroundColor
                btn.Font = Enum.Font.GothamSemibold
                btn.TextSize = 12
                btn.TextColor3 = CutePinkTheme.FontColor
                btn.Text = bCfg.Text or "Button"
                btn.AutoButtonColor = false
                btn.LayoutOrder = nextOrder()
                btn.Parent = box
                AddCorner(btn, 6)
                AddStroke(btn, CutePinkTheme.OutlineColor, 1)

                local armed = false
                BindTap(btn, function()
                    if bCfg.DoubleClick and not armed then
                        armed = true
                        local oldText = btn.Text
                        btn.Text = "Tap again ♡"
                        task.delay(1.5, function()
                            armed = false
                            if btn and btn.Parent then
                                btn.Text = oldText
                            end
                        end)
                        return
                    end
                    armed = false
                    if bCfg.Func then
                        task.spawn(bCfg.Func)
                    end
                end)
                return btn
            end

            function GroupObj:AddSlider(id, sCfg)
                local minV = sCfg.Min or 0
                local maxV = sCfg.Max or 100
                local rounding = sCfg.Rounding or 0
                local slider = {
                    Value = sCfg.Default or minV,
                    _callbacks = {},
                }
                if sCfg.Callback then
                    table.insert(slider._callbacks, sCfg.Callback)
                end

                local wrap = Instance.new("Frame")
                wrap.Size = UDim2.new(1, 0, 0, 36)
                wrap.BackgroundTransparency = 1
                wrap.LayoutOrder = nextOrder()
                wrap.Parent = box

                local lbl = Instance.new("TextLabel")
                lbl.Size = UDim2.new(1, 0, 0, 16)
                lbl.BackgroundTransparency = 1
                lbl.Font = Enum.Font.GothamSemibold
                lbl.TextSize = 11
                lbl.TextColor3 = CutePinkTheme.FontColor
                lbl.TextXAlignment = Enum.TextXAlignment.Left
                lbl.Parent = wrap

                local track = Instance.new("Frame")
                track.Size = UDim2.new(1, 0, 0, 14)
                track.Position = UDim2.new(0, 0, 0, 19)
                track.BackgroundColor3 = CutePinkTheme.BackgroundColor
                track.BorderSizePixel = 0
                track.Active = true
                track.Parent = wrap
                AddCorner(track, 6)
                AddStroke(track, CutePinkTheme.OutlineColor, 1)

                local fill = Instance.new("Frame")
                fill.BackgroundColor3 = CutePinkTheme.AccentColor
                fill.BorderSizePixel = 0
                fill.Parent = track
                AddCorner(fill, 6)

                local function formatVal(v)
                    local mult = 10 ^ rounding
                    return math.floor(v * mult + 0.5) / mult
                end

                local function updateVisual()
                    local pct = math.clamp((slider.Value - minV) / math.max(maxV - minV, 0.0001), 0, 1)
                    fill.Size = UDim2.new(pct, 0, 1, 0)
                    lbl.Text = string.format("%s: %s", sCfg.Text or id, tostring(slider.Value))
                end

                function slider:SetValue(v)
                    slider.Value = math.clamp(formatVal(v), minV, maxV)
                    updateVisual()
                    for _, fn in ipairs(slider._callbacks) do
                        task.spawn(fn, slider.Value)
                    end
                end

                function slider:OnChanged(fn)
                    table.insert(slider._callbacks, fn)
                end

                local function setFromX(absX)
                    local width = math.max(track.AbsoluteSize.X, 1)
                    local pct = math.clamp((absX - track.AbsolutePosition.X) / width, 0, 1)
                    slider:SetValue(minV + (maxV - minV) * pct)
                end

                local activeInput = nil
                table.insert(Library._internalConns, track.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        activeInput = input
                        setFromX(input.Position.X)
                    end
                end))
                table.insert(Library._internalConns, UserInputService.InputChanged:Connect(function(input)
                    if not activeInput then return end
                    if input == activeInput or (activeInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement) then
                        setFromX(input.Position.X)
                    end
                end))
                table.insert(Library._internalConns, UserInputService.InputEnded:Connect(function(input)
                    if activeInput and input == activeInput then
                        activeInput = nil
                    end
                end))

                updateVisual()
                Options[id] = slider
                return slider
            end

            function GroupObj:AddInput(id, iCfg)
                local inp = {
                    Value = iCfg.Default or "",
                    _callbacks = {},
                }
                if iCfg.Callback then
                    table.insert(inp._callbacks, iCfg.Callback)
                end

                local tb = Instance.new("TextBox")
                tb.Size = UDim2.new(1, 0, 0, 28)
                tb.BackgroundColor3 = CutePinkTheme.BackgroundColor
                tb.Font = Enum.Font.Gotham
                tb.TextSize = 12
                tb.TextColor3 = CutePinkTheme.FontColor
                tb.PlaceholderColor3 = Color3.fromRGB(165, 120, 145)
                tb.PlaceholderText = iCfg.Placeholder or iCfg.Text or ""
                tb.Text = inp.Value
                tb.ClearTextOnFocus = false
                tb.LayoutOrder = nextOrder()
                tb.Parent = box
                AddCorner(tb, 6)
                AddStroke(tb, CutePinkTheme.OutlineColor, 1)

                tb.FocusLost:Connect(function()
                    inp.Value = tb.Text
                    for _, fn in ipairs(inp._callbacks) do
                        task.spawn(fn, inp.Value)
                    end
                end)

                function inp:SetValue(v)
                    inp.Value = tostring(v)
                    tb.Text = inp.Value
                end

                function inp:OnChanged(fn)
                    table.insert(inp._callbacks, fn)
                end

                Options[id] = inp
                return inp
            end

            function GroupObj:AddDropdown(id, dCfg)
                local isMulti = dCfg.Multi == true
                local values = dCfg.Values or {}
                local dd = {
                    Values = values,
                    Value = isMulti and {} or nil,
                    _callbacks = {},
                }
                if dCfg.Callback then
                    table.insert(dd._callbacks, dCfg.Callback)
                end

                if isMulti then
                    if type(dCfg.Default) == "table" then
                        for k, v in pairs(dCfg.Default) do
                            if type(k) == "number" then
                                dd.Value[v] = true
                            else
                                dd.Value[k] = v
                            end
                        end
                    end
                else
                    if type(dCfg.Default) == "number" then
                        dd.Value = values[dCfg.Default]
                    elseif dCfg.Default ~= nil then
                        dd.Value = dCfg.Default
                    elseif not dCfg.AllowNull then
                        dd.Value = values[1]
                    end
                end

                local headerBtn = Instance.new("TextButton")
                headerBtn.Size = UDim2.new(1, 0, 0, 28)
                headerBtn.BackgroundColor3 = CutePinkTheme.BackgroundColor
                headerBtn.Font = Enum.Font.GothamSemibold
                headerBtn.TextSize = 11
                headerBtn.TextColor3 = CutePinkTheme.FontColor
                headerBtn.TextXAlignment = Enum.TextXAlignment.Left
                headerBtn.TextTruncate = Enum.TextTruncate.AtEnd
                headerBtn.AutoButtonColor = false
                headerBtn.LayoutOrder = nextOrder()
                headerBtn.Parent = box
                AddCorner(headerBtn, 6)
                AddStroke(headerBtn, CutePinkTheme.OutlineColor, 1)

                local pad = Instance.new("UIPadding")
                pad.PaddingLeft = UDim.new(0, 8)
                pad.PaddingRight = UDim.new(0, 8)
                pad.Parent = headerBtn

                local listFrame = Instance.new("Frame")
                listFrame.Size = UDim2.new(1, 0, 0, 0)
                listFrame.AutomaticSize = Enum.AutomaticSize.Y
                listFrame.BackgroundColor3 = CutePinkTheme.BackgroundColor
                listFrame.Visible = false
                listFrame.LayoutOrder = nextOrder()
                listFrame.Parent = box
                AddCorner(listFrame, 6)
                AddStroke(listFrame, CutePinkTheme.OutlineColor, 1)

                local listLay = Instance.new("UIListLayout")
                listLay.Padding = UDim.new(0, 3)
                listLay.Parent = listFrame

                local listPad = Instance.new("UIPadding")
                listPad.PaddingTop = UDim.new(0, 4)
                listPad.PaddingBottom = UDim.new(0, 4)
                listPad.PaddingLeft = UDim.new(0, 4)
                listPad.PaddingRight = UDim.new(0, 4)
                listPad.Parent = listFrame

                local function updateHeader()
                    local preview = "None"
                    if isMulti then
                        local picked = {}
                        for k, on in pairs(dd.Value) do
                            if on then table.insert(picked, k) end
                        end
                        if #picked > 0 then
                            preview = table.concat(picked, ", ")
                        end
                    elseif dd.Value ~= nil then
                        preview = tostring(dd.Value)
                    end
                    headerBtn.Text = string.format("%s: %s", dCfg.Text or id, preview)
                end

                local function rebuildItems()
                    for _, ch in ipairs(listFrame:GetChildren()) do
                        if ch:IsA("TextButton") then
                            ch:Destroy()
                        end
                    end
                    for _, val in ipairs(dd.Values) do
                        local itemBtn = Instance.new("TextButton")
                        itemBtn.Size = UDim2.new(1, 0, 0, 24)
                        itemBtn.Font = Enum.Font.Gotham
                        itemBtn.TextSize = 11
                        itemBtn.Text = tostring(val)
                        itemBtn.AutoButtonColor = false
                        itemBtn.Parent = listFrame
                        AddCorner(itemBtn, 5)

                        local function paint()
                            local selected = isMulti and dd.Value[val] or (dd.Value == val)
                            itemBtn.BackgroundColor3 = selected and CutePinkTheme.AccentColor or CutePinkTheme.MainColor
                            itemBtn.TextColor3 = selected and CutePinkTheme.Black or CutePinkTheme.FontColor
                        end
                        paint()

                        BindTap(itemBtn, function()
                            if isMulti then
                                dd.Value[val] = not dd.Value[val]
                                if not dd.Value[val] then dd.Value[val] = nil end
                                paint()
                            else
                                dd.Value = val
                                listFrame.Visible = false
                                rebuildItems()
                            end
                            updateHeader()
                            for _, fn in ipairs(dd._callbacks) do
                                task.spawn(fn, dd.Value)
                            end
                        end)
                    end
                end

                function dd:SetValues(newVals)
                    dd.Values = newVals or {}
                    rebuildItems()
                    updateHeader()
                end

                function dd:SetValue(v)
                    dd.Value = v
                    rebuildItems()
                    updateHeader()
                    for _, fn in ipairs(dd._callbacks) do
                        task.spawn(fn, dd.Value)
                    end
                end

                function dd:OnChanged(fn)
                    table.insert(dd._callbacks, fn)
                end

                BindTap(headerBtn, function()
                    listFrame.Visible = not listFrame.Visible
                end)

                rebuildItems()
                updateHeader()
                Options[id] = dd
                return dd
            end

            return GroupObj
        end

        function TabObj:AddLeftGroupbox(title)
            return CreateGroupbox(leftCol, title)
        end

        function TabObj:AddRightGroupbox(title)
            return CreateGroupbox(rightCol, title)
        end

        return TabObj
    end

    return WindowObj
end

-- Lightweight built-in Config / Theme shims (no external HTTP needed)
local ThemeManager = { BuiltInThemes = {} }
function ThemeManager:SetLibrary() end
function ThemeManager:SetFolder() end
function ThemeManager:ApplyToTab() end

local SaveManager = { _folder = "AngelCutePink/configs" }
function SaveManager:SetLibrary() end
function SaveManager:IgnoreThemeSettings() end
function SaveManager:SetIgnoreIndexes() end
function SaveManager:SetFolder(f) self._folder = f end
function SaveManager:LoadAutoloadConfig() end
function SaveManager:BuildConfigSection(tab)
    local cfgBox = tab:AddRightGroupbox("✿ Config")
    cfgBox:AddInput("ConfigName", { Default = "default", Placeholder = "Config name..." })
    cfgBox:AddButton({
        Text = "Save Config ♡",
        Func = function()
            if type(writefile) ~= "function" then
                Library:Notify("Save not supported on this executor", 2)
                return
            end
            pcall(function()
                if type(makefolder) == "function" then
                    makefolder("AngelCutePink")
                    makefolder(SaveManager._folder)
                end
                local data = { toggles = {}, options = {} }
                for k, t in pairs(Toggles) do data.toggles[k] = t.Value end
                for k, o in pairs(Options) do
                    if type(o.Value) == "boolean" or type(o.Value) == "number" or type(o.Value) == "string" then
                        data.options[k] = o.Value
                    end
                end
                local name = (Options.ConfigName and Options.ConfigName.Value ~= "" and Options.ConfigName.Value) or "default"
                writefile(SaveManager._folder .. "/" .. name .. ".json", HttpService:JSONEncode(data))
                Library:Notify("Saved config: " .. name .. " ♡", 2)
            end)
        end,
    })
    cfgBox:AddButton({
        Text = "Load Config ♡",
        Func = function()
            if type(readfile) ~= "function" or type(isfile) ~= "function" then
                Library:Notify("Load not supported on this executor", 2)
                return
            end
            pcall(function()
                local name = (Options.ConfigName and Options.ConfigName.Value ~= "" and Options.ConfigName.Value) or "default"
                local path = SaveManager._folder .. "/" .. name .. ".json"
                if not isfile(path) then
                    Library:Notify("Config not found: " .. name, 2)
                    return
                end
                local data = HttpService:JSONDecode(readfile(path))
                for k, v in pairs(data.toggles or {}) do
                    if Toggles[k] then Toggles[k]:SetValue(v) end
                end
                for k, v in pairs(data.options or {}) do
                    if Options[k] and Options[k].SetValue then Options[k]:SetValue(v) end
                end
                Library:Notify("Loaded config: " .. name .. " ♡", 2)
            end)
        end,
    })
end

local function ApplyCutePinkTheme()
    Library.BackgroundColor = CutePinkTheme.BackgroundColor
    Library.MainColor = CutePinkTheme.MainColor
    Library.AccentColor = CutePinkTheme.AccentColor
    Library.OutlineColor = CutePinkTheme.OutlineColor
    Library.FontColor = CutePinkTheme.FontColor
    Library.Black = CutePinkTheme.Black
end

local function ApplyCuteRounding() end

-- Create Main Window
local Window = Library:CreateWindow({
    Title = "୨୧ Angel ♡ Cute Pink UI ୨୧",
    Center = true,
    AutoShow = true,
    TabPadding = 8,
    MenuFadeTime = 0.2,
})

-- Tabs
local Tabs = {
    Main = Window:AddTab("♡ Main"),
    Combat = Window:AddTab("♡ Combat"),
    Visuals = Window:AddTab("✿ Visuals"),
    Skins = Window:AddTab("✿ Skins"),
    Misc = Window:AddTab("✦ Misc"),
    Settings = Window:AddTab("୨୧ Settings"),
}

-- ==========================================
-- MAIN TAB
-- ==========================================
local MovementGroup = Tabs.Main:AddLeftGroupbox("♡ Movement")

MovementGroup:AddToggle("SpeedEnabled", {
    Text = "WalkSpeed Boost",
    Default = false,
    Tooltip = "Enables custom WalkSpeed",
    Callback = function(Value)
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.WalkSpeed = Value and Options.WalkSpeedValue.Value or 16
        end
    end,
})

MovementGroup:AddSlider("WalkSpeedValue", {
    Text = "WalkSpeed",
    Default = 24,
    Min = 16,
    Max = 120,
    Rounding = 0,
    Compact = false,
    Callback = function(Value)
        if Toggles.SpeedEnabled.Value then
            local char = LocalPlayer.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if hum then
                hum.WalkSpeed = Value
            end
        end
    end,
})

MovementGroup:AddToggle("JumpEnabled", {
    Text = "JumpPower Boost",
    Default = false,
    Tooltip = "Enables custom JumpPower",
    Callback = function(Value)
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.UseJumpPower = true
            hum.JumpPower = Value and Options.JumpPowerValue.Value or 50
        end
    end,
})

MovementGroup:AddSlider("JumpPowerValue", {
    Text = "JumpPower",
    Default = 65,
    Min = 50,
    Max = 200,
    Rounding = 0,
    Compact = false,
    Callback = function(Value)
        if Toggles.JumpEnabled.Value then
            local char = LocalPlayer.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if hum then
                hum.UseJumpPower = true
                hum.JumpPower = Value
            end
        end
    end,
})

local ActionsGroup = Tabs.Main:AddRightGroupbox("✿ Quick Actions")

ActionsGroup:AddDropdown("AuraStyle", {
    Values = { "Sakura Petals", "Strawberry Milk", "Starlight", "Cotton Candy" },
    Default = 1,
    Multi = false,
    Text = "Cute Preset",
    Tooltip = "Select a cute visual preset",
    Callback = function(Value)
        Library:Notify("Preset selected: " .. tostring(Value) .. " ♡", 2.5)
    end,
})

ActionsGroup:AddInput("StatusTag", {
    Default = "Angel ♡",
    Numeric = false,
    Finished = true,
    Text = "Custom Watermark Tag",
    Tooltip = "Press Enter to update watermark label",
    Placeholder = "Enter tag...",
    Callback = function(Value)
        Library:Notify("Tag updated to: " .. tostring(Value), 2)
    end,
})

ActionsGroup:AddDivider()

ActionsGroup:AddButton({
    Text = "Reset Character ♡",
    Func = function()
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.Health = 0
        end
    end,
    DoubleClick = true,
    Tooltip = "Double-click to respawn",
})

-- ==========================================
-- COMBAT TAB (AIMBOT + WALLCHECK + MOBILE)
-- ==========================================
local AimbotGroup = Tabs.Combat:AddLeftGroupbox("♡ Aimbot")

AimbotGroup:AddToggle("AimbotEnabled", {
    Text = "Enable Aimbot",
    Default = false,
    Tooltip = "Master toggle for quick aimbot",
}):AddKeyPicker("AimbotKeybind", {
    Default = "E",
    SyncToggleState = false,
    Mode = "Hold",
    Text = "Aimbot Key",
    NoUI = false,
})

AimbotGroup:AddToggle("AimbotWallcheck", {
    Text = "Wallcheck",
    Default = true,
    Tooltip = "Only lock onto targets visible from camera",
})

AimbotGroup:AddToggle("AimbotTeamCheck", {
    Text = "Team Check",
    Default = true,
    Tooltip = "Ignore teammates",
})

AimbotGroup:AddDropdown("AimbotPart", {
    Values = { "Head", "HumanoidRootPart", "UpperTorso" },
    Default = 1,
    Multi = false,
    Text = "Target Part",
})

AimbotGroup:AddSlider("AimbotSmoothness", {
    Text = "Smoothness",
    Default = 0.35,
    Min = 0.05,
    Max = 1,
    Rounding = 2,
    Compact = false,
    Tooltip = "1 = instant snap, lower = smoother",
})

local function GetPlayerNames()
    local names = {}
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            table.insert(names, plr.Name)
        end
    end
    table.sort(names)
    return names
end

AimbotGroup:AddDropdown("AimbotTargetList", {
    Values = GetPlayerNames(),
    Multi = true,
    AllowNull = true,
    Text = "Target List",
    Tooltip = "Pick specific players to target (none selected = all)",
})

AimbotGroup:AddButton({
    Text = "Clear Target List ♡",
    Func = function()
        if Options.AimbotTargetList then
            Options.AimbotTargetList:SetValue({})
        end
    end,
})

local AimbotVisualGroup = Tabs.Combat:AddRightGroupbox("✿ FOV & Mobile")

AimbotVisualGroup:AddToggle("ShowFOVCircle", {
    Text = "Show FOV Circle",
    Default = true,
    Tooltip = "Draws aimbot FOV circle",
}):AddColorPicker("FOVCircleColor", {
    Default = CutePinkTheme.AccentColor,
    Title = "FOV Color ♡",
    Transparency = 0,
})

AimbotVisualGroup:AddSlider("AimbotFOV", {
    Text = "FOV Radius",
    Default = 140,
    Min = 20,
    Max = 500,
    Rounding = 0,
    Compact = false,
})

AimbotVisualGroup:AddToggle("ShowMobileButton", {
    Text = "Show Mobile Button",
    Default = true,
    Tooltip = "Draggable on-screen button for mobile/touch",
})

local SilentAimGroup = Tabs.Combat:AddRightGroupbox("✦ Silent Aim")

SilentAimGroup:AddToggle("SilentAimEnabled", {
    Text = "Enable Silent Aim",
    Default = false,
    Tooltip = "Redirects shots to target without moving camera",
}):AddKeyPicker("SilentAimKeybind", {
    Default = "Q",
    SyncToggleState = true,
    Mode = "Toggle",
    Text = "Silent Aim Key",
    NoUI = false,
})

SilentAimGroup:AddToggle("SilentAimWallcheck", {
    Text = "Wallcheck",
    Default = true,
    Tooltip = "Only hit visible targets",
})

SilentAimGroup:AddToggle("SilentAimTeamCheck", {
    Text = "Team Check",
    Default = true,
    Tooltip = "Ignore teammates",
})

SilentAimGroup:AddDropdown("SilentAimPart", {
    Values = { "Head", "UpperTorso", "HumanoidRootPart", "Random" },
    Default = 1,
    Multi = false,
    Text = "Target Part",
})

SilentAimGroup:AddSlider("SilentAimHitChance", {
    Text = "Hit Chance %",
    Default = 100,
    Min = 1,
    Max = 100,
    Rounding = 0,
    Compact = true,
})

SilentAimGroup:AddToggle("ShowSilentFOV", {
    Text = "Show Silent FOV",
    Default = false,
}):AddColorPicker("SilentFOVColor", {
    Default = Color3.fromRGB(255, 170, 210),
    Title = "Silent FOV Color ♡",
    Transparency = 0,
})

SilentAimGroup:AddSlider("SilentAimFOV", {
    Text = "Silent FOV",
    Default = 160,
    Min = 20,
    Max = 500,
    Rounding = 0,
    Compact = true,
})

-- ==========================================
-- VISUALS TAB
-- ==========================================
local EspGroup = Tabs.Visuals:AddLeftGroupbox("✿ Player ESP")

EspGroup:AddToggle("EspEnabled", {
    Text = "Enable ESP",
    Default = false,
    Tooltip = "Master toggle for all ESP features",
})

EspGroup:AddToggle("EspTeamCheck", {
    Text = "Team Check",
    Default = true,
    Tooltip = "Hide ESP on teammates",
})

EspGroup:AddDivider()

EspGroup:AddToggle("EspName", {
    Text = "Name ESP",
    Default = false,
}):AddColorPicker("EspNameColor", {
    Default = CutePinkTheme.FontColor,
    Title = "Name Color ♡",
    Transparency = 0,
})

EspGroup:AddToggle("EspBox", {
    Text = "Box ESP",
    Default = false,
}):AddColorPicker("EspBoxColor", {
    Default = CutePinkTheme.AccentColor,
    Title = "Box Color ♡",
    Transparency = 0,
})

EspGroup:AddToggle("EspTracer", {
    Text = "Tracer ESP",
    Default = false,
}):AddColorPicker("EspTracerColor", {
    Default = CutePinkTheme.AccentColor,
    Title = "Tracer Color ♡",
    Transparency = 0,
})

EspGroup:AddToggle("EspWeapon", {
    Text = "Weapon ESP",
    Default = false,
}):AddColorPicker("EspWeaponColor", {
    Default = Color3.fromRGB(255, 200, 225),
    Title = "Weapon Color ♡",
    Transparency = 0,
})

EspGroup:AddToggle("EspHealthbar", {
    Text = "Healthbar ESP",
    Default = false,
}):AddColorPicker("EspHealthColor", {
    Default = Color3.fromRGB(160, 240, 185),
    Title = "Healthbar Color ♡",
    Transparency = 0,
})

local WorldGroup = Tabs.Visuals:AddRightGroupbox("✦ Lighting & Atmosphere")

WorldGroup:AddToggle("AmbientEnabled", {
    Text = "Custom Ambient",
    Default = false,
}):AddColorPicker("AmbientColor", {
    Default = Color3.fromRGB(255, 185, 220),
    Title = "Ambient Color ♡",
    Transparency = 0,
}):AddColorPicker("OutdoorAmbientColor", {
    Default = Color3.fromRGB(210, 155, 190),
    Title = "Outdoor Ambient ♡",
    Transparency = 0,
})

WorldGroup:AddSlider("BrightnessValue", {
    Text = "Brightness",
    Default = Lighting.Brightness,
    Min = 0,
    Max = 5,
    Rounding = 1,
    Compact = true,
})

WorldGroup:AddSlider("ClockTimeValue", {
    Text = "Time of Day",
    Default = math.floor(Lighting.ClockTime),
    Min = 0,
    Max = 24,
    Rounding = 1,
    Compact = true,
})

WorldGroup:AddDivider()

WorldGroup:AddToggle("ColorCorrectionEnabled", {
    Text = "Color Correction",
    Default = false,
}):AddColorPicker("CC_TintColor", {
    Default = Color3.fromRGB(255, 225, 240),
    Title = "CC Tint ♡",
    Transparency = 0,
})

WorldGroup:AddSlider("CC_Brightness", {
    Text = "CC Brightness",
    Default = 0,
    Min = -1,
    Max = 1,
    Rounding = 2,
    Compact = true,
})

WorldGroup:AddSlider("CC_Contrast", {
    Text = "CC Contrast",
    Default = 0,
    Min = -1,
    Max = 1,
    Rounding = 2,
    Compact = true,
})

WorldGroup:AddSlider("CC_Saturation", {
    Text = "CC Saturation",
    Default = 0.1,
    Min = -1,
    Max = 1,
    Rounding = 2,
    Compact = true,
})

WorldGroup:AddDivider()

WorldGroup:AddToggle("AtmosphereEnabled", {
    Text = "Atmosphere",
    Default = false,
}):AddColorPicker("Atm_Color", {
    Default = Color3.fromRGB(255, 200, 228),
    Title = "Atmosphere Color ♡",
    Transparency = 0,
}):AddColorPicker("Atm_Decay", {
    Default = Color3.fromRGB(160, 110, 145),
    Title = "Atmosphere Decay ♡",
    Transparency = 0,
})

WorldGroup:AddSlider("Atm_Density", {
    Text = "Atm Density",
    Default = 0.3,
    Min = 0,
    Max = 1,
    Rounding = 2,
    Compact = true,
})

WorldGroup:AddSlider("Atm_Haze", {
    Text = "Atm Haze",
    Default = 1.5,
    Min = 0,
    Max = 10,
    Rounding = 1,
    Compact = true,
})

WorldGroup:AddSlider("Atm_Glare", {
    Text = "Atm Glare",
    Default = 0.2,
    Min = 0,
    Max = 10,
    Rounding = 1,
    Compact = true,
})

WorldGroup:AddDivider()

WorldGroup:AddToggle("FogEnabled", {
    Text = "Custom Fog",
    Default = false,
}):AddColorPicker("FogColor", {
    Default = Color3.fromRGB(255, 205, 230),
    Title = "Fog Color ♡",
    Transparency = 0,
})

WorldGroup:AddSlider("FogStartValue", {
    Text = "Fog Start",
    Default = 0,
    Min = 0,
    Max = 1000,
    Rounding = 0,
    Compact = true,
})

WorldGroup:AddSlider("FogEndValue", {
    Text = "Fog End",
    Default = 500,
    Min = 10,
    Max = 5000,
    Rounding = 0,
    Compact = true,
})

WorldGroup:AddDivider()

WorldGroup:AddToggle("TintEnabled", {
    Text = "Screen Tint",
    Default = false,
}):AddColorPicker("TintColor", {
    Default = Color3.fromRGB(255, 195, 225),
    Title = "Tint Color ♡",
    Transparency = 0,
})

local CharFxGroup = Tabs.Visuals:AddRightGroupbox("♡ Character Effects")

CharFxGroup:AddToggle("ParticleAura", {
    Text = "Character Effects",
    Default = false,
}):AddColorPicker("ParticleAuraColor", {
    Default = Color3.fromRGB(133, 220, 255),
    Title = "Aura Color ♡",
    Transparency = 0.2,
})

CharFxGroup:AddDropdown("ParticleAuraList", {
    Values = {
        "Beams", "Celestial", "Circulation", "Electricity", "Flow", "Fog", "Gate", "Gemini",
        "Godly", "Halo", "Heavenly", "Leaves", "Light", "Mist", "Radiance", "Reflection",
        "Ribbon", "Ring", "Ropes", "Sakura Whirl", "Sakura", "Slashes", "Smoke", "Specs",
        "Sun", "Tornado", "Triangles", "Uplift", "Void", "Waterfall", "Whirl", "Wings",
    },
    Default = { Wings = true },
    Multi = true,
    AllowNull = true,
    Text = "Particles",
})

CharFxGroup:AddDivider()

CharFxGroup:AddToggle("ChinaHatEnabled", {
    Text = "China Hat",
    Default = false,
}):AddColorPicker("ChinaHatColor", {
    Default = Color3.fromRGB(255, 255, 255),
    Title = "Hat Color ♡",
    Transparency = 0,
}):AddColorPicker("ChinaHatOutlineColor", {
    Default = Color3.fromRGB(255, 255, 255),
    Title = "Outline Color ♡",
    Transparency = 0,
})

CharFxGroup:AddSlider("ChinaHatOffset", {
    Text = "Height Offset",
    Default = 0,
    Min = -20,
    Max = 20,
    Rounding = 1,
    Compact = true,
})

CharFxGroup:AddSlider("ChinaHatScale", {
    Text = "Hat Scale",
    Default = 0,
    Min = -10,
    Max = 10,
    Rounding = 1,
    Compact = true,
})

CharFxGroup:AddToggle("ChinaHatRemoveAcc", {
    Text = "Remove Accessories",
    Default = false,
})

CharFxGroup:AddToggle("ChinaHatAlwaysUp", {
    Text = "Always Upright",
    Default = false,
})

CharFxGroup:AddDivider()

CharFxGroup:AddToggle("JumpEffectsEnabled", {
    Text = "Jump Effects",
    Default = false,
}):AddColorPicker("JumpEffectsColor", {
    Default = Color3.fromRGB(255, 255, 255),
    Title = "Landing Color ♡",
    Transparency = 0,
})

CharFxGroup:AddSlider("JumpEffectsStartSize", {
    Text = "Start Size",
    Default = 0.3,
    Min = 0,
    Max = 10,
    Rounding = 1,
    Compact = true,
})

CharFxGroup:AddSlider("JumpEffectsEndSize", {
    Text = "End Size",
    Default = 2.2,
    Min = 1,
    Max = 20,
    Rounding = 1,
    Compact = true,
})

CharFxGroup:AddDropdown("JumpEffectsEasing", {
    Values = { "Linear", "Ease Out Quad", "Ease Out Cubic", "Ease Out Bounce" },
    Default = 2,
    Multi = false,
    Text = "Easing Function",
})

local SkyWeatherGroup = Tabs.Visuals:AddLeftGroupbox("✿ Sky, Weather & Audio")

SkyWeatherGroup:AddToggle("SkyboxEnabled", {
    Text = "Custom Skybox",
    Default = false,
})

SkyWeatherGroup:AddDropdown("SkyboxPreset", {
    Values = { "pink", "stormy", "blue space", "black storm", "realistic", "sakura sunset", "violet nebula", "cotton candy" },
    Default = 1,
    Multi = false,
    Text = "Skybox",
})

SkyWeatherGroup:AddDivider()

SkyWeatherGroup:AddToggle("WeatherEnabled", {
    Text = "Weather",
    Default = false,
}):AddColorPicker("WeatherColor", {
    Default = Color3.fromRGB(255, 255, 255),
    Title = "Weather Color ♡",
    Transparency = 0,
})

SkyWeatherGroup:AddDropdown("WeatherType", {
    Values = { "light rain", "rain", "snow" },
    Default = 2,
    Multi = false,
    Text = "Weather Type",
})

SkyWeatherGroup:AddSlider("WeatherRate", {
    Text = "Weather Rate %",
    Default = 100,
    Min = 1,
    Max = 100,
    Rounding = 0,
    Compact = true,
})

SkyWeatherGroup:AddDivider()

SkyWeatherGroup:AddToggle("BgNoiseEnabled", {
    Text = "Background Noise",
    Default = false,
})

SkyWeatherGroup:AddDropdown("BgNoiseSound", {
    Values = { "windy winter", "light rain", "thunderstorm", "night", "day" },
    Default = 4,
    Multi = false,
    Text = "Ambient Sound",
})

SkyWeatherGroup:AddSlider("BgNoiseVolume", {
    Text = "Noise Volume %",
    Default = 25,
    Min = 0,
    Max = 100,
    Rounding = 0,
    Compact = true,
})

SkyWeatherGroup:AddDivider()

SkyWeatherGroup:AddToggle("TexturesEnabled", {
    Text = "Custom Textures",
    Default = false,
})

SkyWeatherGroup:AddDropdown("TexturePack", {
    Values = { "minecraft" },
    Default = 1,
    Multi = false,
    Text = "Texture Pack",
})

-- ==========================================
-- SKINS TAB
-- ==========================================
local SkinsEditorGroup = Tabs.Skins:AddLeftGroupbox("✿ Skin Changer")
local SkinsAudioGroup = Tabs.Skins:AddRightGroupbox("✦ Skin Audio & Status")

local skinModules = ReplicatedStorage:FindFirstChild("SkinModules") or ReplicatedStorage:WaitForChild("SkinModules", 2)
local skinAssets = ReplicatedStorage:FindFirstChild("SkinAssets")
local skinsList = {}
local gunList = {}
local selectedSkins = {}

local function NormalizeGunName(raw)
    local s = tostring(raw):lower()
    return s:match("^%[(.+)%]$") or s
end

local ignoredGunNames = {
    house = true,
    mask = true,
    wallet = true,
    bat = true,
    vehicle = true,
    vehicles = true,
}

local skinModuleTable = nil

local function PopulateSkins()
    skinModules = skinModules or ReplicatedStorage:FindFirstChild("SkinModules")
    skinAssets = skinAssets or ReplicatedStorage:FindFirstChild("SkinAssets")

    if skinModules and not skinModuleTable then
        local ok, res = pcall(require, skinModules)
        if ok and type(res) == "table" then
            skinModuleTable = res
        end
    end

    local function ensureGun(gunName)
        if not skinsList[gunName] then
            skinsList[gunName] = {}
            table.insert(gunList, gunName)
        end
        return skinsList[gunName]
    end

    if skinModuleTable then
        for gun, skinTable in pairs(skinModuleTable) do
            local gunName = NormalizeGunName(gun)
            if not ignoredGunNames[gunName] and type(skinTable) == "table" then
                local entries = ensureGun(gunName)
                for skinName, skinData in pairs(skinTable) do
                    entries[skinName] = skinData
                end
            end
        end
    end

    if skinModules then
        local knivesFolder = skinModules:FindFirstChild("Knives")
        if knivesFolder then
            local knifeEntries = ensureGun("knife")
            for _, child in ipairs(knivesFolder:GetChildren()) do
                if not knifeEntries[child.Name] then
                    knifeEntries[child.Name] = {}
                end
            end
        end

        local meshesFolder = skinModules:FindFirstChild("Meshes")
        if meshesFolder then
            for _, skinFolder in ipairs(meshesFolder:GetChildren()) do
                local sName = skinFolder.Name
                for _, item in ipairs(skinFolder:GetChildren()) do
                    local lower = item.Name:lower()
                    if lower:find("rev") then
                        ensureGun("revolver")[sName] = ensureGun("revolver")[sName] or {}
                    elseif lower:find("db") then
                        ensureGun("doublebarrel")[sName] = ensureGun("doublebarrel")[sName] or {}
                        ensureGun("double-barrel sg")[sName] = ensureGun("double-barrel sg")[sName] or {}
                    elseif lower:find("tac") then
                        ensureGun("tacticalshotgun")[sName] = ensureGun("tacticalshotgun")[sName] or {}
                    elseif lower:find("smg") then
                        ensureGun("smg")[sName] = ensureGun("smg")[sName] or {}
                    elseif lower:find("shotgun") then
                        ensureGun("shotgun")[sName] = ensureGun("shotgun")[sName] or {}
                    elseif lower:find("knife") then
                        ensureGun("knife")[sName] = ensureGun("knife")[sName] or {}
                    end
                end
            end
        end
    end

    if skinAssets then
        local shootSounds = skinAssets:FindFirstChild("GunShootSounds")
        if shootSounds then
            for _, gunFolder in ipairs(shootSounds:GetChildren()) do
                local gunName = NormalizeGunName(gunFolder.Name)
                if not ignoredGunNames[gunName] then
                    local entries = ensureGun(gunName)
                    for _, snd in ipairs(gunFolder:GetChildren()) do
                        if not entries[snd.Name] then
                            entries[snd.Name] = {}
                        end
                    end
                end
            end
        end
    end

    table.sort(gunList)
end

PopulateSkins()

local function GetSkinsForAliases(aliases)
    local out = { "Default" }
    local seen = { Default = true }
    for _, alias in ipairs(aliases) do
        if skinsList[alias] then
            for skinName in pairs(skinsList[alias]) do
                if not seen[skinName] then
                    seen[skinName] = true
                    table.insert(out, skinName)
                end
            end
        end
    end
    table.sort(out, function(a, b)
        if a == "Default" then return true end
        if b == "Default" then return false end
        return a < b
    end)
    return out
end

local DB_SKINS = GetSkinsForAliases({ "doublebarrel", "double-barrel sg", "double barrel" })
local REV_SKINS = GetSkinsForAliases({ "revolver" })
local TAC_SKINS = GetSkinsForAliases({ "tacticalshotgun", "tactical shotgun" })
local SMG_SKINS = GetSkinsForAliases({ "smg" })
local SHOTGUN_SKINS = GetSkinsForAliases({ "shotgun" })
local KNIFE_SKINS = GetSkinsForAliases({ "knife" })
local BULLET_SKINS = { "Beta", "Lightning", "Frozen", "Arctic", "Blacksteel Dragon", "Black Cat", "Cupid", "None" }

local function SyncSelectedSkins()
    selectedSkins["doublebarrel"] = Options.SkinDoubleBarrel and Options.SkinDoubleBarrel.Value
    selectedSkins["double-barrel sg"] = selectedSkins["doublebarrel"]
    selectedSkins["revolver"] = Options.SkinRevolver and Options.SkinRevolver.Value
    selectedSkins["tacticalshotgun"] = Options.SkinTacticalShotgun and Options.SkinTacticalShotgun.Value
    selectedSkins["smg"] = Options.SkinSMG and Options.SkinSMG.Value
    selectedSkins["shotgun"] = Options.SkinShotgun and Options.SkinShotgun.Value
    selectedSkins["knife"] = Options.SkinKnife and Options.SkinKnife.Value
end

local function ApplyVisualGuns()
    SyncSelectedSkins()
    if not (Toggles.SkinChangerEnabled and Toggles.SkinChangerEnabled.Value) then
        return
    end
    local char = LocalPlayer.Character
    if char then
        local tool = char:FindFirstChildOfClass("Tool")
        if tool and ApplySkin then
            ApplySkin(tool)
        end
    end
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    if backpack and ApplySkin then
        for _, item in ipairs(backpack:GetChildren()) do
            if item:IsA("Tool") then
                ApplySkin(item)
            end
        end
    end
end

local function ApplyBullets()
    if not (Toggles.BulletChangerEnabled and Toggles.BulletChangerEnabled.Value) then
        return
    end
    local chosen = (Options.BulletTexture and Options.BulletTexture.Value) or "Beta"
    local char = LocalPlayer.Character
    if char then
        for _, item in ipairs(char:GetChildren()) do
            if item:IsA("Tool") then
                pcall(function()
                    item:SetAttribute("SKIN", chosen)
                end)
            end
        end
    end
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    if backpack then
        for _, item in ipairs(backpack:GetChildren()) do
            if item:IsA("Tool") then
                pcall(function()
                    item:SetAttribute("SKIN", chosen)
                end)
            end
        end
    end
end

SkinsEditorGroup:AddToggle("SkinChangerEnabled", {
    Text = "Weapon Skins",
    Default = false,
    Callback = function(val)
        if val then
            ApplyVisualGuns()
        end
    end,
})

SkinsEditorGroup:AddDropdown("SkinDoubleBarrel", { Text = "DoubleBarrel Skin", Values = DB_SKINS, Default = 1, Callback = function() ApplyVisualGuns() end })
SkinsEditorGroup:AddDropdown("SkinRevolver", { Text = "Revolver Skin", Values = REV_SKINS, Default = 1, Callback = function() ApplyVisualGuns() end })
SkinsEditorGroup:AddDropdown("SkinTacticalShotgun", { Text = "TacticalShotgun Skin", Values = TAC_SKINS, Default = 1, Callback = function() ApplyVisualGuns() end })
SkinsEditorGroup:AddDropdown("SkinSMG", { Text = "SMG Skin", Values = SMG_SKINS, Default = 1, Callback = function() ApplyVisualGuns() end })
SkinsEditorGroup:AddDropdown("SkinShotgun", { Text = "Shotgun Skin", Values = SHOTGUN_SKINS, Default = 1, Callback = function() ApplyVisualGuns() end })
SkinsEditorGroup:AddDropdown("SkinKnife", { Text = "Knife Skin", Values = KNIFE_SKINS, Default = 1, Callback = function() ApplyVisualGuns() end })

SkinsEditorGroup:AddDivider()

SkinsEditorGroup:AddToggle("BulletChangerEnabled", {
    Text = "Bullet Changer",
    Default = false,
    Callback = function(val)
        if val then
            ApplyBullets()
        end
    end,
})

SkinsEditorGroup:AddDropdown("BulletTexture", {
    Text = "Bullet Texture",
    Values = BULLET_SKINS,
    Default = "Beta",
    Callback = function()
        if Toggles.BulletChangerEnabled and Toggles.BulletChangerEnabled.Value then
            ApplyBullets()
        end
    end,
})

SkinsAudioGroup:AddLabel(
    skinModuleTable and "SkinModules detected ♡" or "SkinModules not found in this game",
    true
)

SkinsAudioGroup:AddButton({
    Text = "Refresh Skins ♡",
    Func = function()
        PopulateSkins()
        if Options.SkinDoubleBarrel then Options.SkinDoubleBarrel:SetValues(GetSkinsForAliases({ "doublebarrel", "double-barrel sg", "double barrel" })) end
        if Options.SkinRevolver then Options.SkinRevolver:SetValues(GetSkinsForAliases({ "revolver" })) end
        if Options.SkinTacticalShotgun then Options.SkinTacticalShotgun:SetValues(GetSkinsForAliases({ "tacticalshotgun", "tactical shotgun" })) end
        if Options.SkinSMG then Options.SkinSMG:SetValues(GetSkinsForAliases({ "smg" })) end
        if Options.SkinShotgun then Options.SkinShotgun:SetValues(GetSkinsForAliases({ "shotgun" })) end
        if Options.SkinKnife then Options.SkinKnife:SetValues(GetSkinsForAliases({ "knife" })) end
        Library:Notify("Refreshed skin lists ♡", 2)
    end,
})

SkinsAudioGroup:AddToggle("SkinSoundsEnabled", {
    Text = "Custom Shoot Sounds",
    Default = true,
    Tooltip = "Plays custom skin shoot sound when enabled",
})

SkinsAudioGroup:AddSlider("SkinSoundVolume", {
    Text = "Shoot Sound Volume",
    Default = 1,
    Min = 0,
    Max = 2,
    Rounding = 2,
    Compact = true,
})

-- ==========================================
-- MISC TAB
-- ==========================================
local UtilityGroup = Tabs.Misc:AddLeftGroupbox("✦ Utilities")

UtilityGroup:AddLabel("Welcome to Angel ♡\nSoft pink custom interface.", true)

UtilityGroup:AddButton({
    Text = "Send Cute Notification ♡",
    Func = function()
        Library:Notify("Have a lovely day! ✿", 3)
    end,
    DoubleClick = false,
})

local AntiStompGroup = Tabs.Misc:AddLeftGroupbox("♡ Anti Stomp")

AntiStompGroup:AddToggle("AntiStompEnabled", {
    Text = "Anti Stomp",
    Default = false,
    Tooltip = "Voids & resets when knocked so you can't be stomped",
})

AntiStompGroup:AddToggle("AntiStompTeleportBack", {
    Text = "Teleport Back",
    Default = false,
    Tooltip = "Teleports back to knock position after respawning",
})

do
    local antiStompPosition = nil
    local antiStompTriggered = false
    local antiStompConn = nil
    local antiStompRespawnConn = nil

    local function IsCharacterKnocked(char)
        if not char then
            return false
        end
        if char:GetAttribute("Knocked") == true or char:GetAttribute("KO") == true then
            return true
        end
        local attrHp = char:GetAttribute("Health")
        if type(attrHp) == "number" and attrHp <= 5 then
            return true
        end
        local body = char:FindFirstChild("BodyEffects")
        local ko = body and body:FindFirstChild("K.O")
        if ko and ko.Value == true then
            return true
        end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum and hum.Health > 0 and hum.Health <= 5 and (hum.PlatformStand or hum:GetState() == Enum.HumanoidStateType.Physics) then
            return true
        end
        return false
    end

    local function DoAntiStomp(char)
        if antiStompTriggered then
            return
        end
        antiStompTriggered = true

        local hrp = char:FindFirstChild("HumanoidRootPart")
        if hrp and hrp.Position.Y > -100 then
            antiStompPosition = hrp.CFrame
        end

        local voidY = math.min((Workspace.FallenPartsDestroyHeight or -500) - 80, -600)
        local hum = char:FindFirstChildOfClass("Humanoid")

        pcall(function()
            local me = ReplicatedStorage:FindFirstChild("MainEvent")
            if me then
                me:FireServer("Reset")
            end
        end)

        for _ = 1, 12 do
            if not char.Parent then
                break
            end
            if hrp and hrp.Parent then
                hrp.CFrame = CFrame.new(hrp.Position.X, voidY, hrp.Position.Z)
            end
            pcall(function()
                char:BreakJoints()
            end)
            if hum and hum.Parent then
                pcall(function()
                    hum:ChangeState(Enum.HumanoidStateType.Dead)
                end)
                hum.Health = 0
            end
            task.wait()
        end
    end

    local function TeleportBack(char)
        if not (Toggles.AntiStompTeleportBack and Toggles.AntiStompTeleportBack.Value) then
            return
        end
        local savedPos = antiStompPosition
        if not savedPos then
            return
        end
        antiStompPosition = nil

        local hrp = char:WaitForChild("HumanoidRootPart", 5)
        if hrp then
            task.wait(0.15)
            for _ = 1, 3 do
                if not hrp.Parent then
                    break
                end
                hrp.CFrame = savedPos
                task.wait()
            end
        end
    end

    Toggles.AntiStompEnabled:OnChanged(function(val)
        if antiStompConn then
            antiStompConn:Disconnect()
            antiStompConn = nil
        end
        if antiStompRespawnConn then
            antiStompRespawnConn:Disconnect()
            antiStompRespawnConn = nil
        end
        antiStompTriggered = false

        if val then
            antiStompConn = RunService.Heartbeat:Connect(function()
                if Library.Unloaded or not (Toggles.AntiStompEnabled and Toggles.AntiStompEnabled.Value) then
                    return
                end
                local char = LocalPlayer.Character
                if char and IsCharacterKnocked(char) then
                    task.spawn(DoAntiStomp, char)
                end
            end)

            antiStompRespawnConn = LocalPlayer.CharacterAdded:Connect(function(char)
                antiStompTriggered = false
                if Toggles.AntiStompEnabled and Toggles.AntiStompEnabled.Value then
                    task.spawn(TeleportBack, char)
                end
            end)
        end
    end)

    Library:OnUnload(function()
        if antiStompConn then
            antiStompConn:Disconnect()
            antiStompConn = nil
        end
        if antiStompRespawnConn then
            antiStompRespawnConn:Disconnect()
            antiStompRespawnConn = nil
        end
    end)
end

local KeybindGroup = Tabs.Misc:AddRightGroupbox("୨୧ Keybinds")

KeybindGroup:AddToggle("PanicToggle", {
    Text = "Quick Toggle Example",
    Default = false,
}):AddKeyPicker("QuickKeybind", {
    Default = "F",
    SyncToggleState = true,
    Mode = "Toggle",
    Text = "Quick Action",
    NoUI = false,
})

-- ==========================================
-- SETTINGS TAB
-- ==========================================
local MenuGroup = Tabs.Settings:AddLeftGroupbox("୨୧ Menu")

MenuGroup:AddLabel("Menu Toggle Key"):AddKeyPicker("MenuKeybind", {
    Default = "RightShift",
    NoUI = true,
    Text = "Menu keybind",
})

MenuGroup:AddToggle("ShowWatermark", {
    Text = "Show Watermark",
    Default = true,
    Callback = function(Value)
        Library:SetWatermarkVisibility(Value)
    end,
})

MenuGroup:AddToggle("ShowUIToggleButton", {
    Text = "Show UI Toggle Button",
    Default = true,
    Tooltip = "Floating button to open/close UI (great for phone)",
})

MenuGroup:AddToggle("ShowSilentMobileBtn", {
    Text = "Mobile Silent Aim Button",
    Default = true,
})

MenuGroup:AddToggle("ShowEspMobileBtn", {
    Text = "Mobile ESP Button",
    Default = true,
})

MenuGroup:AddToggle("ShowSpeedMobileBtn", {
    Text = "Mobile Speed Button",
    Default = false,
})

MenuGroup:AddToggle("ShowJumpMobileBtn", {
    Text = "Mobile Jump Button",
    Default = false,
})

MenuGroup:AddToggle("AutoMobileScale", {
    Text = "Auto Phone Scale",
    Default = true,
    Tooltip = "Automatically scales UI to fit phone screens",
})

MenuGroup:AddSlider("ManualUIScale", {
    Text = "UI Scale",
    Default = 1,
    Min = 0.65,
    Max = 1.5,
    Rounding = 2,
    Compact = true,
    Tooltip = "Used when Auto Phone Scale is off",
})

MenuGroup:AddButton({
    Text = "Re-apply Cute Pink Theme ♡",
    Func = function()
        ApplyCutePinkTheme()
        Library:Notify("Cute Pink theme applied ♡", 2)
    end,
})

MenuGroup:AddButton({
    Text = "Unload UI",
    Func = function()
        Library:Unload()
    end,
    DoubleClick = true,
    Tooltip = "Double-click to unload",
})

Library.ToggleKeybind = Options.MenuKeybind

-- ThemeManager & SaveManager Setup
ThemeManager:SetLibrary(Library)
SaveManager:SetLibrary(Library)

SaveManager:IgnoreThemeSettings()
SaveManager:SetIgnoreIndexes({ "MenuKeybind" })

ThemeManager:SetFolder("AngelCutePink")
SaveManager:SetFolder("AngelCutePink/configs")

if ThemeManager.BuiltInThemes then
    ThemeManager.BuiltInThemes["Angel Pink"] = {
        1,
        {
            FontColor = "fce8f2",
            MainColor = "2e1e28",
            AccentColor = "eb8ab2",
            BackgroundColor = "22161e",
            OutlineColor = "543448",
        },
    }
end

SaveManager:BuildConfigSection(Tabs.Settings)
ThemeManager:ApplyToTab(Tabs.Settings)

-- Apply Cute Pink Theme & Soft Rounding
ApplyCutePinkTheme()
ApplyCuteRounding(5)

-- Watermark Loop
Library:SetWatermarkVisibility(true)

local frameCount = 0
local lastUpdate = os.clock()
local currentFps = 60

local watermarkConn = RunService.RenderStepped:Connect(function()
    frameCount = frameCount + 1
    local now = os.clock()
    if now - lastUpdate >= 0.35 then
        currentFps = math.floor(frameCount / (now - lastUpdate))
        frameCount = 0
        lastUpdate = now

        local ping = 0
        pcall(function()
            ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())
        end)

        local tag = (Options.StatusTag and Options.StatusTag.Value ~= "" and Options.StatusTag.Value) or "Angel ♡"
        Library:SetWatermark(string.format("୨୧ %s | %d fps | %d ms ୨୧", tag, currentFps, ping))
    end
end)

-- ==========================================
-- AIMBOT + WALLCHECK + MOBILE BUTTON
-- ==========================================
local mobileAimbotActive = false

local function GetGuiParent()
    if type(gethui) == "function" then
        local ok, res = pcall(gethui)
        if ok and res then
            return res
        end
    end
    return CoreGui
end

local mobileGui = Instance.new("ScreenGui")
mobileGui.Name = "AngelMobileAimbotGui"
mobileGui.ResetOnSpawn = false
mobileGui.IgnoreGuiInset = true
mobileGui.DisplayOrder = 999999
mobileGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function()
    mobileGui.Parent = GetGuiParent()
end)
if not mobileGui.Parent then
    mobileGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

local mobileBtnConns = {}

local function MakeDraggableTapButton(button, onTap)
    local activeInput = nil
    local moved = false
    local dragStart, startPos

    button.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            activeInput = input
            moved = false
            dragStart = input.Position
            startPos = button.Position
        end
    end)

    table.insert(mobileBtnConns, UserInputService.InputChanged:Connect(function(input)
        if not activeInput then
            return
        end
        local isMatch = (input == activeInput)
            or (activeInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)
        if isMatch then
            local delta = input.Position - dragStart
            if delta.Magnitude > 10 then
                moved = true
                button.Position = UDim2.new(
                    startPos.X.Scale,
                    startPos.X.Offset + delta.X,
                    startPos.Y.Scale,
                    startPos.Y.Offset + delta.Y
                )
            end
        end
    end))

    table.insert(mobileBtnConns, UserInputService.InputEnded:Connect(function(input)
        if activeInput and input == activeInput then
            local wasMoved = moved
            activeInput = nil
            if not wasMoved and onTap then
                onTap()
            end
        end
    end))
end

local function CreateCuteFloatingButton(name, pos, text)
    local btn = Instance.new("TextButton")
    btn.Name = name
    btn.Size = UDim2.new(0, 112, 0, 46)
    btn.Position = pos
    btn.BackgroundColor3 = CutePinkTheme.MainColor
    btn.TextColor3 = CutePinkTheme.FontColor
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 14
    btn.Text = text
    btn.AutoButtonColor = false
    btn.Active = true
    btn.ZIndex = 10
    btn.Parent = mobileGui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = btn

    local stroke = Instance.new("UIStroke")
    stroke.Thickness = 1.5
    stroke.Color = CutePinkTheme.AccentColor
    stroke.Parent = btn

    return btn
end

local mobileButton = CreateCuteFloatingButton("AimbotMobileButton", UDim2.new(1, -128, 0.5, -23), "Aim ♡ OFF")

local function UpdateMobileButtonVisual()
    if mobileAimbotActive then
        mobileButton.BackgroundColor3 = CutePinkTheme.AccentColor
        mobileButton.TextColor3 = CutePinkTheme.Black
        mobileButton.Text = "Aim ♡ ON"
    else
        mobileButton.BackgroundColor3 = CutePinkTheme.MainColor
        mobileButton.TextColor3 = CutePinkTheme.FontColor
        mobileButton.Text = "Aim ♡ OFF"
    end
end

MakeDraggableTapButton(mobileButton, function()
    mobileAimbotActive = not mobileAimbotActive
    UpdateMobileButtonVisual()
end)

-- Open/Close UI Button (Phone & Desktop friendly)
local uiToggleButton = CreateCuteFloatingButton("UIToggleMobileButton", UDim2.new(0, 16, 0.5, -23), "UI ♡ Close")
local uiOpenState = true

local function FindMainWindowFrame()
    local gui = Library.ScreenGui
    if not gui then
        return nil
    end
    local best = nil
    local bestArea = 0
    for _, child in ipairs(gui:GetChildren()) do
        if child:IsA("Frame") then
            local area = child.AbsoluteSize.X * child.AbsoluteSize.Y
            if area > bestArea and child.AbsoluteSize.X >= 350 and child.AbsoluteSize.Y >= 350 then
                best = child
                bestArea = area
            end
        end
    end
    return best
end

local function UpdateUIToggleButtonVisual()
    local mainFrame = FindMainWindowFrame()
    if mainFrame then
        uiOpenState = mainFrame.Visible
    end
    if uiOpenState then
        uiToggleButton.BackgroundColor3 = CutePinkTheme.MainColor
        uiToggleButton.TextColor3 = CutePinkTheme.FontColor
        uiToggleButton.Text = "UI ♡ Close"
    else
        uiToggleButton.BackgroundColor3 = CutePinkTheme.AccentColor
        uiToggleButton.TextColor3 = CutePinkTheme.Black
        uiToggleButton.Text = "UI ♡ Open"
    end
end

MakeDraggableTapButton(uiToggleButton, function()
    if type(Library.Toggle) == "function" then
        Library:Toggle()
    else
        local mainFrame = FindMainWindowFrame()
        if mainFrame then
            mainFrame.Visible = not mainFrame.Visible
        elseif Library.ScreenGui then
            Library.ScreenGui.Enabled = not Library.ScreenGui.Enabled
        end
    end
    uiOpenState = not uiOpenState
    UpdateUIToggleButtonVisual()
end)

-- Individual Draggable Mobile Feature Buttons
local featureMobileButtons = {}

local function AddFeatureMobileButton(name, pos, label, targetFlag, visFlag)
    local toggleObj = Toggles[targetFlag]
    if not toggleObj then
        return
    end
    local btn = CreateCuteFloatingButton(name, pos, label .. " OFF")

    local function refresh(state)
        if state then
            btn.BackgroundColor3 = CutePinkTheme.AccentColor
            btn.TextColor3 = CutePinkTheme.Black
            btn.Text = label .. " ♡ ON"
        else
            btn.BackgroundColor3 = CutePinkTheme.MainColor
            btn.TextColor3 = CutePinkTheme.FontColor
            btn.Text = label .. " ♡ OFF"
        end
    end

    refresh(toggleObj.Value)
    toggleObj:OnChanged(refresh)

    MakeDraggableTapButton(btn, function()
        toggleObj:SetValue(not toggleObj.Value)
    end)

    table.insert(featureMobileButtons, { btn = btn, visFlag = visFlag })
end

AddFeatureMobileButton("SilentMobileButton", UDim2.new(1, -128, 0.5, 32), "Silent", "SilentAimEnabled", "ShowSilentMobileBtn")
AddFeatureMobileButton("EspMobileButton", UDim2.new(1, -128, 0.5, -78), "ESP", "EspEnabled", "ShowEspMobileBtn")
AddFeatureMobileButton("SpeedMobileButton", UDim2.new(0, 16, 0.5, 32), "Speed", "SpeedEnabled", "ShowSpeedMobileBtn")
AddFeatureMobileButton("JumpMobileButton", UDim2.new(0, 16, 0.5, -78), "Jump", "JumpEnabled", "ShowJumpMobileBtn")

-- Phone Auto-Scaling & Touch Drag for Linoria Window
local mainWindowScale = nil
local function ApplyMobileUIScale()
    local mainFrame = FindMainWindowFrame()
    if not mainFrame then
        return
    end
    if not mainWindowScale or mainWindowScale.Parent ~= mainFrame then
        mainWindowScale = mainFrame:FindFirstChild("AngelMobileUIScale") or Instance.new("UIScale")
        mainWindowScale.Name = "AngelMobileUIScale"
        mainWindowScale.Parent = mainFrame
    end

    if Toggles.AutoMobileScale and Toggles.AutoMobileScale.Value then
        local cam = Workspace.CurrentCamera
        if cam then
            local vp = cam.ViewportSize
            local fit = math.min((vp.X - 12) / 530, (vp.Y - 16) / 500)
            mainWindowScale.Scale = math.clamp(fit, 0.8, 1.15)
        end
    else
        mainWindowScale.Scale = (Options.ManualUIScale and Options.ManualUIScale.Value) or 1
    end
end

-- Enable touch dragging on the Linoria main window top bar
do
    local mainFrame = FindMainWindowFrame()
    if mainFrame then
        local dragging = false
        local dragStart, startPos
        mainFrame.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.Touch then
                local relY = input.Position.Y - mainFrame.AbsolutePosition.Y
                if relY <= 40 then
                    dragging = true
                    dragStart = input.Position
                    startPos = mainFrame.Position
                end
            end
        end)
        UserInputService.InputChanged:Connect(function(input)
            if dragging and input.UserInputType == Enum.UserInputType.Touch then
                local delta = input.Position - dragStart
                mainFrame.Position = UDim2.new(
                    startPos.X.Scale,
                    startPos.X.Offset + delta.X,
                    startPos.Y.Scale,
                    startPos.Y.Offset + delta.Y
                )
            end
        end)
        UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end)
    end
end

ApplyMobileUIScale()
Toggles.AutoMobileScale:OnChanged(ApplyMobileUIScale)
Options.ManualUIScale:OnChanged(ApplyMobileUIScale)
local viewportConn = nil
if Camera then
    viewportConn = Camera:GetPropertyChangedSignal("ViewportSize"):Connect(ApplyMobileUIScale)
end

-- Optional Drawing FOV Circle
local fovCircle = nil
local silentFovCircle = nil
pcall(function()
    if type(Drawing) == "table" or type(Drawing) == "function" then
        fovCircle = Drawing.new("Circle")
        fovCircle.Thickness = 1.5
        fovCircle.NumSides = 64
        fovCircle.Filled = false
        fovCircle.Visible = false

        silentFovCircle = Drawing.new("Circle")
        silentFovCircle.Thickness = 1.5
        silentFovCircle.NumSides = 64
        silentFovCircle.Filled = false
        silentFovCircle.Visible = false
    end
end)

local function IsTargetVisible(targetPart, targetCharacter)
    if not Toggles.AimbotWallcheck.Value then
        return true
    end
    local origin = Camera.CFrame.Position
    local direction = targetPart.Position - origin
    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    rayParams.IgnoreWater = true

    local ignoreList = { targetCharacter }
    if LocalPlayer.Character then
        table.insert(ignoreList, LocalPlayer.Character)
    end
    rayParams.FilterDescendantsInstances = ignoreList

    local result = Workspace:Raycast(origin, direction, rayParams)
    return result == nil
end

local function GetClosestTarget(fovRadius)
    local bestPart = nil
    local center = Vector2.new(Camera.ViewportSize.X * 0.5, Camera.ViewportSize.Y * 0.5)
    local partName = (Options.AimbotPart and Options.AimbotPart.Value) or "Head"

    local selectedTargets = Options.AimbotTargetList and Options.AimbotTargetList.Value or {}
    local hasTargetFilter = false
    for _, enabled in pairs(selectedTargets) do
        if enabled then
            hasTargetFilter = true
            break
        end
    end

    local shortestDist = hasTargetFilter and math.huge or fovRadius

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            if hasTargetFilter then
                if not selectedTargets[player.Name] then
                    continue
                end
            else
                if Toggles.AimbotTeamCheck.Value and LocalPlayer.Team ~= nil and player.Team == LocalPlayer.Team then
                    continue
                end
            end

            local char = player.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local part = char and (char:FindFirstChild(partName) or char:FindFirstChild("HumanoidRootPart"))
            if char and hum and hum.Health > 0 and part then
                if hasTargetFilter then
                    local dist = (part.Position - Camera.CFrame.Position).Magnitude
                    if dist < shortestDist and IsTargetVisible(part, char) then
                        shortestDist = dist
                        bestPart = part
                    end
                else
                    local screenPos, onScreen = Camera:WorldToViewportPoint(part.Position)
                    if onScreen then
                        local dist = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
                        if dist < shortestDist and IsTargetVisible(part, char) then
                            shortestDist = dist
                            bestPart = part
                        end
                    end
                end
            end
        end
    end

    return bestPart
end

local aimbotConn = RunService.RenderStepped:Connect(function()
    Camera = Workspace.CurrentCamera
    if not Camera then
        return
    end

    if mobileButton then
        mobileButton.Visible = Toggles.ShowMobileButton and Toggles.ShowMobileButton.Value or false
    end
    if uiToggleButton then
        uiToggleButton.Visible = Toggles.ShowUIToggleButton and Toggles.ShowUIToggleButton.Value or false
    end
    for _, entry in ipairs(featureMobileButtons) do
        entry.btn.Visible = Toggles[entry.visFlag] and Toggles[entry.visFlag].Value or false
    end

    local fovRadius = (Options.AimbotFOV and Options.AimbotFOV.Value) or 140
    if fovCircle then
        fovCircle.Position = Vector2.new(Camera.ViewportSize.X * 0.5, Camera.ViewportSize.Y * 0.5)
        fovCircle.Radius = fovRadius
        fovCircle.Color = (Options.FOVCircleColor and Options.FOVCircleColor.Value) or CutePinkTheme.AccentColor
        fovCircle.Visible = (Toggles.AimbotEnabled and Toggles.AimbotEnabled.Value)
            and (Toggles.ShowFOVCircle and Toggles.ShowFOVCircle.Value)
            or false
    end

    local silentFov = (Options.SilentAimFOV and Options.SilentAimFOV.Value) or 160
    if silentFovCircle then
        silentFovCircle.Position = Vector2.new(Camera.ViewportSize.X * 0.5, Camera.ViewportSize.Y * 0.5)
        silentFovCircle.Radius = silentFov
        silentFovCircle.Color = (Options.SilentFOVColor and Options.SilentFOVColor.Value) or Color3.fromRGB(255, 170, 210)
        silentFovCircle.Visible = (Toggles.SilentAimEnabled and Toggles.SilentAimEnabled.Value)
            and (Toggles.ShowSilentFOV and Toggles.ShowSilentFOV.Value)
            or false
    end

    if not (Toggles.AimbotEnabled and Toggles.AimbotEnabled.Value) then
        return
    end

    local keyActive = Options.AimbotKeybind and Options.AimbotKeybind:GetState()
    if not (keyActive or mobileAimbotActive) then
        return
    end

    local targetPart = GetClosestTarget(fovRadius)
    if targetPart then
        local smooth = (Options.AimbotSmoothness and Options.AimbotSmoothness.Value) or 0.35
        local targetCFrame = CFrame.lookAt(Camera.CFrame.Position, targetPart.Position)
        Camera.CFrame = Camera.CFrame:Lerp(targetCFrame, smooth)
    end
end)

-- ==========================================
-- SILENT AIM (MousePosition + MainEvent "Shoot" Hook)
-- ==========================================
local LocalMouse = LocalPlayer:GetMouse()
local MousePositionRemote = ReplicatedStorage:FindFirstChild("MousePosition")
local MainEventRemote = ReplicatedStorage:FindFirstChild("MainEvent")
local silentPartPool = { "Head", "UpperTorso", "HumanoidRootPart" }
local cachedSilentTarget = nil

local function IsSilentTargetVisible(targetPart, targetCharacter)
    if not (Toggles.SilentAimWallcheck and Toggles.SilentAimWallcheck.Value) then
        return true
    end
    local origin = Camera.CFrame.Position
    local direction = targetPart.Position - origin
    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    rayParams.IgnoreWater = true

    local ignoreList = { targetCharacter }
    if LocalPlayer.Character then
        table.insert(ignoreList, LocalPlayer.Character)
    end
    local ignoredFolder = Workspace:FindFirstChild("Ignored")
    if ignoredFolder then
        table.insert(ignoreList, ignoredFolder)
    end
    rayParams.FilterDescendantsInstances = ignoreList

    local result = Workspace:Raycast(origin, direction, rayParams)
    return result == nil
end

local function GetSilentTarget()
    if Library.Unloaded or not (Toggles.SilentAimEnabled and Toggles.SilentAimEnabled.Value) then
        return nil
    end
    if not Camera then
        return nil
    end

    local hitChance = (Options.SilentAimHitChance and Options.SilentAimHitChance.Value) or 100
    if hitChance < 100 and math.random(1, 100) > hitChance then
        return nil
    end

    local selectedPart = (Options.SilentAimPart and Options.SilentAimPart.Value) or "Head"
    if selectedPart == "Random" then
        selectedPart = silentPartPool[math.random(1, #silentPartPool)]
    end

    local selectedTargets = Options.AimbotTargetList and Options.AimbotTargetList.Value or {}
    local hasTargetFilter = false
    for _, enabled in pairs(selectedTargets) do
        if enabled then
            hasTargetFilter = true
            break
        end
    end

    local fovRadius = (Options.SilentAimFOV and Options.SilentAimFOV.Value) or 160
    local shortestDist = hasTargetFilter and math.huge or fovRadius
    local center = Vector2.new(Camera.ViewportSize.X * 0.5, Camera.ViewportSize.Y * 0.5)
    local bestPart = nil

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            if hasTargetFilter then
                if not selectedTargets[player.Name] then
                    continue
                end
            else
                if Toggles.SilentAimTeamCheck and Toggles.SilentAimTeamCheck.Value and LocalPlayer.Team ~= nil and player.Team == LocalPlayer.Team then
                    continue
                end
            end

            local char = player.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local part = char and (char:FindFirstChild(selectedPart) or char:FindFirstChild("HumanoidRootPart"))
            if char and hum and hum.Health > 0 and part then
                if hasTargetFilter then
                    local dist = (part.Position - Camera.CFrame.Position).Magnitude
                    if dist < shortestDist and IsSilentTargetVisible(part, char) then
                        shortestDist = dist
                        bestPart = part
                    end
                else
                    local screenPos, onScreen = Camera:WorldToViewportPoint(part.Position)
                    if onScreen then
                        local dist = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
                        if dist < shortestDist and IsSilentTargetVisible(part, char) then
                            shortestDist = dist
                            bestPart = part
                        end
                    end
                end
            end
        end
    end

    return bestPart
end

local silentCacheConn = RunService.RenderStepped:Connect(function()
    if Library.Unloaded then
        cachedSilentTarget = nil
        return
    end
    cachedSilentTarget = GetSilentTarget()
end)

local function GetCachedSilentTarget()
    local targetPart = cachedSilentTarget
    if targetPart and targetPart.Parent then
        return targetPart
    end
    return nil
end

if type(hookmetamethod) == "function" and type(getnamecallmethod) == "function" and type(checkcaller) == "function" then
    pcall(function()
        local oldIndex
        oldIndex = hookmetamethod(game, "__index", function(self, key)
            if not checkcaller() and self == LocalMouse and not Library.Unloaded then
                if key == "UnitRay" or key == "Hit" or key == "Target" then
                    local targetPart = GetCachedSilentTarget()
                    if targetPart then
                        if key == "Target" then
                            return targetPart
                        elseif key == "Hit" then
                            return CFrame.new(targetPart.Position)
                        elseif key == "UnitRay" then
                            local origin = Camera and Camera.CFrame.Position or oldIndex(self, key).Origin
                            return Ray.new(origin, (targetPart.Position - origin).Unit)
                        end
                    end
                end
            end
            return oldIndex(self, key)
        end)

        local oldNamecall
        oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
            local method = getnamecallmethod()
            if not checkcaller() and not Library.Unloaded and method == "FireServer" then
                if MousePositionRemote and self == MousePositionRemote then
                    local targetPart = GetCachedSilentTarget()
                    if targetPart then
                        local origin = select(1, ...)
                        if typeof(origin) ~= "Vector3" then
                            origin = Camera and Camera.CFrame.Position or targetPart.Position
                        end
                        local delta = targetPart.Position - origin
                        local dir = delta.Magnitude > 0 and delta.Unit or Vector3.new(0, 0, -1)
                        local dist = delta.Magnitude
                        return oldNamecall(self, origin, dir, dist, targetPart, Vector3.zero)
                    end
                elseif MainEventRemote and self == MainEventRemote then
                    local eventName, payload = ...
                    if eventName == "Shoot" and type(payload) == "table" then
                        local targetPart = GetCachedSilentTarget()
                        if targetPart then
                            if type(payload.HITS) ~= "table" or #payload.HITS == 0 then
                                payload.HITS = {
                                    {
                                        PELLET = 1,
                                        MODEL = targetPart.Parent,
                                        PART = targetPart,
                                        POSITION = targetPart.Position,
                                    },
                                }
                            else
                                for _, hit in ipairs(payload.HITS) do
                                    hit.MODEL = targetPart.Parent
                                    hit.PART = targetPart
                                    hit.POSITION = targetPart.Position
                                end
                            end
                            return oldNamecall(self, eventName, payload)
                        end
                    end
                end
            end
            return oldNamecall(self, ...)
        end)
    end)
end

-- ==========================================
-- PLAYER TARGET LIST AUTO-REFRESH + ESP LOOP
-- ==========================================
local function RefreshTargetList()
    if Options.AimbotTargetList then
        Options.AimbotTargetList:SetValues(GetPlayerNames())
    end
end

local hasDrawing = false
pcall(function()
    hasDrawing = (type(Drawing) == "table" or type(Drawing) == "function")
end)

local espObjects = {}

local function NewDrawing(kind, props)
    local obj = Drawing.new(kind)
    for k, v in pairs(props) do
        obj[k] = v
    end
    return obj
end

local espTextGui = Instance.new("ScreenGui")
espTextGui.Name = "AngelEspTextGui"
espTextGui.ResetOnSpawn = false
espTextGui.IgnoreGuiInset = true
espTextGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function()
    espTextGui.Parent = GetGuiParent()
end)
if not espTextGui.Parent then
    espTextGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

local function CreateCrispLabel(fontSize)
    local lbl = Instance.new("TextLabel")
    lbl.BackgroundTransparency = 1
    lbl.Size = UDim2.fromOffset(220, 18)
    lbl.AnchorPoint = Vector2.new(0.5, 0)
    lbl.Font = Enum.Font.GothamSemibold
    lbl.TextSize = fontSize
    lbl.TextColor3 = CutePinkTheme.FontColor
    lbl.Visible = false
    lbl.Parent = espTextGui

    local stroke = Instance.new("UIStroke")
    stroke.Thickness = 1.25
    stroke.Color = CutePinkTheme.Black
    stroke.Transparency = 0.15
    stroke.Parent = lbl

    return lbl
end

local function CreateEspForPlayer(player)
    if player == LocalPlayer or espObjects[player] then
        return
    end
    local entry = {
        NameLabel = CreateCrispLabel(13),
        WeaponLabel = CreateCrispLabel(12),
    }
    if hasDrawing then
        entry.BoxOutline = NewDrawing("Square", { Thickness = 3, Filled = false, Color = CutePinkTheme.Black, Visible = false })
        entry.Box = NewDrawing("Square", { Thickness = 1, Filled = false, Visible = false })
        entry.HealthOutline = NewDrawing("Line", { Thickness = 4, Color = CutePinkTheme.Black, Visible = false })
        entry.HealthBar = NewDrawing("Line", { Thickness = 2, Visible = false })
        entry.Tracer = NewDrawing("Line", { Thickness = 1.2, Visible = false })
    end
    espObjects[player] = entry
end

local function RemoveEspForPlayer(player)
    local drawings = espObjects[player]
    if not drawings then
        return
    end
    for _, obj in pairs(drawings) do
        pcall(function()
            if typeof(obj) == "Instance" then
                obj:Destroy()
            else
                obj:Remove()
            end
        end)
    end
    espObjects[player] = nil
end

local function HideEspEntry(drawings)
    for _, obj in pairs(drawings) do
        obj.Visible = false
    end
end

for _, plr in ipairs(Players:GetPlayers()) do
    CreateEspForPlayer(plr)
end

local playerAddedConn = Players.PlayerAdded:Connect(function(plr)
    RefreshTargetList()
    CreateEspForPlayer(plr)
end)

local playerRemovingConn = Players.PlayerRemoving:Connect(function(plr)
    RefreshTargetList()
    RemoveEspForPlayer(plr)
end)

local espConn = RunService.RenderStepped:Connect(function()
    Camera = Workspace.CurrentCamera
    if not Camera then
        return
    end

    local masterOn = Toggles.EspEnabled and Toggles.EspEnabled.Value
    local teamCheck = Toggles.EspTeamCheck and Toggles.EspTeamCheck.Value
    local showName = Toggles.EspName and Toggles.EspName.Value
    local showBox = Toggles.EspBox and Toggles.EspBox.Value
    local showTracer = Toggles.EspTracer and Toggles.EspTracer.Value
    local showWeapon = Toggles.EspWeapon and Toggles.EspWeapon.Value
    local showHealth = Toggles.EspHealthbar and Toggles.EspHealthbar.Value

    local nameCol = (Options.EspNameColor and Options.EspNameColor.Value) or CutePinkTheme.FontColor
    local boxCol = (Options.EspBoxColor and Options.EspBoxColor.Value) or CutePinkTheme.AccentColor
    local tracerCol = (Options.EspTracerColor and Options.EspTracerColor.Value) or CutePinkTheme.AccentColor
    local weaponCol = (Options.EspWeaponColor and Options.EspWeaponColor.Value) or Color3.fromRGB(255, 200, 225)
    local healthCol = (Options.EspHealthColor and Options.EspHealthColor.Value) or Color3.fromRGB(160, 240, 185)

    local vp = Camera.ViewportSize
    local tracerOrigin = Vector2.new(vp.X * 0.5, vp.Y)

    for player, drawings in pairs(espObjects) do
        if not masterOn or (teamCheck and LocalPlayer.Team ~= nil and player.Team == LocalPlayer.Team) then
            HideEspEntry(drawings)
            continue
        end

        local char = player.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local head = char and char:FindFirstChild("Head")
        if not (char and hum and hum.Health > 0 and root) then
            HideEspEntry(drawings)
            continue
        end

        local topWorld = (head and head.Position + Vector3.new(0, 0.7, 0)) or (root.Position + Vector3.new(0, 2.5, 0))
        local botWorld = root.Position - Vector3.new(0, 3, 0)

        local topPos, topOn = Camera:WorldToViewportPoint(topWorld)
        local botPos, botOn = Camera:WorldToViewportPoint(botWorld)
        local rootPos, rootOn = Camera:WorldToViewportPoint(root.Position)

        if not (rootOn and (topOn or botOn) and topPos.Z > 0 and botPos.Z > 0) then
            HideEspEntry(drawings)
            continue
        end

        local height = math.max(math.abs(botPos.Y - topPos.Y), 8)
        local width = height * 0.6
        local boxX = math.floor(rootPos.X - width * 0.5 + 0.5)
        local boxY = math.floor(topPos.Y + 0.5)
        local centerX = math.floor(rootPos.X + 0.5)

        -- Crisp Vector Name ESP
        drawings.NameLabel.Text = player.DisplayName ~= "" and player.DisplayName or player.Name
        drawings.NameLabel.Position = UDim2.fromOffset(centerX, boxY - 18)
        drawings.NameLabel.TextColor3 = nameCol
        drawings.NameLabel.Visible = showName

        -- Crisp Vector Weapon ESP
        local tool = char:FindFirstChildOfClass("Tool")
        drawings.WeaponLabel.Text = tool and tool.Name or "None"
        drawings.WeaponLabel.Position = UDim2.fromOffset(centerX, math.floor(boxY + height + 2))
        drawings.WeaponLabel.TextColor3 = weaponCol
        drawings.WeaponLabel.Visible = showWeapon

        if hasDrawing then
            -- Box
            drawings.Box.Size = Vector2.new(width, height)
            drawings.Box.Position = Vector2.new(boxX, boxY)
            drawings.Box.Color = boxCol
            drawings.Box.Visible = showBox

            drawings.BoxOutline.Size = drawings.Box.Size
            drawings.BoxOutline.Position = drawings.Box.Position
            drawings.BoxOutline.Visible = showBox

            -- Healthbar
            local hpRatio = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
            local barX = boxX - 5
            local barTop = boxY + height * (1 - hpRatio)
            local barBot = boxY + height

            drawings.HealthOutline.From = Vector2.new(barX, boxY - 1)
            drawings.HealthOutline.To = Vector2.new(barX, barBot + 1)
            drawings.HealthOutline.Visible = showHealth

            drawings.HealthBar.From = Vector2.new(barX, barTop)
            drawings.HealthBar.To = Vector2.new(barX, barBot)
            drawings.HealthBar.Color = Color3.fromRGB(255, 110, 130):Lerp(healthCol, hpRatio)
            drawings.HealthBar.Visible = showHealth

            -- Tracer
            drawings.Tracer.From = tracerOrigin
            drawings.Tracer.To = Vector2.new(centerX, barBot)
            drawings.Tracer.Color = tracerCol
            drawings.Tracer.Visible = showTracer
        end
    end
end)

-- ==========================================
-- WORLD VISUALS (AMBIENT, CC, ATM, SKY, FOG, WEATHER, AUDIO, TEXTURES, TINT)
-- ==========================================
local origLighting = {
    Ambient = Lighting.Ambient,
    OutdoorAmbient = Lighting.OutdoorAmbient,
    Brightness = Lighting.Brightness,
    ClockTime = Lighting.ClockTime,
    FogColor = Lighting.FogColor,
    FogStart = Lighting.FogStart,
    FogEnd = Lighting.FogEnd,
}

local ccEffect = Instance.new("ColorCorrectionEffect")
ccEffect.Name = "AngelColorCorrection"
ccEffect.Enabled = false
ccEffect.Parent = Lighting

local tintEffect = Instance.new("ColorCorrectionEffect")
tintEffect.Name = "AngelScreenTint"
tintEffect.Enabled = false
tintEffect.Parent = Lighting

local existingAtm = Lighting:FindFirstChildOfClass("Atmosphere")
local customAtm = Instance.new("Atmosphere")
customAtm.Name = "AngelAtmosphere"

local sky = Lighting:FindFirstChildOfClass("Sky")
if not sky then
    sky = Instance.new("Sky")
    sky.Name = "AngelSky"
    sky.Parent = Lighting
end

local skyboxes = {
    ["default"] = {
        SkyboxBk = sky.SkyboxBk,
        SkyboxDn = sky.SkyboxDn,
        SkyboxFt = sky.SkyboxFt,
        SkyboxLf = sky.SkyboxLf,
        SkyboxRt = sky.SkyboxRt,
        SkyboxUp = sky.SkyboxUp,
        SunTextureId = sky.SunTextureId,
        MoonTextureId = sky.MoonTextureId,
    },
    ["stormy"] = {
        SkyboxUp = "http://www.roblox.com/asset/?id=18703232671",
        SkyboxBk = "http://www.roblox.com/asset/?id=18703245834",
        SkyboxLf = "http://www.roblox.com/asset/?id=18703237556",
        SkyboxDn = "http://www.roblox.com/asset/?id=18703243349",
        SkyboxFt = "http://www.roblox.com/asset/?id=18703240532",
        SkyboxRt = "http://www.roblox.com/asset/?id=18703235430",
        SunTextureId = sky.SunTextureId,
        MoonTextureId = sky.MoonTextureId,
    },
    ["blue space"] = {
        SkyboxLf = "rbxassetid://15536114370",
        SkyboxUp = "rbxassetid://15536117282",
        SkyboxRt = "rbxassetid://15536118762",
        SkyboxFt = "rbxassetid://15536116141",
        SkyboxDn = "rbxassetid://15536112543",
        SkyboxBk = "rbxassetid://15536110634",
        SunTextureId = sky.SunTextureId,
        MoonTextureId = sky.MoonTextureId,
    },
    ["pink"] = {
        SkyboxUp = "rbxassetid://12216108877",
        SkyboxLf = "rbxassetid://12216110170",
        SkyboxRt = "rbxassetid://12216110471",
        SkyboxFt = "rbxassetid://12216109489",
        SkyboxBk = "rbxassetid://12216109205",
        SkyboxDn = "rbxassetid://12216109875",
        SunTextureId = sky.SunTextureId,
        MoonTextureId = sky.MoonTextureId,
    },
    ["black storm"] = {
        SkyboxLf = "rbxassetid://15502507918",
        SkyboxUp = "rbxassetid://15502511911",
        SkyboxRt = "rbxassetid://15502509398",
        SkyboxFt = "rbxassetid://15502510289",
        SkyboxDn = "rbxassetid://15502508460",
        SkyboxBk = "rbxassetid://15502511288",
        SunTextureId = sky.SunTextureId,
        MoonTextureId = sky.MoonTextureId,
    },
    ["realistic"] = {
        SkyboxUp = "rbxassetid://653719321",
        SkyboxDn = "rbxassetid://653718790",
        SkyboxLf = "rbxassetid://653719190",
        SkyboxFt = "rbxassetid://653719067",
        SkyboxRt = "rbxassetid://653718931",
        SkyboxBk = "rbxassetid://653719502",
        SunTextureId = sky.SunTextureId,
        MoonTextureId = sky.MoonTextureId,
    },
    ["sakura sunset"] = {
        SkyboxBk = "rbxassetid://151165214",
        SkyboxDn = "rbxassetid://151165197",
        SkyboxFt = "rbxassetid://151165224",
        SkyboxLf = "rbxassetid://151165191",
        SkyboxRt = "rbxassetid://151165206",
        SkyboxUp = "rbxassetid://151165227",
        SunTextureId = sky.SunTextureId,
        MoonTextureId = sky.MoonTextureId,
    },
    ["violet nebula"] = {
        SkyboxBk = "rbxassetid://159454299",
        SkyboxDn = "rbxassetid://159454296",
        SkyboxFt = "rbxassetid://159454293",
        SkyboxLf = "rbxassetid://159454286",
        SkyboxRt = "rbxassetid://159454300",
        SkyboxUp = "rbxassetid://159454288",
        SunTextureId = sky.SunTextureId,
        MoonTextureId = sky.MoonTextureId,
    },
    ["cotton candy"] = {
        SkyboxBk = "rbxassetid://271042516",
        SkyboxDn = "rbxassetid://271077243",
        SkyboxFt = "rbxassetid://271042556",
        SkyboxLf = "rbxassetid://271042310",
        SkyboxRt = "rbxassetid://271042467",
        SkyboxUp = "rbxassetid://271077958",
        SunTextureId = sky.SunTextureId,
        MoonTextureId = sky.MoonTextureId,
    },
}

local function ApplySkybox(presetName)
    local ids = skyboxes[presetName] or skyboxes["default"]
    sky.SkyboxBk = ids.SkyboxBk
    sky.SkyboxDn = ids.SkyboxDn
    sky.SkyboxFt = ids.SkyboxFt
    sky.SkyboxLf = ids.SkyboxLf
    sky.SkyboxRt = ids.SkyboxRt
    sky.SkyboxUp = ids.SkyboxUp
    sky.SunTextureId = ids.SunTextureId
    sky.MoonTextureId = ids.MoonTextureId
end

-- Weather
local weatherTypes = {
    ["rain"] = {
        Speed = NumberRange.new(60, 60),
        LockedToPart = true,
        BaseRate = 600,
        Texture = "rbxassetid://1822883048",
        EmissionDirection = Enum.NormalId.Bottom,
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.25, 0.784),
            NumberSequenceKeypoint.new(0.75, 0.784),
            NumberSequenceKeypoint.new(1, 1),
        }),
        Lifetime = NumberRange.new(0.8, 0.8),
        LightEmission = 0.05,
        LightInfluence = 0.9,
        Orientation = Enum.ParticleOrientation.FacingCameraWorldUp,
        Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 10),
            NumberSequenceKeypoint.new(1, 10),
        }),
    },
    ["snow"] = {
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.737),
            NumberSequenceKeypoint.new(0.973, 0.768),
            NumberSequenceKeypoint.new(1, 1),
        }),
        Texture = "http://www.roblox.com/asset/?id=99851851",
        SpreadAngle = Vector2.new(50, 50),
        Speed = NumberRange.new(30, 30),
        LightEmission = 0.5,
        BaseRate = 1000,
        EmissionDirection = Enum.NormalId.Bottom,
        Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.33),
            NumberSequenceKeypoint.new(0.55, 0.40),
            NumberSequenceKeypoint.new(1, 0.33),
        }),
    },
    ["light rain"] = {
        LockedToPart = true,
        BaseRate = 500,
        Squash = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 3),
            NumberSequenceKeypoint.new(1, 3),
        }),
        LightInfluence = 0.3,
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
            NumberSequenceKeypoint.new(0, 0.2),
            NumberSequenceKeypoint.new(1, 0.2),
        }),
    },
}

local weatherPart = nil
local weatherParticle = nil
local weatherOffset = Vector3.new(0, 20, 0)

local function RebuildWeather()
    if weatherPart then
        weatherPart:Destroy()
        weatherPart = nil
        weatherParticle = nil
    end

    if not (Toggles.WeatherEnabled and Toggles.WeatherEnabled.Value) then
        return
    end

    local kind = (Options.WeatherType and Options.WeatherType.Value) or "rain"
    local data = weatherTypes[kind]
    if not data then
        return
    end

    weatherPart = Instance.new("Part")
    weatherPart.Name = "AngelWeatherPart"
    weatherPart.Size = Vector3.new(40, 40, 85)
    weatherPart.CanCollide = false
    weatherPart.Massless = true
    weatherPart.CastShadow = false
    weatherPart.Transparency = 1
    weatherPart.Anchored = true
    weatherPart.Parent = Workspace

    weatherParticle = Instance.new("ParticleEmitter")
    for prop, val in pairs(data) do
        if prop ~= "BaseRate" then
            weatherParticle[prop] = val
        end
    end
    local ratePct = (Options.WeatherRate and Options.WeatherRate.Value) or 100
    weatherParticle.Rate = data.BaseRate * (ratePct / 100)
    local wCol = (Options.WeatherColor and Options.WeatherColor.Value) or Color3.fromRGB(255, 255, 255)
    weatherParticle.Color = ColorSequence.new(wCol)
    weatherParticle.Parent = weatherPart
end

-- Background Noise
local bgSounds = {
    ["windy winter"] = "rbxassetid://6046340391",
    ["light rain"] = "rbxassetid://18862087062",
    ["thunderstorm"] = "rbxassetid://4305545740",
    ["night"] = "rbxassetid://179507208",
    ["day"] = "rbxassetid://6189453706",
}
local activeBgSound = nil

local function RebuildBgNoise()
    if activeBgSound then
        activeBgSound:Destroy()
        activeBgSound = nil
    end
    if not (Toggles.BgNoiseEnabled and Toggles.BgNoiseEnabled.Value) then
        return
    end
    local key = (Options.BgNoiseSound and Options.BgNoiseSound.Value) or "night"
    local id = bgSounds[key]
    if not id then
        return
    end
    activeBgSound = Instance.new("Sound")
    activeBgSound.Name = "AngelBgNoise"
    activeBgSound.SoundId = id
    activeBgSound.Volume = ((Options.BgNoiseVolume and Options.BgNoiseVolume.Value) or 25) / 65
    activeBgSound.Looped = true
    activeBgSound.Parent = GetGuiParent()
    activeBgSound:Play()
end

-- Textures
local texturePacks = {
    ["minecraft"] = {
        Slate = "http://www.roblox.com/asset/?id=8676746437",
        Grass = "http://www.roblox.com/asset/?id=9267183930",
        Sand = "http://www.roblox.com/asset/?id=12624140843",
        Wood = "http://www.roblox.com/asset/?id=3258599312",
        Brick = "http://www.roblox.com/asset/?id=10777285622",
        Concrete = "http://www.roblox.com/asset/?id=15622710576",
        CorrodedMetal = "rbxassetid://78612695839404",
        Metal = "http://www.roblox.com/asset/?id=121650613091353",
        WoodPlanks = "http://www.roblox.com/asset/?id=8676581022",
    },
}
local activeVariants = {}
local textureRestores = {}
local texturesConn = nil

local function ClearTextures()
    if texturesConn then
        texturesConn:Disconnect()
        texturesConn = nil
    end
    for i = #activeVariants, 1, -1 do
        local mv = activeVariants[i]
        pcall(function()
            MaterialService:SetBaseMaterialOverride(mv.BaseMaterial, "")
        end)
        mv:Destroy()
        activeVariants[i] = nil
    end
    for part, saved in pairs(textureRestores) do
        if part and part.Parent then
            pcall(function()
                part.Color = saved.Color
                part.MaterialVariant = saved.MaterialVariant
            end)
        end
        textureRestores[part] = nil
    end
end

local function ApplyTextures()
    ClearTextures()
    if not (Toggles.TexturesEnabled and Toggles.TexturesEnabled.Value) then
        return
    end
    local packName = (Options.TexturePack and Options.TexturePack.Value) or "minecraft"
    local pack = texturePacks[packName]
    if not pack then
        return
    end

    for matName, id in pairs(pack) do
        if matName ~= "Glass" and Enum.Material[matName] then
            local existing = MaterialService:FindFirstChild(matName)
            if existing and existing:IsA("MaterialVariant") then
                existing:Destroy()
            end

            local mv = Instance.new("MaterialVariant")
            mv.Name = matName
            mv.BaseMaterial = Enum.Material[matName]
            mv.StudsPerTile = 5
            mv.ColorMap = id
            mv.NormalMap = id
            mv.RoughnessMap = id
            mv.MetalnessMap = id
            mv.Parent = MaterialService
            table.insert(activeVariants, mv)

            pcall(function()
                MaterialService:SetBaseMaterialOverride(Enum.Material[matName], matName)
            end)
        end
    end

    local white = Color3.fromRGB(254, 253, 255)
    local function applyToPart(obj)
        if obj.ClassName == "MeshPart" or obj.ClassName == "Part" then
            local matName = obj.Material.Name
            if (pack[matName] or obj.Color == white) and obj.Transparency < 0.8 then
                if not textureRestores[obj] then
                    textureRestores[obj] = {
                        Color = obj.Color,
                        MaterialVariant = obj.MaterialVariant,
                    }
                    obj.Color = white
                    if pack[matName] then
                        obj.MaterialVariant = matName
                    end
                end
            end
        end
    end

    local mapRoot = Workspace:FindFirstChild("MAP") or Workspace
    for _, desc in ipairs(mapRoot:GetDescendants()) do
        pcall(applyToPart, desc)
    end
    texturesConn = mapRoot.DescendantAdded:Connect(function(desc)
        pcall(applyToPart, desc)
    end)
end

-- Wire callbacks
Toggles.WeatherEnabled:OnChanged(RebuildWeather)
Options.WeatherType:OnChanged(RebuildWeather)
Options.WeatherColor:OnChanged(function()
    if weatherParticle then
        weatherParticle.Color = ColorSequence.new(Options.WeatherColor.Value)
    end
end)
Options.WeatherRate:OnChanged(function()
    if weatherParticle then
        local kind = (Options.WeatherType and Options.WeatherType.Value) or "rain"
        local base = (weatherTypes[kind] and weatherTypes[kind].BaseRate) or 600
        weatherParticle.Rate = base * (Options.WeatherRate.Value / 100)
    end
end)

Toggles.BgNoiseEnabled:OnChanged(RebuildBgNoise)
Options.BgNoiseSound:OnChanged(RebuildBgNoise)
Options.BgNoiseVolume:OnChanged(function()
    if activeBgSound then
        activeBgSound.Volume = Options.BgNoiseVolume.Value / 65
    end
end)

Toggles.TexturesEnabled:OnChanged(ApplyTextures)
Options.TexturePack:OnChanged(ApplyTextures)

Toggles.SkyboxEnabled:OnChanged(function()
    ApplySkybox(Toggles.SkyboxEnabled.Value and Options.SkyboxPreset.Value or "default")
end)
Options.SkyboxPreset:OnChanged(function()
    if Toggles.SkyboxEnabled.Value then
        ApplySkybox(Options.SkyboxPreset.Value)
    end
end)

local worldConn = RunService.RenderStepped:Connect(function()
    if weatherPart and Camera then
        weatherPart.CFrame = CFrame.new(Camera.CFrame.Position) + weatherOffset
    end

    if Toggles.AmbientEnabled and Toggles.AmbientEnabled.Value then
        Lighting.Ambient = Options.AmbientColor.Value
        Lighting.OutdoorAmbient = Options.OutdoorAmbientColor.Value
        Lighting.Brightness = Options.BrightnessValue.Value
        Lighting.ClockTime = Options.ClockTimeValue.Value
    end

    if Toggles.ColorCorrectionEnabled then
        ccEffect.Enabled = Toggles.ColorCorrectionEnabled.Value
        if ccEffect.Enabled then
            ccEffect.TintColor = Options.CC_TintColor.Value
            ccEffect.Brightness = Options.CC_Brightness.Value
            ccEffect.Contrast = Options.CC_Contrast.Value
            ccEffect.Saturation = Options.CC_Saturation.Value
        end
    end

    if Toggles.TintEnabled then
        tintEffect.Enabled = Toggles.TintEnabled.Value
        if tintEffect.Enabled then
            tintEffect.TintColor = Options.TintColor.Value
        end
    end

    if Toggles.AtmosphereEnabled and Toggles.AtmosphereEnabled.Value then
        if existingAtm and existingAtm.Parent == Lighting then
            existingAtm.Parent = nil
        end
        if customAtm.Parent ~= Lighting then
            customAtm.Parent = Lighting
        end
        customAtm.Color = Options.Atm_Color.Value
        customAtm.Decay = Options.Atm_Decay.Value
        customAtm.Density = Options.Atm_Density.Value
        customAtm.Haze = Options.Atm_Haze.Value
        customAtm.Glare = Options.Atm_Glare.Value
    else
        if customAtm.Parent == Lighting then
            customAtm.Parent = nil
        end
        if existingAtm and existingAtm.Parent == nil then
            existingAtm.Parent = Lighting
        end
    end

    if Toggles.FogEnabled and Toggles.FogEnabled.Value then
        Lighting.FogColor = Options.FogColor.Value
        Lighting.FogStart = Options.FogStartValue.Value
        Lighting.FogEnd = Options.FogEndValue.Value
    end
end)

Toggles.AmbientEnabled:OnChanged(function(val)
    if not val then
        Lighting.Ambient = origLighting.Ambient
        Lighting.OutdoorAmbient = origLighting.OutdoorAmbient
        Lighting.Brightness = origLighting.Brightness
        Lighting.ClockTime = origLighting.ClockTime
    end
end)

Toggles.FogEnabled:OnChanged(function(val)
    if not val then
        Lighting.FogColor = origLighting.FogColor
        Lighting.FogStart = origLighting.FogStart
        Lighting.FogEnd = origLighting.FogEnd
    end
end)

-- ==========================================
-- CHARACTER VISUALS (PARTICLE AURA, CHINA HAT, JUMP EFFECTS)
-- ==========================================
local particleAuras = {}
local auraStates = {}
local auraCharConn = nil
local groundAuras = {
    ["Light"] = true,
    ["Radiance"] = true,
    ["Sakura Whirl"] = true,
    ["Tornado"] = true,
    ["Void"] = true,
    ["Whirl"] = true,
}

local function LoadParticleAuraTemplate(name)
    if particleAuras[name] then
        return particleAuras[name]
    end
    local ok, obj = pcall(function()
        if type(isfolder) == "function" and type(makefolder) == "function" and not isfolder("angel_fx") then
            makefolder("angel_fx")
        end
        local url = "https://raw.githubusercontent.com/cardsense0/yalex/main/fx/" .. name:gsub(" ", "%%20") .. ".rbxm"
        local data = game:HttpGet(url)
        local tempPath = "angel_fx/temp_" .. tostring(math.random(1000000, 9999999)) .. ".rbxm"
        writefile(tempPath, data)
        local loaded = game:GetObjects(getcustomasset(tempPath))[1]
        if type(delfile) == "function" then
            delfile(tempPath)
        end
        return loaded
    end)
    if ok and obj then
        particleAuras[name] = obj
        return obj
    end
    return nil
end

local function ClearParticleAura(char)
    local state = auraStates[char]
    if not state then
        return
    end
    for i = 1, #state.particles do
        if state.particles[i] then
            pcall(function()
                state.particles[i]:Destroy()
            end)
        end
    end
    table.clear(state.particles)
    if state.renderConn then
        state.renderConn:Disconnect()
        state.renderConn = nil
    end
end

local function ApplyParticleAura(char)
    if not char then
        return
    end
    if not auraStates[char] then
        auraStates[char] = { particles = {}, renderConn = nil, cleanupConn = nil }
        auraStates[char].cleanupConn = char.AncestryChanged:Connect(function(_, parent)
            if not parent then
                ClearParticleAura(char)
                local st = auraStates[char]
                if st and st.cleanupConn then
                    st.cleanupConn:Disconnect()
                end
                auraStates[char] = nil
            end
        end)
    end

    local state = auraStates[char]
    ClearParticleAura(char)

    if Library.Unloaded or not (Toggles.ParticleAura and Toggles.ParticleAura.Value) then
        return
    end

    local selectedMap = Options.ParticleAuraList and Options.ParticleAuraList.Value or {}
    local activeNames = {}
    for name, enabled in pairs(selectedMap) do
        if enabled then
            table.insert(activeNames, name)
        end
    end
    if #activeNames == 0 then
        return
    end

    local partMap = {}
    for _, part in ipairs(char:GetChildren()) do
        if part:IsA("BasePart") then
            partMap[part.Name:lower()] = part
        end
    end

    local keywords = {
        ["head"] = { "head" },
        ["torso"] = { "torso", "uppertorso", "lowertorso" },
        ["humanoidrootpart"] = { "humanoidrootpart", "root" },
        ["lefthand"] = { "left hand", "lefthand" },
        ["righthand"] = { "right hand", "righthand" },
        ["leftarm"] = { "left arm", "leftupperarm", "leftlowerarm" },
        ["rightarm"] = { "right arm", "rightupperarm", "rightlowerarm" },
        ["leftleg"] = { "left leg", "leftupperleg", "leftlowerleg" },
        ["rightleg"] = { "right leg", "rightupperleg", "rightlowerleg" },
    }

    local function findMatchingPart(targetName)
        local lower = targetName:lower()
        if partMap[lower] then
            return partMap[lower]
        end
        for key, aliases in pairs(keywords) do
            if lower:find(key) then
                for _, alias in ipairs(aliases) do
                    if partMap[alias] then
                        return partMap[alias]
                    end
                end
            end
        end
        return nil
    end

    local groundParts = {}
    local colorVal = (Options.ParticleAuraColor and Options.ParticleAuraColor.Value) or Color3.fromRGB(133, 220, 255)
    local colorSeq = ColorSequence.new(colorVal)

    for _, name in ipairs(activeNames) do
        local template = LoadParticleAuraTemplate(name)
        if template then
            local cloned = template:Clone()
            local isGround = groundAuras[name]

            for _, desc in ipairs(cloned:GetDescendants()) do
                local cls = desc.ClassName
                if cls == "PointLight" then
                    desc.Color = colorVal
                elseif cls == "ParticleEmitter" or cls == "Beam" or cls == "Trail" then
                    desc.Color = colorSeq
                end
            end

            for _, childPart in ipairs(cloned:GetChildren()) do
                local localPart = findMatchingPart(childPart.Name)
                if localPart then
                    local targetParent = localPart
                    if isGround then
                        local proxy = Instance.new("Part")
                        proxy.Anchored = true
                        proxy.CanCollide = false
                        proxy.CanQuery = false
                        proxy.Transparency = 1
                        proxy.Size = Vector3.new(0, 0, 0)
                        proxy.CFrame = CFrame.new(localPart.Position)
                        proxy.Parent = Workspace.Terrain

                        table.insert(state.particles, proxy)
                        table.insert(groundParts, { part = proxy, target = localPart })
                        targetParent = proxy
                    end

                    for _, item in ipairs(childPart:GetChildren()) do
                        item.Name = "\0\0"
                        item.Parent = targetParent
                        if isGround and item:IsA("Attachment") then
                            item.Position = Vector3.new(item.Position.X, 0, item.Position.Z)
                        end
                        table.insert(state.particles, item)
                    end
                end
            end
            cloned:Destroy()
        end
    end

    if #groundParts > 0 then
        state.renderConn = RunService.RenderStepped:Connect(function()
            local rootPart = char:FindFirstChild("HumanoidRootPart")
            if not rootPart then
                return
            end
            local hum = char:FindFirstChildOfClass("Humanoid")
            local hipHeight = (hum and hum.RigType == Enum.HumanoidRigType.R15) and hum.HipHeight or 2
            local floorY = rootPart.Position.Y - (rootPart.Size.Y * 0.5 + hipHeight)

            for i = 1, #groundParts do
                local data = groundParts[i]
                if data.target and data.target.Parent then
                    data.part.CFrame = CFrame.new(data.target.Position.X, floorY + 0.05, data.target.Position.Z)
                end
            end
        end)
    end
end

local function UpdateParticleAura()
    task.spawn(function()
        if LocalPlayer.Character then
            ApplyParticleAura(LocalPlayer.Character)
        end
    end)
end

Toggles.ParticleAura:OnChanged(function(val)
    UpdateParticleAura()
    if val then
        if not auraCharConn then
            auraCharConn = LocalPlayer.CharacterAdded:Connect(function(char)
                char:WaitForChild("HumanoidRootPart", 5)
                task.wait(0.2)
                ApplyParticleAura(char)
            end)
        end
    elseif auraCharConn then
        auraCharConn:Disconnect()
        auraCharConn = nil
    end
end)

Options.ParticleAuraList:OnChanged(function()
    if Toggles.ParticleAura.Value then
        UpdateParticleAura()
    end
end)

Options.ParticleAuraColor:OnChanged(function()
    if Toggles.ParticleAura.Value then
        UpdateParticleAura()
    end
end)

-- China Hat
local chinaHatStates = {}
local hatTemplate = nil
local chinaHatCharConn = nil

task.spawn(function()
    pcall(function()
        local objs = game:GetObjects("rbxassetid://15529767703")
        if objs and objs[1] then
            hatTemplate = objs[1]
        end
    end)
end)

local function RestoreChinaHatAccessories(char)
    local st = chinaHatStates[char]
    if not (st and st.hiddenAccessories) then
        return
    end
    for _, data in ipairs(st.hiddenAccessories) do
        pcall(function()
            if data.handle and data.handle.Parent then
                data.handle.Transparency = data.origTransparency
                for _, d in ipairs(data.handle:GetChildren()) do
                    if d:IsA("Decal") or d:IsA("SpecialMesh") then
                        d.Transparency = 0
                    end
                end
            end
        end)
    end
    st.hiddenAccessories = {}
end

local function RemoveChinaHat(char)
    local st = chinaHatStates[char]
    if st and st.uprightConn then
        st.uprightConn:Disconnect()
        st.uprightConn = nil
    end
    local old = char and char:FindFirstChild("ChinaHat")
    if old then
        old:Destroy()
    end
    RestoreChinaHatAccessories(char)
end

local function ApplyChinaHat(char)
    if not char then
        return
    end
    if not chinaHatStates[char] then
        chinaHatStates[char] = { hiddenAccessories = {}, uprightConn = nil }
    end
    local st = chinaHatStates[char]
    RemoveChinaHat(char)

    if Library.Unloaded or not (Toggles.ChinaHatEnabled and Toggles.ChinaHatEnabled.Value) then
        return
    end
    if not hatTemplate then
        pcall(function()
            local objs = game:GetObjects("rbxassetid://15529767703")
            if objs and objs[1] then
                hatTemplate = objs[1]
            end
        end)
    end
    if not hatTemplate then
        return
    end

    local head = char:FindFirstChild("Head") or char:WaitForChild("Head", 2)
    if not head then
        return
    end

    local hat = hatTemplate:Clone()
    hat.Name = "ChinaHat"
    hat.Parent = char

    local hatColor = (Options.ChinaHatColor and Options.ChinaHatColor.Value) or Color3.fromRGB(255, 255, 255)
    local hatTransp = (Options.ChinaHatColor and Options.ChinaHatColor.Transparency) or 0
    local outlineColor = (Options.ChinaHatOutlineColor and Options.ChinaHatOutlineColor.Value) or Color3.fromRGB(255, 255, 255)
    local outlineTransp = (Options.ChinaHatOutlineColor and Options.ChinaHatOutlineColor.Transparency) or 0

    local parts = {}
    if hat:IsA("BasePart") then
        hat.Material = Enum.Material.ForceField
        hat.Color = hatColor
        hat.Transparency = hatTransp
        hat.CanCollide = false
        hat.Massless = true
        hat.CastShadow = false
        hat.Anchored = false
        table.insert(parts, hat)
    else
        for _, d in ipairs(hat:GetDescendants()) do
            if d:IsA("BasePart") then
                d.Material = Enum.Material.ForceField
                d.Color = hatColor
                d.Transparency = hatTransp
                d.CanCollide = false
                d.Massless = true
                d.CastShadow = false
                d.Anchored = false
                table.insert(parts, d)
            end
        end
    end

    local scaleVal = 1.3 + (((Options.ChinaHatScale and Options.ChinaHatScale.Value) or 0) * 0.1)
    pcall(function()
        if hat:IsA("Model") then
            hat:ScaleTo(scaleVal)
        else
            hat.Size = hat.Size * scaleVal
        end
    end)

    local hl = Instance.new("Highlight")
    hl.Adornee = hat
    hl.OutlineColor = outlineColor
    hl.OutlineTransparency = outlineTransp
    hl.FillTransparency = 1
    hl.DepthMode = Enum.HighlightDepthMode.Occluded
    hl.Parent = hat

    local primary = hat:IsA("Model") and (hat.PrimaryPart or parts[1]) or hat
    if not primary then
        hat:Destroy()
        return
    end

    local offsetVal = 0.9 + ((Options.ChinaHatOffset and Options.ChinaHatOffset.Value) or 0)
    local alwaysUp = Toggles.ChinaHatAlwaysUp and Toggles.ChinaHatAlwaysUp.Value

    local function getTargetCFrame()
        if alwaysUp then
            return CFrame.new(head.Position + Vector3.new(0, offsetVal, 0))
        else
            return head.CFrame * CFrame.new(0, offsetVal, 0)
        end
    end

    if hat:IsA("Model") and hat.PrimaryPart then
        hat:SetPrimaryPartCFrame(getTargetCFrame())
    else
        primary.CFrame = getTargetCFrame()
    end

    if alwaysUp then
        primary.Anchored = true
        st.uprightConn = RunService.RenderStepped:Connect(function()
            if not head or not head.Parent or not primary or not primary.Parent then
                if st.uprightConn then
                    st.uprightConn:Disconnect()
                    st.uprightConn = nil
                end
                return
            end
            primary.CFrame = getTargetCFrame()
        end)
    else
        local weld = Instance.new("WeldConstraint")
        weld.Part0 = head
        weld.Part1 = primary
        weld.Parent = primary
    end

    if Toggles.ChinaHatRemoveAcc and Toggles.ChinaHatRemoveAcc.Value then
        for _, acc in ipairs(char:GetChildren()) do
            if acc:IsA("Accessory") then
                local handle = acc:FindFirstChild("Handle")
                if handle and handle:IsA("BasePart") then
                    table.insert(st.hiddenAccessories, {
                        handle = handle,
                        origTransparency = handle.Transparency,
                    })
                    handle.Transparency = 1
                    for _, d in ipairs(handle:GetChildren()) do
                        if d:IsA("Decal") or d:IsA("SpecialMesh") then
                            d.Transparency = 1
                        end
                    end
                end
            end
        end
    end
end

local function UpdateChinaHat()
    if LocalPlayer.Character then
        ApplyChinaHat(LocalPlayer.Character)
    end
end

Toggles.ChinaHatEnabled:OnChanged(function(val)
    UpdateChinaHat()
    if val then
        if not chinaHatCharConn then
            chinaHatCharConn = LocalPlayer.CharacterAdded:Connect(function(char)
                task.wait(0.2)
                ApplyChinaHat(char)
            end)
        end
    elseif chinaHatCharConn then
        chinaHatCharConn:Disconnect()
        chinaHatCharConn = nil
    end
end)

Options.ChinaHatColor:OnChanged(function()
    if Toggles.ChinaHatEnabled.Value then UpdateChinaHat() end
end)
Options.ChinaHatOutlineColor:OnChanged(function()
    if Toggles.ChinaHatEnabled.Value then UpdateChinaHat() end
end)
Options.ChinaHatOffset:OnChanged(function()
    if Toggles.ChinaHatEnabled.Value then UpdateChinaHat() end
end)
Options.ChinaHatScale:OnChanged(function()
    if Toggles.ChinaHatEnabled.Value then UpdateChinaHat() end
end)
Toggles.ChinaHatRemoveAcc:OnChanged(function()
    if Toggles.ChinaHatEnabled.Value then UpdateChinaHat() end
end)
Toggles.ChinaHatAlwaysUp:OnChanged(function()
    if Toggles.ChinaHatEnabled.Value then UpdateChinaHat() end
end)

-- Jump Effects
local jumpStamps = {}
local ringPool = {}
local MAX_RING_POOL = 64
local TWO_PI = math.pi * 2
local jumpRayParams = RaycastParams.new()
jumpRayParams.FilterType = Enum.RaycastFilterType.Exclude
local jumpCharFilter = nil
local jumpStateConns = {}

local EasingFunctions = {
    ["Linear"] = function(t) return t end,
    ["Ease Out Quad"] = function(t) return t * (2 - t) end,
    ["Ease Out Cubic"] = function(t)
        local u = 1 - t
        return 1 - u * u * u
    end,
    ["Ease Out Bounce"] = function(t)
        if t < 1 / 2.75 then
            return 7.5625 * t * t
        elseif t < 2 / 2.75 then
            t = t - 1.5 / 2.75
            return 7.5625 * t * t + 0.75
        elseif t < 2.5 / 2.75 then
            t = t - 2.25 / 2.75
            return 7.5625 * t * t + 0.9375
        else
            t = t - 2.625 / 2.75
            return 7.5625 * t * t + 0.984375
        end
    end,
}

local function AllocateRingEntry(segmentCount, zindex, thickness, color)
    if not hasDrawing then
        return nil
    end
    for _, entry in ipairs(ringPool) do
        if not entry.inUse and #entry.lines == segmentCount then
            entry.inUse = true
            for _, l in ipairs(entry.lines) do
                l.Color = color
                l.Thickness = thickness
                l.Visible = false
            end
            return entry
        end
    end
    if #ringPool >= MAX_RING_POOL then
        return nil
    end
    local lines = {}
    for i = 1, segmentCount do
        local l = Drawing.new("Line")
        l.Visible = false
        l.Color = color
        l.Thickness = thickness
        l.Transparency = 1
        l.ZIndex = zindex
        lines[i] = l
    end
    local entry = { lines = lines, inUse = true }
    table.insert(ringPool, entry)
    return entry
end

local function ReleaseRingEntry(entry)
    if entry then
        entry.inUse = false
        for _, l in ipairs(entry.lines) do
            l.Visible = false
            l.Transparency = 1
        end
    end
end

local function UpdateRingEntry(entry, worldPos, worldRadius, alpha, color)
    if not entry or not Camera then
        return false
    end
    local lines = entry.lines
    local n = #lines
    local inv = 1 / n
    local visible = false
    for i = 1, n do
        local a1 = (i - 1) * inv * TWO_PI
        local a2 = i * inv * TWO_PI
        local p1 = worldPos + Vector3.new(math.cos(a1) * worldRadius, 0, math.sin(a1) * worldRadius)
        local p2 = worldPos + Vector3.new(math.cos(a2) * worldRadius, 0, math.sin(a2) * worldRadius)
        local sp1, on1 = Camera:WorldToViewportPoint(p1)
        local sp2, on2 = Camera:WorldToViewportPoint(p2)
        local l = lines[i]
        l.Color = color
        if (on1 and sp1.Z > 0) or (on2 and sp2.Z > 0) then
            l.From = Vector2.new(sp1.X, sp1.Y)
            l.To = Vector2.new(sp2.X, sp2.Y)
            l.Transparency = alpha
            l.Visible = true
            visible = true
        else
            l.Visible = false
        end
    end
    return visible
end

local function HideRingEntry(entry)
    if entry then
        for _, l in ipairs(entry.lines) do
            l.Visible = false
            l.Transparency = 1
        end
    end
end

local function CleanupAllJumpStamps()
    for _, stamp in ipairs(jumpStamps) do
        for _, ring in ipairs(stamp.rings) do
            ReleaseRingEntry(ring.set.main)
            ReleaseRingEntry(ring.set.glow1)
            ReleaseRingEntry(ring.set.glow2)
        end
    end
    table.clear(jumpStamps)
    for _, entry in ipairs(ringPool) do
        HideRingEntry(entry)
        entry.inUse = false
    end
end

local function SpawnJumpLandingEffect(char)
    if not hasDrawing or Library.Unloaded or not (Toggles.JumpEffectsEnabled and Toggles.JumpEffectsEnabled.Value) then
        return
    end
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then
        return
    end
    if char ~= jumpCharFilter then
        jumpRayParams.FilterDescendantsInstances = { char }
        jumpCharFilter = char
    end
    local res = Workspace:Raycast(root.Position, Vector3.new(0, -60, 0), jumpRayParams)
    local groundPos = res and (res.Position + Vector3.new(0, 0.5, 0)) or (root.Position - Vector3.new(0, 2.3, 0))
    local col = (Options.JumpEffectsColor and Options.JumpEffectsColor.Value) or Color3.fromRGB(255, 255, 255)

    local stamp = {
        worldPos = groundPos,
        color = col,
        lifetime = 2.5,
        startRadius = (Options.JumpEffectsStartSize and Options.JumpEffectsStartSize.Value) or 0.3,
        endRadius = (Options.JumpEffectsEndSize and Options.JumpEffectsEndSize.Value) or 2.2,
        easingMode = (Options.JumpEffectsEasing and Options.JumpEffectsEasing.Value) or "Ease Out Quad",
        rings = {
            {
                set = {
                    main = AllocateRingEntry(12, 2, 1.5, col),
                    glow1 = AllocateRingEntry(12, 1, 2.5, col),
                    glow2 = AllocateRingEntry(12, 1, 1.5, col),
                },
                spawnTime = os.clock(),
            },
        },
    }
    table.insert(jumpStamps, stamp)
end

local function HookJumpHumanoid(char)
    if not char then
        return
    end
    if jumpStateConns[char] then
        jumpStateConns[char]:Disconnect()
    end
    local hum = char:WaitForChild("Humanoid", 5)
    if not hum then
        return
    end
    local wasInAir = false
    jumpStateConns[char] = hum.StateChanged:Connect(function(_, newState)
        if newState == Enum.HumanoidStateType.Freefall or newState == Enum.HumanoidStateType.Jumping then
            wasInAir = true
        elseif newState == Enum.HumanoidStateType.Landed and wasInAir then
            wasInAir = false
            SpawnJumpLandingEffect(char)
        elseif newState == Enum.HumanoidStateType.Running or newState == Enum.HumanoidStateType.RunningNoPhysics then
            wasInAir = false
        end
    end)
end

if LocalPlayer.Character then
    HookJumpHumanoid(LocalPlayer.Character)
end
local jumpCharAddedConn = LocalPlayer.CharacterAdded:Connect(function(char)
    jumpCharFilter = nil
    HookJumpHumanoid(char)
    if not (Toggles.JumpEffectsEnabled and Toggles.JumpEffectsEnabled.Value) then
        CleanupAllJumpStamps()
    end
end)

local jumpRenderConn = RunService.RenderStepped:Connect(function()
    if #jumpStamps == 0 then
        return
    end
    local now = os.clock()
    local si = #jumpStamps
    while si > 0 do
        local stamp = jumpStamps[si]
        local rangeR = stamp.endRadius - stamp.startRadius
        local easeFn = EasingFunctions[stamp.easingMode] or EasingFunctions["Linear"]
        local allDone = true

        for _, ringEntry in ipairs(stamp.rings) do
            local age = now - ringEntry.spawnTime
            if age < stamp.lifetime then
                allDone = false
                local t = age / stamp.lifetime
                local worldRadius = stamp.startRadius + rangeR * easeFn(t)
                local alpha = (1 - t) * (1 - t)
                local s = ringEntry.set
                if UpdateRingEntry(s.main, stamp.worldPos, worldRadius, alpha, stamp.color) then
                    UpdateRingEntry(s.glow1, stamp.worldPos, worldRadius * 1.25, alpha * 0.28, stamp.color)
                    UpdateRingEntry(s.glow2, stamp.worldPos, worldRadius * 1.6, alpha * 0.12, stamp.color)
                else
                    HideRingEntry(s.glow1)
                    HideRingEntry(s.glow2)
                end
            end
        end

        if allDone then
            for _, ringEntry in ipairs(stamp.rings) do
                ReleaseRingEntry(ringEntry.set.main)
                ReleaseRingEntry(ringEntry.set.glow1)
                ReleaseRingEntry(ringEntry.set.glow2)
            end
            table.remove(jumpStamps, si)
        end
        si = si - 1
    end
end)

-- ==========================================
-- SKIN CHANGER ENGINE
-- ==========================================
local skinParticles = {}
local skinMeshes = {}
local skinKnifeMeshes = {}
local skinKnifeSounds = {}
local skinDefaults = {}
local skinSounds = {}
local skinAnimations = {}

pcall(function()
    local gpoAnim = Instance.new("Animation")
    gpoAnim.AnimationId = "rbxassetid://14014278925"
    skinAnimations["GPO-Knife"] = gpoAnim
    skinAnimations["GPO-Knife Prestige"] = gpoAnim
end)

if skinAssets then
    local gunHandleParticle = skinAssets:FindFirstChild("GunHandleParticle")
    if gunHandleParticle then
        for _, child in ipairs(gunHandleParticle:GetChildren()) do
            local emitter = child:FindFirstChildOfClass("ParticleEmitter")
            if emitter then
                skinParticles[child.Name] = emitter
            end
        end
    end

    local skinScripts = skinAssets:FindFirstChild("SkinScripts")
    if skinScripts then
        for _, child in ipairs(skinScripts:GetChildren()) do
            local snd = child:FindFirstChildOfClass("Sound")
            if snd then
                skinKnifeSounds[child.Name] = snd
            end
        end
    end

    local skinScriptsStorage = skinAssets:FindFirstChild("SkinScriptsStorage")
    if skinScriptsStorage then
        for _, folder in ipairs(skinScriptsStorage:GetChildren()) do
            for _, child in ipairs(folder:GetChildren()) do
                if child.Name:lower():find("knife") then
                    skinAnimations[child.Name] = child
                end
            end
        end
    end

    local gunShootSounds = skinAssets:FindFirstChild("GunShootSounds")
    if gunShootSounds then
        for _, folder in ipairs(gunShootSounds:GetChildren()) do
            local children = {}
            for _, child in ipairs(folder:GetChildren()) do
                children[child.Name] = child
            end
            skinSounds[folder.Name:lower():sub(2, -2)] = children
        end
    end
end

if skinModules then
    local meshesFolder = skinModules:FindFirstChild("Meshes")
    if meshesFolder then
        for _, folder in ipairs(meshesFolder:GetChildren()) do
            local children = {}
            for _, child in ipairs(folder:GetChildren()) do
                children[child.Name] = child
            end
            skinMeshes[folder.Name] = children
        end
    end

    local gunModels = skinModules:FindFirstChild("GunModels")
    if gunModels then
        for _, child in ipairs(gunModels:GetChildren()) do
            local gunModel = child
            if child:IsA("Model") then
                gunModel = child:FindFirstChildOfClass("MeshPart") or child
            end
            local name = child.Name:lower():sub(2, -2)
            skinDefaults[name] = {
                TextureID = (not child:IsA("Model") and child:IsA("MeshPart")) and child.TextureID or nil,
                Rarity = "Common",
            }
            skinMeshes[name] = gunModel
        end
    end

    local knivesFolder = skinModules:FindFirstChild("Knives")
    if knivesFolder then
        for _, child in ipairs(knivesFolder:GetChildren()) do
            skinKnifeMeshes[child.Name] = child
        end
    end
end

local gunSoundPlayMod = ReplicatedStorage:FindFirstChild("GunSoundPlay")
local origGunSoundPlay = nil
local gunSoundPlayTable = nil

if gunSoundPlayMod then
    local ok, mod = pcall(require, gunSoundPlayMod)
    if ok and type(mod) == "table" and type(mod.SoundPlay) == "function" then
        gunSoundPlayTable = mod
        origGunSoundPlay = (type(clonefunction) == "function" and clonefunction(mod.SoundPlay)) or mod.SoundPlay

        mod.SoundPlay = function(handle, different)
            if not Library.Unloaded and Toggles.SkinChangerEnabled and Toggles.SkinChangerEnabled.Value and Toggles.SkinSoundsEnabled and Toggles.SkinSoundsEnabled.Value then
                local char = LocalPlayer.Character
                if handle and char and handle:IsDescendantOf(char) and handle.Parent then
                    local gunName = handle.Parent.Name:lower():sub(2, -2)
                    local chosenSkin = selectedSkins[gunName]
                    local soundMap = skinSounds[gunName]
                    if chosenSkin and soundMap and soundMap[chosenSkin] then
                        local sObj = soundMap[chosenSkin]
                        local soundId = sObj:IsA("StringValue") and sObj.Value or (sObj.SoundId or nil)
                        if soundId and soundId ~= "" then
                            local snd = Instance.new("Sound")
                            snd.Volume = (Options.SkinSoundVolume and Options.SkinSoundVolume.Value) or 1
                            snd.PlayOnRemove = true
                            snd.SoundId = soundId
                            snd.Parent = SoundService
                            snd:Destroy()
                            return
                        end
                    end
                end
            end
            return origGunSoundPlay(handle, different)
        end
    end
end

function ApplySkin(gun, forceSkin)
    if not gun or not gun:IsA("Tool") then
        return
    end
    local gunName = NormalizeGunName(gun.Name)
    local skin = forceSkin or selectedSkins[gunName]
    local list = skinsList[gunName]
    if not (skin and list) then
        return
    end

    local handle = gun:FindFirstChild("Handle") or gun:WaitForChild("Handle", 1)
    if not handle then
        return
    end

    handle:SetAttribute("SkinName", skin)
    local skinData = list[skin] or list[skin:gsub("%s+", "")] or skinDefaults[gunName]
    local isKnife = (gunName == "knife")
    local mesh = isKnife and skinKnifeMeshes[skin] or skinMeshes[skin]

    local defaultPart = gun:FindFirstChild("Default")
    if defaultPart then
        local oldFake = defaultPart:FindFirstChildOfClass("MeshPart")
        if oldFake then
            oldFake:Destroy()
        end

        if mesh then
            local newMesh = mesh:IsA("MeshPart") and mesh or nil
            if newMesh == nil and type(mesh) == "table" then
                for _, child in pairs(mesh) do
                    local lowered = child.Name:lower()
                    if (lowered:find("rpg") and gunName == "rpg")
                        or (lowered:find("aug") and gunName == "aug")
                        or (lowered:find("tac") and gunName == "tacticalshotgun")
                        or (lowered:find("rev") and gunName == "revolver")
                        or (lowered:find("db") and gunName == "double-barrel sg")
                        or (lowered:find("knife") and isKnife)
                        or (lowered:find("rifle") and gunName == "rifle")
                        or (lowered:find("flame") and gunName == "flamethrower")
                    then
                        newMesh = child
                        break
                    end
                end
            end

            if newMesh then
                local newFake = newMesh:Clone()
                newFake.CFrame = defaultPart.CFrame
                local weld = Instance.new("Weld")
                weld.Part0 = defaultPart
                weld.Part1 = newFake
                weld.C0 = (type(skinData) == "table" and skinData.CFrame) or CFrame.new()
                weld.Name = "\0"
                weld.Parent = defaultPart
                newFake.Name = "\0"
                newFake.Parent = defaultPart
                defaultPart.Transparency = 1
            end
        else
            defaultPart.Transparency = 0
            if type(skinData) == "table" and skinData.TextureID then
                local tex = skinData.TextureID
                pcall(function()
                    defaultPart.TextureID = (typeof(tex) == "Instance" and tex.TextureID) or tostring(tex) or ""
                end)
            end
        end
    end

    for _, child in ipairs(handle:GetChildren()) do
        if #child.Name == 0 then
            child:Destroy()
        end
    end

    local particle = skinParticles[skin]
    if particle then
        local clonedParticle = particle:Clone()
        clonedParticle.Name = "\0"
        clonedParticle.Parent = handle
    end

    if not forceSkin and isKnife then
        local kSound = skinKnifeSounds[skin]
        if kSound then
            local snd = kSound:Clone()
            snd.Name = "\0"
            snd.Parent = handle
            snd:Play()
            task.delay(2, function()
                if snd and snd.Parent then
                    snd:Destroy()
                end
            end)
        end

        local anim = skinAnimations[skin]
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if anim and hum then
            local isInst = typeof(anim) == "Instance"
            local animObj = Instance.new("Animation")
            animObj.AnimationId = isInst and anim.AnimationId or anim[1].AnimationId
            if type(setfflag) == "function" then
                pcall(setfflag, "ReplicatorAnimationTrackLimitPerAnimator", "-1")
            end
            task.wait()
            local track = hum:LoadAnimation(animObj)
            track:Play(0.1, 1, isInst and 1 or anim[2])
            task.delay(0, function()
                animObj:Destroy()
            end)
            task.wait()
            if type(setfflag) == "function" then
                pcall(setfflag, "ReplicatorAnimationTrackLimitPerAnimator", "50")
            end
        end
    end
end

local function RestoreDefaultSkins()
    local equipSkins = nil
    pcall(function()
        local df = LocalPlayer:FindFirstChild("DataFolder")
        local info = df and df:FindFirstChild("Information")
        local es = info and info:FindFirstChild("EquipSkins")
        if es and es.Value ~= "" then
            equipSkins = HttpService:JSONDecode(es.Value)
        end
    end)

    local backpack = LocalPlayer:FindFirstChild("Backpack")
    if backpack then
        for _, item in ipairs(backpack:GetChildren()) do
            if item:IsA("Tool") then
                ApplySkin(item, (equipSkins and equipSkins[item.Name]) or "Default")
            end
        end
    end
    local char = LocalPlayer.Character
    if char then
        local tool = char:FindFirstChildOfClass("Tool")
        if tool then
            ApplySkin(tool, (equipSkins and equipSkins[tool.Name]) or "Default")
        end
    end
end

local skinEquipConn = nil
local skinCharConn = nil

local function HookSkinCharacter(char)
    if skinEquipConn then
        skinEquipConn:Disconnect()
        skinEquipConn = nil
    end
    if not char then
        return
    end
    SyncSelectedSkins()
    local equipped = char:FindFirstChildOfClass("Tool")
    if equipped then
        if Toggles.SkinChangerEnabled and Toggles.SkinChangerEnabled.Value then
            ApplySkin(equipped)
        end
        if Toggles.BulletChangerEnabled and Toggles.BulletChangerEnabled.Value then
            ApplyBullets()
        end
    end
    skinEquipConn = char.ChildAdded:Connect(function(child)
        if child:IsA("Tool") then
            if Toggles.SkinChangerEnabled and Toggles.SkinChangerEnabled.Value then
                SyncSelectedSkins()
                ApplySkin(child)
            end
            if Toggles.BulletChangerEnabled and Toggles.BulletChangerEnabled.Value then
                pcall(function()
                    child:SetAttribute("SKIN", (Options.BulletTexture and Options.BulletTexture.Value) or "Beta")
                end)
            end
        end
    end)
end

Toggles.SkinChangerEnabled:OnChanged(function(val)
    if skinEquipConn then
        skinEquipConn:Disconnect()
        skinEquipConn = nil
    end
    if skinCharConn then
        skinCharConn:Disconnect()
        skinCharConn = nil
    end

    if val then
        if LocalPlayer.Character then
            HookSkinCharacter(LocalPlayer.Character)
        end
        skinCharConn = LocalPlayer.CharacterAdded:Connect(function(char)
            if Toggles.SkinChangerEnabled.Value then
                HookSkinCharacter(char)
            end
        end)
    else
        RestoreDefaultSkins()
    end
end)

Library:OnUnload(function()
    if watermarkConn then
        watermarkConn:Disconnect()
    end
    if viewportConn then
        viewportConn:Disconnect()
    end
    if aimbotConn then
        aimbotConn:Disconnect()
    end
    if silentCacheConn then
        silentCacheConn:Disconnect()
    end
    if espConn then
        espConn:Disconnect()
    end
    if worldConn then
        worldConn:Disconnect()
    end
    if jumpRenderConn then
        jumpRenderConn:Disconnect()
    end
    if jumpCharAddedConn then
        jumpCharAddedConn:Disconnect()
    end
    if auraCharConn then
        auraCharConn:Disconnect()
    end
    if chinaHatCharConn then
        chinaHatCharConn:Disconnect()
    end
    for _, conn in pairs(jumpStateConns) do
        conn:Disconnect()
    end
    CleanupAllJumpStamps()
    for _, entry in ipairs(ringPool) do
        for _, l in ipairs(entry.lines) do
            pcall(function()
                l:Remove()
            end)
        end
    end
    if skinEquipConn then
        skinEquipConn:Disconnect()
    end
    if skinCharConn then
        skinCharConn:Disconnect()
    end
    if gunSoundPlayTable and origGunSoundPlay then
        gunSoundPlayTable.SoundPlay = origGunSoundPlay
    end
    RestoreDefaultSkins()
    if LocalPlayer.Character then
        ClearParticleAura(LocalPlayer.Character)
        RemoveChinaHat(LocalPlayer.Character)
    end
    if playerAddedConn then
        playerAddedConn:Disconnect()
    end
    if playerRemovingConn then
        playerRemovingConn:Disconnect()
    end
    for plr in pairs(espObjects) do
        RemoveEspForPlayer(plr)
    end
    if espTextGui then
        espTextGui:Destroy()
    end
    if fovCircle then
        pcall(function()
            fovCircle:Remove()
        end)
    end
    if silentFovCircle then
        pcall(function()
            silentFovCircle:Remove()
        end)
    end
    if mobileGui then
        mobileGui:Destroy()
    end
    for _, conn in ipairs(mobileBtnConns) do
        conn:Disconnect()
    end
    if weatherPart then
        weatherPart:Destroy()
    end
    if activeBgSound then
        activeBgSound:Destroy()
    end
    ClearTextures()
    ApplySkybox("default")
    ccEffect:Destroy()
    tintEffect:Destroy()
    customAtm:Destroy()
    if existingAtm then
        existingAtm.Parent = Lighting
    end
    Lighting.Ambient = origLighting.Ambient
    Lighting.OutdoorAmbient = origLighting.OutdoorAmbient
    Lighting.Brightness = origLighting.Brightness
    Lighting.ClockTime = origLighting.ClockTime
    Lighting.FogColor = origLighting.FogColor
    Lighting.FogStart = origLighting.FogStart
    Lighting.FogEnd = origLighting.FogEnd
    if type(getgenv) == "function" then
        getgenv().AngelUnload = nil
    end
    Library.Unloaded = true
end)

if type(getgenv) == "function" then
    getgenv().AngelUnload = function()
        Library:Unload()
    end
end

SaveManager:LoadAutoloadConfig()
ApplyCutePinkTheme()

Library:Notify("୨୧ Angel ♡ Cute Pink UI loaded! ୨୧", 4)
