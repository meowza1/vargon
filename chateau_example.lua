-- chateau.haxx — rebuilt to match reference.png layout/content
-- Library: vargon/library.lua (VergilUi) | Font: TahomaBold (Library.FontUrl, weight 700)
-- Deviations forced by library: top tabs (image: sidebar), 2 columns (image: 3 + detached preview col).
-- Preview + curve graph + keybind list + watermark are detached windows, as in the image.

-- pair file: vargon/chateau_library.lua (theme + TahomaBold baked in, no ChangeTheme needed)
local LIB_URL = "https://raw.githubusercontent.com/meowza1/vargon/main/chateau_library.lua"
local Library
if readfile and isfile and isfile("chateau_library.lua") then
    Library = loadstring(readfile("chateau_library.lua"))()
else
    Library = loadstring(game:HttpGet(LIB_URL))()
end

-- AutoFit (default true): library clamps this to the real screen at launch + on resize/rotate.
-- No guessed px values: it reads CurrentCamera.ViewportSize minus GuiService inset at runtime.
local Window = Library:Window({ Name = "chateau.haxx", Rank = "user", Size = UDim2.fromOffset(760, 620), Sidebar = true })
Library.WatermarkObject = Window:Watermark({ Name = "chateau.haxx" })
Library.KeyList = Window:KeybindList({ Name = "keybinds" })

local Visuals  = Window:Page({ Name = "visuals", Columns = 3 })
local Misc     = Window:Page({ Name = "misc" })
-- settings page is auto-built by Library:InitWindow() below

-- ══ visuals / left: esp ══
local ESP = Visuals:Section({ Name = "esp", Side = 1 })
ESP:Toggle({ Name = "enabled", Flag = "ch_esp_on", Default = true })
    :Keybind({ Flag = "ch_esp_key", Default = Enum.KeyCode.E, Mode = "Toggle", ShowInList = true })
ESP:Toggle({ Name = "team check", Flag = "ch_teamcheck", Default = true })
ESP:Slider({ Name = "max distance", Flag = "ch_maxdist", Min = 0, Max = 5000, Default = 1000, Decimals = 0, Suffix = " studs" })
ESP:Slider({ Name = "min distance", Flag = "ch_mindist", Min = 0, Max = 1000, Default = 0, Decimals = 0, Suffix = " studs" })
ESP:Toggle({ Name = "hide dead players", Flag = "ch_hidedead", Default = true })
ESP:Toggle({ Name = "hide while dead", Flag = "ch_hidewhiledead", Default = false })

local Boxes = Visuals:Section({ Name = "boxes", Side = 1 })
Boxes:Toggle({ Name = "box", Flag = "ch_box", Default = false })
    :Colorpicker({ Flag = "ch_boxcolor", Default = Color3.fromRGB(255, 255, 255) })

local Skel = Visuals:Section({ Name = "skeleton tracers", Side = 1 })
Skel:Toggle({ Name = "skeleton", Flag = "ch_skeleton", Default = false })
    :Colorpicker({ Flag = "ch_skelcolor", Default = Color3.fromRGB(255, 255, 255) })

local Chams = Visuals:Section({ Name = "chams highlight", Side = 1 })
Chams:Toggle({ Name = "ptsmchams", Flag = "ch_chams", Default = true })
    :Colorpicker({ Flag = "ch_chamscolor", Default = Color3.fromRGB(96, 160, 255) })
Chams:Dropdown({ Name = "effect", Flag = "ch_chamseffect", Items = { "warp", "pulse", "wave", "glow" }, Default = "warp" })
Chams:Label({ Name = "effect colours" }):Colorpicker({ Flag = "ch_chamsc1", Default = Color3.fromRGB(120, 132, 60) })
Chams:Label({ Name = "" }):Colorpicker({ Flag = "ch_chamsc2", Default = Color3.fromRGB(120, 132, 60) })
Chams:Slider({ Name = "glow", Flag = "ch_glow", Min = 0, Max = 20, Default = 6, Decimals = 0, Suffix = "px" })
Chams:Slider({ Name = "speed", Flag = "ch_chamsspeed", Min = 0.1, Max = 5, Default = 1, Decimals = 0.01, Suffix = "x" })
Chams:Slider({ Name = "transparency", Flag = "ch_chamstrans", Min = 0, Max = 100, Default = 0, Decimals = 0, Suffix = "%" })
Chams:Toggle({ Name = "through walls", Flag = "ch_throughwalls", Default = true })

