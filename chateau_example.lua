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
Boxes:Toggle({ Name = "box", Flag = "ch_box", Default = true })
    :Colorpicker({ Flag = "ch_boxcolor", Default = Color3.fromRGB(255, 255, 255) })

local Skel = Visuals:Section({ Name = "skeleton", Side = 1 })
Skel:Toggle({ Name = "skeleton", Flag = "ch_skeleton", Default = false })
    :Colorpicker({ Flag = "ch_skelcolor", Default = Color3.fromRGB(255, 255, 255) })

local Tracers = Visuals:Section({ Name = "tracers", Side = 1 })
Tracers:Toggle({ Name = "tracer", Flag = "ch_tracer", Default = false })
    :Colorpicker({ Flag = "ch_tracercolor", Default = Color3.fromRGB(255, 80, 80) })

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
Info:Toggle({ Name = "name", Flag = "ch_name", Default = true })
    :Colorpicker({ Flag = "ch_namecolor", Default = Color3.fromRGB(255, 255, 255) })
Info:Toggle({ Name = "distance", Flag = "ch_distance", Default = true })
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

-- ══ ESP preview: ViewportFrame viewmodel of YOUR character, inside column 3 (image) ══
-- ScreenGui overlays only (no Drawing): box / health bar / name / distance / skeleton / chams.
-- Refreshes from Flags every ~100ms, so toggling any ESP option updates it live.
local PrevCtl = Visuals:Section({ Name = "preview", Side = 3 })

