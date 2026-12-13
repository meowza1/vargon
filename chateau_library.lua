-- chateau.haxx library — clean rewrite (v2)
-- UIListLayout-driven layout: no manual measuring, no absolute Y stacking.
-- Pairs with chateau_example.lua. Font: TahomaBold (i77lhm/storage), loaded via getcustomasset.

if getgenv().ChateauLibrary and type(getgenv().ChateauLibrary) == "table" and getgenv().ChateauLibrary.Exit then
    getgenv().ChateauLibrary:Exit()
end
cloneref = cloneref or function(o) return o end

local Players = cloneref(game:GetService("Players"))
local UIS = cloneref(game:GetService("UserInputService"))
local RunService = cloneref(game:GetService("RunService"))
local HttpService = cloneref(game:GetService("HttpService"))
local TweenService = cloneref(game:GetService("TweenService"))
local GuiService = cloneref(game:GetService("GuiService"))
local MarketplaceService = cloneref(game:GetService("MarketplaceService"))
local LocalPlayer = Players.LocalPlayer
local GetHui = gethui or function() return cloneref(game:GetService("CoreGui")) end

local Library = {
    Flags = {}, SetFlags = {},
    Connections = {}, Threads = {},
    Pages = {}, Floating = {}, Popups = {},
    Directory = "chateau", Folders = { Assets = "/Assets", Configs = "/Configs" },
    Name = "chateau.haxx", FontSize = 10,
    FontUrl = "https://raw.githubusercontent.com/i77lhm/storage/main/fonts/tahoma_bold.ttf",
    MenuKeybind = "RightShift", MenuOpen = true, HoldScroll = false,
    Theme = {
        ["Background"]     = Color3.fromRGB(22, 22, 22),
        ["Window"]         = Color3.fromRGB(30, 30, 30),
        ["Hover"]          = Color3.fromRGB(42, 42, 42),
        ["Border"]         = Color3.fromRGB(64, 64, 64),
        ["Outline"]        = Color3.fromRGB(56, 56, 56),
        ["Button Outline"] = Color3.fromRGB(70, 70, 70),
        ["Text"]           = Color3.fromRGB(201, 201, 201),
        ["Dim Text"]       = Color3.fromRGB(154, 154, 154),
        ["Inactive Text"]  = Color3.fromRGB(111, 111, 111),
        ["Option Text"]    = Color3.fromRGB(138, 138, 138),
        ["Accent"]         = Color3.fromRGB(125, 140, 87),
        ["Element Accent"] = Color3.fromRGB(147, 160, 111),
    },
}
Library.__index = Library
local Theme = Library.Theme
local Flags = Library.Flags
local _themed = {}
local _order = 0
local _holdCount = 0

local function themed(fn) table.insert(_themed, fn); fn() end
local function nextOrder() _order += 1; return _order end
local function connect(sig, fn)
    local c = sig:Connect(fn)
    table.insert(Library.Connections, c)
    return c
end
local function holdScroll(on)
    _holdCount = math.max(0, _holdCount + (on and 1 or -1))
    Library.HoldScroll = _holdCount > 0
end
local function safeCall(fn, ...)
    if type(fn) ~= "function" then return end
    local ok, err = pcall(fn, ...)
    if not ok then warn("[chateau.haxx] callback error: " .. tostring(err)) end
