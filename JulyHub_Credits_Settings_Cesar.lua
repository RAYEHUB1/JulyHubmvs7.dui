local NexvyrLibrary = (function()
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local TextService = game:GetService("TextService")
local ContextActionService = game:GetService("ContextActionService")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer
local NexvyrLibrary = { Debug = false, UIRevision = 2 }
local Theme = {
    Bg = Color3.fromHex("#000000"),
    Panel = Color3.fromHex("#0a0a0b"),
    Element = Color3.fromHex("#0a0a0b"),
    ElementHover = Color3.fromHex("#111113"),
    Off = Color3.fromHex("#24262b"),
    Text = Color3.fromHex("#f4f5f7"),
    Sub = Color3.fromHex("#9298a5"),
    Accent = Color3.fromHex("#f4f5f7"),
    Gold = Color3.fromHex("#c9d3ff"),
    Danger = Color3.fromRGB(214, 112, 104),
    Success = Color3.fromHex("#f4f5f7"),
    Warning = Color3.fromRGB(200, 204, 212),
    Info = Color3.fromHex("#c9d3ff"),
    Border = Color3.fromHex("#9298a5"),
    Muted = Color3.fromHex("#5b6070"),
}
NexvyrLibrary.Themes = {
    Nexvyr = {},
    Dark = {
        Bg = Color3.fromHex("#000000"), Panel = Color3.fromHex("#0a0a0b"), Element = Color3.fromHex("#0a0a0b"),
        ElementHover = Color3.fromHex("#111113"), Off = Color3.fromHex("#24262b"), Text = Color3.fromHex("#f4f5f7"),
        Sub = Color3.fromHex("#9298a5"), Accent = Color3.fromHex("#f4f5f7"), Gold = Color3.fromHex("#c9d3ff"),
        Border = Color3.fromHex("#9298a5"), Muted = Color3.fromHex("#5b6070"),
    },
    Midnight = {
        Bg = Color3.fromRGB(9, 11, 18), Panel = Color3.fromRGB(14, 17, 27), Element = Color3.fromRGB(20, 24, 37),
        ElementHover = Color3.fromRGB(29, 34, 52), Off = Color3.fromRGB(45, 52, 78), Text = Color3.fromRGB(226, 230, 244),
        Sub = Color3.fromRGB(128, 136, 164), Accent = Color3.fromRGB(132, 160, 232), Gold = Color3.fromRGB(176, 150, 220),
    },
}
local NexvyrDefaultTheme = {}
for k, v in pairs(Theme) do
    NexvyrDefaultTheme[k] = v
end
function NexvyrLibrary:AddTheme(name, t)
    if type(name) == "table" then
        if type(name.Name) == "string" then
            NexvyrLibrary.Themes[name.Name] = {}
        end
        return
    end
    NexvyrLibrary.Themes[name] = t
end
function NexvyrLibrary:SetTheme(name)
    NexvyrLibrary.ThemeName = name
end
function NexvyrLibrary:Notify(n)
    if NexvyrLibrary.LastWindow and not NexvyrLibrary.LastWindow.Destroyed then
        return NexvyrLibrary.LastWindow:Notify(n)
    end
end
local Fonts = {
    Title = Enum.Font.Michroma,
    Heading = Enum.Font.Michroma,
    Serif = Enum.Font.Garamond,
    Label = Enum.Font.Jura,
    Body = Enum.Font.Gotham,
    Medium = Enum.Font.GothamMedium,
    Bold = Enum.Font.GothamBold,
    Mono = Enum.Font.Code,
}
NexvyrLibrary.Theme = Theme
NexvyrLibrary.Fonts = Fonts
local AnimTweens = {}
local AnimOn = false
local MotionEnabled, Booting, InstantDepth = true, false, 0
local function CanAnimate()
    return MotionEnabled and not Booting and InstantDepth == 0
end
local ActiveTweens = setmetatable({}, { __mode = "k" })
local function New(class, props, children)
    local o = Instance.new(class)
    local parent
    for k, v in pairs(props or {}) do
        if k == "Parent" then
            parent = v
        else
            o[k] = v
        end
    end
    for _, c in ipairs(children or {}) do
        c.Parent = o
    end
    if parent then
        o.Parent = parent
    end
    return o
end
local function Plain(s)
    return (tostring(s):gsub("<[^>]+>", ""))
end
local function Chrome(label, animate)
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    New("UIStroke", {
        Color = Color3.fromHex("#0B1220"),
        Thickness = 1,
        Transparency = 0.2,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
        LineJoinMode = Enum.LineJoinMode.Round,
        Parent = label,
    })
    local g = New("UIGradient", {
        Rotation = 90,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromHex("#FFFFFF")),
            ColorSequenceKeypoint.new(0.3, Color3.fromHex("#DCE6F5")),
            ColorSequenceKeypoint.new(0.47, Color3.fromHex("#8C9BB2")),
            ColorSequenceKeypoint.new(0.5, Color3.fromHex("#2B3648")),
            ColorSequenceKeypoint.new(0.53, Color3.fromHex("#EAF2FF")),
            ColorSequenceKeypoint.new(0.78, Color3.fromHex("#A9B8CF")),
            ColorSequenceKeypoint.new(1, Color3.fromHex("#F5F8FF")),
        }),
        Parent = label,
    })
    if animate and AnimOn then
        g.Offset = Vector2.new(0, -0.18)
        local tw = TweenService:Create(
            g,
            TweenInfo.new(3.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
            { Offset = Vector2.new(0, 0.18) }
        )
        tw:Play()
        table.insert(AnimTweens, tw)
    end
    return label
end
local function Stop(o)
    local b = ActiveTweens[o]
    if b then
        for _, e in pairs(b) do
            e.tw:Cancel()
        end
        table.clear(b)
    end
end
local function Launch(o, bucket, info, props)
    local tw = TweenService:Create(o, info, props)
    local e = { tw = tw, props = props, info = info }
    for k in pairs(props) do
        bucket[k] = e
    end
    tw.Completed:Connect(function()
        for k in pairs(props) do
            if bucket[k] == e then
                bucket[k] = nil
            end
        end
    end)
    tw:Play()
    return tw
end
local function Tween(o, t, props, style, dir)
    local bucket = ActiveTweens[o]
    if not bucket then
        bucket = {}
        ActiveTweens[o] = bucket
    end
    local rest
    for k in pairs(props) do
        local e = bucket[k]
        if e then
            e.tw:Cancel()
            for pk, pv in pairs(e.props) do
                if bucket[pk] == e then
                    bucket[pk] = nil
                    if props[pk] == nil then
                        rest = rest or {}
                        local g = rest[e]
                        if not g then
                            g = {}
                            rest[e] = g
                        end
                        g[pk] = pv
                    end
                end
            end
        end
    end
    if not t or t <= 0 or not CanAnimate() then
        for k, v in pairs(props) do
            o[k] = v
        end
        if rest then
            for _, g in pairs(rest) do
                for k, v in pairs(g) do
                    o[k] = v
                end
            end
        end
        return nil
    end
    local tw = Launch(o, bucket, TweenInfo.new(t, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
    if rest then
        for e, g in pairs(rest) do
            Launch(o, bucket, e.info, g)
        end
    end
    return tw
end
local function SlideIn(obj, fades, delay, dx, dur)
    local home = obj.Position
    local bases = {}
    for i, f in ipairs(fades) do
        bases[i] = f[1][f[2]]
        f[1][f[2]] = 1
    end
    local sign = dx < 0 and -1 or 1
    obj.Position = UDim2.new(home.X.Scale + sign, home.X.Offset + dx, home.Y.Scale, home.Y.Offset)
    local state = { done = false, tws = {} }
    state.thread = task.delay(delay, function()
        if state.done then
            return
        end
        obj.Position = UDim2.new(home.X.Scale, home.X.Offset + dx, home.Y.Scale, home.Y.Offset)
        local move = TweenService:Create(obj, TweenInfo.new(dur, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = home })
        move.Completed:Connect(function()
            state.done = true
        end)
        state.tws[1] = move
        move:Play()
        for i, f in ipairs(fades) do
            local tw = TweenService:Create(f[1], TweenInfo.new(dur * 0.85, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { [f[2]] = bases[i] })
            state.tws[#state.tws + 1] = tw
            tw:Play()
        end
    end)
    return function()
        if state.done then
            return
        end
        state.done = true
        pcall(task.cancel, state.thread)
        for _, tw in ipairs(state.tws) do
            tw:Cancel()
        end
        obj.Position = home
        for i, f in ipairs(fades) do
            f[1][f[2]] = bases[i]
        end
    end
end
local function FitText(label, minSize, scaleFn)
    minSize = minSize or 9
    local base = label.TextSize
    local busy = false
    local pending = false
    local lastW, lastText
    local function fit()
        if busy then
            return
        end
        local w = label.AbsoluteSize.X
        if w <= 0 then
            return
        end
        w = w / math.max(scaleFn and scaleFn() or 1, 0.01)
        local text = label.RichText and Plain(label.Text) or label.Text
        if lastText == text and lastW and math.abs(lastW - w) < 1.5 then
            return
        end
        lastW, lastText = w, text
        busy = true
        local function width(sz)
            return TextService:GetTextSize(text, sz, label.Font, Vector2.new(10000, 1000)).X
        end
        local size = base
        while size > minSize and width(size) > w do
            size = size - 1
        end
        if label.TextSize ~= size then
            label.TextSize = size
        end
        local trunc = width(size) > w and Enum.TextTruncate.AtEnd or Enum.TextTruncate.None
        if label.TextTruncate ~= trunc then
            label.TextTruncate = trunc
        end
        busy = false
    end
    local function schedule()
        if pending then
            return
        end
        pending = true
        task.defer(function()
            pending = false
            fit()
        end)
    end
    label:GetPropertyChangedSignal("Text"):Connect(schedule)
    label:GetPropertyChangedSignal("AbsoluteSize"):Connect(schedule)
    task.defer(fit)
end
local function Corner(o, r)
    return New("UICorner", { CornerRadius = UDim.new(0, r), Parent = o })
end
local function Stroke(o, tr, th)
    return New("UIStroke", {
        Color = Theme.Border,
        Transparency = tr or 0.9,
        Thickness = th or 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = o,
    })
end
local function FadeImage(img)
    local st = { armed = true, ready = false, tok = 0 }
    img.ImageTransparency = 1
    local function show()
        if st.armed and st.ready and img.Parent then
            Tween(img, 0.5, { ImageTransparency = 0 }, Enum.EasingStyle.Quint)
        end
    end
    function st.watch()
        st.ready = false
        if st.armed then
            Stop(img)
            img.ImageTransparency = 1
        end
        task.spawn(function()
            local waited = 0
            while img.Parent and waited < 10 and not (img.Image ~= "" and img.IsLoaded) do
                waited = waited + 0.1
                task.wait(0.1)
            end
            if not img.Parent then
                return
            end
            st.ready = true
            show()
        end)
    end
    function st.reveal(delay)
        st.tok = st.tok + 1
        local my = st.tok
        st.armed = false
        Stop(img)
        img.ImageTransparency = 1
        task.delay((delay or 0) + 0.12, function()
            if st.tok ~= my then
                return
            end
            st.armed = true
            show()
        end)
    end
    return st
end
local function Equalizer(parent, h)
    local holder = New("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(13, h), Parent = parent })
    local bars, tws = {}, {}
    local speeds, peaks = {0.42, 0.56, 0.48}, {1, 0.65, 0.85}
    local running = false
    local eq = { frame = holder }
    function eq.set(on)
        on = on == true and MotionEnabled
        if running == on then return end
        running = on
        if on and #bars == 0 then
            for i = 1, 3 do
                bars[i] = New("Frame", {
                    AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, (i - 1)*5, 1, 0),
                    Size = UDim2.fromOffset(3, 3), BackgroundColor3 = Theme.Accent,
                    BorderSizePixel = 0, Parent = holder,
                })
                Corner(bars[i], 1)
            end
        end
        for i, bar in ipairs(bars) do
            if tws[i] then tws[i]:Cancel(); tws[i] = nil end
            bar.Size = UDim2.fromOffset(3, 3)
            if on then
                local tw = TweenService:Create(bar,
                    TweenInfo.new(speeds[i], Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true, (i-1)*0.11),
                    {Size = UDim2.fromOffset(3, math.floor(h*peaks[i]))})
                tws[i] = tw; tw:Play()
            end
        end
    end
    holder.Destroying:Connect(function()
        for _, tw in pairs(tws) do tw:Cancel() end
        table.clear(tws)
    end)
    return eq
end
local function Safe(cb, ...)
    if type(cb) ~= "function" then
        return
    end
    local args = table.pack(...)
    task.spawn(function()
        local ok, err = pcall(cb, table.unpack(args, 1, args.n))
        if not ok and NexvyrLibrary.Debug then
            warn("[NEXVYRHUB] " .. tostring(err))
        end
    end)
end
local function ToKey(v)
    if typeof(v) == "EnumItem" then
        return v
    end
    if type(v) == "string" then
        local ok, k = pcall(function()
            return Enum.KeyCode[v]
        end)
        if ok and k then
            return k
        end
    end
    return Enum.KeyCode.Unknown
end
local function CopyText(text)
    local fn = setclipboard or toclipboard
    if fn then
        return (pcall(fn, tostring(text)))
    end
    return false
end
local function Hover(btn, base, over)
    btn.MouseEnter:Connect(function()
        Tween(btn, 0.12, { BackgroundColor3 = over })
    end)
    btn.MouseLeave:Connect(function()
        Tween(btn, 0.12, { BackgroundColor3 = base })
    end)
end
local function HoverEl(target, bg, base, over)
    local st = bg:FindFirstChildOfClass("UIStroke")
    target.MouseEnter:Connect(function()
        Tween(bg, 0.12, { BackgroundColor3 = over })
        if st then
            Tween(st, 0.14, { Transparency = 0.55 })
        end
    end)
    target.MouseLeave:Connect(function()
        Tween(bg, 0.16, { BackgroundColor3 = base })
        if st then
            Tween(st, 0.18, { Transparency = 0.88 })
        end
    end)
end
local function SinkOn()
    ContextActionService:BindActionAtPriority("NexvyrSink", function()
        return Enum.ContextActionResult.Sink
        end, false, Enum.ContextActionPriority.High.Value, Enum.UserInputType.MouseMovement, Enum.UserInputType.Touch)
end
local function SinkOff()
    pcall(function()
        ContextActionService:UnbindAction("NexvyrSink")
    end)
end
local function AttachGlow() end
local IconsLib
do
    local ICONS_CACHE = "NexvyrHub_IconsCache.lua"
    local function tryLoad(code)
        if type(code) ~= "string" or #code == 0 then
            return nil
        end
        local fn = loadstring(code)
        if not fn then
            return nil
        end
        local ok, res = pcall(fn)
        if ok and type(res) == "table" and type(res.Icon) == "function" then
            return res
        end
        return nil
    end
    if isfile and readfile then
        local okF, exists = pcall(isfile, ICONS_CACHE)
        if okF and exists then
            local okR, code = pcall(readfile, ICONS_CACHE)
            if okR then
                IconsLib = tryLoad(code)
            end
        end
    end
    if not IconsLib then
        for _, url in ipairs({
            "https://raw.githubusercontent.com/Footagesus/Icons/main/Main-v2.lua",
            "https://raw.githubusercontent.com/Footagesus/Icons/main/Main.lua",
        }) do
            local okG, code = pcall(function()
                return game:HttpGet(url)
            end)
            if okG then
                local res = tryLoad(code)
                if res then
                    IconsLib = res
                    if writefile then
                        pcall(writefile, ICONS_CACHE, code)
                    end
                    break
                end
            end
        end
    end
    if IconsLib then
        pcall(function()
            if IconsLib.SetIconsType then
                IconsLib.SetIconsType("lucide")
            end
        end)
    end
end
local ImageCache = {}
local ImagePending = {}
local IconCache = {}
local function Hash(s)
    local h = 5381
    for i = 1, #s do
        h = (h * 33 + s:byte(i)) % 4294967296
    end
    return string.format("%08x", h)
end
local function ImageExt(data)
    if data:sub(1, 4) == "\137PNG" then
        return "png"
    elseif data:sub(1, 3) == "\255\216\255" then
        return "jpg"
    elseif data:sub(1, 4) == "RIFF" and data:sub(9, 12) == "WEBP" then
        return "webp"
    elseif data:sub(1, 3) == "GIF" then
        return "gif"
    end
    return "png"
end
local function HttpBody(url)
    local req = request or http_request or (syn and syn.request) or (http and http.request)
    if req then
        local ok, res = pcall(req, { Url = url, Method = "GET" })
        if ok and type(res) == "table" and type(res.Body) == "string" and #res.Body > 0 then
            return res.Body
        end
    end
    local ok, body = pcall(function()
        return game:HttpGet(url)
    end)
    if ok and type(body) == "string" and #body > 0 then
        return body
    end
    return nil
end
local function FileAsset(path)
    local getAsset = getcustomasset or getsynasset
    if not getAsset then
        return nil
    end
    local ok, res = pcall(getAsset, path)
    if ok and type(res) == "string" and res ~= "" then
        return res
    end
    return nil
end
local function ResolveImage(src, onReady)
    if type(src) == "number" then
        return "rbxassetid://" .. tostring(math.floor(src))
    end
    if type(src) ~= "string" then
        return nil, false
    end
    src = src:match("^%s*(.-)%s*$")
    if src == "" then
        return nil, false
    end
    if src:match("^%d+$") then
        return "rbxassetid://" .. src
    end
    if src:match("^rbx%a*://") then
        return src
    end
    local lower = src:lower()
    if lower:match("^https?://[%w%.%-]*roblox%.com/") then
        return src
    end
    if lower:match("^https?://") then
        if ImageCache[src] then
            return ImageCache[src]
        end
        if not (writefile and (getcustomasset or getsynasset)) then
            return nil, false
        end
        local list = ImagePending[src]
        if list then
            if onReady then
                table.insert(list, onReady)
            end
            return nil, true
        end
        list = {}
        if onReady then
            table.insert(list, onReady)
        end
        ImagePending[src] = list
        task.spawn(function()
            local asset
            local body = HttpBody(src)
            if body then
                local folder = "NexvyrHub_Images"
                pcall(function()
                    if makefolder and isfolder and not isfolder(folder) then
                        makefolder(folder)
                    end
                end)
                local path = folder .. "/" .. Hash(src) .. "." .. ImageExt(body)
                if pcall(writefile, path, body) then
                    asset = FileAsset(path)
                end
            end
            ImagePending[src] = nil
            if asset then
                ImageCache[src] = asset
                for _, cb in ipairs(list) do
                    pcall(cb, asset)
                end
            end
        end)
        return nil, true
    end
    if isfile and (src:find("[/\\]") or src:match("%.%a%a%a%a?$")) then
        local okf, exists = pcall(isfile, src)
        if okf and exists then
            local asset = FileAsset(src)
            if asset then
                return asset
            end
        end
    end
    return nil, false
end
local function SetImage(img, src)
    local asset, pending = ResolveImage(src, function(res)
        pcall(function()
            img.Image = res
        end)
    end)
    if asset then
        img.Image = asset
        return true
    end
    return pending == true
end
NexvyrLibrary.ResolveImage = ResolveImage
function NexvyrLibrary:SetImage(img, src)
    return SetImage(img, src)
end

local AssetCache, AssetPending = ImageCache, ImagePending
local AssetQueue, AssetRunning = {}, 0
local function Thumbnail(id, size)
    return "rbxthumb://type=Asset&id=" .. id .. "&w=" .. size .. "&h=" .. size
end
local function PumpAssets()
    while AssetRunning < 2 and #AssetQueue > 0 do
        local job = table.remove(AssetQueue, 1)
        AssetRunning = AssetRunning + 1
        task.spawn(function()
            local ok, url, resolved = pcall(job.Work)
            AssetRunning = AssetRunning - 1
            job.Done(ok and url or nil, ok and resolved or false)
            PumpAssets()
        end)
    end
end
local function LoadImageId(src, onReady)
    local id = tostring(src or ""):match("^%s*(%d+)%s*$")
    if not id then
        local asset, pending = ResolveImage(src, onReady)
        if asset then onReady(asset) elseif not pending then onReady(src) end
        return
    end
    if AssetCache[id] then onReady(AssetCache[id]); return end
    if AssetPending[id] then
        table.insert(AssetPending[id], onReady)
        return
    end
    AssetPending[id] = { onReady }
    table.insert(AssetQueue, {
        Work = function()
            local direct = "rbxassetid://" .. id
            local provider = game:GetService("ContentProvider")
            local probe = Instance.new("ImageLabel")
            probe.Image = direct
            local success = false
            pcall(function()
                provider:PreloadAsync({probe}, function(_, status)
                    if status == Enum.AssetFetchStatus.Success then success = true end
                end)
            end)
            success = success or probe.IsLoaded
            probe:Destroy()
            if success then return direct, true end
            local ok, objects = pcall(function() return game:GetObjects(direct) end)
            local texture
            if ok and type(objects) == "table" then
                for _, object in ipairs(objects) do
                    if not texture then
                        if object:IsA("Decal") or object:IsA("Texture") then texture = object.Texture
                        elseif object:IsA("ImageLabel") or object:IsA("ImageButton") then texture = object.Image end
                        if texture == "" then texture = nil end
                    end
                    pcall(function() object:Destroy() end)
                end
            end
            return texture or Thumbnail(id, 420), texture ~= nil
        end,
        Done = function(url, resolved)
            local callbacks = AssetPending[id] or {}
            AssetPending[id] = nil
            url = url or Thumbnail(id, 420)
            if resolved then AssetCache[id] = url end
            for _, callback in ipairs(callbacks) do pcall(callback, url) end
        end,
    })
    PumpAssets()
end
NexvyrLibrary.LoadImageId = LoadImageId
local ValidImages = {}
local function CheckImage(url, onDone)
    local known = ValidImages[url]
    if known ~= nil then
        onDone(known)
        return
    end
    task.spawn(function()
        local ok = true
        local probe = Instance.new("ImageLabel")
        probe.Image = url
        local ran = pcall(function()
            game:GetService("ContentProvider"):PreloadAsync({ probe }, function(_, status)
                ok = status == Enum.AssetFetchStatus.Success
            end)
        end)
        probe:Destroy()
        if not ran then
            ok = true
        end
        ValidImages[url] = ok
        onDone(ok)
    end)
end
local function ApplyIcon(img, name)
    if type(name) ~= "string" and type(name) ~= "number" then
        return false
    end
    if name == "" then
        return false
    end
    local asset, pending = ResolveImage(name, function(res)
        pcall(function()
            img.Image = res
        end)
    end)
    if asset then
        img.Image = asset
        img.ImageColor3 = Color3.fromRGB(255, 255, 255)
        return true
    end
    if pending then
        img.ImageColor3 = Color3.fromRGB(255, 255, 255)
        return true
    end
    if type(name) ~= "string" or not IconsLib then
        return false
    end
    local cached = IconCache[name]
    if cached == nil then
        local function lookup(...)
            local args = table.pack(...)
            local ok, data = pcall(function()
                return IconsLib.Icon(table.unpack(args, 1, args.n))
            end)
            if ok and type(data) == "table" and data[1] then
                return data
            end
            return nil
        end
        local data = lookup(name)
        if not data then
            local kind, nm = name:match("^([%w%-_]+):(.+)$")
            if kind then
                data = lookup(nm, kind)
            end
        end
        IconCache[name] = data or false
        cached = IconCache[name]
    end
    if cached then
        img.Image = cached[1]
        local d = cached[2]
        if type(d) == "table" and d.ImageRectPosition then
            img.ImageRectOffset = d.ImageRectPosition
            img.ImageRectSize = d.ImageRectSize
        end
        return true
    end
    return false
end
local function DrawBar(parent, w, h, rot)
    return New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(w, h),
        Rotation = rot or 0,
        BackgroundColor3 = Theme.Text,
        BorderSizePixel = 0,
        Parent = parent,
        }, { New("UICorner", { CornerRadius = UDim.new(1, 0) }) })
end
local function DrawBox(parent, size, ox, oy)
    local b = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, ox or 0, 0.5, oy or 0),
        Size = UDim2.fromOffset(size, size),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Parent = parent,
    })
    Corner(b, 2)
    New("UIStroke", { Color = Theme.Text, Thickness = 1.4, Parent = b })
    return b
end
local function BuildIcon(holder, kind, px)
    for _, c in ipairs(holder:GetChildren()) do
        c:Destroy()
    end
    local names = {
        min = "minus",
        max = "maximize",
        restore = "minimize",
        close = "x",
        chevron = "chevron-down",
        copy = "copy",
        check = "check",
    }
    local size = px or 16
    local img = New("ImageLabel", {
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(size, size),
        ImageColor3 = Theme.Text,
        Parent = holder,
    })
    if ApplyIcon(img, names[kind]) then
        return
    end
    img:Destroy()
    if kind == "min" then
        DrawBar(holder, 11, 1.8)
    elseif kind == "max" then
        DrawBox(holder, 10)
    elseif kind == "restore" or kind == "copy" then
        DrawBox(holder, 8, 2, -2)
        DrawBox(holder, 8, -2, 2)
    elseif kind == "close" then
        DrawBar(holder, 14, 1.8, 45)
        DrawBar(holder, 14, 1.8, -45)
    elseif kind == "chevron" then
        local a = DrawBar(holder, 8, 2, 40)
        a.Position = UDim2.new(0.5, -3, 0.5, 0)
        local b = DrawBar(holder, 8, 2, -40)
        b.Position = UDim2.new(0.5, 3, 0.5, 0)
    elseif kind == "check" then
        local a = DrawBar(holder, 5, 1.8, 45)
        a.Position = UDim2.new(0.5, -3, 0.5, 1.5)
        local b = DrawBar(holder, 9, 1.8, -45)
        b.Position = UDim2.new(0.5, 1.5, 0.5, 0)
    end
end
function NexvyrLibrary:CreateWindow(cfg)
    cfg = cfg or {}
    table.clear(AnimTweens)
    MotionEnabled = cfg.Transitions ~= false and (cfg.Animations ~= false or cfg.Transitions == true)
    AnimOn = cfg.Animations == true and MotionEnabled
    Booting = true
    do
        local t = cfg.Theme
        if type(t) == "string" then
            t = NexvyrLibrary.Themes[t]
        end
        for k, v in pairs(NexvyrDefaultTheme) do
            Theme[k] = v
        end
        for k, v in pairs(t or {}) do
            Theme[k] = v
        end
        if typeof(cfg.Color) == "Color3" then
            Theme.Accent = cfg.Color
            Theme.Gold = cfg.Color
        end
    end
    for k, v in pairs(cfg.Fonts or {}) do
        Fonts[k] = v
    end
    local TopCfg = cfg.Topbar or {}
    local TopH = TopCfg.Height or 44
    local MacBtns = TopCfg.ButtonsType == "Mac"
    local ER = cfg.ElementsRadius or 12
    local TitleText = cfg.Title or "NEXVYRHUB"
    local AuthorText = cfg.Author
    if AuthorText == nil then
        AuthorText = "By 7.dui🇲🇽"
    end
    if AuthorText == false then
        AuthorText = ""
    end
    local DefaultFloat = "rbxthumb://type=Asset&id=140316387608545&w=420&h=420"
    local NexvyrStyle = cfg.Style == "Nexvyr" or cfg.Style == "Pegasus"
    local PhotoTabs = cfg.TabStyle == "Photo"
    local RedAccent = Color3.fromRGB(200, 22, 38)
    local NexvyrBackground = "https://raw.githubusercontent.com/nexvyrr/funds-/main/interfaz.jpg"
    local BackgroundSrc = cfg.Background
    if BackgroundSrc == nil then
        BackgroundSrc = NexvyrStyle and NexvyrBackground or "rbxthumb://type=Asset&id=140316387608545&w=420&h=420"
    end
    local BackgroundTr = cfg.BackgroundImageTransparency or (NexvyrStyle and 0 or 0.8)
    local DefaultSize = cfg.Size or UDim2.fromOffset(580, 460)
    local MinSize = cfg.MinSize or Vector2.new(560, 350)
    local MaxSize = cfg.MaxSize or Vector2.new(850, 560)
    local AutoScale = cfg.AutoScale ~= false
    local ToggleKey = cfg.ToggleKey or Enum.KeyCode.RightShift
    local NotifyPos = cfg.NotifyPosition or "BottomRight"
    local Window = {
        Tabs = {},
        Conns = {},
        Hidden = false,
        Maximized = false,
        Destroyed = false,
        NotificationsEnabled = cfg.Notifications ~= false,
        _cb = { Open = {}, Close = {}, Destroy = {} },
        _toggles = {},
        _dd = {},
        _booting = true,
        _deferOpen = cfg.DeferOpen == true,
        _lazyTabs = cfg.LazyTabs == true,
        _visibility = {},
    }
    function Window:SetNotifications(enabled)
        Window.NotificationsEnabled = enabled ~= false
    end
    pcall(function()
        for _, p in ipairs({ CoreGui, LocalPlayer:FindFirstChild("PlayerGui") }) do
            local old = p and p:FindFirstChild("NEXVYRHUB_UI")
            if old then
                old:Destroy()
            end
        end
        if gethui then
            local old = gethui():FindFirstChild("NEXVYRHUB_UI")
            if old then
                old:Destroy()
            end
        end
    end)
    local Gui = New("ScreenGui", {
        Name = "NEXVYRHUB_UI",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        DisplayOrder = 999,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    })
    local okParent = pcall(function()
        Gui.Parent = (gethui and gethui()) or CoreGui
    end)
    if not okParent or not Gui.Parent then
        Gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
    end
    Window.Gui = Gui
    NexvyrLibrary.LastWindow = Window
    local function Conn(signal, fn)
        local c = signal:Connect(fn)
        table.insert(Window.Conns, c)
        return c
    end
    local function Fire(k)
        for _, cb in ipairs(Window._cb[k]) do
            Safe(cb)
        end
    end
    local function SetAnims(on)
        for _, tw in ipairs(AnimTweens) do
            if on then
                tw:Play()
            else
                tw:Pause()
            end
        end
    end
    local function BindDrag(handle, canStart, onStart, onMove, onEnd)
        local dragging = false
        local startPos
        handle.InputBegan:Connect(function(input)
            if
                input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch
                then
                if canStart and not canStart() then
                    return
                end
                dragging = true
                startPos = input.Position
                SinkOn()
                if onStart then
                    onStart(input.Position)
                end
                local c
                c = input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        dragging = false
                        SinkOff()
                        c:Disconnect()
                        if onEnd then
                            onEnd()
                        end
                    end
                end)
            end
        end)
        Conn(UserInputService.InputChanged, function(input)
            if
                dragging
                and (
                    input.UserInputType == Enum.UserInputType.MouseMovement
                    or input.UserInputType == Enum.UserInputType.Touch
                )
                then
                onMove(input.Position - startPos, input.Position)
            end
        end)
    end
    local Root = New("Frame", {
        Name = "NexvyrRoot",
        Visible = not Window._deferOpen,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = DefaultSize,
        BackgroundTransparency = 1,
        Parent = Gui,
    })
    local UIS = New("UIScale", { Scale = 1, Parent = Root })
    local function Fit()
        if not AutoScale or Window.Maximized or Window.Destroyed then
            return
        end
        local vp = Gui.AbsoluteSize
        if vp.X <= 0 or vp.Y <= 0 then
            return
        end
        local w, h = Root.Size.X.Offset, Root.Size.Y.Offset
        UIS.Scale = math.clamp(math.min((vp.X - 16) / math.max(w, 1), (vp.Y - 72) / math.max(h, 1)), 0.45, 1)
    end
    Conn(Gui:GetPropertyChangedSignal("AbsoluteSize"), Fit)
    task.defer(Fit)
    local function FitLabel(l, m)
        FitText(l, m, function()
            return UIS.Scale
        end)
    end
    local SHADOW, PILL = 0.58, 0.88
    local Shadow = New("ImageLabel", {
        Name = "NexvyrShadow",
        BackgroundTransparency = 1,
        Image = "rbxassetid://6014261993",
        ImageColor3 = Color3.new(0, 0, 0),
        ImageTransparency = 1,
        ScaleType = Enum.ScaleType.Slice,
        SliceCenter = Rect.new(49, 49, 450, 450),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 2),
        Size = UDim2.new(1, 24, 1, 24),
        ZIndex = 0,
        Parent = Root,
    })
    local Main = New("CanvasGroup", {
        Name = "NexvyrMain",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Theme.Bg,
        BorderSizePixel = 0,
        GroupTransparency = 1,
        Active = true,
        ZIndex = 1,
        Parent = Root,
    })
    Corner(Main, cfg.Radius or 16)
    local MainStroke = New("UIStroke", {
        Color = Theme.Text,
        Thickness = 1.2,
        Transparency = 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = Main,
    })
    local MainStrokeGradient = New("UIGradient", {
        Rotation = 45,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Theme.Off),
            ColorSequenceKeypoint.new(0.5, Theme.Border),
            ColorSequenceKeypoint.new(1, Theme.Off),
        }),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.45),
            NumberSequenceKeypoint.new(0.35, 0.92),
            NumberSequenceKeypoint.new(0.65, 0.94),
            NumberSequenceKeypoint.new(1, 0.55),
        }),
        Parent = MainStroke,
    })
    if AnimOn then
        local tw = TweenService:Create(
            MainStrokeGradient,
            TweenInfo.new(7, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1, false, 0),
            { Rotation = 405 }
        )
        tw:Play()
        table.insert(AnimTweens, tw)
    end
    local borderStrokes = {}
    if NexvyrStyle then
        MainStroke.Enabled = false
        local function travelingBorder(thickness, base, peak)
            local stroke = New("UIStroke", {
                Color = RedAccent,
                Thickness = thickness,
                Transparency = 0,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                Parent = Main,
            })
            local grad = New("UIGradient", {
                Rotation = 0,
                Color = ColorSequence.new(RedAccent),
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, base),
                    NumberSequenceKeypoint.new(0.1, peak),
                    NumberSequenceKeypoint.new(0.22, base),
                    NumberSequenceKeypoint.new(0.5, base),
                    NumberSequenceKeypoint.new(0.6, peak),
                    NumberSequenceKeypoint.new(0.72, base),
                    NumberSequenceKeypoint.new(1, base),
                }),
                Parent = stroke,
            })
            local tw = TweenService:Create(
                grad,
                TweenInfo.new(5, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1, false, 0),
                { Rotation = 360 }
            )
            tw:Play()
            table.insert(AnimTweens, tw)
            table.insert(borderStrokes, stroke)
            return stroke
        end
        travelingBorder(7, 1, 0.55)
        travelingBorder(1.8, 0.9, 0)
    end
    local Ambient
    if cfg.Ambient ~= false then
        Ambient = New("Frame", {
            Name = "NexvyrAmbient",
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            ClipsDescendants = true,
            ZIndex = 0,
            Parent = Main,
        })
        local function Glow(cx, cy, color, dia, strength)
            local layers = 6
            local tr = 1 - strength / layers
            for k = 0, layers - 1 do
                local d = dia * math.sqrt(1 - k / layers)
                New("Frame", {
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromScale(cx, cy),
                    Size = UDim2.fromOffset(d, d),
                    BackgroundColor3 = color,
                    BackgroundTransparency = tr,
                    BorderSizePixel = 0,
                    Parent = Ambient,
                    }, { New("UICorner", { CornerRadius = UDim.new(1, 0) }) })
            end
        end
        Glow(0.08, 1.1, Theme.Off, 560, 0.5)
        Glow(0.98, -0.1, Theme.Off, 420, 0.34)
    end
    local BgImage = New("ImageLabel", {
        Name = "NexvyrBackground",
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Image = "",
        ImageTransparency = BackgroundTr,
        ScaleType = Enum.ScaleType.Crop,
        ZIndex = 0,
        Visible = false,
        Parent = Main,
    })
    local backgroundSource, backgroundToken = nil, 0
    local BgLocked = false
    function Window:SetBackgroundTransparency(tr)
        if BgLocked then return end
        BgImage.ImageTransparency = tr
    end
    function Window:SetBackground(src, tr)
        if Window.Destroyed or BgLocked then return end
        if tr ~= nil then self:SetBackgroundTransparency(tr) end
        local id = tostring(src or ""):match("^%s*(%d+)%s*$")
        local key = id or src
        if backgroundSource == key then return end
        backgroundSource = key
        backgroundToken = backgroundToken + 1
        local token = backgroundToken
        if not src or src == "" then
            BgImage.Visible = false
            BgImage.Image = ""
            return
        end
        local function apply(asset)
            if Window.Destroyed or token ~= backgroundToken or not BgImage.Parent then return end
            if type(asset) ~= "string" or asset == "" then return end
            if BgImage.Image ~= asset then BgImage.Image = asset end
            BgImage.Visible = true
        end
        if id then
            if AssetCache[id] then
                apply(AssetCache[id])
            else
                apply(Thumbnail(id, 420))
                LoadImageId(id, apply)
            end
        else
            local asset, pending = ResolveImage(src, apply)
            if asset then apply(asset) elseif not pending then backgroundSource = nil end
        end
    end
    Window:SetBackground(BackgroundSrc)
    BgLocked = NexvyrStyle and cfg.AllowBackgroundChange ~= true
    local Bar = New("TextButton", {
        Name = "NexvyrDragBar",
        Text = "",
        AutoButtonColor = false,
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 1, 5),
        Size = UDim2.fromOffset(150, 26),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Parent = Root,
    })
    local Pill = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(84, 4),
        BackgroundColor3 = Theme.Text,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Parent = Bar,
    })
    Corner(Pill, 2)
    Bar.MouseEnter:Connect(function()
        if not Window.Hidden then
            Tween(Pill, 0.12, { BackgroundTransparency = 0.6 })
        end
    end)
    Bar.MouseLeave:Connect(function()
        if not Window.Hidden then
            Tween(Pill, 0.16, { BackgroundTransparency = PILL })
        end
    end)
    local Top = New("Frame", {
        Name = "NexvyrTop",
        Size = UDim2.new(1, 0, 0, TopH),
        BackgroundTransparency = 1,
        Active = true,
        Parent = Main,
    })
    local TitleRow = New("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(16, 6),
        Size = UDim2.new(1, -140, 0, 18),
        Parent = Top,
    })
    New("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = TitleRow,
    })
    local TitleLabel = New("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(0, 0, 1, 0),
        AutomaticSize = Enum.AutomaticSize.X,
        Text = TitleText,
        RichText = true,
        Font = Fonts.Title,
        TextSize = 13,
        TextColor3 = Theme.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        LayoutOrder = 0,
        Parent = TitleRow,
    })
    Chrome(TitleLabel, true)
    local AuthorLabel = New("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(16, 25),
        Size = UDim2.new(1, -140, 0, 14),
        Text = AuthorText,
        RichText = true,
        Font = Fonts.Body,
        TextSize = 12,
        TextColor3 = Theme.Sub,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = Top,
    })
    FitLabel(AuthorLabel, 9)
    local IconSz = cfg.IconSize or 22
    local HeaderIcon
    if cfg.Icon then
        HeaderIcon = New("ImageLabel", {
            BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, MacBtns and 82 or 16, 0.5, 0),
            Size = UDim2.fromOffset(IconSz, IconSz),
            ImageColor3 = Theme.Text,
            Parent = Top,
        })
        if ApplyIcon(HeaderIcon, cfg.Icon) then
            local ci = tostring(cfg.Icon)
            if ci:find("rbx") or ci:match("^%d+$") then
                Corner(HeaderIcon, cfg.IconRadius or 7)
            end
        else
            HeaderIcon:Destroy()
            HeaderIcon = nil
        end
    end
    local hx0 = MacBtns and 82 or 16
    local hx = HeaderIcon and (hx0 + IconSz + 10) or hx0
    local function RefreshHeader()
        local has = AuthorLabel.Text ~= ""
        AuthorLabel.Visible = has
        TitleRow.Position = has and UDim2.fromOffset(hx, 6) or UDim2.fromOffset(hx, 0)
        TitleRow.Size = UDim2.new(1, -(hx + 124), 0, has and 18 or TopH)
        AuthorLabel.Position = UDim2.fromOffset(hx, 25)
        AuthorLabel.Size = UDim2.new(1, -(hx + 124), 0, 14)
    end
    RefreshHeader()
    New("Frame", {
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.fromScale(0, 1),
        Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = Theme.Text,
        BackgroundTransparency = 0.92,
        BorderSizePixel = 0,
        Parent = Top,
    })
    local Ctrls = New("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.fromOffset(92, 28),
        BackgroundTransparency = 1,
        Parent = Top,
    })
    New("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 4),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = Ctrls,
    })
    local function CtrlButton(order, kind, hoverColor, hoverTr)
        local b = New("TextButton", {
            Text = "",
            AutoButtonColor = false,
            Size = UDim2.fromOffset(28, 28),
            BackgroundColor3 = Theme.Text,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            LayoutOrder = order,
            Parent = Ctrls,
        })
        Corner(b, 8)
        local holder = New("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = b })
        BuildIcon(holder, kind)
        b.MouseEnter:Connect(function()
            b.BackgroundColor3 = hoverColor or Theme.Text
            Tween(b, 0.12, { BackgroundTransparency = hoverTr or 0.88 })
        end)
        b.MouseLeave:Connect(function()
            Tween(b, 0.12, { BackgroundTransparency = 1 })
        end)
        return b, holder
    end
    local BtnMin, BtnMax, BtnClose, MaxHolder
    if MacBtns then
        Ctrls.Visible = false
        local function dot(x, col)
            local b = New("TextButton", {
                Text = "",
                AutoButtonColor = false,
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, x, 0.5, 0),
                Size = UDim2.fromOffset(13, 13),
                BackgroundColor3 = col,
                BorderSizePixel = 0,
                Parent = Top,
            })
            Corner(b, 7)
            b.MouseEnter:Connect(function()
                Tween(b, 0.12, { BackgroundColor3 = col:Lerp(Color3.fromRGB(255, 255, 255), 0.25) })
            end)
            b.MouseLeave:Connect(function()
                Tween(b, 0.12, { BackgroundColor3 = col })
            end)
            return b
        end
        BtnClose = dot(16, Color3.fromRGB(255, 95, 87))
        BtnMin = dot(37, Color3.fromRGB(254, 188, 46))
        BtnMax = dot(58, Color3.fromRGB(40, 200, 64))
        MaxHolder = New("Frame", { Visible = false, Parent = Top })
    else
        BtnMin = CtrlButton(1, "min")
        BtnMax, MaxHolder = CtrlButton(2, "max")
        BtnClose = CtrlButton(3, "close", Theme.Danger, 0.7)
    end
    local tagCount = 0
    function Window:Tag(c)
        c = type(c) == "string" and { Title = c } or c or {}
        local col = c.Color or Theme.Text
        tagCount = tagCount + 1
        local chip = New("Frame", {
            Size = UDim2.fromOffset(0, 16),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundColor3 = col,
            BackgroundTransparency = 0.88,
            BorderSizePixel = 0,
            LayoutOrder = tagCount,
            Parent = TitleRow,
        })
        Corner(chip, 6)
        local cs = New("UIStroke", { Color = col, Transparency = 0.72, Thickness = 1, Parent = chip })
        New("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 7), Parent = chip })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 4),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = chip,
        })
        local ic
        local function setIcon(name)
            if ic then
                ic:Destroy()
                ic = nil
            end
            if not name then
                return
            end
            local img = New("ImageLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.fromOffset(11, 11),
                ImageColor3 = col,
                LayoutOrder = 1,
                Parent = chip,
            })
            if ApplyIcon(img, name) then
                ic = img
            else
                img:Destroy()
            end
        end
        setIcon(c.Icon)
        local l = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(0, 0, 1, 0),
            AutomaticSize = Enum.AutomaticSize.X,
            Text = c.Title or "TAG",
            Font = Fonts.Bold,
            TextSize = 9,
            TextColor3 = col,
            LayoutOrder = 2,
            Parent = chip,
        })
        local obj = {}
        function obj:SetTitle(t)
            l.Text = tostring(t or "")
        end
        function obj:SetColor(cc)
            col = cc
            chip.BackgroundColor3 = cc
            cs.Color = cc
            l.TextColor3 = cc
            if ic then
                ic.ImageColor3 = cc
            end
        end
        function obj:SetIcon(name)
            setIcon(name)
        end
        function obj:Set(t)
            if type(t) == "table" then
                if t.Title ~= nil then
                    obj:SetTitle(t.Title)
                end
                if t.Color then
                    obj:SetColor(t.Color)
                end
                if t.Icon ~= nil then
                    obj:SetIcon(t.Icon)
                end
            else
                obj:SetTitle(t)
            end
        end
        function obj:Destroy()
            chip:Destroy()
        end
        return obj
    end
    function Window:SetTitle(t)
        TitleLabel.Text = t or ""
    end
    function Window:SetAuthor(t)
        AuthorLabel.Text = t or ""
        RefreshHeader()
    end
    local SIDEBAR = cfg.SideBarWidth or 200
    local Body = New("Frame", {
        Position = UDim2.fromOffset(0, TopH),
        Size = UDim2.new(1, 0, 1, -TopH),
        BackgroundTransparency = 1,
        Parent = Main,
    })
    local TabList = New("ScrollingFrame", {
        Size = UDim2.new(0, SIDEBAR, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 0,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Parent = Body,
    })
    New("UIPadding", {
        PaddingTop = UDim.new(0, 8),
        PaddingBottom = UDim.new(0, 28),
        PaddingLeft = UDim.new(0, 8),
        PaddingRight = UDim.new(0, 8),
        Parent = TabList,
    })
    New("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder, Parent = TabList })
    New("Frame", {
        Position = UDim2.fromOffset(SIDEBAR, 0),
        Size = UDim2.new(0, 1, 1, 0),
        BackgroundColor3 = Theme.Text,
        BackgroundTransparency = 0.92,
        BorderSizePixel = 0,
        Parent = Body,
    })
    local Pages = New("Frame", {
        Position = UDim2.fromOffset(SIDEBAR + 1, 0),
        Size = UDim2.new(1, -(SIDEBAR + 1), 1, 0),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        Parent = Body,
    })
    if PhotoTabs then
        local sideShade = New("Frame", {
            Name = "NexvyrSideShade",
            Size = UDim2.new(0, SIDEBAR, 1, 0),
            BackgroundColor3 = Theme.Bg,
            BackgroundTransparency = 0,
            BorderSizePixel = 0,
            ZIndex = 0,
            Parent = Body,
        })
        New("UIGradient", {
            Rotation = 90,
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.2),
                NumberSequenceKeypoint.new(0.6, 0.55),
                NumberSequenceKeypoint.new(1, 0.7),
            }),
            Parent = sideShade,
        })
        if cfg.LogoText then
            local logoBox = New("Frame", {
                Name = "NexvyrLogo",
                Position = UDim2.fromOffset(16, 14),
                Size = UDim2.fromOffset(50, 50),
                BackgroundColor3 = Color3.fromRGB(14, 14, 16),
                BorderSizePixel = 0,
                ZIndex = 3,
                Parent = Body,
            })
            Corner(logoBox, 12)
            New("UIStroke", { Color = Theme.Text, Transparency = 0.9, Thickness = 1, Parent = logoBox })
            New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Text = cfg.LogoText,
                Font = Fonts.Serif,
                TextSize = 22,
                TextColor3 = Theme.Text,
                ZIndex = 4,
                Parent = logoBox,
            })
        end
    end
    New("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Theme.Panel,
        BorderSizePixel = 0,
        ZIndex = 0,
        Parent = Pages,
        }, { New("UIGradient", {
            Rotation = 90,
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.96),
                NumberSequenceKeypoint.new(1, 0.72),
            }),
        }) })
    New("Frame", {
        Size = UDim2.new(1, 0, 0, 14),
        BackgroundColor3 = Theme.Bg,
        BorderSizePixel = 0,
        ZIndex = 8,
        Parent = Pages,
        }, { New("UIGradient", {
            Rotation = 90,
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.15),
                NumberSequenceKeypoint.new(1, 1),
            }),
        }) })
    New("Frame", {
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.fromScale(0, 1),
        Size = UDim2.new(1, 0, 0, 28),
        BackgroundColor3 = Theme.Bg,
        BorderSizePixel = 0,
        ZIndex = 8,
        Parent = Pages,
        }, { New("UIGradient", {
            Rotation = 90,
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(1, 0.1),
            }),
        }) })
    local Grip = New("TextButton", {
        Name = "NexvyrResize",
        Text = "",
        AutoButtonColor = false,
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.fromScale(1, 1),
        Size = UDim2.fromOffset(36, 36),
        BackgroundTransparency = 1,
        ZIndex = 20,
        Parent = Main,
    })
    local GripClip = New("Frame", {
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -3, 1, -3),
        Size = UDim2.fromOffset(13, 13),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        ZIndex = 20,
        Parent = Grip,
    })
    local GripArc = New("Frame", {
        Position = UDim2.fromOffset(-11, -11),
        Size = UDim2.fromOffset(22, 22),
        BackgroundTransparency = 1,
        ZIndex = 20,
        Parent = GripClip,
    })
    Corner(GripArc, 11)
    local GripStroke = New("UIStroke", {
        Color = Theme.Text,
        Thickness = 1.6,
        Transparency = 0.6,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = GripArc,
    })
    Grip.MouseEnter:Connect(function()
        Tween(GripStroke, 0.12, { Transparency = 0.25 })
    end)
    Grip.MouseLeave:Connect(function()
        Tween(GripStroke, 0.16, { Transparency = 0.6 })
    end)
    local busy = false
    do
        local startSize, startPos
        BindDrag(Grip, function()
            return not Window.Maximized and not Window.Hidden and not busy
            end, function()
                startSize = Vector2.new(Root.Size.X.Offset, Root.Size.Y.Offset)
                startPos = Root.Position
                Tween(GripStroke, 0.12, { Transparency = 0.15 })
            end, function(d)
                local vp = Gui.AbsoluteSize
                local sc = UIS.Scale
                local w = math.clamp(startSize.X + d.X / sc, MinSize.X, math.max(MinSize.X, math.min(MaxSize.X, (vp.X - 20) / sc)))
                local h = math.clamp(startSize.Y + d.Y / sc, MinSize.Y, math.max(MinSize.Y, math.min(MaxSize.Y, (vp.Y - 70) / sc)))
                Root.Size = UDim2.fromOffset(w, h)
                Root.Position = UDim2.new(
                    startPos.X.Scale,
                    startPos.X.Offset + (w - startSize.X) * sc / 2,
                    startPos.Y.Scale,
                    startPos.Y.Offset + (h - startSize.Y) * sc / 2
                )
            end, function()
                Tween(GripStroke, 0.16, { Transparency = 0.6 })
        end)
    end
    do
        local startPos
        local function onStart()
            startPos = Root.Position
            Tween(Pill, 0.12, { BackgroundTransparency = 0.45 })
        end
        local function onMove(d)
            local vp = Gui.AbsoluteSize
            local sz = Root.AbsoluteSize
            local cx = startPos.X.Scale * vp.X + startPos.X.Offset + d.X
            local cy = startPos.Y.Scale * vp.Y + startPos.Y.Offset + d.Y
            local loX = 80 - sz.X / 2
            local hiX = math.max(loX, vp.X - 80 + sz.X / 2)
            local loY = sz.Y / 2 + 4
            local hiY = math.max(loY, vp.Y - 120 + sz.Y / 2)
            local fx = math.clamp(cx, loX, hiX)
            local fy = math.clamp(cy, loY, hiY)
            Root.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + d.X + (fx - cx),
                startPos.Y.Scale,
                startPos.Y.Offset + d.Y + (fy - cy)
            )
        end
        local function onEnd()
            Tween(Pill, 0.18, { BackgroundTransparency = PILL })
        end
        local function can()
            return not Window.Maximized and not Window.Hidden and not busy
        end
        BindDrag(Top, can, onStart, onMove, onEnd)
        BindDrag(Bar, can, onStart, onMove, onEnd)
    end
    local FloatCircle = cfg.FloatCircle == true
    local FLOAT_W = cfg.FloatWidth or (FloatCircle and 66 or 160)
    local FLOAT_H = cfg.FloatHeight or (FloatCircle and 66 or 40)
    local FloatBg = cfg.FloatImage or NexvyrBackground
    local GREY = Color3.fromRGB(200, 200, 206)
    local Float = New("CanvasGroup", {
        Name = "NexvyrFloat",
        Active = true,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0, 96),
        Size = UDim2.fromOffset(0, 0),
        BackgroundColor3 = Theme.Bg,
        BorderSizePixel = 0,
        GroupTransparency = 1,
        Visible = false,
        ZIndex = 5,
        Parent = Gui,
    })
    Corner(Float, FloatCircle and 999 or FLOAT_H)
    local floatGlow = New("ImageLabel", {
        BackgroundTransparency = 1,
        Image = "rbxassetid://6014261993",
        ImageColor3 = RedAccent,
        ImageTransparency = 0.5,
        ScaleType = Enum.ScaleType.Slice,
        SliceCenter = Rect.new(49, 49, 450, 450),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(1, 26, 1, 26),
        ZIndex = 0,
        Parent = Float,
    })
    local FloatGlowT = 0.5
    local floatBgImg = New("ImageLabel", {
        BackgroundColor3 = Theme.Bg,
        BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1),
        ScaleType = Enum.ScaleType.Crop,
        ImageTransparency = 0.15,
        ZIndex = 1,
        Parent = Float,
    })
    Corner(floatBgImg, FloatCircle and 999 or FLOAT_H)
    local floatShade = New("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Theme.Bg,
        BorderSizePixel = 0,
        ZIndex = 2,
        Parent = Float,
    })
    Corner(floatShade, FloatCircle and 999 or FLOAT_H)
    New("UIGradient", {
        Rotation = 0,
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.25),
            NumberSequenceKeypoint.new(1, 0.6),
        }),
        Parent = floatShade,
    })
    local floatStroke = New("UIStroke", {
        Color = Color3.new(1, 1, 1),
        Thickness = 1.4,
        Transparency = 0.1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = Float,
    })
    New("UIGradient", {
        Rotation = 0,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, RedAccent),
            ColorSequenceKeypoint.new(0.3, RedAccent),
            ColorSequenceKeypoint.new(0.6, GREY),
            ColorSequenceKeypoint.new(1, GREY),
        }),
        Parent = floatStroke,
    })
    local winIcon = New("ImageLabel", {
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 16, 0.5, 0),
        Size = UDim2.fromOffset(18, 18),
        ImageColor3 = Color3.new(1, 1, 1),
        ZIndex = 3,
        Parent = Float,
    })
    if not ApplyIcon(winIcon, cfg.FloatIconName or "app-window") then
        winIcon:Destroy()
        local win = New("Frame", {
            BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 16, 0.5, 0),
            Size = UDim2.fromOffset(18, 14),
            ZIndex = 3,
            Parent = Float,
        })
        Corner(win, 3)
        New("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 1.6, Parent = win })
        New("Frame", {
            Size = UDim2.new(1, 0, 0, 3),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BorderSizePixel = 0,
            ZIndex = 3,
            Parent = win,
        })
    end
    if FloatCircle then winIcon.Visible = false end
    local floatLabel = New("TextLabel", {
        BackgroundTransparency = 1,
        AnchorPoint = FloatCircle and Vector2.new(0.5, 0.5) or Vector2.new(0, 0),
        Position = FloatCircle and UDim2.fromScale(0.5, 0.5) or UDim2.fromOffset(44, 0),
        Size = FloatCircle and UDim2.new(1, -6, 1, -6) or UDim2.new(1, -80, 1, 0),
        Text = cfg.FloatText or "",
        Font = Fonts.Medium,
        TextSize = FloatCircle and 10 or 15,
        TextColor3 = Color3.new(1, 1, 1),
        TextXAlignment = FloatCircle and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left,
        TextWrapped = FloatCircle,
        ZIndex = 3,
        Parent = Float,
    })
    local chev = New("ImageLabel", {
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -14, 0.5, 0),
        Size = UDim2.fromOffset(14, 14),
        ImageColor3 = Color3.new(1, 1, 1),
        ZIndex = 3,
        Parent = Float,
    })
    if FloatCircle then chev.Visible = false end
    if not ApplyIcon(chev, "chevron-right") then
        chev:Destroy()
        New("TextLabel", {
            BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -12, 0.5, 0),
            Size = UDim2.fromOffset(14, 14),
            Text = ">",
            Font = Fonts.Bold,
            TextSize = 16,
            TextColor3 = Color3.new(1, 1, 1),
            ZIndex = 3,
            Parent = Float,
        })
    end
    local function setFloatBg(src)
        local asset, pending = ResolveImage(src, function(res)
            floatBgImg.Image = res
        end)
        if asset then
            floatBgImg.Image = asset
        elseif not pending then
            floatBgImg.Image = ""
        end
    end
    setFloatBg(FloatBg)
    function Window:SetFloatImage(src)
        if Window.Destroyed then
            return
        end
        setFloatBg(src or FloatBg)
    end
    function Window:SetFloatText(text)
        if Window.Destroyed then
            return
        end
        floatLabel.Text = tostring(text or "")
    end
    local TokenNames = {
        "Bg", "Panel", "Element", "ElementHover", "Off", "Text", "Sub", "Accent",
        "Gold", "Danger", "Success", "Warning", "Info", "Border", "Muted",
    }
    local RecolorProps = { "BackgroundColor3", "TextColor3", "ImageColor3", "BorderColor3", "TextStrokeColor3" }
    local function RecolorTree(map)
        if #map == 0 then
            return
        end
        local function find(c)
            for _, p in ipairs(map) do
                if p.from == c then
                    return p.to
                end
            end
        end
        local function sweep(o)
            for _, prop in ipairs(RecolorProps) do
                local ok, v = pcall(function()
                    return o[prop]
                end)
                if ok and typeof(v) == "Color3" then
                    local to = find(v)
                    if to then
                        pcall(function()
                            o[prop] = to
                        end)
                    end
                end
            end
            if o:IsA("UIStroke") then
                local to = find(o.Color)
                if to then
                    o.Color = to
                end
            elseif o:IsA("UIGradient") then
                local kps, changed = {}, false
                for i, kp in ipairs(o.Color.Keypoints) do
                    local to = find(kp.Value)
                    if to then
                        changed = true
                        kps[i] = ColorSequenceKeypoint.new(kp.Time, to)
                    else
                        kps[i] = kp
                    end
                end
                if changed then
                    o.Color = ColorSequence.new(kps)
                end
            end
        end
        sweep(Gui)
        for _, d in ipairs(Gui:GetDescendants()) do
            sweep(d)
        end
    end
    function Window:SetColors(t)
        if Window.Destroyed or type(t) ~= "table" then
            return
        end
        local map = {}
        for k, v in pairs(t) do
            if typeof(v) == "Color3" then
                if k == "Red" then
                    table.insert(map, { key = k, from = RedAccent, to = v })
                elseif table.find(TokenNames, k) then
                    table.insert(map, { key = k, from = Theme[k], to = v })
                end
            end
        end
        RecolorTree(map)
        for _, p in ipairs(map) do
            if p.key == "Red" then
                RedAccent = p.to
            else
                Theme[p.key] = p.to
            end
        end
    end
    function Window:GetColors()
        local out = { Red = RedAccent }
        for _, k in ipairs(TokenNames) do
            out[k] = Theme[k]
        end
        return out
    end
    function Window:SetTheme(name)
        local t = type(name) == "table" and name or NexvyrLibrary.Themes[name]
        if type(t) == "table" then
            Window:SetColors(t)
        end
    end
    function Window:SetEffects(e)
        if Window.Destroyed or type(e) ~= "table" then
            return
        end
        if e.Shadow ~= nil then
            SHADOW = e.Shadow == false and 1 or math.clamp(tonumber(e.Shadow) or SHADOW, 0, 1)
            if not Window.Hidden then
                Shadow.ImageTransparency = SHADOW
            end
        end
        if typeof(e.ShadowColor) == "Color3" then
            Shadow.ImageColor3 = e.ShadowColor
        end
        if e.Ambient ~= nil and Ambient then
            Ambient.Visible = e.Ambient ~= false
        end
        if e.FloatGlow ~= nil then
            FloatGlowT = math.clamp(tonumber(e.FloatGlow) or FloatGlowT, 0, 1)
            if Float.Visible then
                floatGlow.ImageTransparency = FloatGlowT
            end
        end
        if typeof(e.FloatGlowColor) == "Color3" then
            floatGlow.ImageColor3 = e.FloatGlowColor
        end
        if e.Stroke ~= nil then
            MainStroke.Enabled = e.Stroke ~= false
        end
        if tonumber(e.StrokeThickness) then
            MainStroke.Thickness = tonumber(e.StrokeThickness)
        end
        if tonumber(e.Radius) then
            local corner = Main:FindFirstChildOfClass("UICorner")
            if corner then
                corner.CornerRadius = UDim.new(0, tonumber(e.Radius))
            end
        end
    end
    local transitionId = 0
    local function beginTransition(maxTime)
        transitionId = transitionId + 1
        local id = transitionId
        busy = true
        task.delay(maxTime, function()
            if transitionId == id then
                busy = false
            end
        end)
        return id
    end
    local function endTransition(id)
        if transitionId == id then
            busy = false
        end
    end
    local function later(delay, fn)
        task.delay(delay, function()
            local ok, err = pcall(fn)
            if not ok then
                warn("[NEXVYRHUB] " .. tostring(err))
            end
        end)
    end
    local FLOAT_SMALL = UDim2.fromOffset(FLOAT_W * 0.6, FLOAT_H * 0.6)
    local function ShowFloat()
        Float.Visible = true
        Float.Size = FLOAT_SMALL
        Float.GroupTransparency = 1
        floatStroke.Transparency = 1
        floatGlow.ImageTransparency = 1
        Tween(Float, 0.32, { Size = UDim2.fromOffset(FLOAT_W, FLOAT_H), GroupTransparency = 0 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        Tween(floatStroke, 0.28, { Transparency = 0.1 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
        Tween(floatGlow, 0.32, { ImageTransparency = FloatGlowT }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
    end
    local function HideFloat()
        Tween(Float, 0.22, { Size = FLOAT_SMALL, GroupTransparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
        Tween(floatStroke, 0.18, { Transparency = 1 }, Enum.EasingStyle.Sine, Enum.EasingDirection.In)
        Tween(floatGlow, 0.18, { ImageTransparency = 1 }, Enum.EasingStyle.Sine, Enum.EasingDirection.In)
        later(0.23, function()
            if Window.Hidden then
                Float.Visible = false
            end
        end)
    end
    do
        local moved, startPos = false, nil
        BindDrag(Float, function()
            return not busy
            end, function()
                moved = false
                startPos = Float.Position
            end, function(d)
                if d.Magnitude > 6 then
                    moved = true
                end
                if moved then
                    local vp = Gui.AbsoluteSize
                    local cx = startPos.X.Scale * vp.X + startPos.X.Offset + d.X
                    local cy = startPos.Y.Scale * vp.Y + startPos.Y.Offset + d.Y
                    local fx = math.clamp(cx, 30, vp.X - 30)
                    local fy = math.clamp(cy, 30, vp.Y - 30)
                    Float.Position = UDim2.new(
                        startPos.X.Scale,
                        startPos.X.Offset + d.X + (fx - cx),
                        startPos.Y.Scale,
                        startPos.Y.Offset + d.Y + (fy - cy)
                    )
                end
            end, function()
                if not moved then
                    Window:Restore()
                end
        end)
    end
    local restPos, fadeBase
    local fadeBusy, fadeTok = false, 0
    local function CloseDropdowns()
        for _, d in ipairs(Window._dd) do
            if d:IsOpen() then
                d:Close(true)
            end
        end
    end
    local function StopFade()
        Stop(Root)
        Stop(UIS)
        Stop(Main)
        Stop(MainStroke)
        Stop(Shadow)
        Stop(Pill)
    end
    local function FadeIn(t)
        fadeTok = fadeTok + 1
        local tok = fadeTok
        local base = restPos or Root.Position
        fadeBase = base
        StopFade()
        Root.Position = UDim2.new(base.X.Scale, base.X.Offset, base.Y.Scale, base.Y.Offset + 22)
        Tween(Root, t, { Position = base }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
        Tween(Main, t * 0.8, { GroupTransparency = 0 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
        Tween(MainStroke, t * 0.8, { Transparency = 0 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
        Tween(Shadow, t, { ImageTransparency = SHADOW }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
        Tween(Pill, t, { BackgroundTransparency = PILL })
        fadeBusy = true
        task.delay(t + 0.03, function()
            if tok ~= fadeTok or Window.Destroyed then
                return
            end
            fadeBusy = false
            Main.GroupTransparency = 0
            MainStroke.Transparency = 0
            Shadow.ImageTransparency = SHADOW
            Root.Position = base
        end)
    end
    local function FadeOut(t)
        fadeTok = fadeTok + 1
        restPos = fadeBusy and fadeBase or Root.Position
        fadeBusy = false
        StopFade()
        Tween(Root, t, {
            Position = UDim2.new(restPos.X.Scale, restPos.X.Offset, restPos.Y.Scale, restPos.Y.Offset + 18),
            }, Enum.EasingStyle.Sine, Enum.EasingDirection.In)
        Tween(Main, t, { GroupTransparency = 1 }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
        Tween(MainStroke, t * 0.8, { Transparency = 1 }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
        Tween(Shadow, t, { ImageTransparency = 1 }, Enum.EasingStyle.Sine)
        Tween(Pill, t * 0.6, { BackgroundTransparency = 1 })
    end
    function Window:Minimize()
        if Window.Hidden or Window.Destroyed or busy then
            return
        end
        local id = beginTransition(1.2)
        Window.Hidden = true
        CloseDropdowns()
        Fire("Close")
        for _, t in ipairs(Window.Tabs) do
            if t._Visibility then
                pcall(t._Visibility, t)
            end
        end
        FadeOut(0.2)
        for _, st in ipairs(borderStrokes) do
            Tween(st, 0.2, { Transparency = 1 }, Enum.EasingStyle.Sine)
        end
        later(0.24, function()
            if transitionId ~= id or Window.Destroyed then
                return
            end
            StopFade()
            Main.GroupTransparency = 1
            MainStroke.Transparency = 1
            Shadow.ImageTransparency = 1
            Pill.BackgroundTransparency = 1
            for _, st in ipairs(borderStrokes) do
                Stop(st)
                st.Transparency = 1
                st.Enabled = false
            end
            if restPos then
                Root.Position = restPos
            end
            SetAnims(false)
            Root.Visible = false
            ShowFloat()
            later(0.34, function()
                endTransition(id)
            end)
        end)
    end
    function Window:Restore()
        if not Window.Hidden or Window.Destroyed or busy then
            return
        end
        local id = beginTransition(2)
        HideFloat()
        later(0.24, function()
            if transitionId ~= id or Window.Destroyed then
                return
            end
            Window.Hidden = false
            Root.Visible = true
            if Window.Maximized then
                Window.Maximized = false
                BuildIcon(MaxHolder, "max")
                Grip.Visible = true
                if Window.Prev then
                    Root.Size = Window.Prev.Size
                    restPos = Window.Prev.Pos
                    Root.Position = Window.Prev.Pos
                end
            end
            SetAnims(true)
            Fire("Open")
            for _, t in ipairs(Window.Tabs) do
                if t._Visibility then
                    pcall(t._Visibility, t)
                end
            end
            for _, st in ipairs(borderStrokes) do
                st.Enabled = true
                Tween(st, 0.3, { Transparency = 0 }, Enum.EasingStyle.Sine)
            end
            FadeIn(0.45)
            for _, t in ipairs(Window.Tabs) do
                if t.Selected then
                    pcall(t._Replay, t, 0.12)
                end
            end
            Window:_ReplayTabs()
            later(0.75, function()
                endTransition(id)
            end)
        end)
    end
    function Window:ToggleMaximize()
        if Window.Hidden or Window.Destroyed or busy then
            return
        end
        local tid = beginTransition(1)
        local vp = Gui.AbsoluteSize
        if not Window.Maximized then
            Window.Prev = { Size = Root.Size, Pos = Root.Position }
            Window.Maximized = true
            BuildIcon(MaxHolder, "restore")
            Grip.Visible = false
            local sc = UIS.Scale
            local h = math.max(MinSize.Y, (vp.Y - 110) / sc)
            Tween(Root, 0.32, {
                Size = UDim2.fromOffset((vp.X - 24) / sc, h),
                Position = UDim2.fromOffset(vp.X / 2, 60 + h * sc / 2),
                }, Enum.EasingStyle.Quint)
        else
            Window.Maximized = false
            BuildIcon(MaxHolder, "max")
            Grip.Visible = true
            Tween(Root, 0.32, { Size = Window.Prev.Size, Position = Window.Prev.Pos }, Enum.EasingStyle.Quint)
        end
        later(0.33, function()
            endTransition(tid)
        end)
    end
    Conn(UserInputService.InputBegan, function(input, gp)
        if not gp and ToggleKey and input.KeyCode == ToggleKey then
            if Window.Hidden then
                Window:Restore()
            else
                Window:Minimize()
            end
        end
    end)
    function Window:Destroy()
        if Window.Destroyed then
            return
        end
        Window.Destroyed = true
        for _, t in ipairs(Window._toggles) do
            pcall(function()
                if t:Get() then
                    t:Set(false)
                end
            end)
        end
        Fire("Destroy")
        SinkOff()
        for _, c in ipairs(Window.Conns) do
            pcall(function()
                c:Disconnect()
            end)
        end
        table.clear(Window.Conns)
        local function finalize()
            for _, tw in ipairs(AnimTweens) do
                pcall(function()
                    tw:Cancel()
                end)
            end
            table.clear(AnimTweens)
            pcall(function()
                Gui:Destroy()
            end)
            if NexvyrLibrary.LastWindow == Window then
                NexvyrLibrary.LastWindow = nil
            end
            for k, v in pairs(NexvyrDefaultTheme) do
                Theme[k] = v
            end
            table.clear(Window.Tabs)
            table.clear(Window._toggles)
            table.clear(Window._dd)
            for _, l in pairs(Window._cb) do
                table.clear(l)
            end
        end
        if Window.Hidden or not Root.Visible or not CanAnimate() then
            finalize()
            return
        end
        local T = 0.26
        HideFloat()
        local base = Root.Position
        Tween(Root, T, {
            Position = UDim2.new(base.X.Scale, base.X.Offset, base.Y.Scale, base.Y.Offset + 14),
            }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
        Tween(UIS, T, { Scale = UIS.Scale * 0.95 }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
        Tween(Main, T * 0.9, { GroupTransparency = 1 }, Enum.EasingStyle.Sine, Enum.EasingDirection.In)
        Tween(MainStroke, T * 0.7, { Transparency = 1 }, Enum.EasingStyle.Sine, Enum.EasingDirection.In)
        Tween(Shadow, T, { ImageTransparency = 1 }, Enum.EasingStyle.Sine)
        Tween(Pill, T * 0.6, { BackgroundTransparency = 1 })
        task.delay(T + 0.02, finalize)
    end
    local Overlay = New("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Active = true,
        Visible = false,
        ZIndex = 100,
        Parent = Main,
    })
    local currentDialog
    local function CloseDialog()
        if not currentDialog then
            return
        end
        local d = currentDialog
        currentDialog = nil
        Overlay.Active = false
        Tween(Overlay, 0.1, { BackgroundTransparency = 1 }, Enum.EasingStyle.Quad)
        Tween(d, 0.1, { GroupTransparency = 1, Position = UDim2.new(0.5, 0, 0.5, 6) }, Enum.EasingStyle.Quad)
        task.delay(0.11, function()
            d:Destroy()
            if not currentDialog then
                Overlay.Visible = false
            end
        end)
    end
    function Window:Dialog(c)
        c = c or {}
        if currentDialog then
            CloseDialog()
        end
        Overlay.Visible = true
        Overlay.Active = true
        Tween(Overlay, 0.14, { BackgroundTransparency = 0.5 }, Enum.EasingStyle.Quad)
        local D = New("CanvasGroup", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, 0, 0.5, 12),
            Size = UDim2.new(0, 300, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = Theme.Panel,
            BorderSizePixel = 0,
            GroupTransparency = 1,
            ZIndex = 101,
            Parent = Overlay,
        })
        Corner(D, 14)
        Stroke(D, 0.85)
        New("UIPadding", {
            PaddingTop = UDim.new(0, 16),
            PaddingBottom = UDim.new(0, 14),
            PaddingLeft = UDim.new(0, 14),
            PaddingRight = UDim.new(0, 14),
            Parent = D,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 10),
            SortOrder = Enum.SortOrder.LayoutOrder,
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
            Parent = D,
        })
        Chrome(New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = c.Title or "",
            RichText = true,
            Font = Fonts.Heading,
            TextSize = 14,
            TextColor3 = Theme.Text,
            TextWrapped = true,
            LayoutOrder = 1,
            ZIndex = 102,
            Parent = D,
        }))
        if c.Content and c.Content ~= "" then
            New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                Text = c.Content,
                RichText = true,
                Font = Fonts.Body,
                TextSize = 14,
                TextColor3 = Theme.Sub,
                TextWrapped = true,
                LayoutOrder = 2,
                ZIndex = 102,
                Parent = D,
            })
        end
        local btns = c.Buttons or { { Title = "OK", Primary = true } }
        local rowF = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 40),
            LayoutOrder = 3,
            ZIndex = 102,
            Parent = D,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            Padding = UDim.new(0, 8),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = rowF,
        })
        local n = #btns
        for i, b in ipairs(btns) do
            local base = b.Primary and Theme.Text or Color3.fromHex("#111113")
            local over = b.Primary and Color3.fromHex("#e6e8ec") or Color3.fromHex("#1d1e22")
            local bt = New("TextButton", {
                Text = b.Title or "OK",
                AutoButtonColor = false,
                Size = UDim2.new(1 / n, -(8 * (n - 1)) / n, 1, 0),
                BackgroundColor3 = base,
                BorderSizePixel = 0,
                Font = Fonts.Bold,
                TextSize = 15,
                TextColor3 = b.Primary and Theme.Bg or Theme.Text,
                LayoutOrder = i,
                ZIndex = 102,
                Parent = rowF,
            })
            Corner(bt, 9)
            Hover(bt, base, over)
            bt.MouseButton1Click:Connect(function()
                CloseDialog()
                Safe(b.Callback)
            end)
        end
        currentDialog = D
        Tween(D, 0.18, { GroupTransparency = 0, Position = UDim2.fromScale(0.5, 0.5) }, Enum.EasingStyle.Quint)
    end
    BtnClose.MouseButton1Click:Connect(function()
        Window:Dialog({
            Title = "¿Quieres cerrar la interfaz?",
            Buttons = {
                { Title = "No" },
                {
                    Title = "Si",
                    Primary = true,
                    Callback = function()
                        Window:Destroy()
                    end,
                },
            },
        })
    end)
    BtnMin.MouseButton1Click:Connect(function()
        Window:Minimize()
    end)
    BtnMax.MouseButton1Click:Connect(function()
        Window:ToggleMaximize()
    end)
    local NP = string.lower(NotifyPos)
    local isBottom = NP:find("bottom") ~= nil
    local isRight = NP:find("right") ~= nil
    local isLeft = NP:find("left") ~= nil
    local isCenter = not isRight and not isLeft
    local NW = 232
    local edgeY = isBottom and (UserInputService.TouchEnabled and 96 or 24) or 66
    local NotifyHolder = New("Frame", {
        Name = "NexvyrNotifications",
        AnchorPoint = Vector2.new(isRight and 1 or (isLeft and 0 or 0.5), isBottom and 1 or 0),
        Position = UDim2.new(
            isRight and 1 or (isLeft and 0 or 0.5),
            isRight and -14 or (isLeft and 14 or 0),
            isBottom and 1 or 0,
            isBottom and -edgeY or edgeY
        ),
        Size = UDim2.new(0, NW, 1, -(edgeY + 20)),
        BackgroundTransparency = 1,
        ZIndex = 50,
        Parent = Gui,
    })
    New("UIListLayout", {
        VerticalAlignment = isBottom and Enum.VerticalAlignment.Bottom or Enum.VerticalAlignment.Top,
        HorizontalAlignment = isRight and Enum.HorizontalAlignment.Right
        or (isLeft and Enum.HorizontalAlignment.Left or Enum.HorizontalAlignment.Center),
        Padding = UDim.new(0, 0),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = NotifyHolder,
    })
    local notifyOrder = 0
    local activeToasts = {}
    local typeInfo = {
        info = { color = Theme.Info, icons = { "info" } },
        success = { color = Theme.Success, icons = { "check", "circle-check" } },
        warning = { color = Theme.Warning, icons = { "triangle-alert", "alert-triangle" } },
        error = { color = Theme.Danger, icons = { "circle-x", "x-circle", "x" } },
    }
    local function slideOffset()
        if isCenter then
            return UDim2.new(0, 0, 0, isBottom and 30 or -30)
        end
        return UDim2.new(isRight and 0.4 or -0.4, 0, 0, 0)
    end
    function Window:Notify(n)
        if not Window.NotificationsEnabled then
            return { Close = function() end }
        end
        n = type(n) == "string" and { Title = n } or n or {}
        local info = typeInfo[string.lower(tostring(n.Type or ""))]
        local accent = n.Color or (info and info.color) or Theme.Text
        local dur = n.Duration or 4
        local titleText = n.Title or "NEXVYRHUB"
        local contentText = n.Content or ""
        local TW = NW - 42 - 28
        local tH = TextService:GetTextSize(Plain(titleText), 12, Fonts.Bold, Vector2.new(TW, 1000)).Y
        local cH = 0
        if contentText ~= "" then
            cH = TextService:GetTextSize(Plain(contentText), 11, Fonts.Body, Vector2.new(TW, 1000)).Y
        end
        local H = math.max(42, 10 + tH + (cH > 0 and (3 + cH) or 0) + 15)
        notifyOrder = notifyOrder + 1
        local wrap = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, H + 6),
            LayoutOrder = notifyOrder,
            Parent = NotifyHolder,
        })
        local card = New("CanvasGroup", {
            Position = slideOffset(),
            Size = UDim2.new(1, 0, 0, H),
            BackgroundColor3 = Theme.Panel,
            BorderSizePixel = 0,
            GroupTransparency = 1,
            Parent = wrap,
        })
        Corner(card, 11)
        Stroke(card, 0.88)
        New("Frame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = accent,
            BorderSizePixel = 0,
            ZIndex = 0,
            Parent = card,
            }, {
                New("UIGradient", {
                    Rotation = 0,
                    Transparency = NumberSequence.new({
                        NumberSequenceKeypoint.new(0, 0.92),
                        NumberSequenceKeypoint.new(0.55, 0.988),
                        NumberSequenceKeypoint.new(1, 1),
                    }),
                }),
        })
        Chrome(New("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(42, 10),
            Size = UDim2.fromOffset(TW, tH),
            Text = titleText,
            RichText = true,
            Font = Fonts.Bold,
            TextSize = 12,
            TextColor3 = Theme.Text,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Top,
            TextWrapped = true,
            ZIndex = 2,
            Parent = card,
        }))
        if cH > 0 then
            New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(42, 10 + tH + 3),
                Size = UDim2.fromOffset(TW, cH),
                Text = contentText,
                RichText = true,
                Font = Fonts.Body,
                TextSize = 11,
                TextColor3 = Theme.Sub,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Top,
                TextWrapped = true,
                ZIndex = 2,
                Parent = card,
            })
        end
        local chip = New("Frame", {
            Position = UDim2.fromOffset(10, math.floor((H - 6 - 24) / 2)),
            Size = UDim2.fromOffset(24, 24),
            BackgroundColor3 = accent,
            BackgroundTransparency = 0.88,
            BorderSizePixel = 0,
            ZIndex = 2,
            Parent = card,
        })
        Corner(chip, 8)
        New("UIStroke", {
            Color = accent,
            Transparency = 0.65,
            Thickness = 1,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            Parent = chip,
        })
        local img = New("ImageLabel", {
            BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(13, 13),
            ImageColor3 = accent,
            ZIndex = 3,
            Parent = chip,
        })
        local names = {}
        if n.Icon then
            table.insert(names, n.Icon)
        end
        for _, nm in ipairs(info and info.icons or { "bell" }) do
            table.insert(names, nm)
        end
        local okIcon = false
        for _, nm in ipairs(names) do
            if ApplyIcon(img, nm) then
                okIcon = true
                break
            end
        end
        if not okIcon then
            img:Destroy()
            New("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(7, 7),
                BackgroundColor3 = accent,
                BorderSizePixel = 0,
                ZIndex = 3,
                Parent = chip,
                }, { New("UICorner", { CornerRadius = UDim.new(1, 0) }) })
        end
        local xb = New("TextButton", {
            Text = "",
            AutoButtonColor = false,
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -6, 0, 6),
            Size = UDim2.fromOffset(18, 18),
            BackgroundColor3 = Theme.Text,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Visible = n.CanClose ~= false,
            ZIndex = 3,
            Parent = card,
        })
        Corner(xb, 6)
        local xh = New("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 3, Parent = xb })
        BuildIcon(xh, "close", 8)
        xb.MouseEnter:Connect(function()
            Tween(xb, 0.12, { BackgroundTransparency = 0.88 })
        end)
        xb.MouseLeave:Connect(function()
            Tween(xb, 0.12, { BackgroundTransparency = 1 })
        end)
        local closing = false
        local obj = {}
        local function Close()
            if closing then
                return
            end
            closing = true
            for i, t in ipairs(activeToasts) do
                if t == obj then
                    table.remove(activeToasts, i)
                    break
                end
            end
            Tween(card, 0.2, {
                GroupTransparency = 1,
                Position = slideOffset(),
                }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
            task.delay(0.21, function()
                if not wrap.Parent then
                    return
                end
                Tween(wrap, 0.18, { Size = UDim2.new(1, 0, 0, 0) })
                task.delay(0.19, function()
                    wrap:Destroy()
                end)
            end)
        end
        obj.Close = Close
        xb.MouseButton1Click:Connect(Close)
        table.insert(activeToasts, obj)
        if #activeToasts > 4 then
            activeToasts[1].Close()
        end
        Tween(card, 0.3, { GroupTransparency = 0, Position = UDim2.new(0, 0, 0, 0) }, Enum.EasingStyle.Quint)
        task.delay(dur, Close)
        return obj
    end
    local tabRc = {}
    function Window:_ReplayTabs()
        for _, cancel in ipairs(tabRc) do
            cancel()
        end
        table.clear(tabRc)
        if Window.Destroyed or Window.Hidden or not CanAnimate() then
            return
        end
        for i, t in ipairs(Window.Tabs) do
            if i > 12 then
                break
            end
            local fades = { { t._label, "TextTransparency" } }
            if t._icon then
                fades[2] = { t._icon, "ImageTransparency" }
            end
            for _, f in ipairs(t._fx or {}) do
                fades[#fades + 1] = f
            end
            tabRc[#tabRc + 1] = SlideIn(t._inner, fades, (i - 1) * 0.05, -22, 0.5)
        end
    end
    local tabOrder = 0
    local function NextOrder()
        tabOrder = tabOrder + 1
        return tabOrder
    end
    local function SelectTab(tab)
        if Window.Destroyed then return end
        for _, t in ipairs(Window.Tabs) do
            if t ~= tab then
                t:_Deselect()
            end
        end
        tab:_Select()
    end
    local GLASS = cfg.GlassTransparency or 0.3
    local NoteRefs = setmetatable({}, { __mode = "k" })
    local function NoteBox(parent, titleText, text, color, order)
        local box = New("Frame", {
            Name = "NexvyrNote",
            BackgroundColor3 = Theme.Bg,
            BackgroundTransparency = 0.35,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = order or 1,
            Visible = (text ~= nil and text ~= "") or (titleText ~= nil and titleText ~= ""),
            Parent = parent,
        })
        Corner(box, math.max(ER - 3, 6))
        Stroke(box, 0.92)
        New("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 8, 0.5, 0),
            Size = UDim2.new(0, 2, 1, -16),
            BackgroundColor3 = color or Theme.Gold,
            BackgroundTransparency = 0.15,
            BorderSizePixel = 0,
            Parent = box,
            }, { New("UICorner", { CornerRadius = UDim.new(1, 0) }) })
        local content = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Parent = box,
        })
        New("UIPadding", {
            PaddingTop = UDim.new(0, 9),
            PaddingBottom = UDim.new(0, 9),
            PaddingLeft = UDim.new(0, 20),
            PaddingRight = UDim.new(0, 12),
            Parent = content,
        })
        New("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder, Parent = content })
        local tl = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = titleText or "",
            RichText = true,
            Visible = titleText ~= nil and titleText ~= "",
            Font = Fonts.Medium,
            TextSize = 14,
            TextColor3 = Theme.Text,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = true,
            LayoutOrder = 1,
            Parent = content,
        })
        local label = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = text or "",
            RichText = true,
            Visible = text ~= nil and text ~= "",
            Font = Fonts.Body,
            TextSize = 13,
            TextColor3 = Theme.Sub,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = true,
            LineHeight = 1.1,
            LayoutOrder = 2,
            Parent = content,
        })
        return box, tl, label
    end
    local function ElementBase(tab, cfg, rightW, class, noLead)
        tab._order = tab._order + 1
        local slot = New("Frame", {
            Name = "NexvyrSlot",
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = tab._order,
            Parent = tab.Page,
        })
        slot:SetAttribute("NexSlot", true)
        local f = New(class or "Frame", {
            Name = cfg.Title or "Element",
            BackgroundColor3 = Theme.Element,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Parent = slot,
        })
        if class == "TextButton" then
            f.Text = ""
            f.AutoButtonColor = false
        end
        Corner(f, ER)
        local fstroke = Stroke(f, 0.84)
        if cfg.Glass ~= false then
            f.BackgroundTransparency = GLASS
            New("UIGradient", {
                Rotation = 90,
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 0),
                    NumberSequenceKeypoint.new(1, 0.22),
                }),
                Parent = f,
            })
            New("UIGradient", {
                Rotation = 90,
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 0),
                    NumberSequenceKeypoint.new(0.5, 0.55),
                    NumberSequenceKeypoint.new(1, 0.2),
                }),
                Parent = fstroke,
            })
        end
        New("UIPadding", {
            PaddingTop = UDim.new(0, 12),
            PaddingBottom = UDim.new(0, 12),
            PaddingLeft = UDim.new(0, 14),
            PaddingRight = UDim.new(0, 14),
            Parent = f,
        })
        New("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder, Parent = f })
        local row = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = 1,
            Parent = f,
        })
        New("UISizeConstraint", { MinSize = Vector2.new(0, 24), Parent = row })
        local lead = 0
        if cfg.Icon and not noLead then
            local li = New("ImageLabel", {
                BackgroundTransparency = 1,
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 0, 0.5, 0),
                Size = UDim2.fromOffset(20, 20),
                ImageColor3 = Theme.Text,
                Parent = row,
            })
            if ApplyIcon(li, cfg.Icon) then
                lead = 30
            else
                li:Destroy()
            end
        end
        local holder = New("Frame", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(lead, 0),
            Size = UDim2.new(1, -(lead + (rightW > 0 and rightW + 10 or 0)), 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Parent = row,
        })
        New("UIPadding", { PaddingTop = UDim.new(0, 3), PaddingBottom = UDim.new(0, 3), Parent = holder })
        New("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder, Parent = holder })
        local title = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = cfg.Title or "",
            RichText = true,
            Visible = (cfg.Title ~= nil and cfg.Title ~= ""),
            Font = Fonts.Medium,
            TextSize = 16,
            TextColor3 = Theme.Text,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = true,
            LayoutOrder = 1,
            Parent = holder,
        })
        local desc = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = cfg.Desc or "",
            RichText = true,
            Visible = (cfg.Desc ~= nil and cfg.Desc ~= ""),
            Font = Fonts.Body,
            TextSize = 14,
            TextColor3 = Theme.Sub,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = true,
            LayoutOrder = 2,
            Parent = holder,
        })
        if cfg.Note ~= nil and cfg.Note ~= "" then
            local box, _, label = NoteBox(f, nil, tostring(cfg.Note), cfg.NoteColor, 50)
            NoteRefs[f] = { box = box, label = label }
        end
        table.insert(tab._slots, { slot = slot, inner = f, stroke = fstroke, title = title, desc = desc })
        return f, title, desc, row, f, f
    end
    local function Finish(obj, wrap, title, desc, cfg)
        function obj:SetTitle(t)
            title.Text = t or ""
            title.Visible = (t or "") ~= ""
        end
        function obj:SetDesc(t)
            desc.Text = t or ""
            desc.Visible = (t or "") ~= ""
        end
        function obj:SetNote(t)
            t = t or ""
            local n = NoteRefs[wrap]
            if not n then
                if t == "" then
                    return
                end
                local box, _, label = NoteBox(wrap, nil, t, nil, 50)
                n = { box = box, label = label }
                NoteRefs[wrap] = n
            end
            n.label.Text = t
            n.label.Visible = t ~= ""
            n.box.Visible = t ~= ""
        end
        local host = (wrap.Parent and wrap.Parent:GetAttribute("NexSlot")) and wrap.Parent or wrap
        function obj:SetVisible(v)
            host.Visible = v and true or false
        end
        local saved, savedTr
        function obj:Lock(v)
            if v == nil then
                v = true
            end
            if v then
                if saved then
                    return
                end
                saved = {}
                local function grab(d)
                    if d:IsA("GuiButton") then
                        saved[d] = d.Active
                        d.Active = false
                    elseif d:IsA("TextBox") then
                        saved[d] = d.TextEditable
                        d.TextEditable = false
                    end
                end
                grab(wrap)
                for _, d in ipairs(wrap:GetDescendants()) do
                    grab(d)
                end
                savedTr = wrap.BackgroundTransparency
                Tween(wrap, 0.16, { BackgroundTransparency = math.min(savedTr + 0.3, 0.9) })
                title.TextTransparency = 0.5
                desc.TextTransparency = 0.5
            elseif saved then
                for d, val in pairs(saved) do
                    if d.Parent then
                        if d:IsA("TextBox") then
                            d.TextEditable = val
                        else
                            d.Active = val
                        end
                    end
                end
                saved = nil
                Tween(wrap, 0.16, { BackgroundTransparency = savedTr or 0 })
                title.TextTransparency = 0
                desc.TextTransparency = 0
            end
        end
        function obj:Unlock()
            obj:Lock(false)
        end
        function obj:Highlight()
            local st = wrap:FindFirstChildOfClass("UIStroke")
            if st then
                st.Transparency = 0.1
                Tween(st, 0.7, { Transparency = 0.92 })
            end
            local base = wrap.BackgroundColor3
            wrap.BackgroundColor3 = Color3.fromHex("#26272c")
            Tween(wrap, 0.7, { BackgroundColor3 = base })
        end
        function obj:Destroy()
            host:Destroy()
        end
        if cfg and cfg.Locked then
            obj:Lock(true)
        end
        return obj
    end
    local function AreaPicker(area, strips, scroller, onChange)
        local hitF = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            ZIndex = 5,
            Parent = area,
        })
        New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Parent = hitF })
        local dragging = false
        local startY, y0
        local function xr(px)
            return math.clamp((px - area.AbsolutePosition.X) / math.max(area.AbsoluteSize.X, 1), 0, 1)
        end
        for i = 1, strips do
            local b = New("TextButton", {
                Text = "",
                AutoButtonColor = false,
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 1 / strips, 0),
                LayoutOrder = i,
                ZIndex = 5,
                Parent = hitF,
            })
            b.InputBegan:Connect(function(input)
                if
                    input.UserInputType == Enum.UserInputType.MouseButton1
                    or input.UserInputType == Enum.UserInputType.Touch
                    then
                    dragging = true
                    startY = input.Position.Y
                    y0 = (i - 0.5) / strips
                    scroller.ScrollingEnabled = false
                    SinkOn()
                    onChange(xr(input.Position.X), y0)
                    local c
                    c = input.Changed:Connect(function()
                        if input.UserInputState == Enum.UserInputState.End then
                            dragging = false
                            scroller.ScrollingEnabled = true
                            SinkOff()
                            c:Disconnect()
                        end
                    end)
                end
            end)
        end
        Conn(UserInputService.InputChanged, function(input)
            if
                dragging
                and (
                    input.UserInputType == Enum.UserInputType.MouseMovement
                    or input.UserInputType == Enum.UserInputType.Touch
                )
                then
                local y = math.clamp(y0 + (input.Position.Y - startY) / math.max(area.AbsoluteSize.Y, 1), 0, 1)
                onChange(xr(input.Position.X), y)
            end
        end)
    end
    local function MakeBar(parent, pos, size, scroller, onChange, onCommit)
        local hit = New("TextButton", {
            Text = "",
            AutoButtonColor = false,
            BackgroundTransparency = 1,
            Position = pos,
            Size = size,
            Parent = parent,
        })
        local track = New("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 0, 0.5, 0),
            Size = UDim2.new(1, 0, 0, 4),
            BackgroundColor3 = Theme.Off,
            BorderSizePixel = 0,
            Parent = hit,
        })
        Corner(track, 3)
        local fill = New("Frame", {
            Size = UDim2.fromScale(0, 1),
            BackgroundColor3 = Theme.Text,
            BorderSizePixel = 0,
            Parent = track,
        })
        Corner(fill, 3)
        local knob = New("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(1, 0, 0.5, 0),
            Size = UDim2.fromOffset(0, 0),
            BackgroundColor3 = Theme.Text,
            BorderSizePixel = 0,
            ZIndex = 2,
            Parent = fill,
        })
        Corner(knob, 8)
        local hov, dragging, frac = false, false, 0
        local function look()
            local big = hov or dragging
            Tween(knob, 0.18, { Size = big and UDim2.fromOffset(12, 12) or UDim2.fromOffset(0, 0) }, big and Enum.EasingStyle.Back or Enum.EasingStyle.Quint)
            Tween(track, 0.16, { Size = UDim2.new(1, 0, 0, big and 6 or 4) }, Enum.EasingStyle.Quint)
            Tween(fill, 0.16, { BackgroundColor3 = big and Theme.Accent or Theme.Text })
        end
        local bar = { hit = hit }
        function bar.set(v, anim)
            if dragging then
                return
            end
            frac = v
            Tween(fill, anim and 0.3 or 0, { Size = UDim2.fromScale(v, 1) }, Enum.EasingStyle.Linear)
        end
        function bar.dragging()
            return dragging
        end
        local function fromX(x)
            return math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
        end
        hit.MouseEnter:Connect(function()
            hov = true
            look()
        end)
        hit.MouseLeave:Connect(function()
            hov = false
            look()
        end)
        hit.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                scroller.ScrollingEnabled = false
                SinkOn()
                Stop(fill)
                frac = fromX(input.Position.X)
                fill.Size = UDim2.fromScale(frac, 1)
                look()
                onChange(frac)
                local c
                c = input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        dragging = false
                        scroller.ScrollingEnabled = true
                        SinkOff()
                        c:Disconnect()
                        look()
                        onCommit(frac)
                    end
                end)
            end
        end)
        Conn(UserInputService.InputChanged, function(input)
            if
                dragging
                and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch)
                then
                frac = fromX(input.Position.X)
                fill.Size = UDim2.fromScale(frac, 1)
                onChange(frac)
            end
        end)
        return bar
    end
    local AttachElements
    AttachElements = function(Tab)
        function Tab:Section(cfg)
            cfg = type(cfg) == "string" and { Title = cfg } or cfg or {}
            self._order = self._order + 1
            local sub = cfg.Subtitle or cfg.Desc
            local h = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                LayoutOrder = self._order,
                Parent = self.Page,
            })
            table.insert(self._slots, { slot = h })
            New("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 2), Parent = h })
            New("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder, Parent = h })
            local l = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                Text = cfg.Title or "",
                RichText = true,
                Font = Fonts.Heading,
                TextSize = cfg.TextSize or 14,
                TextColor3 = Theme.Text,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextWrapped = true,
                LayoutOrder = 1,
                Parent = h,
            })
            local sl = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                Text = sub or "",
                RichText = true,
                Visible = sub ~= nil and sub ~= "",
                Font = Fonts.Body,
                TextSize = 13,
                TextColor3 = Theme.Sub,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextWrapped = true,
                LayoutOrder = 2,
                Parent = h,
            })
            return {
                SetTitle = function(_, t) l.Text = t end,
                SetSubtitle = function(_, t) sl.Text = t or "" sl.Visible = (t or "") ~= "" end,
                Destroy = function() h:Destroy() end,
            }
        end
        function Tab:Divider()
            self._order = self._order + 1
            local h = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 10),
                LayoutOrder = self._order,
                Parent = self.Page,
            })
            New("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.fromScale(0, 0.5),
                Size = UDim2.new(1, 0, 0, 1),
                BackgroundColor3 = Theme.Border,
                BackgroundTransparency = 0.88,
                BorderSizePixel = 0,
                Parent = h,
            })
            return { Destroy = function() h:Destroy() end }
        end
        function Tab:Hero(cfg)
            cfg = cfg or {}
            self._order = self._order + 1
            local h = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, cfg.Desc and 74 or 46),
                LayoutOrder = self._order,
                Parent = self.Page,
            })
            local title = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(0, 0),
                Size = UDim2.new(1, 0, 0, 40),
                Text = cfg.Title or "",
                Font = Fonts.Bold,
                TextSize = 34,
                TextColor3 = Theme.Text,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = h,
            })
            Chrome(title, false)
            if cfg.Desc then
                New("TextLabel", {
                    BackgroundTransparency = 1,
                    Position = UDim2.fromOffset(0, 42),
                    Size = UDim2.new(1, 0, 0, 22),
                    Text = cfg.Desc,
                    Font = Fonts.Body,
                    TextSize = 16,
                    TextColor3 = Color3.fromRGB(150, 150, 158),
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = h,
                })
            end
            return { Destroy = function() h:Destroy() end }
        end
        function Tab:Space(h)
            self._order = self._order + 1
            local d = New("Frame", {
                Size = UDim2.new(1, 0, 0, h or 8),
                BackgroundTransparency = 1,
                LayoutOrder = self._order,
                Parent = self.Page,
            })
            return { Destroy = function() d:Destroy() end }
        end
        function Tab:Label(cfg)
            cfg = type(cfg) == "string" and { Title = cfg } or cfg or {}
            local hasVal = cfg.Value ~= nil
            local f, title, desc, row, bg, wrap = ElementBase(self, cfg, hasVal and 130 or 0)
            local val
            if hasVal then
                val = New("TextLabel", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, 0, 0.5, 0),
                    Size = UDim2.fromOffset(130, 20),
                    BackgroundTransparency = 1,
                    Text = tostring(cfg.Value),
                    Font = Fonts.Medium,
                    TextSize = 15,
                    TextColor3 = cfg.Color or Theme.Sub,
                    TextXAlignment = Enum.TextXAlignment.Right,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Parent = row,
                })
            end
            local obj = {}
            function obj:Set(v)
                if val then
                    val.Text = tostring(v)
                end
            end
            function obj:Get()
                return val and val.Text
            end
            function obj:SetColor(c)
                if val then
                    val.TextColor3 = c
                end
            end
            return Finish(obj, wrap, title, desc, cfg)
        end
        function Tab:Note(cfg)
            cfg = type(cfg) == "string" and { Text = cfg } or cfg or {}
            self._order = self._order + 1
            local slot = New("Frame", {
                Name = "NexvyrSlot",
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                LayoutOrder = self._order,
                Parent = self.Page,
            })
            slot:SetAttribute("NexSlot", true)
            local box, tl, label = NoteBox(slot, cfg.Title, cfg.Text or cfg.Desc or cfg.Content, cfg.Color, 1)
            box.Visible = true
            table.insert(self._slots, { slot = slot, inner = box, title = tl, desc = label })
            local obj = {}
            function obj:SetText(t)
                label.Text = t or ""
                label.Visible = (t or "") ~= ""
            end
            return Finish(obj, box, tl, label, cfg)
        end
        function Tab:Paragraph(cfg)
            cfg = cfg or {}
            if (cfg.Title == nil or cfg.Title == "") and not cfg.Buttons and cfg.Desc ~= nil and cfg.Desc ~= "" then
                return Tab.Note(self, { Text = cfg.Desc, Color = cfg.Color, Locked = cfg.Locked })
            end
            local f, title, desc, _, _, wrap = ElementBase(self, cfg, 0)
            local al = ({ Left = Enum.TextXAlignment.Left, Center = Enum.TextXAlignment.Center, Right = Enum.TextXAlignment.Right })[cfg.Align or "Left"]
            if al then
                title.TextXAlignment = al
                desc.TextXAlignment = al
            end
            if cfg.Buttons then
                local rowB = New("Frame", {
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 34),
                    LayoutOrder = 2,
                    Parent = f,
                })
                New("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    Padding = UDim.new(0, 6),
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Parent = rowB,
                })
                for i, b in ipairs(cfg.Buttons) do
                    local bt = New("TextButton", {
                        Text = b.Title or "Botón",
                        AutoButtonColor = false,
                        Size = UDim2.new(0, 0, 1, 0),
                        AutomaticSize = Enum.AutomaticSize.X,
                        BackgroundColor3 = Theme.Bg,
                        BorderSizePixel = 0,
                        Font = Fonts.Medium,
                        TextSize = 14,
                        TextColor3 = Theme.Text,
                        LayoutOrder = i,
                        Parent = rowB,
                    })
                    Corner(bt, 8)
                    Stroke(bt, 0.9)
                    New("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12), Parent = bt })
                    Hover(bt, Theme.Bg, Color3.fromHex("#111113"))
                    bt.MouseButton1Click:Connect(function()
                        Safe(b.Callback)
                    end)
                end
            end
            return Finish({}, wrap, title, desc, cfg)
        end
        function Tab:Button(cfg)
            cfg = cfg or {}
            local primary = cfg.Variant == "Primary"
            local f, title, desc, row, bg, wrap = ElementBase(self, cfg, (cfg.Icon and 26 or 0) + (cfg.Key ~= nil and 76 or 0), "TextButton", true)
            local base, over, press = Theme.Element, Theme.ElementHover, Color3.fromHex("#26272c")
            if primary then
                base, over, press = Theme.Text, Color3.fromHex("#e6e8ec"), Color3.fromHex("#c9ccd3")
                bg.BackgroundColor3 = base
                bg.BackgroundTransparency = 0
                title.TextColor3 = Theme.Bg
                desc.TextColor3 = Color3.fromHex("#5b6070")
            end
            if cfg.Color and not primary then
                base = cfg.Color
                over = cfg.Color:Lerp(Color3.fromRGB(255, 255, 255), 0.15)
                press = cfg.Color:Lerp(Color3.fromRGB(0, 0, 0), 0.2)
                bg.BackgroundColor3 = base
            end
            if cfg.Justify == "Center" then
                title.TextXAlignment = Enum.TextXAlignment.Center
                desc.TextXAlignment = Enum.TextXAlignment.Center
            end
            if cfg.Icon then
                local ih = New("Frame", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, 0, 0.5, 0),
                    Size = UDim2.fromOffset(16, 16),
                    BackgroundTransparency = 1,
                    Parent = row,
                })
                local ic = New("ImageLabel", {
                    BackgroundTransparency = 1,
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromScale(0.5, 0.5),
                    Size = UDim2.fromOffset(16, 16),
                    ImageColor3 = cfg.IconColor or (primary and Theme.Bg or Theme.Sub),
                    Parent = ih,
                })
                if not ApplyIcon(ic, cfg.Icon) then
                    ic:Destroy()
                end
            end
            HoverEl(f, bg, base, over)
            local ps = New("UIScale", { Scale = 1, Parent = f })
            f.MouseButton1Down:Connect(function()
                Tween(ps, 0.06, { Scale = 0.985 })
            end)
            local function releasePress()
                Tween(ps, 0.18, { Scale = 1 }, Enum.EasingStyle.Back)
            end
            f.MouseButton1Up:Connect(releasePress)
            f.MouseLeave:Connect(releasePress)
            local function trigger()
                bg.BackgroundColor3 = press
                Tween(bg, 0.22, { BackgroundColor3 = over })
                Safe(cfg.Callback)
            end
            f.MouseButton1Click:Connect(trigger)
            if cfg.Key ~= nil then
                local key = ToKey(cfg.Key)
                local listening = false
                local kb = New("TextButton", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, cfg.Icon and -30 or 0, 0.5, 0),
                    Size = UDim2.fromOffset(66, 26),
                    AutoButtonColor = false,
                    BackgroundColor3 = Theme.Bg,
                    BorderSizePixel = 0,
                    Font = Fonts.Medium,
                    TextSize = 12,
                    TextColor3 = Theme.Text,
                    Text = "",
                    Parent = row,
                })
                Corner(kb, 8)
                Stroke(kb, 0.9)
                FitLabel(kb, 9)
                local function kref()
                    kb.Text = listening and "..." or (key == Enum.KeyCode.Unknown and "Ninguna" or key.Name)
                end
                kref()
                kb.MouseButton1Click:Connect(function()
                    listening = true
                    kref()
                end)
                Conn(UserInputService.InputBegan, function(input, gp)
                    if listening then
                        if input.UserInputType == Enum.UserInputType.Keyboard then
                            key = (input.KeyCode == Enum.KeyCode.Escape) and Enum.KeyCode.Unknown or input.KeyCode
                            listening = false
                            kref()
                        end
                        return
                    end
                    if not gp and key ~= Enum.KeyCode.Unknown and input.KeyCode == key then
                        trigger()
                    end
                end)
            end
            return Finish({}, wrap, title, desc, cfg)
        end
        function Tab:Copy(cfg)
            cfg = cfg or {}
            local f, title, desc, row, bg, wrap = ElementBase(self, cfg, 22, "TextButton")
            local ic = New("Frame", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, 0, 0.5, 0),
                Size = UDim2.fromOffset(16, 16),
                BackgroundTransparency = 1,
                Parent = row,
            })
            BuildIcon(ic, "copy", 14)
            HoverEl(f, bg, Theme.Element, Theme.ElementHover)
            AttachGlow(f, bg)
            f.MouseButton1Click:Connect(function()
                local txt = type(cfg.Text) == "function" and cfg.Text() or cfg.Text or ""
                local ok = CopyText(txt)
                BuildIcon(ic, "check", 14)
                task.delay(1.4, function()
                    if ic.Parent then
                        BuildIcon(ic, "copy", 14)
                    end
                end)
                if cfg.Notify ~= false then
                    if ok then
                        Window:Notify({ Title = "Copiado", Content = cfg.Title or "Texto copiado", Type = "success", Duration = 2.5 })
                    else
                        Window:Notify({ Title = "No se pudo copiar", Content = "Tu ejecutor no soporta el portapapeles", Type = "warning", Duration = 3 })
                    end
                end
                Safe(cfg.Callback, ok)
            end)
            return Finish({}, wrap, title, desc, cfg)
        end
        function Tab:Code(cfg)
            cfg = cfg or {}
            local text = cfg.Code or cfg.Text or ""
            local f, title, desc, row, bg, wrap = ElementBase(self, cfg, 36)
            local cb = New("TextButton", {
                Text = "",
                AutoButtonColor = false,
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, 0, 0.5, 0),
                Size = UDim2.fromOffset(30, 30),
                BackgroundColor3 = Theme.Bg,
                BorderSizePixel = 0,
                Parent = row,
            })
            Corner(cb, 8)
            Stroke(cb, 0.9)
            local ch = New("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = cb })
            BuildIcon(ch, "copy", 13)
            Hover(cb, Theme.Bg, Color3.fromHex("#111113"))
            local box = New("Frame", {
                BackgroundColor3 = Color3.fromHex("#050506"),
                BorderSizePixel = 0,
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                LayoutOrder = 2,
                Parent = f,
            })
            Corner(box, 8)
            Stroke(box, 0.93)
            New("UIPadding", {
                PaddingTop = UDim.new(0, 8),
                PaddingBottom = UDim.new(0, 8),
                PaddingLeft = UDim.new(0, 10),
                PaddingRight = UDim.new(0, 10),
                Parent = box,
            })
            local code = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                Text = text,
                Font = Fonts.Mono,
                TextSize = 13,
                TextColor3 = Color3.fromHex("#d0d3d9"),
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Top,
                TextWrapped = true,
                Parent = box,
            })
            cb.MouseButton1Click:Connect(function()
                local ok = CopyText(code.Text)
                Safe(cfg.OnCopy)
                BuildIcon(ch, "check", 13)
                task.delay(1.4, function()
                    if ch.Parent then
                        BuildIcon(ch, "copy", 13)
                    end
                end)
                if ok then
                    Window:Notify({ Title = "Código copiado", Type = "success", Duration = 2.5 })
                else
                    Window:Notify({ Title = "No se pudo copiar", Content = "Tu ejecutor no soporta el portapapeles", Type = "warning", Duration = 3 })
                end
            end)
            local obj = {}
            function obj:SetCode(t)
                code.Text = t
            end
            return Finish(obj, wrap, title, desc, cfg)
        end
        function Tab:Toggle(cfg)
            cfg = cfg or {}
            local checkbox = cfg.Type == "Checkbox"
            local f, title, desc, row, bg, wrap = ElementBase(self, cfg, (checkbox and 20 or 36) + (cfg.Key ~= nil and 82 or 0), "TextButton")
            local state = (cfg.Value == true) or (cfg.Default == true)
            local obj = {}
            local render, burst
            local pressed, hov = false, false
            local offCol = Color3.fromHex("#9298a5")
            local Q, B = Enum.EasingStyle.Quint, Enum.EasingStyle.Back
            if checkbox then
                local box = New("Frame", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, 0, 0.5, 0),
                    Size = UDim2.fromOffset(16, 16),
                    BackgroundColor3 = Theme.Bg,
                    BorderSizePixel = 0,
                    Parent = row,
                })
                Corner(box, 4)
                local bs = New("UIScale", { Scale = 1, Parent = box })
                local bst = Stroke(box, 0.7, 1.4)
                local ch = New("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = box })
                local cks = New("UIScale", { Scale = state and 1 or 0, Parent = ch })
                BuildIcon(ch, "check", 10)
                for _, d in ipairs(ch:GetDescendants()) do
                    if d:IsA("ImageLabel") then
                        d.ImageColor3 = Theme.Bg
                    elseif d:IsA("Frame") then
                        d.BackgroundColor3 = Theme.Bg
                    end
                end
                render = function(anim)
                    local t = anim and 0.22 or 0
                    Tween(box, t, { BackgroundColor3 = state and Theme.Accent or Theme.Bg }, Q)
                    Tween(bst, t, { Transparency = state and 1 or 0.7 }, Q)
                    Tween(cks, anim and 0.34 or 0, { Scale = state and 1 or 0 }, state and B or Q)
                end
                burst = function()
                    bs.Scale = 0.74
                    Tween(bs, 0.4, { Scale = 1 }, B)
                end
                f.MouseButton1Down:Connect(function()
                    Tween(bs, 0.08, { Scale = 0.86 }, Q)
                end)
                local function rel()
                    Tween(bs, 0.22, { Scale = 1 }, B)
                end
                f.MouseButton1Up:Connect(rel)
                f.MouseLeave:Connect(rel)
            else
                local TW, TH, KR = 34, 18, 12
                local track = New("Frame", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, 0, 0.5, 0),
                    Size = UDim2.fromOffset(TW, TH),
                    BackgroundColor3 = Theme.Off,
                    BorderSizePixel = 0,
                    Parent = row,
                })
                Corner(track, 9)
                local tst = New("UIStroke", {
                    Color = Theme.Accent,
                    Thickness = 2,
                    Transparency = 1,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    Parent = track,
                })
                local knob = New("Frame", {
                    AnchorPoint = Vector2.new(0, 0.5),
                    Position = UDim2.new(0, 3, 0.5, 0),
                    Size = UDim2.fromOffset(KR, KR),
                    BackgroundColor3 = offCol,
                    BorderSizePixel = 0,
                    Parent = track,
                })
                Corner(knob, 7)
                render = function(anim)
                    local t = anim and 0.3 or 0
                    local w = pressed and 18 or KR
                    Tween(track, t, { BackgroundColor3 = state and Theme.Accent or Theme.Off }, Q)
                    Tween(tst, t, { Transparency = state and 0.6 or 1 }, Q)
                    Tween(knob, anim and (pressed and 0.12 or 0.4) or 0, {
                        Size = UDim2.fromOffset(w, KR),
                        Position = state and UDim2.new(0, TW - 3 - w, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
                        }, pressed and Q or B)
                    Tween(knob, t, { BackgroundColor3 = state and Theme.Bg or offCol }, Q)
                end
                burst = function()
                    local cx = state and (TW - 3 - KR / 2) or (3 + KR / 2)
                    local rip = New("Frame", {
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Position = UDim2.new(0, cx, 0.5, 0),
                        Size = UDim2.fromOffset(KR, KR),
                        BackgroundColor3 = state and Theme.Accent or Theme.Text,
                        BackgroundTransparency = 0.4,
                        BorderSizePixel = 0,
                        ZIndex = 0,
                        Parent = track,
                    })
                    Corner(rip, 20)
                    Tween(rip, 0.55, { Size = UDim2.fromOffset(38, 38), BackgroundTransparency = 1 }, Q)
                    task.delay(0.58, function()
                        rip:Destroy()
                    end)
                end
                f.MouseButton1Down:Connect(function()
                    pressed = true
                    render(true)
                end)
                local function release()
                    if pressed then
                        pressed = false
                        render(true)
                    end
                end
                f.MouseButton1Up:Connect(release)
                f.MouseLeave:Connect(release)
            end
            if cfg.Key ~= nil then
                local key = ToKey(cfg.Key)
                local listening = false
                local kb = New("TextButton", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, checkbox and -26 or -44, 0.5, 0),
                    Size = UDim2.fromOffset(72, 26),
                    AutoButtonColor = false,
                    BackgroundColor3 = Theme.Bg,
                    BorderSizePixel = 0,
                    Font = Fonts.Medium,
                    TextSize = 12,
                    TextColor3 = Theme.Text,
                    Text = "",
                    Parent = row,
                })
                Corner(kb, 8)
                Stroke(kb, 0.9)
                FitLabel(kb, 9)
                local function kref()
                    kb.Text = listening and "..." or (key == Enum.KeyCode.Unknown and "Ninguna" or key.Name)
                end
                kref()
                kb.MouseButton1Click:Connect(function()
                    listening = true
                    kref()
                end)
                Conn(UserInputService.InputBegan, function(input, gp)
                    if listening then
                        if input.UserInputType == Enum.UserInputType.Keyboard then
                            key = (input.KeyCode == Enum.KeyCode.Escape) and Enum.KeyCode.Unknown or input.KeyCode
                            listening = false
                            kref()
                        end
                        return
                    end
                    if not gp and key ~= Enum.KeyCode.Unknown and input.KeyCode == key then
                        obj:Set(not state)
                    end
                end)
            end
            render(false)
            HoverEl(f, bg, Theme.Element, Theme.ElementHover)
            f.MouseEnter:Connect(function()
                hov = true
            end)
            f.MouseLeave:Connect(function()
                hov = false
            end)
            function obj:Set(v, silent)
                local nv = v and true or false
                local changed = nv ~= state
                state = nv
                render(CanAnimate())
                if changed and CanAnimate() then
                    burst()
                    bg.BackgroundColor3 = Color3.fromHex("#1d1e23")
                    Tween(bg, 0.5, { BackgroundColor3 = hov and Theme.ElementHover or Theme.Element }, Q)
                end
                if not silent then
                    Safe(cfg.Callback, state)
                end
            end
            function obj:Get()
                return state
            end
            f.MouseButton1Click:Connect(function()
                obj:Set(not state)
            end)
            if state then
                Safe(cfg.Callback, state)
            end
            table.insert(Window._toggles, obj)
            return Finish(obj, wrap, title, desc, cfg)
        end
        function Tab:Slider(cfg)
            cfg = cfg or {}
            local vt = type(cfg.Value) == "table" and cfg.Value or {}
            local min, max, step = vt.Min or cfg.Min or 0, vt.Max or cfg.Max or 100, cfg.Step or 1
            local suffix = cfg.Suffix or ""
            local value = math.clamp(vt.Default or (type(cfg.Value) == "number" and cfg.Value) or cfg.Default or min, min, max)
            local f, title, desc, row, bg, wrap = ElementBase(self, cfg, 56)
            local valLabel = New("TextLabel", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, 0, 0.5, 0),
                Size = UDim2.fromOffset(56, 18),
                BackgroundTransparency = 1,
                Font = Fonts.Medium,
                TextSize = 13,
                TextColor3 = Theme.Sub,
                TextXAlignment = Enum.TextXAlignment.Right,
                Parent = row,
            })
            local hit = New("TextButton", {
                Text = "",
                AutoButtonColor = false,
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 20),
                LayoutOrder = 2,
                Parent = f,
            })
            local track = New("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.fromScale(0, 0.5),
                Size = UDim2.new(1, 0, 0, 5),
                BackgroundColor3 = Theme.Off,
                BorderSizePixel = 0,
                Parent = hit,
            })
            Corner(track, 3)
            local fill = New("Frame", {
                Size = UDim2.fromScale(0, 1),
                BackgroundColor3 = Theme.Accent,
                BorderSizePixel = 0,
                Parent = track,
            })
            Corner(fill, 3)
            local knob = New("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0, 0.5),
                Size = UDim2.fromOffset(13, 13),
                BackgroundColor3 = Theme.Text,
                BorderSizePixel = 0,
                ZIndex = 3,
                Parent = track,
            })
            Corner(knob, 100)
            local bubble = New("Frame", {
                AnchorPoint = Vector2.new(0.5, 1),
                Position = UDim2.new(0.5, 0, 0, -8),
                Size = UDim2.fromOffset(40, 18),
                BackgroundColor3 = Theme.Text,
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ZIndex = 4,
                Parent = knob,
            })
            Corner(bubble, 6)
            local bubbleText = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Font = Fonts.Bold,
                TextSize = 10,
                TextColor3 = Theme.Bg,
                TextTransparency = 1,
                ZIndex = 5,
                Parent = bubble,
            })
            local obj = {}
            local function fmt(v)
                return tostring(math.floor(v * 100 + 0.5) / 100) .. suffix
            end
            local function render(anim)
                local r = (max == min) and 0 or (value - min) / (max - min)
                if anim then
                    fill.Size = UDim2.fromScale(r, 1)
                    knob.Position = UDim2.fromScale(r, 0.5)
                else
                    fill.Size = UDim2.fromScale(r, 1)
                    knob.Position = UDim2.fromScale(r, 0.5)
                end
                valLabel.Text = fmt(value)
                bubbleText.Text = fmt(value)
            end
            local function setValue(v, silent)
                v = math.floor((v - min) / step + 0.5) * step + min
                v = math.clamp(v, min, max)
                local changed = v ~= value
                value = v
                render(true)
                if changed and not silent then
                    Safe(cfg.Callback, value)
                end
            end
            render(false)
            local function fromX(x)
                local r = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
                setValue(min + r * (max - min))
            end
            HoverEl(f, bg, Theme.Element, Theme.ElementHover)
            AttachGlow(hit, bg)
            local scroller = self.Scroller
            local dragging = false
            hit.InputBegan:Connect(function(input)
                if
                    input.UserInputType == Enum.UserInputType.MouseButton1
                    or input.UserInputType == Enum.UserInputType.Touch
                    then
                    dragging = true
                    scroller.ScrollingEnabled = false
                    Tween(knob, 0.12, { Size = UDim2.fromOffset(17, 17) }, Enum.EasingStyle.Back)
                    Tween(bubble, 0.12, { BackgroundTransparency = 0 })
                    Tween(bubbleText, 0.12, { TextTransparency = 0 })
                    SinkOn()
                    fromX(input.Position.X)
                    local c
                    c = input.Changed:Connect(function()
                        if input.UserInputState == Enum.UserInputState.End then
                            dragging = false
                            scroller.ScrollingEnabled = true
                            Tween(knob, 0.16, { Size = UDim2.fromOffset(13, 13) })
                            Tween(bubble, 0.16, { BackgroundTransparency = 1 })
                            Tween(bubbleText, 0.16, { TextTransparency = 1 })
                            SinkOff()
                            c:Disconnect()
                        end
                    end)
                end
            end)
            Conn(UserInputService.InputChanged, function(input)
                if
                    dragging
                    and (
                        input.UserInputType == Enum.UserInputType.MouseMovement
                        or input.UserInputType == Enum.UserInputType.Touch
                    )
                    then
                    fromX(input.Position.X)
                end
            end)
            function obj:Set(v, silent)
                setValue(v, silent)
            end
            function obj:Get()
                return value
            end
            function obj:SetMin(v)
                min = v
                setValue(value, true)
            end
            function obj:SetMax(v)
                max = v
                setValue(value, true)
            end
            return Finish(obj, wrap, title, desc, cfg)
        end
        function Tab:Input(cfg)
            cfg = cfg or {}
            local multi = cfg.Multiline == true or cfg.Type == "Textarea"
            local f, title, desc, row, bg, wrap = ElementBase(self, cfg, multi and 0 or 130)
            local box = New("TextBox", {
                BackgroundColor3 = Theme.Bg,
                BorderSizePixel = 0,
                Text = cfg.Value or cfg.Default or "",
                PlaceholderText = cfg.Placeholder or "...",
                PlaceholderColor3 = Theme.Muted,
                Font = Fonts.Body,
                TextSize = 13,
                TextColor3 = Theme.Text,
                ClearTextOnFocus = false,
                TextXAlignment = Enum.TextXAlignment.Left,
            })
            if multi then
                box.Size = UDim2.new(1, 0, 0, cfg.Height or 74)
                box.MultiLine = true
                box.TextWrapped = true
                box.TextYAlignment = Enum.TextYAlignment.Top
                box.LayoutOrder = 2
                box.Parent = f
                New("UIPadding", {
                    PaddingTop = UDim.new(0, 7),
                    PaddingBottom = UDim.new(0, 7),
                    PaddingLeft = UDim.new(0, 9),
                    PaddingRight = UDim.new(0, 9),
                    Parent = box,
                })
            else
                box.AnchorPoint = Vector2.new(1, 0.5)
                box.Position = UDim2.new(1, 0, 0.5, 0)
                box.Size = UDim2.fromOffset(130, 26)
                box.TextTruncate = Enum.TextTruncate.AtEnd
                box.Parent = row
                New("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), Parent = box })
            end
            Corner(box, 8)
            local st = Stroke(box, 0.9)
            box.Focused:Connect(function()
                Tween(st, 0.12, { Transparency = 0.45 })
            end)
            box.FocusLost:Connect(function(enter)
                if cfg.Numeric then
                    box.Text = box.Text:gsub("[^%d%.%-]", "")
                end
                Tween(st, 0.16, { Transparency = 0.9 })
                Safe(cfg.Callback, box.Text, enter)
            end)
            HoverEl(f, bg, Theme.Element, Theme.ElementHover)
            local obj = {}
            function obj:Set(t)
                box.Text = t
            end
            function obj:Get()
                return box.Text
            end
            return Finish(obj, wrap, title, desc, cfg)
        end
        function Tab:Keybind(cfg)
            cfg = cfg or {}
            local f, title, desc, row, bg, wrap = ElementBase(self, cfg, 86)
            local key = ToKey(cfg.Value or cfg.Default)
            local listening = false
            local btn = New("TextButton", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, 0, 0.5, 0),
                Size = UDim2.fromOffset(86, 26),
                AutoButtonColor = false,
                BackgroundColor3 = Theme.Bg,
                BorderSizePixel = 0,
                Font = Fonts.Medium,
                TextSize = 13,
                TextColor3 = Theme.Text,
                Text = "",
                Parent = row,
            })
            Corner(btn, 8)
            local st = Stroke(btn, 0.9)
            FitLabel(btn, 9)
            local function refresh()
                btn.Text = listening and "..." or (key == Enum.KeyCode.Unknown and "Ninguna" or key.Name)
                Tween(st, 0.12, { Transparency = listening and 0.4 or 0.9 })
            end
            refresh()
            HoverEl(f, bg, Theme.Element, Theme.ElementHover)
            btn.MouseButton1Click:Connect(function()
                if cfg.CanChange == false then
                    return
                end
                listening = true
                refresh()
            end)
            Conn(UserInputService.InputBegan, function(input, gp)
                if listening then
                    if input.UserInputType == Enum.UserInputType.Keyboard then
                        key = (input.KeyCode == Enum.KeyCode.Escape) and Enum.KeyCode.Unknown or input.KeyCode
                        listening = false
                        refresh()
                        Safe(cfg.OnChange, key)
                    end
                    return
                end
                if not gp and key ~= Enum.KeyCode.Unknown and input.KeyCode == key then
                    Safe(cfg.Callback, key)
                end
            end)
            local obj = {}
            function obj:Set(k)
                key = k
                refresh()
            end
            function obj:Get()
                return key
            end
            return Finish(obj, wrap, title, desc, cfg)
        end
        function Tab:Dropdown(cfg)
            cfg = cfg or {}
            local values = cfg.Values or {}
            local multi = cfg.Multi == true
            local selected = {}
            local function setDefault(d)
                selected = {}
                if type(d) == "table" then
                    for _, v in ipairs(d) do
                        selected[v] = true
                    end
                elseif d ~= nil then
                    selected[d] = true
                end
            end
            setDefault(cfg.Value ~= nil and cfg.Value or cfg.Default)
            local searchable = cfg.SearchBarEnabled
            if searchable == nil then
                searchable = cfg.Searchable
            end
            if searchable == nil then
                searchable = #values > 8
            end
            local MAXH, ROW, GAP = 176, 30, 3
            local SEL_BG = Color3.fromHex("#1d1e22")
            local HOV_BG = Color3.fromHex("#111113")
            local f, title, desc, row, bg, wrap = ElementBase(self, cfg, 160)
            local rowStroke = bg:FindFirstChildOfClass("UIStroke")
            local fl = f:FindFirstChildOfClass("UIListLayout")
            local basePad = fl and fl.Padding or UDim.new(0, 8)
            local hit = New("TextButton", {
                Text = "",
                AutoButtonColor = false,
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                ZIndex = 3,
                Parent = row,
            })
            local valLabel = New("TextLabel", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -22, 0.5, 0),
                Size = UDim2.fromOffset(136, 20),
                BackgroundTransparency = 1,
                Font = Fonts.Body,
                TextSize = 14,
                TextColor3 = Theme.Sub,
                TextXAlignment = Enum.TextXAlignment.Right,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = row,
            })
            local chev = New("Frame", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, 0, 0.5, 0),
                Size = UDim2.fromOffset(16, 16),
                BackgroundTransparency = 1,
                Parent = row,
            })
            BuildIcon(chev, "chevron")
            local drop = New("Frame", {
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Size = UDim2.new(1, 0, 0, 0),
                ClipsDescendants = true,
                Visible = false,
                LayoutOrder = 2,
                Parent = f,
            })
            local search = New("TextBox", {
                BackgroundColor3 = Theme.Bg,
                BorderSizePixel = 0,
                Position = UDim2.fromOffset(0, 8),
                Size = UDim2.new(1, 0, 0, 30),
                Text = "",
                PlaceholderText = "Buscar...",
                PlaceholderColor3 = Theme.Muted,
                Font = Fonts.Body,
                TextSize = 14,
                TextColor3 = Theme.Text,
                ClearTextOnFocus = false,
                TextXAlignment = Enum.TextXAlignment.Left,
                Visible = false,
                Parent = drop,
            })
            Corner(search, 8)
            Stroke(search, 0.9)
            New("UIPadding", { PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 9), Parent = search })
            local list = New("ScrollingFrame", {
                Position = UDim2.fromOffset(0, 8),
                Size = UDim2.new(1, 0, 0, 0),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ScrollBarThickness = 2,
                ScrollBarImageColor3 = Theme.Text,
                CanvasSize = UDim2.new(),
                AutomaticCanvasSize = Enum.AutomaticSize.None,
                ClipsDescendants = true,
                Parent = drop,
            })
            New("UIListLayout", { Padding = UDim.new(0, GAP), SortOrder = Enum.SortOrder.LayoutOrder, Parent = list })
            local empty = New("TextLabel", {
                Size = UDim2.new(1, -4, 0, ROW),
                BackgroundTransparency = 1,
                Text = "Sin resultados",
                Font = Fonts.Body,
                TextSize = 13,
                TextColor3 = Theme.Muted,
                Visible = false,
                LayoutOrder = 0,
                Parent = list,
            })
            local obj = {}
            local open = false
            local tok = 0
            local query = ""
            local cache, shown, rowTws = {}, {}, {}
            local function noteGap()
                local n = NoteRefs[f]
                return (n and n.box.Visible) and 8 or 0
            end
            local function listY()
                return searchable == true and 46 or 8
            end
            local function totalH(h)
                return noteGap() + listY() + h
            end
            local function listValues()
                local out = {}
                for _, v in ipairs(values) do
                    if selected[v] then
                        out[#out + 1] = v
                    end
                end
                return out
            end
            local function updateLabel()
                local l = listValues()
                valLabel.Text = #l == 0 and (cfg.Placeholder or "Seleccionar") or table.concat(l, ", ")
                valLabel.TextColor3 = #l == 0 and Theme.Sub or Theme.Text
            end
            local function fire()
                if multi then
                    Safe(cfg.Callback, listValues())
                else
                    Safe(cfg.Callback, listValues()[1])
                end
            end
            local function styleRow(r, instant)
                local on = selected[r.v] == true
                Tween(r.btn, instant and 0 or 0.14, { BackgroundColor3 = on and SEL_BG or Theme.Bg })
                Tween(r.dot, instant and 0 or 0.18, { BackgroundTransparency = on and 0 or 1 })
                r.lab.TextColor3 = on and Theme.Text or Theme.Sub
                r.lab.Font = on and Fonts.Medium or Fonts.Body
            end
            local function createRow(v)
                local btn = New("TextButton", {
                    Text = "",
                    AutoButtonColor = false,
                    Size = UDim2.new(1, -4, 0, ROW),
                    BackgroundColor3 = Theme.Bg,
                    BorderSizePixel = 0,
                    Visible = false,
                    Parent = list,
                })
                Corner(btn, 7)
                local lab = New("TextLabel", {
                    BackgroundTransparency = 1,
                    Position = UDim2.fromOffset(12, 0),
                    Size = UDim2.new(1, -34, 1, 0),
                    Font = Fonts.Body,
                    TextSize = 14,
                    TextColor3 = Theme.Sub,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Text = tostring(v),
                    Parent = btn,
                })
                local dot = New("Frame", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, -12, 0.5, 0),
                    Size = UDim2.fromOffset(6, 6),
                    BackgroundColor3 = Theme.Text,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    Parent = btn,
                })
                Corner(dot, 3)
                local r = { v = v, btn = btn, lab = lab, dot = dot }
                btn.MouseEnter:Connect(function()
                    if not selected[v] then
                        Tween(btn, 0.1, { BackgroundColor3 = HOV_BG })
                    end
                end)
                btn.MouseLeave:Connect(function()
                    Tween(btn, 0.14, { BackgroundColor3 = selected[v] and SEL_BG or Theme.Bg })
                end)
                btn.Activated:Connect(function()
                    if not open then
                        return
                    end
                    if multi then
                        selected[v] = not selected[v] or nil
                    elseif cfg.AllowNone and selected[v] then
                        selected = {}
                    else
                        selected = { [v] = true }
                    end
                    updateLabel()
                    for _, rr in pairs(cache) do
                        styleRow(rr)
                    end
                    fire()
                    if not multi then
                        obj:Close()
                    end
                end)
                return r
            end
            local function syncRows()
                local keep = {}
                for _, v in ipairs(values) do
                    keep[v] = true
                    if not cache[v] then
                        cache[v] = createRow(v)
                    end
                end
                for v, r in pairs(cache) do
                    if not keep[v] then
                        r.btn:Destroy()
                        cache[v] = nil
                    end
                end
            end
            local function refilter()
                table.clear(shown)
                local n = 0
                local seen = {}
                for _, v in ipairs(values) do
                    local r = cache[v]
                    if r and not seen[v] then
                        seen[v] = true
                        if query == "" or string.find(string.lower(tostring(v)), query, 1, true) then
                            n = n + 1
                            r.btn.LayoutOrder = n
                            r.btn.Visible = true
                            shown[n] = r
                        else
                            r.btn.Visible = false
                        end
                    end
                end
                empty.Visible = n == 0
                local content = n == 0 and ROW or n * (ROW + GAP) - GAP
                list.CanvasSize = UDim2.fromOffset(0, content)
                return math.min(content, MAXH)
            end
            local function settleRows()
                for _, tw in ipairs(rowTws) do
                    tw:Cancel()
                end
                table.clear(rowTws)
                for _, r in pairs(cache) do
                    r.lab.Position = UDim2.fromOffset(12, 0)
                    r.lab.TextTransparency = 0
                end
            end
            local function revealRows()
                if not CanAnimate() then
                    return
                end
                for i = 1, math.min(#shown, 8) do
                    local r = shown[i]
                    r.lab.Position = UDim2.fromOffset(34, 0)
                    r.lab.TextTransparency = 1
                    local info = TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0, false, (i - 1) * 0.03)
                    local tw = TweenService:Create(r.lab, info, { Position = UDim2.fromOffset(12, 0), TextTransparency = 0 })
                    rowTws[#rowTws + 1] = tw
                    tw:Play()
                end
            end
            local function resize(h, t)
                Tween(list, t, { Size = UDim2.new(1, 0, 0, h) }, Enum.EasingStyle.Quint)
                Tween(drop, t, { Size = UDim2.new(1, 0, 0, totalH(h)) }, Enum.EasingStyle.Quint)
            end
            function obj:IsOpen()
                return open
            end
            function obj:Open()
                if open or Window.Destroyed then
                    return
                end
                for _, d in ipairs(Window._dd) do
                    if d ~= obj and d:IsOpen() then
                        d:Close(true)
                    end
                end
                syncRows()
                for _, r in pairs(cache) do
                    styleRow(r, true)
                end
                search.Text = ""
                query = ""
                open = true
                tok = tok + 1
                local h = refilter()
                list.CanvasPosition = Vector2.new(0, 0)
                search.Visible = searchable == true
                list.Position = UDim2.fromOffset(0, listY())
                list.Size = UDim2.new(1, 0, 0, h)
                if fl then
                    fl.Padding = UDim.new(0, 0)
                end
                if not drop.Visible then
                    Stop(drop)
                    drop.Size = UDim2.new(1, 0, 0, noteGap())
                    drop.Visible = true
                end
                Tween(drop, 0.28, { Size = UDim2.new(1, 0, 0, totalH(h)) }, Enum.EasingStyle.Quint)
                settleRows()
                revealRows()
                Tween(chev, 0.2, { Rotation = 180 })
                if rowStroke then
                    Tween(rowStroke, 0.12, { Transparency = 0.6 })
                end
            end
            function obj:Close(instant)
                if not open then
                    return
                end
                open = false
                tok = tok + 1
                local my = tok
                settleRows()
                search.Text = ""
                query = ""
                local quick = instant or not CanAnimate()
                Tween(chev, quick and 0 or 0.2, { Rotation = 0 })
                if rowStroke then
                    Tween(rowStroke, quick and 0 or 0.12, { Transparency = 0.88 })
                end
                local function finish()
                    drop.Visible = false
                    search.Visible = false
                    if fl then
                        fl.Padding = basePad
                    end
                end
                if quick then
                    Stop(drop)
                    Stop(list)
                    drop.Size = UDim2.new(1, 0, 0, noteGap())
                    finish()
                else
                    Tween(drop, 0.26, { Size = UDim2.new(1, 0, 0, noteGap()) }, Enum.EasingStyle.Quint)
                    task.delay(0.28, function()
                        if tok == my and not open then
                            finish()
                        end
                    end)
                end
            end
            function obj:Toggle()
                if open then
                    self:Close()
                else
                    self:Open()
                end
            end
            function obj:Set(v, silent)
                setDefault(v)
                updateLabel()
                for _, r in pairs(cache) do
                    styleRow(r)
                end
                if not silent then
                    fire()
                end
            end
            function obj:Get()
                if multi then
                    return listValues()
                end
                return listValues()[1]
            end
            function obj:Refresh(newValues, keep)
                local nextValues = newValues or {}
                local same = #values == #nextValues
                if same then
                    for i, v in ipairs(values) do
                        if v ~= nextValues[i] then
                            same = false
                            break
                        end
                    end
                end
                if same and keep then
                    return
                end
                values = nextValues
                if not keep then
                    selected = {}
                end
                updateLabel()
                if open then
                    syncRows()
                    for _, r in pairs(cache) do
                        styleRow(r, true)
                    end
                    resize(refilter(), 0.18)
                end
            end
            function obj:Select(v, silent)
                self:Set(v, silent)
            end
            search:GetPropertyChangedSignal("Text"):Connect(function()
                if not open then
                    return
                end
                query = string.lower(search.Text)
                local h = refilter()
                list.CanvasPosition = Vector2.new(0, 0)
                resize(h, 0.15)
            end)
            hit.MouseEnter:Connect(function()
                Tween(bg, 0.12, { BackgroundColor3 = Theme.ElementHover })
                if rowStroke then
                    Tween(rowStroke, 0.14, { Transparency = 0.55 })
                end
            end)
            hit.MouseLeave:Connect(function()
                Tween(bg, 0.16, { BackgroundColor3 = Theme.Element })
                if rowStroke then
                    Tween(rowStroke, 0.18, { Transparency = open and 0.6 or 0.88 })
                end
            end)
            hit.MouseButton1Click:Connect(function()
                obj:Toggle()
            end)
            updateLabel()
            table.insert(Window._dd, obj)
            return Finish(obj, wrap, title, desc, cfg)
        end
        function Tab:ColorPicker(cfg)
            cfg = cfg or {}
            local color = cfg.Default or Color3.fromRGB(255, 255, 255)
            local h, s, v = color:ToHSV()
            local f, title, desc, row, bg, wrap = ElementBase(self, cfg, 48, "TextButton")
            local swatch = New("Frame", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, 0, 0.5, 0),
                Size = UDim2.fromOffset(40, 22),
                BackgroundColor3 = color,
                BorderSizePixel = 0,
                Parent = row,
            })
            Corner(swatch, 6)
            Stroke(swatch, 0.7)
            local PH = 120
            local panel = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 0),
                ClipsDescendants = true,
                Visible = false,
                Active = true,
                LayoutOrder = 2,
                Parent = f,
            })
            local sv = New("Frame", {
                Size = UDim2.new(1, -30, 0, 120),
                BackgroundColor3 = Color3.fromHSV(h, 1, 1),
                BorderSizePixel = 0,
                Parent = panel,
            })
            Corner(sv, 8)
            local white = New("Frame", {
                Size = UDim2.fromScale(1, 1),
                BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                BorderSizePixel = 0,
                Parent = sv,
                }, {
                    New("UICorner", { CornerRadius = UDim.new(0, 8) }),
                    New("UIGradient", {
                        Transparency = NumberSequence.new({
                            NumberSequenceKeypoint.new(0, 0),
                            NumberSequenceKeypoint.new(1, 1),
                        }),
                    }),
            })
            local black = New("Frame", {
                Size = UDim2.fromScale(1, 1),
                BackgroundColor3 = Color3.fromRGB(0, 0, 0),
                BorderSizePixel = 0,
                Parent = sv,
                }, {
                    New("UICorner", { CornerRadius = UDim.new(0, 8) }),
                    New("UIGradient", {
                        Rotation = 90,
                        Transparency = NumberSequence.new({
                            NumberSequenceKeypoint.new(0, 1),
                            NumberSequenceKeypoint.new(1, 0),
                        }),
                    }),
            })
            local svCursor = New("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Size = UDim2.fromOffset(12, 12),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ZIndex = 4,
                Parent = sv,
                }, { New("UICorner", { CornerRadius = UDim.new(1, 0) }), New("UIStroke", { Color = Theme.Text, Thickness = 2 }) })
            local hue = New("Frame", {
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.fromScale(1, 0),
                Size = UDim2.fromOffset(20, 120),
                BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                BorderSizePixel = 0,
                Parent = panel,
                }, {
                    New("UICorner", { CornerRadius = UDim.new(0, 6) }),
                    New("UIGradient", {
                        Rotation = 90,
                        Color = ColorSequence.new({
                            ColorSequenceKeypoint.new(0, Color3.fromHSV(0, 1, 1)),
                            ColorSequenceKeypoint.new(1 / 6, Color3.fromHSV(1 / 6, 1, 1)),
                            ColorSequenceKeypoint.new(2 / 6, Color3.fromHSV(2 / 6, 1, 1)),
                            ColorSequenceKeypoint.new(3 / 6, Color3.fromHSV(3 / 6, 1, 1)),
                            ColorSequenceKeypoint.new(4 / 6, Color3.fromHSV(4 / 6, 1, 1)),
                            ColorSequenceKeypoint.new(5 / 6, Color3.fromHSV(5 / 6, 1, 1)),
                            ColorSequenceKeypoint.new(1, Color3.fromHSV(0, 1, 1)),
                        }),
                    }),
            })
            local hueCursor = New("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Size = UDim2.new(1, 4, 0, 5),
                BackgroundColor3 = Theme.Text,
                BorderSizePixel = 0,
                ZIndex = 4,
                Parent = hue,
                }, { New("UICorner", { CornerRadius = UDim.new(1, 0) }), New("UIStroke", { Color = Color3.new(0, 0, 0), Transparency = 0.5, Thickness = 1 }) })
            local hex = New("TextBox", {
                Position = UDim2.fromOffset(0, 128),
                Size = UDim2.fromOffset(110, 30),
                BackgroundColor3 = Theme.Bg,
                BorderSizePixel = 0,
                Font = Fonts.Mono,
                TextSize = 13,
                TextColor3 = Theme.Text,
                ClearTextOnFocus = false,
                Parent = panel,
            })
            Corner(hex, 7)
            Stroke(hex, 0.9)
            local obj = {}
            local function tohex(c)
                return string.format("#%02X%02X%02X", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
            end
            local function apply(silent)
                color = Color3.fromHSV(h, s, v)
                swatch.BackgroundColor3 = color
                sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
                svCursor.Position = UDim2.fromScale(s, 1 - v)
                hueCursor.Position = UDim2.fromScale(0.5, h)
                hex.Text = tohex(color)
                if not silent then
                    Safe(cfg.Callback, color)
                end
            end
            apply(true)
            AreaPicker(sv, 24, self.Scroller, function(x, y)
                s = x
                v = 1 - y
                apply()
            end)
            AreaPicker(hue, 24, self.Scroller, function(_, y)
                h = math.clamp(y, 0, 0.999)
                apply()
            end)
            hex.FocusLost:Connect(function()
                local r, g, b = hex.Text:match("^#?(%x%x)(%x%x)(%x%x)$")
                if r then
                    color = Color3.fromRGB(tonumber(r, 16), tonumber(g, 16), tonumber(b, 16))
                    h, s, v = color:ToHSV()
                    apply()
                else
                    hex.Text = tohex(color)
                end
            end)
            local open = false
            HoverEl(f, bg, Theme.Element, Theme.ElementHover)
            AttachGlow(f, bg)
            f.MouseButton1Click:Connect(function()
                open = not open
                if open then
                    panel.Visible = true
                    Tween(panel, 0.22, { Size = UDim2.new(1, 0, 0, PH + 38) })
                else
                    Tween(panel, 0.18, { Size = UDim2.new(1, 0, 0, 0) })
                    task.delay(0.19, function()
                        if not open then
                            panel.Visible = false
                        end
                    end)
                end
            end)
            function obj:Set(c, silent)
                color = c
                h, s, v = c:ToHSV()
                apply(silent)
            end
            function obj:Get()
                return color
            end
            function obj:Update(c, silent)
                obj:Set(c, silent)
            end
            return Finish(obj, wrap, title, desc, cfg)
        end
        Tab.Colorpicker = Tab.ColorPicker
        function Tab:MusicPlayer(cfg)
            cfg = cfg or {}
            local f, title, desc, row, bg, wrap = ElementBase(self, { Title = "" }, 0, "Frame")
            row.Visible = false
            local Q, B = Enum.EasingStyle.Quint, Enum.EasingStyle.Back
            local body = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                LayoutOrder = 2,
                Parent = f,
            })
            New("UIListLayout", { Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder, Parent = body })
            local head = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 76),
                LayoutOrder = 1,
                Parent = body,
            })
            local coverBox = New("Frame", {
                Size = UDim2.fromOffset(76, 76),
                BackgroundColor3 = Theme.Off,
                BorderSizePixel = 0,
                ClipsDescendants = true,
                Parent = head,
            })
            Corner(coverBox, 12)
            local cbs = New("UIScale", { Scale = 1, Parent = coverBox })
            local coverStroke = Stroke(coverBox, 0.85)
            local coverIcon = New("ImageLabel", {
                BackgroundTransparency = 1,
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(30, 30),
                Parent = coverBox,
            })
            if ApplyIcon(coverIcon, "music-2") then
                coverIcon.ImageColor3 = Theme.Sub
            else
                coverIcon:Destroy()
                coverIcon = nil
            end
            local cover = New("ImageLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                ScaleType = Enum.ScaleType.Crop,
                ImageTransparency = 1,
                Parent = coverBox,
            })
            local tx = New("Frame", {
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 92, 0, 0),
                Size = UDim2.new(1, -92, 1, 0),
                Parent = head,
            })
            local col = New("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = tx })
            New("UIListLayout", {
                Padding = UDim.new(0, 2),
                SortOrder = Enum.SortOrder.LayoutOrder,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Parent = col,
            })
            local kicker = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, -20, 0, 14),
                Text = "AHORA SUENA",
                Font = Fonts.Label,
                TextSize = 11,
                TextColor3 = Theme.Sub,
                TextXAlignment = Enum.TextXAlignment.Left,
                LayoutOrder = 1,
                Parent = col,
            })
            local ttl = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 24),
                Font = Fonts.Bold,
                TextSize = 18,
                TextColor3 = Theme.Text,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                LayoutOrder = 2,
                Parent = col,
            })
            local art = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 18),
                Font = Fonts.Body,
                TextSize = 14,
                TextColor3 = Theme.Sub,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                LayoutOrder = 3,
                Parent = col,
            })
            local eq = Equalizer(tx, 14)
            eq.frame.AnchorPoint = Vector2.new(1, 0)
            eq.frame.Position = UDim2.new(1, 0, 0, 8)
            local state = {
                playing = cfg.Playing == true,
                dur = tonumber(cfg.Duration) or 0,
                pos = 0,
                shuffle = cfg.Shuffle == true,
                rep = cfg.Repeat,
                vol = math.clamp(tonumber(cfg.Volume) or 0.5, 0, 1),
                muted = false,
            }
            local function fmt(s)
                s = math.max(0, math.floor(s or 0))
                return string.format("%d:%02d", math.floor(s / 60), s % 60)
            end
            local prow = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 18),
                LayoutOrder = 2,
                Parent = body,
            })
            local function timeLabel(right)
                return New("TextLabel", {
                    BackgroundTransparency = 1,
                    AnchorPoint = Vector2.new(right and 1 or 0, 0),
                    Position = UDim2.new(right and 1 or 0, 0, 0, 0),
                    Size = UDim2.fromOffset(40, 18),
                    Font = Fonts.Medium,
                    TextSize = 11,
                    TextColor3 = Theme.Sub,
                    TextXAlignment = right and Enum.TextXAlignment.Right or Enum.TextXAlignment.Left,
                    Parent = prow,
                })
            end
            local tL, tR = timeLabel(false), timeLabel(true)
            local function renderProgress(anim)
                local fr = state.dur > 0 and math.clamp(state.pos / state.dur, 0, 1) or 0
                tL.Text = fmt(state.pos)
                tR.Text = state.dur > 0 and fmt(state.dur) or "-:--"
                return fr
            end
            local pbar
            pbar = MakeBar(prow, UDim2.new(0, 46, 0, 0), UDim2.new(1, -92, 1, 0), self.Scroller, function(v)
                state.pos = v * state.dur
                renderProgress(false)
            end, function(v)
                state.pos = v * state.dur
                Safe(cfg.OnSeek, state.pos)
            end)
            local crow = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 50),
                LayoutOrder = 3,
                Parent = body,
            })
            New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Padding = UDim.new(0, 10),
                SortOrder = Enum.SortOrder.LayoutOrder,
                Parent = crow,
            })
            local function IconBtn(order, icon, px, glyph)
                local b = New("TextButton", {
                    Text = "",
                    AutoButtonColor = false,
                    BackgroundTransparency = 1,
                    Size = UDim2.fromOffset(px + 16, px + 16),
                    LayoutOrder = order,
                    Parent = crow,
                })
                local sc = New("UIScale", { Scale = 1, Parent = b })
                local img = New("ImageLabel", {
                    BackgroundTransparency = 1,
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromScale(0.5, 0.5),
                    Size = UDim2.fromOffset(px, px),
                    Parent = b,
                })
                local lab
                if ApplyIcon(img, icon) then
                    img.ImageColor3 = Theme.Sub
                else
                    img:Destroy()
                    img = nil
                    lab = New("TextLabel", {
                        BackgroundTransparency = 1,
                        Size = UDim2.fromScale(1, 1),
                        Text = glyph,
                        Font = Fonts.Bold,
                        TextSize = px,
                        TextColor3 = Theme.Sub,
                        Parent = b,
                    })
                end
                local dot = New("Frame", {
                    AnchorPoint = Vector2.new(0.5, 1),
                    Position = UDim2.new(0.5, 0, 1, -1),
                    Size = UDim2.fromOffset(4, 4),
                    BackgroundColor3 = Theme.Accent,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    Parent = b,
                })
                Corner(dot, 2)
                local btn = { btn = b, img = img, lab = lab, dot = dot, active = false }
                function btn.color(c)
                    if img then
                        Tween(img, 0.16, { ImageColor3 = c })
                    else
                        Tween(lab, 0.16, { TextColor3 = c })
                    end
                end
                function btn.setActive(a)
                    btn.active = a
                    btn.color(a and Theme.Accent or Theme.Sub)
                    Tween(dot, 0.2, { BackgroundTransparency = a and 0 or 1 }, Q)
                end
                b.MouseEnter:Connect(function()
                    if not btn.active then
                        btn.color(Theme.Text)
                    end
                end)
                b.MouseLeave:Connect(function()
                    if not btn.active then
                        btn.color(Theme.Sub)
                    end
                    Tween(sc, 0.2, { Scale = 1 }, B)
                end)
                b.MouseButton1Down:Connect(function()
                    Tween(sc, 0.07, { Scale = 0.82 }, Q)
                end)
                b.MouseButton1Up:Connect(function()
                    Tween(sc, 0.28, { Scale = 1 }, B)
                end)
                return btn
            end
            local bShuffle = IconBtn(1, "shuffle", 18, "S")
            local bPrev = IconBtn(2, "skip-back", 22, "<")
            local playBtn = New("TextButton", {
                Text = "",
                AutoButtonColor = false,
                BackgroundColor3 = Theme.Text,
                BorderSizePixel = 0,
                Size = UDim2.fromOffset(46, 46),
                LayoutOrder = 3,
                Parent = crow,
            })
            Corner(playBtn, 23)
            local pbs = New("UIScale", { Scale = 1, Parent = playBtn })
            local function playIcon(icon, glyph)
                local holder = New("Frame", {
                    BackgroundTransparency = 1,
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromScale(0.5, 0.5),
                    Size = UDim2.fromOffset(22, 22),
                    Parent = playBtn,
                })
                local hs = New("UIScale", { Scale = 0, Parent = holder })
                local img = New("ImageLabel", {
                    BackgroundTransparency = 1,
                    Size = UDim2.fromScale(1, 1),
                    Parent = holder,
                })
                if ApplyIcon(img, icon) then
                    img.ImageColor3 = Theme.Bg
                else
                    img:Destroy()
                    New("TextLabel", {
                        BackgroundTransparency = 1,
                        Size = UDim2.fromScale(1, 1),
                        Text = glyph,
                        Font = Fonts.Bold,
                        TextSize = 20,
                        TextColor3 = Theme.Bg,
                        Parent = holder,
                    })
                end
                return hs
            end
            local sPlay = playIcon("play", ">")
            local sPause = playIcon("pause", "II")
            local bNext = IconBtn(4, "skip-forward", 22, ">")
            local bRepeat = IconBtn(5, "repeat", 18, "R")
            local badge = New("TextLabel", {
                BackgroundTransparency = 1,
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, -4, 0, 4),
                Size = UDim2.fromOffset(10, 10),
                Text = "1",
                Font = Fonts.Bold,
                TextSize = 10,
                TextColor3 = Theme.Accent,
                TextTransparency = 1,
                Parent = bRepeat.btn,
            })
            local function renderPlay(anim)
                local t = anim and 0.3 or 0
                Tween(sPlay, t, { Scale = state.playing and 0 or 1 }, state.playing and Q or B)
                Tween(sPause, t, { Scale = state.playing and 1 or 0 }, state.playing and B or Q)
                eq.set(state.playing and self:IsVisible())
                Tween(coverStroke, 0.3, { Transparency = state.playing and 0.4 or 0.85 })
                kicker.Text = state.playing and "AHORA SUENA" or "EN PAUSA"
            end
            local function renderModes()
                bShuffle.setActive(state.shuffle)
                bRepeat.setActive(state.rep ~= nil and state.rep ~= false)
                Tween(badge, 0.18, { TextTransparency = state.rep == "one" and 0 or 1 })
            end
            local vrow = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 20),
                LayoutOrder = 4,
                Visible = cfg.ShowVolume ~= false,
                Parent = body,
            })
            local vbtn = New("TextButton", {
                Text = "",
                AutoButtonColor = false,
                BackgroundTransparency = 1,
                Size = UDim2.fromOffset(20, 20),
                Parent = vrow,
            })
            local vimg = New("ImageLabel", {
                BackgroundTransparency = 1,
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(16, 16),
                Parent = vbtn,
            })
            if ApplyIcon(vimg, "volume-2") then
                vimg.ImageColor3 = Theme.Sub
            else
                vimg:Destroy()
                vimg = nil
            end
            local vpct = New("TextLabel", {
                BackgroundTransparency = 1,
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, 0, 0, 0),
                Size = UDim2.fromOffset(40, 20),
                Font = Fonts.Medium,
                TextSize = 11,
                TextColor3 = Theme.Sub,
                TextXAlignment = Enum.TextXAlignment.Right,
                Parent = vrow,
            })
            local vbar
            local function renderVol(anim)
                local v = state.muted and 0 or state.vol
                vbar.set(v, anim)
                vpct.Text = tostring(math.floor(v * 100 + 0.5)) .. "%"
                if vimg then
                    ApplyIcon(vimg, v <= 0 and "volume-x" or (v < 0.5 and "volume-1" or "volume-2"))
                    vimg.ImageColor3 = Theme.Sub
                end
            end
            vbar = MakeBar(vrow, UDim2.new(0, 30, 0, 0), UDim2.new(1, -76, 1, 0), self.Scroller, function(v)
                state.vol = v
                state.muted = false
                vpct.Text = tostring(math.floor(v * 100 + 0.5)) .. "%"
                Safe(cfg.OnVolume, v)
            end, function() end)
            vbtn.MouseButton1Click:Connect(function()
                state.muted = not state.muted
                renderVol(true)
                Safe(cfg.OnVolume, state.muted and 0 or state.vol)
            end)
            local obj = {}
            function obj:SetPlaying(b)
                b = b and true or false
                if b == state.playing then
                    return
                end
                state.playing = b
                renderPlay(true)
            end
            function obj:SetTrack(t)
                t = t or {}
                ttl.Text = t.Title or "Sin canción seleccionada"
                art.Text = t.Artist or ""
                state.dur = tonumber(t.Duration) or 0
                state.pos = 0
                pbar.set(0, false)
                renderProgress(false)
                ttl.TextTransparency = 1
                art.TextTransparency = 1
                Tween(ttl, 0.45, { TextTransparency = 0 }, Q)
                Tween(art, 0.55, { TextTransparency = 0 }, Q)
                cbs.Scale = 0.93
                Tween(cbs, 0.5, { Scale = 1 }, B)
                if t.Cover then
                    Stop(cover)
                    cover.ImageTransparency = 1
                    SetImage(cover, t.Cover)
                    Tween(cover, 0.5, { ImageTransparency = 0 }, Q)
                    if coverIcon then
                        coverIcon.Visible = false
                    end
                else
                    cover.ImageTransparency = 1
                    if coverIcon then
                        coverIcon.Visible = true
                    end
                end
            end
            function obj:SetProgress(p, d)
                if d and d > 0 then
                    state.dur = d
                end
                state.pos = p or 0
                if pbar.dragging() then
                    return
                end
                local fr = renderProgress(true)
                pbar.set(fr, true)
            end
            function obj:SetVolume(v)
                state.vol = math.clamp(v or 0, 0, 1)
                renderVol(true)
            end
            function obj:GetVolume()
                return state.vol
            end
            function obj:SetShuffle(b)
                state.shuffle = b and true or false
                renderModes()
            end
            function obj:SetRepeat(m)
                state.rep = m or nil
                renderModes()
            end
            function obj:IsPlaying()
                return state.playing
            end
            bPrev.btn.MouseButton1Click:Connect(function()
                Safe(cfg.OnPrev)
            end)
            bNext.btn.MouseButton1Click:Connect(function()
                Safe(cfg.OnNext)
            end)
            bShuffle.btn.MouseButton1Click:Connect(function()
                state.shuffle = not state.shuffle
                renderModes()
                Safe(cfg.OnShuffle, state.shuffle)
            end)
            bRepeat.btn.MouseButton1Click:Connect(function()
                if not state.rep then
                    state.rep = "all"
                elseif state.rep == "all" then
                    state.rep = "one"
                else
                    state.rep = nil
                end
                renderModes()
                Safe(cfg.OnRepeat, state.rep)
            end)
            playBtn.MouseEnter:Connect(function()
                Tween(pbs, 0.2, { Scale = 1.07 }, B)
            end)
            playBtn.MouseLeave:Connect(function()
                Tween(pbs, 0.2, { Scale = 1 }, B)
            end)
            playBtn.MouseButton1Down:Connect(function()
                Tween(pbs, 0.07, { Scale = 0.92 }, Q)
            end)
            playBtn.MouseButton1Up:Connect(function()
                Tween(pbs, 0.3, { Scale = 1.07 }, B)
            end)
            playBtn.MouseButton1Click:Connect(function()
                state.playing = not state.playing
                renderPlay(true)
                if state.playing then
                    Safe(cfg.OnPlay)
                else
                    Safe(cfg.OnPause)
                end
            end)
            obj:SetTrack({ Title = cfg.Title, Artist = cfg.Artist, Cover = cfg.Cover, Duration = cfg.Duration })
            renderPlay(false)
            table.insert(self._visibleCallbacks, function(visible) eq.set(visible and state.playing) end)
            renderModes()
            renderVol(false)
            return Finish(obj, wrap, title, desc, cfg)
        end
        function Tab:TrackList(cfg)
            cfg = cfg or {}
            local f, title, desc, row, bg, wrap = ElementBase(self, { Title = cfg.Title or "Lista", Desc = cfg.Desc, Icon = cfg.Icon }, 0, "Frame")
            local Q = Enum.EasingStyle.Quint
            local MAXH = cfg.MaxHeight or 232
            local list = New("ScrollingFrame", {
                Size = UDim2.new(1, 0, 0, 0),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ScrollBarThickness = 2,
                ScrollBarImageColor3 = Theme.Text,
                CanvasSize = UDim2.new(),
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                ClipsDescendants = true,
                LayoutOrder = 2,
                Parent = f,
            })
            New("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder, Parent = list })
            local obj = {}
            local rows = {}
            local tracks = {}
            local current, playing = nil, false
            local function fmt(s)
                s = math.max(0, math.floor(tonumber(s) or 0))
                return string.format("%d:%02d", math.floor(s / 60), s % 60)
            end
            local function styleRow(r, anim)
                local on = r.i == current
                local t = anim and 0.2 or 0
                Tween(r.btn, t, { BackgroundTransparency = on and 0.55 or 1 }, Q)
                Tween(r.ttl, t, { TextColor3 = on and Theme.Accent or Theme.Text })
                r.num.Visible = not on
                r.eq.frame.Visible = on
                r.eq.set(on and playing and self:IsVisible())
            end
            local function build()
                for _, r in ipairs(rows) do
                    r.btn:Destroy()
                end
                rows = {}
                for i, t in ipairs(tracks) do
                    if type(t) ~= "table" then
                        t = { Title = tostring(t) }
                        tracks[i] = t
                    end
                    local b = New("TextButton", {
                        Text = "",
                        AutoButtonColor = false,
                        Size = UDim2.new(1, -4, 0, 48),
                        BackgroundColor3 = Theme.ElementHover,
                        BackgroundTransparency = 1,
                        BorderSizePixel = 0,
                        LayoutOrder = i,
                        Parent = list,
                    })
                    Corner(b, 9)
                    local num = New("TextLabel", {
                        BackgroundTransparency = 1,
                        Position = UDim2.new(0, 6, 0, 0),
                        Size = UDim2.fromOffset(26, 48),
                        Text = tostring(i),
                        Font = Fonts.Medium,
                        TextSize = 13,
                        TextColor3 = Theme.Sub,
                        Parent = b,
                    })
                    local eq = Equalizer(b, 14)
                    eq.frame.AnchorPoint = Vector2.new(0.5, 0.5)
                    eq.frame.Position = UDim2.new(0, 19, 0.5, 0)
                    eq.frame.Visible = false
                    local tx = 42
                    if t.Cover then
                        local th = New("ImageLabel", {
                            BackgroundColor3 = Theme.Off,
                            BorderSizePixel = 0,
                            AnchorPoint = Vector2.new(0, 0.5),
                            Position = UDim2.new(0, 38, 0.5, 0),
                            Size = UDim2.fromOffset(34, 34),
                            ScaleType = Enum.ScaleType.Crop,
                            Parent = b,
                        })
                        Corner(th, 7)
                        SetImage(th, t.Cover)
                        tx = 80
                    end
                    local hasArtist = t.Artist ~= nil and t.Artist ~= ""
                    local ttl = New("TextLabel", {
                        BackgroundTransparency = 1,
                        Position = UDim2.new(0, tx, 0, hasArtist and 6 or 0),
                        Size = UDim2.new(1, -(tx + 56), 0, hasArtist and 20 or 48),
                        Text = t.Title or "",
                        Font = Fonts.Medium,
                        TextSize = 14,
                        TextColor3 = Theme.Text,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        TextTruncate = Enum.TextTruncate.AtEnd,
                        Parent = b,
                    })
                    if hasArtist then
                        New("TextLabel", {
                            BackgroundTransparency = 1,
                            Position = UDim2.new(0, tx, 0, 26),
                            Size = UDim2.new(1, -(tx + 56), 0, 16),
                            Text = t.Artist,
                            Font = Fonts.Body,
                            TextSize = 12,
                            TextColor3 = Theme.Sub,
                            TextXAlignment = Enum.TextXAlignment.Left,
                            TextTruncate = Enum.TextTruncate.AtEnd,
                            Parent = b,
                        })
                    end
                    if t.Duration then
                        New("TextLabel", {
                            BackgroundTransparency = 1,
                            AnchorPoint = Vector2.new(1, 0.5),
                            Position = UDim2.new(1, -10, 0.5, 0),
                            Size = UDim2.fromOffset(44, 16),
                            Text = fmt(t.Duration),
                            Font = Fonts.Medium,
                            TextSize = 12,
                            TextColor3 = Theme.Sub,
                            TextXAlignment = Enum.TextXAlignment.Right,
                            Parent = b,
                        })
                    end
                    local r = { i = i, btn = b, num = num, eq = eq, ttl = ttl }
                    rows[i] = r
                    b.MouseEnter:Connect(function()
                        if r.i ~= current then
                            Tween(b, 0.12, { BackgroundTransparency = 0.7 })
                        end
                    end)
                    b.MouseLeave:Connect(function()
                        if r.i ~= current then
                            Tween(b, 0.18, { BackgroundTransparency = 1 })
                        end
                    end)
                    b.MouseButton1Click:Connect(function()
                        obj:SetCurrent(i, true)
                        Safe(cfg.Callback, i, tracks[i])
                    end)
                    styleRow(r, false)
                end
                local h = #tracks == 0 and 0 or math.min(#tracks * 50, MAXH)
                list.Size = UDim2.new(1, 0, 0, h)
                list.Visible = #tracks > 0
            end
            function obj:SetCurrent(i, isPlaying)
                if current == i and playing == (isPlaying == true) then return end
                current = i
                playing = isPlaying and true or false
                for _, r in ipairs(rows) do
                    styleRow(r, true)
                end
                local r = rows[i]
                if r and list.AbsoluteSize.Y > 0 then
                    local y = r.btn.AbsolutePosition.Y - list.AbsolutePosition.Y + list.CanvasPosition.Y
                    if y < list.CanvasPosition.Y or y + 48 > list.CanvasPosition.Y + list.AbsoluteSize.Y then
                        Tween(list, 0.3, { CanvasPosition = Vector2.new(0, math.max(0, y - 48)) }, Q)
                    end
                end
            end
            function obj:SetPlaying(isPlaying)
                playing = isPlaying and true or false
                local r = rows[current or 0]
                if r then
                    r.eq.set(playing and self:IsVisible())
                end
            end
            function obj:GetCurrent()
                return current
            end
            function obj:Refresh(newTracks)
                tracks = newTracks or {}
                build()
            end
            tracks = cfg.Tracks or {}
            current = cfg.Current
            build()
            table.insert(self._visibleCallbacks, function(visible)
                for _, r in ipairs(rows) do r.eq.set(visible and r.i == current and playing) end
            end)
            return Finish(obj, wrap, title, desc, cfg)
        end
        function Tab:ToggleKeybind(cfg)
            cfg = cfg or {}
            cfg.Key = cfg.Key or "G"
            return Tab.Toggle(self, cfg)
        end
        function Tab:ButtonKeybind(cfg)
            cfg = cfg or {}
            cfg.Key = cfg.Key or "H"
            return Tab.Button(self, cfg)
        end
        function Tab:Image(cfg)
            cfg = type(cfg) == "string" and { Image = cfg } or cfg or {}
            self._order = self._order + 1
            local ratio = 16 / 9
            if type(cfg.AspectRatio) == "string" then
                local a, b = cfg.AspectRatio:match("^(%d+):(%d+)$")
                if a then
                    ratio = tonumber(a) / tonumber(b)
                end
            elseif type(cfg.AspectRatio) == "number" then
                ratio = cfg.AspectRatio
            end
            local slot = New("Frame", {
                Name = "NexvyrSlot",
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Size = UDim2.new(1, 0, 0, 120),
                LayoutOrder = self._order,
                Parent = self.Page,
            })
            slot:SetAttribute("NexSlot", true)
            local img = New("ImageLabel", {
                BackgroundColor3 = Theme.Element,
                BorderSizePixel = 0,
                Size = UDim2.fromScale(1, 1),
                Image = "",
                ScaleType = Enum.ScaleType.Crop,
                Parent = slot,
            })
            Corner(img, cfg.Radius or 12)
            local st = Stroke(img, 0.92)
            local fx = FadeImage(img)
            SetImage(img, cfg.Image)
            fx.watch()
            table.insert(self._slots, { slot = slot, inner = img, stroke = st, reveal = fx.reveal })
            slot:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
                local w = slot.AbsoluteSize.X
                local sc = UIS.Scale
                if w > 0 then
                    local h = math.floor(w / sc / ratio)
                    if math.abs(slot.Size.Y.Offset - h) > 1 then
                        slot.Size = UDim2.new(1, 0, 0, h)
                    end
                end
            end)
            return {
                Set = function(_, src)
                    SetImage(img, src)
                    fx.watch()
                end,
                Destroy = function()
                    slot:Destroy()
                end,
            }
        end
        function Tab:Gallery(cfg)
            cfg = cfg or {}
            self._order = self._order + 1
            local items = cfg.Items or {}
            local tile = cfg.TileSize or 92
            local radius = cfg.Radius or 14
            local picked = Color3.fromRGB(144, 238, 144)
            if typeof(cfg.SelectedColor) == "Color3" then
                picked = cfg.SelectedColor
            end
            local selected = tonumber(cfg.Selected) or 1
            local box = New("Frame", {
                Name = "NexvyrGallery",
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                LayoutOrder = self._order,
                Parent = self.Page,
            })
            New("UIGridLayout", {
                CellSize = UDim2.fromOffset(tile, tile + 22),
                CellPadding = UDim2.fromOffset(10, 8),
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Parent = box,
            })
            New("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4), Parent = box })
            local cells = {}
            local obj = {}
            local function refresh()
                for i, c in ipairs(cells) do
                    local on = i == selected
                    Tween(c.stroke, 0.22, {
                        Color = on and picked or Color3.fromRGB(255, 255, 255),
                        Transparency = on and 0 or 0.8,
                        Thickness = on and 3 or 1.5,
                    })
                    Tween(c.label, 0.2, { TextColor3 = on and picked or Theme.Sub })
                end
            end
            function obj:Select(i, silent)
                i = tonumber(i)
                if not i or not items[i] then
                    return
                end
                selected = i
                refresh()
                if not silent then
                    Safe(cfg.Callback, i, items[i])
                end
            end
            function obj:Get()
                return selected
            end
            function obj:Destroy()
                box:Destroy()
            end
            local galleryTab, page = self, self.Page
            local loading, destroyed = false, false
            local pending = {}
            local function visible()
                return not destroyed and galleryTab:IsVisible() and box.Visible
            end
            local function onScreen(image)
                local a, size = image.AbsolutePosition, image.AbsoluteSize
                local b, bounds = page.AbsolutePosition, page.AbsoluteSize
                return size.X > 0 and size.Y > 0 and bounds.X > 0 and bounds.Y > 0
                    and a.X + size.X > b.X and a.X < b.X + bounds.X
                    and a.Y + size.Y > b.Y and a.Y < b.Y + bounds.Y
            end
            local function loadVisible()
                if loading or not visible() then return end
                loading = true
                task.defer(function()
                    task.wait() 
                    while visible() do
                        local count, now = 0, os.clock()
                        for cell, started in pairs(pending) do
                            if not cell.image.Parent or cell.image.IsLoaded or now - started >= 8 then
                                pending[cell] = nil
                            else
                                count = count + 1
                            end
                        end
                        if count < 2 then
                            for _, cell in ipairs(cells) do
                                if count >= 2 then break end
                                if not cell.requested and onScreen(cell.image) then
                                    cell.requested = true
                                    local id = tostring(cell.source or ""):match("^%s*(%d+)%s*$")
                                    if id then
                                        cell.image.Image = Thumbnail(id, 150)
                                    else
                                        SetImage(cell.image, cell.source)
                                    end
                                    cell.fx.watch()
                                    pending[cell] = now
                                    count = count + 1
                                end
                            end
                        end
                        if count == 0 then break end
                        task.wait(0.1)
                    end
                    loading = false
                end)
            end
            box.Destroying:Connect(function() destroyed = true; table.clear(pending) end)
            table.insert(galleryTab._visibleCallbacks, loadVisible)
            Conn(page:GetPropertyChangedSignal("CanvasPosition"), loadVisible)
            Conn(page:GetPropertyChangedSignal("AbsoluteSize"), loadVisible)
            Conn(box:GetPropertyChangedSignal("AbsolutePosition"), loadVisible)
            Conn(box:GetPropertyChangedSignal("AbsoluteSize"), loadVisible)
            for i, item in ipairs(items) do
                if type(item) ~= "table" then
                    item = { Image = item }
                    items[i] = item
                end
                local cell = New("Frame", { BackgroundTransparency = 1, LayoutOrder = i, Parent = box })
                local img = New("ImageButton", {
                    AutoButtonColor = false,
                    BackgroundColor3 = Theme.Element,
                    BorderSizePixel = 0,
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromOffset(tile / 2, tile / 2),
                    Size = UDim2.fromOffset(tile, tile),
                    Image = "",
                    ScaleType = Enum.ScaleType.Crop,
                    Parent = cell,
                })
                Corner(img, radius)
                local stroke = New("UIStroke", {
                    Color = Color3.fromRGB(255, 255, 255),
                    Transparency = 0.8,
                    Thickness = 1.5,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    Parent = img,
                })
                local label = New("TextLabel", {
                    BackgroundTransparency = 1,
                    Position = UDim2.fromOffset(0, tile + 4),
                    Size = UDim2.new(1, 0, 0, 16),
                    Font = Fonts.Medium,
                    TextSize = 12,
                    TextColor3 = Theme.Sub,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Text = tostring(item.Name or ("#" .. i)),
                    Parent = cell,
                })
                local fx = FadeImage(img)
                cells[i] = { stroke = stroke, label = label, image = img, source = item.Image, fx = fx }
                table.insert(galleryTab._slots, { slot = box, inner = img, stroke = stroke, title = label, reveal = fx.reveal })
                local sc = New("UIScale", { Scale = 1, Parent = img })
                img.MouseEnter:Connect(function()
                    Tween(sc, 0.2, { Scale = 1.04 })
                    if i ~= selected then
                        Tween(stroke, 0.14, { Transparency = 0.5 })
                    end
                end)
                img.MouseLeave:Connect(function()
                    Tween(sc, 0.2, { Scale = 1 })
                    if i ~= selected then
                        Tween(stroke, 0.18, { Transparency = 0.8 })
                    end
                end)
                img.MouseButton1Down:Connect(function()
                    Tween(sc, 0.06, { Scale = 0.94 })
                end)
                img.MouseButton1Up:Connect(function()
                    Tween(sc, 0.2, { Scale = 1.04 }, Enum.EasingStyle.Back)
                end)
                img.Activated:Connect(function()
                    obj:Select(i)
                end)
            end
            refresh()
            loadVisible()
            return obj
        end
        function Tab:Group(cfg)
            cfg = type(cfg) == "string" and { Title = cfg } or cfg or {}
            self._order = self._order + 1
            local opened = cfg.Opened ~= false
            local wrap = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                LayoutOrder = self._order,
                Parent = self.Page,
            })
            table.insert(self._slots, { slot = wrap })
            New("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = wrap })
            local head = New("TextButton", {
                Text = "",
                AutoButtonColor = false,
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 44),
                LayoutOrder = 1,
                Parent = wrap,
            })
            local hbg = New("Frame", {
                Size = UDim2.fromScale(1, 1),
                BackgroundColor3 = Theme.Element,
                BorderSizePixel = 0,
                ZIndex = 0,
                Parent = head,
            })
            Corner(hbg, ER)
            Stroke(hbg, 0.92)
            local hasIcon = false
            if cfg.Icon then
                local ic = New("ImageLabel", {
                    BackgroundTransparency = 1,
                    AnchorPoint = Vector2.new(0, 0.5),
                    Position = UDim2.new(0, 12, 0.5, 0),
                    Size = UDim2.fromOffset(16, 16),
                    ImageColor3 = Theme.Text,
                    Parent = head,
                })
                if ApplyIcon(ic, cfg.Icon) then
                    hasIcon = true
                else
                    ic:Destroy()
                end
            end
            local gl = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.new(0, hasIcon and 36 or 12, 0, 0),
                Size = UDim2.new(1, -(hasIcon and 64 or 40), 1, 0),
                Text = cfg.Title or "Grupo",
                Font = Fonts.Medium,
                TextSize = 16,
                TextColor3 = Theme.Text,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = head,
            })
            local chevH = New("Frame", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -12, 0.5, 0),
                Size = UDim2.fromOffset(16, 16),
                BackgroundTransparency = 1,
                Rotation = opened and 180 or 0,
                Parent = head,
            })
            BuildIcon(chevH, "chevron")
            HoverEl(head, hbg, Theme.Element, Theme.ElementHover)
            AttachGlow(head, hbg)
            local content = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                LayoutOrder = 2,
                Visible = opened,
                Parent = wrap,
            })
            New("UIPadding", { PaddingLeft = UDim.new(0, 10), Parent = content })
            local layout = New("UIListLayout", {
                Padding = UDim.new(0, 6),
                SortOrder = Enum.SortOrder.LayoutOrder,
                Parent = content,
            })
            local G = { _order = 0, Page = content, Scroller = self.Scroller, _slots = self._slots }
            AttachElements(G)
            local busyG = false
            local function setOpen(o)
                if busyG or o == opened then
                    return
                end
                busyG = true
                opened = o
                Tween(chevH, 0.2, { Rotation = o and 180 or 0 })
                if o then
                    content.AutomaticSize = Enum.AutomaticSize.None
                    content.Size = UDim2.new(1, 0, 0, 0)
                    content.ClipsDescendants = true
                    content.Visible = true
                    task.wait()
                    Tween(content, 0.22, { Size = UDim2.new(1, 0, 0, layout.AbsoluteContentSize.Y) })
                    task.delay(0.24, function()
                        content.AutomaticSize = Enum.AutomaticSize.Y
                        content.Size = UDim2.new(1, 0, 0, 0)
                        content.ClipsDescendants = false
                        busyG = false
                    end)
                else
                    local hgt = content.AbsoluteSize.Y
                    content.AutomaticSize = Enum.AutomaticSize.None
                    content.Size = UDim2.new(1, 0, 0, hgt)
                    content.ClipsDescendants = true
                    Tween(content, 0.2, { Size = UDim2.new(1, 0, 0, 0) })
                    task.delay(0.21, function()
                        content.Visible = false
                        busyG = false
                    end)
                end
            end
            head.MouseButton1Click:Connect(function()
                setOpen(not opened)
            end)
            G.Open = function()
                setOpen(true)
            end
            G.Close = function()
                setOpen(false)
            end
            G.Destroy = function()
                wrap:Destroy()
            end
            G.SetTitle = function(_, t)
                gl.Text = t
            end
            return G
        end
    end
    local function DeferTabControls(tab)
        local pending = {}
        local methods = {"Section", "Divider", "Space", "Paragraph", "Note", "Button", "Toggle", "Slider", "Dropdown", "Colorpicker", "ColorPicker", "Gallery", "MusicPlayer", "TrackList"}
        local mounted = false
        function tab:_Mount()
            if mounted or Window.Destroyed then return end
            mounted = true
            InstantDepth = InstantDepth + 1
            local lastOrder = self._order
            for _, build in ipairs(pending) do
                local ok, err = pcall(build)
                if not ok then warn("[NEXVYR UI] " .. tostring(err)) end
            end
            self._order = lastOrder
            table.clear(pending)
            InstantDepth = InstantDepth - 1
        end
        for _, kind in ipairs(methods) do
            local create = tab[kind]
            if type(create) == "function" then
                tab[kind] = function(self, options, ...)
                    if mounted then return create(self, options, ...) end
                    if type(options) == "table" and options.Key ~= nil then return create(self, options, ...) end
                    self._order = self._order + 1
                    local order = self._order
                    local args = table.pack(...)
                    local c = type(options) == "table" and table.clone(options) or options
                    local config = type(c) == "table" and c or {}
                    local actual, destroyed = nil, false
                    local value, selection, values, updates = nil, {}, config.Values or {}, {}
                    local proxy = {}
                    local function selectedValues()
                        local result = {}
                        for _, v in ipairs(values) do if selection[v] then result[#result + 1] = v end end
                        if config.Multi then return result end
                        return result[1]
                    end
                    local function setSelection(v)
                        selection = {}
                        if type(v) == "table" then for _, x in ipairs(v) do selection[x] = true end
                        elseif v ~= nil then selection[v] = true end
                    end
                    local vt = type(config.Value) == "table" and config.Value or {}
                    local min, max, step = vt.Min or config.Min or 0, vt.Max or config.Max or 100, config.Step or 1
                    if kind == "Toggle" then value = config.Value == true or config.Default == true
                    elseif kind == "Slider" then value = math.clamp(vt.Default or (type(config.Value) == "number" and config.Value) or config.Default or min, min, max)
                    elseif kind == "Dropdown" then setSelection(config.Value ~= nil and config.Value or config.Default)
                    elseif kind == "Colorpicker" or kind == "ColorPicker" then value = config.Default or Color3.fromRGB(255,255,255)
                    elseif kind == "Gallery" then value = tonumber(config.Selected) or 1 end
                    function proxy:Get()
                        if actual then return actual:Get() end
                        if kind == "Dropdown" then return selectedValues() end
                        return value
                    end
                    function proxy:Set(v, silent)
                        if destroyed then return end
                        if actual then return actual:Set(v, silent) end
                        if kind == "Toggle" then value = v and true or false
                        elseif kind == "Slider" then
                            v = math.clamp(math.floor((v-min)/step+0.5)*step+min,min,max)
                            if value == v then return end
                            value = v
                        elseif kind == "Dropdown" then setSelection(v); v = selectedValues()
                        else value = v end
                        if not silent then
                            if kind == "Dropdown" then Safe(config.Callback, v) else Safe(config.Callback, value) end
                        end
                    end
                    function proxy:Select(v, silent)
                        if destroyed then return end
                        if actual then return actual:Select(v, silent) end
                        if kind == "Gallery" then
                            v = tonumber(v)
                            local item = v and (config.Items or {})[v]
                            if not item then return end
                            value = v
                            if not silent then Safe(config.Callback, v, item) end
                        else self:Set(v, silent) end
                    end
                    function proxy:Refresh(newValues, keep)
                        if destroyed then return end
                        if actual then return actual:Refresh(newValues, keep) end
                        if kind == "Dropdown" then values = newValues or {}; if not keep then selection = {} end
                        else updates.Refresh = table.pack(newValues, keep) end
                    end
                    function proxy:Destroy()
                        destroyed = true
                        if actual and actual.Destroy then actual:Destroy() end
                    end
                    for _, name in ipairs({"SetTitle","SetDesc","SetVisible","SetSubtitle","SetTrack","SetPlaying","SetProgress","SetCurrent","SetVolume","SetShuffle","SetRepeat","Lock","Unlock"}) do
                        proxy[name] = function(_, ...)
                            if destroyed then return end
                            if actual then if actual[name] then return actual[name](actual, ...) end; return end
                            updates[name] = table.pack(...)
                        end
                    end
                    table.insert(pending, function()
                        if destroyed then return end
                        self._order = order - 1
                        local callback = config.Callback
                        if kind == "Toggle" then config.Value = false; config.Default = false; config.Callback = nil
                        elseif kind == "Slider" then config.Value = {Min=min,Max=max,Default=value}
                        elseif kind == "Dropdown" then config.Values = values; config.Value = nil; config.Default = nil
                        elseif kind == "Gallery" then config.Selected = value
                        elseif kind == "Colorpicker" or kind == "ColorPicker" then config.Default = value end
                        actual = create(self, c, table.unpack(args, 1, args.n))
                        if kind == "Toggle" then
                            config.Callback = callback
                            actual:Set(value, true)
                            for i = #Window._toggles, 1, -1 do
                                if Window._toggles[i] == actual then table.remove(Window._toggles, i); break end
                            end
                        elseif kind == "Dropdown" then
                            local raw = {}; for v in pairs(selection) do raw[#raw+1] = v end
                            actual:Set(raw, true)
                        end
                        for _, name in ipairs({"Refresh","SetTitle","SetDesc","SetVisible","SetSubtitle","SetTrack","SetVolume","SetShuffle","SetRepeat","SetPlaying","SetCurrent","SetProgress","Lock","Unlock"}) do
                            local a = updates[name]
                            if a and actual and actual[name] then actual[name](actual, table.unpack(a, 1, a.n)) end
                        end
                        table.clear(updates)
                    end)
                    if kind == "Toggle" then
                        table.insert(Window._toggles, proxy)
                        if value then Safe(config.Callback, true) end
                    end
                    return proxy
                end
            end
        end
    end
    local function CreateTab(cfg, parent, nextOrder)
        cfg = type(cfg) == "string" and { Title = cfg } or cfg or {}
        local Tab = { _order = 0, Selected = false, Locked = cfg.Locked == true, _slots = {}, _tok = 0, _visibleCallbacks = {}, _rc = {} }
        local btn = New("TextButton", {
            Name = cfg.Title or "Tab",
            Text = "",
            AutoButtonColor = false,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, cfg.Desc and 54 or 42),
            LayoutOrder = (nextOrder or NextOrder)(),
            Parent = parent or TabList,
        })
        local tabInner = New("Frame", {
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Size = UDim2.fromScale(1, 1),
            Parent = btn,
        })
        local IdleText = PhotoTabs and Color3.fromRGB(222, 222, 228) or Theme.Sub
        local TabBg = New("Frame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = PhotoTabs and Color3.fromRGB(20, 20, 24) or Theme.Accent,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 0,
            Parent = tabInner,
        })
        Corner(TabBg, 10)
        local tabStroke, tabTop, accentBar, tabGlow
        if PhotoTabs then
            tabStroke = New("UIStroke", {
                Color = Color3.fromRGB(72, 72, 84),
                Thickness = 1,
                Transparency = 1,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                Parent = TabBg,
            })
            tabTop = New("Frame", {
                Position = UDim2.fromOffset(10, 0),
                Size = UDim2.new(1, -20, 0, 1),
                BackgroundColor3 = Color3.fromRGB(88, 88, 100),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ZIndex = 1,
                Parent = TabBg,
            })
            accentBar = New("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 0, 0.5, 0),
                Size = UDim2.fromOffset(3, 22),
                BackgroundColor3 = RedAccent,
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ZIndex = 3,
                Parent = tabInner,
            })
            Corner(accentBar, 2)
            tabGlow = New("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 0, 0.5, 0),
                Size = UDim2.fromOffset(18, 26),
                BackgroundColor3 = RedAccent,
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ZIndex = 2,
                Parent = tabInner,
            })
            New("UIGradient", {
                Rotation = 0,
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 0.5),
                    NumberSequenceKeypoint.new(1, 1),
                }),
                Parent = tabGlow,
            })
            btn.MouseEnter:Connect(function()
                if not Tab.Selected then Tween(TabBg, 0.12, { BackgroundTransparency = 0.92 }) end
            end)
            btn.MouseLeave:Connect(function()
                if not Tab.Selected then Tween(TabBg, 0.16, { BackgroundTransparency = 1 }) end
            end)
        else
            New("UIGradient", {
                Rotation = 0,
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 0),
                    NumberSequenceKeypoint.new(0.45, 0.35),
                    NumberSequenceKeypoint.new(1, 1),
                }),
                Parent = TabBg,
            })
        end
        local chip, iconImg
        local hasIcon = false
        if cfg.Icon then
            chip = New("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 12, 0.5, 0),
                Size = UDim2.fromOffset(28, 28),
                BackgroundColor3 = Theme.Text,
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ZIndex = 2,
                Parent = tabInner,
            })
            Corner(chip, 9)
            iconImg = New("ImageLabel", {
                BackgroundTransparency = 1,
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(18, 18),
                ImageColor3 = IdleText,
                ZIndex = 2,
                Parent = chip,
            })
            if ApplyIcon(iconImg, cfg.Icon) then
                hasIcon = true
            else
                chip:Destroy()
                chip, iconImg = nil, nil
            end
        end
        local labelX = hasIcon and 52 or 18
        local labelY = cfg.Desc and 8 or 0
        local label = New("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.new(0, labelX, 0, labelY),
            Size = UDim2.new(1, -(labelX + 8), 0, cfg.Desc and 20 or 42),
            Text = cfg.Title or "Tab",
            Font = Fonts.Medium,
            TextSize = 15,
            TextColor3 = IdleText,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 2,
            Parent = tabInner,
        })
        FitLabel(label, 11)
        if cfg.Desc then
            New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.new(0, labelX, 0, 28),
                Size = UDim2.new(1, -(labelX + 8), 0, 16),
                Text = cfg.Desc,
                Font = Fonts.Body,
                TextSize = 12,
                TextColor3 = Theme.Sub,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 2,
                Parent = tabInner,
            })
        end
        local Page = New("ScrollingFrame", {
            Name = cfg.Title or "Page",
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 2,
            ScrollBarImageColor3 = Theme.Text,
            ScrollBarImageTransparency = 0.85,
            CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            Visible = false,
            Parent = Pages,
        })
        New("UIPadding", {
            PaddingTop = UDim.new(0, 10),
            PaddingBottom = UDim.new(0, 30),
            PaddingLeft = UDim.new(0, 10),
            PaddingRight = UDim.new(0, 12),
            Parent = Page,
        })
        New("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = Page })
        if cfg.ShowTabTitle then
            Tab._order = Tab._order + 1
            New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 30),
                Text = cfg.Title or "",
                RichText = true,
                Font = Fonts.Serif,
                TextSize = 26,
                TextColor3 = Theme.Text,
                TextXAlignment = Enum.TextXAlignment.Left,
                LayoutOrder = Tab._order,
                Parent = Page,
            })
        end
        Tab.Page = Page
        Tab.Scroller = Page
        Tab._inner, Tab._label, Tab._icon = tabInner, label, iconImg
        if PhotoTabs then
            Tab._fx = {
                { TabBg, "BackgroundTransparency" },
                { accentBar, "BackgroundTransparency" },
                { tabGlow, "BackgroundTransparency" },
                { tabTop, "BackgroundTransparency" },
                { tabStroke, "Transparency" },
            }
        end
        function Tab:IsVisible() return self.Selected and not Window.Hidden and not Window._booting and not Window.Destroyed end
        function Tab:_Visibility()
            for _, callback in ipairs(self._visibleCallbacks) do pcall(callback, self:IsVisible()) end
        end
        function Tab:_Replay(extra)
            for _, cancel in ipairs(self._rc) do
                cancel()
            end
            table.clear(self._rc)
            if not self.Selected or Window.Hidden or not CanAnimate() then
                return
            end
            local n = 0
            for _, e in ipairs(self._slots) do
                local inner = e.inner
                if inner and inner.Parent and e.slot.Visible then
                    n = n + 1
                    if n > 24 then
                        break
                    end
                    local fades = { { inner, "BackgroundTransparency" } }
                    if e.stroke then
                        fades[#fades + 1] = { e.stroke, "Transparency" }
                    end
                    if e.image then
                        fades[#fades + 1] = { e.image, "ImageTransparency" }
                    end
                    if e.title then
                        fades[#fades + 1] = { e.title, "TextTransparency" }
                    end
                    if e.desc then
                        fades[#fades + 1] = { e.desc, "TextTransparency" }
                    end
                    local delay = (extra or 0) + (n - 1) * 0.04
                    self._rc[#self._rc + 1] = SlideIn(inner, fades, delay, 26, 0.42)
                    if e.reveal then
                        e.reveal(delay)
                    end
                end
            end
        end
        function Tab:_Select()
            if self.Selected then
                return
            end
            self.Selected = true
            if self._Mount then self:_Mount() end
            Tween(TabBg, 0.2, { BackgroundTransparency = PhotoTabs and 0.05 or 0.86 })
            if PhotoTabs then
                Tween(tabStroke, 0.2, { Transparency = 0.6 })
                Tween(tabTop, 0.2, { BackgroundTransparency = 0.45 })
                Tween(accentBar, 0.2, { BackgroundTransparency = 0 })
                Tween(tabGlow, 0.2, { BackgroundTransparency = 0 })
            end
            Tween(label, 0.15, { TextColor3 = Theme.Text, Position = UDim2.new(0, labelX, 0, labelY) })
            if chip then
                Tween(iconImg, 0.15, { ImageColor3 = Theme.Text })
            end
            Page.Visible = true
            if self._Visibility then self:_Visibility() end
            self:_Replay(0.02)
        end
        function Tab:_Deselect()
            if not self.Selected then
                return
            end
            self.Selected = false
            for _, d in ipairs(Window._dd) do
                d:Close(true)
            end
            Tween(TabBg, 0.15, { BackgroundTransparency = 1 })
            Tween(label, 0.15, { TextColor3 = IdleText })
            if PhotoTabs then
                Tween(tabStroke, 0.15, { Transparency = 1 })
                Tween(tabTop, 0.15, { BackgroundTransparency = 1 })
                Tween(accentBar, 0.15, { BackgroundTransparency = 1 })
                Tween(tabGlow, 0.15, { BackgroundTransparency = 1 })
            end
            if chip then
                Tween(chip, 0.15, { BackgroundTransparency = 1 })
                Tween(iconImg, 0.15, { ImageColor3 = IdleText })
            end
            for _, cancel in ipairs(self._rc) do
                cancel()
            end
            table.clear(self._rc)
            Page.Visible = false
            if self._Visibility then self:_Visibility() end
        end
        function Tab:Select()
            SelectTab(self)
        end
        function Tab:SetTitle(t)
            label.Text = t
        end
        function Tab:Lock()
            Tab.Locked = true
            Tween(label, 0.15, { TextTransparency = 0.55 })
        end
        function Tab:Unlock()
            Tab.Locked = false
            Tween(label, 0.15, { TextTransparency = 0 })
        end
        function Tab:Destroy()
            for i, t in ipairs(Window.Tabs) do
                if t == Tab then
                    table.remove(Window.Tabs, i)
                    break
                end
            end
            btn:Destroy()
            Page:Destroy()
        end
        btn.MouseEnter:Connect(function()
            if not Tab.Selected then
                Tween(TabBg, 0.14, { BackgroundTransparency = 0.95 })
                Tween(label, 0.12, { Position = UDim2.new(0, labelX + 2, 0, labelY), TextColor3 = Theme.Text })
            end
        end)
        btn.MouseLeave:Connect(function()
            if not Tab.Selected then
                Tween(TabBg, 0.18, { BackgroundTransparency = 1 })
                Tween(label, 0.12, { Position = UDim2.new(0, labelX, 0, labelY), TextColor3 = Theme.Sub })
            end
        end)
        AttachGlow(btn, TabBg)
        btn.MouseButton1Click:Connect(function()
            if Tab.Locked then
                return
            end
            SelectTab(Tab)
        end)
        AttachElements(Tab)
        if Window._lazyTabs and cfg.Lazy ~= false then DeferTabControls(Tab) end
        if Tab.Locked then
            Tab:Lock()
        end
        table.insert(Window.Tabs, Tab)
        if #Window.Tabs == 1 and not cfg.DeferSelect and not Window._deferOpen then
            task.defer(function()
                SelectTab(Tab)
            end)
        end
        return Tab
    end
    function Window:Tab(cfg)
        return CreateTab(cfg)
    end
    function Window:SelectTab(t)
        if type(t) == "number" then
            t = Window.Tabs[t]
        end
        if t then
            SelectTab(t)
        end
    end
    function Window:Open()
        Window:Restore()
    end
    function Window:Close()
        Window:Minimize()
    end
    function Window:Toggle()
        if Window.Hidden then
            Window:Restore()
        else
            Window:Minimize()
        end
    end
    function Window:ToggleFullscreen()
        Window:ToggleMaximize()
    end
    function Window:SetToggleKey(k)
        ToggleKey = k
    end
    function Window:SetSize(u)
        Root.Size = u
        Fit()
    end
    function Window:OnOpen(cb)
        table.insert(Window._cb.Open, cb)
    end
    function Window:OnClose(cb)
        table.insert(Window._cb.Close, cb)
    end
    function Window:OnDestroy(cb)
        table.insert(Window._cb.Destroy, cb)
    end
    function Window:LockAll()
        for _, t in ipairs(Window.Tabs) do
            t:Lock()
        end
    end
    function Window:UnlockAll()
        for _, t in ipairs(Window.Tabs) do
            t:Unlock()
        end
    end
    function Window:Divider()
        local h = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 10),
            LayoutOrder = NextOrder(),
            Parent = TabList,
        })
        New("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 6, 0.5, 0),
            Size = UDim2.new(1, -12, 0, 1),
            BackgroundColor3 = Theme.Border,
            BackgroundTransparency = 0.88,
            BorderSizePixel = 0,
            Parent = h,
        })
        return { Destroy = function() h:Destroy() end }
    end
    function Window:Section(cfg)
        cfg = type(cfg) == "string" and { Title = cfg } or cfg or {}
        local opened = cfg.Opened ~= false
        local Section = {}
        local secOrder = 0
        local function nextTab()
            secOrder = secOrder + 1
            return secOrder
        end
        local wrap = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = NextOrder(),
            Parent = TabList,
        })
        New("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder, Parent = wrap })
        local head = New("TextButton", {
            Text = "",
            AutoButtonColor = false,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 32),
            LayoutOrder = 1,
            Parent = wrap,
        })
        local lx = 6
        if cfg.Icon then
            local ii = New("ImageLabel", {
                BackgroundTransparency = 1,
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 6, 0.5, 0),
                Size = UDim2.fromOffset(14, 14),
                ImageColor3 = Theme.Sub,
                Parent = head,
            })
            if ApplyIcon(ii, cfg.Icon) then
                lx = 26
            else
                ii:Destroy()
            end
        end
        local label = New("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.new(0, lx, 0, 0),
            Size = UDim2.new(1, -(lx + 28), 1, 0),
            Text = string.upper(cfg.Title or "Sección"),
            Font = Fonts.Label,
            TextSize = 12,
            TextColor3 = Theme.Sub,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 2,
            Parent = head,
        })
        FitLabel(label, 9)
        local chev = New("Frame", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -6, 0.5, 0),
            Size = UDim2.fromOffset(14, 14),
            BackgroundTransparency = 1,
            Rotation = opened and 0 or -90,
            Parent = head,
        })
        BuildIcon(chev, "chevron", 12)
        for _, d in ipairs(chev:GetDescendants()) do
            if d:IsA("ImageLabel") then
                d.ImageColor3 = Theme.Sub
            elseif d:IsA("Frame") then
                d.BackgroundColor3 = Theme.Sub
            end
        end
        head.MouseEnter:Connect(function()
            Tween(label, 0.12, { TextColor3 = Theme.Text })
        end)
        head.MouseLeave:Connect(function()
            Tween(label, 0.16, { TextColor3 = Theme.Sub })
        end)
        local content = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = 2,
            Visible = opened,
            Parent = wrap,
        })
        local layout = New("UIListLayout", {
            Padding = UDim.new(0, 4),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = content,
        })
        local busySec = false
        local function setOpen(o)
            if busySec or o == opened then
                return
            end
            busySec = true
            opened = o
            Tween(chev, 0.2, { Rotation = o and 0 or -90 })
            if o then
                content.AutomaticSize = Enum.AutomaticSize.None
                content.Size = UDim2.new(1, 0, 0, 0)
                content.ClipsDescendants = true
                content.Visible = true
                task.wait()
                Tween(content, 0.24, { Size = UDim2.new(1, 0, 0, layout.AbsoluteContentSize.Y) }, Enum.EasingStyle.Quint)
                task.delay(0.26, function()
                    content.AutomaticSize = Enum.AutomaticSize.Y
                    content.Size = UDim2.new(1, 0, 0, 0)
                    content.ClipsDescendants = false
                    busySec = false
                end)
            else
                local hgt = content.AbsoluteSize.Y / math.max(UIS.Scale, 0.01)
                content.AutomaticSize = Enum.AutomaticSize.None
                content.Size = UDim2.new(1, 0, 0, hgt)
                content.ClipsDescendants = true
                Tween(content, 0.2, { Size = UDim2.new(1, 0, 0, 0) }, Enum.EasingStyle.Quint)
                task.delay(0.22, function()
                    content.Visible = false
                    busySec = false
                end)
            end
        end
        head.MouseButton1Click:Connect(function()
            setOpen(not opened)
        end)
        function Section:Tab(c)
            return CreateTab(c, content, nextTab)
        end
        function Section:Open()
            setOpen(true)
        end
        function Section:Close()
            setOpen(false)
        end
        function Section:Toggle()
            setOpen(not opened)
        end
        function Section:IsOpen()
            return opened
        end
        function Section:SetTitle(t)
            label.Text = string.upper(t or "")
        end
        function Section:Destroy()
            wrap:Destroy()
        end
        return Section
    end
    function Window:FinishInitialization(tab)
        if Window.Destroyed or not Window._booting then return end
        if tab then Window:SelectTab(tab) elseif Window.Tabs[1] then Window:SelectTab(Window.Tabs[1]) end
        Window._booting = false
        Booting = false
        Root.Visible = not Window.Hidden
        if not Window.Hidden then FadeIn(MotionEnabled and 0.45 or 0) end
        for _, t in ipairs(Window.Tabs) do if t._Visibility then t:_Visibility() end end
        if not Window.Hidden then
            for _, t in ipairs(Window.Tabs) do
                if t.Selected then
                    t:_Replay(0.1)
                end
            end
            Window:_ReplayTabs()
        end
    end
    if not Window._deferOpen then task.defer(function() Window:FinishInitialization() end) end
    return Window
end
return NexvyrLibrary

end)()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local MarketplaceService = game:GetService("MarketplaceService")
local HttpService = game:GetService("HttpService")
local workspace = game:GetService("Workspace")
local TeleportService = game:GetService("TeleportService")
local SoundService = game:GetService("SoundService")

local player = Players.LocalPlayer
while not player do task.wait() player = Players.LocalPlayer end

local camera = workspace.CurrentCamera
local mouse = player:GetMouse()

local fovVisiblePreference = false
local fovRadius = 120
local autoShootEnabled = false
local autoShootAgresivoEnabled = false
local autoShootTargetPart = "Cabeza"
local silentAimManualEnabled = false
local silentAimFovEnabled = false
local silentAimTargetPart = "Cabeza"
local teamCheckEnabled = true
local espEnabled = false
local espColor = Color3.fromRGB(255, 255, 255)
local espSettings = { Glow = true }
local KillAllEnabled = false
local hitboxEnabled = false
local hitboxInvisible = false
local hitboxSize = 3.5
local hitboxColor = Color3.fromRGB(255, 0, 0)

local animacionActualActiva = nil
local misAnimacionesOriginales = nil
local UIElements = {}
local NotificationsEnabled = false

local Keybinds = { ToggleUI = "RightControl", ToggleKillAll = "K" }

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "NexvyrHub_Overlays"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.DisplayOrder = 999
screenGui.Parent = player:WaitForChild("PlayerGui")

-- INTRO JULYHUB: logo proporcionado por el usuario durante 5 segundos.
local introStartedAt = os.clock()
local intro
do
    intro = Instance.new("Frame")
    intro.Name = "JulyHub_Intro"
    intro.Size = UDim2.fromScale(1, 1)
    intro.BackgroundColor3 = Color3.new(0, 0, 0)
    intro.BorderSizePixel = 0
    intro.ZIndex = 1000
    intro.Parent = screenGui

    local logo = Instance.new("ImageLabel")
    logo.Name = "JulyHub_IntroLogo"
    logo.BackgroundTransparency = 1
    logo.AnchorPoint = Vector2.new(0.5, 0.5)
    logo.Position = UDim2.fromScale(0.5, 0.5)
    logo.Size = UDim2.fromScale(1, 1)
    logo.Image = "rbxassetid://99214923382256"
    logo.ScaleType = Enum.ScaleType.Fit
    logo.ZIndex = 1001
    logo.Parent = intro
end

local espFolder = Instance.new("Folder")
espFolder.Name = "NexvyrESPFolder"
espFolder.Parent = screenGui

local function makeDraggable(guiObject, objectToMove, callback)
    local dragging, dragInput, dragStart, startPos, moved = false, nil, nil, nil, false
    local function isClickInput(input)
        return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
    end
    guiObject.InputBegan:Connect(function(input)
        if not isClickInput(input) then return end
        dragging = true; moved = false; dragStart = input.Position; startPos = objectToMove.Position
    end)
    guiObject.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input ~= dragInput or not dragging then return end
        local delta = input.Position - dragStart
        if delta.Magnitude > 6 then moved = true end
        if moved then
            objectToMove.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if not isClickInput(input) or not dragging then return end
        dragging = false
        if not moved and callback then callback() end
    end)
end

local NotifContainer = Instance.new("Frame")
NotifContainer.Name = "NexvyrMinimalNotifs"
NotifContainer.Size = UDim2.new(0, 300, 0.5, 0)
NotifContainer.AnchorPoint = Vector2.new(1, 1)
NotifContainer.Position = UDim2.new(1, -20, 1, -20)
NotifContainer.BackgroundTransparency = 1
NotifContainer.Parent = screenGui

local layout = Instance.new("UIListLayout", NotifContainer)
layout.VerticalAlignment = Enum.VerticalAlignment.Bottom
layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Padding = UDim.new(0, 8)

local function showBottomMessage(text)
    if not NotificationsEnabled then return end
end

-- JulyHub integrado directamente con NexvyrLibrary (sin cargar WindUI externo).
local Window = NexvyrLibrary:CreateWindow({
    Title = "🍓 JulyHub",
    Author = "Julioproyects",
    Theme = "Dark",
    Style = "Nexvyr",
    -- Sin Background personalizado: Nexvyr usa su fondo original de librería.
    FloatCircle = true,
    FloatWidth = 66,
    FloatHeight = 66,
    FloatImage = "rbxassetid://117158650437982",
    FloatText = "🍓JulyHub",
    Size = UDim2.fromOffset(580, 460),
    ToggleKey = Enum.KeyCode.RightShift,
    Notifications = true,
    Animations = true,
    Transitions = true,
})

-- Compatibilidad para la llamada de cambio de tema que usaba WindUI.
local WindUI = { SetTheme = function() end }

local MainSection = Window:Section({ Title = "MAIN FEATURES" })
local TrollSection = Window:Section({ Title = "CONFIGS & EXTRAS" })
local OwnersSection = Window:Section({ Title = "Owners" })

local Tabs = {
    Inicio = MainSection:Tab({ Title = "Home" }),
    Aim = MainSection:Tab({ Title = "Aim" }),
    Vis = MainSection:Tab({ Title = "Visuals" }),
    Farm = MainSection:Tab({ Title = "Auto Farm" }),
    KillAll = MainSection:Tab({ Title = "Kill All" }),
    Hitbox = MainSection:Tab({ Title = "Hitbox" }),
    Animaciones = MainSection:Tab({ Title = "Animations" }),
    Sonidos = TrollSection:Tab({ Title = "Sounds" }),
    Guardado = TrollSection:Tab({ Title = "Save Settings" }),
    Music = TrollSection:Tab({ Title = "Music" }),
    Emotes = TrollSection:Tab({ Title = "Emotes" }),
    Items = TrollSection:Tab({ Title = "Items" }),
    ArmasVisuales = TrollSection:Tab({ Title = "Weapon Visuals" }),
    PowerColor = TrollSection:Tab({ Title = "Power Color" }),
    Com = TrollSection:Tab({ Title = "Community" }),
    Credits = TrollSection:Tab({ Title = "Credits" }),
    Settings = TrollSection:Tab({ Title = "Settings" }),
    Botones = TrollSection:Tab({ Title = "Buttons" }),
    Movement = TrollSection:Tab({ Title = "Movement" }),
    Owners = OwnersSection:Tab({ Title = "Owners" })
}

-- Adapta las descripciones del formato WindUI al formato de Nexvyr.
for _, tab in pairs(Tabs) do
    local paragraphOriginal = tab.Paragraph
    tab.Paragraph = function(self, cfg)
        cfg = cfg or {}
        if cfg.Desc == nil and cfg.Content ~= nil then
            local copy = {}
            for k, v in pairs(cfg) do copy[k] = v end
            copy.Desc = copy.Content
            cfg = copy
        end
        return paragraphOriginal(self, cfg)
    end
end


-- POWER COLOR | COSMETIC LOCAL WEAPON COLORS
-- Only changes the local visual color of a selected Tool; no combat behavior.
do
    local Players = game:GetService("Players")
    local LocalPlayer = Players.LocalPlayer
    local selectedToolName = nil
    local selectedTool = nil
    local selectedColor = Color3.fromRGB(40, 140, 255)
    local rainbowEnabled = false
    local rainbowToken = 0
    local toolByLabel = {}

    local function getToolParts(tool)
        local parts = {}
        if not tool or not tool.Parent then return parts end
        for _, obj in ipairs(tool:GetDescendants()) do
            if obj:IsA("BasePart") then
                parts[#parts + 1] = obj
            end
        end
        return parts
    end

    local function collectTools()
        local found, labels, seen = {}, {}, {}
        local character = LocalPlayer.Character
        local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
        local containers = { character, backpack }
        for _, container in ipairs(containers) do
            if container then
                for _, obj in ipairs(container:GetChildren()) do
                    if obj:IsA("Tool") then
                        local label = obj.Name
                        if seen[label] then
                            label = label .. (container == character and " [Equipped]" or " [Backpack]")
                        end
                        if not seen[label] then
                            seen[label] = true
                            found[label] = obj
                            labels[#labels + 1] = label
                        end
                    end
                end
            end
        end
        table.sort(labels)
        toolByLabel = found
        return labels
    end

    local toolDropdown = Tabs.PowerColor:Dropdown({
        Title = "Select Weapon or Knife",
        Desc = "Choose a Tool from your character or backpack.",
        Values = {},
        Value = nil,
        Searchable = true,
        Callback = function(value)
            selectedToolName = value
            selectedTool = toolByLabel[value]
            rainbowEnabled = false
            rainbowToken = rainbowToken + 1
        end,
    })

    Tabs.PowerColor:Button({
        Title = "Refresh Weapon List",
        Desc = "Scan your equipped items and backpack.",
        Icon = "solar:refresh-bold",
        Variant = "Secondary",
        Callback = function()
            local labels = collectTools()
            toolDropdown:Refresh(labels, false)
            if #labels == 0 then
                selectedTool, selectedToolName = nil, nil
                Window:Notify({ Title = "Power Color", Content = "No weapons or knives were found.", Duration = 3 })
            end
        end,
    })

    Tabs.PowerColor:ColorPicker({
        Title = "Choose Weapon Color",
        Desc = "Pick the color to apply to the selected item.",
        Default = selectedColor,
        Callback = function(color)
            selectedColor = color
        end,
    })

    local function getSelectedParts()
        if not selectedTool or not selectedTool.Parent then
            return nil
        end
        return getToolParts(selectedTool)
    end

    Tabs.PowerColor:Button({
        Title = "Add Color to the Weapon or Knife",
        Desc = "Apply your selected color to the chosen item.",
        Icon = "solar:palette-bold",
        Variant = "Primary",
        Callback = function()
            rainbowEnabled = false
            rainbowToken = rainbowToken + 1
            local parts = getSelectedParts()
            if not parts or #parts == 0 then
                Window:Notify({ Title = "Power Color", Content = "Select a valid weapon or knife first.", Duration = 3 })
                return
            end
            for _, part in ipairs(parts) do
                if part.Parent then
                    pcall(function() part.Color = selectedColor end)
                end
            end
            Window:Notify({ Title = "Power Color", Content = "Color applied to " .. selectedTool.Name .. ".", Duration = 3 })
        end,
    })

    Tabs.PowerColor:Button({
        Title = "Rainbow",
        Desc = "Toggle a smooth rainbow color on the selected item.",
        Icon = "solar:palette-round-bold",
        Variant = "Secondary",
        Callback = function()
            if rainbowEnabled then
                rainbowEnabled = false
                rainbowToken = rainbowToken + 1
                return
            end
            local parts = getSelectedParts()
            if not parts or #parts == 0 then
                Window:Notify({ Title = "Power Color", Content = "Select a valid weapon or knife first.", Duration = 3 })
                return
            end
            rainbowEnabled = true
            rainbowToken = rainbowToken + 1
            local myToken = rainbowToken
            task.spawn(function()
                local hue = 0
                while rainbowEnabled and rainbowToken == myToken and selectedTool and selectedTool.Parent do
                    hue = (hue + 0.012) % 1
                    local color = Color3.fromHSV(hue, 1, 1)
                    for i = #parts, 1, -1 do
                        local part = parts[i]
                        if part and part.Parent then
                            pcall(function() part.Color = color end)
                        else
                            table.remove(parts, i)
                        end
                    end
                    if #parts == 0 then break end
                    task.wait(0.08)
                end
                if rainbowToken == myToken then rainbowEnabled = false end
            end)
        end,
    })
end

-- MOVEMENT: FIXED PLATFORM (plataforma estable debajo del personaje).
do
    local platformEnabled = false
    local platformPart = nil
    local platformConnection = nil

    local function removeFixedPlatform()
        platformEnabled = false
        if platformConnection then
            platformConnection:Disconnect()
            platformConnection = nil
        end
        if platformPart then
            platformPart:Destroy()
            platformPart = nil
        end
    end

    local function createFixedPlatform()
        if platformPart and platformPart.Parent then return end
        platformPart = Instance.new("Part")
        platformPart.Name = "JulyHub_FixedPlatform"
        platformPart.Size = Vector3.new(6, 0.45, 6)
        platformPart.Anchored = true
        platformPart.CanCollide = true
        platformPart.CanTouch = false
        platformPart.CanQuery = false
        platformPart.Material = Enum.Material.SmoothPlastic
        platformPart.Color = Color3.fromRGB(35, 45, 65)
        platformPart.Transparency = 0.12
        platformPart.Parent = workspace
        local edge = Instance.new("SelectionBox")
        edge.Name = "JulyHub_PlatformEdge"
        edge.Adornee = platformPart
        edge.LineThickness = 0.035
        edge.Color3 = Color3.fromRGB(90, 155, 255)
        edge.SurfaceTransparency = 1
        edge.Parent = platformPart

        platformConnection = RunService.Heartbeat:Connect(function()
            if not platformEnabled then return end
            local character = player.Character
            local root = character and character:FindFirstChild("HumanoidRootPart")
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            if root and humanoid and platformPart and platformPart.Parent then
                platformPart.CFrame = CFrame.new(root.Position.X, root.Position.Y - 3.65, root.Position.Z)
            end
        end)
    end

    Tabs.Movement:Section({ Title = "MOVEMENT", Icon = "solar:running-bold" })
    Tabs.Movement:Toggle({
        Title = "FIXED PLATFORM",
        Desc = "Activa una plataforma estable debajo de tu personaje.",
        Value = false,
        Callback = function(value)
            platformEnabled = value
            if value then
                createFixedPlatform()
            else
                removeFixedPlatform()
            end
        end
    })

    player.CharacterRemoving:Connect(function()
        removeFixedPlatform()
    end)
end

-- BOTONES FLOTANTES: accesos visuales de demostracion, movibles en movil y PC.
-- No ejecutan automatizaciones de combate ni modifican las funciones del juego.
do
    local floatingButtons = {}
    local buttonNames = {
        {key = "Silent", label = "SILENT"},
        {key = "Hitbox", label = "HITBOX"},
        {key = "ESP", label = "ESP"},
        {key = "Kill All", label = "KILL"},
        {key = "Invisible", label = "INVIS"},
        {key = "AutoShoot", label = "AUTO"}
    }

    local function setFloatingButton(item, enabled)
        if enabled and not floatingButtons[item.key] then
            local bubble = Instance.new("TextButton")
            bubble.Name = "JulyHub_Float_" .. item.key:gsub("%s", "")
            bubble.Size = UDim2.fromOffset(104, 42)
            bubble.Position = UDim2.new(1, -122, 0.22, (#floatingButtons % 6) * 50)
            bubble.BackgroundColor3 = Color3.fromRGB(35, 5, 10)
            bubble.BackgroundTransparency = 0.04
            bubble.Text = item.label
            bubble.TextColor3 = Color3.fromRGB(255, 245, 245)
            bubble.TextSize = 11
            bubble.Font = Enum.Font.Cartoon
            bubble.TextStrokeColor3 = Color3.fromRGB(95, 0, 12)
            bubble.TextStrokeTransparency = 0.15
            bubble.AutoButtonColor = false
            bubble.Visible = true
            bubble.ZIndex = 50
            bubble.Parent = screenGui

            local corner = Instance.new("UICorner")
            corner.CornerRadius = UDim.new(0, 10)
            corner.Parent = bubble
            local fill = Instance.new("UIGradient")
            fill.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(55, 3, 12)),
                ColorSequenceKeypoint.new(0.28, Color3.fromRGB(175, 12, 35)),
                ColorSequenceKeypoint.new(0.52, Color3.fromRGB(255, 105, 115)),
                ColorSequenceKeypoint.new(0.72, Color3.fromRGB(120, 5, 25)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(35, 2, 9))
            })
            fill.Rotation = 20
            fill.Parent = bubble
            TweenService:Create(fill, TweenInfo.new(2.4, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), {Rotation = 380}):Play()

            local stroke = Instance.new("UIStroke")
            stroke.Thickness = 2.2
            stroke.Color = Color3.fromRGB(255, 65, 80)
            stroke.Transparency = 0.05
            stroke.Parent = bubble
            local shine = Instance.new("UIGradient")
            shine.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(105, 0, 18)),
                ColorSequenceKeypoint.new(0.35, Color3.fromRGB(255, 95, 105)),
                ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 235, 225)),
                ColorSequenceKeypoint.new(0.7, Color3.fromRGB(245, 35, 60)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(105, 0, 18))
            })
            shine.Parent = stroke
            TweenService:Create(shine, TweenInfo.new(1.7, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), {Rotation = 360}):Play()
            makeDraggable(bubble, bubble)
            bubble.Activated:Connect(function()
                local old = bubble.Size
                TweenService:Create(bubble, TweenInfo.new(0.1), {Size = UDim2.fromOffset(98, 39)}):Play()
                task.delay(0.12, function()
                    if bubble and bubble.Parent then
                        TweenService:Create(bubble, TweenInfo.new(0.1), {Size = old}):Play()
                    end
                end)
            end)
            floatingButtons[item.key] = bubble
        elseif not enabled and floatingButtons[item.key] then
            floatingButtons[item.key]:Destroy()
            floatingButtons[item.key] = nil
        end
    end

    Tabs.Botones:Section({Title = "Botones flotantes", Icon = "solar:widget-2-bold"})
    Tabs.Botones:Paragraph({Title = "Accesos movibles", Content = "Activa cada acceso para mostrarlo en pantalla. Son movibles con el dedo o el mouse y usan estilo arcade rojo metálico."})
    for _, item in ipairs(buttonNames) do
        Tabs.Botones:Toggle({
            Title = item.key,
            Default = false,
            Callback = function(value)
                setFloatingButton(item, value)
            end
        })
    end
end

local COLORES_NEUTROS = {
    ["White"] = true,
    ["Medium stone grey"] = true,
    ["Medium Stone Grey"] = true,
    ["Really black"] = true,
    ["Really Black"] = true,
    ["Institutional white"] = true,
    ["Institutional White"] = true,
    ["Ghost grey"] = true,
    ["Ghost Grey"] = true,
}

local function esColorVerde(c)
    if typeof(c) ~= "Color3" then return false end
    return c.G >= 0.55 and c.G > c.R and c.G > c.B and (c.G - c.R) >= 0.15 and (c.G - c.B) >= 0.15
end

local function guiTieneVerde(obj)
    if not obj then return false end
    local okBg, bg = pcall(function() return obj.BackgroundColor3 end)
    if okBg and bg and esColorVerde(bg) then return true end
    if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
        local okT, tc = pcall(function() return obj.TextColor3 end)
        if okT and tc and esColorVerde(tc) then return true end
    end
    if obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
        local okI, ic = pcall(function() return obj.ImageColor3 end)
        if okI and ic and esColorVerde(ic) then return true end
    end
    return false
end

local function contenedorTieneVerde(container)
    if not container then return false end
    for _, desc in ipairs(container:GetDescendants()) do
        if desc:IsA("GuiObject") and guiTieneVerde(desc) then
            return true
        end
        if desc:IsA("Highlight") then
            if esColorVerde(desc.FillColor) or esColorVerde(desc.OutlineColor) then
                return true
            end
        end
        if desc:IsA("ParticleEmitter") then
            local ok, cs = pcall(function() return desc.Color end)
            if ok and cs then
                local c0 = cs.Keypoints and cs.Keypoints[1] and cs.Keypoints[1].Value
                if c0 and esColorVerde(c0) then return true end
            end
        end
        if desc:IsA("PointLight") or desc:IsA("SpotLight") then
            local ok, c = pcall(function() return desc.Color end)
            if ok and esColorVerde(c) then return true end
        end
        if desc:IsA("BillboardGui") then
            for _, sub in ipairs(desc:GetDescendants()) do
                if sub:IsA("GuiObject") and guiTieneVerde(sub) then return true end
            end
        end
    end
    return false
end

local marcaAliadoCache = {}
local MARCA_CACHE_TTL = 1.0

local function invalidarMarcaAliado(targetPlayer)
    if targetPlayer then marcaAliadoCache[targetPlayer] = nil end
end

local ATTRS_ALIADO = {
    "IsAlly","Ally","AllyMarker","isAlly","is_ally","ally",
    "Teammate","isTeammate","is_teammate","IsTeammate",
    "Friendly","isFriendly","IsFriendly","is_friendly"
}

local function tieneMarcaAliado(targetPlayer)
    if not targetPlayer then return false end
    local now = os.clock()
    local cached = marcaAliadoCache[targetPlayer]
    if cached and (now - cached.time) < MARCA_CACHE_TTL then
        return cached.value
    end

    local resultado = false
    local char = targetPlayer.Character

    for _, attrName in ipairs(ATTRS_ALIADO) do
        local v1 = targetPlayer:GetAttribute(attrName)
        if v1 == true or v1 == "true" or v1 == "Ally" or v1 == "ally" then
            resultado = true; break
        end
        if char then
            local v2 = char:GetAttribute(attrName)
            if v2 == true or v2 == "true" or v2 == "Ally" or v2 == "ally" then
                resultado = true; break
            end
        end
    end

    if not resultado then
        local myAttr = player:GetAttribute("Team") or player:GetAttribute("team")
        local otherAttr = targetPlayer:GetAttribute("Team") or targetPlayer:GetAttribute("team")
        if myAttr ~= nil and otherAttr ~= nil and myAttr ~= "" and otherAttr ~= "" and myAttr == otherAttr then
            resultado = true
        end
    end

    if not resultado and char then
        local head = char:FindFirstChild("Head")
        if head then
            for _, child in ipairs(head:GetChildren()) do
                if child:IsA("BillboardGui") and contenedorTieneVerde(child) then resultado = true; break end
                if child:IsA("Highlight") and (esColorVerde(child.FillColor) or esColorVerde(child.OutlineColor)) then resultado = true; break end
                if child:IsA("Attachment") and contenedorTieneVerde(child) then resultado = true; break end
            end
        end
    end

    if not resultado and char then
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if hrp then
            for _, child in ipairs(hrp:GetChildren()) do
                if child:IsA("BillboardGui") and contenedorTieneVerde(child) then resultado = true; break end
                if child:IsA("Attachment") and contenedorTieneVerde(child) then resultado = true; break end
                if child:IsA("Highlight") and (esColorVerde(child.FillColor) or esColorVerde(child.OutlineColor)) then resultado = true; break end
            end
        end
    end

    if not resultado and char then
        for _, child in ipairs(char:GetChildren()) do
            if child:IsA("Highlight") then
                if esColorVerde(child.FillColor) or esColorVerde(child.OutlineColor) then resultado = true; break end
            end
        end
    end

    if not resultado and char then
        local head = char:FindFirstChild("Head")
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if head and contenedorTieneVerde(head) then resultado = true end
        if not resultado and hrp and contenedorTieneVerde(hrp) then resultado = true end
    end

    marcaAliadoCache[targetPlayer] = { value = resultado, time = now }
    return resultado
end

local function isEnemy(targetPlayer)
    if not targetPlayer or targetPlayer == player then return false end

    if tieneMarcaAliado(targetPlayer) then return false end

    if not teamCheckEnabled then return true end

    local myColorName = player.TeamColor and player.TeamColor.Name or "White"
    local otherColorName = targetPlayer.TeamColor and targetPlayer.TeamColor.Name or "White"
    local myColorNeutral = COLORES_NEUTROS[myColorName] == true
    local otherColorNeutral = COLORES_NEUTROS[otherColorName] == true
    if not myColorNeutral and not otherColorNeutral then
        if player.TeamColor == targetPlayer.TeamColor then
            return false
        else
            return true
        end
    end

    if player.Team ~= nil and targetPlayer.Team ~= nil then
        if player.Team == targetPlayer.Team then return false end
        return true
    end

    local myAttr = player:GetAttribute("Team") or player:GetAttribute("team")
    local otherAttr = targetPlayer:GetAttribute("Team") or targetPlayer:GetAttribute("team")
    if myAttr ~= nil and otherAttr ~= nil and myAttr ~= "" and otherAttr ~= "" then
        return myAttr ~= otherAttr
    end

    return true
end

local function esCompaneroDeEquipo(targetPlayer)
    if not targetPlayer or targetPlayer == player then return true end

    local myColor = player.TeamColor
    local otherColor = targetPlayer.TeamColor
    if myColor and otherColor then
        local myName = myColor.Name
        local otherName = otherColor.Name
        local myNeutral = COLORES_NEUTROS[myName] == true
        local otherNeutral = COLORES_NEUTROS[otherName] == true
        if not myNeutral and not otherNeutral then
            return myColor == otherColor
        end
    end

    if player.Team and targetPlayer.Team then
        return player.Team == targetPlayer.Team
    end

    local myAttr = player:GetAttribute("Team") or player:GetAttribute("team")
    local otherAttr = targetPlayer:GetAttribute("Team") or targetPlayer:GetAttribute("team")
    if myAttr and otherAttr and myAttr ~= "" and otherAttr ~= "" then
        return myAttr == otherAttr
    end

    return false
end

local function estaEnLobby()
    local char = player.Character
    if not char then return true end
    if char:FindFirstChildOfClass("ForceField") then return true end
    if player.Team then
        local tName = string.lower(player.Team.Name)
        if string.find(tName, "lobby") or string.find(tName, "spectat") or string.find(tName, "espectador") or string.find(tName, "menu") or string.find(tName, "dead") then
            return true
        end
    end
    return false
end

local function IsInMatchStrict()
    local gui = player:FindFirstChild("PlayerGui")
    if not gui then return false end
    local main = gui:FindFirstChild("Main") or gui

    local gameFrame = main:FindFirstChild("MainGameFrame")
    if not gameFrame or not gameFrame.Visible then return false end

    local score = gameFrame:FindFirstChild("IngameScore")
    local timer = score and score:FindFirstChild("Timer")
    if not timer then return false end
    if not (timer:IsA("TextLabel") or timer:IsA("TextButton") or timer:IsA("TextBox")) then
        return false
    end

    local txt = tostring(timer.Text or ""):gsub("%s", "")
    if txt == "" then return false end
    if string.find(txt, "-") then return false end
    if txt == "0:00" or txt == "00:00" or txt == "0:0" then return false end

    return txt:match("^%d+:%d%d$") ~= nil
end

local function IsInMatchOrLoading()
    local gui = player:FindFirstChild("PlayerGui")
    if not gui then return false end
    local main = gui:FindFirstChild("Main") or gui
    local gameFrame = main:FindFirstChild("MainGameFrame")
    if not gameFrame or not gameFrame.Visible then return false end

    local gameAttr = player:GetAttribute("Game")
    if gameAttr == nil or gameAttr == "" then return false end

    return true
end

local function esEnemigoValido(targetPlayer)
    if not targetPlayer or targetPlayer == player then return false end
    if not isEnemy(targetPlayer) then return false end
    local char = targetPlayer.Character
    if not char then return false end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return false end
    if char:FindFirstChildOfClass("ForceField") then return false end
    if targetPlayer.Team then
        local tName = string.lower(targetPlayer.Team.Name)
        if string.find(tName, "lobby") or string.find(tName, "spectat") or string.find(tName, "espectador") or string.find(tName, "menu") or string.find(tName, "dead") then
            return false
        end
    end
    return true
end

local function esCuchillo(item)
    if not item or not item:IsA("Tool") then return false end
    if item:FindFirstChild("Slash") or item:FindFirstChild("SlashStart") then return true end
    local nombre = string.lower(item.Name)
    if string.find(nombre, "knife") or string.find(nombre, "cuchillo") or string.find(nombre, "dagger") then return true end
    return false
end

local function esPistola(item)
    if not item or not item:IsA("Tool") then return false end
    if item:FindFirstChild("Throw", true) or item:FindFirstChild("KnifeClient", true) or item:FindFirstChild("KnifeServer", true) then return false end
    if esCuchillo(item) then return false end
    local nombre = string.lower(item.Name)
    local ignorar = {"combat", "fist", "wallet", "phone", "punch", "boombox", "radio", "knife", "blade", "cuchillo", "dagger", "kunai", "sword", "toy", "juguete", "pizza", "burger", "teddy", "balloon", "drink", "food"}
    for _, palabra in ipairs(ignorar) do if string.find(nombre, palabra) then return false end end
    return true
end

local function obtenerPistola()
    local char = player.Character
    if not char then return nil end
    local backpack = player:FindFirstChildOfClass("Backpack")
    if char then for _, item in ipairs(char:GetChildren()) do if esPistola(item) then return item end end end
    if backpack then for _, item in ipairs(backpack:GetChildren()) do if esPistola(item) then return item end end end
    return nil
end

local function estaRecargando(arma)
    if not arma or not arma:IsA("Tool") then return false end

    for _, name in ipairs({"Reloading", "IsReloading", "reloading", "isReloading", "Reload", "reload"}) do
        local v = arma:GetAttribute(name)
        if v == true or v == "true" then return true end
    end

    for _, child in ipairs(arma:GetChildren()) do
        if child:IsA("BoolValue") and child.Value == true then
            local n = string.lower(child.Name)
            if string.find(n, "reload") or string.find(n, "recarg") then
                return true
            end
        end
    end

    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        for _, track in ipairs(hum:GetPlayingAnimationTracks()) do
            local animId = track.Animation and track.Animation.AnimationId or ""
            if string.find(string.lower(animId), "reload") then
                return true
            end
        end
    end

    for _, s in ipairs(arma:GetDescendants()) do
        if s:IsA("Sound") and s.Playing then
            local n = string.lower(s.Name)
            if string.find(n, "reload") or string.find(n, "recarg") then
                return true
            end
        end
    end

    return false
end

for _, p in ipairs(Players:GetPlayers()) do
    if p ~= player then
        p.CharacterAdded:Connect(function() invalidarMarcaAliado(p) end)
    end
end
Players.PlayerAdded:Connect(function(p)
    if p ~= player then
        p.CharacterAdded:Connect(function() invalidarMarcaAliado(p) end)
    end
end)
Players.PlayerRemoving:Connect(function(p) invalidarMarcaAliado(p) end)
player.CharacterAdded:Connect(function() for p in pairs(marcaAliadoCache) do marcaAliadoCache[p] = nil end end)

local ConnectionManager = {}
ConnectionManager.__index = ConnectionManager

function ConnectionManager.new() return setmetatable({ Items = {} }, ConnectionManager) end
function ConnectionManager:Add(task) self.Items[#self.Items + 1] = task; return task end
function ConnectionManager:Cleanup()
    for i = #self.Items, 1, -1 do
        local item = self.Items[i]
        self.Items[i] = nil
        local t = typeof(item)
        if t == "RBXScriptConnection" then pcall(function() item:Disconnect() end)
        elseif t == "Instance" then pcall(function() item:Destroy() end)
        elseif t == "function" then pcall(item) end
    end
end

local function limpiarHitboxes()
    for _, targetPlayer in ipairs(Players:GetPlayers()) do
        local character = targetPlayer.Character
        if character then
            local hitbox = character:FindFirstChild("GhostHitbox")
            if hitbox then hitbox:Destroy() end
        end
    end
end

task.spawn(function()
    while task.wait(0.2) do
        if not hitboxEnabled then continue end
        if not IsInMatchStrict() then
            limpiarHitboxes()
            continue
        end
        local tamanoObjetivo = Vector3.new(hitboxSize, hitboxSize, hitboxSize)
        local transObjetivo = hitboxInvisible and 1 or 0.6
        for _, targetPlayer in ipairs(Players:GetPlayers()) do
            if targetPlayer ~= player and not esCompaneroDeEquipo(targetPlayer) and isEnemy(targetPlayer) then
                local character = targetPlayer.Character
                if character then
                    local rootPart = character:FindFirstChild("HumanoidRootPart")
                    local humanoid = character:FindFirstChildOfClass("Humanoid")
                    if rootPart and humanoid and humanoid.Health > 0 then
                        local hitbox = character:FindFirstChild("GhostHitbox")
                        if not hitbox then
                            hitbox = Instance.new("Part")
                            hitbox.Name = "GhostHitbox"
                            hitbox.Size = tamanoObjetivo
                            hitbox.Transparency = transObjetivo
                            hitbox.Color = hitboxColor
                            hitbox.CanCollide = false
                            hitbox.Massless = true
                            hitbox.CanQuery = true
                            hitbox.CFrame = rootPart.CFrame
                            hitbox.Parent = character
                            local weld = Instance.new("WeldConstraint")
                            weld.Part0 = rootPart
                            weld.Part1 = hitbox
                            weld.Parent = hitbox
                        else
                            if hitbox.Size ~= tamanoObjetivo then hitbox.Size = tamanoObjetivo end
                            if hitbox.Transparency ~= transObjetivo then hitbox.Transparency = transObjetivo end
                            if hitbox.Color ~= hitboxColor then hitbox.Color = hitboxColor end
                            if not hitbox.CanQuery then hitbox.CanQuery = true end
                        end
                    else
                        local hitbox = character:FindFirstChild("GhostHitbox")
                        if hitbox then hitbox:Destroy() end
                    end
                end
            else
                local char = targetPlayer.Character
                if char then
                    local hb = char:FindFirstChild("GhostHitbox")
                    if hb then hb:Destroy() end
                end
            end
        end
    end
end)

local PadZoneConfig = {
    ["Right Platforms"] = {
        ["1v1"] = { ZoneName = "PadZone1", MainPad = "Pad1", AltPad = "Pad2" },
        ["2v2"] = { ZoneName = "PadZone2", MainPad = "Pad1", AltPad = "Pad2" },
        ["3v3"] = { ZoneName = "PadZone3", MainPad = "Pad1", AltPad = "Pad2" },
        ["4v4"] = { ZoneName = "PadZone4", MainPad = "Pad1", AltPad = "Pad2" }
    },
    ["Left Platforms"] = {
        ["1v1"] = { ZoneName = "PadZone5", MainPad = "Pad1", AltPad = "Pad2" },
        ["2v2"] = { ZoneName = "PadZone6", MainPad = "Pad1", AltPad = "Pad2" },
        ["3v3"] = { ZoneName = "PadZone7", MainPad = "Pad1", AltPad = "Pad2" },
        ["4v4"] = { ZoneName = "PadZone8", MainPad = "Pad1", AltPad = "Pad2" }
    }
}

AutoTeleportMainAlt = {}
AutoTeleportMainAlt.__index = AutoTeleportMainAlt

function AutoTeleportMainAlt.new()
    return setmetatable({
        Running = false, Connections = ConnectionManager.new(), Acc = 0, TickInterval = 0.5,
        ActiveRole = nil, DuelType = "1v1", PlatformRow = "Right Platforms",
        LastTeleport = 0, LastVote = 0, LastCancel = 0,
        TeleportCooldown = 0.5, VoteCooldown = 1, CancelCooldown = 1,
        VotedMap = nil, HighlightedPad = nil, PadColors = {}, ManualHold = false,
    }, AutoTeleportMainAlt)
end

function AutoTeleportMainAlt:GetActiveRole()
    if self.ActiveRole == "Main" then return "Main" end
    if self.ActiveRole == "Alt" then return "Alt" end
    return nil
end

function AutoTeleportMainAlt:GetRoot()
    local char = player.Character
    if not char then return nil end
    local root = char:FindFirstChild("HumanoidRootPart")
    if root and root:IsA("BasePart") then return root end
    return nil
end

function AutoTeleportMainAlt:GetHumanoid()
    local char = player.Character
    return char and char:FindFirstChildOfClass("Humanoid") or nil
end

function AutoTeleportMainAlt:Attr(name)
    local v = player:GetAttribute(name)
    if typeof(v) == "string" and v ~= "" then return v end
    return nil
end

function AutoTeleportMainAlt:Snapshot()
    local gameAttr = self:Attr("Game")
    local mapAttr = self:Attr("Map")
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local alive = hum ~= nil and hum.Health > 0 and root ~= nil
    return { Game = gameAttr, Map = mapAttr, InGame = gameAttr ~= nil, InMap = gameAttr ~= nil and mapAttr ~= nil, Alive = alive }
end

function AutoTeleportMainAlt:IsOnMatch()
    local s = self:Snapshot()
    return s and s.InGame == true and s.InMap ~= true and s.Alive
end

function AutoTeleportMainAlt:IsQueued() return self:Snapshot().InGame == true end

function AutoTeleportMainAlt:ResolvePad(role)
    local rowConfig = PadZoneConfig[self.PlatformRow] or PadZoneConfig["Right Platforms"]
    local cfg = rowConfig[self.DuelType] or rowConfig["1v1"]
    local padZones = workspace:FindFirstChild("PadZones")
    if not padZones then return nil end
    local zone = padZones:FindFirstChild(cfg.ZoneName)
    if not zone then return nil end
    local padName = (role == "Alt") and cfg.AltPad or cfg.MainPad
    local holder = zone:FindFirstChild(padName)
    if not holder then return nil end
    local pad = holder:FindFirstChild("Pad")
    if pad and pad:IsA("BasePart") then return pad end
    return nil
end

function AutoTeleportMainAlt:IsOnPad(pad)
    if not pad then return false end
    local root = self:GetRoot()
    if not root then return false end
    local rel = pad.CFrame:PointToObjectSpace(root.Position)
    local half = pad.Size / 2
    return math.abs(rel.X) <= half.X + 0.5 and math.abs(rel.Z) <= half.Z + 0.5 and rel.Y >= -(half.Y + 6) and rel.Y <= half.Y + 14
end

function AutoTeleportMainAlt:MarkPad(pad, isAlt)
    if not pad then self:UnmarkPad(); return end
    if self.HighlightedPad == pad then return end
    self:UnmarkPad()
    self.HighlightedPad = pad
    self.PadColors[pad] = { Color = pad.Color, Transparency = pad.Transparency }
    pcall(function()
        pad.Color = isAlt and Color3.fromRGB(255, 70, 70) or Color3.fromRGB(70, 145, 255)
        pad.Transparency = 0.5
    end)
end

function AutoTeleportMainAlt:UnmarkPad()
    if self.HighlightedPad and self.PadColors[self.HighlightedPad] then
        local pad = self.HighlightedPad
        local saved = self.PadColors[pad]
        pcall(function()
            if pad.Parent then
                pad.Color = saved.Color
                pad.Transparency = saved.Transparency
            end
        end)
    end
    self.HighlightedPad = nil
end

function AutoTeleportMainAlt:FindVoteRemote()
    local pkgs = ReplicatedStorage:FindFirstChild("Packages")
    local net = pkgs and pkgs:FindFirstChild("Networking")
    local r = net and net:FindFirstChild("RF/Voting/Vote")
    if r and r:IsA("RemoteFunction") then return r end
    return nil
end

function AutoTeleportMainAlt:FindVisibleMapVote()
    local pg = player:FindFirstChild("PlayerGui")
    local main = pg and pg:FindFirstChild("Main")
    local mv = main and main:FindFirstChild("MapVoting")
    local holder = mv and mv:FindFirstChild("VotingHolder")
    if not holder then return nil end
    for _, b in ipairs(holder:GetChildren()) do
        if b:IsA("ImageButton") and b.Visible and b.Name ~= "" then return b.Name end
    end
    return nil
end

function AutoTeleportMainAlt:VoteMap()
    local s = self:Snapshot()
    if not self:IsOnMatch() then return end
    if self.VotedMap == s.Game then return end
    local now = os.clock()
    if now - (self.LastVote or 0) < self.VoteCooldown then return end
    self.LastVote = now
    local target = self:FindVisibleMapVote()
    local rf = self:FindVoteRemote()
    if not (target and rf) then return end
    self.VotedMap = s.Game
    pcall(function() rf:InvokeServer(target) end)
end

function AutoTeleportMainAlt:FindSetStateRemote()
    local pkgs = ReplicatedStorage:FindFirstChild("Packages")
    local net = pkgs and pkgs:FindFirstChild("Networking")
    local r = net and net:FindFirstChild("RE/Match/SetStatePlr")
    if r and r:IsA("RemoteEvent") then return r end
    return nil
end

function AutoTeleportMainAlt:CancelQueue()
    local now = os.clock()
    if now - (self.LastCancel or 0) < self.CancelCooldown then return end
    local ev = self:FindSetStateRemote()
    if not ev then return end
    self.LastCancel = now
    pcall(function() ev:FireServer("REMOVE") end)
end

function AutoTeleportMainAlt:HideGameFrame()
    local pg = player:FindFirstChild("PlayerGui")
    local main = pg and pg:FindFirstChild("Main")
    local mgf = main and main:FindFirstChild("MainGameFrame")
    if mgf and mgf:IsA("GuiObject") then pcall(function() mgf.Visible = false end) end
end

function AutoTeleportMainAlt:HoldCenter()
    local hum = self:GetHumanoid()
    local root = self:GetRoot()
    if hum and root then pcall(function() hum:MoveTo(root.Position) end) end
end

function AutoTeleportMainAlt:Teleport(pad)
    if not pad then return end
    local root = self:GetRoot()
    local hum = self:GetHumanoid()
    if not (root and hum) then return end
    pcall(function()
        root.AssemblyAngularVelocity = Vector3.zero
        root.AssemblyLinearVelocity = Vector3.zero
        self:CancelQueue()
        self:HideGameFrame()
        hum:MoveTo(pad.Position)
    end)
end

function AutoTeleportMainAlt:Process()
    if not self.Running then return end
    local s = self:Snapshot()
    if s.InGame then
        self:UnmarkPad(); self:HoldCenter(); self:VoteMap(); return
    end
    local role = self:GetActiveRole()
    if not role then self:UnmarkPad(); return end
    local pad = self:ResolvePad(role)
    self:MarkPad(pad, role == "Alt")
    if not pad then return end
    if self:IsOnPad(pad) then return end
    local now = os.clock()
    if not self.ManualHold and now - (self.LastTeleport or 0) < self.TeleportCooldown then return end
    self.LastTeleport = now
    self:Teleport(pad)
end

function AutoTeleportMainAlt:Kick() if self.Running then self:Process() end end

function AutoTeleportMainAlt:Start()
    if self.Running then return end
    self.Running = true
    self.Acc = 0; self.LastTeleport = 0; self.LastVote = 0; self.LastCancel = 0
    self.Connections:Add(player:GetAttributeChangedSignal("Game"):Connect(function() task.defer(function() if self.Running then self:Process() end end) end))
    self.Connections:Add(player:GetAttributeChangedSignal("Map"):Connect(function() task.defer(function() if self.Running then self:Process() end end) end))
    self.Connections:Add(player:GetAttributeChangedSignal("Team"):Connect(function() task.defer(function() if self.Running then self:Process() end end) end))
    self.Connections:Add(RunService.Heartbeat:Connect(function(dt)
        if not self.Running then return end
        self.Acc = self.Acc + dt
        if self.Acc >= self.TickInterval then self.Acc = 0; self:Process() end
    end))
    self:Process()
end

function AutoTeleportMainAlt:Stop()
    if not self.Running then return end
    self.Running = false
    self.Connections:Cleanup()
    self.Connections = ConnectionManager.new()
    self:UnmarkPad()
    self.VotedMap = nil
end

AutoTeleportMainAltInstance = AutoTeleportMainAlt.new()

local KILLALL_MOVE_SPEED               = 39.9
local KILLALL_APPROACH_DISTANCE        = 2.5
local KILLALL_APPROACH_TOLERANCE       = 0.35
local KILLALL_SWING_INTERVAL           = 0.5
local KILLALL_SAFE_GROUND_THRESHOLD    = 3
local KILLALL_STICK_MAX_TIME           = 2.5
local KILLALL_STICK_MAX_DISTANCE       = 20
local KILLALL_VOID_PROTECTION          = 15
local KILLALL_HEALTH_STALL_TIME        = 1.5
local KILLALL_TARGET_GRACE_TIME        = 1.2
local KILLALL_PITCH_DEGREES            = 90
local KILLALL_HEIGHT_OFFSET            = 1.9
local KILLALL_HIDE_DEPTH               = 4
local KILLALL_HIDE_DURATION            = 0.5
local KILLALL_KNIFE_RANGE_Y            = 4.5
local KILLALL_PREDICTION_TIME          = 0.08

local KILLALL_JITTER_AMPLITUDE         = 0.8
local KILLALL_JITTER_SWITCH_MIN        = 0.05
local KILLALL_JITTER_SWITCH_MAX        = 0.12
local KILLALL_JITTER_LERP_SPEED        = 25

local KILLALL_UNDERGROUND_DEPTH        = 5
local KILLALL_UNDERGROUND_TOLERANCE    = 1.5

local KILLALL_TRIGGER_RADIUS           = 6.0
local KILLALL_VALIDATION_TOLERANCE     = 1.0
local KILLALL_VALIDATION_FRAMES        = 3

local KillAll = {}
KillAll.__index = KillAll

function KillAll.new()
    return setmetatable({
        running = false,
        connections = ConnectionManager.new(),
        savedCollisions = {},
        swingAccumulator = 0,
        safePosition = nil,
        sticking = false,
        stickingStartTime = 0,
        lastEnemyHealth = nil,
        lastHealthChangeTime = 0,
        lastTargetSeenTime = 0,
        currentTarget = nil,
        lockedTargetPlayer = nil,
        lastStickTarget = nil,
        lastStickTargetHum = nil,
        hiding = false,
        hidingUntil = 0,
        targetFloor = nil,
        targetFloorY = nil,
        lastFloorTarget = nil,
        inKnifeRangeNow = false,
        forceDescent = false,
        jitterSide = 1,
        jitterCurrent = 0,
        jitterNextSwitch = 0,
        lastSetCFrame = nil,
        validFrames = 0,
        killActivated = false,
    }, KillAll)
end

function KillAll:DisableCollisions()
    local char = player.Character
    if not char then return end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") and part.CanCollide then
            if self.savedCollisions[part] == nil then
                self.savedCollisions[part] = part.CanCollide
            end
            part.CanCollide = false
        end
    end
end

function KillAll:RestoreCollisions()
    for part, value in pairs(self.savedCollisions) do
        if part.Parent then
            pcall(function() part.CanCollide = value end)
        end
    end
    table.clear(self.savedCollisions)
end

function KillAll:GetRoot(p)
    local char = p and p.Character
    if not char then return nil end
    local root = char:FindFirstChild("HumanoidRootPart")
    if root and root:IsA("BasePart") then return root end
    return nil
end

function KillAll:GetHumanoid(p)
    local char = p and p.Character
    return char and char:FindFirstChildOfClass("Humanoid") or nil
end

function KillAll:GetFloorY(targetRoot)
    local hum = targetRoot.Parent and targetRoot.Parent:FindFirstChildOfClass("Humanoid")
    local hip = hum and tonumber(hum.HipHeight) or 2
    return targetRoot.Position.Y - hip - targetRoot.Size.Y / 2
end

function KillAll:GetPlatformFloorY(targetRoot)
    if not targetRoot then return nil end
    if self.lastFloorTarget == targetRoot and self.targetFloorY then
        return self.targetFloorY
    end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { player.Character, targetRoot.Parent }
    local origin = targetRoot.Position + Vector3.new(0, 3, 0)
    local result = workspace:Raycast(origin, Vector3.new(0, -500, 0), params)
    if result then
        self.targetFloorY = result.Position.Y
        self.lastFloorTarget = targetRoot
        return self.targetFloorY
    end
    self.targetFloorY = self:GetFloorY(targetRoot)
    self.lastFloorTarget = targetRoot
    return self.targetFloorY
end

function KillAll:IsInKnifeRange(myRoot, targetRoot)
    if not myRoot or not targetRoot then return false end
    local delta = targetRoot.Position - myRoot.Position
    local horizontal = Vector3.new(delta.X, 0, delta.Z).Magnitude
    local vertical = math.abs(delta.Y)
    return horizontal <= (KILLALL_APPROACH_DISTANCE + KILLALL_APPROACH_TOLERANCE) and vertical <= KILLALL_KNIFE_RANGE_Y
end

function KillAll:IsLockedTargetValid()
    local lp = self.lockedTargetPlayer
    if not lp then return false end
    if not lp.Parent then return false end
    if not esEnemigoValido(lp) then return false end
    local char = lp.Character
    if not char then return false end
    local root = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not root or not hum then return false end
    if hum.Health <= 0 then return false end
    return root
end

function KillAll:GetPredictedPos(targetRoot)
    local vel = Vector3.zero
    if targetRoot:IsA("BasePart") then
        vel = targetRoot.AssemblyLinearVelocity
    end
    vel = Vector3.new(vel.X, 0, vel.Z)
    return targetRoot.Position + vel * KILLALL_PREDICTION_TIME
end

function KillAll:GetClosestEnemy()
    local myRoot = self:GetRoot(player)
    if not myRoot then return nil end

    local lockedRoot = self:IsLockedTargetValid()
    if lockedRoot then
        return lockedRoot
    end

    self.lockedTargetPlayer = nil
    self.currentTarget = nil

    local best, bestDist, bestPlayer = nil, nil, nil
    for _, other in ipairs(Players:GetPlayers()) do
        if other ~= player and esEnemigoValido(other) then
            local hum = self:GetHumanoid(other)
            local root = self:GetRoot(other)
            if root and hum and hum.Health > 0 then

                local dist = (root.Position - myRoot.Position).Magnitude
                if not bestDist or dist < bestDist then
                    best, bestDist, bestPlayer = root, dist, other
                end
            end
        end
    end

    if bestPlayer then
        self.lockedTargetPlayer = bestPlayer
    end

    return best
end

function KillAll:IsInMatch()
    return IsInMatchStrict()
end

function KillAll:ResetState()
    self.sticking = false
    self.stickingStartTime = 0
    self.lastEnemyHealth = nil
    self.lastHealthChangeTime = 0
    self.targetFloor = nil
    self.inKnifeRangeNow = false
    self.forceDescent = false
    self.jitterSide = 1
    self.jitterCurrent = 0
    self.jitterNextSwitch = 0
    self.lastSetCFrame = nil
    self.validFrames = 0
    self.killActivated = false
    self:RestoreCollisions()
    local hum = self:GetHumanoid(player)
    if hum and hum.PlatformStand then
        pcall(function() hum.PlatformStand = false end)
    end
end

function KillAll:ReturnToSafePosition(myRoot)
    if not self.safePosition or not myRoot then return end
    local currentY = myRoot.Position.Y
    if currentY < (self.safePosition.Y - KILLALL_SAFE_GROUND_THRESHOLD) then
        pcall(function()
            myRoot.CFrame = CFrame.new(self.safePosition)
            myRoot.AssemblyLinearVelocity  = Vector3.zero
            myRoot.AssemblyAngularVelocity = Vector3.zero
        end)
    end
end

function KillAll:ForceReturnToSafe(myRoot)
    if not self.safePosition or not myRoot then return end
    pcall(function()
        myRoot.CFrame = CFrame.new(self.safePosition)
        myRoot.AssemblyLinearVelocity  = Vector3.zero
        myRoot.AssemblyAngularVelocity = Vector3.zero
    end)
end

function KillAll:IsFallingIntoVoid(myRoot)
    if not self.safePosition or not myRoot then return false end
    return myRoot.Position.Y < (self.safePosition.Y - KILLALL_VOID_PROTECTION)
end

function KillAll:HideBelowMap()
    local myRoot = self:GetRoot(player)
    if not myRoot then return end
    local baseY = self.safePosition and self.safePosition.Y or myRoot.Position.Y
    local hideY = baseY - KILLALL_HIDE_DEPTH
    local currentX, currentZ = myRoot.Position.X, myRoot.Position.Z
    pcall(function()
        myRoot.CFrame = CFrame.new(currentX, hideY, currentZ)
        myRoot.AssemblyLinearVelocity  = Vector3.zero
        myRoot.AssemblyAngularVelocity = Vector3.zero
    end)
    self.hiding = true
    self.hidingUntil = os.clock() + KILLALL_HIDE_DURATION
end

function KillAll:IsKnife(tool)
    if not (tool and tool:IsA("Tool")) then return false end
    if tool:FindFirstChild("fire") or tool:FindFirstChild("showBeam") then return false end
    return tool:FindFirstChild("Slash") ~= nil or tool:FindFirstChild("SlashStart") ~= nil
end

function KillAll:FindKnife()
    local char = player.Character
    if char then
        for _, child in ipairs(char:GetChildren()) do
            if self:IsKnife(child) then return child, true end
        end
    end
    local backpack = player:FindFirstChildOfClass("Backpack")
    if backpack then
        for _, child in ipairs(backpack:GetChildren()) do
            if self:IsKnife(child) then return child, false end
        end
    end
    return nil, false
end

function KillAll:SwingKnife(dt)
    self.swingAccumulator = self.swingAccumulator + dt
    if self.swingAccumulator < KILLALL_SWING_INTERVAL then return end
    self.swingAccumulator = 0

    local tool, equipped = self:FindKnife()
    if not tool then return end

    if not equipped then
        local hum = self:GetHumanoid(player)
        if not hum then return end
        pcall(function() hum:EquipTool(tool) end)
        if tool.Parent ~= player.Character then return end
    end
    pcall(function() tool:Activate() end)
end

function KillAll:UpdateJitter(dt)
    local now = os.clock()
    if now >= self.jitterNextSwitch then
        self.jitterSide = (math.random() < 0.5) and 1 or -1
        self.jitterNextSwitch = now + KILLALL_JITTER_SWITCH_MIN + math.random() * (KILLALL_JITTER_SWITCH_MAX - KILLALL_JITTER_SWITCH_MIN)
    end
    local targetOffset = self.jitterSide * KILLALL_JITTER_AMPLITUDE
    self.jitterCurrent = self.jitterCurrent + (targetOffset - self.jitterCurrent) * math.clamp(dt * KILLALL_JITTER_LERP_SPEED, 0, 1)
end

function KillAll:CheckServerValidation(myRoot)
    if self.killActivated then return true end
    if not self.lastSetCFrame then return false end
    local desiredPos = self.lastSetCFrame.Position
    local actualPos = myRoot.Position
    local diff = (actualPos - desiredPos).Magnitude

    if diff <= KILLALL_VALIDATION_TOLERANCE then
        self.validFrames = self.validFrames + 1
        if self.validFrames >= KILLALL_VALIDATION_FRAMES then
            self.killActivated = true
            self.swingAccumulator = KILLALL_SWING_INTERVAL
            return true
        end
    else
        self.validFrames = 0
    end
    return false
end

function KillAll:ForceUnderground(myRoot, targetRoot)
    if not myRoot or not targetRoot then return end
    local floorY = self:GetPlatformFloorY(targetRoot)
    if not floorY then return end
    local targetY = floorY - KILLALL_UNDERGROUND_DEPTH
    if myRoot.Position.Y > targetY + KILLALL_UNDERGROUND_TOLERANCE then
        pcall(function()
            myRoot.CFrame = CFrame.new(myRoot.Position.X, targetY, myRoot.Position.Z)
            myRoot.AssemblyLinearVelocity  = Vector3.zero
            myRoot.AssemblyAngularVelocity = Vector3.zero
        end)
    end
end

function KillAll:ApproachTarget(myRoot, targetRoot, dt)
    dt = dt or 0
    local myPos = myRoot.Position
    local targetPos = targetRoot.Position

    local deltaXZ = Vector3.new(targetPos.X - myPos.X, 0, targetPos.Z - myPos.Z)
    local hDist = deltaXZ.Magnitude

    if hDist <= KILLALL_TRIGGER_RADIUS then
        if not self.sticking then
            local lookTarget = Vector3.new(targetPos.X, myPos.Y, targetPos.Z)
            local targetCF = CFrame.lookAt(myPos, lookTarget)
            self.lastSetCFrame = targetCF
            pcall(function()
                myRoot.CFrame = targetCF
                myRoot.AssemblyLinearVelocity = Vector3.zero
                myRoot.AssemblyAngularVelocity = Vector3.zero
            end)

            if self:CheckServerValidation(myRoot) then
                self.sticking = true
                self.stickingStartTime = os.clock()
                self.lastStickTarget = targetRoot
                self.targetFloor = nil
                self.forceDescent = true
                local hum = self:GetHumanoid(targetRoot.Parent)
                self.lastEnemyHealth = hum and hum.Health or nil
                self.lastHealthChangeTime = os.clock()
                self.lastStickTargetHum = hum
                self.jitterCurrent = 0
            end
        end
        return
    end

    self.lastSetCFrame = nil
    self.validFrames = 0

    local dir = deltaXZ.Unit
    local perp = Vector3.new(-dir.Z, 0, dir.X)

    self:UpdateJitter(dt)

    local step = KILLALL_MOVE_SPEED * dt
    local travel = math.min(step, math.max(0, hDist - KILLALL_TRIGGER_RADIUS))

    local maxJitterByDistance = math.sqrt(math.max(0, travel * (2 * hDist - travel))) * 0.85
    local jitterFactor = math.clamp((hDist - KILLALL_TRIGGER_RADIUS) / 8, 0, 1)
    local desiredJitter = self.jitterCurrent * jitterFactor
    local actualJitter = math.clamp(desiredJitter, -maxJitterByDistance, maxJitterByDistance)

    local baseX = myPos.X + dir.X * travel
    local baseZ = myPos.Z + dir.Z * travel
    local newX = baseX + perp.X * actualJitter
    local newZ = baseZ + perp.Z * actualJitter

    local floorY = self:GetPlatformFloorY(targetRoot)
    local newY
    if floorY then
        newY = floorY - KILLALL_UNDERGROUND_DEPTH
    else
        newY = myPos.Y
    end

    local newPos = Vector3.new(newX, newY, newZ)
    local lookTarget = Vector3.new(targetPos.X, newPos.Y, targetPos.Z)
    local newCFrame = CFrame.lookAt(newPos, lookTarget)

    pcall(function()
        myRoot.CFrame = newCFrame
        myRoot.AssemblyLinearVelocity = Vector3.zero
        myRoot.AssemblyAngularVelocity = Vector3.zero
    end)
end

function KillAll:CanStickToTarget(myRoot, targetRoot)
    if not targetRoot or not targetRoot.Parent then return false end

    local targetPlayer = Players:GetPlayerFromCharacter(targetRoot.Parent)
    if not targetPlayer or not esEnemigoValido(targetPlayer) then return false end

    local targetHum = targetRoot.Parent:FindFirstChildOfClass("Humanoid")
    if not targetHum or targetHum.Health <= 0 then return false end

    local distHorizontal = (Vector3.new(myRoot.Position.X, 0, myRoot.Position.Z) - Vector3.new(targetRoot.Position.X, 0, targetRoot.Position.Z)).Magnitude
    if distHorizontal > KILLALL_STICK_MAX_DISTANCE then return false end

    return true
end

function KillAll:StickToTarget(myRoot, targetRoot)
    local targetPos = targetRoot.Position
    local targetHum = targetRoot.Parent and targetRoot.Parent:FindFirstChildOfClass("Humanoid")
    local onGround  = targetHum and targetHum.FloorMaterial ~= Enum.Material.Air

    if targetRoot ~= self.lastStickTarget then
        self.lastStickTarget = targetRoot
        self.targetFloor     = nil
    end

    if onGround or not self.targetFloor then
        self.targetFloor = self:GetFloorY(targetRoot)
    end

    local myPos = myRoot.Position
    local dir = Vector3.new(myPos.X - targetPos.X, 0, myPos.Z - targetPos.Z)
    if dir.Magnitude < 0.05 then
        dir = Vector3.new(0, 0, 1)
    else
        dir = dir.Unit
    end

    local x = targetPos.X + dir.X * KILLALL_APPROACH_DISTANCE
    local z = targetPos.Z + dir.Z * KILLALL_APPROACH_DISTANCE

    local inRange = self:IsInKnifeRange(myRoot, targetRoot)
    local y
    if inRange and not self.forceDescent then
        y = myPos.Y
    else
        y = self.targetFloor - KILLALL_HEIGHT_OFFSET
        if inRange then
            self.forceDescent = false
        end
    end

    pcall(function()
        myRoot.CFrame = CFrame.new(x, y, z) * CFrame.Angles(math.rad(KILLALL_PITCH_DEGREES), 0, 0)
        myRoot.AssemblyLinearVelocity  = Vector3.zero
        myRoot.AssemblyAngularVelocity = Vector3.zero
    end)
end

function KillAll:CheckEnemyHealth(targetRoot)
    local targetHum = targetRoot.Parent and targetRoot.Parent:FindFirstChildOfClass("Humanoid")
    if not targetHum then return false end

    local currentHealth = targetHum.Health

    if self.lastEnemyHealth == nil then
        self.lastEnemyHealth = currentHealth
        self.lastHealthChangeTime = os.clock()
        return false
    end

    if currentHealth < self.lastEnemyHealth then
        self.lastEnemyHealth = currentHealth
        self.lastHealthChangeTime = os.clock()
        return false
    end

    if (os.clock() - self.lastHealthChangeTime) >= KILLALL_HEALTH_STALL_TIME then
        return true
    end

    return false
end

function KillAll:Update(dt)
    if not self:IsInMatch() then
        self:ResetState()
        self.currentTarget = nil
        self.lockedTargetPlayer = nil
        self.lastStickTarget = nil
        self.lastFloorTarget = nil
        self.targetFloorY = nil
        return
    end

    local myRoot = self:GetRoot(player)
    if not myRoot then
        self:ResetState()
        self.currentTarget = nil
        self.lockedTargetPlayer = nil
        return
    end

    if self.lastStickTargetHum then
        local hum = self.lastStickTargetHum
        if not hum.Parent or hum.Health <= 0 then
            self:HideBelowMap()
            self.inKnifeRangeNow      = false
            self.forceDescent         = false
            self.lastStickTargetHum   = nil
            self.lastStickTarget      = nil
            self.sticking             = false
            self.stickingStartTime    = 0
            self.lastEnemyHealth      = nil
            self.lastHealthChangeTime = 0
            self.targetFloor          = nil
            self.killActivated        = false
            self.validFrames          = 0
            self.lastSetCFrame        = nil
            return
        end
    end

    if self.hiding then
        if os.clock() >= self.hidingUntil then
            self.hiding = false
        else
            pcall(function()
                myRoot.AssemblyLinearVelocity  = Vector3.zero
                myRoot.AssemblyAngularVelocity = Vector3.zero
            end)
            return
        end
    end

    if self:IsFallingIntoVoid(myRoot) then
        self:ForceReturnToSafe(myRoot)
        self:ResetState()
        self.currentTarget = nil
        self.lockedTargetPlayer = nil
        self.lastStickTarget = nil
        local hum = self:GetHumanoid(player)
        if hum then
            pcall(function() hum.PlatformStand = false end)
        end
        return
    end

    local target = self:GetClosestEnemy()

    if target then
        self.currentTarget      = target
        self.lastTargetSeenTime = os.clock()
    end

    if not target then
        local justLostTarget = (os.clock() - (self.lastTargetSeenTime or 0)) < KILLALL_TARGET_GRACE_TIME
        local isUnderground  = self.safePosition and myRoot.Position.Y < (self.safePosition.Y - 2)

        if justLostTarget and isUnderground then
            pcall(function()
                myRoot.AssemblyLinearVelocity  = Vector3.zero
                myRoot.AssemblyAngularVelocity = Vector3.zero
            end)
            return
        end

        self:ReturnToSafePosition(myRoot)
        self:ResetState()
        self.currentTarget = nil
        self.lockedTargetPlayer = nil
        self.lastStickTarget = nil
        self.lastFloorTarget = nil
        self.targetFloorY = nil
        if self.safePosition then
            local hum = self:GetHumanoid(player)
            if hum then
                pcall(function() hum.PlatformStand = false end)
            end
        end
        return
    end

    self:DisableCollisions()

    if self.lastStickTarget then
        local inRange = self:IsInKnifeRange(myRoot, self.lastStickTarget)
        if inRange and not self.inKnifeRangeNow then
            self.swingAccumulator = KILLALL_SWING_INTERVAL
            self.inKnifeRangeNow = true
        elseif not inRange then
            self.inKnifeRangeNow = false
        end
    end

    self:SwingKnife(dt or 0)

    local hum = self:GetHumanoid(player)
    if hum and not hum.PlatformStand then
        pcall(function() hum.PlatformStand = true end)
    end

    if self.safePosition and myRoot.Position.Y >= (self.safePosition.Y - KILLALL_SAFE_GROUND_THRESHOLD) then
        self.safePosition = Vector3.new(myRoot.Position.X, self.safePosition.Y, myRoot.Position.Z)
    end

    if not self.sticking then
        self:ForceUnderground(myRoot, target)
    end

    if self.sticking then
        local lostTarget  = (target ~= self.lastStickTarget)
        local timedOut    = (os.clock() - self.stickingStartTime) > KILLALL_STICK_MAX_TIME
        local cannotStick = not self:CanStickToTarget(myRoot, target)
        local cannotKill  = self:CheckEnemyHealth(target)

        if lostTarget or timedOut or cannotStick or cannotKill then
            self.sticking             = false
            self.stickingStartTime    = 0
            self.lastEnemyHealth      = nil
            self.lastHealthChangeTime = 0
            self.targetFloor          = nil
            self.inKnifeRangeNow      = false
            self.forceDescent         = false
            self.killActivated        = false
            self.validFrames          = 0
            self.lastSetCFrame        = nil

            if lostTarget then
                self.lastStickTarget = nil
            end
        else
            self:StickToTarget(myRoot, target)
            return
        end
    end

    self:ApproachTarget(myRoot, target, dt or 0)
end

function KillAll:Start()
    if self.running then return end
    self.running = true
    self.swingAccumulator      = 0
    self.sticking              = false
    self.stickingStartTime     = 0
    self.lastEnemyHealth       = nil
    self.lastHealthChangeTime  = 0
    self.lastTargetSeenTime    = 0
    self.currentTarget         = nil
    self.lockedTargetPlayer    = nil
    self.lastStickTarget       = nil
    self.lastStickTargetHum    = nil
    self.hiding                = false
    self.hidingUntil           = 0
    self.targetFloor           = nil
    self.targetFloorY          = nil
    self.lastFloorTarget       = nil
    self.inKnifeRangeNow       = false
    self.forceDescent          = false
    self.jitterSide = 1
    self.jitterCurrent = 0
    self.jitterNextSwitch = 0
    self.lastSetCFrame = nil
    self.validFrames = 0
    self.killActivated = false

    local myRoot = self:GetRoot(player)
    if myRoot then
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = { player.Character }

        local origin = myRoot.Position + Vector3.new(0, 5, 0)
        local result = workspace:Raycast(origin, Vector3.new(0, -500, 0), params)

        if result then
            self.safePosition = Vector3.new(myRoot.Position.X, result.Position.Y + 3, myRoot.Position.Z)
        else
            self.safePosition = myRoot.Position
        end
    else
        self.safePosition = nil
    end

    self.connections:Add(RunService.Heartbeat:Connect(function(dt)
        if not self.running then return end
        self:Update(dt)
    end))

    self.connections:Add(player.CharacterAdded:Connect(function()
        table.clear(self.savedCollisions)
        self.sticking              = false
        self.safePosition          = nil
        self.stickingStartTime     = 0
        self.lastEnemyHealth       = nil
        self.lastHealthChangeTime  = 0
        self.lastTargetSeenTime    = 0
        self.currentTarget         = nil
        self.lockedTargetPlayer    = nil
        self.lastStickTarget       = nil
        self.lastStickTargetHum    = nil
        self.hiding                = false
        self.hidingUntil           = 0
        self.targetFloor           = nil
        self.targetFloorY          = nil
        self.lastFloorTarget       = nil
        self.inKnifeRangeNow       = false
        self.forceDescent          = false
        self.jitterSide = 1
        self.jitterCurrent = 0
        self.jitterNextSwitch = 0
        self.lastSetCFrame = nil
        self.validFrames = 0
        self.killActivated = false
    end))
end

function KillAll:Stop()
    if not self.running then return end

    local myRoot = self:GetRoot(player)
    if myRoot and self.safePosition then
        pcall(function()
            myRoot.CFrame = CFrame.new(self.safePosition)
            myRoot.AssemblyLinearVelocity  = Vector3.zero
            myRoot.AssemblyAngularVelocity = Vector3.zero
        end)
    end

    self.running = false
    self.connections:Cleanup()
    self.connections = ConnectionManager.new()
    self:ResetState()
    self.currentTarget      = nil
    self.lockedTargetPlayer = nil
    self.lastStickTarget    = nil
    self.lastStickTargetHum = nil
    self.hiding             = false
    self.hidingUntil        = 0
    self.inKnifeRangeNow    = false
    self.forceDescent       = false
    self.killActivated      = false
    self.targetFloorY       = nil
    self.lastFloorTarget    = nil
end

KillAllInstance = KillAll.new() 

-- HOME / DASHBOARD (English UI, matching the supplied reference layout)
local sessionStartedAt = os.clock()
local execName = "Unknown"
pcall(function()
    execName = identifyexecutor and identifyexecutor() or "Unknown"
end)

local gameNameStr = "Unknown"
pcall(function()
    gameNameStr = MarketplaceService:GetProductInfo(game.PlaceId).Name
end)

Tabs.Inicio:Section({ Title = "PLAYER PROFILE", Icon = "solar:user-bold" })
Tabs.Inicio:Paragraph({
    Title = player.DisplayName,
    Desc = "@" .. player.Name .. "\nUser ID: " .. player.UserId .. "\nAccount age: " .. player.AccountAge .. " days",
    Image = "rbxthumb://type=AvatarHeadShot&id=" .. player.UserId .. "&w=420&h=420",
    ImageSize = 64
})

Tabs.Inicio:Paragraph({
    Title = "Script Usage Time",
    Desc = "Session started successfully\nCurrent session: " .. string.format("%02d:%02d:%02d", 0, 0, 0),
    Image = "rbxassetid://117158650437982",
    ImageSize = 42
})

Tabs.Inicio:Paragraph({
    Title = "Executor",
    Desc = execName,
    Image = "rbxassetid://117158650437982",
    ImageSize = 42
})

Tabs.Inicio:Section({ Title = "COMMUNITY", Icon = "solar:users-group-rounded-bold" })
Tabs.Inicio:Paragraph({
    Title = "Join the JulyHub Discord",
    Desc = "Join our community to get updates, announcements and support.",
    Image = "rbxassetid://134340713001451",
    ImageSize = 96,
    Buttons = {
        {
            Title = "COPY DISCORD INVITE",
            Callback = function()
                local invite = "https://discord.gg/YxKHFSzG7"
                pcall(function()
                    if setclipboard then
                        setclipboard(invite)
                        game:GetService("StarterGui"):SetCore("SendNotification", {
                            Title = "Invite copied",
                            Text = "The JulyHub Discord invite was copied.",
                            Duration = 4
                        })
                    end
                end)
            end
        }
    }
})

Tabs.Inicio:Section({ Title = "CURRENT GAME", Icon = "solar:gamepad-bold" })
Tabs.Inicio:Paragraph({
    Title = gameNameStr,
    Desc = "Place ID: " .. game.PlaceId .. "\nGame ID: " .. game.GameId,
    Image = "rbxthumb://type=GameIcon&id=" .. game.GameId .. "&w=150&h=150",
    ImageSize = 48
})

task.wait()

Tabs.Aim:Section({ Title = "Auto Shoot", Icon = "solar:target-bold" })

UIElements.TogAutoShoot = Tabs.Aim:Toggle({
    Title = "Auto Shoot (Normal - Cabeza/Torso)",
    Desc = "Dispara automáticamente al torso o cabeza sin fallar.",
    Callback = function(Value)
        autoShootEnabled = Value
        if not Value and not autoShootAgresivoEnabled then getgenv().NexvyrTargetPart = nil end
    end
})

UIElements.TogAutoShootAgr = Tabs.Aim:Toggle({
    Title = "Auto Shoot (Agresivo - Hitbox Completa)",
    Desc = "Dispara a cualquier píxel visible del cuerpo del enemigo.",
    Callback = function(Value)
        autoShootAgresivoEnabled = Value
        if not Value and not autoShootEnabled then getgenv().NexvyrTargetPart = nil end
    end
})

UIElements.DropAutoShootPart = Tabs.Aim:Dropdown({
    Title = "Target: Parte del cuerpo",
    Values = { "Cabeza", "Torso", "Cuerpo Completo" },
    Value = "Cabeza",
    Callback = function(Value) autoShootTargetPart = Value end
})

local equipGunEnabled = false

UIElements.TogEquipGun = Tabs.Aim:Toggle({
    Title = "Equipar pistola",
    Desc = "Equipa rápidamente la pistola.",
    Value = false,
    Callback = function(Value)
        equipGunEnabled = Value
    end
})

task.spawn(function()
    local gunRayParams = RaycastParams.new()
    gunRayParams.FilterType = Enum.RaycastFilterType.Exclude

    while task.wait(0.1) do
        if not equipGunEnabled then continue end
        if not IsInMatchStrict() then continue end

        local char = player.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not char or not hum then continue end
        if hum.Health <= 0 then continue end

        local hrp = char:FindFirstChild("HumanoidRootPart")
        local head = char:FindFirstChild("Head")
        if not hrp then continue end
        local originPos = head and head.Position or hrp.Position

        local hayEnemigoVisible = false
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= player and esEnemigoValido(p) then
                local pChar = p.Character
                if pChar then
                    local targetPart = pChar:FindFirstChild("Head")
                        or pChar:FindFirstChild("UpperTorso")
                        or pChar:FindFirstChild("Torso")
                        or pChar:FindFirstChild("HumanoidRootPart")
                    if targetPart and targetPart:IsA("BasePart") then
                        gunRayParams.FilterDescendantsInstances = { char, pChar }
                        local result = workspace:Raycast(originPos, targetPart.Position - originPos, gunRayParams)
                        if not result and IsInMatchStrict() then
                            hayEnemigoVisible = true
                            break
                        end
                    end
                end
            end
        end

        if not hayEnemigoVisible then continue end

        local pistola = obtenerPistola()
        if not pistola then continue end

        char = player.Character
        hum = char and char:FindFirstChildOfClass("Humanoid")
        if not char or not hum then continue end
        pistola = obtenerPistola()
        if not pistola then continue end

        if pistola.Parent ~= char then
            pcall(function() hum:EquipTool(pistola) end)
        end

        task.wait(0.35)

        char = player.Character
        hum = char and char:FindFirstChildOfClass("Humanoid")
        if char and hum then
            pcall(function() hum:UnequipTools() end)
        end

        task.wait(1.9)
    end
end)

Tabs.Aim:Space()
Tabs.Aim:Divider()
Tabs.Aim:Space()

Tabs.Aim:Section({ Title = "Silent Aim + Fov", Icon = "solar:radar-bold" })

UIElements.TogSilentAimManual = Tabs.Aim:Toggle({
    Title = "Silent Aim",
    Desc = "Redirige las balas al enemigo.",
    Callback = function(Value)
        silentAimManualEnabled = Value
        if not Value and not autoShootEnabled and not autoShootAgresivoEnabled then getgenv().NexvyrTargetPart = nil end
    end
})

UIElements.DropSilentAimPart = Tabs.Aim:Dropdown({
    Title = "Target: Parte del cuerpo",
    Values = { "Cabeza", "Torso", "Cuerpo Completo" },
    Value = "Cabeza",
    Callback = function(Value) silentAimTargetPart = Value end
})

UIElements.TogSilentAimFOV = Tabs.Aim:Toggle({
    Title = "Silent Aim (Con FOV)",
    Desc = "Igual que el Silent Aim, pero solo afecta a los enemigos dentro del círculo.",
    Callback = function(Value)
        silentAimFovEnabled = Value
        if not Value and not silentAimManualEnabled and not autoShootEnabled and not autoShootAgresivoEnabled then getgenv().NexvyrTargetPart = nil end
    end
})

UIElements.TogShowFOV = Tabs.Aim:Toggle({
    Title = "Mostrar Círculo FOV",
    Desc = "Dibuja un círculo en pantalla.",
    Callback = function(Value) fovVisiblePreference = Value end
})

UIElements.SliFOVSize = Tabs.Aim:Slider({
    Title = "Tamaño del FOV",
    Step = 1,
    Value = { Min = 10, Max = 800, Default = 120 },
    Callback = function(v) fovRadius = v end
})

getgenv().NexvyrTargetPart = nil

local oldNamecall
if hookmetamethod and getnamecallmethod and checkcaller then
    oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
        local method = getnamecallmethod()
        if not checkcaller() and getgenv().NexvyrTargetPart then
            if method == "Raycast" and self == workspace then
                local target = getgenv().NexvyrTargetPart
                if target and target.Parent then
                    local origin, direction, p3 = ...
                    if typeof(direction) == "Vector3" and direction.Magnitude > 20 then
                        local cameraOrigin = workspace.CurrentCamera.CFrame.Position
                        if (origin - cameraOrigin).Magnitude >= 1 then
                            local newDir = (target.Position - origin).Unit * 5000
                            return oldNamecall(self, origin, newDir, p3)
                        end
                    end
                else
                    getgenv().NexvyrTargetPart = nil
                end
            elseif self == workspace and typeof(method) == "string" and method:sub(1, 13) == "FindPartOnRay" then
                local target = getgenv().NexvyrTargetPart
                if target and target.Parent then
                    local ray, p2, p3, p4 = ...
                    if typeof(ray) == "Ray" and ray.Direction.Magnitude > 20 then
                        local cameraOrigin = workspace.CurrentCamera.CFrame.Position
                        if (ray.Origin - cameraOrigin).Magnitude >= 1 then
                            local newRay = Ray.new(ray.Origin, (target.Position - ray.Origin).Unit * 5000)
                            return oldNamecall(self, newRay, p2, p3, p4)
                        end
                    end
                else
                    getgenv().NexvyrTargetPart = nil
                end
            end
        end
        return oldNamecall(self, ...)
    end)
else
    warn("Hook de raycast no disponible en este entorno.")
end

task.spawn(function()
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    while task.wait(0.1) do
        if (autoShootEnabled or autoShootAgresivoEnabled) and not estaEnLobby() then
            local char = player.Character
            if not char or not char:FindFirstChild("HumanoidRootPart") then continue end
            local arma = char:FindFirstChildOfClass("Tool")
            if not arma or not arma:FindFirstChild("Handle") then
                getgenv().NexvyrTargetPart = nil
                continue
            end
            if esCuchillo(arma) then
                getgenv().NexvyrTargetPart = nil
                continue
            end
            local closestTargetPart = nil
            local shortestDistance = math.huge
            local myPos = char.HumanoidRootPart.Position
            local headPos = char:FindFirstChild("Head") and char.Head.Position or myPos
            for _, p in pairs(Players:GetPlayers()) do
                if p ~= player and isEnemy(p) and p.Character then
                    local enemyHum = p.Character:FindFirstChild("Humanoid")
                    if enemyHum and enemyHum.Health > 0 then
                        params.FilterDescendantsInstances = { char, p.Character }
                        local function ProcesarParte(part)
                            local dist = (part.Position - myPos).Magnitude
                            if dist < shortestDistance then
                                local size = part.Size
                                local offsets = {
                                    Vector3.new(0, 0, 0),
                                    Vector3.new(0, size.Y / 2.1, 0),
                                    Vector3.new(0, -size.Y / 2.1, 0)
                                }
                                local isVisible = false
                                for _, offset in ipairs(offsets) do
                                    if not workspace:Raycast(headPos, (part.CFrame * offset) - headPos, params) then
                                        isVisible = true
                                        break
                                    end
                                end
                                if isVisible then
                                    shortestDistance = dist
                                    closestTargetPart = part
                                end
                            end
                        end
                        if autoShootAgresivoEnabled then
                            for _, part in ipairs(p.Character:GetChildren()) do
                                if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
                                    ProcesarParte(part)
                                end
                            end
                        elseif autoShootTargetPart == "Cabeza" then
                            local head = p.Character:FindFirstChild("Head")
                            if head and head:IsA("BasePart") then ProcesarParte(head) end
                        elseif autoShootTargetPart == "Torso" then
                            local partesClave = { "UpperTorso", "Torso", "HumanoidRootPart" }
                            for _, partName in ipairs(partesClave) do
                                local part = p.Character:FindFirstChild(partName)
                                if part and part:IsA("BasePart") then ProcesarParte(part) end
                            end
                        elseif autoShootTargetPart == "Cuerpo Completo" then
                            for _, part in ipairs(p.Character:GetChildren()) do
                                if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
                                    ProcesarParte(part)
                                end
                            end
                        end
                    end
                end
            end
            if closestTargetPart then
                getgenv().NexvyrTargetPart = closestTargetPart
                pcall(function()
                    arma:Activate()
                    task.delay(0.05, function()
                        if arma.Parent == char then arma:Deactivate() end
                    end)
                end)
                task.wait(0.2)
            else
                getgenv().NexvyrTargetPart = nil
            end
        end
    end
end)

task.spawn(function()
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    while task.wait(0.1) do
        if (silentAimManualEnabled or silentAimFovEnabled) and not estaEnLobby() then
            local char = player.Character
            if not char or not char:FindFirstChild("HumanoidRootPart") then continue end
            local closestTargetPart = nil
            local shortestDistToCenter = math.huge
            local shortestDistanceFisica = math.huge
            local myPos = char.HumanoidRootPart.Position
            local headPos = char:FindFirstChild("Head") and char.Head.Position or myPos
            for _, p in pairs(Players:GetPlayers()) do
                if p ~= player and isEnemy(p) and p.Character then
                    local enemyHum = p.Character:FindFirstChild("Humanoid")
                    if enemyHum and enemyHum.Health > 0 then
                        local partesAEscanear = {}
                        if silentAimTargetPart == "Cabeza" then
                            local head = p.Character:FindFirstChild("Head")
                            if head then table.insert(partesAEscanear, head) end
                        elseif silentAimTargetPart == "Torso" then
                            local partesClave = { "UpperTorso", "Torso", "HumanoidRootPart" }
                            for _, partName in ipairs(partesClave) do
                                local part = p.Character:FindFirstChild(partName)
                                if part and part:IsA("BasePart") then table.insert(partesAEscanear, part) end
                            end
                        elseif silentAimTargetPart == "Cuerpo Completo" then
                            for _, part in ipairs(p.Character:GetChildren()) do
                                if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then table.insert(partesAEscanear, part) end
                            end
                        end
                        params.FilterDescendantsInstances = { char, p.Character }
                        for _, part in ipairs(partesAEscanear) do
                            local distFisica = (part.Position - myPos).Magnitude
                            local pos2D, onScreen = camera:WorldToViewportPoint(part.Position)
                            local distToCenter = (Vector2.new(pos2D.X, pos2D.Y) - Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)).Magnitude
                            local pasaFiltro = false
                            if silentAimFovEnabled then
                                if onScreen and distToCenter <= fovRadius and distToCenter < shortestDistToCenter then pasaFiltro = true end
                            elseif silentAimManualEnabled then
                                if distFisica < shortestDistanceFisica then pasaFiltro = true end
                            end
                            if pasaFiltro then
                                local raycastResult = workspace:Raycast(headPos, part.Position - headPos, params)
                                if not raycastResult then
                                    if silentAimFovEnabled then
                                        shortestDistToCenter = distToCenter; closestTargetPart = part
                                    else
                                        shortestDistanceFisica = distFisica; closestTargetPart = part
                                    end
                                end
                            end
                        end
                    end
                end
            end
            if closestTargetPart then
                getgenv().NexvyrTargetPart = closestTargetPart
            else
                if not autoShootEnabled and not autoShootAgresivoEnabled then
                    getgenv().NexvyrTargetPart = nil
                end
            end
        end
    end
end)

Tabs.KillAll:Section({ Title = "Kill All", Icon = "solar:danger-triangle-bold" })

UIElements.TogKillAll = Tabs.KillAll:Toggle({
    Title = "Kill All",
    Desc = "Fase beta",
    Value = false,
    Callback = function(Value)
        KillAllEnabled = Value
        if Value then
            KillAllInstance:Start()
        else
            KillAllInstance:Stop()
        end
    end
})

Tabs.KillAll:Keybind({
    Title = "Tecla Kill All",
    Desc = "Tecla para activar/desactivar Kill All",
    Value = Keybinds.ToggleKillAll,
    Callback = function(k)
        Keybinds.ToggleKillAll = k
    end
})

Tabs.KillAll:Slider({
    Title = "Vibración",
    Desc = "Vibración corta mientras se acerca",
    Step = 0.05,
    Value = { Min = 0.0, Max = 3.0, Default = 0.8 },
    Callback = function(v) KILLALL_JITTER_AMPLITUDE = v end
})

Tabs.KillAll:Slider({
    Title = "Radio de Activación",
    Desc = "Distancia en la que se activa",
    Step = 0.5,
    Value = { Min = 2.75, Max = 9.0, Default = 6.0 },
    Callback = function(v) KILLALL_TRIGGER_RADIUS = v end
})

Tabs.Hitbox:Section({ Title = "Hitbox Expander", Icon = "solar:box-bold" })

Tabs.Hitbox:Toggle({
    Title = "Activar Hitbox",
    Desc = "Añade una hitbox cúbica a los enemigos.",
    Value = false,
    Callback = function(Value)
        hitboxEnabled = Value
        if not Value then limpiarHitboxes() end
    end
})

Tabs.Hitbox:Toggle({
    Title = "Hitbox Invisible",
    Desc = "Hace la hitbox completamente transparente.",
    Value = false,
    Callback = function(Value) hitboxInvisible = Value end
})

Tabs.Hitbox:Slider({
    Title = "Tamaño de la Hitbox",
    Step = 0.5,
    Value = { Min = 1.0, Max = 34.0, Default = 3.5 },
    Callback = function(v) hitboxSize = v end
})

Tabs.Hitbox:Colorpicker({
    Title = "Color de la Hitbox",
    Default = Color3.fromRGB(255, 0, 0),
    Callback = function(c) hitboxColor = c end
})

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode[Keybinds.ToggleKillAll] then
        KillAllEnabled = not KillAllEnabled
        if UIElements.TogKillAll then
            pcall(function() UIElements.TogKillAll:Set(KillAllEnabled) end)
        end
        if KillAllEnabled then
            KillAllInstance:Start()
        else
            KillAllInstance:Stop()
        end
    end
end)

Tabs.Vis:Section({ Title = "Configuración de ESP", Icon = "solar:eye-bold" })

UIElements.TogEsp = Tabs.Vis:Toggle({
    Title = "ESP Jugadores",
    Callback = function(s) espEnabled = s end
})

UIElements.ColEsp = Tabs.Vis:Colorpicker({
    Title = "Color del ESP",
    Default = Color3.fromRGB(255, 255, 255),
    Callback = function(c) espColor = c end
})

Tabs.Vis:Space()
Tabs.Vis:Divider()
Tabs.Vis:Space()
Tabs.Vis:Section({ Title = "Filtros de ESP", Icon = "solar:filter-bold" })

UIElements.TogEspGl = Tabs.Vis:Toggle({
    Title = "Mostrar Resplandor",
    Value = true,
    Callback = function(s) espSettings.Glow = s end
})

local activeESPs = {}
local MAX_ESP_DISTANCE = 1500

local serverDeadCharacters = setmetatable({}, { __mode = "k" })

local function cleanESP(targetPlayer)
    if activeESPs[targetPlayer] then
        if activeESPs[targetPlayer].Highlight then activeESPs[targetPlayer].Highlight:Destroy() end
        activeESPs[targetPlayer] = nil
    end
end

local function WatchServerDeath(char)
    if not char then return end
    task.spawn(function()
        local hum = char:WaitForChild("Humanoid", 10)
        if not hum then return end

        if hum.Health <= 0 then
            serverDeadCharacters[char] = true
            local p = Players:GetPlayerFromCharacter(char)
            if p then cleanESP(p) end
            return
        end

        hum.Died:Connect(function()
            serverDeadCharacters[char] = true
            local p = Players:GetPlayerFromCharacter(char)
            if p then cleanESP(p) end
        end)
    end)
end

for _, p in ipairs(Players:GetPlayers()) do
    if p ~= player then
        if p.Character then WatchServerDeath(p.Character) end
        p.CharacterAdded:Connect(function(c) WatchServerDeath(c) end)
    end
end
Players.PlayerAdded:Connect(function(p)
    if p ~= player then
        if p.Character then WatchServerDeath(p.Character) end
        p.CharacterAdded:Connect(function(c) WatchServerDeath(c) end)
    end
end)

task.spawn(function()
    while task.wait(0.2) do
        if espEnabled and IsInMatchStrict() then
            local myChar = player.Character
            local myHead = myChar and myChar:FindFirstChild("Head")
            local myPos = myHead and myHead.Position
            for _, p in pairs(Players:GetPlayers()) do
                if p ~= player then
                    local char = p.Character
                    local serverConfirmedDead = char and serverDeadCharacters[char] == true
                    if char and not serverConfirmedDead and char:FindFirstChild("Head") and isEnemy(p) then
                        local targetHead = char.Head
                        local dist = myPos and (targetHead.Position - myPos).Magnitude or 0
                        if dist <= MAX_ESP_DISTANCE then
                            if activeESPs[p] and activeESPs[p].Char ~= char then cleanESP(p) end
                            if not activeESPs[p] then
                                local highlight = Instance.new("Highlight")
                                highlight.Name = p.Name .. "_Glow"
                                highlight.FillTransparency = 1
                                highlight.OutlineTransparency = 0
                                highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                                highlight.Adornee = char
                                highlight.Parent = espFolder
                                activeESPs[p] = { Highlight = highlight, Char = char }
                            end
                            local espObj = activeESPs[p]
                            if espObj.Highlight.Enabled ~= espSettings.Glow then espObj.Highlight.Enabled = espSettings.Glow end
                            if espObj.Highlight.OutlineColor ~= espColor then espObj.Highlight.OutlineColor = espColor end
                        else
                            cleanESP(p)
                        end
                    else
                        cleanESP(p)
                    end
                end
            end
        else
            for _, p in pairs(Players:GetPlayers()) do cleanESP(p) end
        end
    end
end)

local FOVCircle = nil
if Drawing then
    FOVCircle = Drawing.new("Circle")
    FOVCircle.Position = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
    FOVCircle.Radius = fovRadius
    FOVCircle.Filled = false
    FOVCircle.Color = Color3.fromRGB(255, 255, 255)
    FOVCircle.Visible = false
    FOVCircle.Thickness = 1
end

RunService.RenderStepped:Connect(function()
    if fovVisiblePreference and FOVCircle then
        FOVCircle.Position = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
        FOVCircle.Radius = fovRadius
        FOVCircle.Visible = true
        if silentAimFovEnabled and getgenv().NexvyrTargetPart then
            FOVCircle.Color = Color3.fromRGB(0, 255, 0)
        else
            FOVCircle.Color = Color3.fromRGB(255, 255, 255)
        end
    elseif FOVCircle then
        FOVCircle.Visible = false
    end
end)

Players.PlayerRemoving:Connect(function(p)
    cleanESP(p)
end)

Tabs.Farm:Section({ Title = "Farmeo de Evento", Icon = "solar:gift-bold" })

getgenv().AutoEventFarm = false
local Networking = ReplicatedStorage:FindFirstChild("Packages") and ReplicatedStorage.Packages:FindFirstChild("Networking")
local RemoteFarm = Networking and Networking:FindFirstChild("RE/Events/CollectEventSpawnable")

Tabs.Farm:Toggle({
    Title = "Auto Farmear Evento",
    Callback = function(s)
        getgenv().AutoEventFarm = s
        if s then
            task.spawn(function()
                while getgenv().AutoEventFarm do
                    pcall(function()
                        if RemoteFarm then RemoteFarm:FireServer()
                        else
                            Networking = ReplicatedStorage:FindFirstChild("Packages") and ReplicatedStorage.Packages:FindFirstChild("Networking")
                            RemoteFarm = Networking and Networking:FindFirstChild("RE/Events/CollectEventSpawnable")
                        end
                    end)
                    local char = player.Character
                    local hrp = char and char:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        local container = workspace:FindFirstChild("SpawnablesClient")
                        if container then
                            for _, obj in ipairs(container:GetChildren()) do
                                if not getgenv().AutoEventFarm then break end
                                local touchPart = obj:FindFirstChild("Touch")
                                if touchPart then
                                    pcall(function()
                                        firetouchinterest(hrp, touchPart, 0)
                                        firetouchinterest(hrp, touchPart, 1)
                                    end)
                                end
                            end
                        end
                    end
                    task.wait(0.05)
                end
            end)
        end
    end
})

local animationData = {
    ["Old School"] = { Walk = 10921244891, Run = 10921240218, Jump = 10921242013, Fall = 10921241244, SwimIdle = 10921244018, Swim = 10921243048, Idle = 10921230744, Idle2 = 10921232093, Climb = 10921229866 },
    ["Adidas Sports"] = { Walk = 18537392113, Run = 18537384940, Jump = 18537380791, Fall = 18537367238, SwimIdle = 18537387180, Swim = 18537389531, Idle = 18537376492, Idle2 = 18537371272, Climb = 18537363391 },
    ["Adidas Community"] = { Walk = 122150855457006, Run = 82598234841035, Jump = 75290611992385, Fall = 98600215928904, SwimIdle = 109346520324160, Swim = 133308483266208, Idle = 122257458498464, Idle2 = 102357151005774, Climb = 88763136693023 },
    ["Adidas Aura"] = { Walk = 83842218823011, Run = 118320322718866, Jump = 109996626521204, Fall = 95603166884636, SwimIdle = 94922130551805, Swim = 134530128383903, Idle = 110211186840347, Idle2 = 114191137265065, Climb = 97824616490448 },
    ["Wicked Popular"] = { Walk = 92072849924640, Run = 72301599441680, Jump = 104325245285198, Fall = 121152442762481, Idle = 118832222982049, Idle2 = 76049494037641, SwimIdle = 113199415118199, Swim = 99384245425157, Climb = 131326830509784 },
    ["Elder"] = { Walk = 10921111375, Run = 10921104374, Jump = 10921107367, Fall = 10921105765, SwimIdle = 10921110146, Swim = 10921108971, Idle = 10921101664, Idle2 = 10921102574, Climb = 10921100400 },
    ["Zombie"] = { Walk = 10921355261, Run = 616163682, Jump = 10921351278, Fall = 10921350320, SwimIdle = 10921353442, Swim = 10921352344, Idle = 10921344533, Idle2 = 10921345304, Climb = 10921343576 },
    ["Mage"] = { Walk = 10921152678, Run = 10921148209, Jump = 10921149743, Fall = 10921148939, SwimIdle = 10921151661, Swim = 10921150788, Idle = 10921144709, Idle2 = 10921145797, Climb = 10921143404 },
    ["Catwalk Glam"] = { Walk = 109168724482748, Run = 81024476153754, Jump = 116936326516985, Fall = 92294537340807, SwimIdle = 98854111361360, Swim = 134591743181628, Idle = 133806214992291, Idle2 = 94970088341563, Climb = 119377220967554 },
    ["Astronaut"] = { Walk = 10921046031, Run = 10921039308, Jump = 10921042494, Fall = 10921040576, SwimIdle = 10921045006, Swim = 10921044000, Idle = 10921034824, Idle2 = 10921036806, Climb = 10921032124 },
    ['Wicked "Dancing Through Life"'] = { Walk = 73718308412641, Run = 135515454877967, Jump = 78508480717326, Fall = 78147885297412, SwimIdle = 129183123083281, Swim = 110657013921774, Idle = 92849173543269, Idle2 = 132238900951109, Climb = 129447497744818 },
    ["Werewolf"] = { Walk = 10921342074, Run = 10921336997, Fall = 10921337907, SwimIdle = 10921341319, Swim = 10921340419, Idle = 10921330408, Idle2 = 10921333667, Climb = 10921329322 },
    ["Superhero"] = { Walk = 10921298616, Run = 10921291831, Jump = 10921294559, Fall = 10921293373, SwimIdle = 10921297391, Swim = 10921295495, Idle = 10921288909, Idle2 = 10921290167, Climb = 10921286911 },
    ["Toy"] = { Walk = 10921312010, Run = 10921306285, Jump = 10921308158, Fall = 10921307241, SwimIdle = 10921310341, Swim = 10921309319, Idle = 10921301576, Climb = 10921300839 },
    ["No Boundaries"] = { Walk = 18747074203, Run = 18747070484, Jump = 18747069148, Fall = 18747062535, SwimIdle = 18747071682, Swim = 18747073181, Idle = 18747067405, Idle2 = 18747063918, Climb = 18747060903 },
    ["NFL"] = { Walk = 110358958299415, Run = 117333533048078, Jump = 119846112151352, Fall = 129773241321032, SwimIdle = 79090109939093, Swim = 132697394189921, Idle = 92080889861410, Idle2 = 74451233229259, Climb = 134630013742019 },
    ["Amazon Unboxed"] = { Walk = 90478085024465, Run = 134824450619865, Jump = 121454505477205, Fall = 94788218468396, SwimIdle = 129126268464847, Swim = 105962919001086, Idle = 98281136301627, Climb = 121145883950231 },
    ["Vampire"] = { Walk = 10921326949, Run = 10921320299, Jump = 10921322186, Fall = 10921321317, SwimIdle = 10921325443, Swim = 10921324408, Idle = 10921315373, Climb = 10921314188 },
    ["Ninja"] = { Walk = 656121766, Run = 656118852, Jump = 656117878, Fall = 656115606, SwimIdle = 656121397, Swim = 656119721, Idle = 656117400, Idle2 = 656118341, Climb = 656114359 },
    ["Robot"] = { Walk = 616095330, Run = 616091570, Jump = 616090535, Fall = 616087089, SwimIdle = 616094091, Swim = 616092998, Idle = 616088211, Idle2 = 616089559, Climb = 616086039 },
    ["Levitation"] = { Walk = 616013216, Run = 616010382, Jump = 616008936, Fall = 616005863, SwimIdle = 616012453, Swim = 616011509, Idle = 616006778, Idle2 = 616008087, Climb = 616003713 },
    ["Stylish"] = { Walk = 616146177, Run = 616140816, Jump = 616139451, Fall = 616134815, SwimIdle = 616144772, Swim = 616143378, Idle = 616136790, Idle2 = 616138447, Climb = 616133594 },
    ["Bubbly"] = { Walk = 910034870, Run = 910025107, Jump = 910016857, Fall = 910001910, SwimIdle = 910030921, Swim = 910028158, Idle = 910004836, Idle2 = 910009958, Climb = 909997997 },
    ["Cartoon"] = { Walk = 742640026, Run = 742638842, Jump = 742637942, Fall = 742637151, SwimIdle = 742639812, Swim = 742639220, Idle = 742637544, Idle2 = 742638445, Climb = 742636889 }
}

local function clearAllAnimations()
    local char = player.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    for _, track in pairs(hum:GetPlayingAnimationTracks()) do track:Stop(0) track:Destroy() end
    local animator = hum:FindFirstChildOfClass("Animator")
    if animator then
        for _, track in pairs(animator:GetPlayingAnimationTracks()) do track:Stop(0) track:Destroy() end
    end
    task.wait(0.1)
end

local function applyCustomAnims(customData)
    if not customData then return end
    local char = player.Character
    if not char then return end
    clearAllAnimations()
    local animate = char:FindFirstChild("Animate")
    if not animate then return end

    if not misAnimacionesOriginales then
        local function getAnim(folderName, animName)
            local folder = animate:FindFirstChild(folderName)
            if folder then
                local anim = folder:FindFirstChild(animName)
                if anim and anim:IsA("Animation") then
                    local idStr = anim.AnimationId:match("%d+")
                    if idStr then return tonumber(idStr) end
                end
            end
            return nil
        end
        misAnimacionesOriginales = {
            Idle = getAnim("idle", "Animation1") or 507766666,
            Idle2 = getAnim("idle", "Animation2") or 507766951,
            Walk = getAnim("walk", "WalkAnim") or 507777826,
            Run = getAnim("run", "RunAnim") or 507767714,
            Jump = getAnim("jump", "JumpAnim") or 507765000,
            Climb = getAnim("climb", "ClimbAnim") or 507765644,
            Fall = getAnim("fall", "FallAnim") or 507767968,
            Swim = getAnim("swim", "Swim") or 507784897,
            SwimIdle = getAnim("swimidle", "SwimIdle") or 507785072
        }
    end

    animate.Disabled = true
    task.wait(0.1)

    local function updateAnimation(folderName, animName, animId)
        if not animId then return end
        local folder = animate:FindFirstChild(folderName)
        if folder then
            local anim = folder:FindFirstChild(animName)
            if anim and anim:IsA("Animation") then
                anim.AnimationId = "rbxassetid://" .. tostring(animId)
            end
        end
    end

    updateAnimation("idle", "Animation1", customData.Idle)
    updateAnimation("idle", "Animation2", customData.Idle2 or customData.Idle)
    updateAnimation("walk", "WalkAnim", customData.Walk)
    updateAnimation("run", "RunAnim", customData.Run)
    updateAnimation("jump", "JumpAnim", customData.Jump)
    updateAnimation("climb", "ClimbAnim", customData.Climb)
    updateAnimation("fall", "FallAnim", customData.Fall)
    updateAnimation("swim", "Swim", customData.Swim)
    updateAnimation("swimidle", "SwimIdle", customData.SwimIdle or customData.Swim)

    task.wait(0.1)
    animate.Disabled = false

    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        hum:ChangeState(Enum.HumanoidStateType.Landed)
        task.wait(0.05)
        hum:ChangeState(Enum.HumanoidStateType.Running)
    end
end

task.spawn(function()
    while task.wait(0.2) do
        local char = player.Character
        if not char then continue end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not hum then continue end
        if hum.Health <= 0 then continue end
        if hum.MoveDirection.Magnitude >= 0.1 then continue end

        local animate = char:FindFirstChild("Animate")
        if not animate then continue end

        local walkIds = {}
        local walkFolder = animate:FindFirstChild("walk")
        local runFolder = animate:FindFirstChild("run")
        if walkFolder then
            for _, anim in ipairs(walkFolder:GetChildren()) do

                if anim:IsA("Animation") then
                    table.insert(walkIds, anim.AnimationId)
                end
            end
        end
        if runFolder then
            for _, anim in ipairs(runFolder:GetChildren()) do
                if anim:IsA("Animation") then
                    table.insert(walkIds, anim.AnimationId)
                end
            end
        end

        if #walkIds == 0 then continue end

        local animator = hum:FindFirstChildOfClass("Animator")
        if animator then
            for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
                if track.Animation and table.find(walkIds, track.Animation.AnimationId) then
                    track:Stop(0)
                end
            end
        end
    end
end)

player.CharacterAdded:Connect(function()
    if animacionActualActiva then
        task.spawn(function()
            task.wait(0.8)
            applyCustomAnims(animacionActualActiva)
        end)
    end
end)

local animList = {"Ninguno"}
for name, _ in pairs(animationData) do table.insert(animList, name) end
table.sort(animList)

Tabs.Animaciones:Section({Title = "Paquetes Completos", Icon = "solar:folder-with-files-bold"})

local selectedBundleCompleto = "Ninguno"
Tabs.Animaciones:Dropdown({ Title = "Elegir Paquete", Values = animList, Value = "Ninguno", Callback = function(Value) selectedBundleCompleto = Value end })

Tabs.Animaciones:Button({
    Title = "Aplicar Paquete Completo",
    Callback = function()
        if selectedBundleCompleto == "Ninguno" then return end
        task.spawn(function()
            animacionActualActiva = animationData[selectedBundleCompleto]
            applyCustomAnims(animacionActualActiva)
        end)
    end
})

Tabs.Animaciones:Button({
    Title = "Restaurar Default",
    Callback = function()
        task.spawn(function()
            local defaultAnims = misAnimacionesOriginales or {
                Idle = 507766666, Idle2 = 507766951, Walk = 507777826, Run = 507767714,
                Jump = 507765000, Climb = 507765644, Fall = 507767968, Swim = 507784897, SwimIdle = 507785072
            }
            animacionActualActiva = nil
            applyCustomAnims(defaultAnims)
        end)
    end
})

Tabs.Animaciones:Space()
Tabs.Animaciones:Divider()
Tabs.Animaciones:Space()
Tabs.Animaciones:Section({Title = "Mezclador de Animaciones", Icon = "solar:layers-bold"})

local mixParts = { Idle = "Ninguno", Walk = "Ninguno", Run = "Ninguno", Jump = "Ninguno", Fall = "Ninguno", Climb = "Ninguno", Swim = "Ninguno" }

Tabs.Animaciones:Dropdown({Title = "Reposo", Values = animList, Value = "Ninguno", Callback = function(Value) mixParts.Idle = Value end})
Tabs.Animaciones:Dropdown({Title = "Caminar", Values = animList, Value = "Ninguno", Callback = function(Value) mixParts.Walk = Value end})
Tabs.Animaciones:Dropdown({Title = "Correr", Values = animList, Value = "Ninguno", Callback = function(Value) mixParts.Run = Value end})
Tabs.Animaciones:Dropdown({Title = "Saltar", Values = animList, Value = "Ninguno", Callback = function(Value) mixParts.Jump = Value end})
Tabs.Animaciones:Dropdown({Title = "Caer", Values = animList, Value = "Ninguno", Callback = function(Value) mixParts.Fall = Value end})
Tabs.Animaciones:Dropdown({Title = "Escalar", Values = animList, Value = "Ninguno", Callback = function(Value) mixParts.Climb = Value end})

Tabs.Animaciones:Button({
    Title = "Combinar y Aplicar",
    Callback = function()
        task.spawn(function()
            local customMix = {}
            if mixParts.Idle ~= "Ninguno" then
                customMix.Idle = animationData[mixParts.Idle].Idle
                customMix.Idle2 = animationData[mixParts.Idle].Idle2
            end
            if mixParts.Walk ~= "Ninguno" then customMix.Walk = animationData[mixParts.Walk].Walk end
            if mixParts.Run ~= "Ninguno" then customMix.Run = animationData[mixParts.Run].Run end
            if mixParts.Jump ~= "Ninguno" then customMix.Jump = animationData[mixParts.Jump].Jump end
            if mixParts.Fall ~= "Ninguno" then customMix.Fall = animationData[mixParts.Fall].Fall end
            if mixParts.Climb ~= "Ninguno" then customMix.Climb = animationData[mixParts.Climb].Climb end
            local hasValues = false
            for _, v in pairs(customMix) do if v then hasValues = true break end end
            if hasValues then
                animacionActualActiva = customMix
                applyCustomAnims(animacionActualActiva)
            end
        end)
    end
})

local KillSoundEnabled = false
local RecargaDisparoEnabled = false
local SelectedKillSound = "Onichaaan"
local KillSoundVolume = 1

local KillSounds = {
    { Name = "Onichaaan",       Id = "114361503583259" },
    { Name = "Omagaaa",         Id = "4496966777" },
    { Name = "korummm",         Id = "119896940405402" },
    { Name = "FAAAH XD",        Id = "92076037937225" },
    { Name = "Campana meme",    Id = "107378927201728" },
    { Name = "Enrique",         Id = "100688006999379" },
    { Name = "Magia de anime",  Id = "109296938403067" },
    { Name = "Risa anime",      Id = "93739527256723" },
    { Name = "Gemido",          Id = "94981264286350" },
    { Name = "Magic 2",         Id = "100507897550384" },
    { Name = "OwO",             Id = "71942674274967" },
    { Name = "SEMPAI >.<",      Id = "115498703521334" },
    { Name = "Ahhh:3",          Id = "83559496188823" },
    { Name = "ñyaa >//~//<",    Id = "78798011197804" },
}

local KillSoundPlayer = Instance.new("Sound")
KillSoundPlayer.Name = "NexvyrKillSound"
KillSoundPlayer.Volume = 1
KillSoundPlayer.Looped = false
KillSoundPlayer.Parent = SoundService

local ShootReloadOptions = {
    ["Revolver + Recarga"]     = { Shoot = "680140087",       Reload = "138084889" },
    ["Magia de Anime"]         = { Shoot = "109296938403067", Reload = nil },
    ["Láser + Recarga láser"]  = { Shoot = "4400449399",      Reload = "129456040607483" },
}
local SelectedShootReload = "Revolver + Recarga"

local SHOOT_SOUND_MAX_DURATION = 1.5
local shootSoundToken = 0
local lastShootSoundTime = 0
local SHOOT_SOUND_MIN_INTERVAL = 0.05

local ShootSoundPlayer = Instance.new("Sound")
ShootSoundPlayer.Name = "NexvyrShootSound"
ShootSoundPlayer.Volume = 1
ShootSoundPlayer.Looped = false
ShootSoundPlayer.Parent = SoundService

local ReloadSoundPlayer = Instance.new("Sound")
ReloadSoundPlayer.Name = "NexvyrReloadSound"
ReloadSoundPlayer.Volume = 1
ReloadSoundPlayer.Looped = false
ReloadSoundPlayer.Parent = SoundService

local function PlayShootSound()
    if not RecargaDisparoEnabled then return end
    local cfg = ShootReloadOptions[SelectedShootReload]
    if not cfg or not cfg.Shoot then return end
    local now = tick()
    if now - lastShootSoundTime < SHOOT_SOUND_MIN_INTERVAL then return end
    lastShootSoundTime = now
    shootSoundToken = shootSoundToken + 1
    local myToken = shootSoundToken
    ShootSoundPlayer:Stop()
    ShootSoundPlayer.SoundId = "rbxassetid://" .. cfg.Shoot
    ShootSoundPlayer.Volume = KillSoundVolume
    ShootSoundPlayer:Play()
    task.delay(SHOOT_SOUND_MAX_DURATION, function()
        if shootSoundToken == myToken and ShootSoundPlayer.Playing then
            ShootSoundPlayer:Stop()
        end
    end)
end

local function PlayReloadSound()
    if not RecargaDisparoEnabled then return end
    local cfg = ShootReloadOptions[SelectedShootReload]
    if not cfg or not cfg.Reload then return end
    ReloadSoundPlayer:Stop()
    ReloadSoundPlayer.SoundId = "rbxassetid://" .. cfg.Reload
    ReloadSoundPlayer.Volume = KillSoundVolume
    ReloadSoundPlayer:Play()
end

local FIRE_SOUND_KEYWORDS = {
    "fire","shoot","shot","gun","burst","shotgun","gunshot","muzzle","rifle","pistol","shooting","firing"
}

local function isFireSound(s)
    if not s:IsA("Sound") then return false end
    local n = string.lower(s.Name)
    for _, kw in ipairs(FIRE_SOUND_KEYWORDS) do
        if string.find(n, kw, 1, true) then return true end
    end
    return false
end

local function HookFireSound(s)
    if not s:IsA("Sound") then return end
    if not isFireSound(s) then return end
    if s:GetAttribute("NexvyrFireHooked") then return end
    s:SetAttribute("NexvyrFireHooked", true)
    s.Played:Connect(function()
        if not RecargaDisparoEnabled then return end
        local char = player.Character
        if not char then return end
        if s:IsDescendantOf(char) or s:IsDescendantOf(player:FindFirstChildOfClass("Backpack") or char) then
            PlayShootSound()
        end
    end)
end

local function HookShootOnTool(tool)
    if not tool or not tool:IsA("Tool") then return end
    for _, d in ipairs(tool:GetDescendants()) do HookFireSound(d) end
    if not tool:GetAttribute("NexvyrToolHooked") then
        tool:SetAttribute("NexvyrToolHooked", true)
        tool.DescendantAdded:Connect(HookFireSound)
    end
end

local function HookShootOnRoot(root)
    if not root then return end
    for _, child in ipairs(root:GetChildren()) do
        if child:IsA("Tool") then HookShootOnTool(child) end
    end
    root.ChildAdded:Connect(function(child)
        if child:IsA("Tool") then HookShootOnTool(child) end
    end)
end

task.spawn(function()
    local lastReloadState = false
    while task.wait(0.05) do
        if not RecargaDisparoEnabled then lastReloadState = false continue end
        local char = player.Character
        if not char then lastReloadState = false continue end
        local arma = char:FindFirstChildOfClass("Tool")
        if not arma or esCuchillo(arma) then lastReloadState = false continue end
        local recargando = estaRecargando(arma)
        if recargando and not lastReloadState then PlayReloadSound() end
        lastReloadState = recargando
    end
end)

local function GetKillSoundIdByName(soundName)
    for _, s in ipairs(KillSounds) do
        if s.Name == soundName then return s.Id end
    end
    return KillSounds[1].Id
end

local function PlayKillSound()
    if not KillSoundEnabled then return end
    KillSoundPlayer:Stop()
    KillSoundPlayer.SoundId = "rbxassetid://" .. GetKillSoundIdByName(SelectedKillSound)
    KillSoundPlayer.Volume = KillSoundVolume
    KillSoundPlayer:Play()
end

local lastKillSoundTime = 0
local KILL_SOUND_COOLDOWN = 0.08
local function TryPlayKillSound()
    if not KillSoundEnabled then return end
    local now = tick()
    if now - lastKillSoundTime < KILL_SOUND_COOLDOWN then return end
    lastKillSoundTime = now
    PlayKillSound()
end

local KILL_STAT_NAMES = { kos = true, kills = true, kill = true, ko = true, killed = true, eliminations = true, kills_count = true }

local function HookStatValue(stat)
    if not stat then return end
    if not (stat:IsA("IntValue") or stat:IsA("NumberValue")) then return end
    if not KILL_STAT_NAMES[string.lower(stat.Name)] then return end
    if stat:GetAttribute("NexvyrKOHooked") then return end
    stat:SetAttribute("NexvyrKOHooked", true)
    local lastVal = stat.Value
    stat:GetPropertyChangedSignal("Value"):Connect(function()
        if stat.Value > lastVal then TryPlayKillSound() end
        lastVal = stat.Value
    end)
end

local function HookLeaderstatsContainer(container)
    if not container then return end
    for _, stat in ipairs(container:GetChildren()) do HookStatValue(stat) end
    container.ChildAdded:Connect(HookStatValue)
end

local KILL_ATTR_NAMES = {"KOs","Kills","kos","kills","KO","killed","Eliminations"}
for _, attrName in ipairs(KILL_ATTR_NAMES) do
    local lastVal = tonumber(player:GetAttribute(attrName))
    player:GetAttributeChangedSignal(attrName):Connect(function()
        local newVal = tonumber(player:GetAttribute(attrName))
        if newVal ~= nil and lastVal ~= nil and newVal > lastVal then TryPlayKillSound() end
        lastVal = newVal
    end)
end

if player:FindFirstChild("leaderstats") then HookLeaderstatsContainer(player:FindFirstChild("leaderstats")) end
for _, containerName in ipairs({"Stats","stats","PlayerStats"}) do
    local cont = player:FindFirstChild(containerName)
    if cont then HookLeaderstatsContainer(cont) end
end
player.ChildAdded:Connect(function(child)
    if child.Name == "leaderstats" then HookLeaderstatsContainer(child) end
    for _, containerName in ipairs({"Stats","stats","PlayerStats"}) do
        if child.Name == containerName then HookLeaderstatsContainer(child) end
    end
end)

local function HookKillOnCharacter(targetPlayer, character)
    local humanoid = character:WaitForChild("Humanoid", 5)
    if not humanoid then return end
    humanoid.Died:Connect(function()
        if not KillSoundEnabled then return end
        local tag = humanoid:FindFirstChild("creator")
        if tag and tag.Value == player then TryPlayKillSound() end
    end)
end

local function HookKillPlayer(targetPlayer)
    if targetPlayer == player then return end
    if targetPlayer.Character then task.spawn(HookKillOnCharacter, targetPlayer, targetPlayer.Character) end
    targetPlayer.CharacterAdded:Connect(function(c) HookKillOnCharacter(targetPlayer, c) end)
end

for _, p in ipairs(Players:GetPlayers()) do HookKillPlayer(p) end
Players.PlayerAdded:Connect(HookKillPlayer)

local OriginalGunVolumes = {}
local HookedGunSounds = setmetatable({}, { __mode = "k" })

local function MuteOwnSound(s)
    if not s:IsA("Sound") then return end
    if s.Name == "NexvyrKillSound" or s.Name == "WindUI_MusicPlayer" or s.Name == "NexvyrShootSound" or s.Name == "NexvyrReloadSound" then return end
    if OriginalGunVolumes[s] == nil and s.Volume > 0 then OriginalGunVolumes[s] = s.Volume end
    if RecargaDisparoEnabled then s.Volume = 0 end
    if not HookedGunSounds[s] then
        HookedGunSounds[s] = true
        s:GetPropertyChangedSignal("Volume"):Connect(function()
            if RecargaDisparoEnabled and s.Volume ~= 0 then
                OriginalGunVolumes[s] = s.Volume
                s.Volume = 0
            end
        end)
        s.Played:Connect(function()
            if RecargaDisparoEnabled then s.Volume = 0 end
        end)
    end
end

local function HookOwnRoot(root)
    if not root then return end
    for _, d in ipairs(root:GetDescendants()) do MuteOwnSound(d) end
    root.DescendantAdded:Connect(MuteOwnSound)
end

local function ApplyMuteState(state)
    if state then
        for s in pairs(OriginalGunVolumes) do
            if s.Parent then s.Volume = 0 end
        end
        if player.Character then
            for _, d in ipairs(player.Character:GetDescendants()) do MuteOwnSound(d) end
        end
        local backpack = player:FindFirstChildOfClass("Backpack")
        if backpack then
            for _, d in ipairs(backpack:GetDescendants()) do MuteOwnSound(d) end
        end
    else
        for s, v in pairs(OriginalGunVolumes) do
            if s.Parent then s.Volume = v end
        end
    end
end

if player.Character then
    HookOwnRoot(player.Character)
    HookShootOnRoot(player.Character)
end
if player:FindFirstChildOfClass("Backpack") then
    HookOwnRoot(player:FindFirstChildOfClass("Backpack"))
    HookShootOnRoot(player:FindFirstChildOfClass("Backpack"))
end
player.CharacterAdded:Connect(function(c)
    HookOwnRoot(c)
    HookShootOnRoot(c)
    local bp = player:WaitForChild("Backpack", 5)
    if bp then
        HookOwnRoot(bp)
        HookShootOnRoot(bp)
    end
    task.wait(2)
    if RecargaDisparoEnabled then ApplyMuteState(true) end
end)

Tabs.Sonidos:Section({ Title = "Sonido de Muerte", Icon = "solar:speaker-bold" })

Tabs.Sonidos:Toggle({
    Title = "Sonido de Kill",
    Value = false,
    Callback = function(v)
        KillSoundEnabled = v
        if not v then KillSoundPlayer:Stop() end
    end
})

local KillSoundDropdownValues = {}
for _, s in ipairs(KillSounds) do table.insert(KillSoundDropdownValues, s.Name) end

Tabs.Sonidos:Dropdown({
    Title = "Sonido de muerte",
    Values = KillSoundDropdownValues,
    Value = "Onichaaan",
    Callback = function(selected) SelectedKillSound = selected end
})

Tabs.Sonidos:Section({ Title = "Disparo y Recarga", Icon = "solar:target-bold" })

Tabs.Sonidos:Toggle({
    Title = "Recarga + disparo",
    Value = false,
    Callback = function(v)
        RecargaDisparoEnabled = v
        if not v then
            ShootSoundPlayer:Stop()
            ReloadSoundPlayer:Stop()
        end
        ApplyMuteState(v)
    end
})

Tabs.Sonidos:Dropdown({
    Title = "Sonido de disparo",
    Values = { "Revolver + Recarga", "Magia de Anime", "Láser + Recarga láser" },
    Value = "Revolver + Recarga",
    Callback = function(selected) SelectedShootReload = selected end
})

Tabs.Sonidos:Slider({
    Title = "Volumen",
    Step = 0.1,
    Value = { Min = 1, Max = 3, Default = 1 },
    Callback = function(v)
        KillSoundVolume = v
        KillSoundPlayer.Volume = v
        ShootSoundPlayer.Volume = v
        ReloadSoundPlayer.Volume = v
    end
})

local MusicPlayer = Instance.new("Sound")
MusicPlayer.Name = "WindUI_MusicPlayer"
MusicPlayer.Looped = false
MusicPlayer.Volume = 0.5
MusicPlayer.Parent = SoundService

local SongList = {
    { Name = "Canción 1", Id = "84944985070181" },
    { Name = "Canción 2", Id = "87570666848900" },
    { Name = "Canción 3", Id = "82746224492420" },
    { Name = "Canción 4", Id = "71393805905055" },
    { Name = "Canción 5", Id = "75688616622595" },
    { Name = "Canción 6", Id = "135609653444873" },
    { Name = "Canción 7", Id = "93699644879957" },
    { Name = "Canción 8", Id = "110398343528156" },
    { Name = "Canción 9", Id = "138863509657081" },
    { Name = "Canción 10", Id = "115440201770223" },
    { Name = "Canción 11", Id = "128048502331483" },
    { Name = "Canción 12", Id = "135321902579514" },
    { Name = "Canción 13", Id = "131465489873214" },
    -- IDs añadidos desde la imagen enviada; algunos nombres aparecen cortados.
    { Name = "MIEDO", Id = "129254255133539" },
    { Name = "CONEJIT...", Id = "91612516672369" },
    { Name = "4x4 vict...", Id = "131675333070287" },
    { Name = "un pacto...", Id = "92531434219099" },
    { Name = "liko liko", Id = "115554626181206" },
    { Name = "plan B", Id = "80784760354682" },
    { Name = "el maka...", Id = "113045147285146" },
    { Name = "topon de...", Id = "97210562605927" },
    { Name = "murako...", Id = "124248226160962" },
    { Name = "niña mo...", Id = "96663838983906" },
    { Name = "big pop...", Id = "138093023462265" },
}

local CurrentIndex = 1
local ShuffleOn = false
local NowPlayingParagraph

local function OptionLabel(song) return song.Name .. " (" .. song.Id .. ")" end

local function UpdateNowPlaying()
    local song = SongList[CurrentIndex]
    if song and NowPlayingParagraph then
        NowPlayingParagraph:SetDesc(("%s • ID: %s • %s"):format(song.Name, song.Id, MusicPlayer.Playing and "Reproduciendo" or "Pausado"))
    end
end

local function LoadSong(index)
    if not SongList[index] then return end
    CurrentIndex = index
    MusicPlayer:Stop()
    MusicPlayer.SoundId = "rbxassetid://" .. SongList[index].Id
    MusicPlayer:Play()
    UpdateNowPlaying()
end

local function PlaySong()
    if MusicPlayer.SoundId == "" then LoadSong(CurrentIndex)
    elseif not MusicPlayer.Playing then MusicPlayer:Resume() end
    UpdateNowPlaying()
end

local function PauseSong()
    if MusicPlayer.Playing then MusicPlayer:Pause() end
    UpdateNowPlaying()
end

local function StopSong()
    MusicPlayer:Stop()
    MusicPlayer.SoundId = ""
    UpdateNowPlaying()
end

local function NextSong()
    local nextIndex
    if ShuffleOn then nextIndex = math.random(1, #SongList)
    else
        nextIndex = CurrentIndex + 1
        if nextIndex > #SongList then nextIndex = 1 end
    end
    LoadSong(nextIndex)
end

local function PrevSong()
    local prevIndex
    if ShuffleOn then prevIndex = math.random(1, #SongList)
    else
        prevIndex = CurrentIndex - 1
        if prevIndex < 1 then prevIndex = #SongList end
    end
    LoadSong(prevIndex)
end

MusicPlayer.Ended:Connect(function() NextSong() end)

Tabs.Music:Section({ Title = "Ahora suena", Icon = "solar:music-note-bold" })
NowPlayingParagraph = Tabs.Music:Paragraph({ Title = "Sin canción seleccionada", Desc = "Presiona Reproducir para comenzar", Icon = "solar:music-note-2-bold" })

Tabs.Music:Section({ Title = "Controles", Icon = "solar:tuning-2-bold" })
Tabs.Music:Button({ Title = "Anterior", Desc = "Retrocede a la canción previa", Icon = "solar:skip-previous-bold", Variant = "Secondary", Callback = function() PrevSong() end })
Tabs.Music:Button({ Title = "Siguiente", Desc = "Avanza a la siguiente canción", Icon = "solar:skip-next-bold", Variant = "Secondary", Callback = function() NextSong() end })
Tabs.Music:Button({ Title = "Reproducir", Desc = "Inicia o reanuda la canción actual", Icon = "solar:play-circle-bold", Variant = "Primary", Callback = function() PlaySong() end })
Tabs.Music:Button({ Title = "Pausar", Desc = "Pausa la reproducción sin perder el avance", Icon = "solar:pause-circle-bold", Variant = "Secondary", Callback = function() PauseSong() end })
Tabs.Music:Button({ Title = "Detener", Desc = "Corta la música por completo", Icon = "solar:close-circle-bold", Variant = "Danger", Callback = function() StopSong() end })

Tabs.Music:Section({ Title = "Seleccionar música", Icon = "solar:playlist-bold" })
local SongDropdown
SongDropdown = Tabs.Music:Dropdown({
    Title = "Canción",
    Desc = "Elige una canción de la lista para reproducirla",
    Icon = "solar:music-note-bold",
    Values = (function()
        local options = {}
        for _, song in ipairs(SongList) do table.insert(options, OptionLabel(song)) end
        return options
    end)(),
    Callback = function(selected)
        for i, song in ipairs(SongList) do
            if selected == OptionLabel(song) then LoadSong(i); break end
        end
    end,
})

Tabs.Music:Section({ Title = "Preferencias de reproducción", Icon = "solar:settings-bold" })
Tabs.Music:Toggle({ Title = "Reproducción aleatoria", Desc = "Elige una canción al azar cada vez que avanza", Value = false, Callback = function(state) ShuffleOn = state end })
Tabs.Music:Toggle({ Title = "Repetir canción", Desc = "Vuelve a reproducir la misma canción al terminar", Value = false, Callback = function(state) MusicPlayer.Looped = state end })
Tabs.Music:Slider({ Title = "Volumen", Desc = "Ajusta qué tan fuerte suena la música", Icon = "solar:volume-loud-bold", Value = { Min = 0, Max = 100, Default = 50 }, Callback = function(value) MusicPlayer.Volume = value / 100 end })

Tabs.Music:Section({ Title = "IDs de música", Icon = "solar:playlist-bold" })
local NewName, NewId = "", ""
Tabs.Music:Input({ Title = "Nombre de la canción", Icon = "solar:text-field-bold", Placeholder = "Ej: Mi canción", Callback = function(value) NewName = value end })
Tabs.Music:Input({ Title = "ID de Roblox (rbxassetid)", Icon = "solar:hashtag-bold", Placeholder = "Ej: 1234567890", Callback = function(value) NewId = value end })

local function RefreshDropdownOptions()
    local options = {}
    for _, song in ipairs(SongList) do table.insert(options, OptionLabel(song)) end
    if SongDropdown and SongDropdown.Refresh then SongDropdown:Refresh(options) end
end

Tabs.Music:Button({
    Title = "Añadir canción",
    Desc = "Guarda el nombre e ID escritos arriba en la lista",
    Icon = "solar:add-circle-bold",
    Variant = "Primary",
    Callback = function()
        if NewName ~= "" and NewId ~= "" then
            for _, song in ipairs(SongList) do if song.Id == NewId then return end end
            table.insert(SongList, { Name = NewName, Id = NewId })
            RefreshDropdownOptions()
        end
    end,
})

-- Fondo anime fijo configurado en CreateWindow (ID: 117179674315208).

local EmoteList = {
    { Name = "Wave", Id = "507770239", Loop = false },
    { Name = "Point", Id = "507770453", Loop = false },
    { Name = "Cheer", Id = "507770677", Loop = false },
    { Name = "Laugh", Id = "507770818", Loop = false },
    { Name = "Dance 1", Id = "507771019", Loop = true },
    { Name = "Dance 1 (B)", Id = "507771955", Loop = true },
    { Name = "Dance 1 (C)", Id = "507772104", Loop = true },
    { Name = "Dance 2", Id = "507776043", Loop = true },
    { Name = "Dance 2 (B)", Id = "507776720", Loop = true },
    { Name = "Dance 2 (C)", Id = "507776879", Loop = true },
    { Name = "Dance 3", Id = "507777268", Loop = true },
    { Name = "Dance 3 (B)", Id = "507777451", Loop = true },
    { Name = "Dance 3 (C)", Id = "507777623", Loop = true },
    { Name = "Hype Dance", Id = "3695333486", Loop = true },
    { Name = "Monkey", Id = "3333499508", Loop = true },
    { Name = "Around Town", Id = "3303391864", Loop = true },
    { Name = "Dorky", Id = "4212455378", Loop = true },
    { Name = "Line Dance", Id = "4049037604", Loop = true },
    { Name = "Side to Side", Id = "3333136415", Loop = true },
    { Name = "Baby Dance", Id = "4265725525", Loop = true },
    { Name = "Robot Dance", Id = "3338025566", Loop = true },
    { Name = "Celebrate", Id = "3994127840", Loop = true },
}

local HighestPriority = (Enum.AnimationPriority.Action4 and Enum.AnimationPriority.Action4) or Enum.AnimationPriority.Action
local CurrentEmoteTrack
local SelectedEmoteId
local SelectedEmoteLoop = true
local MovementConnections = {}

local function StopEmote()
    local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
    if animator then
        for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
            if track.Animation and track.Animation.AnimationId ~= "" then track:Stop(0) end
        end
    end
    CurrentEmoteTrack = nil
end

local function ClearMovementConnections()
    for _, conn in ipairs(MovementConnections) do conn:Disconnect() end
    MovementConnections = {}
end

local function BindMovementDetection(humanoid)
    ClearMovementConnections()
    table.insert(MovementConnections, humanoid.Running:Connect(function(speed)
        if speed > 0.1 and CurrentEmoteTrack then StopEmote() end
    end))
    table.insert(MovementConnections, humanoid.Jumping:Connect(function()
        if CurrentEmoteTrack then StopEmote() end
    end))
    table.insert(MovementConnections, humanoid.StateChanged:Connect(function(_, newState)
        if not CurrentEmoteTrack then return end
        if newState == Enum.HumanoidStateType.Freefall or newState == Enum.HumanoidStateType.Jumping or newState == Enum.HumanoidStateType.Swimming or newState == Enum.HumanoidStateType.Climbing then
            StopEmote()
        end
    end))
end

local function GetHumanoid()
    local character = player.Character
    if not character then return nil end
    return character:FindFirstChildOfClass("Humanoid")
end

local function OnCharacterAdded(character)
    CurrentEmoteTrack = nil
    local humanoid = character:WaitForChild("Humanoid", 5)
    if humanoid then BindMovementDetection(humanoid) end
end

if player.Character then OnCharacterAdded(player.Character) end
player.CharacterAdded:Connect(OnCharacterAdded)

local function PlayEmote(id, loop)
    local humanoid = GetHumanoid()
    if not humanoid then return end
    if humanoid.RigType ~= Enum.HumanoidRigType.R15 then return end
    StopEmote()
    local animator = humanoid:FindFirstChildOfClass("Animator")
    if not animator then animator = Instance.new("Animator"); animator.Parent = humanoid end
    local animation = Instance.new("Animation")
    animation.AnimationId = "rbxassetid://" .. id
    local ok, track = pcall(function() return animator:LoadAnimation(animation) end)
    if ok and track then
        track.Priority = HighestPriority
        track.Looped = loop
        CurrentEmoteTrack = track
        track:Play(0, 1, 1)
    end
end

local function EmoteLabel(emote) return emote.Name .. " (" .. emote.Id .. ")" end

Tabs.Emotes:Section({ Title = "Emotes disponibles", Icon = "solar:emoji-funny-circle-bold" })

local EmoteDropdown
EmoteDropdown = Tabs.Emotes:Dropdown({
    Title = "Emote",
    Desc = "Elige un emote para tu personaje (requiere avatar R15)",
    Icon = "solar:playlist-bold",
    Values = (function()
        local options = {}
        for _, emote in ipairs(EmoteList) do table.insert(options, EmoteLabel(emote)) end
        return options
    end)(),
    Callback = function(selected)
        for _, emote in ipairs(EmoteList) do
            if selected == EmoteLabel(emote) then
                SelectedEmoteId = emote.Id
                SelectedEmoteLoop = emote.Loop
                break
            end
        end
    end,
})

Tabs.Emotes:Section({ Title = "Controles", Icon = "solar:tuning-2-bold" })

Tabs.Emotes:Button({ Title = "Reproducir emote", Desc = "Reproduce el emote seleccionado en tu personaje", Icon = "solar:play-circle-bold", Variant = "Primary", Callback = function()
    if SelectedEmoteId then PlayEmote(SelectedEmoteId, SelectedEmoteLoop) end
end })
Tabs.Emotes:Button({ Title = "Detener emote", Desc = "Detiene el emote actual", Icon = "solar:close-circle-bold", Variant = "Danger", Callback = function() StopEmote() end })

Tabs.Emotes:Section({ Title = "IDs de emotes", Icon = "solar:playlist-bold" })
local NewEmoteName, NewEmoteId = "", ""
local NewEmoteLoop = true
Tabs.Emotes:Input({ Title = "Nombre del emote", Icon = "solar:text-field-bold", Placeholder = "Ej: Mi emote", Callback = function(value) NewEmoteName = value end })
Tabs.Emotes:Input({ Title = "ID de Roblox (rbxassetid)", Icon = "solar:hashtag-bold", Placeholder = "Ej: 1234567890", Callback = function(value) NewEmoteId = value end })
Tabs.Emotes:Toggle({ Title = "Repetir en bucle", Desc = "Actívalo solo si el emote es un baile hecho para loopearse", Value = true, Callback = function(state) NewEmoteLoop = state end })

local function RefreshEmoteDropdown()
    local options = {}
    for _, emote in ipairs(EmoteList) do table.insert(options, EmoteLabel(emote)) end
    if EmoteDropdown and EmoteDropdown.Refresh then EmoteDropdown:Refresh(options) end
end

Tabs.Emotes:Button({
    Title = "Añadir emote",
    Desc = "Guarda el nombre, ID y loop en la lista",
    Icon = "solar:add-circle-bold",
    Variant = "Primary",
    Callback = function()
        if NewEmoteName ~= "" and NewEmoteId ~= "" then
            for _, emote in ipairs(EmoteList) do if emote.Id == NewEmoteId then return end end
            table.insert(EmoteList, { Name = NewEmoteName, Id = NewEmoteId, Loop = NewEmoteLoop })
            RefreshEmoteDropdown()
        end
    end,
})

local KORBLOX_ASSETS = {
    ["Left Leg"] = {
        id = "rbxassetid://139607673", targetBodyPart = "LeftUpperLeg",
        partsToHide = {"LeftUpperLeg", "LeftLowerLeg", "LeftFoot"},
        scale = Vector3.new(1.0, 1.0, 1.0), audio = "rbxassetid://87998522263554",
        offset = CFrame.new(0, 0, 0) * CFrame.Angles(0, 0, 0),
    },
    ["Right Leg"] = {
        id = "rbxassetid://139607718", targetBodyPart = "RightUpperLeg",
        partsToHide = {"RightUpperLeg", "RightLowerLeg", "RightFoot"},
        scale = Vector3.new(1.0, 1.0, 1.0), audio = "rbxassetid://135315310485417",
        offset = CFrame.new(-0.12, -0.18, 0) * CFrame.Angles(0, 0, 0),
    }
}

local KorbloxEnabled = false
local korbloxSavedTransparency = {}

local function attachKorbloxMesh(itemName, config)
    local character = player.Character
    if not character then return false end
    local targetPart = character:WaitForChild(config.targetBodyPart, 2)
    if not targetPart then return false end

    local oldAsset = character:FindFirstChild("Korblox_" .. itemName:gsub("%s+", ""))
    if oldAsset then oldAsset:Destroy() end

    for _, partName in ipairs(config.partsToHide) do
        local limb = character:FindFirstChild(partName)
        if limb and limb:IsA("BasePart") then
            if korbloxSavedTransparency[partName] == nil then
                korbloxSavedTransparency[partName] = limb.Transparency
            end
            limb.Transparency = 1
        end
    end

    local success, objects = pcall(function() return game:GetObjects(config.id) end)
    if not success or not objects or #objects == 0 then return false end
    local assetModel = objects[1]
    assetModel.Name = "Korblox_" .. itemName:gsub("%s+", "")

    -- Mantiene la geometria completa del accesorio y la alinea con la pierna.
    -- Antes solo se movia la pieza principal, lo que podia separar el mesh.
    local meshParts = {}
    if assetModel:IsA("BasePart") then
        meshParts[1] = assetModel
    else
        for _, descendant in ipairs(assetModel:GetDescendants()) do
            if descendant:IsA("BasePart") then
                meshParts[#meshParts + 1] = descendant
            end
        end
    end
    if #meshParts == 0 then
        pcall(function() assetModel:Destroy() end)
        return false
    end

    local targetCF = targetPart.CFrame * config.offset
    local sourcePivot = assetModel:IsA("Model") and assetModel:GetPivot() or meshParts[1].CFrame
    local moveDelta = targetCF * sourcePivot:Inverse()
    for _, meshPart in ipairs(meshParts) do
        meshPart.Anchored = false
        meshPart.CanCollide = false
        meshPart.CanTouch = false
        meshPart.CanQuery = false
        meshPart.Massless = true
        meshPart.CFrame = moveDelta * meshPart.CFrame
    end

    assetModel.Parent = character
    -- Cada pieza queda soldada a la pierna conservando su posicion relativa.
    for _, meshPart in ipairs(meshParts) do
        local weld = Instance.new("WeldConstraint")
        weld.Part0 = targetPart
        weld.Part1 = meshPart
        weld.Parent = meshPart
    end
    local mainMesh = meshParts[1]

    if config.audio then
        local sound = Instance.new("Sound")
        sound.SoundId = config.audio
        sound.Volume = 0.5
        sound.Parent = mainMesh
        sound:Play()
        game:GetService("Debris"):AddItem(sound, 3)
    end
    return true
end

local function applyKorblox()
    if not KorbloxEnabled then return end
    local config = KORBLOX_ASSETS["Right Leg"]
    local ok = attachKorbloxMesh("Right Leg", config)
    if not ok then
        task.wait(0.2)
        attachKorbloxMesh("Right Leg", config)
    end
end

local function removeKorblox()
    local character = player.Character
    if not character then return end
    local assetName = "Korblox_RightLeg"
    local asset = character:FindFirstChild(assetName)
    if asset then pcall(function() asset:Destroy() end) end
    for partName, orig in pairs(korbloxSavedTransparency) do
        local limb = character:FindFirstChild(partName)
        if limb and limb:IsA("BasePart") then pcall(function() limb.Transparency = orig end) end
    end
    korbloxSavedTransparency = {}
end

local HEADLESS_ASSET_ID = 134082579
local HeadlessEnabled = false
local insertedHeadlessAccessory = nil

local function setHeadlessTransparency(enabled)
    local character = player.Character
    if not character then return end

    local head = character:FindFirstChild("Head")
    if head then
        head.Transparency = enabled and 1 or 0
        local faceDecal = head:FindFirstChildOfClass("Decal")
        if faceDecal then
            faceDecal.Transparency = enabled and 1 or 0
        end
    end
end

local function setHeadless(enabled)
    local character = player.Character
    if not character then return end

    if enabled then
        character:WaitForChild("Head", 2)
        setHeadlessTransparency(true)

        if insertedHeadlessAccessory and insertedHeadlessAccessory.Parent ~= character then
            insertedHeadlessAccessory = nil
        end
        if insertedHeadlessAccessory then return end

        local success, result = pcall(function()
            return game:GetObjects("rbxassetid://" .. tostring(HEADLESS_ASSET_ID))
        end)

        if success and result and #result > 0 then
            local rootModel = result[1]
            local model = nil
            if rootModel:IsA("Accessory") then
                model = rootModel
            else
                for _, descendant in ipairs(rootModel:GetDescendants()) do
                    if descendant:IsA("Accessory") then
                        model = descendant
                        break
                    end
                end
                model = model or (rootModel:IsA("Model") and rootModel or nil)
            end

            if model then
                if model:IsA("Accessory") then
                    local humanoid = character:FindFirstChildOfClass("Humanoid")
                    local addSuccess = humanoid and pcall(function()
                        humanoid:AddAccessory(model)
                    end)
                    if not addSuccess then
                        model.Parent = character
                    end
                else
                    model.Parent = character
                end
                insertedHeadlessAccessory = model
            end
        else
            warn("[Headless] Failed to load headless asset: " .. tostring(result))
        end
    else
        setHeadlessTransparency(false)
        if insertedHeadlessAccessory then
            insertedHeadlessAccessory:Destroy()
            insertedHeadlessAccessory = nil
        end
    end
end

player.CharacterAdded:Connect(function(character)
    korbloxSavedTransparency = {}
    insertedHeadlessAccessory = nil

    if KorbloxEnabled then
        task.spawn(function()
            task.wait(0.1)
            applyKorblox()
        end)
    end
    if HeadlessEnabled then
        task.spawn(function()
            task.wait(0.1)
            setHeadless(true)
        end)
    end
end)

Tabs.Items:Section({ Title = "Items", Icon = "solar:crown-star-bold" })

Tabs.Items:Toggle({
    Title = "Aplicar Headless",
    Desc = "Headless visual",
    Value = false,
    Callback = function(v)
        HeadlessEnabled = v
        if v then
            setHeadless(true)
        else
            setHeadless(false)
        end
    end
})

Tabs.Items:Toggle({
    Title = "Apply Korblox",
    Desc = "Korblox visual appearance",
    Value = false,
    Callback = function(v)
        KorbloxEnabled = v
        if v then applyKorblox() else removeKorblox() end
    end
})

Tabs.Com:Section({ Title = "Community", Icon = "solar:chat-line-bold" })

Tabs.Com:Paragraph({
    Title = "Join our groups to keep up with JulyHub news.",
    Desc = "",
})

Tabs.Com:Paragraph({
    Title = "Join the Discord Server",
    Desc = "Click the button below to copy the Discord invite link.",
    Thumbnail = "rbxthumb://type=Asset&id=134340713001451&w=420&h=420",
    ThumbnailSize = 128,
    Buttons = {
        {
            Title = "Copy Discord Invite",
            Callback = function()
                pcall(function()
                    if setclipboard then
                        local _ds = "https://discord.gg/YxKHFSzG7"
                        setclipboard(_ds)
                        game:GetService("StarterGui"):SetCore("SendNotification", {
                            Title = "Link Copied!",
                            Text = "Paste the invite link to join the server.",
                            Duration = 4
                        })
                    end
                end)
            end,
        },
    },
})

local ownersPara = nil
local notesPara = nil

Tabs.Owners:Section({ Title = "JULYHUB TEAM", Icon = "solar:crown-bold" })

Tabs.Owners:Paragraph({
    Title = "<b>Nexvyrr</b>",
    Desc = "<font color='#FFD700'><b>[FOUNDER]</b></font>\nFundador de JulyHub"
})

Tabs.Owners:Paragraph({
    Title = "<b>Julioproyects</b>",
    Desc = "<font color='#FFD700'><b>[OWNER]</b></font>\nOwner de JulyHub",
    Image = "rbxthumb://type=Asset&id=125626303754111&w=420&h=420",
    ImageSize = 72
})

Tabs.Owners:Paragraph({
    Title = "<b>Kevnox</b>",
    Desc = "<font color='#FFD700'><b>[OWNER]</b></font>\nOwner de JulyHub\n\n<font color='#E6B8FF'><b>Mensaje de julio para kenox:</b></font>\n#kenox te amo mucho 💜",
    Image = "rbxthumb://type=Asset&id=87546592706345&w=420&h=420",
    ImageSize = 72
})

Tabs.Owners:Paragraph({
    Title = "<b>Cesar</b>",
    Desc = "<font color='#8FD3FF'><b>[COLLABORATOR]</b></font>\nColaborador de JulyHub"
})

Tabs.Owners:Section({ Title = "NOTAS", Icon = "solar:document-text-bold" })

notesPara = Tabs.Owners:Paragraph({
    Title = "MENSAJE DEL CREADOR",
    Desc = "Hola, bienvenido a JulyHub. Gracias por usar JulyHub y apoyar sus futuras actualizaciones."
})

-- CREDITS | TEAM DIRECTORY
Tabs.Credits:Section({ Title = "ITS FOUNDERS", Icon = "solar:users-group-rounded-bold" })
Tabs.Credits:Paragraph({
    Title = "JulyHub Team",
    Desc = "Choose a category below to see the people behind JulyHub."
})

Tabs.Credits:Dropdown({
    Title = "View team members",
    Values = { "Collaborators", "Creators", "Founders" },
    Value = "Founders",
    Callback = function(category)
        local details = {
            Collaborators = "Collaborators\nCesar",
            Creators = "Creators\nThe creator list will be added soon.",
            Founders = "Founders\nNexvyrr\nJulioproyects\nKevnox"
        }
        pcall(function()
            game:GetService("StarterGui"):SetCore("SendNotification", {
                Title = "JulyHub | " .. tostring(category),
                Text = details[category] or "No information available.",
                Duration = 6
            })
        end)
    end
})

Tabs.Settings:Section({ Title = "SETTINGS", Icon = "solar:settings-bold" })
Tabs.Settings:Paragraph({
    Title = "In maintenance ;)",
    Desc = "This section is currently under maintenance. Please check back in a future update."
})

Tabs.Guardado:Section({ Title = "Gestor de Configs", Icon = "solar:diskette-bold" })

local configFolder = "JulyHub_Configs"
if isfolder and not isfolder(configFolder) then pcall(function() makefolder(configFolder) end) end

local availableConfigs = { "Ninguna" }
local selectedConfig = "Ninguna"
local customConfigName = ""

local configDropdown = Tabs.Guardado:Dropdown({
    Title = "Seleccionar Configuración",
    Values = availableConfigs,
    Value = "Ninguna",
    Callback = function(Value) selectedConfig = Value end
})

local function refreshConfigs()
    local list = {}
    if listfiles then
        pcall(function()
            for _, file in ipairs(listfiles(configFolder)) do
                if file:match("%.json$") then
                    local name = file:match("([^/\\]+)%.json$")
                    if name then table.insert(list, name) end
                end
            end
        end)
    end
    if #list == 0 then table.insert(list, "Ninguna") end
    pcall(function()
        configDropdown:Refresh(list)
        if selectedConfig == "Ninguna" or not table.find(list, selectedConfig) then
            configDropdown:Select(list[1])
            selectedConfig = list[1]
        end
    end)
end

Tabs.Guardado:Button({ Title = "Actualizar Lista", Icon = "solar:refresh-bold", Variant = "Secondary", Callback = function() refreshConfigs(); showBottomMessage("Lista de configuraciones actualizada.") end })
Tabs.Guardado:Input({ Title = "Nombre para Guardar", Placeholder = "Ej: Config 1, Config 2...", Icon = "solar:text-field-bold", Callback = function(Text) customConfigName = Text end })

local deleteConfirmPending = false
local deleteConfirmTime = 0

Tabs.Guardado:Button({
    Title = "Eliminar todos los guardados",
    Desc = "Borra TODAS las configuraciones guardadas permanentemente.",
    Icon = "solar:trash-bin-trash-bold",
    Variant = "Danger",
    Callback = function()
        local now = os.clock()
        if deleteConfirmPending and (now - deleteConfirmTime) < 4 then
            deleteConfirmPending = false
            if listfiles then
                pcall(function()
                    for _, file in ipairs(listfiles(configFolder)) do
                        if file:match("%.json$") then
                            pcall(function() delfile(file) end)
                        end
                    end
                end)
            end
            refreshConfigs()
            showBottomMessage("Todas las configuraciones fueron eliminadas.")
        else
            deleteConfirmPending = true
            deleteConfirmTime = now
            showBottomMessage("¿Seguro? Presiona de nuevo para confirmar.")
        end
    end
})

local function secureLoadToggle(element, val)
    if not element or val == nil then return end
    pcall(function() element:Set(val) end)
end

Tabs.Guardado:Button({
    Title = "Guardar Configuración",
    Icon = "solar:diskette-bold",
    Variant = "Primary",
    Callback = function()
        local finalName = customConfigName:gsub("[^%w%s%-]", "")
        if finalName == "" then finalName = selectedConfig end
        if finalName == "" or finalName == "Ninguna" then
            showBottomMessage("Escribe un nombre para guardar la configuración.")
            return
        end
        local path = configFolder .. "/" .. finalName .. ".json"
        local configData = {
            ConfigName = finalName,
            Toggles = {
                ["Auto Shoot"] = autoShootEnabled,
                ["Auto Shoot Agresivo"] = autoShootAgresivoEnabled,
                ["Equipar pistola"] = equipGunEnabled,
                ["Silent Aim (Manual)"] = silentAimManualEnabled,
                ["Silent Aim (FOV)"] = silentAimFovEnabled,
                ["Mostrar Círculo FOV"] = fovVisiblePreference,
                ["ESP Jugadores"] = espEnabled,
                ["ESP Glow"] = espSettings.Glow,
                ["Kill All"] = KillAllEnabled,
                ["Hitbox Activar"] = hitboxEnabled,
                ["Hitbox Invisible"] = hitboxInvisible,
                ["Team Check"] = teamCheckEnabled,
                ["Headless"] = HeadlessEnabled,
                ["Korblox"] = KorbloxEnabled
            },
            Sliders = {
                ["Tamaño del FOV"] = fovRadius,
                ["Tamaño de Hitbox"] = hitboxSize,
                ["Volumen Kill Sound"] = KillSoundVolume
            },
            Colors = {
                ["Color de Hitbox"] = {R = hitboxColor.R, G = hitboxColor.G, B = hitboxColor.B},
                ["Color del ESP"] = {R = espColor.R, G = espColor.G, B = espColor.B}
            },
            Extras = {
                ["Parte Silent Aim"] = silentAimTargetPart,
                ["Tema"] = SelectedTheme
            }
        }
        if writefile then
            local sEncode, encodedData = pcall(function() return HttpService:JSONEncode(configData) end)
            if sEncode then
                pcall(function() writefile(path, encodedData) end)
                showBottomMessage("Guardado como: " .. finalName)
                refreshConfigs()
                pcall(function() configDropdown:Select(finalName) end)
            else
                showBottomMessage("Error interno al procesar los datos.")
            end
        else
            showBottomMessage("Error: Tu ejecutor no soporta guardar archivos.")
        end
    end
})

Tabs.Guardado:Button({
    Title = "Cargar Configuración",
    Icon = "solar:folder-open-bold",
    Variant = "Primary",
    Callback = function()
        if selectedConfig == "Ninguna" or selectedConfig == "" then
            showBottomMessage("No hay ninguna configuración seleccionada.")
            return
        end
        local path = configFolder .. "/" .. selectedConfig .. ".json"
        if isfile and isfile(path) then
            local success, decoded = pcall(function() return HttpService:JSONDecode(readfile(path)) end)
            if success and type(decoded) == "table" then
                if decoded.Toggles then
                    if decoded.Toggles["Auto Shoot"] ~= nil then autoShootEnabled = decoded.Toggles["Auto Shoot"] secureLoadToggle(UIElements.TogAutoShoot, autoShootEnabled) end
                    if decoded.Toggles["Auto Shoot Agresivo"] ~= nil then autoShootAgresivoEnabled = decoded.Toggles["Auto Shoot Agresivo"] secureLoadToggle(UIElements.TogAutoShootAgr, autoShootAgresivoEnabled) end
                    if decoded.Toggles["Equipar pistola"] ~= nil then equipGunEnabled = decoded.Toggles["Equipar pistola"] secureLoadToggle(UIElements.TogEquipGun, equipGunEnabled) end
                    if decoded.Toggles["Silent Aim (Manual)"] ~= nil then silentAimManualEnabled = decoded.Toggles["Silent Aim (Manual)"] secureLoadToggle(UIElements.TogSilentAimManual, silentAimManualEnabled) end
                    if decoded.Toggles["Silent Aim (FOV)"] ~= nil then silentAimFovEnabled = decoded.Toggles["Silent Aim (FOV)"] secureLoadToggle(UIElements.TogSilentAimFOV, silentAimFovEnabled) end
                    if decoded.Toggles["Mostrar Círculo FOV"] ~= nil then fovVisiblePreference = decoded.Toggles["Mostrar Círculo FOV"] secureLoadToggle(UIElements.TogShowFOV, fovVisiblePreference) end
                    if decoded.Toggles["ESP Jugadores"] ~= nil then espEnabled = decoded.Toggles["ESP Jugadores"] secureLoadToggle(UIElements.TogEsp, espEnabled) end
                    if decoded.Toggles["ESP Glow"] ~= nil then espSettings.Glow = decoded.Toggles["ESP Glow"] secureLoadToggle(UIElements.TogEspGl, espSettings.Glow) end
                    if decoded.Toggles["Kill All"] ~= nil then
                        KillAllEnabled = decoded.Toggles["Kill All"]
                        secureLoadToggle(UIElements.TogKillAll, KillAllEnabled)
                    end
                    if decoded.Toggles["Hitbox Activar"] ~= nil then hitboxEnabled = decoded.Toggles["Hitbox Activar"] end
                    if decoded.Toggles["Hitbox Invisible"] ~= nil then hitboxInvisible = decoded.Toggles["Hitbox Invisible"] end
                    if decoded.Toggles["Team Check"] ~= nil then teamCheckEnabled = decoded.Toggles["Team Check"] end
                    if decoded.Toggles["Headless"] ~= nil then
                        HeadlessEnabled = decoded.Toggles["Headless"]
                        if HeadlessEnabled then setHeadless(true) else setHeadless(false) end
                    end
                    if decoded.Toggles["Korblox"] ~= nil then
                        KorbloxEnabled = decoded.Toggles["Korblox"]
                        if KorbloxEnabled then applyKorblox() else removeKorblox() end
                    end
                end
                if decoded.Sliders then
                    if decoded.Sliders["Tamaño del FOV"] ~= nil then fovRadius = decoded.Sliders["Tamaño del FOV"] secureLoadToggle(UIElements.SliFOVSize, fovRadius) end
                    if decoded.Sliders["Tamaño de Hitbox"] ~= nil then hitboxSize = decoded.Sliders["Tamaño de Hitbox"] end
                    if decoded.Sliders["Volumen Kill Sound"] ~= nil then
                        KillSoundVolume = decoded.Sliders["Volumen Kill Sound"]
                        KillSoundPlayer.Volume = KillSoundVolume
                        ShootSoundPlayer.Volume = KillSoundVolume
                        ReloadSoundPlayer.Volume = KillSoundVolume
                    end
                end
                if decoded.Colors then
                    if decoded.Colors["Color de Hitbox"] then
                        hitboxColor = Color3.new(decoded.Colors["Color de Hitbox"].R, decoded.Colors["Color de Hitbox"].G, decoded.Colors["Color de Hitbox"].B)
                    end
                    if decoded.Colors["Color del ESP"] then
                        local cEsp = Color3.new(decoded.Colors["Color del ESP"].R, decoded.Colors["Color del ESP"].G, decoded.Colors["Color del ESP"].B)
                        espColor = cEsp
                        secureLoadToggle(UIElements.ColEsp, cEsp)
                    end
                end
                if decoded.Extras then
                    if decoded.Extras["Parte Silent Aim"] then
                        silentAimTargetPart = decoded.Extras["Parte Silent Aim"]
                        if UIElements.DropSilentAimPart then pcall(function() UIElements.DropSilentAimPart:Select(silentAimTargetPart) end) end
                    end
                    if decoded.Extras["Tema"] then
                        SelectedTheme = decoded.Extras["Tema"]
                        pcall(function() WindUI:SetTheme(SelectedTheme) end)
                    end
                end
                showBottomMessage("'" .. selectedConfig .. "' cargada con éxito.")
            else
                showBottomMessage("Error al leer el archivo.")
            end
        else
            showBottomMessage("La configuración no existe.")
        end
    end
})

task.spawn(function()
    task.wait(1)
    refreshConfigs()
end)

-- TIPOGRAFIA GLOBAL CARTOON PARA INTRO Y MENU.
-- Aplica Cartoon a titulos, textos, campos y botones de JulyHub.
do
    local titleFont = Enum.Font.GothamSemibold
    local bodyFont = Enum.Font.Gotham
    local buttonFont = Enum.Font.GothamMedium
    local styledGuis = setmetatable({}, { __mode = "k" })

    local function applyTypography(obj)
        if obj:IsA("TextButton") then
            obj.Font = buttonFont
        elseif obj:IsA("TextBox") then
            obj.Font = bodyFont
        elseif obj:IsA("TextLabel") then
            obj.Font = (obj.TextSize >= 16) and titleFont or bodyFont
        end
    end

    local function isJulyHubGui(gui)
        local guiName = tostring(gui.Name):lower()
        if guiName:find("julyhub", 1, true) or guiName:find("windui", 1, true) then return true end
        for _, obj in ipairs(gui:GetDescendants()) do
            if (obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox"))
                and tostring(obj.Text):lower():find("julyhub", 1, true) then
                return true
            end
        end
        return false
    end

    local function styleGui(gui)
        if not gui or not gui:IsA("ScreenGui") or styledGuis[gui] then return end
        styledGuis[gui] = true
        for _, obj in ipairs(gui:GetDescendants()) do applyTypography(obj) end
        gui.DescendantAdded:Connect(function(obj)
            applyTypography(obj)
        end)
    end

    local function scanRoot(root)
        for _, gui in ipairs(root:GetChildren()) do
            if gui:IsA("ScreenGui") and isJulyHubGui(gui) then styleGui(gui) end
        end
        root.ChildAdded:Connect(function(gui)
            if not gui:IsA("ScreenGui") then return end
            task.spawn(function()
                for _ = 1, 60 do
                    if not gui.Parent then return end
                    if isJulyHubGui(gui) then styleGui(gui) return end
                    task.wait(0.2)
                end
            end)
        end)
    end

    pcall(function() scanRoot(game:GetService("CoreGui")) end)
    pcall(function() scanRoot(player:WaitForChild("PlayerGui")) end)
end

-- SONIDO DE INTERFAZ: se reproduce al pulsar cualquier botón/opción de JulyHub.
-- No modifica ni elimina sonidos del inventario, armas o música existente.
do
    local uiClickSound = Instance.new("Sound")
    uiClickSound.Name = "JulyHub_UIClickSound"
    uiClickSound.SoundId = "rbxassetid://136580485249742"
    uiClickSound.Volume = 0.65
    uiClickSound.Looped = false
    uiClickSound.Parent = SoundService

    local hookedButtons = setmetatable({}, { __mode = "k" })
    local function hookUiButton(obj)
        if not (obj:IsA("TextButton") or obj:IsA("ImageButton")) then return end
        if hookedButtons[obj] then return end
        hookedButtons[obj] = true

        -- Quita únicamente un botón/elemento cuyo texto diga "Enviar comentario".
        local labelText = tostring(obj:IsA("TextButton") and obj.Text or obj.Name):lower()
        if labelText:find("comentario", 1, true) then
            obj.Visible = false
            obj.Active = false
            return
        end

        obj.Activated:Connect(function()
            uiClickSound:Stop()
            uiClickSound.TimePosition = 0
            uiClickSound:Play()
        end)
    end

    local function watchUiRoot(root)
        for _, obj in ipairs(root:GetDescendants()) do
            hookUiButton(obj)
        end
        root.DescendantAdded:Connect(function(obj)
            task.defer(hookUiButton, obj)
        end)
    end

    pcall(function() watchUiRoot(game:GetService("CoreGui")) end)
    pcall(function() watchUiRoot(player:WaitForChild("PlayerGui")) end)
end



-- El menu ya fue creado y configurado: retirar el intro en este punto
-- evita que termine antes de que JulyHub este listo para mostrarse.
local introRemaining = 5 - (os.clock() - introStartedAt)
if introRemaining > 0 then
    task.wait(introRemaining)
end
if intro and intro.Parent then
    intro:Destroy()
end


-- ============================================================
-- JULYHUB | ARMAS [VISUALS]
-- Panel visual original cargado bajo demanda desde esta pestaña.
-- No altera las opciones originales de combate ni sus callbacks.
-- ============================================================
local function LaunchJulyHubArmasVisuales()
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local ContentProvider = game:GetService("ContentProvider")
local RunService = game:GetService("RunService")
if not game:IsLoaded() then game.Loaded:Wait() end
local LocalPlayer = Players.LocalPlayer
while not LocalPlayer do
    task.wait()
    LocalPlayer = Players.LocalPlayer
end
local GUI_NAME = "JulyHub_ArmasVisuales"
local LOGO_ID = 14653905878
local BG_ID = 126614954679548
local env = (getgenv and getgenv()) or _G
env.NexvyrCatOverride = env.NexvyrCatOverride or {}
if env.NexvyrToolsVisualCleanup then
    pcall(env.NexvyrToolsVisualCleanup)
end
local conns = {}
local function track(c)
    conns[#conns + 1] = c
    return c
end
local function withTimeout(secs, fn)
    local res, done = nil, false
    task.spawn(function()
        local ok, r = pcall(fn)
        if ok then res = r end
        done = true
    end)
    local t0 = os.clock()
    while not done and os.clock() - t0 < secs do task.wait(0.05) end
    return res
end
-- Carga visual segura: evita PreloadAsync/GetObjects repetidos,
-- que pueden provocar respuestas HTTP 500 en algunos clientes.
local LOGO_THUMB = "rbxthumb://type=Asset&id=" .. LOGO_ID .. "&w=150&h=150"
local BG_THUMB = "rbxthumb://type=Asset&id=" .. BG_ID .. "&w=768&h=432"

local Logo = { image = LOGO_THUMB, ready = true, subs = {} }
function Logo.onReady(fn)
    if type(fn) == "function" then
        task.spawn(fn, Logo.image)
    end
end

local Bg = { image = BG_THUMB, ready = true, subs = {} }
function Bg.onReady(fn)
    if type(fn) == "function" then
        task.spawn(fn, Bg.image)
    end
end
task.wait(0.2)
local function getParent()
    local ok, ui = pcall(function() return gethui and gethui() end)
    if ok and ui then return ui end
    ok, ui = pcall(function() return game:GetService("CoreGui") end)
    if ok and ui then
        local t = Instance.new("Folder")
        local good = pcall(function() t.Parent = ui end)
        t:Destroy()
        if good then return ui end
    end
    return LocalPlayer:WaitForChild("PlayerGui")
end
local parent = getParent()
local old = parent:FindFirstChild(GUI_NAME)
if old then old:Destroy() end
local WHITE = Color3.new(1, 1, 1)
local BLACK = Color3.new(0, 0, 0)
local IC = {
    title = Color3.fromRGB(228, 230, 238),
    titleLow = Color3.fromRGB(168, 172, 190),
    gold = Color3.fromRGB(210, 178, 120),
    goldLight = Color3.fromRGB(240, 214, 160),
    soft = Color3.fromRGB(176, 168, 152),
    btnText = Color3.fromRGB(206, 206, 214),
    btnBg = Color3.fromRGB(10, 10, 14),
    btnBgMain = Color3.fromRGB(64, 56, 44),
    btnLine = Color3.fromRGB(110, 108, 118),
}
local T = {
    text = IC.title,
    sub = IC.soft,
    line = IC.btnLine,
    gold = IC.gold,
    red = Color3.fromRGB(232, 72, 92),
    green = Color3.fromRGB(62, 212, 142),
    warn = Color3.fromRGB(255, 196, 84),
}
local STYLES = {
    main = { bg = IC.btnBgMain, bgT = 0.3, stroke = IC.gold, strokeT = 0.35, text = WHITE },
    dark = { bg = IC.btnBg, bgT = 0.5, stroke = IC.btnLine, strokeT = 0.7, text = IC.btnText },
    danger = { bg = Color3.fromRGB(58, 24, 32), bgT = 0.35, stroke = T.red, strokeT = 0.5, text = Color3.fromRGB(255, 214, 220) },
    green = { bg = Color3.fromRGB(22, 58, 42), bgT = 0.3, stroke = T.green, strokeT = 0.5, text = WHITE },
}
local UI = {}
local touchOnly = UIS.TouchEnabled and not UIS.MouseEnabled
function UI.new(class, props)
    local o = Instance.new(class)
    local p
    for k, v in pairs(props) do
        if k == "Parent" then p = v else o[k] = v end
    end
    if p then o.Parent = p end
    return o
end
local new = UI.new
function UI.corner(o, r)
    return new("UICorner", { Parent = o, CornerRadius = UDim.new(0, r) })
end
local corner = UI.corner
function UI.stroke(o, color, thick, trans)
    return new("UIStroke", {
        Parent = o, Color = color, Thickness = thick or 1,
        Transparency = trans or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    })
end
local stroke = UI.stroke
function UI.grad(o, c1, c2, rot)
    return new("UIGradient", { Parent = o, Color = ColorSequence.new(c1, c2), Rotation = rot or 90 })
end
local grad = UI.grad
function UI.tween(o, info, props)
    local t = TweenService:Create(o, info, props)
    t:Play()
    return t
end
local tween = UI.tween
local gui = new("ScreenGui", {
    Name = GUI_NAME, ResetOnSpawn = false, IgnoreGuiInset = true,
    DisplayOrder = 999, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    Parent = parent,
})
function UI.viewport()
    local s = gui.AbsoluteSize
    if s.X < 10 or s.Y < 10 then s = workspace.CurrentCamera.ViewportSize end
    return s
end
function UI.clampPos(target, x, y)
    local vp = UI.viewport()
    local sz = target.AbsoluteSize
    return math.clamp(x, 0, math.max(0, vp.X - sz.X)), math.clamp(y, 0, math.max(0, vp.Y - sz.Y))
end
local clampPos = UI.clampPos
function UI.draggable(handle, target, onTap, onDown, onUp)
    local dragging, moved, active, startIn, startX, startY = false, false, nil, nil, 0, 0
    track(handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging, moved, active = true, false, input
            startIn = input.Position
            startX, startY = target.Position.X.Offset, target.Position.Y.Offset
            if onDown then onDown() end
            local c
            c = input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    c:Disconnect()
                    local wasDrag = moved
                    dragging = false
                    if onUp then onUp(wasDrag) end
                    if not wasDrag and onTap then onTap() end
                end
            end)
        end
    end))
    track(UIS.InputChanged:Connect(function(input)
        if not dragging then return end
        if input.UserInputType == Enum.UserInputType.MouseMovement or input == active then
            local d = input.Position - startIn
            if not moved and d.Magnitude < 6 then return end
            moved = true
            local x, y = clampPos(target, startX + d.X, startY + d.Y)
            target.Position = UDim2.fromOffset(x, y)
        end
    end))
end
function UI.logo(img, fallback)
    img.ImageTransparency = 1
    if fallback then fallback.Visible = true end
    Logo.onReady(function(image)
        if not image or not img.Parent then return end
        img.Image = image
        tween(img, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { ImageTransparency = 0 })
        if fallback then
            task.delay(0.25, function() fallback.Visible = false end)
        end
    end)
end
function UI.background(host, overlayT)
    local holder = new("Frame", {
        Parent = host, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
        BorderSizePixel = 0, ClipsDescendants = true,
    })
    local img = new("ImageLabel", {
        Parent = holder, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
        ScaleType = Enum.ScaleType.Crop, Image = "", ImageTransparency = 1,
    })
    local sc = new("UIScale", { Parent = img, Scale = 1.12 })
    new("Frame", {
        Parent = host, Size = UDim2.fromScale(1, 1), BackgroundColor3 = BLACK,
        BackgroundTransparency = overlayT, BorderSizePixel = 0,
    })
    local shade = new("Frame", {
        Parent = host, Size = UDim2.fromScale(1, 1), BackgroundColor3 = BLACK,
        BackgroundTransparency = 0, BorderSizePixel = 0,
    })
    new("UIGradient", {
        Parent = shade, Rotation = 90,
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.4),
            NumberSequenceKeypoint.new(0.5, 0.85),
            NumberSequenceKeypoint.new(1, 0.3),
        }),
    })
    Bg.onReady(function(image)
        if not image or not img.Parent then return end
        img.Image = image
        tween(img, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { ImageTransparency = 0 })
    end)
    return sc
end
function UI.icon(kind, parent_, color, size)
    size = size or 16
    local root = new("Frame", {
        Parent = parent_, Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1,
    })
    local inner = new("Frame", {
        Parent = root, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(16, 16), BackgroundTransparency = 1,
    })
    new("UIScale", { Parent = inner, Scale = size / 16 })
    local fills, strokes = {}, {}
    local function bar(cx, cy, w, h, rot)
        local f = new("Frame", {
            Parent = inner, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(cx, cy),
            Size = UDim2.fromOffset(w, h), Rotation = rot or 0, BackgroundColor3 = color, BorderSizePixel = 0,
        })
        corner(f, math.min(w, h) / 2)
        fills[#fills + 1] = f
    end
    local function line(x1, y1, x2, y2, th)
        local dx, dy = x2 - x1, y2 - y1
        local len = math.sqrt(dx * dx + dy * dy)
        bar((x1 + x2) / 2, (y1 + y2) / 2, len, th or 1.8, math.deg(math.atan2(dy, dx)))
    end
    local function box(cx, cy, w, h, r, th)
        local f = new("Frame", {
            Parent = inner, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(cx, cy),
            Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1, BorderSizePixel = 0,
        })
        corner(f, r)
        strokes[#strokes + 1] = new("UIStroke", {
            Parent = f, Color = color, Thickness = th, ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        })
    end
    if kind == "close" then
        line(3.8, 3.8, 12.2, 12.2, 2)
        line(12.2, 3.8, 3.8, 12.2, 2)
    elseif kind == "min" then
        bar(8, 11, 10, 2)
    elseif kind == "plus" then
        bar(8, 8, 11, 2)
        bar(8, 8, 2, 11)
    elseif kind == "search" then
        box(7, 7, 10, 10, 5, 1.6)
        line(10.8, 10.8, 14.2, 14.2, 2)
    elseif kind == "trash" then
        box(8, 2.9, 4.6, 3.2, 1.4, 1.4)
        bar(8, 4.9, 12.5, 1.8)
        box(8, 10.6, 9, 8.6, 2, 1.5)
        bar(6.2, 10.8, 1.3, 4.6)
        bar(9.8, 10.8, 1.3, 4.6)
    end
    local icon = { root = root }
    function icon.set(c)
        for _, f in ipairs(fills) do f.BackgroundColor3 = c end
        for _, s in ipairs(strokes) do s.Color = c end
    end
    return icon
end
function UI.button(o)
    local S = STYLES[o.style or "dark"]
    local b = new("TextButton", {
        Parent = o.parent, Size = o.size, BackgroundColor3 = S.bg, BackgroundTransparency = S.bgT,
        AutoButtonColor = false, Text = "", BorderSizePixel = 0, LayoutOrder = o.order or 0,
    })
    if o.pos then b.Position = o.pos end
    if o.anchor then b.AnchorPoint = o.anchor end
    corner(b, o.radius or 4)
    local st = stroke(b, S.stroke, 1, S.strokeT)
    local sc = new("UIScale", { Parent = b, Scale = 1 })
    local row = new("Frame", { Parent = b, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 })
    new("UIListLayout", {
        Parent = row, FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder,
    })
    local tc = o.textColor or S.text
    local icColor = o.iconColor or tc
    local ic, lbl
    if o.icon then
        ic = UI.icon(o.icon, row, icColor, o.iconSize or 14)
        ic.root.LayoutOrder = 1
    end
    if o.text then
        lbl = new("TextLabel", {
            Parent = row, BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.X,
            Size = UDim2.fromOffset(0, 16), Text = o.text, Font = Enum.Font.GothamMedium,
            TextSize = o.textSize or 12, TextColor3 = tc, LayoutOrder = 2,
        })
    end
    local info = TweenInfo.new(0.15, Enum.EasingStyle.Quad)
    local pinfo = TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local rinfo = TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
    local function paint(mode)
        local bgT, stT, bgC
        if mode == "hover" then
            bgT, stT = math.max(0, S.bgT - 0.18), math.max(0, S.strokeT - 0.3)
            bgC = S.bg:Lerp(S.stroke, 0.18)
        elseif mode == "press" then
            bgT, stT = math.max(0, S.bgT - 0.3), math.max(0, S.strokeT - 0.4)
            bgC = S.bg:Lerp(S.stroke, 0.3)
        else
            bgT, stT, bgC = S.bgT, S.strokeT, S.bg
        end
        tween(b, info, { BackgroundTransparency = bgT, BackgroundColor3 = bgC })
        tween(st, info, { Transparency = stT })
    end
    b.MouseEnter:Connect(function()
        if touchOnly then return end
        paint("hover")
        if ic and o.iconHover then ic.set(o.iconHover) end
    end)
    b.MouseLeave:Connect(function()
        paint("idle")
        tween(sc, rinfo, { Scale = 1 })
        if ic and o.iconHover then ic.set(icColor) end
    end)
    b.MouseButton1Down:Connect(function()
        paint("press")
        tween(sc, pinfo, { Scale = 0.95 })
        if ic and o.iconHover then ic.set(o.iconHover) end
    end)
    b.MouseButton1Up:Connect(function()
        tween(sc, rinfo, { Scale = 1 })
        if touchOnly then
            paint("idle")
            if ic and o.iconHover then ic.set(icColor) end
        else
            paint("hover")
        end
    end)
    local h = { btn = b, label = lbl, icon = ic, stroke = st }
    function h.setStyle(name)
        S = STYLES[name] or S
        local c = o.textColor or S.text
        if lbl then lbl.TextColor3 = c end
        if ic and not o.iconColor then ic.set(c) end
        tween(st, info, { Color = S.stroke })
        paint("idle")
    end
    return h
end
local makeButton = UI.button
function UI.winButton(parent_, kind, xOff, accent)
    local b = new("TextButton", {
        Parent = parent_, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, xOff, 0.5, 0),
        Size = UDim2.fromOffset(28, 28), BackgroundColor3 = IC.btnBg, BackgroundTransparency = 0.45,
        AutoButtonColor = false, Text = "", BorderSizePixel = 0,
    })
    corner(b, 4)
    local st = stroke(b, IC.btnLine, 1, 0.65)
    local sc = new("UIScale", { Parent = b, Scale = 1 })
    local ic = UI.icon(kind, b, IC.soft, 14)
    ic.root.AnchorPoint = Vector2.new(0.5, 0.5)
    ic.root.Position = UDim2.fromScale(0.5, 0.5)
    local info = TweenInfo.new(0.14, Enum.EasingStyle.Quad)
    local pinfo = TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local rinfo = TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
    local function state(bgColor, bgT, strokeColor, strokeT, iconColor)
        tween(b, info, { BackgroundColor3 = bgColor, BackgroundTransparency = bgT })
        tween(st, info, { Color = strokeColor, Transparency = strokeT })
        ic.set(iconColor)
    end
    local function idle() state(IC.btnBg, 0.45, IC.btnLine, 0.65, IC.soft) end
    local function over() state(accent:Lerp(BLACK, 0.7), 0.15, accent, 0.2, WHITE) end
    b.MouseEnter:Connect(function()
        if touchOnly then return end
        over()
        if kind == "close" then
            tween(ic.root, rinfo, { Rotation = 90 })
        end
    end)
    b.MouseLeave:Connect(function()
        idle()
        tween(sc, rinfo, { Scale = 1 })
        tween(ic.root, rinfo, { Rotation = 0 })
    end)
    b.MouseButton1Down:Connect(function()
        over()
        tween(sc, pinfo, { Scale = 0.88 })
    end)
    b.MouseButton1Up:Connect(function()
        tween(sc, rinfo, { Scale = 1 })
        if touchOnly then
            idle()
        else
            over()
        end
    end)
    return b
end
function UI.modal(host)
    local overlay = new("Frame", {
        Parent = host, Size = UDim2.fromScale(1, 1), BackgroundColor3 = BLACK,
        BackgroundTransparency = 1, BorderSizePixel = 0, Active = true, Visible = false, ZIndex = 100,
    })
    local box = new("Frame", {
        Parent = overlay, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(300, 142), BackgroundColor3 = IC.btnBg, BackgroundTransparency = 0.08,
        BorderSizePixel = 0, ZIndex = 101,
    })
    corner(box, 6)
    local boxStroke = stroke(box, WHITE, 1.2, 0.2)
    grad(boxStroke, IC.gold, IC.btnLine, 60)
    local scale = new("UIScale", { Parent = box, Scale = 0.9 })
    local title = new("TextLabel", {
        Parent = box, Position = UDim2.fromOffset(14, 12), Size = UDim2.new(1, -28, 0, 26),
        BackgroundTransparency = 1, Text = "", Font = Enum.Font.Garamond,
        TextSize = 22, TextColor3 = IC.title, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 102,
    })
    local text = new("TextLabel", {
        Parent = box, Position = UDim2.fromOffset(14, 42), Size = UDim2.new(1, -28, 0, 34),
        BackgroundTransparency = 1, Text = "", Font = Enum.Font.Gotham, TextSize = 12,
        TextColor3 = IC.soft, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 102,
    })
    local left = makeButton({
        parent = box, text = "Volver", size = UDim2.fromOffset(129, 34),
        pos = UDim2.fromOffset(14, 94), style = "dark", textSize = 13,
    })
    local right = makeButton({
        parent = box, text = "Aceptar", size = UDim2.fromOffset(129, 34),
        pos = UDim2.fromOffset(157, 94), style = "danger", textSize = 13,
    })
    for _, d in ipairs(box:GetDescendants()) do
        if d:IsA("GuiObject") and d.ZIndex < 102 then d.ZIndex = 102 end
    end
    local m = {}
    local cbLeft, cbRight
    local showToken = 0
    function m.show(o)
        showToken = showToken + 1
        title.Text = o.title or ""
        text.Text = o.text or ""
        left.label.Text = o.leftText or "Volver"
        right.label.Text = o.rightText or "Aceptar"
        left.setStyle(o.leftStyle or "dark")
        right.setStyle(o.rightStyle or "danger")
        cbLeft, cbRight = o.onLeft, o.onRight
        overlay.Visible = true
        tween(overlay, TweenInfo.new(0.2), { BackgroundTransparency = 0.45 })
        scale.Scale = 0.9
        tween(scale, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
    end
    function m.hide()
        showToken = showToken + 1
        local my = showToken
        tween(scale, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0.9 })
        local t = tween(overlay, TweenInfo.new(0.18), { BackgroundTransparency = 1 })
        t.Completed:Connect(function()
            if showToken == my then overlay.Visible = false end
        end)
    end
    left.btn.MouseButton1Click:Connect(function()
        m.hide()
        if cbLeft then cbLeft() end
    end)
    right.btn.MouseButton1Click:Connect(function()
        m.hide()
        if cbRight then cbRight() end
    end)
    return m
end
local W, H = 540, 330
local vp0 = UI.viewport()
local BASE = math.min(1, (vp0.Y - 24) / H, (vp0.X - 24) / W)
local Root = new("Frame", {
    Parent = gui, BackgroundTransparency = 1, Active = true,
    Size = UDim2.fromOffset(W * BASE, H * BASE),
    Position = UDim2.fromOffset(math.floor((vp0.X - W * BASE) / 2), math.floor((vp0.Y - H * BASE) / 2)),
    Visible = false,
})
local Window = new("CanvasGroup", {
    Parent = Root, AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(W, H),
    BackgroundColor3 = BLACK, BackgroundTransparency = 0, BorderSizePixel = 0,
    Active = true, GroupTransparency = 1,
})
corner(Window, 8)
local winStroke = stroke(Window, WHITE, 1.2, 0.2)
grad(winStroke, IC.gold, IC.btnLine, 60)
local winScale = new("UIScale", { Parent = Window, Scale = BASE * 0.6 })
-- Se conserva el fondo negro liso de Nexvyr; no se carga el fondo de JulyHub.
local TopBar = new("Frame", {
    Parent = Window, Size = UDim2.new(1, 0, 0, 42), BackgroundTransparency = 1,
})
local headLine = new("Frame", {
    Parent = Window, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 42),
    Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = IC.gold, BorderSizePixel = 0,
})
new("UIGradient", {
    Parent = headLine,
    Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.5, 0.3),
        NumberSequenceKeypoint.new(1, 1),
    }),
})
local dragArea = new("Frame", {
    Parent = TopBar, Size = UDim2.new(1, -86, 1, 0), BackgroundTransparency = 1, Active = true,
})
local logo = new("Frame", {
    Parent = TopBar, Position = UDim2.fromOffset(12, 8), Size = UDim2.fromOffset(26, 26),
    BackgroundTransparency = 1, BorderSizePixel = 0, ClipsDescendants = true,
})
corner(logo, 8)
local logoImg = new("ImageLabel", {
    Parent = logo, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
    ScaleType = Enum.ScaleType.Crop, Image = "", BorderSizePixel = 0, ImageTransparency = 1,
})
corner(logoImg, 8)
UI.logo(logoImg)
local titleMain = new("TextLabel", {
    Parent = TopBar, Position = UDim2.fromOffset(48, 3), Size = UDim2.fromOffset(330, 24),
    BackgroundTransparency = 1, Text = "JULYHUB | ARMAS VISUALES", Font = Enum.Font.Garamond,
    TextSize = 22, TextColor3 = WHITE, TextXAlignment = Enum.TextXAlignment.Left,
    TextStrokeTransparency = 0.88, TextStrokeColor3 = BLACK,
})
grad(titleMain, IC.title, IC.titleLow, 90)
new("TextLabel", {
    Parent = TopBar, Position = UDim2.fromOffset(48, 25), Size = UDim2.fromOffset(330, 14),
    BackgroundTransparency = 1, Text = "By 7.dui", Font = Enum.Font.Garamond,
    TextSize = 15, TextColor3 = IC.soft, TextXAlignment = Enum.TextXAlignment.Left,
})
local btnMin = UI.winButton(TopBar, "min", -44, IC.gold)
local btnClose = UI.winButton(TopBar, "close", -10, T.red)
UI.draggable(dragArea, Root)
local Left = new("Frame", {
    Parent = Window, Position = UDim2.fromOffset(10, 52), Size = UDim2.fromOffset(190, 268),
    BackgroundColor3 = IC.btnBg, BackgroundTransparency = 0.4, BorderSizePixel = 0,
})
corner(Left, 6)
stroke(Left, IC.btnLine, 1, 0.65)
local previewHolder = new("Frame", {
    Parent = Left, Position = UDim2.fromOffset(10, 10), Size = UDim2.fromOffset(170, 170),
    BackgroundColor3 = IC.btnBg, BackgroundTransparency = 0.35, BorderSizePixel = 0, ClipsDescendants = true,
})
corner(previewHolder, 6)
local prevStroke = stroke(previewHolder, WHITE, 1, 0.3)
grad(prevStroke, IC.gold, IC.btnLine, 45)
local previewContent = new("Frame", {
    Parent = previewHolder, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
})
local previewHint = new("TextLabel", {
    Parent = previewHolder, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
    Text = "Sin seleccion", Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = IC.soft,
})
local nameLabel = new("TextLabel", {
    Parent = Left, Position = UDim2.fromOffset(10, 188), Size = UDim2.fromOffset(170, 20),
    BackgroundTransparency = 1, Text = "-", Font = Enum.Font.GothamBold, TextSize = 14,
    TextColor3 = IC.title, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
})
local idChip = new("Frame", {
    Parent = Left, Position = UDim2.fromOffset(10, 210), Size = UDim2.fromOffset(0, 16),
    AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = IC.btnBgMain, BackgroundTransparency = 0.45,
    BorderSizePixel = 0,
})
corner(idChip, 4)
new("UIPadding", { Parent = idChip, PaddingLeft = UDim.new(0, 7), PaddingRight = UDim.new(0, 7) })
local idLabel = new("TextLabel", {
    Parent = idChip, Size = UDim2.fromOffset(0, 16), AutomaticSize = Enum.AutomaticSize.X,
    BackgroundTransparency = 1, Text = "-", Font = Enum.Font.GothamMedium, TextSize = 10,
    TextColor3 = IC.gold,
})
local btnMove = makeButton({
    parent = Left, text = "> Pistolas", size = UDim2.fromOffset(78, 18),
    pos = UDim2.fromOffset(102, 209), style = "dark", textSize = 10,
})
btnMove.btn.Visible = false
local statusDot = new("Frame", {
    Parent = Left, Position = UDim2.fromOffset(12, 238), Size = UDim2.fromOffset(6, 6),
    BackgroundColor3 = IC.soft, BorderSizePixel = 0,
})
corner(statusDot, 3)
local statusLabel = new("TextLabel", {
    Parent = Left, Position = UDim2.fromOffset(24, 232), Size = UDim2.fromOffset(156, 24),
    BackgroundTransparency = 1, Text = "Iniciando...", Font = Enum.Font.Gotham,
    TextSize = 11, TextColor3 = IC.soft, TextWrapped = true, TextTruncate = Enum.TextTruncate.AtEnd,
    TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
})
local progressTrack = new("Frame", {
    Parent = Left, Position = UDim2.fromOffset(10, 260), Size = UDim2.fromOffset(170, 3),
    BackgroundColor3 = IC.btnBg, BackgroundTransparency = 0.3, BorderSizePixel = 0, ClipsDescendants = true,
})
corner(progressTrack, 2)
local progressFill = new("Frame", {
    Parent = progressTrack, Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = WHITE, BorderSizePixel = 0,
})
corner(progressFill, 2)
grad(progressFill, IC.gold, IC.goldLight, 0)
local function setStatus(text, color)
    statusLabel.Text = text
    statusLabel.TextColor3 = color or IC.soft
    statusDot.BackgroundColor3 = color or IC.soft
end
local function setProgress(p)
    tween(progressFill, TweenInfo.new(0.25, Enum.EasingStyle.Quad), {
        Size = UDim2.new(math.clamp(p, 0, 1), 0, 1, 0),
    })
end
local Right = new("Frame", {
    Parent = Window, Position = UDim2.fromOffset(210, 52), Size = UDim2.fromOffset(320, 268),
    BackgroundTransparency = 1,
})
local inputBox = new("Frame", {
    Parent = Right, Size = UDim2.fromOffset(240, 36), BackgroundColor3 = IC.btnBg,
    BackgroundTransparency = 0.4, BorderSizePixel = 0,
})
corner(inputBox, 4)
local inputStroke = stroke(inputBox, IC.btnLine, 1, 0.55)
local searchIcon = UI.icon("search", inputBox, IC.soft, 15)
searchIcon.root.Position = UDim2.fromOffset(10, 10)
local input = new("TextBox", {
    Parent = inputBox, Position = UDim2.fromOffset(32, 0), Size = UDim2.new(1, -42, 1, 0),
    BackgroundTransparency = 1, BorderSizePixel = 0, Text = "", PlaceholderText = "Buscar cuchillo",
    PlaceholderColor3 = IC.soft, TextColor3 = IC.title, Font = Enum.Font.GothamMedium,
    TextSize = 13, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left,
    ClipsDescendants = true,
})
input.Focused:Connect(function()
    tween(inputStroke, TweenInfo.new(0.15), { Color = IC.gold, Transparency = 0.2 })
    searchIcon.set(IC.gold)
end)
input.FocusLost:Connect(function()
    tween(inputStroke, TweenInfo.new(0.15), { Color = IC.btnLine, Transparency = 0.55 })
    searchIcon.set(IC.soft)
end)
local btnSearch = makeButton({
    parent = Right, text = "Buscar", size = UDim2.fromOffset(74, 36),
    pos = UDim2.fromOffset(246, 0), style = "main", textSize = 12,
})
local btnApply = makeButton({
    parent = Right, text = "Aplicar cuchillo", icon = "plus", size = UDim2.fromOffset(156, 34),
    pos = UDim2.fromOffset(0, 44), style = "main",
})
local btnRemove = makeButton({
    parent = Right, text = "Borrar cuchillo", icon = "trash", size = UDim2.fromOffset(156, 34),
    pos = UDim2.fromOffset(164, 44), style = "danger",
})
local tabBar = new("Frame", {
    Parent = Right, Position = UDim2.fromOffset(0, 86), Size = UDim2.fromOffset(220, 30),
    BackgroundColor3 = IC.btnBg, BackgroundTransparency = 0.4, BorderSizePixel = 0,
})
corner(tabBar, 4)
stroke(tabBar, IC.btnLine, 1, 0.65)
local tabStrokes = {}
local function makeTab(text, x, key)
    local t = new("TextButton", {
        Parent = tabBar, Position = UDim2.fromOffset(x, 3), Size = UDim2.fromOffset(70, 24),
        BackgroundColor3 = IC.btnBgMain, BackgroundTransparency = 1, AutoButtonColor = false,
        Text = text, Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = IC.soft, BorderSizePixel = 0,
    })
    corner(t, 3)
    tabStrokes[key] = stroke(t, IC.gold, 1, 1)
    return t
end
local tabButtons = {
    knives = makeTab("Cuchillos", 3, "knives"),
    guns = makeTab("Pistolas", 75, "guns"),
    effects = makeTab("Efectos", 147, "effects"),
}
local countLabel = new("TextLabel", {
    Parent = Right, Position = UDim2.fromOffset(226, 86), Size = UDim2.fromOffset(94, 30),
    BackgroundTransparency = 1, Text = "", Font = Enum.Font.GothamMedium, TextSize = 11,
    TextColor3 = IC.soft, TextXAlignment = Enum.TextXAlignment.Right,
})
local listFrame = new("ScrollingFrame", {
    Parent = Right, Position = UDim2.fromOffset(0, 124), Size = UDim2.fromOffset(320, 144),
    BackgroundColor3 = IC.btnBg, BackgroundTransparency = 0.4, BorderSizePixel = 0, ScrollBarThickness = 3,
    ScrollBarImageColor3 = IC.gold, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollingDirection = Enum.ScrollingDirection.Y, ClipsDescendants = true,
})
corner(listFrame, 6)
stroke(listFrame, IC.btnLine, 1, 0.65)
new("UIPadding", {
    Parent = listFrame, PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6),
    PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6),
})
new("UIGridLayout", {
    Parent = listFrame, CellSize = UDim2.fromOffset(94, 98), CellPadding = UDim2.fromOffset(6, 6),
    SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center,
})
local emptyLabel = new("TextLabel", {
    Parent = Right, Position = UDim2.fromOffset(0, 124), Size = UDim2.fromOffset(320, 144),
    BackgroundTransparency = 1, Text = "", Font = Enum.Font.GothamMedium, TextSize = 12,
    TextColor3 = IC.soft, Visible = false, ZIndex = 5,
})
local Modal = UI.modal(Window)
local PAGE = 18
local Data = { knives = {}, guns = {}, effects = {} }
local Scan = { running = false, done = false }
local Selected = { knives = nil, guns = nil, effects = nil }
local activeTab = "knives"
local busy = false
local Spin = { cam = nil, center = Vector3.zero, dist = 10, ang = 0 }
local paintCards
local TAB_INFO = {
    knives = {
        apply = "Aplicar cuchillo", remove = "Borrar cuchillo", ph = "Buscar cuchillo",
        plural = " cuchillos", empty = "No se encontraron cuchillos.", cat = "melee",
    },
    guns = {
        apply = "Aplicar pistola", remove = "Borrar pistola", ph = "Buscar pistola",
        plural = " pistolas", empty = "No se encontraron pistolas.", cat = "gun",
    },
    effects = {
        apply = "Aplicar efecto", remove = "Borrar efecto", ph = "Buscar kill effect",
        plural = " kill effects", empty = "No se encontraron kill effects.",
    },
}

local M = (function()
    local M = {}
    local wIndex = {}
    local guiMap, guiCat, iconMap = {}, {}, {}
    local assetIndex
    local function norm(s)
        s = tostring(s):gsub("(%l)(%u)", "%1 %2")
        s = s:gsub("[_%-%.]+", " ")
        return s:lower()
    end
    local function squash(s)
        local r = tostring(s):lower():gsub("[^%w]", "")
        return r
    end
    local function hasAny(n, list)
        for _, k in ipairs(list) do
            if n:find(k, 1, true) then return true end
        end
        return false
    end
    local function hasWordKW(n, list)
        local p = " " .. n .. " "
        for _, k in ipairs(list) do
            if p:find("[^%w]" .. k .. "s?[^%w]") then return true end
        end
        return false
    end
    local function hasWord(n, list)
        for _, b in ipairs(list) do
            if n:find("%f[%a]" .. b .. "%f[%A]") then return true end
        end
        return false
    end
    local function hasNameWord(n, list)
        for _, k in ipairs(list) do
            if n:find("%f[%a]" .. k .. "%f[%A]") then return true end
        end
        return false
    end
    local PRIORITY = { "hipotermia", "hypothermia", "hipothermia", "hypotermia" }
    local ALIAS = { hipotermia = "hypothermia", hypothermia = "hipotermia" }
    local function isPriority(name)
        local n = squash(name)
        for _, k in ipairs(PRIORITY) do
            if n:find(k, 1, true) then return true end
        end
        return false
    end
    local function nameKeys(name)
        local k = squash(name)
        local list = { k }
        for a, b in pairs(ALIAS) do
            if k:find(a, 1, true) then
                list[#list + 1] = (k:gsub(a, b))
            end
        end
        return list
    end
    local BLADE_SUB = {
        "blade", "knife", "knives", "cuchillo", "dagger", "daga", "sword", "espada", "katana",
        "sabre", "saber", "machete", "scythe", "kunai", "karambit",
        "cleaver", "stiletto", "rapier", "scimitar", "cutlass", "kukri", "wakizashi",
        "nodachi", "bayonet", "bayoneta", "navaja",
    }
    local BLADE_WORD = { "axe", "tanto", "shank", "pico", "katar", "machette", "hatchet", "hacha" }
    local GUN_SUB = {
        "pistol", "pistola", "handgun", "revolver", "rifle", "shotgun", "escopeta", "sniper",
        "francotirador", "blaster", "launcher", "lanzador", "bazooka", "minigun", "firearm",
        "carbine", "carabina", "musket", "mosquete", "flintlock", "derringer", "uzi", "glock",
        "deagle", "desert eagle", "thompson", "winchester", "remington", "barrett", "machinegun",
        "arma de fuego",
    }
    local GUN_WORD = {
        "gun", "smg", "ak47", "ak 47", "m4", "m16", "ar15", "ar 15", "rpg", "mg42",
        "mac10", "mac 10", "mp5", "p90", "aug", "famas", "galil", "tommy", "bren", "sten",
        "welrod", "luger", "colt", "awp", "scar", "vector",
    }
    local GUN_HINT = { "muzzle", "ammo", "reload", "bullet", "shoot", "recoil", "magazine", "fire rate", "firerate", "barrel" }
    local MELEE_HINT = { "slash", "stab", "swing", "lunge", "backstab", "throw" }
    local function catOfName(name)
        local n = norm(name)
        if hasNameWord(n, BLADE_SUB) or hasWordKW(n, BLADE_WORD) then return "melee" end
        if hasNameWord(n, GUN_SUB) or hasWordKW(n, GUN_WORD) then return "gun" end
        return nil
    end
    local function catOfContent(inst)
        local gun, mel, count = 0, 0, 0
        for _, d in ipairs(inst:GetDescendants()) do
            count = count + 1
            if count > 200 then break end
            local n = norm(d.Name)
            if hasAny(n, GUN_HINT) then gun = gun + 1 end
            if hasAny(n, MELEE_HINT) then mel = mel + 1 end
        end
        for k in pairs(inst:GetAttributes()) do
            local n = norm(k)
            if hasAny(n, GUN_HINT) then gun = gun + 1 end
            if hasAny(n, MELEE_HINT) then mel = mel + 1 end
        end
        if gun > mel and gun > 0 then return "gun" end
        if mel > gun and mel > 0 then return "melee" end
        return nil
    end
    local function stopWalk(p)
        if p == game or p == workspace then return true end
        if p:IsA("Backpack") or p:IsA("Player") then return true end
        if p:IsA("Model") and p:FindFirstChildOfClass("Humanoid") then return true end
        return false
    end
    local function classifyWeapon(inst)
        local c = catOfName(inst.Name)
        if c then return c end
        local p, depth = inst.Parent, 0
        while p and depth < 6 and not stopWalk(p) do
            c = catOfName(p.Name)
            if c then return c end
            p = p.Parent
            depth = depth + 1
        end
        return nil
    end
    local function partsOf(inst)
        local list = {}
        if inst:IsA("BasePart") then list[1] = inst end
        for _, d in ipairs(inst:GetDescendants()) do
            if d:IsA("BasePart") then list[#list + 1] = d end
        end
        return list
    end
    local function boundsIn(parts, ref)
        local inv = ref:Inverse()
        local mn, mx
        local cx, cy, cz, tw = 0, 0, 0, 0
        for _, p in ipairs(parts) do
            local cf = inv * p.CFrame
            local s = p.Size / 2
            for ix = -1, 1, 2 do
                for iy = -1, 1, 2 do
                    for iz = -1, 1, 2 do
                        local v = cf:PointToWorldSpace(Vector3.new(s.X * ix, s.Y * iy, s.Z * iz))
                        if not mn then
                            mn, mx = v, v
                        else
                            mn = Vector3.new(math.min(mn.X, v.X), math.min(mn.Y, v.Y), math.min(mn.Z, v.Z))
                            mx = Vector3.new(math.max(mx.X, v.X), math.max(mx.Y, v.Y), math.max(mx.Z, v.Z))
                        end
                    end
                end
            end
            local vol = p.Size.X * p.Size.Y * p.Size.Z
            local pos = cf.Position
            cx = cx + pos.X * vol
            cy = cy + pos.Y * vol
            cz = cz + pos.Z * vol
            tw = tw + vol
        end
        if not mn then return Vector3.zero, Vector3.new(1, 1, 1), Vector3.zero end
        local center = (mn + mx) / 2
        local cen = center
        if tw > 0 then cen = Vector3.new(cx / tw, cy / tw, cz / tw) end
        return center, mx - mn, cen
    end
    local function refPartOf(parts)
        local ref = parts[1]
        for _, p in ipairs(parts) do
            if p.Name == "Handle" then
                ref = p
                break
            end
        end
        return ref
    end
    local NON_WEAPON_KIDS = {
        "Humanoid", "ClickDetector", "ProximityPrompt", "Seat", "VehicleSeat",
    }
    local function looksLikeProp(inst)
        for _, c in ipairs(NON_WEAPON_KIDS) do
            if inst:FindFirstChild(c, true) then return true end
        end
        return false
    end
    local function hasWeaponShape(inst)
        if inst:IsA("Tool") then return true end
        if inst:FindFirstChild("Handle") then return true end
        local hasMesh = inst:IsA("MeshPart")
        if not hasMesh then
            for _, d in ipairs(inst:GetDescendants()) do
                if d:IsA("MeshPart") or d:IsA("SpecialMesh") then
                    hasMesh = true
                    break
                end
            end
        end
        if not hasMesh then return false end
        for _, d in ipairs(inst:GetDescendants()) do
            if d:IsA("Attachment") then return true end
        end
        return false
    end
    local function shapeCat(inst)
        if not hasWeaponShape(inst) then return nil end
        local parts = partsOf(inst)
        if #parts == 0 then return nil end
        local _, s = boundsIn(parts, refPartOf(parts).CFrame)
        local a = { s.X, s.Y, s.Z }
        table.sort(a, function(x, y) return x > y end)
        if a[1] <= 0 then return nil end
        if a[2] / a[1] >= 0.45 then return "gun" end
        return "melee"
    end
    local function sizeOk(inst)
        local parts = partsOf(inst)
        if #parts == 0 then return false end
        local _, s = boundsIn(parts, refPartOf(parts).CFrame)
        local a = { s.X, s.Y, s.Z }
        table.sort(a, function(x, y) return x > y end)
        local long, mid = a[1], a[2]
        if long < 0.8 or long > 10 then return false end
        if long <= 0 then return false end
        return (mid / long) <= 0.7
    end
    local function meshSig(inst)
        local ids = {}
        local function add(d)
            if d:IsA("MeshPart") then
                if d.MeshId ~= "" then ids[#ids + 1] = d.MeshId .. d.TextureID end
            elseif d:IsA("SpecialMesh") then
                if d.MeshId ~= "" then ids[#ids + 1] = d.MeshId .. d.TextureId end
            end
        end
        add(inst)
        local n = 0
        for _, d in ipairs(inst:GetDescendants()) do
            add(d)
            n = n + 1
            if n > 80 then break end
        end
        if #ids == 0 then return "" end
        table.sort(ids)
        return table.concat(ids, "|", 1, math.min(#ids, 5))
    end
    local function catOfTool(t)
        local ov = env.NexvyrCatOverride
        local o = ov and ov[t.Name:lower()]
        if o then return o end
        local c = classifyWeapon(t)
        if c then return c end
        c = catOfContent(t)
        if c then return c end
        return shapeCat(t)
    end
    local FX_CLASSES = {
        "ParticleEmitter", "Beam", "Trail", "Fire", "Smoke", "Sparkles", "Explosion",
        "PointLight", "SpotLight", "SurfaceLight", "Highlight",
    }
    local KILL_BAD = {
        "feed", "streak", "count", "counter", "brick", "zone", "trap", "gui", "hud", "board",
        "announcer", "notification", "message", "script", "remote",
        "sound", "sounds", "sfx", "music", "audio", "ambient", "voice", "song", "track",
    }
    local KILL_NAMES = {
        "kill", "elimination", "eliminat", "finisher", "finish", "execution", "execut",
        "slay", "fatal", "death", "dead", "dying", "takedown", "takedowns",
        "assassin", "wraith", "killer", "killers",
    }
    local KILL_FX_TERMS = { "effect", "efecto", "fx", "vfx", "animation", "anim", "sound", "particle" }
    local EFFECT_TERMS = {
        "effect", "efecto", "fx", "vfx", "slash", "impact", "hit", "trail", "beam",
        "particle", "aura", "glow", "spark", "explosion", "burst", "impacto", "golpe",
        "kill", "death", "finisher", "execution", "slay", "fatal", "takedown",
    }
    local SOUND_BAD = {
        "sound", "sounds", "sfx", "music", "audio", "ambient", "loop", "voice",
        "song", "track", "noise", "snd",
    }
    local function isFx(i)
        for _, c in ipairs(FX_CLASSES) do
            if i:IsA(c) then return true end
        end
        return false
    end
    local function hasFxDeep(inst)
        if isFx(inst) then return true end
        for _, d in inst:GetDescendants() do
            if isFx(d) then return true end
        end
        return false
    end
    local function skipCommon(inst)
        if inst:GetAttribute("NxTV") then return true end
        if inst:IsA("LuaSourceContainer") or inst:IsA("GuiBase") or inst:IsA("LayerCollector") then return true end
        if inst:IsA("Terrain") or inst:IsA("Camera") or inst:IsA("Humanoid") then return true end
        if inst:IsA("RemoteEvent") or inst:IsA("RemoteFunction") or inst:IsA("BindableEvent") or inst:IsA("BindableFunction") then
            return true
        end
        if inst:IsA("Model") and Players:GetPlayerFromCharacter(inst) then return true end
        return false
    end
    local function skipFx(inst)
        if skipCommon(inst) then return true end
        if inst:IsA("Tool") or inst:IsA("Accessory") or inst:IsA("Accoutrement") then return true end
        if inst:IsA("Model") and inst:FindFirstChildOfClass("Humanoid") then return true end
        return false
    end
    local SKIP_CLASS = {
        CoreGui = true, CorePackages = true, RobloxPluginGuiService = true, PluginGuiService = true,
        NetworkClient = true, Players = true, Stats = true, TestService = true, LogService = true,
    }
    local function scanRoots()
        local list = {}
        for _, s in ipairs(game:GetChildren()) do
            if not SKIP_CLASS[s.ClassName] then list[#list + 1] = s end
        end
        for _, c in ipairs(LocalPlayer:GetChildren()) do
            if c.Name ~= "PlayerGui" and c.Name ~= "PlayerScripts" and c.Name ~= "Backpack" then
                list[#list + 1] = c
            end
        end
        return list
    end
    local function allInstances()
        local list = {}
        for _, root in ipairs(scanRoots()) do
            list[#list + 1] = root
            local ok, d = pcall(function() return root:GetDescendants() end)
            if ok then
                for _, x in ipairs(d) do list[#list + 1] = x end
            end
            task.wait()
        end
        return list
    end
    local function stripJunk(root)
        for _, d in ipairs(root:GetDescendants()) do
            if d:IsA("LuaSourceContainer") then
                pcall(function() d:Destroy() end)
            end
        end
    end
    local function collectAnims(inst)
        local specs = {}
        local function add(a)
            if a.AnimationId ~= "" then
                specs[#specs + 1] = { id = a.AnimationId, name = a.Name }
            end
        end
        if inst:IsA("Animation") then add(inst) end
        for _, d in ipairs(inst:GetDescendants()) do
            if d:IsA("Animation") then add(d) end
        end
        return specs
    end
    local function existsInGame(inst)
        if not inst then return false end
        local ok, r = pcall(function() return inst:IsDescendantOf(game) end)
        return ok and r
    end
    local function killContent(i)
        if isFx(i) or i:IsA("Sound") or i:IsA("Animation") or i:IsA("Attachment") or i:IsA("BasePart") then
            return true
        end
        for _, d in ipairs(i:GetDescendants()) do
            if isFx(d) or d:IsA("Sound") or d:IsA("Animation") or d:IsA("Attachment") or d:IsA("BasePart") then
                return true
            end
        end
        return false
    end
    local function fxInfo(inst)
        local list = {}
        if isFx(inst) then list[#list + 1] = inst end
        for _, d in ipairs(inst:GetDescendants()) do
            if isFx(d) then list[#list + 1] = d end
        end
        local tex, col, col2
        for _, d in ipairs(list) do
            if d:IsA("ParticleEmitter") or d:IsA("Beam") or d:IsA("Trail") then
                if not tex then
                    local ok, t = pcall(function() return d.Texture end)
                    if ok and t and t ~= "" then tex = t end
                end
                if not col then
                    local okc, ks = pcall(function() return d.Color.Keypoints end)
                    if okc and ks and #ks > 0 then
                        col, col2 = ks[1].Value, ks[#ks].Value
                    end
                end
            elseif not col and (d:IsA("PointLight") or d:IsA("SpotLight") or d:IsA("SurfaceLight")) then
                col = d.Color
            end
        end
        return tex, col, col2 or col, #list
    end
    local function addEffect(inst, out, seen, nameOverride, lib)
        if not inst or not inst.Parent then return end
        if inst:IsA("Tool") or inst:IsA("Sound") or inst:IsA("Animation") then return end
        if not hasFxDeep(inst) then return end
        local name = nameOverride or inst.Name
        local key = name:lower()
        if key == "" or seen[key] then return end
        local n2 = norm(name)
        if (hasNameWord(n2, BLADE_SUB) or hasNameWord(n2, GUN_SUB)) and not hasAny(n2, EFFECT_TERMS) then
            return
        end
        if hasWord(n2, SOUND_BAD) then return end
        seen[key] = true
        local tex, col, col2, n = fxInfo(inst)
        out[#out + 1] = {
            tab = "effects", name = name, lname = key, inst = inst, tex = tex, col = col, col2 = col2,
            fxCount = n, priority = isPriority(name), lib = lib or false, imgs = {},
        }
    end
    local function findAssetByName(name)
        if not assetIndex then
            assetIndex = {}
            local counter = 0
            for _, root in ipairs(scanRoots()) do
                if root ~= workspace then
                    for _, d in ipairs(root:GetDescendants()) do
                        counter = counter + 1
                        if counter % 800 == 0 then task.wait() end
                        if (d:IsA("Folder") or d:IsA("Model") or d:IsA("BasePart") or d:IsA("Attachment")
                            or d:IsA("Configuration")) and not skipFx(d) and d.Name ~= "" then
                            local k = squash(d.Name)
                            if k ~= "" and not assetIndex[k] and killContent(d) then assetIndex[k] = d end
                        end
                    end
                end
            end
        end
        for _, k in ipairs(nameKeys(name)) do
            if assetIndex[k] then return assetIndex[k] end
        end
        return nil
    end
    local KILL_CFG = {
        match = function(n)
            if hasWord(n, KILL_BAD) then return false end
            if not hasAny(n, KILL_NAMES) then return false end
            if hasAny(n, KILL_FX_TERMS) then return true end
            return n:find("s$") ~= nil
        end,
        content = killContent,
        plural = function(n)
            return n:find("s$") ~= nil
        end,
        direct = function(c) return isFx(c) end,
        add = addEffect,
        values = true,
        fromValues = function(inst, out, seen)
            for _, c in ipairs(inst:GetChildren()) do
                if c:IsA("ValueBase") then
                    local asset = findAssetByName(c.Name)
                    if asset then addEffect(asset, out, seen, c.Name) end
                end
            end
        end,
    }
    local function scanGeneric(inst, ctx, cfg, out, seen, counter)
        counter.n = counter.n + 1
        if counter.n % 400 == 0 then task.wait() end
        if skipFx(inst) then return end
        local n = norm(inst.Name)
        local here = ctx or cfg.match(n)
        if here and cfg.values then
            local hasValues = false
            for _, c in ipairs(inst:GetChildren()) do
                if c:IsA("ValueBase") then
                    hasValues = true
                    break
                end
            end
            if hasValues then cfg.fromValues(inst, out, seen) end
        end
        if here and cfg.content(inst) then
            local plural = cfg.plural(n)
            local container = false
            if inst:IsA("Folder") or inst:IsA("Configuration") or inst:IsA("Model") or inst:IsA("BasePart") then
                local holders, direct = 0, 0
                for _, c in ipairs(inst:GetChildren()) do
                    if cfg.direct(c) then
                        direct = direct + 1
                    elseif not skipFx(c) and cfg.content(c) then
                        holders = holders + 1
                    end
                end
                if plural and (holders > 0 or direct > 0) then
                    container = true
                elseif not ctx and direct == 0 and holders >= 2
                    and (inst:IsA("Folder") or inst:IsA("Configuration")) then
                    container = true
                end
            end
            if container then
                for _, c in ipairs(inst:GetChildren()) do
                    if cfg.direct(c) then
                        cfg.add(c, out, seen)
                    else
                        scanGeneric(c, true, cfg, out, seen, counter)
                    end
                end
            else
                cfg.add(inst, out, seen)
            end
            return
        end
        for _, c in ipairs(inst:GetChildren()) do
            scanGeneric(c, ctx, cfg, out, seen, counter)
        end
    end
    local function priorityScan(all, out, seen)
        local p1, p2 = {}, {}
        for i, inst in ipairs(all) do
            if i % 1200 == 0 then task.wait() end
            local n = inst.Name:lower()
            if (n:find("hip", 1, true) or n:find("hyp", 1, true)) and isPriority(n) and not seen[n] and not skipFx(inst) then
                if inst:IsA("ValueBase") then
                    local asset = findAssetByName(inst.Name)
                    if not asset then
                        local okv, v = pcall(function() return inst.Value end)
                        if okv and type(v) == "string" and v ~= "" then asset = findAssetByName(v) end
                    end
                    if asset then addEffect(asset, out, seen, inst.Name) end
                elseif inst:IsA("Folder") or inst:IsA("Model") or inst:IsA("Configuration")
                    or inst:IsA("BasePart") or inst:IsA("Attachment") then
                    if killContent(inst) then p1[#p1 + 1] = inst end
                elseif killContent(inst) then
                    p2[#p2 + 1] = inst
                end
            end
        end
        for _, inst in ipairs(p1) do addEffect(inst, out, seen) end
        for _, inst in ipairs(p2) do addEffect(inst, out, seen) end
    end
    local LIB_NAMES = {
        "effect", "efecto", "fx", "vfx", "particle", "particles",
        "kill", "kills", "killeffect", "killeffects",
        "finisher", "finishers", "execution", "executions",
        "death", "deaths", "dying", "slay", "slays", "fatal",
        "cosmetic", "cosmetics", "animation", "animations",
        "skill", "skills",
    }
    local function isHolder(c)
        if isFx(c) then return false end
        if c:IsA("Folder") or c:IsA("Model") or c:IsA("Attachment") or c:IsA("BasePart") or c:IsA("Configuration") then
            for _, d in ipairs(c:GetDescendants()) do
                if isFx(d) then return true end
            end
        end
        return false
    end
    local function libraryScan(all, out, seen)
        for i, inst in ipairs(all) do
            if i % 800 == 0 then task.wait() end
            if (inst:IsA("Folder") or inst:IsA("Configuration") or inst:IsA("Model")) and not skipFx(inst) then
                local n = norm(inst.Name)
                local nameMatch = hasAny(n, LIB_NAMES) and not hasWord(n, KILL_BAD)
                local inStorage = not inst:IsDescendantOf(workspace)
                if nameMatch or inStorage then
                    local kids = inst:GetChildren()
                    if #kids >= 2 then
                        local hold = {}
                        for _, c in ipairs(kids) do
                            if isHolder(c) then hold[#hold + 1] = c end
                        end
                        local minCount = nameMatch and 2 or 3
                        local minRatio = nameMatch and 0.5 or 0.7
                        if #hold >= minCount and (#hold / #kids) >= minRatio then
                            for _, c in ipairs(hold) do addEffect(c, out, seen, nil, true) end
                        end
                    end
                end
            end
        end
    end
    local function storageFxScan(all, out, seen)
        local STORAGE_ROOTS = {}
        for _, n in ipairs({ "ReplicatedStorage", "ReplicatedFirst", "ServerStorage", "StarterGui", "StarterPack" }) do
            local ok, s = pcall(function() return game:GetService(n) end)
            if ok and s then STORAGE_ROOTS[s] = true end
        end
        for i, inst in ipairs(all) do
            if i % 800 == 0 then task.wait() end
            if (inst:IsA("Folder") or inst:IsA("Configuration") or inst:IsA("Model")) and not skipFx(inst) then
                local inStorage = false
                local p = inst.Parent
                while p do
                    if STORAGE_ROOTS[p] then
                        inStorage = true
                        break
                    end
                    p = p.Parent
                end
                if inStorage then
                    local kids = inst:GetChildren()
                    if #kids >= 3 then
                        local hold = 0
                        for _, c in ipairs(kids) do
                            if isHolder(c) or hasFxDeep(c) then hold = hold + 1 end
                        end
                        if hold >= 3 and (hold / #kids) >= 0.6 then
                            for _, c in ipairs(kids) do
                                if hasFxDeep(c) then addEffect(c, out, seen, nil, true) end
                            end
                        end
                    end
                end
            end
        end
    end
    local ICON_KEYS = { "icon", "image", "thumb", "texture", "picture", "img" }
    local function nameIsIcon(n)
        local s = squash(n)
        for _, k in ipairs(ICON_KEYS) do
            if s:find(k, 1, true) then return true end
        end
        return false
    end
    local function assetStr(v)
        if type(v) == "number" then
            if v >= 1000 and v == math.floor(v) then return "rbxassetid://" .. string.format("%d", v) end
            return nil
        end
        if type(v) == "string" then
            if v:find("rbxassetid://", 1, true) or v:find("roblox.com/asset", 1, true) or v:find("rbxthumb", 1, true) then
                return v
            end
            if v:match("^%d%d%d%d%d+$") then return "rbxassetid://" .. v end
        end
        return nil
    end
    local function explicitIcon(inst)
        for k, v in pairs(inst:GetAttributes()) do
            if nameIsIcon(k) then
                local a = assetStr(v)
                if a then return a end
            end
        end
        for _, c in ipairs(inst:GetChildren()) do
            if c:IsA("ValueBase") and nameIsIcon(c.Name) then
                local okv, v = pcall(function() return c.Value end)
                if okv then
                    local a = assetStr(v)
                    if a then return a end
                end
            end
        end
        return nil
    end
    local function embeddedImage(inst)
        local list = { inst }
        for _, d in ipairs(inst:GetDescendants()) do list[#list + 1] = d end
        for _, d in ipairs(list) do
            if d:IsA("ImageLabel") or d:IsA("ImageButton") then
                if d.Image ~= "" then return d.Image end
            elseif d:IsA("Decal") or d:IsA("Texture") then
                if d.Texture ~= "" then return d.Texture end
            end
        end
        return nil
    end
    local WCONT = { "weapon", "skin", "loadout", "arsenal", "armas", "equipment" }
    local function inWeaponContainer(inst)
        local p, depth = inst.Parent, 0
        while p and depth < 6 and p ~= game do
            if hasAny(norm(p.Name), WCONT) then return true end
            p = p.Parent
            depth = depth + 1
        end
        return false
    end
    local function toolValid(t)
        for _, d in ipairs(t:GetDescendants()) do
            if d:IsA("BasePart") then return true end
        end
        return false
    end
    local function modelValid(m)
        for _, d in ipairs(m:GetDescendants()) do
            if d:IsA("BasePart") then return true end
        end
        return false
    end
    local function indexW(inst)
        local k = squash(inst.Name)
        if k == "" then return end
        if not (inst:IsA("Tool") or hasWeaponShape(inst)) then return end
        local cur = wIndex[k]
        if not cur or (inst:IsA("Tool") and not cur:IsA("Tool")) then wIndex[k] = inst end
    end
    local function pushWeapon(inst, cat, out, seen, sig, tex)
        local key = squash(inst.Name)
        if key == "" or seen[key] then return false end
        if looksLikeProp(inst) then return false end
        local sg = meshSig(inst)
        if sg ~= "" and sig[sg] then return false end
        seen[key] = true
        if sg ~= "" then sig[sg] = true end
        local t = tex
        if not t and inst:IsA("Tool") and inst.TextureId ~= "" then t = inst.TextureId end
        out[#out + 1] = {
            tab = cat == "melee" and "knives" or "guns", name = inst.Name, lname = inst.Name:lower(),
            inst = inst, tex = t, isTool = inst:IsA("Tool"), cat = cat,
        }
        return true
    end
    local function consider(inst, out, seen, sig, ov)
        if looksLikeProp(inst) then return end
        indexW(inst)
        local cat = ov[inst.Name:lower()] or classifyWeapon(inst)
        if not cat then
            if inst:IsDescendantOf(workspace) then return end
            if not inWeaponContainer(inst) then return end
            cat = catOfContent(inst)
            if not cat and hasWeaponShape(inst) then cat = shapeCat(inst) end
        end
        if not cat then return end
        if not sizeOk(inst) then return end
        pushWeapon(inst, cat, out, seen, sig, nil)
    end
    local function scanWeapons(list, out, seen, sig)
        local ov = env.NexvyrCatOverride or {}
        local char = LocalPlayer.Character
        for i, inst in ipairs(list) do
            if i % 700 == 0 then task.wait() end
            if inst:IsA("Tool") and not inst:GetAttribute("NxTV") and toolValid(inst) then
                indexW(inst)
                local cat = ov[inst.Name:lower()] or classifyWeapon(inst) or catOfContent(inst)
                if not cat then
                    local mine = inst.Parent == char or inst:FindFirstAncestorOfClass("Backpack") ~= nil
                        or inst:FindFirstAncestorOfClass("StarterPack") ~= nil
                    if mine or inWeaponContainer(inst) then cat = shapeCat(inst) end
                end
                if cat then pushWeapon(inst, cat, out, seen, sig, nil) end
            end
        end
        for i, inst in ipairs(list) do
            if i % 700 == 0 then task.wait() end
            if inst:IsA("Model") then
                if not skipCommon(inst) and not inst:FindFirstAncestorWhichIsA("Model")
                    and not inst:FindFirstAncestorWhichIsA("Tool") and not inst:FindFirstAncestorWhichIsA("Accessory")
                    and not inst:FindFirstChildOfClass("Humanoid") and modelValid(inst) then
                    consider(inst, out, seen, sig, ov)
                end
            elseif inst:IsA("BasePart") then
                local par = inst.Parent
                if par and (par:IsA("Folder") or par:IsA("Configuration")) and not skipCommon(inst)
                    and (inst:IsA("MeshPart") or inst:FindFirstChildOfClass("SpecialMesh")) then
                    consider(inst, out, seen, sig, ov)
                end
            end
        end
    end
    local MOD_KEYS = {
        "effect", "kill", "weapon", "knife", "knives", "gun", "item", "skin", "shop", "inventory", "data",
        "config", "cosmetic", "crate", "catalog", "store", "melee", "blade", "finisher", "loot", "pistol", "sword",
    }
    local NAME_FIELDS = { "Name", "name", "DisplayName", "displayName", "Title", "title" }
    local function harvestData(all, wOut, wSeen, wSig, eOut, eSeen)
        local mods = {}
        for _, d in ipairs(all) do
            if d:IsA("ModuleScript") and not d:GetAttribute("NxTV") then
                if hasAny(norm(d.Name), MOD_KEYS) then mods[#mods + 1] = d end
            end
        end
        local function registerWeapon(nm, cat)
            local k = squash(nm)
            local inst = wIndex[k]
            if not inst or wSeen[k] or not existsInGame(inst) then return end
            if not sizeOk(inst) or looksLikeProp(inst) then return end
            if not (inst:IsA("Tool") or catOfName(inst.Name) or hasWeaponShape(inst)) then return end
            pushWeapon(inst, cat, wOut, wSeen, wSig, nil)
        end
        local function registerEffect(nm)
            local asset = findAssetByName(nm)
            if asset and existsInGame(asset) then addEffect(asset, eOut, eSeen, nm) end
        end
        local t0 = os.clock()
        for i, m in ipairs(mods) do
            if i > 140 or os.clock() - t0 > 25 then break end
            local data = withTimeout(1.2, function() return require(m) end)
            if type(data) == "table" then
                local visited, nodes = {}, 0
                local function iconIn(t)
                    for k, v in pairs(t) do
                        if type(k) == "string" and nameIsIcon(k) then
                            local a = assetStr(v)
                            if a then return a end
                        end
                    end
                    return nil
                end
                local function nameOf(t, key)
                    for _, f in ipairs(NAME_FIELDS) do
                        local v = rawget(t, f)
                        if type(v) == "string" and v ~= "" and #v < 40 then return v end
                    end
                    return key
                end
                local function walk(t, key, cat, fx, depth)
                    if depth > 6 or visited[t] or nodes > 9000 then return end
                    visited[t] = true
                    nodes = nodes + 1
                    local nm = nameOf(t, type(key) == "string" and key or nil)
                    if nm then
                        local ic = iconIn(t)
                        local sk = squash(nm)
                        if ic and sk ~= "" and not iconMap[sk] then iconMap[sk] = ic end
                        if cat then registerWeapon(nm, cat) end
                        if fx then registerEffect(nm) end
                    end
                    for k, v in pairs(t) do
                        local ks = type(k) == "string" and k or nil
                        if type(v) == "table" then
                            local nc = (ks and catOfName(ks)) or cat
                            local nf = fx or (ks ~= nil and hasAny(norm(ks), KILL_NAMES))
                            walk(v, k, nc, nf, depth + 1)
                        elseif type(v) == "string" and type(k) == "number" and #v > 1 and #v < 40 then
                            if cat then registerWeapon(v, cat) end
                            if fx then registerEffect(v) end
                        end
                    end
                end
                pcall(walk, data, nil, nil, false, 0)
            end
        end
    end
    local GENERIC_UI = {}
    for _, n in ipairs({
        "icon", "image", "frame", "button", "template", "item", "slot", "label", "text", "background", "bg",
        "holder", "container", "content", "close", "title", "shop", "inventory", "main", "list", "scroll",
        "scrollingframe", "textlabel", "imagelabel", "imagebutton", "textbutton", "buy", "equip", "equipped",
        "locked", "price", "name", "desc", "description", "rarity", "count", "amount", "info", "preview",
        "display", "viewport", "top", "bottom", "left", "right", "new", "tab", "tabs", "page", "pages", "menu",
        "topbar", "hud", "gui", "effect", "effects", "knife", "knives", "gun", "guns", "weapon", "weapons",
        "skin", "skins",
    }) do GENERIC_UI[n] = true end
    local function ctxCatOf(p)
        local depth = 0
        while p and depth < 7 do
            local c = catOfName(p.Name)
            if c then return c end
            p = p.Parent
            depth = depth + 1
        end
        return nil
    end
    local function buildGuiMap()
        local roots = {}
        local pg = LocalPlayer:FindFirstChild("PlayerGui")
        if pg then roots[#roots + 1] = pg end
        for _, n in ipairs({ "StarterGui", "ReplicatedStorage" }) do
            local ok, s = pcall(function() return game:GetService(n) end)
            if ok and s then roots[#roots + 1] = s end
        end
        local counter = 0
        for _, root in ipairs(roots) do
            for _, d in ipairs(root:GetDescendants()) do
                counter = counter + 1
                if counter % 700 == 0 then task.wait() end
                if not d:FindFirstAncestor(GUI_NAME) then
                    local img
                    if d:IsA("ImageLabel") or d:IsA("ImageButton") then
                        img = d.Image
                    elseif d:IsA("Decal") or d:IsA("Texture") then
                        img = d.Texture
                    end
                    if img and img ~= "" then
                        local p, depth = d, 0
                        while p and p ~= root and depth < 4 do
                            local k = squash(p.Name)
                            if k ~= "" and not GENERIC_UI[k] and not guiMap[k] then
                                guiMap[k] = img
                                guiCat[k] = ctxCatOf(p)
                            end
                            p = p.Parent
                            depth = depth + 1
                        end
                    elseif d:IsA("TextLabel") or d:IsA("TextButton") then
                        local t = d.Text
                        if #t >= 3 and #t <= 32 and not t:find("^[%d%p%s]+$") then
                            local k = squash(t)
                            if k ~= "" and not GENERIC_UI[k] and not guiMap[k] then
                                local p, depth, found = d.Parent, 0, nil
                                while p and p ~= root and depth < 3 and not found do
                                    for _, c in ipairs(p:GetChildren()) do
                                        if (c:IsA("ImageLabel") or c:IsA("ImageButton")) and c.Image ~= "" then
                                            found = c
                                            break
                                        end
                                    end
                                    p = p.Parent
                                    depth = depth + 1
                                end
                                if found then
                                    guiMap[k] = found.Image
                                    guiCat[k] = ctxCatOf(d)
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    local function iconFor(name)
        for _, k in ipairs(nameKeys(name)) do
            if iconMap[k] then return iconMap[k] end
            if guiMap[k] then return guiMap[k] end
        end
        if isPriority(name) then
            for _, term in ipairs(PRIORITY) do
                for k, img in pairs(guiMap) do
                    if k:find(term, 1, true) then return img end
                end
            end
        end
        return nil
    end
    local function attachIcons(effects, weapons)
        for _, e in ipairs(effects) do
            local explicit = explicitIcon(e.inst)
            local g = iconFor(e.name)
            local embedded = embeddedImage(e.inst)
            if not g and e.inst and e.inst.Parent then
                g = iconFor(e.inst.Parent.Name)
            end
            local imgs, seenI = {}, {}
            for _, v in ipairs({ explicit or "", g or "", embedded or "", e.tex or "" }) do
                if v ~= "" and not seenI[v] then
                    seenI[v] = true
                    imgs[#imgs + 1] = v
                end
            end
            e.imgs = imgs
        end
        for _, w in ipairs(weapons) do
            if not w.tex or w.tex == "" then
                w.tex = explicitIcon(w.inst) or iconFor(w.name)
            end
        end
    end
    local function guiDiscover(wOut, wSeen, wSig)
        local added = 0
        for k, img in pairs(guiMap) do
            local inst = wIndex[k]
            if inst and not wSeen[k] and existsInGame(inst) then
                local cat = guiCat[k] or classifyWeapon(inst)
                if not cat then cat = catOfName(inst.Name) end
                if not cat and inst:IsA("Tool") then cat = catOfContent(inst) end
                if cat and sizeOk(inst) and not looksLikeProp(inst) then
                    if pushWeapon(inst, cat, wOut, wSeen, wSig, img) then added = added + 1 end
                end
            end
        end
        return added
    end
    M.norm, M.squash, M.hasAny, M.catOfName, M.catOfTool = norm, squash, hasAny, catOfName, catOfTool
    M.hasNameWord, M.looksLikeProp, M.hasWeaponShape = hasNameWord, looksLikeProp, hasWeaponShape
    M.scanRoots, M.allInstances, M.scanWeapons, M.scanGeneric, M.KILL_CFG = scanRoots, allInstances, scanWeapons, scanGeneric, KILL_CFG
    M.priorityScan, M.libraryScan, M.storageFxScan, M.harvestData = priorityScan, libraryScan, storageFxScan, harvestData
    M.hasFxDeep = hasFxDeep
    M.buildGuiMap, M.guiDiscover, M.attachIcons = buildGuiMap, guiDiscover, attachIcons
    M.collectAnims, M.stripJunk, M.existsInGame = collectAnims, stripJunk, existsInGame
    M.partsOf, M.boundsIn = partsOf, boundsIn
    return M
end)()
local function App()
    local norm, squash, hasAny, catOfName, catOfTool = M.norm, M.squash, M.hasAny, M.catOfName, M.catOfTool
    local hasNameWord, looksLikeProp, hasWeaponShape = M.hasNameWord, M.looksLikeProp, M.hasWeaponShape
    local scanRoots, allInstances, scanWeapons, scanGeneric, KILL_CFG = M.scanRoots, M.allInstances, M.scanWeapons, M.scanGeneric, M.KILL_CFG
    local priorityScan, libraryScan, storageFxScan, harvestData = M.priorityScan, M.libraryScan, M.storageFxScan, M.harvestData
    local buildGuiMap, guiDiscover, attachIcons = M.buildGuiMap, M.guiDiscover, M.attachIcons
    local collectAnims, stripJunk, existsInGame = M.collectAnims, M.stripJunk, M.existsInGame
    local partsOf, boundsIn = M.partsOf, M.boundsIn
    local Kill = {
        entry = nil, deaths = {}, pending = {}, lastAct = 0, lastHit = {}, lastFire = 0,
        hasStat = false, hasRemote = false, statVals = {}, attrVals = {}, folder = nil,
    }
    local pairA
    local pairBtn = makeButton({
        parent = Right, text = "Unir par", size = UDim2.fromOffset(94, 30),
        pos = UDim2.fromOffset(226, 86), style = "main", textSize = 11,
    })
    pairBtn.btn.Visible = false
    countLabel.Visible = false
    local function refreshPairBtn()
        pairBtn.btn.Visible = activeTab == "guns"
        local e = Selected.guns
        local txt = "Unir par"
        if e and e.parts then txt = "Separar" elseif pairA then txt = "Unir con 2da" end
        pairBtn.label.Text = txt
    end
    local function updateMove()
        refreshPairBtn()
        local weaponTab = activeTab == "knives" or activeTab == "guns"
        btnMove.btn.Visible = weaponTab and Selected[activeTab] ~= nil
        btnMove.label.Text = activeTab == "knives" and "> Pistolas" or "> Cuchillos"
    end
    local function glyph(host, text)
        new("TextLabel", {
            Parent = host, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = text,
            Font = Enum.Font.Garamond, TextSize = 22, TextColor3 = IC.gold,
        })
    end
    local function fxSwatch(host, entry)
        local f = new("Frame", {
            Parent = host, Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, BorderSizePixel = 0,
        })
        corner(f, 6)
        local c1 = entry.col and entry.col:Lerp(WHITE, 0.3) or IC.gold
        local c2 = entry.col2 and entry.col2:Lerp(WHITE, 0.3) or IC.btnLine
        new("UIGradient", {
            Parent = f, Color = ColorSequence.new(c1, c2), Rotation = 45,
            Transparency = NumberSequence.new(0.35),
        })
        new("TextLabel", {
            Parent = f, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "FX",
            Font = Enum.Font.Garamond, TextSize = 22, TextColor3 = WHITE,
            TextStrokeTransparency = 0.6, TextStrokeColor3 = BLACK,
        })
    end
    local function buildViewport(host, src, spinOn)
        if not src then return nil end
        local clone
        local ok = pcall(function() clone = src:Clone() end)
        if not ok or not clone then return nil end
        local parts = {}
        if clone:IsA("BasePart") then parts[#parts + 1] = clone end
        for _, d in ipairs(clone:GetDescendants()) do
            if d:IsA("LuaSourceContainer") or d:IsA("Sound") or d:IsA("BillboardGui") or d:IsA("SurfaceGui") then
                pcall(function() d:Destroy() end)
            elseif d:IsA("BasePart") then
                parts[#parts + 1] = d
            end
        end
        if #parts == 0 then
            pcall(function() clone:Destroy() end)
            return nil
        end
        local visible = {}
        for _, p in ipairs(parts) do
            p.Anchored = true
            if p.Transparency < 0.99 then visible[#visible + 1] = p end
        end
        local use = #visible > 0 and visible or parts
        local mn, mx
for _, p in ipairs(use) do
            local cf, s = p.CFrame, p.Size
            local ex = Vector3.new(
                (math.abs(cf.RightVector.X) * s.X + math.abs(cf.UpVector.X) * s.Y + math.abs(cf.LookVector.X) * s.Z) / 2,
                (math.abs(cf.RightVector.Y) * s.X + math.abs(cf.UpVector.Y) * s.Y + math.abs(cf.LookVector.Y) * s.Z) / 2,
                (math.abs(cf.RightVector.Z) * s.X + math.abs(cf.UpVector.Z) * s.Y + math.abs(cf.LookVector.Z) * s.Z) / 2
            )
            local lo, hi = cf.Position - ex, cf.Position + ex
            if not mn then
                mn, mx = lo, hi
            else
                mn = Vector3.new(math.min(mn.X, lo.X), math.min(mn.Y, lo.Y), math.min(mn.Z, lo.Z))
                mx = Vector3.new(math.max(mx.X, hi.X), math.max(mx.Y, hi.Y), math.max(mx.Z, hi.Z))
            end
        end
        local vf = new("ViewportFrame", {
            Parent = host, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
            Ambient = Color3.fromRGB(190, 190, 190), LightColor = Color3.fromRGB(255, 255, 255),
            LightDirection = Vector3.new(-1, -1, -1),
        })
        clone.Parent = vf
        local cam = Instance.new("Camera")
        cam.FieldOfView = 40
        cam.Parent = vf
        vf.CurrentCamera = cam
        local center = (mn + mx) / 2
        local radius = math.max((mx - mn).Magnitude / 2, 0.5)
        local dist = radius / math.sin(math.rad(20)) * 1.05
        local dir = Vector3.new(1, 0.5, 1).Unit
        cam.CFrame = CFrame.lookAt(center + dir * dist, center)
        if spinOn then
            Spin.cam, Spin.center, Spin.dist, Spin.ang = cam, center, dist, math.atan2(1, 1)
        end
        return vf
    end
    local function texCandidates(tex)
        local out = {}
        if not tex or tex == "" then return out end
        local id = tostring(tex):match("(%d%d%d%d%d+)")
        if id then
            out[#out + 1] = "rbxthumb://type=Asset&id=" .. id .. "&w=150&h=150"
            out[#out + 1] = "rbxassetid://" .. id
        end
        if tostring(tex) ~= out[2] then out[#out + 1] = tostring(tex) end
        return out
    end
    local function loadImageChain(host, texList, onFail)
        local img = new("ImageLabel", {
            Parent = host, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
            ScaleType = Enum.ScaleType.Fit, Image = "", ImageTransparency = 1, BorderSizePixel = 0,
        })
        task.spawn(function()
            local tried = {}
            local function attempt(c)
                if tried[c] then return false end
                tried[c] = true
                img.Image = c
                local t0 = os.clock()
                while img.Parent and os.clock() - t0 < 2.5 do
                    local okl, loaded = pcall(function() return img.IsLoaded end)
                    if okl and loaded then return true end
                    task.wait(0.1)
                end
                return false
            end
            local function show()
                tween(img, TweenInfo.new(0.2), { ImageTransparency = 0 })
            end
            for _, tex in ipairs(texList) do
                for _, c in ipairs(texCandidates(tex)) do
                    if not img.Parent then return end
                    if attempt(c) then
                        show()
                        return
                    end
                end
            end
            for _, tex in ipairs(texList) do
                local id = tostring(tex):match("(%d%d%d%d%d+)")
                if id then
                    local t2 = textureFromAsset("rbxassetid://" .. id)
                    if t2 and img.Parent then
                        for _, c in ipairs(texCandidates(t2)) do
                            if attempt(c) then
                                show()
                                return
                            end
                        end
                    end
                end
                break
            end
            if img.Parent then
                img:Destroy()
                if host.Parent then onFail() end
            end
        end)
    end
    local function renderVisual(host, entry, big)
        local isFxTab = entry.tab == "effects"
        local label = isFxTab and "FX" or (entry.cat == "melee" and "CUCH" or "PIST")
        local function fallback()
            if not host.Parent then return end
            if isFxTab then
                if not (entry.inst and buildViewport(host, entry.inst, big)) then fxSwatch(host, entry) end
            else
                if not buildViewport(host, entry.inst, big) then glyph(host, label) end
            end
        end
        local list
        if isFxTab then
            list = entry.imgs
        elseif entry.tex then
            list = { entry.tex }
        end
        if list and #list > 0 then
            loadImageChain(host, list, fallback)
        else
            fallback()
        end
    end
    local spinAccumulator = 0
    track(RunService.Heartbeat:Connect(function(dt)
        local cam = Spin.cam
        if not cam or not cam.Parent or not Root.Visible then return end
        spinAccumulator = spinAccumulator + dt
        if spinAccumulator < (1 / 30) then return end
        local step = spinAccumulator
        spinAccumulator = 0
        Spin.ang = Spin.ang + step * 0.9
        local dir = Vector3.new(math.cos(Spin.ang), 0.45, math.sin(Spin.ang)).Unit
        cam.CFrame = CFrame.lookAt(Spin.center + dir * Spin.dist, Spin.center)
    end))
    local function showSelected(entry)
        Spin.cam = nil
        for _, c in ipairs(previewContent:GetChildren()) do c:Destroy() end
        if not entry then
            previewHint.Visible = true
            previewHint.Text = "Sin seleccion"
            nameLabel.Text = "-"
            idLabel.Text = "-"
            updateMove()
            return
        end
        previewHint.Visible = false
        nameLabel.Text = entry.name
        if entry.tab == "effects" then
            local lead = entry.lib and "EFECTO" or "KILL EFFECT"
            idLabel.Text = lead .. " | " .. tostring(entry.fxCount or 0) .. " fx"
        else
            idLabel.Text = entry.dual and "2 PISTOLAS | 1 SLOT" or (entry.cat == "melee" and "CUCHILLO" or "PISTOLA")
        end
        renderVisual(previewContent, entry, true)
        updateMove()
    end
    local function mountContent(root, holder, anchor, pivotCF, adornee)
        local expl = {}
        local baseCF
        local function prepPart(p)
            p.Anchored = false
            p.CanCollide = false
            p.CanTouch = false
            p.CanQuery = false
            p.Massless = true
        end
        local function weldTo(p)
            local w = Instance.new("WeldConstraint")
            w.Part0 = p
            w.Part1 = anchor
            w.Parent = p
        end
        local function attach(inst)
            if inst:IsA("ParticleEmitter") or inst:IsA("Fire") or inst:IsA("Smoke") or inst:IsA("Sparkles")
                or inst:IsA("PointLight") or inst:IsA("SpotLight") or inst:IsA("SurfaceLight") or inst:IsA("Sound") then
                inst.Parent = anchor
            elseif inst:IsA("Highlight") then
                pcall(function() inst.Adornee = adornee end)
                inst.Parent = holder
            elseif inst:IsA("Beam") or inst:IsA("Trail") then
                local a0 = Instance.new("Attachment")
                a0.Position = Vector3.new(0, 1, 0)
                a0.Parent = anchor
                local a1 = Instance.new("Attachment")
                a1.Position = Vector3.new(0, -1, 0)
                a1.Parent = anchor
                inst.Attachment0 = a0
                inst.Attachment1 = a1
                inst.Parent = anchor
            elseif inst:IsA("Explosion") then
                pcall(function()
                    inst.BlastPressure = 0
                    inst.DestroyJointRadiusPercent = 0
                end)
                expl[#expl + 1] = inst
            elseif inst:IsA("Attachment") then
                inst.Parent = anchor
            elseif inst:IsA("BasePart") then
                local rel = CFrame.new()
                if baseCF then
                    rel = baseCF:Inverse() * inst.CFrame
                else
                    baseCF = inst.CFrame
                end
                prepPart(inst)
                for _, d in ipairs(inst:GetDescendants()) do
                    if d:IsA("BasePart") then prepPart(d) end
                end
                inst.CFrame = pivotCF * rel
                inst.Parent = holder
                weldTo(inst)
            elseif inst:IsA("Model") then
                inst:PivotTo(pivotCF)
                inst.Parent = holder
                for _, d in ipairs(inst:GetDescendants()) do
                    if d:IsA("BasePart") then
                        prepPart(d)
                        weldTo(d)
                    end
                end
            elseif inst:IsA("Folder") or inst:IsA("Configuration") then
                for _, ch in ipairs(inst:GetChildren()) do attach(ch) end
                pcall(function() inst:Destroy() end)
            else
                pcall(function() inst:Destroy() end)
            end
        end
        attach(root)
        return expl
    end
    local function triggerOnce(holder, anchor, expl)
        local total = 2.5
        for _, d in ipairs(holder:GetDescendants()) do
            if d:IsA("ParticleEmitter") then
                local delay = tonumber(d:GetAttribute("EmitDelay")) or 0
                local dur = tonumber(d:GetAttribute("EmitDuration")) or 0
                local count = tonumber(d:GetAttribute("EmitCount")) or 20
                local life = 1
                pcall(function() life = d.Lifetime.Max end)
                if d.Rate > 0 and dur <= 0 then dur = 1.2 end
                total = math.max(total, delay + dur + life)
                task.spawn(function()
                    if delay > 0 then task.wait(delay) end
                    if not d.Parent then return end
                    if d.Rate > 0 or dur > 0 then
                        d.Enabled = true
                        task.wait(math.max(dur, 0.05))
                        if d.Parent then d.Enabled = false end
                    else
                        pcall(function() d:Emit(count) end)
                    end
                end)
            elseif d:IsA("Fire") or d:IsA("Smoke") or d:IsA("Sparkles") or d:IsA("PointLight")
                or d:IsA("SpotLight") or d:IsA("SurfaceLight") or d:IsA("Highlight")
                or d:IsA("Beam") or d:IsA("Trail") then
                pcall(function() d.Enabled = true end)
                total = math.max(total, 3)
            elseif d:IsA("Sound") then
                local delay = tonumber(d:GetAttribute("Delay")) or 0
                pcall(function()
                    d.Looped = false
                    d.RollOffMaxDistance = math.max(d.RollOffMaxDistance, 300)
                    d.RollOffMinDistance = math.max(d.RollOffMinDistance, 40)
                    if d.Volume < 0.5 then d.Volume = 0.8 end
                end)
                local len = 4
                pcall(function()
                    if d.TimeLength > 0 then len = d.TimeLength end
                end)
                total = math.max(total, math.min(len, 12) + delay)
                task.delay(delay, function()
                    if d.Parent then
                        pcall(function()
                            d.TimePosition = 0
                            d:Play()
                        end)
                    end
                end)
            end
        end
        for _, tpl in ipairs(expl) do
            pcall(function()
                local e = tpl:Clone()
                e.Parent = anchor
                task.delay(3, function() pcall(function() e:Destroy() end) end)
            end)
        end
        return math.min(total + 0.5, 15)
    end
    local function makeAnchorPart(parentFolder, cf, anchored)
        local anchor = Instance.new("Part")
        anchor.Name = "NxTVAnchor"
        anchor.Size = Vector3.new(0.4, 0.4, 0.4)
        anchor.Transparency = 1
        anchor.CanCollide = false
        anchor.CanTouch = false
        anchor.CanQuery = false
        anchor.Massless = true
        anchor.Anchored = anchored
        anchor.CFrame = cf
        anchor.Parent = parentFolder
        return anchor
    end
    local function loadAnimator(char)
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hum then return nil, nil end
        local animator = hum:FindFirstChildOfClass("Animator")
        if not animator then
            animator = Instance.new("Animator")
            animator.Parent = hum
        end
        return hum, animator
    end
    local function isOurs(d, char)
        local p = d
        while p and p ~= char do
            if p:GetAttribute("NxTV") then return true end
            p = p.Parent
        end
        return false
    end
    local function rootPartOf(v)
        if v:IsA("BasePart") then return v end
        if v:IsA("Accessory") then
            local h = v:FindFirstChild("Handle")
            if h and h:IsA("BasePart") then return h end
            return v:FindFirstChildWhichIsA("BasePart", true)
        end
        if v:IsA("Model") then
            local h = v:FindFirstChild("Handle")
            if h and h:IsA("BasePart") then return h end
            return v.PrimaryPart or v:FindFirstChildWhichIsA("BasePart", true)
        end
        return nil
    end
    local function holsterFolder(char)
        local f = char:FindFirstChild("NxTVHolster")
        if f then return f end
        f = Instance.new("Folder")
        f.Name = "NxTVHolster"
        f:SetAttribute("NxTV", true)
        f.Parent = char
        return f
    end
    local function compOf(v, i)
        if i == 1 then return v.X end
        if i == 2 then return v.Y end
        return v.Z
    end
    local function axisVec(i)
        return Vector3.new(i == 1 and 1 or 0, i == 2 and 1 or 0, i == 3 and 1 or 0)
    end
    local function frameOf(size, off)
        local idx = { 1, 2, 3 }
        local v = { size.X, size.Y, size.Z }
        table.sort(idx, function(a, b)
            if v[a] ~= v[b] then return v[a] > v[b] end
            return a < b
        end)
        local long = v[idx[1]]
        local function sgn1(i)
            local c = compOf(off, i)
            if math.abs(c) < math.max(0.03 * long, 0.01) then return 1 end
            if c > 0 then return 1 end
            return -1
        end
        local x = axisVec(idx[1]) * sgn1(idx[1])
        local y = axisVec(idx[2]) * sgn1(idx[2])
        return CFrame.fromMatrix(Vector3.zero, x, y, x:Cross(y))
    end
    local function buildSkin(entry, origRoot, origParts, origGrip, gripMode)
        local src = entry.inst
        if not existsInGame(src) then return nil end
        local c
        if not pcall(function() c = src:Clone() end) or not c then return nil end
        local junk = {}
        for _, d in ipairs(c:GetDescendants()) do
            if d:IsA("LuaSourceContainer") or d:IsA("Sound") or d:IsA("ScreenGui") or d:IsA("BillboardGui")
                or d:IsA("SurfaceGui") or d:IsA("Humanoid") or d:IsA("Animation") or d:IsA("JointInstance")
                or d:IsA("WeldConstraint") or d:IsA("Constraint") then
                junk[#junk + 1] = d
            end
        end
        for _, d in ipairs(junk) do pcall(function() d:Destroy() end) end
        local gripS = c:IsA("Tool") and c.Grip or nil
        local pp = c:IsA("Model") and c.PrimaryPart or nil
        local srcPart = c:IsA("BasePart") and c or nil
        local model = Instance.new("Model")
        model.Name = "NxTVSkin"
        model:SetAttribute("NxTV", true)
        if srcPart then
            srcPart.Parent = model
        else
            for _, ch in ipairs(c:GetChildren()) do ch.Parent = model end
            pcall(function() c:Destroy() end)
        end
        local parts = partsOf(model)
        if #parts == 0 then
            pcall(function() model:Destroy() end)
            return nil
        end
        local root = model:FindFirstChild("Handle")
        if not (root and root:IsA("BasePart")) then root = nil end
        if not root and pp and pp:IsA("BasePart") and pp:IsDescendantOf(model) then root = pp end
        if not root and srcPart then root = srcPart end
        if not root then
            local best, bv = nil, -1
            for _, p in ipairs(parts) do
                local v = p.Size.X * p.Size.Y * p.Size.Z
                if v > bv then best, bv = p, v end
            end
            root = best
        end
        for _, p in ipairs(parts) do
            p.Anchored = false
            p.CanCollide = false
            p.CanTouch = false
            p.CanQuery = false
            p.Massless = true
        end
        local oRef = origRoot.CFrame
        local sRefCF = root.CFrame
        local vis = {}
        for _, p in ipairs(origParts) do
            if p.Transparency < 0.95 then vis[#vis + 1] = p end
        end
        if #vis == 0 then vis = origParts end
        local cO, sO, gO = boundsIn(vis, oRef)
        local cS, sS, gS = boundsIn(parts, sRefCF)
        local useGrip = gripMode and gripS ~= nil and root.Name == "Handle"
        local O0, S0
        if useGrip then
            O0, S0 = origGrip, gripS
        else
            O0 = CFrame.new(cO) * frameOf(sO, gO - cO)
            S0 = CFrame.new(cS) * frameOf(sS, gS - cS)
        end
        local S0inv = S0:Inverse()
        local sInv = sRefCF:Inverse()
        local plan = {}
        for _, p in ipairs(parts) do
            local rr = S0inv * (sInv * p.CFrame)
            plan[p] = O0 * rr
        end
        for _, p in ipairs(parts) do
            local w = Instance.new("Weld")
            w.Name = "NxTVWeld"
            w.Part0 = origRoot
            w.Part1 = p
            w.C0 = plan[p]
            w.Parent = p
        end
        return model
    end
    local Applied = {}
    local SkinLoop = { conn = nil, last = 0 }
    local projFolderObj
    local function projFolder()
        if projFolderObj and projFolderObj.Parent then return projFolderObj end
        local f = Instance.new("Folder")
        f.Name = "NxTVProj"
        f:SetAttribute("NxTV", true)
        f.Parent = workspace
        projFolderObj = f
        return f
    end
    local function unskin(info)
        if info.model then pcall(function() info.model:Destroy() end) end
        if info.left then pcall(function() info.left:Destroy() end) end
        for _, p in ipairs(info.parts) do
            if p.Parent then pcall(function() p.LocalTransparencyModifier = 0 end) end
        end
    end
    local function gripOffset(char, tool, side)
        side = side or "Right"
        local handNames = side == "Left"
            and { "LeftHand", "Left Arm", "LeftLowerArm", "LeftUpperArm" }
            or { "RightHand", "Right Arm", "RightLowerArm", "RightUpperArm" }
        local hand
        for _, name in ipairs(handNames) do
            hand = char:FindFirstChild(name)
            if hand then break end
        end
        local attachmentName = side .. "GripAttachment"
        local att = hand and hand:FindFirstChild(attachmentName)
        local c0
        if att and att:IsA("Attachment") then
            c0 = att.CFrame
        elseif side == "Left" then
            -- Fallback for rigs without LeftGripAttachment: mirror the right-hand grip.
            local right = char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm")
            local rightAtt = right and right:FindFirstChild("RightGripAttachment")
            local rightC0 = rightAtt and rightAtt.CFrame
                or (CFrame.new(0, -1, 0) * CFrame.Angles(-math.pi / 2, 0, 0))
            -- Mantener la misma orientacion local que la pistola derecha.
            -- Solo reflejamos la posicion lateral para colocarla en la mano izquierda;
            -- no giramos 180 grados, porque eso deja la Duality negra al reves.
            local rx, ry, rz = rightC0:ToEulerAnglesXYZ()
            c0 = CFrame.new(-rightC0.Position.X, rightC0.Position.Y, rightC0.Position.Z)
                * CFrame.Angles(rx, ry, rz)
        else
            c0 = CFrame.new(0, -1, 0) * CFrame.Angles(-math.pi / 2, 0, 0)
        end
        return c0 * tool.Grip:Inverse()
    end
    local function skinTool(rec, tool)
        local origParts = {}
        for _, p in ipairs(partsOf(tool)) do
            if not p:FindFirstAncestor("NxTVSkin") then origParts[#origParts + 1] = p end
        end
        local handle = tool:FindFirstChild("Handle")
        local isHandle = handle ~= nil and handle:IsA("BasePart")
        if not isHandle then handle = origParts[1] end
        if not handle then return end
        local model = buildSkin(rec.hip or rec.entry, handle, origParts, tool.Grip, isHandle)
        if not model then return end
        model.Parent = tool
        local info = { kind = "tool", model = model, parts = origParts, root = handle, skinParts = partsOf(model) }
        if rec.dual then
            local e2 = rec.back
            local m2
            if e2 and existsInGame(e2.inst) then
                m2 = buildSkin(e2, handle, origParts, tool.Grip, isHandle)
            end
            if not m2 then
                setStatus("No se pudo crear la 2da pistola (revisa Unir par).", T.warn)
            end
            if m2 then
                m2.Parent = tool
                info.left = m2
                info.leftWelds = {}
                for _, d in ipairs(m2:GetDescendants()) do
                    if d:IsA("Weld") and d.Name == "NxTVWeld" then info.leftWelds[#info.leftWelds + 1] = d end
                end
            end
        end
        rec.targets[tool] = info
    end
    local function skinHolster(rec, target, char)
        local root = rootPartOf(target)
        if not root then return end
        local origParts = partsOf(target)
        if #origParts == 0 then return end
        local model = buildSkin(rec.hip or rec.entry, root, origParts, CFrame.new(), false)
        if not model then return end
        model.Parent = holsterFolder(char)
        rec.targets[target] = { kind = "holster", model = model, parts = origParts, root = root, skinParts = partsOf(model) }
    end
    local function refreshRec(rec)
        local char = LocalPlayer.Character
        local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
        local dead = {}
        for inst, info in pairs(rec.targets) do
            local alive = inst.Parent ~= nil and existsInGame(inst)
            if alive and info.kind == "holster" then
                alive = char ~= nil and inst:IsDescendantOf(char)
            end
            if alive and info.kind == "tool" then
                alive = (inst.Parent == bp) or (inst.Parent == char)
            end
            if alive and not info.model.Parent then alive = false end
            if not alive then dead[#dead + 1] = inst end
        end
        for _, inst in ipairs(dead) do
            unskin(rec.targets[inst])
            rec.targets[inst] = nil
        end
        local function claimed(inst)
            for _, r in pairs(Applied) do
                if r ~= rec and r.targets[inst] then return true end
            end
            return false
        end
        for _, container in ipairs({ bp, char }) do
            if container then
                for _, t in ipairs(container:GetChildren()) do
                    if t:IsA("Tool") and not t:GetAttribute("NxTV") and not rec.targets[t] and not claimed(t) then
                        local cc = rec.cc[t]
                        if cc == nil then
                            cc = catOfTool(t) or false
                            rec.cc[t] = cc
                        end
                        if cc == rec.cat then
                            rec.toolNames[squash(t.Name)] = true
                            pcall(skinTool, rec, t)
                        end
                    end
                end
            end
        end
        if char then
            for _, d in ipairs(char:GetDescendants()) do
                if (d:IsA("Model") or d:IsA("BasePart") or d:IsA("Accessory")) and not rec.targets[d]
                    and not isOurs(d, char) and not d:FindFirstAncestorWhichIsA("Tool") then
                    if catOfName(d.Name) == rec.cat or rec.toolNames[squash(d.Name)] then
                        if not claimed(d) then
                            local nested = false
                            for t in pairs(rec.targets) do
                                if t ~= d and d:IsDescendantOf(t) then
                                    nested = true
                                    break
                                end
                            end
                            if not nested then pcall(skinHolster, rec, d, char) end
                        end
                    end
                end
            end
        end
    end
    local ARM_SPREAD = -90
    local function armJoint(char)
        local ua = char:FindFirstChild("RightUpperArm")
        return ua and ua:FindFirstChild("RightShoulder")
    end
    local function restoreArm(rec)
        local o = rec.armOrig
        rec.armOrig = nil
        if o and o[1].Parent then pcall(function() o[1].C1 = o[2] end) end
    end
    local function stepRec(rec)
        local char = LocalPlayer.Character
        if char then
            for tool, info in pairs(rec.targets) do
                if info.left and tool.Parent == char then
                    local hand = char:FindFirstChild("LeftHand") or char:FindFirstChild("Left Arm")
                        or char:FindFirstChild("LeftLowerArm") or char:FindFirstChild("LeftUpperArm")
                    if hand and info.leftBound ~= hand then
                        info.leftBase = info.leftBase or {}
                        local R = gripOffset(char, tool, "Left")
                        for _, w in ipairs(info.leftWelds) do
                            if w.Parent then
                                info.leftBase[w] = info.leftBase[w] or w.C0
                                w.C0 = R * info.leftBase[w]
                                w.Part0 = hand
                            end
                        end
                        info.leftBound = hand
                    elseif not hand and not info.leftWarned then
                        info.leftWarned = true
                        setStatus("No encontre la mano izquierda para la 2da pistola.", T.warn)
                    end
                end
            end
        end
        if rec.dual then
            local eq = false
            if char then
                for tool, info in pairs(rec.targets) do
                    if info.left and tool.Parent == char then
                        eq = true
                        break
                    end
                end
            end
            local sh = char and armJoint(char)
            if rec.armOrig and rec.armOrig[1] ~= sh then rec.armOrig = nil end
            if eq and sh and not rec.armOrig then
                rec.armOrig = { sh, sh.C1 }
                sh.C1 = sh.C1 * CFrame.Angles(0, 0, math.rad(ARM_SPREAD))
            elseif not eq and rec.armOrig then
                restoreArm(rec)
            end
        end
        local equipped = false
        if char then
            for t, info in pairs(rec.targets) do
                if info.kind == "tool" and t.Parent == char then
                    equipped = true
                    break
                end
            end
        end
        for _, info in pairs(rec.targets) do
            for _, p in ipairs(info.parts) do
                if p.Parent then p.LocalTransparencyModifier = 1 end
            end
            if info.kind == "holster" then
                local root = info.root
                local show = (not equipped) and root.Parent ~= nil and char ~= nil
                    and root:IsDescendantOf(char) and root.Transparency < 0.99
                local v = show and 0 or 1
                for _, p in ipairs(info.skinParts) do
                    if p.Parent then p.LocalTransparencyModifier = v end
                end
            end
        end
        local gone
        for inst, info in pairs(rec.proj) do
            if not info.root.Parent or not inst.Parent then
                gone = gone or {}
                gone[#gone + 1] = inst
            else
                for _, p in ipairs(info.parts) do
                    if p.Parent then p.LocalTransparencyModifier = 1 end
                end
                if info.skinParts then
                    for _, p in ipairs(info.skinParts) do
                        if p.Parent then p.LocalTransparencyModifier = 0 end
                    end
                end
            end
        end
        if gone then
            for _, inst in ipairs(gone) do
                local info = rec.proj[inst]
                rec.proj[inst] = nil
                if info and info.model then pcall(function() info.model:Destroy() end) end
            end
        end
    end
    local Back = { items = {}, cc = setmetatable({}, { __mode = "k" }) }
    local BACK_POS = Vector3.new(0, 0.15, 0.62)
    local BACK_DIR = Vector3.new(0.6, 0.8, 0).Unit
    local function torsoOf(char)
        return char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
    end
    local function dualActive()
        local r = Applied.gun
        return r ~= nil and r.dual == true
    end
    local function backFrame(handle, parts, pos, dir)
        pos = pos or BACK_POS
        dir = dir or BACK_DIR
        local c, s = boundsIn(parts, handle.CFrame)
        local idx = { 1, 2, 3 }
        local v = { s.X, s.Y, s.Z }
        table.sort(idx, function(a, b)
            if v[a] ~= v[b] then return v[a] > v[b] end
            return a < b
        end)
        local eL = axisVec(idx[1])
        if compOf(c, idx[1]) < 0 then eL = -eL end
        local eT = axisVec(idx[3])
        local B = CFrame.fromMatrix(Vector3.zero, eL, eT)
        local T = CFrame.fromMatrix(Vector3.zero, dir, Vector3.new(0, 0, 1))
        return CFrame.new(pos) * (T * B:Inverse()) * CFrame.new(-c)
    end
    local function dualTool()
        local r = Applied.gun
        if not (r and r.dual) then return nil end
        for t, info in pairs(r.targets) do
            if info.kind == "tool" and t.Parent then return t end
        end
        return nil
    end
    local function dropBack(t)
        local it = Back.items[t]
        if it then
            if it.model then pcall(function() it.model:Destroy() end) end
            Back.items[t] = nil
        end
    end
    local function clearBack()
        if Back.gun then
            pcall(function() Back.gun.model:Destroy() end)
            for _, p in ipairs(Back.gun.orig or {}) do
                if p.Parent then pcall(function() p.LocalTransparencyModifier = 0 end) end
            end
            Back.gun = nil
        end
        local list = {}
        for t in pairs(Back.items) do list[#list + 1] = t end
        for _, t in ipairs(list) do dropBack(t) end
    end
    local function makeBack(tool, char, torso)
        local parts = {}
        for _, p in ipairs(partsOf(tool)) do
            if not p:FindFirstAncestor("NxTVSkin") then parts[#parts + 1] = p end
        end
        local handle = tool:FindFirstChild("Handle")
        local isHandle = handle ~= nil and handle:IsA("BasePart")
        if not isHandle then handle = parts[1] end
        if not handle or #parts == 0 then return nil end
        local H = backFrame(handle, parts)
        local mrec = Applied.melee
        local skin = mrec and mrec.entry or false
        local model
        if skin and existsInGame(skin.inst) then
            model = buildSkin(skin, handle, parts, tool.Grip, isHandle)
            if model then
                for _, p in ipairs(partsOf(model)) do
                    local w = p:FindFirstChild("NxTVWeld")
                    if w then
                        w.C0 = H * w.C0
                        w.Part0 = torso
                    end
                end
            end
        end
        if not model then
            model = Instance.new("Model")
            model.Name = "NxTVBack"
            model:SetAttribute("NxTV", true)
            for _, p in ipairs(parts) do
                local cp
                if pcall(function() cp = p:Clone() end) and cp then
                    for _, d in ipairs(cp:GetDescendants()) do
                        if d:IsA("LuaSourceContainer") or d:IsA("Sound") or d:IsA("JointInstance")
                            or d:IsA("WeldConstraint") or d:IsA("Constraint") then
                            pcall(function() d:Destroy() end)
                        end
                    end
                    cp.Anchored = false
                    cp.CanCollide = false
                    cp.CanTouch = false
                    cp.CanQuery = false
                    cp.Massless = true
                    local w = Instance.new("Weld")
                    w.Name = "NxTVWeld"
                    w.Part0 = torso
                    w.Part1 = cp
                    w.C0 = H * handle.CFrame:ToObjectSpace(p.CFrame)
                    w.Parent = cp
                    cp.Parent = model
                end
            end
        end
        model.Parent = holsterFolder(char)
        local mp = partsOf(model)
        if #mp == 0 then
            pcall(function() model:Destroy() end)
            return nil
        end
        return { model = model, parts = mp, torso = torso, skin = skin }
    end
    local function mirrorCF(cf)
        local x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22 = cf:GetComponents()
        return CFrame.new(-x, y, z, r00, -r01, -r02, -r10, r11, r12, -r20, r21, r22)
    end
    local function findMeleeHolster(char)
        for _, d in ipairs(char:GetDescendants()) do
            if (d:IsA("Model") or d:IsA("BasePart") or d:IsA("Accessory")) and not isOurs(d, char)
                and not d:FindFirstAncestorWhichIsA("Tool") and catOfName(d.Name) == "melee" then
                return d
            end
        end
        return nil
    end
    local function refreshBackGun(on, char, torso)
        local rec = Applied.gun
        local g = Back.gun
        local gt = on and dualTool() or nil
        if g and not (gt and g.tool == gt and rec and rec.back == g.entry and g.model.Parent ~= nil
            and g.torso == torso and (g.holder == nil or g.holder.Parent ~= nil)) then
            clearBack()
            g = nil
        end
        if g or not (gt and rec and rec.back and torso and existsInGame(rec.back.inst)) then return end
        local model, orig, holder
        local d = findMeleeHolster(char)
        if d then
            local root = rootPartOf(d)
            local op = partsOf(d)
            if root and #op > 0 then
                model = buildSkin(rec.back, root, op, CFrame.new(), false)
                if model then orig, holder = op, d end
            end
        end
        if not model then
            local ref
            for _, info in pairs(rec.targets) do
                if info.kind == "holster" and info.root.Parent then
                    ref = info
                    break
                end
            end
            if ref then
                model = buildSkin(rec.back, ref.root, ref.parts, CFrame.new(), false)
                if model then
                    local Hm = mirrorCF(torso.CFrame:ToObjectSpace(ref.root.CFrame))
                    for _, p in ipairs(partsOf(model)) do
                        local w = p:FindFirstChild("NxTVWeld")
                        if w then
                            w.C0 = Hm * w.C0
                            w.Part0 = torso
                        end
                    end
                end
            end
        end
        if not model then
            local parts = {}
            for _, p in ipairs(partsOf(gt)) do
                if not p:FindFirstAncestor("NxTVSkin") then parts[#parts + 1] = p end
            end
            local handle = gt:FindFirstChild("Handle")
            local isHandle = handle ~= nil and handle:IsA("BasePart")
            if not isHandle then handle = parts[1] end
            if not handle or #parts == 0 then return end
            local H = backFrame(handle, parts, Vector3.new(-0.95, -0.8, 0.15), Vector3.new(0.15, -0.99, 0).Unit)
            model = buildSkin(rec.back, handle, parts, gt.Grip, isHandle)
            if not model then return end
            for _, p in ipairs(partsOf(model)) do
                local w = p:FindFirstChild("NxTVWeld")
                if w then
                    w.C0 = H * w.C0
                    w.Part0 = torso
                end
            end
        end
        model.Parent = holsterFolder(char)
        Back.gun = {
            model = model, parts = partsOf(model), orig = orig or {}, holder = holder,
            torso = torso, tool = gt, entry = rec.back,
        }
    end
    local function refreshBack()
        local char = LocalPlayer.Character
        local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
        local torso = char and torsoOf(char)
        local on = dualActive() and torso ~= nil
        local dead = {}
        for t, it in pairs(Back.items) do
            local alive = on and t.Parent ~= nil and (t.Parent == bp or t.Parent == char)
                and it.model.Parent ~= nil and it.torso == torso
            if alive then
                local cur = Applied.melee and Applied.melee.entry or false
                if it.skin ~= cur then alive = false end
            end
            if not alive then dead[#dead + 1] = t end
        end
        for _, t in ipairs(dead) do dropBack(t) end
        refreshBackGun(on, char, torso)
        if not on then return end
        -- Solo mostrar un cuchillo en la espalda mientras Duality esta activa.
        -- Evita duplicados cuando el inventario contiene varias herramientas melee.
        local backKnifeAdded = next(Back.items) ~= nil
        for _, container in ipairs({ bp, char }) do
            if container and not backKnifeAdded then
                for _, t in ipairs(container:GetChildren()) do
                    if t:IsA("Tool") and not t:GetAttribute("NxTV") and not Back.items[t] then
                        local cc = Back.cc[t]
                        if cc == nil then
                            cc = catOfTool(t) or false
                            Back.cc[t] = cc
                        end
                        if cc == "melee" then
                            local it = makeBack(t, char, torso)
                            if it then
                                Back.items[t] = it
                                backKnifeAdded = true
                                break
                            end
                        end
                    end
                end
            end
        end
    end
    local function stepBack()
        local char = LocalPlayer.Character
        local gt = dualTool()
        local gunHeld = gt ~= nil and char ~= nil and gt.Parent == char
        for t, it in pairs(Back.items) do
            local v = (char ~= nil and t.Parent == char) and 1 or 0
            for _, p in ipairs(it.parts) do
                if p.Parent then p.LocalTransparencyModifier = v end
            end
        end
        local g = Back.gun
        if g then
            local v = gunHeld and 1 or 0
            for _, p in ipairs(g.parts) do
                if p.Parent then p.LocalTransparencyModifier = v end
            end
            local mrec = Applied.melee
            if mrec then
                for _, info in pairs(mrec.targets) do
                    if info.kind == "holster" then
                        for _, p in ipairs(info.skinParts) do
                            if p.Parent then p.LocalTransparencyModifier = 1 end
                        end
                    end
                end
            end
            for _, p in ipairs(g.orig) do
                if p.Parent then p.LocalTransparencyModifier = 1 end
            end
        end
    end
    -- Low-cost visual update loop: avoid running the full skin logic every rendered frame.
    -- 12.5 updates/second is enough for held/holstered cosmetics and reduces mobile CPU load.
    local function startLoop()
        if SkinLoop.conn then return end
        SkinLoop.last = 0
        SkinLoop.refreshLast = 0
        SkinLoop.accumulator = 0
        SkinLoop.conn = RunService.Heartbeat:Connect(function(dt)
            SkinLoop.accumulator = SkinLoop.accumulator + dt
            -- 6.7 Hz: actualizacion visual ligera para reducir carga en movil.
            if SkinLoop.accumulator < 0.15 then return end
            SkinLoop.accumulator = 0

            local now = os.clock()
            -- El escaneo de inventario/character es mas costoso; hacerlo menos seguido.
            local doRefresh = now - SkinLoop.refreshLast >= 2.0
            if doRefresh then SkinLoop.refreshLast = now end

            for _, rec in pairs(Applied) do
                if doRefresh then pcall(refreshRec, rec) end
                pcall(stepRec, rec)
            end
            if doRefresh then pcall(refreshBack) end
            pcall(stepBack)
        end)
    end
    local function oursDeep(d)
        local p, depth = d, 0
        while p and p ~= workspace and depth < 8 do
            if p:GetAttribute("NxTV") or p:GetAttribute("NxTVP") then return true end
            p = p.Parent
            depth = depth + 1
        end
        return false
    end
    local function charLike(m)
        local p = m
        while p and p ~= workspace do
            if p:IsA("Model") and p:FindFirstChildOfClass("Humanoid") then return true end
            p = p.Parent
        end
        return false
    end
    local function meleeNamed(d)
        if catOfName(d.Name) == "melee" then return true end
        local p = d.Parent
        if p and p ~= workspace and catOfName(p.Name) == "melee" then return true end
        return false
    end
    local function hideParts(parts)
        for _, p in ipairs(parts) do
            if p.Parent then pcall(function() p.LocalTransparencyModifier = 1 end) end
        end
    end
    local function tryProjectile(d)
        local rec = Applied.melee
        if not rec or not d.Parent then return end
        if os.clock() - Kill.lastAct > 3.2 then return end
        if oursDeep(d) then return end
        if d:FindFirstAncestorWhichIsA("Tool") or d:FindFirstAncestorOfClass("Backpack") then return end
        local target = d
        if d:IsA("BasePart") and d.Parent and d.Parent:IsA("Model") and d.Parent ~= workspace
            and not d.Parent:FindFirstChildOfClass("Humanoid") then
            target = d.Parent
        end
        if charLike(target) then return end
        if not (meleeNamed(target) or meleeNamed(d)) then return end
        if not target.Parent or target:GetAttribute("NxTVP") or rec ~= Applied.melee then return end
        local root = rootPartOf(target)
        local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not root or not hrp then return end
        if (root.Position - hrp.Position).Magnitude > 16 then return end
        target:SetAttribute("NxTVP", true)
        local origParts = partsOf(target)
        hideParts(origParts)
        local model = buildSkin(rec.entry, root, origParts, CFrame.new(), false)
        if not model then
            for _, p in ipairs(origParts) do
                if p.Parent then pcall(function() p.LocalTransparencyModifier = 0 end) end
            end
            return
        end
        model.Parent = projFolder()
        rec.proj[target] = { model = model, parts = origParts, root = root, skinParts = partsOf(model) }
    end
    local function dropWeapon(cat)
        local rec = Applied[cat]
        if not rec then return end
        Applied[cat] = nil
        restoreArm(rec)
        if cat == "gun" then clearBack() end
        if rec.projConn then pcall(function() rec.projConn:Disconnect() end) end
        for _, info in pairs(rec.targets) do pcall(unskin, info) end
        for _, info in pairs(rec.proj) do pcall(unskin, info) end
        rec.targets, rec.proj = {}, {}
        if next(Applied) == nil and SkinLoop.conn then
            SkinLoop.conn:Disconnect()
            SkinLoop.conn = nil
        end
    end
    local function applyWeapon(entry)
        local cat = entry.cat
        if cat ~= "melee" and cat ~= "gun" then return false, "Categoria invalida." end
        if not existsInGame(entry.inst) then return false, "El arma ya no existe en el juego." end
        if Applied[cat] then dropWeapon(cat) end
        local rec = { cat = cat, entry = entry, targets = {}, proj = {}, toolNames = {}, cc = {}, dual = entry.dual == true }
        if rec.dual then
            local a, b = entry, entry.pair
            if b then
                local nameA = entry.origName or (entry.parts and entry.parts[1].lname) or entry.lname
                if nameA:find("dark", 1, true) and not b.lname:find("dark", 1, true) then
                    a = entry.parts and entry.parts[1] or entry
                    a, b = b, a
                end
                rec.hip, rec.back = a, b
            else
                rec.hip = a
            end
        end
        Applied[cat] = rec
        if cat == "melee" then
            rec.projConn = workspace.DescendantAdded:Connect(function(d)
                if os.clock() - Kill.lastAct < 3.2 and (d:IsA("BasePart") or d:IsA("Model")) then
                    task.defer(tryProjectile, d)
                end
            end)
        end
        startLoop()
        pcall(refreshRec, rec)
        local n = 0
        for _ in pairs(rec.targets) do n = n + 1 end
        if n == 0 then
            local what = cat == "melee" and "cuchillo" or "pistola"
            return true, "Aplicado: " .. entry.name .. ". No veo tu " .. what .. " aun."
        end
        return true, "Skin aplicada: " .. entry.name .. (rec.dual and (entry.pair and " (2 en 1)" or " | falta la 2da: usa Unir par") or "")
    end
    local function killFolder()
        if Kill.folder and Kill.folder.Parent then return Kill.folder end
        local f = Instance.new("Folder")
        f.Name = "NxTVKillFx"
        f:SetAttribute("NxTV", true)
        f.Parent = workspace
        Kill.folder = f
        return f
    end
    local function playOnVictim(specs, char)
        if #specs == 0 then return end
        local _, animator = loadAnimator(char)
        if not animator then return end
        for _, spec in ipairs(specs) do
            local a = Instance.new("Animation")
            a.AnimationId = spec.id
            local ok, tr = pcall(function() return animator:LoadAnimation(a) end)
            if ok and tr then
                pcall(function()
                    tr.Priority = Enum.AnimationPriority.Action4
                    tr:Play(0.05)
                end)
                task.delay(8, function() pcall(function() tr:Stop(0.2) end) end)
            end
        end
    end
    local function playKillEffect(entry, d)
        local src = entry.inst
        if not src or not existsInGame(src) then return end
        local c
        local ok = pcall(function() c = src:Clone() end)
        if not ok or not c then return end
        local specs = collectAnims(c)
        stripJunk(c)
        local holder = Instance.new("Folder")
        holder.Name = "NxTVKill_" .. entry.name
        holder:SetAttribute("NxTV", true)
        holder.Parent = killFolder()
        local anchor = makeAnchorPart(holder, d.cf, true)
        local expl = mountContent(c, holder, anchor, d.cf, d.char)
        playOnVictim(specs, d.char)
        local total = triggerOnce(holder, anchor, expl)
        task.delay(total, function() pcall(function() holder:Destroy() end) end)
    end
    local function nameIsMe(v)
        if typeof(v) == "Instance" then
            return v == LocalPlayer or (LocalPlayer.Character ~= nil and v == LocalPlayer.Character)
        end
        if type(v) == "number" then return v == LocalPlayer.UserId end
        if type(v) == "string" then
            return v == LocalPlayer.Name or v == LocalPlayer.DisplayName or v == tostring(LocalPlayer.UserId)
        end
        return false
    end
    local function argIsMe(v, depth)
        if nameIsMe(v) then return true end
        if type(v) == "table" and depth < 2 then
            for _, x in pairs(v) do
                if argIsMe(x, depth + 1) then return true end
            end
        end
        return false
    end
    local TAG_NAMES = { "creator", "Creator", "killer", "Killer", "LastAttacker", "LastDamager", "KilledBy" }
    local function taggedMine(hum, char)
        for _, holder in ipairs({ hum, char }) do
            for _, tn in ipairs(TAG_NAMES) do
                local tag = holder:FindFirstChild(tn)
                if tag and tag:IsA("ValueBase") then
                    local okv, val = pcall(function() return tag.Value end)
                    if okv and nameIsMe(val) then return true end
                end
                local attr = holder:GetAttribute(tn)
                if attr ~= nil and nameIsMe(attr) then return true end
            end
        end
        return false
    end
    local function fireKill(d)
        if d.fired then return end
        d.fired = true
        local entry = Kill.entry
        if not entry then return end
        if not existsInGame(entry.inst) then
            setStatus("El efecto ya no existe en el juego.", T.warn)
            return
        end
        Kill.lastFire = os.clock()
        setStatus("Kill: " .. d.name, T.green)
        task.spawn(function() pcall(playKillEffect, entry, d) end)
    end
    local function tryMatch()
        local now = os.clock()
        for i = #Kill.pending, 1, -1 do
            if now - Kill.pending[i] > 3.5 then table.remove(Kill.pending, i) end
        end
        while #Kill.pending > 0 do
            local credit = Kill.pending[1]
            local best, bd
            for _, d in ipairs(Kill.deaths) do
                if not d.fired and not d.consumed then
                    local dt = math.abs(d.t - credit)
                    if dt <= 3.5 and (not bd or dt < bd) then best, bd = d, dt end
                end
            end
            if not best then return end
            table.remove(Kill.pending, 1)
            best.consumed = true
            fireKill(best)
        end
    end
    local function addCredit()
        local now = os.clock()
        if now - Kill.lastFire < 2 then return end
        local last = Kill.pending[#Kill.pending]
        if last and now - last < 1.2 then return end
        Kill.pending[#Kill.pending + 1] = now
        tryMatch()
    end
    local function hookCharacter(p, char)
        task.spawn(function()
            local hum = char:WaitForChild("Humanoid", 10)
            if not hum then return end
            local last = hum.Health
            local dead = false
            local function onDead()
                if dead then return end
                dead = true
                local hrp = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso")
                    or char:FindFirstChild("Head")
                local cf = hrp and hrp.CFrame or CFrame.new(0, 0, 0)
                local now = os.clock()
                local d = {
                    player = p, char = char, cf = cf, t = now, name = p.DisplayName,
                    fired = false, consumed = false,
                }
                Kill.deaths[#Kill.deaths + 1] = d
                for i = #Kill.deaths, 1, -1 do
                    if now - Kill.deaths[i].t > 8 then table.remove(Kill.deaths, i) end
                end
                if taggedMine(hum, char) then
                    d.consumed = true
                    fireKill(d)
                elseif Kill.hasStat or Kill.hasRemote then
                    tryMatch()
                else
                    local lh = Kill.lastHit[p]
                    if lh and now - lh < 3 then
                        d.consumed = true
                        fireKill(d)
                    end
                end
            end
            hum.HealthChanged:Connect(function(h)
                if h < last and os.clock() - Kill.lastAct < 1.5 then
                    local mine = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                    local theirs = char:FindFirstChild("HumanoidRootPart")
                    if mine and theirs and (mine.Position - theirs.Position).Magnitude < 400 then
                        Kill.lastHit[p] = os.clock()
                    end
                end
                last = h
                if h <= 0 then onDead() end
            end)
            hum.Died:Connect(onDead)
        end)
    end
    local function hookPlayer(p)
        if p == LocalPlayer then return end
        if p.Character then hookCharacter(p, p.Character) end
        track(p.CharacterAdded:Connect(function(char) hookCharacter(p, char) end))
    end
    local KILL_STAT = { "kill", "elim", "frag", "takedown", "kos" }
    local function statLike(name)
        return hasAny(norm(name), KILL_STAT)
    end
    local function hookStat(v)
        if Kill.statVals[v] ~= nil then return end
        Kill.statVals[v] = v.Value
        Kill.hasStat = true
        track(v.Changed:Connect(function(nv)
            local oldv = Kill.statVals[v]
            Kill.statVals[v] = nv
            if type(nv) == "number" and type(oldv) == "number" and nv > oldv then
                addCredit()
            end
        end))
    end
    local REMOTE_TERMS = { "kill", "elim", "knock", "defeat", "slain" }
    local function onRemote(...)
        local args = table.pack(...)
        for i = 1, args.n do
            if argIsMe(args[i], 0) then
                Kill.hasRemote = true
                addCredit()
                return
            end
        end
    end
    local function hookRemotes()
        local n, count = 0, 0
        for _, d in ipairs(game:GetDescendants()) do
            count = count + 1
            if count % 3000 == 0 then task.wait() end
            if d:IsA("RemoteEvent") and hasAny(norm(d.Name), REMOTE_TERMS) then
                n = n + 1
                if n > 40 then break end
                track(d.OnClientEvent:Connect(onRemote))
            end
        end
    end
    local function initKills()
        for _, p in ipairs(Players:GetPlayers()) do hookPlayer(p) end
        track(Players.PlayerAdded:Connect(hookPlayer))
        track(UIS.InputBegan:Connect(function(input)
            local t = input.UserInputType
            if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch
                or t == Enum.UserInputType.Keyboard or t == Enum.UserInputType.Gamepad1 then
                Kill.lastAct = os.clock()
            end
        end))
        for _, d in ipairs(LocalPlayer:GetDescendants()) do
            if (d:IsA("IntValue") or d:IsA("NumberValue")) and statLike(d.Name)
                and not d:FindFirstAncestorOfClass("Backpack") then
                hookStat(d)
            end
        end
        track(LocalPlayer.DescendantAdded:Connect(function(d)
            if (d:IsA("IntValue") or d:IsA("NumberValue")) and statLike(d.Name) then hookStat(d) end
        end))
        for name, val in pairs(LocalPlayer:GetAttributes()) do
            if statLike(name) and type(val) == "number" then
                Kill.attrVals[name] = val
                Kill.hasStat = true
            end
        end
        track(LocalPlayer.AttributeChanged:Connect(function(name)
            if not statLike(name) then return end
            local v = LocalPlayer:GetAttribute(name)
            if type(v) ~= "number" then return end
            local oldv = Kill.attrVals[name]
            Kill.attrVals[name] = v
            Kill.hasStat = true
            if oldv ~= nil and v > oldv then addCredit() end
        end))
        task.spawn(hookRemotes)
    end
    local View = { token = 0, built = 0, limit = PAGE, list = {}, more = nil }
    local cards = {}
    local function isApplied(entry)
        if entry.tab == "effects" then
            return Kill.entry == entry
        end
        local rec = Applied[entry.cat]
        return rec ~= nil and rec.entry == entry
    end
    paintCards = function()
        for entry, c in pairs(cards) do
            if c.card.Parent then
                local sel = Selected[entry.tab] == entry
                c.st.Color = sel and IC.gold or IC.btnLine
                c.st.Transparency = sel and 0.05 or 0.7
                c.dot.Visible = isApplied(entry)
            end
        end
    end
    local function selectEntry(entry)
        Selected[entry.tab] = entry
        showSelected(entry)
        paintCards()
    end
    local function makeCard(entry, order)
        local card = new("TextButton", {
            Parent = listFrame, BackgroundColor3 = IC.btnBg, BackgroundTransparency = 0.35,
            AutoButtonColor = false, Text = "", BorderSizePixel = 0, LayoutOrder = order,
        })
        corner(card, 5)
        local st = stroke(card, IC.btnLine, 1, 0.7)
        local imgHost = new("Frame", {
            Parent = card, Position = UDim2.fromOffset(4, 4), Size = UDim2.new(1, -8, 0, 70),
            BackgroundTransparency = 1, BorderSizePixel = 0, ClipsDescendants = true,
        })
        renderVisual(imgHost, entry, false)
        new("TextLabel", {
            Parent = card, Position = UDim2.fromOffset(4, 76), Size = UDim2.new(1, -8, 0, 18),
            BackgroundTransparency = 1, Text = entry.name, Font = Enum.Font.GothamMedium, TextSize = 10,
            TextColor3 = IC.title, TextTruncate = Enum.TextTruncate.AtEnd,
        })
        local dot = new("Frame", {
            Parent = card, Position = UDim2.fromOffset(7, 7), Size = UDim2.fromOffset(7, 7),
            BackgroundColor3 = T.green, BorderSizePixel = 0, Visible = isApplied(entry), ZIndex = 3,
        })
        corner(dot, 4)
        cards[entry] = { card = card, st = st, dot = dot }
        card.MouseButton1Click:Connect(function() selectEntry(entry) end)
        card.MouseEnter:Connect(function()
            if touchOnly then return end
            if Selected[entry.tab] ~= entry then tween(st, TweenInfo.new(0.12), { Transparency = 0.4 }) end
        end)
        card.MouseLeave:Connect(function()
            if Selected[entry.tab] ~= entry then tween(st, TweenInfo.new(0.12), { Transparency = 0.7 }) end
        end)
    end
    local function filterList()
        local q = string.lower(string.match(input.Text, "^%s*(.-)%s*$") or "")
        local res = {}
        for _, e in ipairs(Data[activeTab]) do
            if q == "" or string.find(e.lname, q, 1, true) then res[#res + 1] = e end
        end
        return res
    end
    local function clearCards()
        for _, c in ipairs(listFrame:GetChildren()) do
            if c:IsA("GuiObject") then c:Destroy() end
        end
        cards = {}
        View.more = nil
    end
    local function buildCards(reset)
        View.token = View.token + 1
        local my = View.token
        if reset then
            clearCards()
            View.built = 0
            View.limit = PAGE
            View.list = filterList()
            listFrame.CanvasPosition = Vector2.new(0, 0)
        else
            if View.more then
                View.more:Destroy()
                View.more = nil
            end
        end
        local list = View.list
        countLabel.Text = #list .. TAB_INFO[activeTab].plural
        if #list == 0 then
            emptyLabel.Visible = true
            if not Scan.done then
                emptyLabel.Text = "Escaneando juego..."
            else
                emptyLabel.Text = TAB_INFO[activeTab].empty
            end
            return
        end
        emptyLabel.Visible = false
        local target = math.min(View.limit, #list)
        for i = View.built + 1, target do
            if View.token ~= my then return end
            makeCard(list[i], i)
            View.built = i
            if i % 2 == 0 then task.wait() end
        end
        if View.token ~= my then return end
        paintCards()
        if #list > View.built then
            local more = new("TextButton", {
                Parent = listFrame, BackgroundColor3 = IC.btnBgMain, BackgroundTransparency = 0.35,
                AutoButtonColor = false, Text = "Ver mas (" .. (#list - View.built) .. ")",
                Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = WHITE, BorderSizePixel = 0,
                LayoutOrder = 1000000,
            })
            corner(more, 5)
            stroke(more, IC.gold, 1, 0.5)
            View.more = more
            more.MouseButton1Click:Connect(function()
                View.limit = View.limit + PAGE
                task.spawn(buildCards, false)
            end)
        end
    end
    local function updateLabels()
        local info = TAB_INFO[activeTab]
        btnApply.label.Text = info.apply
        btnRemove.label.Text = info.remove
        input.PlaceholderText = info.ph
    end
    local function setTab(name)
        activeTab = name
        local info = TweenInfo.new(0.15)
        for key, btn in pairs(tabButtons) do
            local on = key == name
            tween(btn, info, {
                BackgroundTransparency = on and 0.25 or 1,
                TextColor3 = on and WHITE or IC.soft,
            })
            tween(tabStrokes[key], info, { Transparency = on and 0.4 or 1 })
        end
        updateLabels()
        showSelected(Selected[name])
        task.spawn(buildCards, true)
    end
    local function moveEntry(entry)
        if entry.tab ~= "knives" and entry.tab ~= "guns" then return end
        local from = entry.tab
        local to = from == "knives" and "guns" or "knives"
        local rec = Applied[entry.cat]
        if rec and rec.entry == entry then dropWeapon(entry.cat) end
        for i, e in ipairs(Data[from]) do
            if e == entry then
                table.remove(Data[from], i)
                break
            end
        end
        entry.cat = entry.cat == "melee" and "gun" or "melee"
        entry.tab = to
        Data[to][#Data[to] + 1] = entry
        table.sort(Data[to], function(a, b) return a.lname < b.lname end)
        env.NexvyrCatOverride[entry.lname] = entry.cat
        Selected[from] = nil
        Selected[to] = entry
        setTab(to)
        setStatus("Movido a " .. (to == "guns" and "Pistolas" or "Cuchillos") .. ".", T.green)
    end
    local function removeFrom(list, e)
        for i, x in ipairs(list) do
            if x == e then
                table.remove(list, i)
                return
            end
        end
    end
    pairBtn.btn.MouseButton1Click:Connect(function()
        if activeTab ~= "guns" then return end
        local e = Selected.guns
        if not e then
            setStatus("Selecciona una pistola.", T.warn)
            return
        end
        if e.parts then
            if Applied.gun and Applied.gun.entry == e then dropWeapon("gun") end
            removeFrom(Data.guns, e)
            for _, x in ipairs(e.parts) do Data.guns[#Data.guns + 1] = x end
            table.sort(Data.guns, function(a, b) return a.lname < b.lname end)
            Selected.guns = e.parts[1]
            setTab("guns")
            setStatus("Par separado.", IC.soft)
            return
        end
        if not pairA then
            pairA = e
            setStatus("1ra: " .. e.name .. ". Elige la 2da y toca Unir.", IC.soft)
            refreshPairBtn()
            return
        end
        if pairA == e then
            setStatus("Elige una pistola distinta.", T.warn)
            return
        end
        local A, B = pairA, e
        pairA = nil
        removeFrom(Data.guns, A)
        removeFrom(Data.guns, B)
        local merged = {
            tab = "guns", cat = "gun", dual = true, pair = B, parts = { A, B },
            name = A.name .. " + " .. B.name, lname = (A.name .. " " .. B.name):lower(),
            inst = A.inst, tex = A.tex, isTool = A.isTool,
        }
        Data.guns[#Data.guns + 1] = merged
        table.sort(Data.guns, function(a, b) return a.lname < b.lname end)
        Selected.guns = merged
        setTab("guns")
        setStatus("Unidas: " .. merged.name, T.green)
    end)
    local function runScan()
        if Scan.running then return end
        Scan.running = true
        Scan.done = false
        setStatus("Escaneando todo el juego...", IC.soft)
        setProgress(0.05)
        local weapons, effects = {}, {}
        local seenW, sigW, seenE = {}, {}, {}
        local cE = { n = 0 }
        local all = {}
        pcall(function() all = allInstances() end)
        setProgress(0.2)
        pcall(function() scanWeapons(all, weapons, seenW, sigW) end)
        setProgress(0.35)
        for _, root in ipairs(scanRoots()) do
            pcall(function() scanGeneric(root, false, KILL_CFG, effects, seenE, cE) end)
        end
        setProgress(0.5)
        pcall(function() priorityScan(all, effects, seenE) end)
        pcall(function() libraryScan(all, effects, seenE) end)
        pcall(function() storageFxScan(all, effects, seenE) end)
        setProgress(0.62)
        setStatus("Leyendo datos del juego...", IC.soft)
        pcall(function() harvestData(all, weapons, seenW, sigW, effects, seenE) end)
        setProgress(0.78)
        setStatus("Leyendo la GUI del juego...", IC.soft)
        pcall(function() buildGuiMap() end)
        pcall(function() guiDiscover(weapons, seenW, sigW) end)
        setProgress(0.88)
        pcall(function() attachIcons(effects, weapons) end)
        setProgress(0.95)
        do
            local DUAL_KEYS = { "duality", "eclipse" }
            for _, key in ipairs(DUAL_KEYS) do
                local dual, rest = {}, {}
                for _, e in ipairs(weapons) do
                    if squash(e.name):find(key, 1, true) then
                        dual[#dual + 1] = e
                    else
                        rest[#rest + 1] = e
                    end
                end
                if #dual > 0 then
                    table.sort(dual, function(a, b)
                        if #a.name ~= #b.name then return #a.name < #b.name end
                        return a.lname < b.lname
                    end)
                    local main, second = dual[1], nil
                    for i = 2, #dual do
                        if dual[i].inst ~= main.inst then
                            second = dual[i]
                            break
                        end
                    end
                    main.origName = main.lname
                    main.name = key:sub(1, 1):upper() .. key:sub(2)
                    main.lname = key
                    main.cat, main.dual, main.pair = "gun", true, second
                    rest[#rest + 1] = main
                end
                weapons = rest
            end
        end
        local knives, guns = {}, {}
        local ov = env.NexvyrCatOverride
        for _, e in ipairs(weapons) do
            if ov[e.lname] then e.cat = ov[e.lname] end
            if e.cat == "melee" then
                e.tab = "knives"
                knives[#knives + 1] = e
            else
                e.tab = "guns"
                guns[#guns + 1] = e
            end
        end
        table.sort(knives, function(a, b) return a.lname < b.lname end)
        table.sort(guns, function(a, b) return a.lname < b.lname end)
        table.sort(effects, function(a, b)
            if a.priority ~= b.priority then return a.priority end
            if a.lib ~= b.lib then return not a.lib end
            return a.lname < b.lname
        end)
        Data.knives, Data.guns, Data.effects = knives, guns, effects
        Scan.done = true
        Scan.running = false
        setStatus(#knives .. " cuchillos | " .. #guns .. " pistolas | " .. #effects .. " efectos.", T.green)
        setProgress(1)
        task.delay(0.6, function() setProgress(0) end)
        buildCards(true)
    end
    local function doSearch()
        buildCards(true)
        setStatus(#View.list .. TAB_INFO[activeTab].plural .. ".", IC.soft)
    end
    btnSearch.btn.MouseButton1Click:Connect(function() task.spawn(doSearch) end)
    input.FocusLost:Connect(function(enter)
        if enter then task.spawn(doSearch) end
    end)
    local typeToken = 0
    track(input:GetPropertyChangedSignal("Text"):Connect(function()
        typeToken = typeToken + 1
        local my = typeToken
        task.delay(0.25, function()
            if typeToken == my then buildCards(true) end
        end)
    end))
    btnMove.btn.MouseButton1Click:Connect(function()
        local e = Selected[activeTab]
        if e then moveEntry(e) end
    end)
    btnApply.btn.MouseButton1Click:Connect(function()
        task.spawn(function()
            if busy then return end
            local entry = Selected[activeTab]
            if not entry then
                setStatus("Selecciona uno primero.", T.warn)
                return
            end
            busy = true
            setStatus("Aplicando...", IC.soft)
            setProgress(0.5)
            local ok, success, msg
            if activeTab == "effects" then
                if existsInGame(entry.inst) then
                    Kill.entry = entry
                    ok, success, msg = true, true, "Efecto activo: " .. entry.name
                else
                    ok, success, msg = true, false, "Ese efecto ya no existe en el juego."
                end
            else
                ok, success, msg = pcall(applyWeapon, entry)
            end
            if not ok then
                setStatus("Error: " .. tostring(success), T.red)
                setProgress(0)
            elseif success then
                setStatus(msg, T.green)
                setProgress(1)
                task.delay(0.6, function() setProgress(0) end)
            else
                setStatus(tostring(msg), T.red)
                setProgress(0)
            end
            paintCards()
            busy = false
        end)
    end)
    btnRemove.btn.MouseButton1Click:Connect(function()
        task.spawn(function()
            if busy then return end
            if activeTab == "effects" then
                if not Kill.entry then
                    setStatus("No hay kill effect activo.", T.warn)
                    return
                end
                Kill.entry = nil
                setStatus("Kill effect borrado.", IC.soft)
            else
                local cat = TAB_INFO[activeTab].cat
                if not Applied[cat] then
                    setStatus("No hay skin aplicada.", T.warn)
                    return
                end
                pcall(dropWeapon, cat)
                setStatus("Skin borrada, original restaurado.", IC.soft)
            end
            paintCards()
        end)
    end)
    for key, btn in pairs(tabButtons) do
        btn.MouseButton1Click:Connect(function() setTab(key) end)
    end
    local FW, FH = 174, 46
    local floatRoot = new("Frame", {
        Parent = gui, Size = UDim2.fromOffset(FW, FH), Position = UDim2.fromOffset(20, 100),
        BackgroundTransparency = 1, Visible = false, Active = true,
    })
    local floatBtn = new("TextButton", {
        Parent = floatRoot, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, AutoButtonColor = false,
        Text = "", BorderSizePixel = 0, ClipsDescendants = true,
    })
    corner(floatBtn, 23)
    -- Fondo neutro de la libreria: sin la imagen ni los tonos propios de JulyHub.
    floatBtn.BackgroundColor3 = BLACK
    floatBtn.BackgroundTransparency = 0.12
    local floatStroke = stroke(floatBtn, WHITE, 1.8, 0.18)
    local floatGrad = grad(floatStroke, Color3.fromRGB(115, 190, 235), Color3.fromRGB(235, 95, 115), 45)
    tween(floatGrad, TweenInfo.new(6, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1), { Rotation = 405 })
    local floatTitle = new("TextLabel", {
        Parent = floatBtn, AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, -18, 1, -4),
        BackgroundTransparency = 1, Text = "🍓JulyHub",
        Font = Enum.Font.GothamBold, TextSize = 17,
        TextColor3 = Color3.fromRGB(245, 248, 255),
        TextStrokeColor3 = Color3.fromRGB(12, 12, 24), TextStrokeTransparency = 0.42,
        TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Center,
        TextScaled = false, ZIndex = 20, Active = false,
    })
    local titleGradient = new("UIGradient", {
        Parent = floatTitle,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(190, 225, 255)),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 225, 230)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(170, 205, 245)),
        }),
    })
    tween(titleGradient, TweenInfo.new(4, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1), { Rotation = 360 })
    local floatScale = new("UIScale", { Parent = floatBtn, Scale = 0 })
    local token = 0
    local floatPlaced = false
    local TI_CLOSE = TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
    local TI_FLOAT_OUT = TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
    local function floatDelta()
        local fx = floatRoot.Position.X.Offset + FW / 2
        local fy = floatRoot.Position.Y.Offset + FH / 2
        local rx = Root.Position.X.Offset + (W * BASE) / 2
        local ry = Root.Position.Y.Offset + (H * BASE) / 2
        return fx - rx, fy - ry
    end
    local function openWindow()
        token = token + 1
        local my = token
        local fromFloat = floatPlaced and floatRoot.Visible
        Root.Visible = true
        Window.GroupTransparency = 1
        if fromFloat then
            local dx, dy = floatDelta()
            Window.Position = UDim2.new(0.5, dx, 0.5, dy)
            winScale.Scale = BASE * 0.2
        else
            Window.Position = UDim2.new(0.5, 0, 0.5, 26)
            winScale.Scale = BASE * 0.8
        end
        Left.Position = UDim2.fromOffset(-30, 52)
        Right.Position = UDim2.fromOffset(260, 52)
        headLine.Size = UDim2.new(0, 0, 0, 1)
        tween(Window, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { GroupTransparency = 0 })
        tween(winScale, TweenInfo.new(0.55, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = BASE })
        tween(Window, TweenInfo.new(0.55, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
            Position = UDim2.fromScale(0.5, 0.5),
        })
        tween(headLine, TweenInfo.new(0.7, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0, false, 0.1), {
            Size = UDim2.new(1, 0, 0, 1),
        })
        tween(Left, TweenInfo.new(0.6, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0, false, 0.08), {
            Position = UDim2.fromOffset(10, 52),
        })
        tween(Right, TweenInfo.new(0.6, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0, false, 0.16), {
            Position = UDim2.fromOffset(210, 52),
        })
        tween(floatScale, TI_FLOAT_OUT, { Scale = 0 }).Completed:Connect(function()
            if token == my then floatRoot.Visible = false end
        end)
    end
    local function minimizeWindow()
        token = token + 1
        local my = token
        if not floatPlaced then
            local vp = UI.viewport()
            local cx = Root.Position.X.Offset + (W * BASE) / 2 - FW / 2
            local cy = Root.Position.Y.Offset + (H * BASE) / 2 - FH / 2
            floatRoot.Position = UDim2.fromOffset(
                math.clamp(cx, 0, math.max(0, vp.X - FW)),
                math.clamp(cy, 0, math.max(0, vp.Y - FH))
            )
            floatPlaced = true
        end
        floatRoot.Visible = true
        floatScale.Scale = 0
        local dx, dy = floatDelta()
        tween(Window, TI_CLOSE, { GroupTransparency = 1, Position = UDim2.new(0.5, dx, 0.5, dy) })
        tween(winScale, TI_CLOSE, { Scale = BASE * 0.2 }).Completed:Connect(function()
            if token == my then
                Root.Visible = false
                Window.Position = UDim2.fromScale(0.5, 0.5)
            end
        end)
        tween(floatScale, TweenInfo.new(0.34, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0, false, 0.12), { Scale = 1 })
    end
    UI.draggable(floatBtn, floatRoot, openWindow,
        function()
            tween(floatScale, TweenInfo.new(0.1), { Scale = 0.92 })
        end,
        function()
            tween(floatScale, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
        end)
    btnMin.MouseButton1Click:Connect(minimizeWindow)
    local function destroyAll()
        local cats = {}
        for cat in pairs(Applied) do cats[#cats + 1] = cat end
        for _, cat in ipairs(cats) do pcall(dropWeapon, cat) end
        if SkinLoop.conn then
            SkinLoop.conn:Disconnect()
            SkinLoop.conn = nil
        end
        Kill.entry = nil
        if Kill.folder then pcall(function() Kill.folder:Destroy() end) end
        if projFolderObj then pcall(function() projFolderObj:Destroy() end) end
        Spin.cam = nil
        for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
        conns = {}
        if gui then gui:Destroy() end
        env.NexvyrToolsVisualCleanup = nil
    end
    env.NexvyrToolsVisualCleanup = destroyAll
    btnClose.MouseButton1Click:Connect(function()
        Modal.show({
            title = "Realmente quieres cerrar?",
            text = "Si cierras la GUI por completo tendras que ejecutar el script otra vez.",
            leftText = "Abrir denuevo", leftStyle = "main",
            rightText = "Cerrar Gui", rightStyle = "danger",
            onRight = function()
                tween(winScale, TI_CLOSE, { Scale = BASE * 0.85 })
                tween(Window, TI_CLOSE, { GroupTransparency = 1 }).Completed:Connect(destroyAll)
            end,
        })
    end)
    updateLabels()
    setTab("knives")
    openWindow()
    initKills()
    task.spawn(runScan)
end
local appOk, appErr = pcall(App)
if not appOk then warn("[NexvyrTV] " .. tostring(appErr)) end
end

Tabs.ArmasVisuales:Paragraph({
    Title = "Armas visuales",
    Content = "Abre el panel completo de pistolas, cuchillos, efectos y Duality. Se carga solo al pulsar el botón para evitar trabajo innecesario en segundo plano."
})

Tabs.ArmasVisuales:Button({
    Title = "Abrir armas visuales",
    Desc = "Pistolas, cuchillos, efectos y Duality (una a cada lado).",
    Icon = "solar:widget-add-bold",
    Variant = "Primary",
    Callback = function()
        task.spawn(LaunchJulyHubArmasVisuales)
    end
})