local Perf = Visuals:Section({ Name = "performance", Side = 1 })
Perf:Toggle({ Name = "optimized", Flag = "ch_optimized", Default = false })

-- ══ visuals / right: info ══
local Info = Visuals:Section({ Name = "info", Side = 2 })
Info:Toggle({ Name = "name", Flag = "ch_name", Default = false })
    :Colorpicker({ Flag = "ch_namecolor", Default = Color3.fromRGB(255, 255, 255) })
Info:Toggle({ Name = "distance", Flag = "ch_distance", Default = false })
    :Colorpicker({ Flag = "ch_distcolor", Default = Color3.fromRGB(255, 255, 255) })
Info:Dropdown({ Name = "font", Flag = "ch_font", Items = { "proggyclean", "code", "ui", "system" }, Default = "proggyclean" })
Info:Slider({ Name = "text size", Flag = "ch_textsize", Min = 8, Max = 24, Default = 12, Decimals = 0, Suffix = "px" })
Info:Toggle({ Name = "health bar", Flag = "ch_healthbar", Default = true })
    :Colorpicker({ Flag = "ch_hbcolor", Default = Color3.fromRGB(255, 255, 255) })
Info:Toggle({ Name = "health number", Flag = "ch_healthnum", Default = false })
    :Colorpicker({ Flag = "ch_hncolor", Default = Color3.fromRGB(255, 255, 255) })
Info:Dropdown({ Name = "health side", Flag = "ch_hbside", Items = { "left", "right", "top", "bottom" }, Default = "left" })
Info:Toggle({ Name = "health shader", Flag = "ch_hbshader", Default = false })
Info:Slider({ Name = "health width", Flag = "ch_hbwidth", Min = 1, Max = 10, Default = 2, Decimals = 0, Suffix = "px" })
Info:Slider({ Name = "health roundness", Flag = "ch_hbround", Min = 0, Max = 10, Default = 0, Decimals = 0, Suffix = "px" })
Info:Slider({ Name = "health speed", Flag = "ch_hbspeed", Min = 0.1, Max = 3, Default = 1.5, Decimals = 0.01, Suffix = "x" })
Info:Toggle({ Name = "health glow", Flag = "ch_hbglow", Default = true })
    :Colorpicker({ Flag = "ch_hbglowcolor", Default = Color3.fromRGB(255, 255, 255) })
Info:Toggle({ Name = "glow follows bar", Flag = "ch_hbglowfollow", Default = true })
Info:Toggle({ Name = "glow on fill only", Flag = "ch_hbglowfill", Default = true })

-- ══ detached ESP preview window (image: separate window, right of main) ══
local Preview = Library:EspPreview({ Name = "preview" })
local PrevCtl = Visuals:Section({ Name = "preview", Side = 3 })
PrevCtl:Toggle({
    Name = "esp preview", Flag = "ch_preview_on", Default = true,
    Callback = function(v) Preview:SetVisibility(v) end,
})
PrevCtl:Dropdown({ Name = "model", Flag = "ch_preview_model", Items = { "player", "npc", "custom" }, Default = "player",
    Callback = function(v)
        if v == "player" then Preview:SetImage("rbxassetid://89494888821949") end
    end })
PrevCtl:Textbox({ Name = "model name", Flag = "ch_preview_name", Placeholder = "radiuspsychosoul", Finished = true,
    Callback = function(v) Preview:SetUsername(v) end })