end
local function tween(obj, props, t)
    local tw = TweenService:Create(obj, TweenInfo.new(t or 0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
    tw:Play()
    return tw
end
local function isDown(inp) return inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch end
local function isMove(inp) return inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch end
local function hexColor(c)
    return string.format("#%02X%02X%02X", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
end
local function rich(c) return string.format("rgb(%d,%d,%d)", math.floor(c.R*255+0.5), math.floor(c.G*255+0.5), math.floor(c.B*255+0.5)) end

local function new(cls, props)
    local o = Instance.new(cls)
    if o:IsA("GuiObject") then
        o.BorderSizePixel = 0
        if o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox") then
            o.FontFace = Library.Font
            o.TextSize = Library.FontSize
            o.TextColor3 = Theme.Text
            o.TextStrokeTransparency = 1
            o.BackgroundTransparency = o:IsA("TextButton") and 1 or 0
            o.Text = ""
            if o:IsA("TextLabel") or o:IsA("TextButton") then o.RichText = true end
            if o:IsA("GuiButton") then o.AutoButtonColor = false end
        end
    end
    for k, v in pairs(props or {}) do
        if k ~= "Parent" then o[k] = v end
    end
    o.Parent = props and props.Parent or nil
    return o
end
local function stroke(parent, key, thick, offset)
    local s = new("UIStroke", {
        Parent = parent, ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        LineJoinMode = Enum.LineJoinMode.Miter, Thickness = thick or 1,
        BorderStrokePosition = Enum.BorderStrokePosition.Inner,
        BorderOffset = UDim.new(0, offset or 0),
    })
    themed(function() s.Color = Theme[key or "Border"] end)
    return s
end
local function pad(parent, l, t, r, b)
    return new("UIPadding", { Parent = parent,
        PaddingLeft = UDim.new(0, l or 0), PaddingTop = UDim.new(0, t or 0),
        PaddingRight = UDim.new(0, r or 0), PaddingBottom = UDim.new(0, b or 0) })
end
local function list(parent, dir, padding, halign, valign)
    local l = new("UIListLayout", { Parent = parent, FillDirection = dir or Enum.FillDirection.Vertical,
        Padding = UDim.new(0, padding or 0), SortOrder = Enum.SortOrder.LayoutOrder })
    if halign then l.HorizontalAlignment = halign end
    if valign then l.VerticalAlignment = valign end
    return l
end
local function draggable(handle, target)
    local dragging, startPos, startOff = false, nil, nil
    connect(handle.InputBegan, function(inp)
        if isDown(inp) then dragging = true; startPos = inp.Position; startOff = target.Position end
    end)
    connect(UIS.InputEnded, function(inp) if isDown(inp) then dragging = false end end)
    connect(UIS.InputChanged, function(inp)
        if dragging and isMove(inp) then
            local d = inp.Position - startPos
            target.Position = UDim2.new(startOff.X.Scale, startOff.X.Offset + d.X, startOff.Y.Scale, startOff.Y.Offset + d.Y)
        end
    end)
end

--#region Font (TahomaBold)
Library.Font = (function()
    local ok, result = pcall(function()
        local assets = Library.Directory .. Library.Folders.Assets
        if not isfolder(assets) then makefolder(assets) end
        local ttf, json = assets .. "/TahomaBold.ttf", assets .. "/TahomaBold.json"
        if not isfile(ttf) then
            local data = game:HttpGet(Library.FontUrl)
            assert(#data > 10000, "bad font download")
            writefile(ttf, data)
        end
        writefile(json, HttpService:JSONEncode({
            name = "TahomaBold",
            faces = { { name = "Bold", weight = 700, style = "normal", assetId = getcustomasset(ttf) } },
        }))
        return Font.new(getcustomasset(json), Enum.FontWeight.Bold, Enum.FontStyle.Normal)
    end)
    if ok and result then return result end
    warn("[chateau.haxx] TahomaBold failed, using Code font: " .. tostring(result))
    return Font.fromEnum(Enum.Font.Code)
end)()
if not isfolder(Library.Directory .. Library.Folders.Configs) then
    pcall(makefolder, Library.Directory .. Library.Folders.Configs)
end

local Holder = new("ScreenGui", { Parent = GetHui(), IgnoreGuiInset = true, Name = "ChateauGui", DisplayOrder = 999 })
Library.Holder = Holder
local PopupHolder = new("Frame", { Parent = Holder, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 50 })
Library.PopupHolder = PopupHolder

--#region Screen fit (mobile): real viewport every time, never guessed sizes
function Library:GetScreenSize()
    local vp = Holder.AbsoluteSize
    if vp.X <= 0 or vp.Y <= 0 then
        local cam = workspace.CurrentCamera
        vp = (cam and cam.ViewportSize) or Vector2.new(800, 600)
    end
    local inset = Vector2.zero
    local ok, ib = pcall(function() return GuiService:GetGuiInset() end)
    if ok and ib then inset = Vector2.new(ib.X, ib.Y) end
    return Vector2.new(math.max(200, vp.X - inset.X), math.max(200, vp.Y - inset.Y)), inset
end
function Library:FitToScreen(win)
    win = win or Library.WindowObject
    if not win or not win.Main then return end
    local screen, inset = Library:GetScreenSize()
    local m = 8
    local maxW = math.max(260, screen.X - m * 2)
    local maxH = math.max(220, screen.Y - m * 2)
    local base = win.BaseSize or win.Main.Size
    local dw = base.X.Scale > 0 and (base.X.Scale * screen.X + base.X.Offset) or base.X.Offset
    local dh = base.Y.Scale > 0 and (base.Y.Scale * screen.Y + base.Y.Offset) or base.Y.Offset
    win.Main.Size = UDim2.fromOffset(math.min(dw, maxW), math.min(dh, maxH))
    local function clampFrame(f)
        if not f or not f.Parent then return end
        local sz = f.Size
        local w = sz.X.Scale > 0 and (sz.X.Scale * screen.X + sz.X.Offset) or sz.X.Offset
        local h = sz.Y.Scale > 0 and (sz.Y.Scale * screen.Y + sz.Y.Offset) or sz.Y.Offset
        if w > maxW or h > maxH then
            f.Size = UDim2.new(sz.X.Scale, math.min(sz.X.Offset > 0 and sz.X.Offset or w, maxW),
                               sz.Y.Scale, math.min(sz.Y.Offset > 0 and sz.Y.Offset or h, maxH))
            w, h = math.min(w, maxW), math.min(h, maxH)
        end
        local pos = f.AbsolutePosition
        local cx = math.clamp(pos.X, inset.X, math.max(inset.X, screen.X - f.AbsoluteSize.X))
        local cy = math.clamp(pos.Y, inset.Y, math.max(inset.Y, screen.Y - f.AbsoluteSize.Y))
        if cx ~= pos.X or cy ~= pos.Y then
            f.Position = UDim2.new(f.Position.X.Scale, f.Position.X.Offset + (cx - pos.X),
                                   f.Position.Y.Scale, f.Position.Y.Offset + (cy - pos.Y))
        end
    end
    clampFrame(win.Main)
    for _, f in ipairs(Library.Floating) do pcall(clampFrame, f) end
end

--#region Theme / lifecycle
function Library:ChangeTheme(key, color)
    Theme[key] = color
    for _, fn in ipairs(_themed) do pcall(fn) end
end
function Library:CloseAll()
    for _, p in ipairs(Library.Popups) do
        if p.obj and p.obj.SetOpen then p.obj:SetOpen(false)
        elseif p.frame then p.frame.Visible = false end
    end
end
-- click/tap outside an open popup (and its anchor) closes it
connect(UIS.InputBegan, function(inp)
    if not isDown(inp) then return end
    for _, p in ipairs(Library.Popups) do
        if p.frame and p.frame.Visible then
            local function inside(o)
                if not o then return false end
                local pos, size = o.AbsolutePosition, o.AbsoluteSize
                return inp.Position.X >= pos.X and inp.Position.X <= pos.X + size.X
                    and inp.Position.Y >= pos.Y and inp.Position.Y <= pos.Y + size.Y
            end
            if not inside(p.frame) and not inside(p.anchor) then
                if p.obj and p.obj.SetOpen then p.obj:SetOpen(false) else p.frame.Visible = false end
            end
        end
    end
end)
function Library:Exit()
    Library.Unloaded = true
    for _, c in ipairs(Library.Connections) do pcall(function() c:Disconnect() end) end
    for _, t in ipairs(Library.Threads) do pcall(function() task.cancel(t) end) end
    if Holder then Holder:Destroy() end
    getgenv().ChateauLibrary = nil
end
local function spawn(fn) local t = task.spawn(fn); table.insert(Library.Threads, t); return t end

--#region Config persistence
local ConfigsFolder = Library.Directory .. Library.Folders.Configs
function Library:GetConfig()
    local cfg = {}
    for flag, v in pairs(Flags) do
        if type(v) == "table" and v.Color then
            cfg[flag] = { Color = hexColor(v.Color), Alpha = v.Alpha }
        elseif type(v) == "table" and v.Key then
            cfg[flag] = { Key = v.Key, Mode = v.Mode }
        elseif type(v) ~= "table" then
            cfg[flag] = v
        end
    end
    return HttpService:JSONEncode(cfg)
end
function Library:LoadConfig(json)
    local ok, decoded = pcall(function() return HttpService:JSONDecode(json) end)
    if not ok or type(decoded) ~= "table" then return false, decoded end
    for flag, v in pairs(decoded) do
        local set = Library.SetFlags[flag]
        if set then
            if type(v) == "table" and v.Color then set(v.Color, v.Alpha)
            else set(v) end
        end
    end
    return true
end
function Library:GetConfigsList()
    local list = {}
    local ok, files = pcall(listfiles, ConfigsFolder)
    if ok and files then
        for _, f in files do
            local n = f:match("([^/\\]+)%.json$")
            if n then table.insert(list, n) end
        end
    end
    table.sort(list)
    return list
end
local function configPath(name) return ConfigsFolder .. "/" .. name .. ".json" end

--#region Notifications
function Library:Notification(params)
    params = params or {}
    local holder = Library._notifyHolder
    if not holder then
        holder = new("Frame", { Parent = Holder, AnchorPoint = Vector2.new(1, 1),
            Position = UDim2.new(1, -10, 1, -10), Size = UDim2.fromOffset(220, 0),
            AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, ZIndex = 60 })
        list(holder, Enum.FillDirection.Vertical, 6, Enum.HorizontalAlignment.Right)
        Library._notifyHolder = holder
    end
    local f = new("Frame", { Parent = holder, Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 0, ZIndex = 61, LayoutOrder = nextOrder() })
    themed(function() f.BackgroundColor3 = Theme.Window end)
    stroke(f, "Border", 1)
    pad(f, 8, 0, 8, 0)
    local t = new("TextLabel", { Parent = f, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
        TextXAlignment = Enum.TextXAlignment.Left, Text = tostring(params.Name or params.name or ""), ZIndex = 62 })
    task.delay(params.Time or params.time or 3, function() if f.Parent then f:Destroy() end end)
end

--#region Watermark (name | fps | ping | place)
function Library:Watermark(params)
    params = params or {}
    local wm = { Name = params.Name or params.name or Library.Name, PlaceName = "game" }
    local frame = new("Frame", { Parent = Holder, AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 14), AutomaticSize = Enum.AutomaticSize.XY, ZIndex = 40 })
    themed(function() frame.BackgroundColor3 = Theme.Window end)
    stroke(frame, "Border", 1)
    pad(frame, 8, 3, 8, 3)
    local label = new("TextLabel", { Parent = frame, AutomaticSize = Enum.AutomaticSize.XY, BackgroundTransparency = 1, ZIndex = 41 })
    wm.Frame, wm.Label = frame, label
    table.insert(Library.Floating, frame)
    local frames = 0
    connect(RunService.Heartbeat, function() frames += 1 end)
    spawn(function()
        local ok, info = pcall(function() return MarketplaceService:GetProductInfo(game.PlaceId) end)
        if ok and info and info.Name then wm.PlaceName = info.Name end
    end)
    local function render()
        local ping = 0
        local ok, p = pcall(function() return LocalPlayer:GetNetworkPing() end)
        if ok and p then ping = math.floor(p * 1000 + 0.5) end
        label.Text = string.format("%s | %d fps | %d ms | %s", wm.Name, math.clamp(frames, 0, 999), ping,
            Library.LoadedConfigName or wm.PlaceName)
        frames = 0
    end
    render()
    spawn(function() while not Library.Unloaded do render(); task.wait(1) end end)
    function wm:SetVisibility(v) frame.Visible = v and true or false end
    function wm:SetText(t) wm.Name = tostring(t); render() end
    Library.WatermarkObject = wm
    return setmetatable(wm, Library)
end

--#region Keybind list
function Library:KeybindList(params)
    params = params or {}
    local kl = { Name = params.Name or params.name or "keybinds", Entries = {} }
    local frame = new("Frame", { Parent = Holder, Position = UDim2.fromOffset(10, 60),
        Size = UDim2.fromOffset(170, 0), AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 40 })
    themed(function() frame.BackgroundColor3 = Theme.Window end)
    local _klStroke = stroke(frame, "Border", 1)
    _klStroke.ZIndex = 44
    local title = new("TextButton", { Parent = frame, Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1, ZIndex = 41, Text = "" })
    pad(title, 6, 0, 6, 0)
    local tl = new("TextLabel", { Parent = title, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
        TextXAlignment = Enum.TextXAlignment.Left, Text = kl.Name, ZIndex = 42 })
    themed(function() tl.TextColor3 = Theme["Element Accent"] end)
    draggable(title, frame)
    local body = new("Frame", { Parent = frame, Position = UDim2.fromOffset(0, 18), Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, ZIndex = 41 })
    pad(body, 6, 2, 6, 6)
    list(body, Enum.FillDirection.Vertical, 3)
    kl.Body, kl.Frame = body, frame
    table.insert(Library.Floating, frame)
    function kl:Refresh()
        for _, c in ipairs(body:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
        for _, e in ipairs(kl.Entries) do
            local row = new("Frame", { Parent = body, Size = UDim2.new(1, 0, 0, 13), BackgroundTransparency = 1, LayoutOrder = nextOrder(), ZIndex = 42 })
            local n = new("TextLabel", { Parent = row, Size = UDim2.new(0.65, 0, 1, 0), BackgroundTransparency = 1, ZIndex = 43,
                TextColor3 = Theme.Text,
                TextXAlignment = Enum.TextXAlignment.Left, Text = e.Name })
            themed(function() n.TextColor3 = Theme.Text end)
            local k = new("TextLabel", { Parent = row, Position = UDim2.new(0.65, 0, 0, 0), Size = UDim2.new(0.35, 0, 1, 0),
                BackgroundTransparency = 1, ZIndex = 43, TextColor3 = Theme["Dim Text"], TextXAlignment = Enum.TextXAlignment.Right, Text = "[" .. (e.GetKey() or "None") .. "]" })
            themed(function() k.TextColor3 = Theme["Dim Text"] end)
        end
    end
    local function fitToScreen()
        local screen, inset = Library:GetScreenSize()
        local maxH = math.max(60, screen.Y - inset.Y - 24)
        if frame.AbsoluteSize.Y > maxH then
            -- stretch to fit binds until the screen edge, then clip the overflow
            frame.AutomaticSize = Enum.AutomaticSize.None
            frame.Size = UDim2.fromOffset(170, maxH)
            body.AutomaticSize = Enum.AutomaticSize.None
            body.ClipsDescendants = true
            body.Size = UDim2.new(1, 0, 1, -18)
        end
    end
    local _refresh = kl.Refresh
    function kl:Refresh() _refresh(self); task.defer(fitToScreen) end
    function kl:Add(entry) table.insert(kl.Entries, entry); kl:Refresh() end
    function kl:SetVisibility(v) frame.Visible = v and true or false end
    Library.KeyList = kl
    kl:Refresh()
    return setmetatable(kl, Library)
end

--#region shared popup placement
local function placePopup(popup, anchor, height, anchorHeight)
    local cam = workspace.CurrentCamera
    local vp = (cam and cam.ViewportSize) or Vector2.new(800, 600)
    local aPos = anchor.AbsolutePosition
    local aH = anchorHeight or anchor.AbsoluteSize.Y
    if aH <= 0 then aH = 16 end
    if not height or height <= 0 then height = popup.AbsoluteSize.Y > 0 and popup.AbsoluteSize.Y or 100 end
    local w = popup.Size.X.Offset > 0 and popup.Size.X.Offset or popup.AbsoluteSize.X
    local x = math.clamp(aPos.X, 4, math.max(4, vp.X - w - 4))
    -- prefer below the anchor; flip fully above it when below would clip off-screen.
    -- (never clamp up over the anchor itself, which covered the dropdown button)
    local y = aPos.Y + aH + 3
    if y + height > vp.Y - 4 then
        local above = aPos.Y - height - 3
        if above >= 4 then
            y = above
        else
            y = math.max(4, vp.Y - height - 4)
        end
    end
    -- PopupHolder may not sit at screen (0,0) (gui inset / gethui container):
    -- convert screen-absolute coords into PopupHolder-local coords.
    local holderPos = PopupHolder.AbsolutePosition
    popup.Position = UDim2.fromOffset(x - holderPos.X, y - holderPos.Y)
end

--#region chips: colorpicker + keybind (shared by Toggle and Label)
local KeyNames = { LeftShift = "LShift", RightShift = "RShift", LeftControl = "LCtrl", RightControl = "RControl",
    LeftAlt = "LAlt", RightAlt = "RAlt", MouseButton1 = "MB1", MouseButton2 = "MB2", Return = "Enter",
    CapsLock = "Caps", Backspace = "None", Escape = "None", Unknown = "None", None = "None" }
local function keyName(k) return KeyNames[tostring(k):match("([^%.]+)$") or ""] or tostring(k):match("([^%.]+)$") or "None" end

local function makeSlider(parent, opts)
    -- opts: Min, Max, Value, Step(decimals), Suffix, OnChange(v)
    local root = new("Frame", { Parent = parent, Size = UDim2.new(1, 0, 0, 12), BackgroundTransparency = 1, LayoutOrder = nextOrder() })
    local bar = new("TextButton", { Parent = root, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "" })
    local track = new("Frame", { Parent = bar, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(1, 0, 0, 3) })
    themed(function() track.BackgroundColor3 = Theme["Button Outline"] end)
    local knob = new("Frame", { Parent = bar, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5),
        Size = UDim2.fromOffset(3, 11) })
    themed(function() knob.BackgroundColor3 = Theme.Text end)
    local obj = { Value = opts.Value or 0, Root = root }
    local function pct(v) return (opts.Max == opts.Min) and 0 or (v - opts.Min) / (opts.Max - opts.Min) end
    local function set(v, fire)
        v = math.clamp(tonumber(v) or opts.Min, opts.Min, opts.Max)
        if opts.Step and opts.Step > 0 then
            -- snap relative to Min so e.g. Min=0.1, Step=0.01 -> 0.1, 0.11, 0.12...
            v = opts.Min + math.floor((v - opts.Min) / opts.Step + 0.5) * opts.Step
            v = math.clamp(v, opts.Min, opts.Max)
        end
        if opts.FormatDecimals ~= nil then
            -- canonicalize through decimal text so 0.30000000000000004 etc. never reach
            -- the value label or callbacks (binary-float artifacts from step math)
            v = tonumber(string.format("%." .. opts.FormatDecimals .. "f", v)) or v
        end
        obj.Value = v
        knob.Position = UDim2.new(math.clamp(pct(v), 0, 1), 0, 0.5, 0)
        if fire then safeCall(opts.OnChange, v) end
        return v
    end
    obj.Set = set
    set(obj.Value, false)
    local sliding = false
    connect(bar.InputBegan, function(inp)
        if isDown(inp) then
            sliding = true; holdScroll(true)
            local rel = (inp.Position.X - bar.AbsolutePosition.X) / math.max(1, bar.AbsoluteSize.X)
            set(opts.Min + (opts.Max - opts.Min) * math.clamp(rel, 0, 1), true)
        end
    end)
    connect(UIS.InputChanged, function(inp)
        if sliding and isMove(inp) then
            local rel = (inp.Position.X - bar.AbsolutePosition.X) / math.max(1, bar.AbsoluteSize.X)
            set(opts.Min + (opts.Max - opts.Min) * math.clamp(rel, 0, 1), true)
        end
    end)
    connect(UIS.InputEnded, function(inp)
        if sliding and isDown(inp) then sliding = false; holdScroll(false) end
    end)
    return obj
end

local function attachColorpicker(host, subParent, data)
    data = data or {}
    local flag = data.Flag or data.flag or ("color_" .. nextOrder())
    local col = { Flag = flag, Hue = 0, Saturation = 0, Value = 1, Alpha = data.Alpha or data.alpha or 0,
        Color = data.Default or data.default or Color3.new(1, 1, 1), Callback = data.Callback or data.callback or function() end }
    col.HexValue = hexColor(col.Color)
    col.Hue, col.Saturation, col.Value = col.Color:ToHSV()

    local chip = new("TextButton", { Parent = subParent, Size = UDim2.fromOffset(20, 10), Text = "", LayoutOrder = nextOrder(), ZIndex = 6 })
    themed(function()
        chip.BackgroundColor3 = col.Color
        chip.BackgroundTransparency = col.Alpha
    end)
    stroke(chip, "Button Outline", 1)

    local popup = new("Frame", { Parent = PopupHolder, Size = UDim2.fromOffset(190, 180), Visible = false, ZIndex = 55 })
    themed(function() popup.BackgroundColor3 = Theme.Window end)
    stroke(popup, "Border", 1)

    local palette = new("TextButton", { Parent = popup, Position = UDim2.fromOffset(6, 7), Size = UDim2.new(1, -34, 1, -34),
        BackgroundTransparency = 0, Text = "", ZIndex = 56 })
    themed(function() palette.BackgroundColor3 = Color3.fromHSV(col.Hue, 1, 1) end)
    stroke(palette, "Button Outline", 1)
    local satOverlay = new("Frame", { Parent = palette, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 57 })
    new("UIGradient", { Parent = satOverlay, Transparency = NumberSequence.new(0, 1) })
    local valOverlay = new("Frame", { Parent = palette, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), ZIndex = 57 })
    new("UIGradient", { Parent = valOverlay, Rotation = 90, Transparency = NumberSequence.new(1, 0) })
    local palDrag = new("Frame", { Parent = palette, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(3, 3),
        BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 58 })
    local palDragStroke = new("UIStroke", { Parent = palDrag, Color = Color3.new(0, 0, 0), Thickness = 1 })

    -- white base: UIGradient multiplies BackgroundColor3, a hue-tinted base muddied the rainbow to one color
    local hueBase = Color3.new(1, 1, 1)
    local hueBar = new("TextButton", { Parent = popup, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -6, 0, 7),
        Size = UDim2.new(0, 14, 1, -34), BackgroundColor3 = hueBase, Text = "", ZIndex = 56 })
    stroke(hueBar, "Button Outline", 1)
    new("UIGradient", { Parent = hueBar, Rotation = 90, Color = ColorSequence.new{
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
        ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
        ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 255, 255)),
        ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
        ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0)),
    } })
    local hueDrag = new("Frame", { Parent = hueBar, AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 58 })
    new("UIStroke", { Parent = hueDrag, Color = Color3.new(0, 0, 0), Thickness = 1 })

    local alphaBack = new("Frame", { Parent = popup, Position = UDim2.new(0, 6, 1, -20), Size = UDim2.new(1, -34, 0, 14), ZIndex = 56 })
    themed(function() alphaBack.BackgroundColor3 = Theme.Background end)
    stroke(alphaBack, "Button Outline", 1)
    local alphaBar = new("TextButton", { Parent = alphaBack, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0, Text = "", ZIndex = 57 })
    new("UIGradient", { Parent = alphaBar, Transparency = NumberSequence.new(0, 1) })
    local alphaDrag = new("Frame", { Parent = alphaBar, AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.new(0, 1, 1, 0),
        BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 58 })
    new("UIStroke", { Parent = alphaDrag, Color = Color3.new(0, 0, 0), Thickness = 1 })

    local preview = new("Frame", { Parent = popup, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -6, 1, -6),
        Size = UDim2.fromOffset(14, 14), ZIndex = 57 })
    stroke(preview, "Button Outline", 1)

    local function update()
        col.Color = Color3.fromHSV(col.Hue, col.Saturation, col.Value)
        col.HexValue = hexColor(col.Color)
        chip.BackgroundColor3 = col.Color
        chip.BackgroundTransparency = col.Alpha
        palette.BackgroundColor3 = Color3.fromHSV(col.Hue, 1, 1)
        alphaBar.BackgroundColor3 = col.Color
        preview.BackgroundColor3 = col.Color
        preview.BackgroundTransparency = col.Alpha
        palDrag.Position = UDim2.fromScale(col.Saturation, 1 - col.Value)
        hueDrag.Position = UDim2.fromScale(0, col.Hue)
        alphaDrag.Position = UDim2.fromScale(col.Alpha, 0)
        Flags[flag] = { Alpha = 1 - col.Alpha, Transparency = col.Alpha, Color = col.Color, HexValue = col.HexValue }
        safeCall(col.Callback, col.Color, col.Alpha)
    end
    function col:Set(color, alpha)
        if type(color) == "table" and color[1] then
            color = Color3.fromRGB(color[1], color[2], color[3])
        elseif type(color) == "string" then
            local ok, c = pcall(function() return Color3.fromHex(color) end)
            if ok then color = c else return end
        end
        if typeof(color) ~= "Color3" then return end
        col.Hue, col.Saturation, col.Value = color:ToHSV()
        if alpha ~= nil then col.Alpha = alpha end
        update()
    end
    Library.SetFlags[flag] = function(v, a) col:Set(v, a) end
    update()
    -- update() fired the callback once at creation with defaults; silence is fine (matches old lib)

    local sliding = nil
    local function slide(inp)
        if sliding == "Palette" then
            local p, sz = palette.AbsolutePosition, palette.AbsoluteSize
            col.Saturation = math.clamp((inp.Position.X - p.X) / math.max(1, sz.X), 0, 1)
            col.Value = 1 - math.clamp((inp.Position.Y - p.Y) / math.max(1, sz.Y), 0, 1)
        elseif sliding == "Hue" then
            local p, sz = hueBar.AbsolutePosition, hueBar.AbsoluteSize
            col.Hue = math.clamp((inp.Position.Y - p.Y) / math.max(1, sz.Y), 0, 0.999)
        elseif sliding == "Alpha" then
            local p, sz = alphaBar.AbsolutePosition, alphaBar.AbsoluteSize
            col.Alpha = math.clamp((inp.Position.X - p.X) / math.max(1, sz.X), 0, 1)
        else
            return
        end
        update()
    end
    for name, obj in pairs({ Palette = palette, Hue = hueBar, Alpha = alphaBar }) do
        connect(obj.InputBegan, function(inp)
            if isDown(inp) then sliding = name; holdScroll(true); slide(inp) end
        end)
    end
    connect(UIS.InputChanged, function(inp)
        if sliding and isMove(inp) then slide(inp) end
    end)
    connect(UIS.InputEnded, function(inp)
        if sliding and isDown(inp) then sliding = nil; holdScroll(false) end
    end)

    table.insert(Library.Popups, { frame = popup, anchor = chip })
    connect(chip.MouseButton1Click, function()
        local open = not popup.Visible
        Library:CloseAll()
        popup.Visible = open
        if open then placePopup(popup, chip, 180, 10) end
    end)
    function col:Colorpicker(data2) return attachColorpicker(host, subParent, data2) end
    function col:Keybind(data2)
        data2 = data2 or {}; data2.Toggle = data2.Toggle or host
        return attachKeybind(host, subParent, data2)
    end
    return col