local Preview = {}
do
    local Players = game:GetService("Players")
    local LocalPlayer = Players.LocalPlayer
    local Accent = Color3.fromRGB(128, 136, 92)

    local Vp = Instance.new("ViewportFrame")
    Vp.Parent = PrevCtl.Container
    Vp.LayoutOrder = 1
    Vp.Size = UDim2.new(1, 0, 0, 190)
    Vp.BackgroundColor3 = Color3.fromRGB(16, 16, 16)
    Vp.BorderSizePixel = 0
    Vp.Ambient = Color3.fromRGB(180, 180, 180)
    Vp.LightDirection = Vector3.new(-1, -1, -1)
    Instance.new("UIStroke", Vp).Color = Color3.fromRGB(45, 45, 45)

    local World = Instance.new("WorldModel", Vp)
    local Cam = Instance.new("Camera", Vp)
    Cam.FieldOfView = 42
    Vp.CurrentCamera = Cam
    local Yaw, Pitch, CamDist = 0, 0.1, 7.6
    local CamTarget = Vector3.new(0, 2.5, 0)
    local function ApplyCam()
        local off = Vector3.new(math.sin(Yaw) * math.cos(Pitch), math.sin(Pitch), math.cos(Yaw) * math.cos(Pitch)) * CamDist
        Cam.CFrame = CFrame.lookAt(CamTarget + off, CamTarget)
        Vp.CurrentCamera = Cam
    end
    ApplyCam()
    -- drag on the viewport to orbit (cosmetic only; ESP renders from this camera)
    local orbiting, orbitLast
    local function isTouch(inp) return inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 end
    local ColScroll = PrevCtl.Column and PrevCtl.Column.Scroll
    Vp.InputBegan:Connect(function(inp)
        if isTouch(inp) then
            orbiting = true; orbitLast = inp.Position; Library.HoldScroll = true
            if ColScroll then ColScroll.ScrollingEnabled = false end
        end
    end)
    game:GetService("UserInputService").InputChanged:Connect(function(inp)
        if orbiting and (inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseMovement) then
            local d = inp.Position - orbitLast
            orbitLast = inp.Position
            Yaw -= d.X * 0.01
            Pitch = math.clamp(Pitch + d.Y * 0.008, -0.35, 1.1)
            ApplyCam()
        end
    end)
    game:GetService("UserInputService").InputEnded:Connect(function(inp)
        if isTouch(inp) then
            orbiting = false; Library.HoldScroll = false
            if ColScroll then ColScroll.ScrollingEnabled = true end
        end
    end)

    local function overlay(cls, props)
        local o = Instance.new(cls, Vp)
        for k, v in pairs(props) do o[k] = v end
        return o
    end
    local NameLabel = overlay("TextLabel", { BackgroundTransparency = 1, ZIndex = 10, FontFace = Library.Font, TextSize = 12,
        TextColor3 = Color3.fromRGB(255, 255, 255), Text = LocalPlayer.Name,
        AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 4), Size = UDim2.new(0.9, 0, 0, 14) })
    local DistLabel = overlay("TextLabel", { BackgroundTransparency = 1, ZIndex = 10, FontFace = Library.Font, TextSize = 11,
        TextColor3 = Color3.fromRGB(255, 255, 255), Text = "12m",
        AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -4), Size = UDim2.new(0.9, 0, 0, 14) })
    local BoxFrame = overlay("Frame", { BackgroundTransparency = 1, ZIndex = 9, AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.52), Size = UDim2.fromScale(0.4, 0.8) })
    local BoxStroke = Instance.new("UIStroke", BoxFrame)
    BoxStroke.Thickness = 1

    local HbBack = overlay("Frame", { BackgroundColor3 = Color3.fromRGB(10, 10, 10), BorderSizePixel = 0, ZIndex = 9,
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, -34, 0.52, 0), Size = UDim2.fromOffset(3, 90) })
    local HbFill = Instance.new("Frame", HbBack)
    HbFill.BackgroundColor3 = Color3.fromRGB(80, 255, 80); HbFill.BorderSizePixel = 0
    HbFill.AnchorPoint = Vector2.new(0.5, 1); HbFill.Position = UDim2.fromScale(0.5, 1); HbFill.Size = UDim2.fromScale(1, 1)
    local HbNum = overlay("TextLabel", { BackgroundTransparency = 1, ZIndex = 10, FontFace = Library.Font, TextSize = 10,
        TextColor3 = Color3.fromRGB(255, 255, 255), Text = "100",
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, -34, 0.52, 0), Size = UDim2.fromOffset(40, 12) })

    local SkelHolder = Instance.new("Frame", Vp)
    SkelHolder.BackgroundTransparency = 1; SkelHolder.Size = UDim2.fromScale(1, 1); SkelHolder.ZIndex = 8

    local Rig, RigHum, Highlight, EmoteTrack
    local function flagColor(name, fallback)
        local v = Library.Flags[name]
        if type(v) == "Color3" then return v end
        if type(v) == "table" and type(v.Color) == "Color3" then return v.Color end
        return fallback
    end
    function Preview:BuildRig()
        if Rig then Rig:Destroy() end
        local Char = LocalPlayer.Character
        if not Char then return end
        local Hum = Char:FindFirstChildOfClass("Humanoid")
        local model
        local ok, built = pcall(function()
            local desc = Hum:GetAppliedDescription()
            local rigType = (Hum.RigType == Enum.HumanoidRigType.R15) and Enum.HumanoidRigType.R15 or Enum.HumanoidRigType.R6
            return Players:CreateHumanoidModelFromDescription(desc, rigType)
        end)
        if ok and built then
            model = built
        else
            model = Char:Clone()
            for _, d in ipairs(model:GetDescendants()) do
                if d:IsA("Script") or d:IsA("LocalScript") or d:IsA("ModuleScript") then d:Destroy() end
            end
        end
        Rig = model
        RigHum = Rig:FindFirstChildOfClass("Humanoid")
        if RigHum then
            RigHum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
        end
        Rig.Parent = World
        Rig:PivotTo(CFrame.lookAt(Vector3.new(0, 0, 0), Vector3.new(0, 0, 1)))
        local okcf, cf, size = pcall(function() return Rig:GetBoundingBox() end)
        if okcf and cf then
            Rig:PivotTo(Rig:GetPivot() + Vector3.new(-cf.Position.X, 2.5 - cf.Position.Y, -cf.Position.Z))
        end
        ApplyCam()
        Highlight = Instance.new("Highlight")
        Highlight.Adornee = Rig
        Highlight.Parent = Rig
        if EmoteTrack then EmoteTrack:Stop(); EmoteTrack = nil end
        if Library.Flags["ch_preview_emoteid"] and Library.Flags["ch_preview_emoteid"] ~= "" then
            Preview:PlayEmote(Library.Flags["ch_preview_emoteid"])
        end
        Preview:Refresh()
    end
    function Preview:PlayEmote(id)
        if not RigHum then return end
        local Animator = RigHum:FindFirstChildOfClass("Animator") or RigHum:WaitForChild("Animator", 2)
        if not Animator then return end
        local Anim = Instance.new("Animation")
        Anim.AnimationId = tostring(id):match("^rbxassetid://") and tostring(id) or ("rbxassetid://" .. tostring(id))
        local ok, track = pcall(function() return Animator:LoadAnimation(Anim) end)
        if ok and track then
            if EmoteTrack then EmoteTrack:Stop() end
            EmoteTrack = track
            EmoteTrack.Looped = Library.Flags["ch_preview_loop"] == true
            EmoteTrack.SpeedAdjustment = tonumber(Library.Flags["ch_preview_emotespeed"]) or 1
            EmoteTrack:Play()
        end
    end

    local function project(worldPos)
        local sp = Cam:WorldToViewportPoint(worldPos)
        if sp.Z <= 0 then return nil end
        local cw, ch = Cam.ViewportSize.X, Cam.ViewportSize.Y
        local vx, vy = Vp.AbsoluteSize.X, Vp.AbsoluteSize.Y
        if cw > 0 and ch > 0 and vx > 0 and vy > 0 and (math.abs(cw - vx) > 1 or math.abs(ch - vy) > 1) then
            return Vector2.new(sp.X / cw * vx, sp.Y / ch * vy)
        end
        return Vector2.new(sp.X, sp.Y)
    end
    local BONES = { {"Head","UpperTorso"}, {"UpperTorso","LowerTorso"}, {"UpperTorso","LeftUpperArm"},
        {"LeftUpperArm","LeftLowerArm"}, {"LeftLowerArm","LeftHand"}, {"UpperTorso","RightUpperArm"},
        {"RightUpperArm","RightLowerArm"}, {"RightLowerArm","RightHand"}, {"LowerTorso","LeftUpperLeg"},
        {"LeftUpperLeg","LeftLowerLeg"}, {"LeftLowerLeg","LeftFoot"}, {"LowerTorso","RightUpperLeg"},
        {"RightUpperLeg","RightLowerLeg"}, {"RightLowerLeg","RightFoot"} }
    local function segLine(a, b, color)
        local s = Instance.new("Frame", SkelHolder)
        s.BackgroundColor3 = color; s.BorderSizePixel = 0
        local dx, dy = b.X - a.X, b.Y - a.Y
        s.Size = UDim2.fromOffset(math.sqrt(dx*dx + dy*dy), 1)
        s.AnchorPoint = Vector2.new(0.5, 0.5)
        s.Position = UDim2.fromOffset((a.X + b.X) / 2, (a.Y + b.Y) / 2)
        s.Rotation = math.deg(math.atan2(dy, dx))
    end

    function Preview:Refresh()
        if not Rig then return end
        local F = Library.Flags
        -- name / distance
        NameLabel.Visible = F["ch_name"] == true
        NameLabel.Text = (F["ch_preview_nametext"] and F["ch_preview_nametext"] ~= "") and F["ch_preview_nametext"] or LocalPlayer.Name
        NameLabel.TextColor3 = flagColor("ch_namecolor", Color3.fromRGB(255, 255, 255))
        NameLabel.TextSize = tonumber(F["ch_textsize"]) or 12
        DistLabel.Visible = F["ch_distance"] == true
        DistLabel.Text = tostring(F["ch_preview_mdist"] or 12) .. "m"
        DistLabel.TextColor3 = flagColor("ch_distcolor", Color3.fromRGB(255, 255, 255))
        -- box: aligned to projected rig bounding box
        BoxFrame.Visible = F["ch_box"] == true
        BoxStroke.Color = flagColor("ch_boxcolor", Color3.fromRGB(255, 255, 255))
        local Rect
        if Rig and Vp.AbsoluteSize.X > 40 then
            local ok, cf, size = pcall(function() return Rig:GetBoundingBox() end)
            if ok and cf then
                local minX, minY, maxX, maxY, valid = math.huge, math.huge, -math.huge, -math.huge, true
                for xi = -1, 1, 2 do for yi = -1, 1, 2 do for zi = -1, 1, 2 do
                    local corner = cf * Vector3.new(size.X/2*xi, size.Y/2*yi, size.Z/2*zi)
                    local sp = project(corner)
                    if not sp then valid = false break end
                    minX, maxX = math.min(minX, sp.X), math.max(maxX, sp.X)
                    minY, maxY = math.min(minY, sp.Y), math.max(maxY, sp.Y)
                end end end
                if valid and maxX > minX and maxY > minY and (maxX - minX) < Vp.AbsoluteSize.X * 0.95 and (maxY - minY) < Vp.AbsoluteSize.Y * 0.98 then
                    Rect = { X = minX, Y = minY, W = maxX - minX, H = maxY - minY, CX = (minX + maxX) / 2, CY = (minY + maxY) / 2 }
                end
            end
        end
        if Rect then
            BoxFrame.AnchorPoint = Vector2.new(0, 0)
            BoxFrame.Position = UDim2.fromOffset(Rect.X, Rect.Y)
            BoxFrame.Size = UDim2.fromOffset(Rect.W, Rect.H)
            NameLabel.Position = UDim2.new(0, Rect.CX, 0, Rect.Y - 18)
            DistLabel.Position = UDim2.new(0, Rect.CX, 0, Rect.Y + Rect.H + 4)
            DistLabel.AnchorPoint = Vector2.new(0.5, 0)
        else
            BoxFrame.AnchorPoint = Vector2.new(0.5, 0.5)
            BoxFrame.Position = UDim2.fromScale(0.5, 0.52)
            BoxFrame.Size = UDim2.fromScale(0.4, 0.8)
            DistLabel.AnchorPoint = Vector2.new(0.5, 1)
        end
        -- health bar (from rig humanoid)
        local ShowHb = F["ch_healthbar"] == true
        local SideRight = F["ch_hbside"] == "right"
        HbBack.Visible, HbNum.Visible = ShowHb, F["ch_healthnum"] == true
        if Rect then
            local hx = SideRight and (Rect.X + Rect.W + 6) or (Rect.X - 6)
            HbBack.AnchorPoint = Vector2.new(0.5, 0)
            HbBack.Position = UDim2.fromOffset(hx, Rect.Y)
            HbBack.Size = UDim2.fromOffset(tonumber(F["ch_hbwidth"]) or 3, Rect.H)
            HbNum.Position = UDim2.fromOffset(hx + (SideRight and 14 or -14), Rect.CY)
        else
            HbBack.AnchorPoint = Vector2.new(0.5, 0.5)
            HbBack.Position = UDim2.new(0.5, SideRight and 34 or -34, 0.52, 0)
            HbNum.Position = UDim2.new(0.5, SideRight and 46 or -46, 0.52, 0)
            HbBack.Size = UDim2.fromOffset(tonumber(F["ch_hbwidth"]) or 3, 90)
        end
        if RigHum then
            local pct = math.clamp(RigHum.Health / math.max(1, RigHum.MaxHealth), 0, 1)
            HbFill.Size = UDim2.fromScale(1, pct)
            HbFill.BackgroundColor3 = F["ch_hbshader"] and Color3.fromRGB(255,255,255):Lerp(Color3.fromRGB(255,0,0), 1-pct) or flagColor("ch_hbcolor", Color3.fromRGB(80,255,80))
            HbNum.Text = tostring(math.floor(RigHum.Health + 0.5))
            HbNum.TextColor3 = flagColor("ch_hncolor", Color3.fromRGB(255,255,255))
        end
        if F["ch_hbglow"] == true then
            HbFill.BackgroundColor3 = HbFill.BackgroundColor3:Lerp(flagColor("ch_hbglowcolor", Accent), 0.25)
        end
        -- chams highlight
        if Highlight then
            Highlight.Enabled = F["ch_chams"] == true
            Highlight.FillColor = flagColor("ch_chamscolor", Color3.fromRGB(96,160,255))
            Highlight.FillTransparency = (tonumber(F["ch_chamstrans"]) or 0) / 100 * 0.8
            Highlight.DepthMode = (F["ch_throughwalls"] == true) and Enum.HighlightDepthMode.AlwaysOnTop or Enum.HighlightDepthMode.Occluded
        end
        -- skeleton (ScreenGui lines projected through viewport camera)
        SkelHolder:ClearAllChildren()
        if F["ch_skeleton"] == true and Vp.AbsoluteSize.X > 0 then
            local col = flagColor("ch_skelcolor", Color3.fromRGB(255,255,255))
            for _, pair in ipairs(BONES) do
                local a, b = Rig:FindFirstChild(pair[1], true), Rig:FindFirstChild(pair[2], true)
                if a and b then
                    local pa, pb = project(a.Position), project(b.Position)
                    if pa and pb then
                        segLine(pa, pb, col)
                    end
                end
            end
        end
    end

    Preview.Viewport = Vp
    function Preview:GetTrack() return EmoteTrack end
    local function buildSafe()
        local ok, err = pcall(function() Preview:BuildRig() end)
        if not ok then warn("[chateau preview] BuildRig failed: " .. tostring(err)) end
    end
    task.defer(buildSafe)
    LocalPlayer.CharacterAdded:Connect(function()
        task.wait(0.5)
        buildSafe()
    end)
    local last = 0
    game:GetService("RunService").Heartbeat:Connect(function()
        local now = os.clock()
        if now - last >= 0.1 then
            last = now
            if EmoteTrack then
                EmoteTrack.SpeedAdjustment = tonumber(Library.Flags["ch_preview_emotespeed"]) or 1
            end
            local ok, err = pcall(function() Preview:Refresh() end)
            if not ok and not Preview._warned then
                Preview._warned = true
                warn("[chateau preview] Refresh failed: " .. tostring(err))
            end
        end
    end)
    _G.ChateauPreview = Preview