PrevCtl:Textbox({ Name = "model id", Flag = "ch_preview_id", Placeholder = "1250761026108118", Numeric = true, Finished = true,
    Callback = function(v)
        local id = tonumber(v)
        if id then
            local ok, thumb = pcall(function()
                return game:GetService("Players"):GetUserThumbnailAsync(id, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420)
            end)
            if ok and thumb then Preview:SetImage(thumb) end
        end
    end })
PrevCtl:Slider({ Name = "emote speed", Flag = "ch_preview_emotespeed", Min = 0.1, Max = 3, Default = 1.05, Decimals = 0.01, Suffix = "x" })
PrevCtl:Toggle({ Name = "loop emote", Flag = "ch_preview_loop", Default = true })

-- ══ misc ══
local Exploits = Misc:Section({ Name = "exploits", Side = 1 })
Exploits:Button({ Name = "rejoin server", Callback = function()
    game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, game.JobId)
end })
Exploits:Button({ Name = "copy job id", Callback = function() setclipboard(game.JobId) end })
Exploits:Textbox({ Name = "script url", Flag = "ch_scripturl", Placeholder = "https://...", Finished = true })
Exploits:Button({ Name = "execute script", Callback = function()
    local url = Library.Flags["ch_scripturl"] and Library.Flags["ch_scripturl"].Value
    if url and url ~= "" then loadstring(game:HttpGet(url))() end
end })
Exploits:Toggle({ Name = "anti afk", Flag = "ch_antiafk", Default = false })
Exploits:Dropdown({ Name = "action on join", Flag = "ch_joinact", Items = { "Notify", "Nothing" }, Default = "Notify" })

local Move = Misc:Section({ Name = "movement", Side = 2 })
Move:Toggle({ Name = "speed hack", Flag = "ch_speedhack", Default = false })
Move:Slider({ Name = "walk speed", Flag = "ch_walkspeed", Min = 16, Max = 200, Default = 16, Decimals = 0 })
Move:Toggle({ Name = "jump hack", Flag = "ch_jumphack", Default = false })
Move:Slider({ Name = "jump power", Flag = "ch_jumppower", Min = 50, Max = 300, Default = 50, Decimals = 0 })
Move:Toggle({ Name = "fly", Flag = "ch_fly", Default = false })
    :Keybind({ Flag = "ch_flykey", Default = Enum.KeyCode.G, Mode = "Hold", ShowInList = true })
Move:Slider({ Name = "fly speed", Flag = "ch_flyspeed", Min = 0, Max = 200, Default = 50, Decimals = 0 })