end

local function attachKeybind(host, subParent, data)
    data = data or {}
    local flag = data.Flag or data.flag or ("bind_" .. nextOrder())
    local kb = { Flag = flag, Key = tostring(data.Default or data.default or Enum.KeyCode.None), Mode = (data.Mode or data.mode or "Toggle"),
        Name = data.Name or data.name or (host and host.Name) or "bind", Callback = data.Callback or data.callback or function() end,
        Toggle = data.Toggle or nil, ShowInList = data.ShowInList }
    local chip = new("TextButton", { Parent = subParent, Size = UDim2.fromOffset(34, 11), Text = "", LayoutOrder = nextOrder() })
    themed(function() chip.BackgroundColor3 = Theme.Hover end)
    stroke(chip, "Border", 1)
    pad(chip, 3, 0, 3, 0)
    local label = new("TextLabel", { Parent = chip, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "" })
    themed(function() label.TextColor3 = Theme.Text end)
    local function refreshLabel() label.Text = "[" .. keyName(kb.Key) .. "]" end
    refreshLabel()
    Flags[flag] = kb
    function kb:SetKey(k) kb.Key = tostring(k); refreshLabel(); if Library.KeyList then Library.KeyList:Refresh() end end
    Library.SetFlags[flag] = function(v)
        if type(v) == "table" then kb.Key = v.Key or kb.Key; kb.Mode = v.Mode or kb.Mode else kb.Key = tostring(v) end
        refreshLabel()
    end
    if kb.ShowInList and Library.KeyList then
        Library.KeyList:Add({ Name = kb.Name, GetKey = function() return keyName(kb.Key) end })
    end
    local listening = false
    connect(chip.MouseButton1Click, function()
        listening = true; label.Text = "[...]"
    end)
    connect(UIS.InputBegan, function(inp)
        if listening then
            if inp.KeyCode ~= Enum.KeyCode.Unknown then
                kb:SetKey(inp.KeyCode); listening = false
            end
            return
        end
        if inp.KeyCode == Enum.KeyCode.Unknown then return end
        if UIS:GetFocusedTextBox() then return end
        if tostring(inp.KeyCode) ~= kb.Key then return end
        if kb.Mode == "Hold" then
            if kb.Toggle then kb.Toggle:Set(true) end
        elseif kb.Mode == "Toggle" then
            if kb.Toggle then kb.Toggle:Set(not kb.Toggle.Value) end
        elseif kb.Mode == "Always" then
            if kb.Toggle then kb.Toggle:Set(true) end
        end
        safeCall(kb.Callback, true)
    end)
    connect(UIS.InputEnded, function(inp)
        listening = false
        if kb.Mode == "Hold" and tostring(inp.KeyCode) == kb.Key and kb.Toggle then
            kb.Toggle:Set(false)
        end
    end)
    return kb