end

PrevCtl:Textbox({ Name = "name text", Flag = "ch_preview_nametext", Placeholder = game:GetService("Players").LocalPlayer.Name, Finished = true })
PrevCtl:Textbox({ Name = "emote id", Flag = "ch_preview_emoteid", Placeholder = "507766666", Numeric = true, Finished = true,
    Callback = function(v) if v ~= "" then Preview:PlayEmote(v) end end })
PrevCtl:Slider({ Name = "distance", Flag = "ch_preview_mdist", Min = 0, Max = 100, Default = 12, Decimals = 0, Suffix = "m" })
PrevCtl:Slider({ Name = "emote speed", Flag = "ch_preview_emotespeed", Min = 0.1, Max = 3, Default = 1.05, Decimals = 0.01, Suffix = "x" })
PrevCtl:Toggle({ Name = "loop emote", Flag = "ch_preview_loop", Default = true,
    Callback = function(v) local t = Preview:GetTrack(); if t then t.Looped = v end end })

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

-- ══ curve graph: docked in column 3 by default (like ESP preview), toggle to undock into a floating window ══
do
    local UIS = game:GetService("UserInputService")
    local Accent = Color3.fromRGB(128, 136, 92)
    local Points = { {X=0,Y=2}, {X=22,Y=52}, {X=36,Y=62}, {X=58,Y=32}, {X=80,Y=36}, {X=100,Y=98} }
    local Mode = "linear" -- linear | smooth | step

    local CurveSection = Visuals:Section({ Name = "curve graph", Side = 3 })
    CurveSection:Toggle({ Name = "undock graph", Flag = "ch_curve_undock", Default = false,
        Callback = function(v) local c = _G.ChateauCurve; if c then c:SetDocked(not v) end end })

    local Gui = Instance.new("Frame")
    Gui.LayoutOrder = 1
    Gui.BackgroundColor3 = Color3.fromRGB(26, 26, 26)
    Gui.BorderSizePixel = 0
    Instance.new("UIStroke", Gui).Color = Color3.fromRGB(46, 46, 46)

    local function label(parent, text, pos, size, xalign)
        local l = Instance.new("TextLabel", parent)
        l.BackgroundTransparency = 1; l.FontFace = Library.Font; l.TextSize = 11
        l.TextColor3 = Color3.fromRGB(200, 200, 200); l.Text = text
        l.Position = pos or UDim2.fromOffset(6, 4); l.Size = size or UDim2.fromOffset(120, 14)
        l.TextXAlignment = xalign or Enum.TextXAlignment.Left
        return l
    end
    label(Gui, "curve graph", UDim2.fromOffset(6, 4))

    local Canvas = Instance.new("Frame", Gui)
    Canvas.BackgroundColor3 = Color3.fromRGB(18, 18, 18); Canvas.BorderSizePixel = 0
    Canvas.ClipsDescendants = true
    Instance.new("UIStroke", Canvas).Color = Color3.fromRGB(52, 52, 52)
    local LineHolder = Instance.new("Frame", Canvas)
    LineHolder.BackgroundTransparency = 1; LineHolder.Size = UDim2.fromScale(1, 1)
    local HandleHolder = Instance.new("Frame", Canvas)
    HandleHolder.BackgroundTransparency = 1; HandleHolder.Size = UDim2.fromScale(1, 1)

    local AxisLabels = {}
    local function layoutCanvas()
        local w = math.max(Gui.AbsoluteSize.X, 10)
        Canvas.Position = UDim2.fromOffset(34, 38)
        Canvas.Size = UDim2.fromOffset(math.max(60, w - 44), 110)
        for _, a in ipairs(AxisLabels) do a:Destroy() end
        AxisLabels = {}
        for _, v in ipairs({0, 20, 40, 60, 80, 100}) do
            local cw = Canvas.Size.X.Offset
            table.insert(AxisLabels, label(Gui, tostring(v), UDim2.fromOffset(6, 38 + 110 - v * 1.1 - 6), UDim2.fromOffset(22, 12), Enum.TextXAlignment.Right))
            table.insert(AxisLabels, label(Gui, tostring(v), UDim2.fromOffset(34 + v * (cw / 100) - 8, 38 + 114), UDim2.fromOffset(22, 12), Enum.TextXAlignment.Center))
        end
    end

    local function sx() return math.max(Canvas.AbsoluteSize.X, 1) / 100 end
    local function sy() return math.max(Canvas.AbsoluteSize.Y, 1) / 100 end
    local function seg(a, b)
        local s = Instance.new("Frame", LineHolder)
        s.BorderSizePixel = 0; s.BackgroundColor3 = Accent
        local ax, ay = a.X * sx(), (100 - a.Y) * sy()
        local bx, by = b.X * sx(), (100 - b.Y) * sy()
        local dx, dy = bx - ax, by - ay
        s.Size = UDim2.fromOffset(math.sqrt(dx*dx + dy*dy), 1)
        s.AnchorPoint = Vector2.new(0.5, 0.5)
        s.Position = UDim2.fromOffset((ax + bx) / 2, (ay + by) / 2)
        s.Rotation = math.deg(math.atan2(dy, dx))
    end
    local function sample(i, t)
        local p0 = Points[math.max(1, i - 1)] or Points[i]
        local p1, p2 = Points[i], Points[math.min(#Points, i + 1)]
        local p3 = Points[math.min(#Points, i + 2)] or p2
        local function cr(a, b, c, d)
            return 0.5 * ((2*b) + (-a + c) * t + (2*a - 5*b + 4*c - d) * t*t + (-a + 3*b - 3*c + d) * t*t*t)
        end
        return { X = math.clamp(cr(p0.X, p1.X, p2.X, p3.X), 0, 100), Y = math.clamp(cr(p0.Y, p1.Y, p2.Y, p3.Y), 0, 100) }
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
                for st = 0, 12 do
                    local pt = sample(i, st / 12)
                    if prev then seg(prev, pt) end
                    prev = pt
                end
            end
        end
        for _, p in ipairs(Points) do
            local h = Instance.new("TextButton", HandleHolder)
            h.Size = UDim2.fromOffset(16, 16); h.BorderSizePixel = 0
            h.BackgroundTransparency = 1; h.Text = ""
            local dot = Instance.new("Frame", h)
            dot.Size = UDim2.fromOffset(7, 7); dot.AnchorPoint = Vector2.new(0.5, 0.5)
            dot.Position = UDim2.fromScale(0.5, 0.5); dot.BackgroundColor3 = Color3.fromRGB(230, 230, 230); dot.BorderSizePixel = 0
            h.Position = UDim2.fromOffset(p.X * sx() - 8, (100 - p.Y) * sy() - 8)
            h.InputBegan:Connect(function(inp)
                if inp.UserInputType ~= Enum.UserInputType.Touch and inp.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
                Library.HoldScroll = true
                local conn
                conn = UIS.InputChanged:Connect(function(inp2)
                    if inp2.UserInputType == Enum.UserInputType.MouseMovement or inp2.UserInputType == Enum.UserInputType.Touch then
                        local rel = Canvas.AbsolutePosition
                        p.X = math.clamp((inp2.Position.X - rel.X) / sx(), 0, 100)
                        p.Y = math.clamp(100 - (inp2.Position.Y - rel.Y) / sy(), 0, 100)
                        redraw()
                    end
                end)
                local done
                done = UIS.InputEnded:Connect(function(inp2)
                    if inp2.UserInputType == Enum.UserInputType.MouseButton1 or inp2.UserInputType == Enum.UserInputType.Touch then
                        conn:Disconnect(); done:Disconnect(); Library.HoldScroll = false
                    end
                end)
            end)
        end
    end

    local function button(text, x, y, w, fn)
        local b = Instance.new("TextButton", Gui)
        b.FontFace = Library.Font; b.TextSize = 11; b.Text = text
        b.TextColor3 = Color3.fromRGB(200, 200, 200)
        b.BackgroundColor3 = Color3.fromRGB(26, 26, 26); b.BorderSizePixel = 0
        b.Position = UDim2.fromOffset(x, y); b.Size = UDim2.fromOffset(w, 20)
        Instance.new("UIStroke", b).Color = Color3.fromRGB(52, 52, 52)
        b.MouseButton1Click:Connect(fn)
        return b
    end
    local NameBox = Instance.new("TextBox", Gui)
    NameBox.FontFace = Library.Font; NameBox.TextSize = 11; NameBox.PlaceholderText = "fuck you kid."
    NameBox.Text = ""; NameBox.TextColor3 = Color3.fromRGB(200, 200, 200)
    NameBox.BackgroundColor3 = Color3.fromRGB(26, 26, 26); NameBox.BorderSizePixel = 0
    Instance.new("UIStroke", NameBox).Color = Color3.fromRGB(52, 52, 52)
    local AddBtn = button("add", 0, 174, 70, function()
        table.insert(Points, { X = 50, Y = 50 }); redraw()
    end)
    local RemBtn = button("remove", 0, 174, 76, function()
        if #Points > 2 then table.remove(Points) end
        redraw()
    end)
    local SmoothBtn = button("linear +", 6, 200, 288, function() end)
    SmoothBtn.MouseButton1Click:Connect(function()
        Mode = Mode == "linear" and "smooth" or Mode == "smooth" and "step" or "linear"
        SmoothBtn.Text = Mode .. " +"
        redraw()
    end)

    local function layoutControls()
        local w = math.max(Gui.AbsoluteSize.X, 10)
        NameBox.Position = UDim2.fromOffset(6, 174); NameBox.Size = UDim2.fromOffset(math.max(50, w - 166), 20)
        AddBtn.Position = UDim2.fromOffset(w - 154, 174)
        RemBtn.Position = UDim2.fromOffset(w - 80, 174)
        SmoothBtn.Position = UDim2.fromOffset(6, 200); SmoothBtn.Size = UDim2.fromOffset(math.max(50, w - 12), 18)
        layoutCanvas()
    end

    local dragStart, startPos, dragging
    local function SetDocked(docked)
        if docked then
            Gui.LayoutOrder = 9999
            Gui.Parent = CurveSection.Container
            Gui.Size = UDim2.new(1, 0, 0, 222)
        else
            Gui.Parent = Library.Holder
            local Vp = workspace.CurrentCamera.ViewportSize
            Gui.Size = UDim2.fromOffset(math.min(300, Vp.X - 16), 222)
            Gui.Position = UDim2.fromOffset(math.max(8, Vp.X - Gui.Size.X.Offset - 16), math.max(8, (Vp.Y - 222) / 2))
        end
        task.defer(function() layoutControls(); redraw() end)
    end

    Gui.InputBegan:Connect(function(inp)
        if Gui.Parent ~= Library.Holder then return end
        if (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) and inp.Position.Y - Gui.AbsolutePosition.Y < 36 then
            dragging = true; dragStart = inp.Position; startPos = Gui.Position; Library.HoldScroll = true
        end
    end)
    UIS.InputChanged:Connect(function(inp)
        if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
            local d = inp.Position - dragStart
            Gui.Position = UDim2.fromOffset(startPos.X.Offset + d.X, startPos.Y.Offset + d.Y)
        end
    end)
    UIS.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = false; Library.HoldScroll = false
        end
    end)
    Canvas.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            local rel = Canvas.AbsolutePosition
            table.insert(Points, {
                X = math.clamp((inp.Position.X - rel.X) / sx(), 0, 100),
                Y = math.clamp(100 - (inp.Position.Y - rel.Y) / sy(), 0, 100),
            })
            redraw()
        end
    end)

    Gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
        layoutControls()
        redraw()
    end)
    _G.ChateauCurve = { Points = Points, SetPoints = function(_, pts) Points = pts; redraw() end, Redraw = redraw, SetDocked = SetDocked }
    SetDocked(true)
    task.defer(function() layoutControls(); redraw() end)
end

Library:InitWindow()
Library:Notification({ Name = "chateau.haxx loaded", Time = 3 })