-- ══ detached curve graph window (image: separate window, 0-100 axes, add/remove, smooth) ══
do
    local UIS = game:GetService("UserInputService")
    local Accent = Color3.fromRGB(150, 160, 85)
    local Points = { {X=0,Y=2}, {X=22,Y=52}, {X=36,Y=62}, {X=58,Y=32}, {X=80,Y=36}, {X=100,Y=98} }
    local Mode = "linear" -- linear | smooth | step

    local Gui = Instance.new("Frame")
    Gui.Parent = Library.Holder
    local Vp = workspace.CurrentCamera.ViewportSize
    Gui.Size = UDim2.fromOffset(math.min(300, Vp.X - 16), math.min(222, Vp.Y - 16))
    Gui.Position = UDim2.fromOffset(math.min(1260, math.max(0, Vp.X - Gui.Size.X.Offset - 8)), math.min(120, math.max(0, Vp.Y - Gui.Size.Y.Offset - 8)))
    Gui.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    Gui.BorderSizePixel = 0
    Instance.new("UIStroke", Gui).Color = Color3.fromRGB(40, 40, 40)

    local function label(parent, text, pos, size, xalign)
        local l = Instance.new("TextLabel", parent)
        l.BackgroundTransparency = 1; l.FontFace = Library.Font; l.TextSize = 11
        l.TextColor3 = Color3.fromRGB(200, 200, 200); l.Text = text
        l.Position = pos or UDim2.fromOffset(6, 4); l.Size = size or UDim2.fromOffset(120, 14)
        l.TextXAlignment = xalign or Enum.TextXAlignment.Left
        return l
    end
    label(Gui, "curve", UDim2.fromOffset(6, 2))
    label(Gui, "graph", UDim2.fromOffset(6, 17))

    local Canvas = Instance.new("Frame", Gui)
    Canvas.Position = UDim2.fromOffset(34, 38); Canvas.Size = UDim2.fromOffset(240, 120)
    Canvas.BackgroundColor3 = Color3.fromRGB(24, 24, 24); Canvas.BorderSizePixel = 0
    Canvas.ClipsDescendants = true
    Instance.new("UIStroke", Canvas).Color = Color3.fromRGB(45, 45, 45)
    for _, v in ipairs({0, 20, 40, 60, 80, 100}) do
        label(Gui, tostring(v), UDim2.fromOffset(6, 38 + 120 - v * 1.2 - 6), UDim2.fromOffset(22, 12), Enum.TextXAlignment.Right)
        label(Gui, tostring(v), UDim2.fromOffset(34 + v * 2.4 - 8, 38 + 124), UDim2.fromOffset(22, 12), Enum.TextXAlignment.Center)
    end

    local LineHolder = Instance.new("Frame", Canvas)
    LineHolder.BackgroundTransparency = 1; LineHolder.Size = UDim2.fromScale(1, 1)
    local HandleHolder = Instance.new("Frame", Canvas)
    HandleHolder.BackgroundTransparency = 1; HandleHolder.Size = UDim2.fromScale(1, 1)

    local function seg(a, b)
        local s = Instance.new("Frame", LineHolder)
        s.BorderSizePixel = 0; s.BackgroundColor3 = Accent
        local dx, dy = b.X * 2.4 - a.X * 2.4, (100 - b.Y) * 1.2 - (100 - a.Y) * 1.2
        local len = math.sqrt(dx * dx + dy * dy)
        s.Size = UDim2.fromOffset(len, 1); s.AnchorPoint = Vector2.new(0.5, 0.5)
        s.Position = UDim2.fromOffset((a.X + b.X) * 1.2, ((100 - a.Y) + (100 - b.Y)) * 0.6)
        s.Rotation = math.deg(math.atan2(dy, dx))
    end
    local function sample(i, t)
        local p0 = Points[math.max(1, i - 1)] or Points[i]
        local p1, p2 = Points[i], Points[math.min(#Points, i + 1)]
        local p3 = Points[math.min(#Points, i + 2)] or p2
        local x = 0.5 * ((2 * p1.X) + (-p0.X + p2.X) * t + (2 * p0.X - 5 * p1.X + 4 * p2.X - p3.X) * t * t + (-p0.X + 3 * p1.X - 3 * p2.X + p3.X) * t * t * t)
        local y = 0.5 * ((2 * p1.Y) + (-p0.Y + p2.Y) * t + (2 * p0.Y - 5 * p1.Y + 4 * p2.Y - p3.Y) * t * t + (-p0.Y + 3 * p1.Y - 3 * p2.Y + p3.Y) * t * t * t)
        return { X = math.clamp(x, 0, 100), Y = math.clamp(y, 0, 100) }
    end
    local function redraw()
        LineHolder:ClearAllChildren(); HandleHolder:ClearAllChildren()
        table.sort(Points, function(a, b) return a.X < b.X end)
        if Mode == "linear" or #Points < 3 then
            for i = 1, #Points - 1 do seg(Points[i], Points[i + 1]) end
        elseif Mode == "step" then
            for i = 1, #Points - 1 do
                seg(Points[i], { X = Points[i + 1].X, Y = Points[i].Y })
                seg({ X = Points[i + 1].X, Y = Points[i].Y }, Points[i + 1])
            end
        else
            local prev
            for i = 1, #Points - 1 do
                for s = 0, 12 do
                    local pt = sample(i, s / 12)
                    if prev then seg(prev, pt) end
                    prev = pt
                end
            end
        end
        for idx, p in ipairs(Points) do
            local h = Instance.new("TextButton", HandleHolder)
            h.Size = UDim2.fromOffset(7, 7); h.BorderSizePixel = 0
            h.BackgroundColor3 = Color3.fromRGB(230, 230, 230); h.Text = ""
            h.Position = UDim2.fromOffset(p.X * 2.4 - 3, (100 - p.Y) * 1.2 - 3)
            h.MouseButton1Down:Connect(function()
                local conn
                conn = UIS.InputChanged:Connect(function(inp)
                    if inp.UserInputType == Enum.UserInputType.MouseMovement then
                        local rel = Canvas.AbsolutePosition
                        p.X = math.clamp((inp.Position.X - rel.X) / 2.4, 0, 100)
                        p.Y = math.clamp(100 - (inp.Position.Y - rel.Y) / 1.2, 0, 100)
                        redraw()
                    end
                end)
                local done
                done = UIS.InputEnded:Connect(function(inp)
                    if inp.UserInputType == Enum.UserInputType.MouseButton1 then
                        conn:Disconnect(); done:Disconnect()
                    end
                end)
            end)
        end
    end

    local function button(text, x, w, fn)
        local b = Instance.new("TextButton", Gui)
        b.FontFace = Library.Font; b.TextSize = 11; b.Text = text
        b.TextColor3 = Color3.fromRGB(200, 200, 200)
        b.BackgroundColor3 = Color3.fromRGB(28, 28, 28); b.BorderSizePixel = 0
        b.Position = UDim2.fromOffset(x, 174); b.Size = UDim2.fromOffset(w, 20)
        Instance.new("UIStroke", b).Color = Color3.fromRGB(50, 50, 50)
        b.MouseButton1Click:Connect(fn)
        return b
    end
    local NameBox = Instance.new("TextBox", Gui)
    NameBox.FontFace = Library.Font; NameBox.TextSize = 11; NameBox.PlaceholderText = "fuck you kid."
    NameBox.Text = ""; NameBox.TextColor3 = Color3.fromRGB(200, 200, 200)
    NameBox.BackgroundColor3 = Color3.fromRGB(28, 28, 28); NameBox.BorderSizePixel = 0
    NameBox.Position = UDim2.fromOffset(6, 174); NameBox.Size = UDim2.fromOffset(130, 20)
    Instance.new("UIStroke", NameBox).Color = Color3.fromRGB(50, 50, 50)
    button("add", 142, 70, function()
        table.insert(Points, { X = 50, Y = 50 }); redraw()
    end)
    button("remove", 218, 76, function()
        if #Points > 2 then table.remove(Points) end
        redraw()
    end)
    local SmoothBtn = button("linear +", 6, 288, function() end)
    SmoothBtn.Position = UDim2.fromOffset(6, 200); SmoothBtn.Size = UDim2.fromOffset(288, 18)
    SmoothBtn.MouseButton1Click:Connect(function()
        Mode = Mode == "linear" and "smooth" or Mode == "smooth" and "step" or "linear"
        SmoothBtn.Text = Mode .. " +"
        redraw()
    end)

    -- drag window by title area
    local dragStart, startPos, dragging
    Gui.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 and inp.Position.Y - Gui.AbsolutePosition.Y < 36 then
            dragging = true; dragStart = inp.Position; startPos = Gui.Position
        end
    end)
    UIS.InputChanged:Connect(function(inp)
        if dragging and inp.UserInputType == Enum.UserInputType.MouseMovement then
            local d = inp.Position - dragStart
            Gui.Position = UDim2.fromOffset(startPos.X.Offset + d.X, startPos.Y.Offset + d.Y)
        end
    end)
    UIS.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)
    Canvas.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then
            local rel = Canvas.AbsolutePosition
            table.insert(Points, {
                X = math.clamp((inp.Position.X - rel.X) / 2.4, 0, 100),
                Y = math.clamp(100 - (inp.Position.Y - rel.Y) / 1.2, 0, 100),
            })
            redraw()
        end
    end)
    redraw()
    _G.ChateauCurve = { Points = Points, SetPoints = function(_, pts) Points = pts; redraw() end, Redraw = redraw }
end

Library:InitWindow()
Library:Notification({ Name = "chateau.haxx loaded", Time = 3 })