end

--#region Controls
local function controlRoot(section)
    local root = new("Frame", { Parent = section.Container, Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = nextOrder() })
    list(root, Enum.FillDirection.Vertical, 4)
    return root
end

function Library:Toggle(params)
    params = params or {}
    local t = { Name = params.Name or params.name or "toggle", Flag = params.Flag or params.flag or ("toggle_" .. nextOrder()),
        Default = params.Default or params.default or false, Callback = params.Callback or params.callback or function() end,
        Value = false, Section = self.Section or self }
    t.Root = controlRoot(self)
    local row = new("TextButton", { Parent = t.Root, Size = UDim2.new(1, 0, 0, 15), BackgroundTransparency = 1, Text = "", LayoutOrder = 1 })
    local box = new("Frame", { Parent = row, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.fromOffset(8, 8) })
    stroke(box, "Button Outline", 1)
    local label = new("TextLabel", { Parent = row, Position = UDim2.fromOffset(16, 0), Size = UDim2.new(1, -16, 1, 0),
        BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center, Text = t.Name })
    local sub = new("Frame", { Parent = row, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
        Size = UDim2.new(0, 0, 0, 11), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, ZIndex = 3 })
    list(sub, Enum.FillDirection.Horizontal, 5, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)
    t.Items = { Toggle = t.Root, Button = row, Indicator = box, Text = label }
    local function paint()
        box.BackgroundColor3 = t.Value and Theme["Element Accent"] or Theme.Background
        label.TextColor3 = t.Value and Theme.Text or Theme["Dim Text"]
    end
    themed(paint)
    connect(row.MouseButton1Click, function() t:Set(not t.Value) end)
    function t:Set(v)
        t.Value = v and true or false
        paint()
        Flags[t.Flag] = t.Value
        safeCall(t.Callback, t.Value)
    end
    function t:SetVisibility(v) t.Root.Visible = v and true or false end
    function t:SetText(txt) t.Name = tostring(txt); label.Text = t.Name end
    function t:Colorpicker(data) return attachColorpicker(t, sub, data) end
    function t:Keybind(data)
        data = data or {}; data.Toggle = data.Toggle or t
        return attachKeybind(t, sub, data)
    end
    Library.SetFlags[t.Flag] = function(v) t:Set(v) end
    t:Set(t.Default)
    return setmetatable(t, Library)
end

function Library:Slider(params)
    params = params or {}
    -- Step semantics (fixes the 0.9772372209558107 bug):
    --   Increment/Step given          -> absolute step (0.01, 0.25, 2, ...)
    --   Decimals in (0,1)             -> absolute step (example passes Decimals = 0.01 for a 0.01 step)
    --   Decimals >= 1 or == 0         -> decimal places (0 = integers, 2 = hundredths)
    --   neither                       -> 1 decimal place
    local step, fmtDecimals = nil, 1
    local decParam = params.Decimals
    if decParam == nil then decParam = params.decimals end
    local incParam = params.Increment or params.increment or params.Step or params.step
    local function decimalsForStep(st)
        if not st or st <= 0 then return 1 end
        local d, s = 0, st
        while s < 1 and d < 6 do s *= 10; d += 1 end
        return d
    end
    if incParam ~= nil then
        step = tonumber(incParam)
        fmtDecimals = decimalsForStep(step or 1)
    elseif decParam ~= nil then
        local dv = tonumber(decParam)
        if dv and dv > 0 and dv < 1 then
            step = dv
            fmtDecimals = decimalsForStep(dv)
        else
            fmtDecimals = math.max(0, math.floor(dv or 1))
            step = 10 ^ -fmtDecimals
        end
    end
    local s = { Name = params.Name or params.name or "slider", Flag = params.Flag or params.flag or ("slider_" .. nextOrder()),
        Min = params.Min or params.min or 0, Max = params.Max or params.max or 100,
        Decimals = fmtDecimals, Step = step, Suffix = params.Suffix or params.suffix or "",
        Callback = params.Callback or params.callback or function() end, Value = nil, Section = self.Section or self }
    s.Root = controlRoot(self)
    local head = new("Frame", { Parent = s.Root, Size = UDim2.new(1, 0, 0, 11), BackgroundTransparency = 1, LayoutOrder = 1 })
    local title = new("TextLabel", { Parent = head, Size = UDim2.new(0.7, 0, 1, 0), BackgroundTransparency = 1,
        TextXAlignment = Enum.TextXAlignment.Left, Text = s.Name })
    themed(function() title.TextColor3 = Theme.Text end)
    local value = new("TextLabel", { Parent = head, Position = UDim2.new(0.3, 0, 0, 0), Size = UDim2.new(0.7, 0, 1, 0),
        BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Right })
    themed(function() value.TextColor3 = Theme["Dim Text"] end)
    local barWrap = new("Frame", { Parent = s.Root, Size = UDim2.new(1, 0, 0, 12), BackgroundTransparency = 1, LayoutOrder = 2 })
    local inner
    inner = makeSlider(barWrap, { Min = s.Min, Max = s.Max, Value = params.Default or params.default or s.Min,
        Step = s.Step, FormatDecimals = s.Decimals, OnChange = function(v)
            s.Value = v
            value.Text = string.format("%." .. s.Decimals .. "f", v) .. s.Suffix
            Flags[s.Flag] = v
            safeCall(s.Callback, v)
        end })
    -- makeSlider built its own root at full width of barWrap; value label init:
    s.Value = inner.Value
    value.Text = string.format("%." .. s.Decimals .. "f", s.Value) .. s.Suffix
    Flags[s.Flag] = s.Value
    function s:Set(v) inner.Set(v, true) end
    function s:SetVisibility(v) s.Root.Visible = v and true or false end
    function s:SetText(txt) s.Name = tostring(txt); title.Text = s.Name end
    s.Items = { Slider = s.Root, Text = title, Value = value }
    Library.SetFlags[s.Flag] = function(v) s:Set(v) end
    safeCall(s.Callback, s.Value)
    return setmetatable(s, Library)
end

function Library:Dropdown(params)
    params = params or {}
    local d = { Name = params.Name or params.name or "dropdown", Flag = params.Flag or params.flag or ("dropdown_" .. nextOrder()),
        Options = params.Items or params.items or {}, Default = params.Default or params.default,
        Multi = params.Multi or params.multi or false, Callback = params.Callback or params.callback or function() end,
        Value = nil, IsOpen = false, OptionMap = {}, Section = self.Section or self }
    if d.Multi then d.Value = {} end
    d.Root = controlRoot(self)
    local title = new("TextLabel", { Parent = d.Root, Size = UDim2.new(1, 0, 0, 11), BackgroundTransparency = 1,
        TextXAlignment = Enum.TextXAlignment.Left, Text = d.Name, LayoutOrder = 1 })
    themed(function() title.TextColor3 = Theme.Text end)
    local box = new("TextButton", { Parent = d.Root, Size = UDim2.new(1, 0, 0, 16), Text = "", LayoutOrder = 2 })
    themed(function() box.BackgroundColor3 = Theme.Window end)
    stroke(box, "Border", 1)
    local valueLabel = new("TextLabel", { Parent = box, Position = UDim2.fromOffset(6, 0), Size = UDim2.new(1, -28, 1, 0),
        BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd })
    themed(function() valueLabel.TextColor3 = Theme.Text end)
    local sign = new("TextLabel", { Parent = box, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -2, 0, 0),
        Size = UDim2.new(0, 18, 1, 0), BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Center,
        TextYAlignment = Enum.TextYAlignment.Center, Text = "+" })
    themed(function() sign.TextColor3 = Theme["Dim Text"] end)

    local popup = new("Frame", { Parent = PopupHolder, Visible = false, Size = UDim2.fromOffset(box.AbsoluteSize.X > 0 and box.AbsoluteSize.X or 160, 0),
        AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 55 })
    themed(function() popup.BackgroundColor3 = Theme.Window end)
    stroke(popup, "Border", 1)
    pad(popup, 0, 3, 0, 3)
    list(popup, Enum.FillDirection.Vertical, 1)
    table.insert(Library.Popups, { frame = popup, anchor = box, obj = d })
    d.Items = { Dropdown = d.Root, Text = title, RealDropdown = box, Value = valueLabel, OptionHolder = popup }

    local function valueText()
        if d.Multi then
            return #d.Value > 0 and table.concat(d.Value, ", ") or "..."
        end
        return d.Value or "..."
    end
    local function paintOptions()
        for name, btn in pairs(d.OptionMap) do
            local selected = d.Multi and table.find(d.Value, name) ~= nil or d.Value == name
            btn.TextColor3 = selected and Theme.Accent or Theme["Option Text"]
        end
    end
    themed(paintOptions)
    function d:Set(v)
        if d.Multi then
            if type(v) ~= "table" then return end
            d.Value = {}
            for _, n in ipairs(v) do if d.OptionMap[n] then table.insert(d.Value, n) end end
        else
            if not d.OptionMap[v] then return end
            d.Value = v
        end
        Flags[d.Flag] = d.Value
        valueLabel.Text = valueText()
        paintOptions()
        safeCall(d.Callback, d.Value)
    end
    function d:Add(v)
        v = tostring(v)
        local btn = new("TextButton", { Parent = popup, Size = UDim2.new(1, 0, 0, 17), BackgroundTransparency = 1,
            TextXAlignment = Enum.TextXAlignment.Left, Text = v, LayoutOrder = nextOrder(), ZIndex = 56 })
        pad(btn, 7, 0, 7, 0)
        themed(function() btn.BackgroundColor3 = Theme.Hover end)
        connect(btn.MouseEnter, function() btn.BackgroundTransparency = 0 end)
        connect(btn.MouseLeave, function() btn.BackgroundTransparency = 1 end)
        connect(btn.MouseButton1Click, function()
            if d.Multi then
                local idx = table.find(d.Value, v)
                if idx then table.remove(d.Value, idx) else table.insert(d.Value, v) end
                Flags[d.Flag] = d.Value
                valueLabel.Text = valueText(); paintOptions()
                safeCall(d.Callback, d.Value)
            else
                d:Set(v)
                d:SetOpen(false)
            end
        end)
        d.OptionMap[v] = btn
    end
    function d:SetOpen(open)
        d.IsOpen = open and true or false
        sign.Text = d.IsOpen and "-" or "+"
        popup.Visible = d.IsOpen
        if d.IsOpen then
            popup.Size = UDim2.fromOffset(math.max(box.AbsoluteSize.X, 120), popup.Size.Y.Offset)
            placePopup(popup, box, #d.Options * 18 + 10, 16)
            task.defer(function()
                if d.IsOpen then
                    local h = popup.AbsoluteSize.Y > 0 and popup.AbsoluteSize.Y or (#d.Options * 18 + 10)
                    placePopup(popup, box, h, 16)
                end
            end)
        end
    end
    for _, v in ipairs(d.Options) do d:Add(v) end
    connect(box.MouseButton1Click, function()
        local willOpen = not d.IsOpen
        Library:CloseAll()
        d:SetOpen(willOpen)
    end)
    local def = d.Default
    if d.Multi and type(def) ~= "table" then def = def and { def } or {} end
    if def ~= nil then d:Set(def) end
    function d:SetVisibility(v) d.Root.Visible = v and true or false end
    function d:SetText(txt) d.Name = tostring(txt); title.Text = d.Name end
    function d:Refresh(options)
        for name, btn in pairs(d.OptionMap) do
            d.OptionMap[name] = nil
            if btn then btn:Destroy() end
        end
        d.Options = {}
        for _, v in ipairs(options or {}) do
            v = tostring(v)
            table.insert(d.Options, v)
            d:Add(v)
        end
        if d.Multi then
            local kept = {}
            for _, n in ipairs(d.Value or {}) do
                if d.OptionMap[n] then table.insert(kept, n) end
            end
            d.Value = kept
        elseif not d.OptionMap[d.Value] then
            d.Value = d.Options[1]
        end
        Flags[d.Flag] = d.Value
        valueLabel.Text = valueText()
        paintOptions()
    end
    Library.SetFlags[d.Flag] = function(v) d:Set(v) end
    return setmetatable(d, Library)
end

function Library:Textbox(params)
    params = params or {}
    local t = { Name = params.Name or params.name, Flag = params.Flag or params.flag or ("textbox_" .. nextOrder()),
        Default = params.Default or params.default or "", Placeholder = params.Placeholder or params.placeholder or "",
        Numeric = params.Numeric or params.numeric or false, Finished = params.Finished or params.finished or false,
        Callback = params.Callback or params.callback or function() end, Value = "", Section = self.Section or self }
    t.Root = controlRoot(self)
    if t.Name then
        local title = new("TextLabel", { Parent = t.Root, Size = UDim2.new(1, 0, 0, 11), BackgroundTransparency = 1,
            TextXAlignment = Enum.TextXAlignment.Left, Text = t.Name, LayoutOrder = 1 })
        themed(function() title.TextColor3 = Theme.Text end)
    end
    local box = new("Frame", { Parent = t.Root, Size = UDim2.new(1, 0, 0, 16), LayoutOrder = 2 })
    themed(function() box.BackgroundColor3 = Theme.Window end)
    stroke(box, "Border", 1)
    local input = new("TextBox", { Parent = box, Position = UDim2.fromOffset(6, 0), Size = UDim2.new(1, -12, 1, 0),
        BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left, PlaceholderText = t.Placeholder, Text = "" })
    themed(function() input.TextColor3 = Theme.Text; input.PlaceholderColor3 = Theme["Inactive Text"] end)
    local function fire()
        t.Value = input.Text
        Flags[t.Flag] = t.Value
        safeCall(t.Callback, t.Value)
    end
    function t:Set(v)
        input.Text = tostring(v or "")
        fire()
    end
    connect(input.FocusLost, function(enter)
        if t.Finished and not enter then return end
        fire()
    end)
    connect(input:GetPropertyChangedSignal("Text"), function()
        if t.Numeric then
            local clean = input.Text:gsub("[^%d%.]", "")
            if clean ~= input.Text then input.Text = clean end
        end
        if not t.Finished then fire() end
    end)
    t.Items = { Textbox = t.Root, Input = input }
    Library.SetFlags[t.Flag] = function(v) t:Set(v) end
    if t.Default ~= "" then t:Set(t.Default) else Flags[t.Flag] = "" end
    return setmetatable(t, Library)
end

function Library:Button(params)
    params = params or {}
    local b = { Name = params.Name or params.name or "button", Callback = params.Callback or params.callback or function() end,
        Section = self.Section or self }
    b.Root = controlRoot(self)
    local btn = new("TextButton", { Parent = b.Root, Size = UDim2.new(1, 0, 0, 18), Text = b.Name, LayoutOrder = 1 })
    themed(function() btn.BackgroundColor3 = Theme.Hover end)
    stroke(btn, "Button Outline", 1)
    themed(function() btn.TextColor3 = Theme.Accent end)
    connect(btn.MouseEnter, function() btn.TextColor3 = Theme.Text end)
    connect(btn.MouseLeave, function() btn.TextColor3 = Theme.Accent end)
    connect(btn.MouseButton1Click, function() safeCall(b.Callback) end)
    b.Items = { Button = btn }
    return setmetatable(b, Library)
end

function Library:Label(params)
    params = params or {}
    local l = { Name = params.Name or params.name or "", Section = self.Section or self }
    l.Root = controlRoot(self)
    local row = new("Frame", { Parent = l.Root, Size = UDim2.new(1, 0, 0, 13), BackgroundTransparency = 1, LayoutOrder = 1 })
    local text = new("TextLabel", { Parent = row, Size = UDim2.new(1, -40, 1, 0), BackgroundTransparency = 1,
        TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center, Text = l.Name })
    themed(function() text.TextColor3 = Theme.Text end)
    local sub = new("Frame", { Parent = row, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
        Size = UDim2.new(0, 0, 0, 11), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, ZIndex = 3 })
    list(sub, Enum.FillDirection.Horizontal, 5, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)
    l.Items = { Label = l.Root, Text = text }
    function l:Colorpicker(data) return attachColorpicker(l, sub, data) end
    function l:Keybind(data) return attachKeybind(l, sub, data) end
    function l:SetText(txt) l.Name = tostring(txt); text.Text = l.Name end
    function l:SetVisibility(v) l.Root.Visible = v and true or false end
    return setmetatable(l, Library)
end

-- Curve editor: drag points, click canvas to add, right-click a point to remove.
-- Points are normalized {X=0..1, Y=0..1} (input >1 is auto-scaled from 0..100).
-- obj:GetValue(x01) evaluates the curve (per Mode) — use it to drive real behavior.
function Library:Curve(params)
    params = params or {}
    local c = { Name = params.Name or params.name or "curve", Flag = params.Flag or params.flag or ("curve_" .. nextOrder()),
        Mode = params.Mode or params.mode or "smooth", Callback = params.Callback or params.callback or function() end,
        Value = nil, Section = self.Section or self }
    local H = params.Height or params.height or 120
    local pts = {}
    local function norm(p)
        local x, y = tonumber(p.X) or 0, tonumber(p.Y) or 0
        if math.abs(x) > 1 or math.abs(y) > 1 then x, y = x / 100, y / 100 end
        return { X = math.clamp(x, 0, 1), Y = math.clamp(y, 0, 1) }
    end
    for _, p in ipairs(params.Points or params.points or { { X = 0, Y = 0 }, { X = 0.5, Y = 0.5 }, { X = 1, Y = 1 } }) do
        table.insert(pts, norm(p))
    end
    if #pts < 2 then pts = { { X = 0, Y = 0 }, { X = 1, Y = 1 } } end
    table.sort(pts, function(a, b) return a.X < b.X end)
    c.Root = controlRoot(self)
    if c.Name then
        local title = new("TextLabel", { Parent = c.Root, Size = UDim2.new(1, 0, 0, 11), BackgroundTransparency = 1,
            TextXAlignment = Enum.TextXAlignment.Left, Text = c.Name, LayoutOrder = 1 })
        themed(function() title.TextColor3 = Theme.Text end)
    end
    local canvas = new("TextButton", { Parent = c.Root, Size = UDim2.new(1, 0, 0, H), Text = "", LayoutOrder = 2, ClipsDescendants = true })
    themed(function() canvas.BackgroundColor3 = Theme.Background end)
    stroke(canvas, "Border", 1)
    for i = 1, 4 do
        local gl = new("Frame", { Parent = canvas, Position = UDim2.fromScale(i / 5, 0), Size = UDim2.new(0, 1, 1, 0),
            BackgroundColor3 = Theme.Border, BackgroundTransparency = 0.55, BorderSizePixel = 0 })
        gl.ZIndex = 1
        local gh = new("Frame", { Parent = canvas, Position = UDim2.fromScale(0, i / 5), Size = UDim2.new(1, 0, 0, 1),
            BackgroundColor3 = Theme.Border, BackgroundTransparency = 0.55, BorderSizePixel = 0 })
        gh.ZIndex = 1
    end
    local lineHolder = new("Frame", { Parent = canvas, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 2 })
    local handleHolder = new("Frame", { Parent = canvas, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 3 })
    local function sx() return math.max(canvas.AbsoluteSize.X, 1) end
    local function sy() return math.max(canvas.AbsoluteSize.Y, 1) end
    themed(function()
        for _, ch in ipairs(lineHolder:GetChildren()) do
            if ch:IsA("Frame") then ch.BackgroundColor3 = Theme["Element Accent"] end
        end
    end)
    local function seg(a, b)
        local s = new("Frame", { Parent = lineHolder, BorderSizePixel = 0, ZIndex = 2, BackgroundColor3 = Theme["Element Accent"] })
        local ax, ay = a.X * sx(), (1 - a.Y) * sy()
        local bx, by = b.X * sx(), (1 - b.Y) * sy()
        local dx, dy = bx - ax, by - ay
        s.Size = UDim2.fromOffset(math.max(1, math.sqrt(dx * dx + dy * dy)), 1)
        s.AnchorPoint = Vector2.new(0.5, 0.5)
        s.Position = UDim2.fromOffset((ax + bx) / 2, (ay + by) / 2)
        s.Rotation = math.deg(math.atan2(dy, dx))
    end
    local function sampleY(i, t)
        local p0 = pts[math.max(1, i - 1)]
        local p1, p2 = pts[i], pts[i + 1]
        local p3 = pts[math.min(#pts, i + 2)]
        local function cr(a, b, cc, d)
            return 0.5 * ((2 * b) + (-a + cc) * t + (2 * a - 5 * b + 4 * cc - d) * t * t + (-a + 3 * b - 3 * cc + d) * t * t * t)
        end
        return math.clamp(cr(p0.Y, p1.Y, p2.Y, p3.Y), 0, 1)
    end
    function c:GetValue(x)
        x = math.clamp(tonumber(x) or 0, 0, 1)
        table.sort(pts, function(a, b) return a.X < b.X end)
        if x <= pts[1].X then return pts[1].Y end
        if x >= pts[#pts].X then return pts[#pts].Y end
        for i = 1, #pts - 1 do
            local a, b = pts[i], pts[i + 1]
            if x >= a.X and x <= b.X then
                if c.Mode == "step" then return a.Y end
                local t = (b.X - a.X) > 0 and (x - a.X) / (b.X - a.X) or 0
                if c.Mode == "smooth" and #pts >= 3 then return sampleY(i, t) end
                return a.Y + (b.Y - a.Y) * t
            end
        end
        return pts[#pts].Y
    end
    local function notify()
        local copy = {}
        for i, p in ipairs(pts) do copy[i] = { X = p.X, Y = p.Y } end
        c.Value = copy
        Flags[c.Flag] = copy
        safeCall(c.Callback, copy, c)
    end
    local function redraw()
        for _, ch in ipairs(lineHolder:GetChildren()) do ch:Destroy() end
        for _, ch in ipairs(handleHolder:GetChildren()) do ch:Destroy() end
        table.sort(pts, function(a, b) return a.X < b.X end)
        if c.Mode == "step" then
            for i = 1, #pts - 1 do
                seg(pts[i], { X = pts[i + 1].X, Y = pts[i].Y })
                seg({ X = pts[i + 1].X, Y = pts[i].Y }, pts[i + 1])
            end
        elseif c.Mode == "smooth" and #pts >= 3 then
            local prev
            for i = 1, #pts - 1 do
                for st = 0, 16 do
                    local t = st / 16
                    local x = pts[i].X + (pts[i + 1].X - pts[i].X) * t
                    local pt = { X = x, Y = sampleY(i, t) }
                    if prev then seg(prev, pt) end
                    prev = pt
                end
            end
        else
            for i = 1, #pts - 1 do seg(pts[i], pts[i + 1]) end
        end
        for idx, p in ipairs(pts) do
            local h = new("TextButton", { Parent = handleHolder, Size = UDim2.fromOffset(16, 16), Text = "", ZIndex = 4,
                Position = UDim2.fromOffset(p.X * sx() - 8, (1 - p.Y) * sy() - 8) })
            local dot = new("Frame", { Parent = h, Size = UDim2.fromOffset(7, 7), AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5), ZIndex = 5, BackgroundColor3 = Theme.Text })
            local function toXY(inp)
                local rel = canvas.AbsolutePosition
                return math.clamp((inp.Position.X - rel.X) / sx(), 0, 1), math.clamp(1 - (inp.Position.Y - rel.Y) / sy(), 0, 1)
            end
            -- raw Connect (not library connect()): handles are recreated every redraw
            h.InputBegan:Connect(function(inp)
                if inp.UserInputType == Enum.UserInputType.MouseButton2 then
                    if #pts > 2 then
                        table.remove(pts, idx)
                        redraw(); notify()
                    end
                    return
                end
                if not isDown(inp) then return end
                holdScroll(true)
                local moveConn, endConn
                moveConn = UIS.InputChanged:Connect(function(inp2)
                    if isMove(inp2) then
                        p.X, p.Y = toXY(inp2)
                        h.Position = UDim2.fromOffset(p.X * sx() - 8, (1 - p.Y) * sy() - 8)
                        redraw()
                    end
                end)
                endConn = UIS.InputEnded:Connect(function(inp3)
                    if isDown(inp3) then
                        if moveConn then moveConn:Disconnect() end
                        if endConn then endConn:Disconnect() end
                        holdScroll(false)
                        notify()
                    end
                end)
            end)
        end
    end
    connect(canvas.InputBegan, function(inp)
        if not isDown(inp) then return end
        local rel = canvas.AbsolutePosition
        table.insert(pts, {
            X = math.clamp((inp.Position.X - rel.X) / sx(), 0, 1),
            Y = math.clamp(1 - (inp.Position.Y - rel.Y) / sy(), 0, 1),
        })
        redraw(); notify()
    end)
    connect(canvas:GetPropertyChangedSignal("AbsoluteSize"), function() redraw() end)
    function c:GetPoints()
        local copy = {}
        for i, p in ipairs(pts) do copy[i] = { X = p.X, Y = p.Y } end
        return copy
    end
    function c:SetPoints(newPts)
        pts = {}
        for _, p in ipairs(newPts or {}) do table.insert(pts, norm(p)) end
        if #pts < 2 then pts = { { X = 0, Y = 0 }, { X = 1, Y = 1 } } end
        redraw(); notify()
    end
    function c:SetMode(m) c.Mode = m; redraw(); notify() end
    function c:Redraw() redraw() end
    function c:SetVisibility(v) c.Root.Visible = v and true or false end
    c.Items = { Curve = c.Root, Canvas = canvas }
    Library.SetFlags[c.Flag] = function(v) if type(v) == "table" then c:SetPoints(v) end end
    task.defer(function() redraw(); notify() end)
    return setmetatable(c, Library)
end

function Library:Divider()
    local d = new("Frame", { Parent = self.Container, Size = UDim2.new(1, 0, 0, 1), LayoutOrder = nextOrder() })
    themed(function() d.BackgroundColor3 = Theme.Border end)
    return setmetatable({ Root = d, Items = { Divider = d } }, Library)
end

--#region Window / Page / Section
function Library:Window(params)
    params = params or {}
    local win = {
        Name = params.Name or params.name or "chateau.haxx",
        Rank = params.Rank or params.rank,
        Size = params.Size or params.size or UDim2.fromOffset(760, 620),
        Sidebar = params.Sidebar or params.sidebar or false,
        AutoFit = params.AutoFit ~= false,
        Pages = {}, Current = nil, IsOpen = true,
    }
    win.BaseSize = win.Size
    win.Window = win
    local plain = win.Name:gsub("<[^>]->", "")
    Library.Name = plain:match("^%s*(.-)%s*|") or plain

    local main = new("Frame", { Parent = Holder, AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5), Size = win.Size })
    themed(function() main.BackgroundColor3 = Theme.Background end)
    stroke(main, "Border", 1)
    pad(main, 6, 6, 6, 6)
    win.Main = main

    local titleBar = new("TextButton", { Parent = main, Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, Text = "", ZIndex = 5 })
    local title = new("TextLabel", { Parent = titleBar, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
        TextXAlignment = Enum.TextXAlignment.Left, Text = win.Name, ZIndex = 6 })
    themed(function() title.TextColor3 = Theme.Text end)
    draggable(titleBar, main)
    connect(titleBar.InputBegan, function(inp) if isDown(inp) then Library:CloseAll() end end)

    local content = new("Frame", { Parent = main, Position = UDim2.fromOffset(0, 22), Size = UDim2.new(1, 0, 1, -48) })
    themed(function() content.BackgroundColor3 = Theme.Background end)
    stroke(content, "Outline", 1)

    local tabBar, pagesHolder
    if win.Sidebar then
        tabBar = new("Frame", { Parent = content, Position = UDim2.fromOffset(1, 1), Size = UDim2.new(0, 92, 1, -2) })
        themed(function() tabBar.BackgroundColor3 = Theme.Background end)
        stroke(tabBar, "Outline", 1)
        local tl = list(tabBar, Enum.FillDirection.Vertical, 1)
        tl.HorizontalFlex = Enum.UIFlexAlignment.Fill
        pagesHolder = new("Frame", { Parent = content, Position = UDim2.fromOffset(96, 1), Size = UDim2.new(1, -97, 1, -2),
            BackgroundTransparency = 1 })
    else
        tabBar = new("Frame", { Parent = content, Position = UDim2.fromOffset(1, 1), Size = UDim2.new(1, -2, 0, 18) })
        themed(function() tabBar.BackgroundColor3 = Theme.Background end)
        stroke(tabBar, "Outline", 1)
        local tl = list(tabBar, Enum.FillDirection.Horizontal, 1)
        tl.VerticalFlex = Enum.UIFlexAlignment.Fill
        pagesHolder = new("Frame", { Parent = content, Position = UDim2.fromOffset(1, 21), Size = UDim2.new(1, -2, 1, -22),
            BackgroundTransparency = 1 })
    end

    local bottom = new("Frame", { Parent = main, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0),
        Size = UDim2.new(1, 0, 0, 22) })
    themed(function() bottom.BackgroundColor3 = Theme.Background end)
    stroke(bottom, "Outline", 1)
    local bt = new("TextLabel", { Parent = bottom, Size = UDim2.new(0.6, 0, 1, 0), BackgroundTransparency = 1,
        TextXAlignment = Enum.TextXAlignment.Left, Text = win.Name })
    themed(function() bt.TextColor3 = Theme["Dim Text"] end)
    pad(bottom, 8, 0, 8, 0)
    local user = new("TextLabel", { Parent = bottom, Position = UDim2.new(0.6, 0, 0, 0), Size = UDim2.new(0.4, 0, 1, 0),
        BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Right })
    themed(function()
        user.Text = "@" .. LocalPlayer.Name .. (win.Rank and string.format(' <font color="%s">[%s]</font>', rich(Theme["Element Accent"]), win.Rank) or "")
    end)

    win.Items = { MainFrame = main, Title = title, Content = pagesHolder, Pages = tabBar, BottomBar = bottom }
    win.TabBar, win.PagesHolder = tabBar, pagesHolder

    function win:SetOpen(open)
        win.IsOpen = open and true or false
        Library.MenuOpen = win.IsOpen
        main.Visible = win.IsOpen
        if Library.WatermarkObject then Library.WatermarkObject.Frame.Visible = win.IsOpen and Library._wmForced ~= false end
        if Library.KeyList then Library.KeyList.Frame.Visible = win.IsOpen and Library._keylistOn ~= false end
        if Library.ConfigWindow then Library.ConfigWindow.Frame.Visible = win.IsOpen and Library._cfgwinOn ~= false end
        if not win.IsOpen then Library:CloseAll() end
    end
    function win:Center()
        main.AnchorPoint = Vector2.new(0.5, 0.5)
        main.Position = UDim2.fromScale(0.5, 0.5)
    end
    function win:SetText(t) win.Name = tostring(t); title.Text = win.Name; bt.Text = win.Name end

    connect(UIS.InputBegan, function(inp)
        if UIS:GetFocusedTextBox() then return end
        if tostring(inp.KeyCode) == Library.MenuKeybind or tostring(inp.UserInputType) == Library.MenuKeybind then
            win:SetOpen(not win.IsOpen)
        end
    end)

    -- mobile menu reopen button (no keyboard needed), always visible top-right
    local screen0, inset0 = Library:GetScreenSize()
    local menuBtn = new("TextButton", { Parent = Holder, AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -10, 0, inset0.Y + 8), Size = UDim2.fromOffset(52, 24), Text = "menu", ZIndex = 90 })
    themed(function() menuBtn.BackgroundColor3 = Theme.Window end)
    stroke(menuBtn, "Border", 1)
    themed(function() menuBtn.TextColor3 = Theme.Text end)
    connect(menuBtn.MouseButton1Click, function() win:SetOpen(not win.IsOpen) end)
    win.MenuButton = menuBtn
    table.insert(Library.Floating, menuBtn)

    Library.WindowObject = win
    if win.AutoFit then
        Library:FitToScreen(win)
        local cam = workspace.CurrentCamera
        if cam then
            connect(cam:GetPropertyChangedSignal("ViewportSize"), function()
                task.defer(function() Library:FitToScreen(win) end)
            end)
        end
    end
    -- AutoHeight (default on, Window({AutoHeight=false}) to disable): shrink/grow the
    -- window to the current page's tallest column so sparse tabs have no blank side.
    win.AutoHeight = params.AutoHeight ~= false and params.autoHeight ~= false
    function win:UpdateHeight()
        local page = win.Current
        if not page then return end
        local maxH = 0
        for _, col in ipairs(page.Columns or {}) do
            local s = col.Scroll
            if s then maxH = math.max(maxH, s.AbsoluteCanvasSize.Y) end
        end
        if maxH <= 0 then return end
        local screen = Library:GetScreenSize()
        local overhead = win.Sidebar and 58 or 80
        local need = math.clamp(maxH + overhead, 220, math.max(220, screen.Y - 16))
        local cur = win.Main.Size
        if math.abs(cur.Y.Offset - need) > 2 then
            win.Main.Size = UDim2.new(cur.X.Scale, cur.X.Offset, 0, need)
        end
    end
    if win.AutoHeight then
        spawn(function()
            while not Library.Unloaded do
                if win.IsOpen then pcall(function() win:UpdateHeight() end) end
                task.wait(0.25)
            end
        end)
    end
    return setmetatable(win, Library)
end

function Library:Page(params)
    params = params or {}
    local win = self.Window or self
    local page = { Name = params.Name or params.name or "page", Window = win,
        ColumnCount = params.Columns or params.columns or 2, Columns = {}, ColumnsData = {} }
    page.Page = page

    local tab = new("TextButton", { Parent = win.TabBar, Text = page.Name, LayoutOrder = #win.Pages + 1,
        Size = win.Sidebar and UDim2.new(1, 0, 0, 20) or UDim2.new(0, 0, 1, 0),
        AutomaticSize = win.Sidebar and Enum.AutomaticSize.None or Enum.AutomaticSize.X,
        TextXAlignment = win.Sidebar and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center })
    if win.Sidebar then pad(tab, 8, 0, 8, 0) else pad(tab, 8, 0, 8, 0) end
    stroke(tab, "Outline", 1, 1)
    local function paint()
        local active = win.Current == page
        tab.TextColor3 = active and Theme["Element Accent"] or Theme["Inactive Text"]
        tab.BackgroundColor3 = Theme.Window
        tab.BackgroundTransparency = active and 0 or 1
    end
    themed(paint)
    page.Tab = tab

    local holder = new("Frame", { Parent = win.PagesHolder, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false })
    page.Holder = holder

    for i = 1, page.ColumnCount do
        local scroll = new("ScrollingFrame", { Parent = holder, BackgroundTransparency = 1,
            Position = UDim2.new((i - 1) / page.ColumnCount, 0, 0, 0), Size = UDim2.new(1 / page.ColumnCount, 0, 1, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y,
            ScrollBarThickness = 3, Active = true })
        themed(function() scroll.ScrollBarImageColor3 = Theme["Element Accent"] end)
        connect(scroll:GetPropertyChangedSignal("CanvasPosition"), function() Library:CloseAll() end)
        pad(scroll, 5, 5, 5, 8)
        list(scroll, Enum.FillDirection.Vertical, 6)
        local colData = { Scroll = scroll, Holder = holder, Page = page, Index = i }
        page.Columns[i] = colData
        page.ColumnsData[i] = scroll
        -- drag anywhere in the column to scroll (touch drags starting on buttons otherwise never scroll)
        local dragging, lastY = false, 0
        connect(UIS.InputBegan, function(inp)
            if Library.HoldScroll then return end
            if not isDown(inp) or not holder.Visible then return end
            local pos, size = scroll.AbsolutePosition, scroll.AbsoluteSize
            local p = inp.Position
            if p.X >= pos.X and p.X <= pos.X + size.X and p.Y >= pos.Y and p.Y <= pos.Y + size.Y then
                dragging = true; lastY = p.Y
            end
        end)
        connect(UIS.InputChanged, function(inp)
            if not dragging then return end
            if Library.HoldScroll then dragging = false; return end
            if not isMove(inp) then return end
            local dy = inp.Position.Y - lastY
            lastY = inp.Position.Y
            local maxY = math.max(0, scroll.AbsoluteCanvasSize.Y - scroll.AbsoluteSize.Y)
            scroll.CanvasPosition = Vector2.new(scroll.CanvasPosition.X, math.clamp(scroll.CanvasPosition.Y - dy, 0, maxY))
        end)
        connect(UIS.InputEnded, function(inp) if isDown(inp) then dragging = false end end)
    end

    page.Items = { Page = holder, Text = tab,
        LeftColumn = page.Columns[1] and page.Columns[1].Scroll,
        RightColumn = page.Columns[2] and page.Columns[2].Scroll }

    function page:Turn()
        if win.Current == page then return end
        Library:CloseAll()
        win.Current = page
        for _, p in ipairs(win.Pages) do
            p.Holder.Visible = (p == page)
            if p.Paint then p.Paint() end
        end
        paint()
    end
    page.Paint = paint
    connect(tab.MouseButton1Click, function() page:Turn() end)
    table.insert(win.Pages, page)
    if #win.Pages == 1 then page:Turn() end
    return setmetatable(page, Library)
end

function Library:Section(params)
    params = params or {}
    local page = self.Page or self
    local side = params.Side or params.side or 1
    if type(side) == "string" then side = side:lower() == "right" and 2 or 1 end
    side = math.clamp(side, 1, math.max(1, #page.Columns))
    local home = page.Columns[side]
    local section = { Name = params.Name or params.name or "section", Side = side, Page = page, Column = home,
        Window = page.Window, Hidden = false }
    section.Section = section

    local frame = new("Frame", { Parent = home.Scroll, Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = nextOrder() })
    themed(function() frame.BackgroundColor3 = Theme.Window end)
    stroke(frame, "Border", 1)
    -- header row: section name (click = main body) + sub-tab buttons next to it
    local header = new("Frame", { Parent = frame, Position = UDim2.fromOffset(9, 5), Size = UDim2.new(1, -18, 0, 14),
        BackgroundTransparency = 1 })
    list(header, Enum.FillDirection.Horizontal, 8, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)
    local title = new("TextButton", { Parent = header, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 1, 0),
        BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left, Text = section.Name, AutoButtonColor = false })
    local bodyHolder = new("Frame", { Parent = frame, Position = UDim2.fromOffset(9, 22), Size = UDim2.new(1, -18, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 })
    -- main body (controls added directly to the section land here)
    local body = new("Frame", { Parent = bodyHolder, Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 })
    pad(body, 0, 0, 0, 8)
    list(body, Enum.FillDirection.Vertical, 5)
    section.Frame, section.Container = frame, body
    section.Items = { Section = frame, Content = bodyHolder, Text = title }
    section.Subs = {}
    section.ActiveSub = nil
    local function paintHeader()
        title.TextColor3 = (section.ActiveSub == nil) and Theme["Element Accent"] or Theme["Dim Text"]
        for name, sub in pairs(section.Subs) do
            sub.Button.TextColor3 = (section.ActiveSub == name) and Theme["Element Accent"] or Theme["Dim Text"]
        end
    end
    themed(paintHeader)
    function section:SetSubTab(name)
        if name ~= nil and not section.Subs[name] then return end
        section.ActiveSub = name
        body.Visible = (name == nil)
        for n, sub in pairs(section.Subs) do sub.Body.Visible = (n == name) end
        -- direct section controls follow the visible body
        section.Container = (name == nil) and body or section.Subs[name].Body
        paintHeader()
    end
    function section:AddSubTab(name)
        name = tostring(name)
        if section.Subs[name] then return section.Subs[name] end
        local subBody = new("Frame", { Parent = bodyHolder, Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Visible = false })
        pad(subBody, 0, 0, 0, 8)
        list(subBody, Enum.FillDirection.Vertical, 5)
        local btn = new("TextButton", { Parent = header, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 1, 0),
            BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left, Text = name, AutoButtonColor = false })
        local sub = { Name = name, Section = section, Container = subBody, Body = subBody, Button = btn,
            Page = page, Window = page.Window }
        setmetatable(sub, Library)
        section.Subs[name] = sub
        connect(btn.MouseButton1Click, function() section:SetSubTab(name) end)
        paintHeader()
        return sub
    end
    -- get-or-create a sub-tab body to parent controls on
    function section:SubTab(name) return section:AddSubTab(name) end
    function section:Sub(name) return section:AddSubTab(name) end
    connect(title.MouseButton1Click, function() section:SetSubTab(nil) end)
    function section:SetText(t) section.Name = tostring(t); title.Text = section.Name end
    function section:SetVisibility(v) section.Hidden = not v; frame.Visible = v and true or false end
    -- sub-tabs declared up front, e.g. Section({Name="chams", SubTabs={"highlight","shader"}})
    for _, n in ipairs(params.SubTabs or params.subtabs or params.Subs or {}) do section:AddSubTab(n) end
    return setmetatable(section, Library)
end

--#region Config window + InitWindow (settings page)
local function buildConfigWindow(win)
    local frame = new("Frame", { Parent = Holder, Size = UDim2.fromOffset(240, 260),
        Position = UDim2.new(0.5, 300, 0.5, -130), ZIndex = 45 })
    themed(function() frame.BackgroundColor3 = Theme.Window end)
    stroke(frame, "Border", 1)
    table.insert(Library.Floating, frame)
    local title = new("TextButton", { Parent = frame, Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, Text = "", ZIndex = 46 })
    pad(title, 7, 0, 7, 0)
    local tl = new("TextLabel", { Parent = title, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
        TextXAlignment = Enum.TextXAlignment.Left, Text = "Config", ZIndex = 47 })
    themed(function() tl.TextColor3 = Theme.Text end)
    draggable(title, frame)
    local listFrame = new("ScrollingFrame", { Parent = frame, Position = UDim2.fromOffset(7, 24), Size = UDim2.new(1, -14, 0, 140),
        AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3, ZIndex = 46 })
    themed(function() listFrame.BackgroundColor3 = Theme.Background; listFrame.ScrollBarImageColor3 = Theme["Element Accent"] end)
    stroke(listFrame, "Outline", 1)
    pad(listFrame, 4, 4, 4, 4)
    list(listFrame, Enum.FillDirection.Vertical, 3)
    local nameBox = new("TextBox", { Parent = frame, Position = UDim2.fromOffset(7, 170), Size = UDim2.new(1, -14, 0, 20),
        PlaceholderText = "config name...", Text = "", ZIndex = 46 })
    themed(function() nameBox.BackgroundColor3 = Theme.Background; nameBox.TextColor3 = Theme.Text; nameBox.PlaceholderColor3 = Theme["Inactive Text"] end)
    stroke(nameBox, "Button Outline", 1)
    pad(nameBox, 6, 0, 6, 0)
    local function smallBtn(text, x, y, w, fn)
        local b = new("TextButton", { Parent = frame, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, 20),
            Text = text, ZIndex = 46 })
        themed(function() b.BackgroundColor3 = Theme.Hover; b.TextColor3 = Theme.Accent end)
        stroke(b, "Button Outline", 1)
        connect(b.MouseButton1Click, fn)
        return b
    end
    local cw = { Frame = frame, Selected = nil }
    local function refresh()
        for _, c in ipairs(listFrame:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
        for _, name in ipairs(Library:GetConfigsList()) do
            local b = new("TextButton", { Parent = listFrame, Size = UDim2.new(1, 0, 0, 18), Text = name, ZIndex = 47,
                LayoutOrder = nextOrder() })
            themed(function()
                b.BackgroundColor3 = Theme.Background
                b.TextColor3 = (cw.Selected == name) and Theme.Text or Theme["Dim Text"]
            end)
            connect(b.MouseButton1Click, function() cw.Selected = name; nameBox.Text = name; refresh() end)
        end
    end
    local function save(name)
        if not name or name == "" then return end
        pcall(function()
            if not isfolder(ConfigsFolder) then makefolder(ConfigsFolder) end
            writefile(configPath(name), Library:GetConfig())
        end)
        Library.LoadedConfigName = name .. ".cfg"
        refresh()
        Library:Notification({ Name = "config saved: " .. name, Time = 2 })
    end
    local function load(name)
        if not name then return end
        local ok, data = pcall(readfile, configPath(name))
        if ok and data then
            Library:LoadConfig(data)
            Library.LoadedConfigName = name .. ".cfg"
            Library:Notification({ Name = "config loaded: " .. name, Time = 2 })
        end
    end
    local function del(name)
        if not name then return end
        pcall(delfile, configPath(name))
        if cw.Selected == name then cw.Selected = nil end
        refresh()
    end
    smallBtn("Save Config", 7, 196, 112, function() save(nameBox.Text ~= "" and nameBox.Text or cw.Selected) end)
    smallBtn("Delete Config", 121, 196, 112, function() del(nameBox.Text ~= "" and nameBox.Text or cw.Selected) end)
    smallBtn("Load Config", 7, 222, 226, function() load(nameBox.Text ~= "" and nameBox.Text or cw.Selected) end)
    function cw:SetVisibility(v) frame.Visible = v and true or false end
    function cw:Refresh() refresh() end
    refresh()
    return cw
end

function Library:InitWindow(winArg)
    local win = winArg
    if not (type(win) == "table" and win.Main) then win = Library.WindowObject end
    if not win then warn("[chateau.haxx] InitWindow: no window"); return end
    Library.ConfigWindow = buildConfigWindow(win)
    Library._cfgwinOn = true
    local settings = win:Page({ Name = "settings", Columns = 2 })
    local menu = settings:Section({ Name = "menu", Side = 1 })
    local bindLabel = menu:Label({ Name = "menu bind" })
    bindLabel:Keybind({ Flag = "ui_menubind", Default = Enum.KeyCode.RightShift, Mode = "Toggle", ShowInList = false,
        Callback = function() end })
    -- menu key follows the picker via flag polling in the listener below (cheap, runs on keypress only)
    connect(UIS.InputBegan, function(inp)
        local kb = Flags["ui_menubind"]
        if type(kb) == "table" and kb.Key and tostring(inp.KeyCode) == kb.Key and not UIS:GetFocusedTextBox() then
            Library.MenuKeybind = kb.Key
        end
    end)
    menu:Toggle({ Name = "config window", Flag = "ui_cfgwindow", Default = true,
        Callback = function(v) Library._cfgwinOn = v; if Library.ConfigWindow then Library.ConfigWindow:SetVisibility(v and win.IsOpen) end end })
    menu:Toggle({ Name = "watermark", Flag = "ui_watermark", Default = true,
        Callback = function(v) Library._wmForced = v; if Library.WatermarkObject then Library.WatermarkObject:SetVisibility(v and win.IsOpen) end end })
    menu:Toggle({ Name = "keybind list", Flag = "ui_keylist", Default = true,
        Callback = function(v) Library._keylistOn = v; if Library.KeyList then Library.KeyList:SetVisibility(v and win.IsOpen) end end })
    menu:Button({ Name = "unload", Callback = function() Library:Exit() end })
    -- window section: fills column 1 under the menu section
    local winSec = settings:Section({ Name = "window", Side = 1 })
    winSec:Slider({ Name = "ui scale", Flag = "ui_scale", Min = 70, Max = 130, Default = 100, Decimals = 0, Suffix = "%",
        Callback = function(v)
            win.ScaleFactor = v / 100
            local cur = win.Main.Size
            win.Main.Size = UDim2.new(cur.X.Scale, win.BaseSize.X.Offset * win.ScaleFactor, cur.Y.Scale, cur.Y.Offset)
            task.defer(function() if win.UpdateHeight then win:UpdateHeight() end end)
        end })
    winSec:Toggle({ Name = "auto-fit height", Flag = "ui_autoheight", Default = true,
        Callback = function(v) win.AutoHeight = v end })
    local themeSec = settings:Section({ Name = "theme", Side = 2 })
    local function applyAccent(c)
        Library:ChangeTheme("Accent", c)
        Library:ChangeTheme("Element Accent", c:Lerp(Color3.fromRGB(255, 255, 255), 0.18))
    end
    local function applyBackground(c)
        Library:ChangeTheme("Background", c)
        Library:ChangeTheme("Window", c:Lerp(Color3.fromRGB(255, 255, 255), 0.05))
    end
    themeSec:Label({ Name = "accent" }):Colorpicker({ Flag = "ui_accent", Default = Theme.Accent,
        Callback = function(c) applyAccent(c) end })
    themeSec:Label({ Name = "background" }):Colorpicker({ Flag = "ui_background", Default = Theme.Background,
        Callback = function(c) applyBackground(c) end })
    themeSec:Label({ Name = "text" }):Colorpicker({ Flag = "ui_textcolor", Default = Theme.Text,
        Callback = function(c) Library:ChangeTheme("Text", c) end })
    themeSec:Button({ Name = "reset theme", Callback = function()
        applyAccent(Color3.fromRGB(125, 140, 87))
        applyBackground(Color3.fromRGB(22, 22, 22))
        Library:ChangeTheme("Text", Color3.fromRGB(201, 201, 201))
    end })
    -- config section in-page (fills column 2 under theme; floating window still exists)
    local cfgSec = settings:Section({ Name = "config", Side = 2 })
    local cfgName = ""
    cfgSec:Textbox({ Name = "config name", Flag = "ui_cfgname", Placeholder = "config name...", Finished = true,
        Callback = function(v) cfgName = tostring(v or "") end })
    local cfgDropdown = cfgSec:Dropdown({ Name = "saved configs", Flag = "ui_cfgsaved",
        Items = Library:GetConfigsList(), Default = Library:GetConfigsList()[1] })
    local function refreshCfgDropdown()
        local list = Library:GetConfigsList()
        cfgDropdown:Refresh(list)
        if list[1] then cfgDropdown:Set(list[1]) end
    end
    cfgSec:Button({ Name = "save config", Callback = function()
        local name = cfgName ~= "" and cfgName or Flags["ui_cfgsaved"]
        if not name or name == "" then return end
        pcall(function()
            if not isfolder(ConfigsFolder) then makefolder(ConfigsFolder) end
            writefile(configPath(name), Library:GetConfig())
        end)
        Library.LoadedConfigName = name .. ".cfg"
        refreshCfgDropdown()
        if cfgDropdown then cfgDropdown:Set(name) end
        if Library.ConfigWindow then Library.ConfigWindow:Refresh() end
        Library:Notification({ Name = "config saved: " .. name, Time = 2 })
    end })
    cfgSec:Button({ Name = "load config", Callback = function()
        local name = Flags["ui_cfgsaved"]
        if not name or name == "" then return end
        local ok, data = pcall(readfile, configPath(name))
        if ok and data then
            Library:LoadConfig(data)
            Library.LoadedConfigName = name .. ".cfg"
            Library:Notification({ Name = "config loaded: " .. name, Time = 2 })
        end
    end })
    cfgSec:Button({ Name = "delete config", Callback = function()
        local name = Flags["ui_cfgsaved"]
        if not name or name == "" then return end
        pcall(delfile, configPath(name))
        refreshCfgDropdown()
        if Library.ConfigWindow then Library.ConfigWindow:Refresh() end
        Library:Notification({ Name = "config deleted: " .. name, Time = 2 })
    end })
    return win
end

getgenv().ChateauLibrary = Library
return Library
