print("[AreVisuals] starting...")

task.spawn(function()
	local Players = game:GetService("Players")
	local RunService = game:GetService("RunService")
	local UIS = game:GetService("UserInputService")
	local TweenService = game:GetService("TweenService")
	local Lighting = game:GetService("Lighting")
	local Stats = game:GetService("Stats")
	local StarterGui = game:GetService("StarterGui")

	local player = Players.LocalPlayer
	for _ = 1, 50 do
		if player then break end
		player = Players.LocalPlayer
		task.wait(0.1)
	end
	if not player then return end

	local playerGui = player:FindFirstChildOfClass("PlayerGui") or player:WaitForChild("PlayerGui", 15)
	if not playerGui then return end

	local function cleanupOld()
		local names = {
			"AreVisualsAura", "AreVisualsHat", "AreVisualsOrbit", "AreVisualsSpace",
			"AreVisualsWarp", "AreVisualsWeatherFX", "AreVisualsStarMap", "AreVisualsShoot",
			"AreVisualsOrbRings", "AreVisualsHalos", "AreVisualsWisps", "AreVisualsRune",
			"AreVisuals_Test", "AreVisuals_Lite", "AreVisuals_SpaceTest",
		}
		for _, n in ipairs(names) do
			local w = workspace:FindFirstChild(n)
			local g = playerGui:FindFirstChild(n)
			if w then pcall(function() w:Destroy() end) end
			if g then pcall(function() g:Destroy() end) end
		end
		for _, g in ipairs({"AreVisuals", "AreVisualsHUD"}) do
			local og = playerGui:FindFirstChild(g)
			if og then pcall(function() og:Destroy() end) end
		end
		for _, e in ipairs({"AVSpaceAtmo", "AVSpaceCC", "AVSpaceBloom", "AVThunderFlash", "AVSpaceSkyTint", "AVVibrantCC", "AVFogAtmo", "AVCoronaBloom", "AVCoronaRays", "AreVisualsBlur", "AVNebulaPulseCC", "AVNebulaPulseBloom", "AVStarMapDimCC", "AVStarMapBloom", "AVWarpBloom", "AVShootBloom", "AVAtmo", "AVWeatherCC", "AVHDCC", "AVHDBloom", "AVGodRays", "AVNebulaPulseAtmo", "AVSpaceSkyAtmo"}) do
			local oldE = Lighting:FindFirstChild(e)
			if oldE then pcall(function() oldE:Destroy() end) end
		end
	end
	pcall(cleanupOld)

	local ACCENT = Color3.fromRGB(92, 245, 210)
	local DARK = Color3.fromRGB(16, 20, 26)
	local WHITE = Color3.new(1, 1, 1)
	local MENU_KEY = Enum.KeyCode.RightShift
	local PARK_CF = CFrame.new(0, -1e4, 0)
	local FONT_REG = Enum.Font.GothamMedium
	local FONT_BOLD = Enum.Font.GothamBold

	local unloaded = false
	local conns = {}
	local function trackConn(c)
		if c then table.insert(conns, c) end
		return c
	end

	local menuOpen, blur, BLUR_SIZE = true, nil, 14
	local StreamerMod
	local shownName = function() return tostring(player.Name or "Player") end
	local setMenu = function(_) end

	local accentCbs = {}
	local function onAccent(fn) if type(fn) == "function" then table.insert(accentCbs, fn); pcall(fn) end end
	local function setAccent(c)
		if typeof(c) ~= "Color3" then return end
		ACCENT = c
		for _, f in ipairs(accentCbs) do pcall(f) end
	end
	local function rowOnColor() return Color3.new(math.min(ACCENT.R * 0.72, 1), math.min(ACCENT.G * 0.92, 1), math.min(ACCENT.B * 0.94, 1)) end
	local function rgbStr(c) return string.format("rgb(%d,%d,%d)", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5)) end

	local function new(class, props, parent)
		if unloaded then return nil end
		local ok, o = pcall(function()
			local inst = Instance.new(class)
			for k, v in pairs(props or {}) do pcall(function() inst[k] = v end) end
			if parent then inst.Parent = parent end
			return inst
		end)
		return ok and o or nil
	end

	local function tw(obj, t, props, style, dir)
		if not obj or unloaded then return end
		pcall(function()
			TweenService:Create(obj, TweenInfo.new(t or 0.2, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props or {}):Play()
		end)
	end

	local function corner(p, r) return new("UICorner", {CornerRadius = UDim.new(0, r)}, p) end
	local function text(p, str, sz, props)
		local l = new("TextLabel", {
			BackgroundTransparency = 1, Text = tostring(str or ""), TextSize = sz,
			Font = FONT_REG, TextColor3 = Color3.fromRGB(242, 246, 250),
			TextXAlignment = Enum.TextXAlignment.Left, BorderSizePixel = 0,
		}, nil)
		if not l then return nil end
		for k, v in pairs(props or {}) do pcall(function() l[k] = v end) end
		l.Parent = p
		return l
	end

	local function isPress(i) return i and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) end
	local function fadeFrame(f, on)
		if not f or unloaded then return end
		if on then f.Visible = true; tw(f, 0.2, {BackgroundTransparency = 0.32})
		else
			tw(f, 0.18, {BackgroundTransparency = 1})
			task.delay(0.19, function() if f and f.Parent and f.BackgroundTransparency >= 0.9 then f.Visible = false end end)
		end
	end

	local function getActiveRoot()
		local c = player.Character
		if not c then return nil end
		local h = c:FindFirstChildOfClass("Humanoid")
		if not h or h.Health <= 0 then return nil end
		local r = c:FindFirstChild("HumanoidRootPart")
		return (r and r.Parent) and r or nil, h, c
	end

	local function makeFxPart(parent, shape, mat, col, transp, sz, cf)
		return new("Part", {
			Shape = shape or Enum.PartType.Block, Anchored = true, CanCollide = false,
			CanQuery = false, CanTouch = false, CastShadow = false,
			Material = mat or Enum.Material.Neon, Color = col or WHITE,
			Transparency = transp or 0, Size = sz or Vector3.one, CFrame = cf or PARK_CF,
		}, parent)
	end

	local activeMove, activeEnd, activeScroller
	local function startDrag(onMove, onEnd, scroller)
		if unloaded then return end
		activeMove, activeEnd, activeScroller = onMove, onEnd, scroller
		if scroller then pcall(function() scroller.ScrollingEnabled = false end) end
	end
	trackConn(UIS.InputChanged:Connect(function(i)
		if unloaded then return end
		if activeMove and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then pcall(activeMove, i.Position) end
	end))
	trackConn(UIS.InputEnded:Connect(function(i)
		if unloaded then return end
		if activeMove and isPress(i) then
			local e, s = activeEnd, activeScroller
			activeMove, activeEnd, activeScroller = nil, nil, nil
			if s then pcall(function() s.ScrollingEnabled = true end) end
			if e then pcall(e) end
		end
	end))

	local modules = {}
	local setEnabled
	local function Module(cfg)
		local m = {
			name = cfg.name, key = cfg.key, noToggle = cfg.noToggle, noBind = cfg.noBind,
			enabled = false, v = {}, settings = cfg.settings or {},
			onToggle = cfg.onToggle or function() end, onChange = cfg.onChange or function() end,
		}
		for _, s in ipairs(m.settings) do m.v[s.name] = s.default end
		function m.changed(name, value, autoEnable)
			if unloaded then return end
			m.v[name] = value
			if autoEnable and not m.noToggle and not m.enabled and setEnabled then setEnabled(m, true) end
			pcall(m.onChange, name, value)
		end
		table.insert(modules, m)
		return m
	end

	setEnabled = function(mod, on)
		if unloaded or not mod or mod.enabled == on then return end
		mod.enabled = on
		if mod.setVisual then pcall(mod.setVisual, on) end
		pcall(mod.onToggle, on)
	end

	local hud = new("ScreenGui", {Name = "AreVisualsHUD", ResetOnSpawn = false, DisplayOrder = 5}, playerGui)

	--------------------------------------------------------------------
	-- CAMERA
	--------------------------------------------------------------------
	local aspect = {cur = 1}
	local AspectMod = Module({
		name = "Aspect Ratio", key = Enum.KeyCode.Z,
		settings = {
			{type = "slider", name = "Ratio", min = 0.35, max = 1.35, step = 0.01, default = 0.72},
			{type = "slider", name = "Smooth", min = 2, max = 25, step = 1, default = 12},
		},
	})

	local hyperFov = {cur = 70, saved = 70, hasSaved = false, pulseT = 0}
	local HyperFovMod = Module({
		name = "Hyper FOV", key = Enum.KeyCode.V,
		settings = {
			{type = "slider", name = "FOV", min = 75, max = 128, step = 1, default = 108},
			{type = "slider", name = "Sprint Boost", min = 0, max = 25, step = 1, default = 12},
			{type = "slider", name = "Smooth", min = 4, max = 26, step = 1, default = 16},
		},
		onToggle = function(on)
			local cam = workspace.CurrentCamera
			if on then
				if cam and not hyperFov.hasSaved then hyperFov.saved = cam.FieldOfView; hyperFov.hasSaved = true end
				hyperFov.cur = cam and cam.FieldOfView or (HyperFovMod.v.FOV or 108)
			elseif cam and hyperFov.hasSaved then
				cam.FieldOfView = hyperFov.saved; hyperFov.hasSaved = false
			end
		end,
	})

	local FovPulseMod = Module({
		name = "FOV Pulse",
		settings = {
			{type = "slider", name = "Amount", min = 0.5, max = 6, step = 0.25, default = 2.0},
			{type = "slider", name = "Speed", min = 1, max = 8, step = 0.25, default = 3.2},
		},
	})

	local lookAheadCur = Vector3.zero
	local LookAheadMod = Module({
		name = "Look Ahead",
		settings = {
			{type = "slider", name = "Distance", min = 0.2, max = 3.5, step = 0.1, default = 1.1},
			{type = "slider", name = "Smooth", min = 2, max = 18, step = 1, default = 8},
		},
	})

	local dbd = {off = Vector3.zero, vel = Vector3.zero, roll = 0}
	local DbdMod = Module({
		name = "DBD Movement", key = Enum.KeyCode.U,
		settings = {
			{type = "slider", name = "Lag", min = 0, max = 1.8, step = 0.05, default = 0.65},
			{type = "slider", name = "Sway", min = 0, max = 1.8, step = 0.05, default = 0.55},
			{type = "slider", name = "Stiffness", min = 20, max = 120, step = 5, default = 55},
		},
		onToggle = function(on) if on then dbd.off, dbd.vel, dbd.roll = Vector3.zero, Vector3.zero, 0 end end,
	})

	local shakeT = 0
	local ShakeMod = Module({
		name = "Sprint Shake",
		settings = {
			{type = "slider", name = "Intensity", min = 0.2, max = 4.0, step = 0.1, default = 1.5},
			{type = "slider", name = "Speed", min = 6, max = 28, step = 1, default = 16},
			{type = "toggle", name = "Tilt", default = true},
		},
		onToggle = function(on) if on then shakeT = 0 end end,
	})

	local zoomSaved = {min = 0.5, max = 128}
	local ZoomMod = Module({
		name = "Camera Distance",
		settings = {
			{type = "slider", name = "Max Zoom", min = 15, max = 400, step = 5, default = 120},
			{type = "slider", name = "Min Zoom", min = 0.5, max = 15, step = 0.5, default = 0.5},
		},
		onToggle = function(on)
			pcall(function()
				if on then
					zoomSaved.min, zoomSaved.max = player.CameraMinZoomDistance, player.CameraMaxZoomDistance
					player.CameraMinZoomDistance, player.CameraMaxZoomDistance = ZoomMod.v["Min Zoom"], ZoomMod.v["Max Zoom"]
				else
					player.CameraMinZoomDistance, player.CameraMaxZoomDistance = zoomSaved.min, zoomSaved.max
				end
			end)
		end,
		onChange = function()
			if ZoomMod.enabled then
				pcall(function() player.CameraMinZoomDistance, player.CameraMaxZoomDistance = ZoomMod.v["Min Zoom"], ZoomMod.v["Max Zoom"] end)
			end
		end,
	})

	local strafeTiltCur = 0
	local StrafeTiltMod = Module({
		name = "Strafe Tilt",
		settings = {
			{type = "slider", name = "Tilt Deg", min = 0.5, max = 9, step = 0.25, default = 2.5},
			{type = "slider", name = "Smooth", min = 4, max = 24, step = 1, default = 12},
		},
		onToggle = function(on) if not on then strafeTiltCur = 0 end end,
	})

	local RollOffsetMod = Module({
		name = "Roll Offset",
		settings = {
			{type = "slider", name = "Angle", min = -18, max = 18, step = 1, default = 0},
			{type = "toggle", name = "Auto Strafe", default = false},
		},
	})

	local SprintKickMod = Module({
		name = "Sprint Kick",
		settings = {{type = "slider", name = "Kick", min = 0.1, max = 1.5, step = 0.05, default = 0.45}},
	})

	--------------------------------------------------------------------
	-- HUD (WATERMARK)
	--------------------------------------------------------------------
	local wmAccent = ACCENT
	local wm = new("Frame", {
		Name = "Watermark", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8),
		Size = UDim2.fromOffset(180, 32), BackgroundColor3 = DARK, BackgroundTransparency = 1,
		BorderSizePixel = 0, Visible = false,
	}, hud)
	if wm then corner(wm, 12) end
	local wmLabel = text(wm, "AV", 13, {
		Size = UDim2.fromScale(1, 1), RichText = true, Font = FONT_BOLD,
		TextXAlignment = Enum.TextXAlignment.Center, TextColor3 = WHITE, ZIndex = 5,
	})
	if wmLabel and wm then
		pcall(function()
			wmLabel:GetPropertyChangedSignal("TextBounds"):Connect(function()
				if not unloaded and wm and wm.Parent and wmLabel and wmLabel.Parent then
					wm.Size = UDim2.fromOffset(math.ceil(wmLabel.TextBounds.X) + 40, 32)
				end
			end)
		end)
	end
	local WatermarkMod = Module({
		name = "Watermark", key = Enum.KeyCode.X,
		settings = {
			{type = "toggle", name = "Nick", default = true},
			{type = "toggle", name = "FPS", default = true},
			{type = "toggle", name = "Ping", default = true},
			{type = "toggle", name = "Time", default = true},
		},
		onToggle = function(on) fadeFrame(wm, on) end,
	})

	local function getSafePing()
		local ok, val = pcall(function()
			local net = Stats:FindFirstChild("Network")
			local item = net and net:FindFirstChild("Data Ping", true)
			return (item and item.GetValue) and math.floor(item:GetValue() + 0.5) or nil
		end)
		return ok and val or nil
	end

	do
		local fps, wmAcc = 60, 1
		trackConn(RunService.Heartbeat:Connect(function(dt)
			if unloaded then return end
			fps += (1 / math.max(dt, 1e-4) - fps) * 0.08
			wmAcc += dt
			if WatermarkMod.enabled and wmAcc >= 0.25 and wmLabel then
				wmAcc = 0
				local parts = {string.format('<font color="%s">AV</font>', rgbStr(wmAccent))}
				if WatermarkMod.v.Nick then table.insert(parts, shownName()) end
				if WatermarkMod.v.FPS then table.insert(parts, math.floor(fps + 0.5) .. " fps") end
				if WatermarkMod.v.Ping then local ping = getSafePing(); if ping then table.insert(parts, ping .. " ms") end end
				if WatermarkMod.v.Time then local okT, tStr = pcall(function() return os.date("%H:%M") end); if okT and tStr then table.insert(parts, tStr) end end
				wmLabel.Text = table.concat(parts, "  ·  ")
			end
		end))
	end

	--------------------------------------------------------------------
	-- WORLD (мелкие реалистичные звёзды и пыль без огромных пятен)
	--------------------------------------------------------------------
	local WEATHERS = {
		{name = "Clear", clock = 14.2, bright = 2.35, exposure = 0.08, dens = 0.14, offset = 0.04, haze = 0.22, glare = 0.12, atmo = Color3.fromRGB(220, 238, 252), sat = 0.16},
		{name = "Dusk", clock = 17.6, bright = 1.85, exposure = 0.1, dens = 0.32, offset = 0.18, haze = 1.45, glare = 0.18, atmo = Color3.fromRGB(198, 158, 236), sat = 0.22},
		{name = "Blood Moon", clock = 21.6, bright = 1.55, exposure = 0.1, dens = 0.38, offset = 0.16, haze = 1.4, glare = 0.22, atmo = Color3.fromRGB(238, 108, 126), sat = 0.28},
		{name = "Aurora", clock = 3.2, bright = 1.78, exposure = 0.12, dens = 0.3, offset = 0.2, haze = 1.25, glare = 0.28, atmo = Color3.fromRGB(115, 235, 205), sat = 0.28},
		{name = "Sunset", clock = 18.25, bright = 2.15, exposure = 0.1, dens = 0.34, offset = 0.16, haze = 1.65, glare = 0.42, atmo = Color3.fromRGB(246, 168, 108), sat = 0.24},
	}
	local weather = {idx = 1, color = WHITE, snap = nil, atmo = nil, atmoCreated = false, atmoSnap = nil, cc = nil, breathT = 0}
	local WeatherMod

	local function applyWeather()
		if unloaded or not (WeatherMod and WeatherMod.enabled) then return end
		weather.snap = weather.snap or {ClockTime = Lighting.ClockTime, Brightness = Lighting.Brightness, ExposureCompensation = Lighting.ExposureCompensation}
		if not weather.atmo then
			local ex = Lighting:FindFirstChildOfClass("Atmosphere")
			if ex then
				weather.atmo, weather.atmoCreated = ex, false
				weather.atmoSnap = weather.atmoSnap or {Density = ex.Density, Offset = ex.Offset, Haze = ex.Haze, Glare = ex.Glare, Color = ex.Color}
			else
				weather.atmo, weather.atmoCreated = new("Atmosphere", {Name = "AVAtmo"}, Lighting), true
			end
		end
		weather.cc = weather.cc or new("ColorCorrectionEffect", {Name = "AVWeatherCC"}, Lighting)
		local w, c = WEATHERS[weather.idx] or WEATHERS[1], weather.color
		pcall(function()
			Lighting.ClockTime, Lighting.Brightness, Lighting.ExposureCompensation = w.clock, w.bright, w.exposure
			if weather.atmo and weather.atmo.Parent then
				weather.atmo.Density, weather.atmo.Offset, weather.atmo.Haze, weather.atmo.Glare = w.dens, w.offset, w.haze, w.glare
				weather.atmo.Color = Color3.new(w.atmo.R * c.R, w.atmo.G * c.G, w.atmo.B * c.B)
			end
			if weather.cc and weather.cc.Parent then
				weather.cc.TintColor, weather.cc.Saturation, weather.cc.Contrast = c, w.sat, 0.1
			end
		end)
	end

	local function clearWeather()
		pcall(function() if weather.cc then weather.cc:Destroy() end end); weather.cc = nil
		if weather.atmoCreated then pcall(function() if weather.atmo then weather.atmo:Destroy() end end)
		elseif weather.atmo and weather.atmoSnap then for k, v in pairs(weather.atmoSnap) do pcall(function() weather.atmo[k] = v end) end end
		weather.atmo, weather.atmoCreated, weather.atmoSnap = nil, false, nil
		if weather.snap then for k, v in pairs(weather.snap) do pcall(function() Lighting[k] = v end) end; weather.snap = nil end
	end

	WeatherMod = Module({
		name = "Weather Moods", key = Enum.KeyCode.B,
		settings = {
			{type = "list", name = "Weather", options = {"Clear", "Dusk", "Blood Moon", "Aurora", "Sunset"}, default = 1},
			{type = "color", name = "Color", default = WHITE},
		},
		onToggle = function(on) if on then applyWeather() else clearWeather() end end,
		onChange = function(n, v)
			if n == "Weather" then weather.idx = v elseif n == "Color" then weather.color = v end
			if WeatherMod and not WeatherMod.enabled and setEnabled then setEnabled(WeatherMod, true) end
			applyWeather()
		end,
	})

	local FOG_PRESETS = {
		{name = "Ash Mist", dens = 0.52, offset = 0.12, haze = 2.8, col = Color3.fromRGB(134, 138, 148), bright = 1.35, amb = Color3.fromRGB(72, 74, 82)},
		{name = "Abyss Fog", dens = 0.62, offset = 0.08, haze = 3.2, col = Color3.fromRGB(52, 60, 82), bright = 1.1, amb = Color3.fromRGB(38, 42, 56)},
		{name = "Crimson Haze", dens = 0.54, offset = 0.15, haze = 2.9, col = Color3.fromRGB(158, 58, 72), bright = 1.3, amb = Color3.fromRGB(76, 40, 48)},
		{name = "Frost Veil", dens = 0.48, offset = 0.18, haze = 2.5, col = Color3.fromRGB(178, 214, 236), bright = 1.7, amb = Color3.fromRGB(102, 120, 136)},
		{name = "Void Smoke", dens = 0.68, offset = 0.05, haze = 3.5, col = Color3.fromRGB(38, 36, 50), bright = 1.0, amb = Color3.fromRGB(30, 28, 38)},
	}
	local fogState = {atmo = nil, snap = nil, breathT = 0}
	local FogModesMod
	local function fogClear()
		pcall(function() if fogState.atmo then fogState.atmo:Destroy() end end); fogState.atmo = nil
		if fogState.snap then for k, v in pairs(fogState.snap) do pcall(function() Lighting[k] = v end) end; fogState.snap = nil end
	end
	local function fogApply()
		if unloaded or not (FogModesMod and FogModesMod.enabled) then fogClear(); return end
		local fp = FOG_PRESETS[FogModesMod.v.Fog or 1] or FOG_PRESETS[1]
		local mult = FogModesMod.v.Density or 1.0
		fogState.snap = fogState.snap or {Brightness = Lighting.Brightness, Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient}
		fogState.atmo = fogState.atmo or new("Atmosphere", {Name = "AVFogAtmo"}, Lighting)
		pcall(function()
			Lighting.Brightness, Lighting.Ambient, Lighting.OutdoorAmbient = fp.bright, fp.amb, fp.amb
			if fogState.atmo then
				fogState.atmo.Density, fogState.atmo.Offset, fogState.atmo.Haze, fogState.atmo.Glare, fogState.atmo.Color =
					math.clamp(fp.dens * mult, 0.05, 0.95), fp.offset, fp.haze * mult, 0.1, fp.col
			end
		end)
	end
	FogModesMod = Module({
		name = "Fog Modes",
		settings = {
			{type = "list", name = "Fog", options = {"Ash Mist", "Abyss Fog", "Crimson Haze", "Frost Veil", "Void Smoke"}, default = 1},
			{type = "slider", name = "Density", min = 0.4, max = 1.5, step = 0.1, default = 1.0},
		},
		onToggle = function(on) if on then fogApply() else fogClear() end end,
		onChange = function() if FogModesMod.enabled then fogApply() end end,
	})

	-- DEEP SPACE: только мелкие звёзды и тонкая звёздная пыль без больших пятен
	local SPACE_THEMES = {
		{name = "Deep Nebula", clock = 2.8, bright = 1.65, ambient = Color3.fromRGB(78, 66, 128), outdoor = Color3.fromRGB(118, 98, 185), atmo = Color3.fromRGB(142, 112, 224), dustA = Color3.fromRGB(172, 138, 248), dustB = Color3.fromRGB(122, 208, 248), star = Color3.fromRGB(242, 246, 255), tint = Color3.fromRGB(218, 206, 246)},
		{name = "Event Horizon", clock = 3.2, bright = 1.65, ambient = Color3.fromRGB(56, 80, 122), outdoor = Color3.fromRGB(92, 134, 198), atmo = Color3.fromRGB(98, 168, 242), dustA = Color3.fromRGB(114, 188, 248), dustB = Color3.fromRGB(182, 146, 246), star = Color3.fromRGB(230, 246, 255), tint = Color3.fromRGB(200, 226, 248)},
		{name = "Astral Rift", clock = 3.6, bright = 1.72, ambient = Color3.fromRGB(54, 100, 124), outdoor = Color3.fromRGB(86, 172, 198), atmo = Color3.fromRGB(108, 232, 206), dustA = Color3.fromRGB(118, 242, 214), dustB = Color3.fromRGB(146, 184, 248), star = Color3.fromRGB(234, 254, 250), tint = Color3.fromRGB(200, 244, 236)},
		{name = "Supernova", clock = 4.0, bright = 1.75, ambient = Color3.fromRGB(114, 62, 90), outdoor = Color3.fromRGB(182, 98, 138), atmo = Color3.fromRGB(236, 126, 170), dustA = Color3.fromRGB(246, 146, 182), dustB = Color3.fromRGB(248, 202, 142), star = Color3.fromRGB(254, 244, 248), tint = Color3.fromRGB(248, 212, 228)},
	}
	local space = {folder = nil, part = nil, starEm = nil, brightStarEm = nil, dustEm = nil, microEm = nil, raysEm = nil, fallEm = nil, snap = nil, atmo = nil, atmoCreated = false, cc = nil, bloom = nil}
	local DeepSpaceMod
	local function spaceClear()
		if space.folder then pcall(function() space.folder:Destroy() end); space.folder = nil end
		space.part, space.starEm, space.brightStarEm, space.dustEm, space.microEm, space.raysEm, space.fallEm = nil, nil, nil, nil, nil, nil, nil
		pcall(function() if space.cc then space.cc:Destroy() end end); pcall(function() if space.bloom then space.bloom:Destroy() end end)
		space.cc, space.bloom = nil, nil
		if space.atmoCreated then pcall(function() if space.atmo then space.atmo:Destroy() end end)
		elseif space.atmo and space.atmoSnap then for k, v in pairs(space.atmoSnap) do pcall(function() space.atmo[k] = v end) end end
		space.atmo, space.atmoCreated, space.atmoSnap = nil, false, nil
		if space.snap then for k, v in pairs(space.snap) do pcall(function() Lighting[k] = v end) end; space.snap = nil end
	end
	local function spaceApply()
		if unloaded or not (DeepSpaceMod and DeepSpaceMod.enabled) then spaceClear(); return end
		local th = SPACE_THEMES[DeepSpaceMod.v.Theme] or SPACE_THEMES[1]
		local dens = DeepSpaceMod.v["Star Density"] or 135
		local glow = DeepSpaceMod.v["Nebula Glow"] or 0.45
		space.snap = space.snap or {ClockTime = Lighting.ClockTime, Brightness = Lighting.Brightness, Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient}
		if not space.atmo then
			local ex = Lighting:FindFirstChildOfClass("Atmosphere")
			space.atmo = ex or new("Atmosphere", {Name = "AVSpaceAtmo"}, Lighting)
			space.atmoCreated = (ex == nil)
			if ex then space.atmoSnap = space.atmoSnap or {Density = ex.Density, Offset = ex.Offset, Haze = ex.Haze, Glare = ex.Glare, Color = ex.Color} end
		end
		space.cc = space.cc or new("ColorCorrectionEffect", {Name = "AVSpaceCC"}, Lighting)
		space.bloom = space.bloom or new("BloomEffect", {Name = "AVSpaceBloom"}, Lighting)
		pcall(function()
			Lighting.ClockTime, Lighting.Brightness, Lighting.Ambient, Lighting.OutdoorAmbient = th.clock, th.bright, th.ambient, th.outdoor
			if space.atmo then space.atmo.Density, space.atmo.Offset, space.atmo.Haze, space.atmo.Glare, space.atmo.Color = 0.2, 0.2, 1.5, 0.25, th.atmo end
			if space.cc then space.cc.TintColor, space.cc.Saturation, space.cc.Contrast = th.tint, 0.22, 0.1 end
			if space.bloom then space.bloom.Intensity, space.bloom.Size, space.bloom.Threshold = math.clamp(glow * 0.55, 0.1, 0.55), 22, 0.85 end
		end)
		if not space.folder then
			space.folder = new("Folder", {Name = "AreVisualsSpace"}, workspace)
			if not space.folder then return end
			space.part = makeFxPart(space.folder, Enum.PartType.Block, Enum.Material.SmoothPlastic, WHITE, 1, Vector3.new(150, 74, 150), PARK_CF)
			space.starEm = new("ParticleEmitter", {
				SpreadAngle = Vector2.new(180, 180), Lifetime = NumberRange.new(3.4, 5.8), Speed = NumberRange.new(0.06, 0.22),
				Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.045), NumberSequenceKeypoint.new(0.5, 0.085), NumberSequenceKeypoint.new(1, 0.02)}),
				Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.12), NumberSequenceKeypoint.new(0.5, 0.04), NumberSequenceKeypoint.new(1, 0.8)}),
				LightEmission = 0.85,
			}, space.part)
			space.brightStarEm = new("ParticleEmitter", {
				SpreadAngle = Vector2.new(180, 180), Lifetime = NumberRange.new(2.8, 4.8), Speed = NumberRange.new(0.05, 0.16),
				Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.065), NumberSequenceKeypoint.new(0.5, 0.13), NumberSequenceKeypoint.new(1, 0.03)}),
				Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.18), NumberSequenceKeypoint.new(0.5, 0.08), NumberSequenceKeypoint.new(1, 0.82)}),
				LightEmission = 0.9,
			}, space.part)
			space.dustEm = new("ParticleEmitter", {
				SpreadAngle = Vector2.new(180, 180), Lifetime = NumberRange.new(3.6, 6.0), Speed = NumberRange.new(0.18, 0.55), RotSpeed = NumberRange.new(-10, 10),
				Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.12), NumberSequenceKeypoint.new(0.5, 0.26), NumberSequenceKeypoint.new(1, 0.06)}),
				Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.65), NumberSequenceKeypoint.new(0.5, 0.48), NumberSequenceKeypoint.new(1, 0.92)}),
				LightEmission = 0.65,
			}, space.part)
			space.microEm = new("ParticleEmitter", {
				SpreadAngle = Vector2.new(180, 180), Lifetime = NumberRange.new(2.6, 4.5), Speed = NumberRange.new(0.3, 0.95),
				Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.025), NumberSequenceKeypoint.new(0.5, 0.055), NumberSequenceKeypoint.new(1, 0.015)}),
				Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.18), NumberSequenceKeypoint.new(0.6, 0.08), NumberSequenceKeypoint.new(1, 0.85)}),
				LightEmission = 0.9,
			}, space.part)
			space.raysEm = new("ParticleEmitter", {
				SpreadAngle = Vector2.new(180, 180), Lifetime = NumberRange.new(0.45, 0.8), Speed = NumberRange.new(54, 86), Acceleration = Vector3.new(-22, -20, 12),
				Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.022), NumberSequenceKeypoint.new(0.5, 0.042), NumberSequenceKeypoint.new(1, 0.01)}),
				Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.15), NumberSequenceKeypoint.new(1, 0.9)}),
				LightEmission = 0.85,
			}, space.part)
			space.fallEm = new("ParticleEmitter", {
				Rate = 20, Lifetime = NumberRange.new(0.75, 1.25), Speed = NumberRange.new(44, 72), SpreadAngle = Vector2.new(22, 22), Acceleration = Vector3.new(-16, -32, 6),
				Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.035), NumberSequenceKeypoint.new(0.5, 0.075), NumberSequenceKeypoint.new(1, 0.012)}),
				Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.12), NumberSequenceKeypoint.new(1, 0.88)}),
				LightEmission = 0.85,
			}, space.part)
		end
		if space.starEm then space.starEm.Rate, space.starEm.Color = dens, ColorSequence.new(th.star, th.dustB) end
		if space.brightStarEm then space.brightStarEm.Rate, space.brightStarEm.Color = math.clamp(math.floor(dens * 0.34), 14, 65), ColorSequence.new(WHITE, th.dustA) end
		if space.dustEm then space.dustEm.Rate, space.dustEm.Color = math.max(42, math.floor(dens * 0.72)), ColorSequence.new(th.dustA, th.dustB) end
		if space.microEm then space.microEm.Rate, space.microEm.Color = math.clamp(math.floor(dens * 1.5), 75, 280), ColorSequence.new(th.star, th.dustA) end
		if space.raysEm then space.raysEm.Rate, space.raysEm.Color = (DeepSpaceMod.v["Cosmic Rays"] ~= false) and math.clamp(math.floor(dens * 0.32), 16, 68) or 0, ColorSequence.new(WHITE, th.dustB) end
		if space.fallEm then space.fallEm.Rate, space.fallEm.Color = DeepSpaceMod.v["Falling Stars"] and math.max(16, math.floor(dens * 0.22)) or 0, ColorSequence.new(th.star, th.dustA) end
	end
	DeepSpaceMod = Module({
		name = "Deep Space",
		settings = {
			{type = "list", name = "Theme", options = {"Deep Nebula", "Event Horizon", "Astral Rift", "Supernova"}, default = 1},
			{type = "slider", name = "Star Density", min = 20, max = 180, step = 5, default = 135},
			{type = "slider", name = "Nebula Glow", min = 0.2, max = 1.4, step = 0.05, default = 0.45},
			{type = "toggle", name = "Cosmic Rays", default = true},
			{type = "toggle", name = "Falling Stars", default = true},
		},
		onToggle = function(on) if on then spaceApply() else spaceClear() end end,
		onChange = function() if DeepSpaceMod.enabled then spaceApply() end end,
	})

	-- STARFIELD MAP: только мелкие точки-звёзды и мелкая звёздная пыль (без больших шаров)
	local starmap = {folder = nil, stars = {}, dustPart = nil, dustEm = nil, pollenEm = nil, sparkleEm = nil, dimCc = nil, bloom = nil, t = 0}
	local StarfieldMapMod
	local function starmapClear()
		if starmap.folder then pcall(function() starmap.folder:Destroy() end); starmap.folder = nil end
		starmap.dustPart, starmap.dustEm, starmap.pollenEm, starmap.sparkleEm = nil, nil, nil, nil
		pcall(function() if starmap.dimCc then starmap.dimCc:Destroy() end end); pcall(function() if starmap.bloom then starmap.bloom:Destroy() end end)
		starmap.dimCc, starmap.bloom = nil, nil
		table.clear(starmap.stars)
	end
	local function starmapBuild()
		starmapClear()
		if unloaded or not (StarfieldMapMod and StarfieldMapMod.enabled) then return end
		starmap.folder = new("Folder", {Name = "AreVisualsStarMap"}, workspace)
		if not starmap.folder then return end
		local col = StarfieldMapMod.v.Color or Color3.fromRGB(205, 232, 255)
		local count = math.clamp(math.floor(StarfieldMapMod.v.Stars or 48), 8, 84)
		local spread = StarfieldMapMod.v.Spread or 130
		starmap.dimCc = new("ColorCorrectionEffect", {Name = "AVStarMapDimCC", Brightness = -0.03, Contrast = 0.1, Saturation = 0.2, TintColor = Color3.fromRGB(224, 232, 248)}, Lighting)
		starmap.bloom = new("BloomEffect", {Name = "AVStarMapBloom", Intensity = 0.28, Size = 20, Threshold = 0.85}, Lighting)

		for i = 1, count do
			local ang, r = i * 2.39996, math.sqrt(i / count) * spread
			local pos = Vector3.new(math.cos(ang) * r, 24 + (i % 7) * 9.5, math.sin(ang) * r)
			local sz = 0.065 + (i % 3) * 0.022
			local starCol = (i % 3 == 0) and WHITE or ((i % 2 == 0) and col:Lerp(WHITE, 0.5) or col)
			local core = makeFxPart(starmap.folder, Enum.PartType.Ball, Enum.Material.Neon, starCol, 0.12, Vector3.one * sz, CFrame.new(pos))
			if core then table.insert(starmap.stars, {core = core, base = pos, phase = i * 0.7, baseSz = sz}) end
		end

		starmap.dustPart = makeFxPart(starmap.folder, Enum.PartType.Block, Enum.Material.SmoothPlastic, WHITE, 1, Vector3.new(spread * 1.45, 52, spread * 1.45), PARK_CF)
		starmap.pollenEm = new("ParticleEmitter", {
			Rate = math.clamp(math.floor(count * 3.8), 85, 300), Lifetime = NumberRange.new(3.4, 6.0), Speed = NumberRange.new(0.28, 0.9),
			SpreadAngle = Vector2.new(180, 180), RotSpeed = NumberRange.new(-25, 25),
			Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.035), NumberSequenceKeypoint.new(0.5, 0.075), NumberSequenceKeypoint.new(1, 0.02)}),
			Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.18), NumberSequenceKeypoint.new(0.5, 0.08), NumberSequenceKeypoint.new(1, 0.86)}),
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, col), ColorSequenceKeypoint.new(0.35, Color3.fromRGB(185, 148, 248)),
				ColorSequenceKeypoint.new(0.7, Color3.fromRGB(132, 238, 222)), ColorSequenceKeypoint.new(1, Color3.fromRGB(248, 198, 148)),
			}),
			LightEmission = 0.85,
		}, starmap.dustPart)
		starmap.dustEm = new("ParticleEmitter", {
			Rate = math.max(36, math.floor(count * 1.5)), Lifetime = NumberRange.new(3.6, 6.2), Speed = NumberRange.new(0.18, 0.55), SpreadAngle = Vector2.new(180, 180),
			Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.09), NumberSequenceKeypoint.new(0.5, 0.2), NumberSequenceKeypoint.new(1, 0.05)}),
			Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.68), NumberSequenceKeypoint.new(0.5, 0.52), NumberSequenceKeypoint.new(1, 0.92)}),
			Color = ColorSequence.new(col, Color3.fromRGB(178, 156, 242)), LightEmission = 0.65,
		}, starmap.dustPart)
		starmap.sparkleEm = new("ParticleEmitter", {
			Rate = math.clamp(math.floor(count * 2.2), 50, 185), Lifetime = NumberRange.new(1.8, 3.2), Speed = NumberRange.new(0.35, 1.15), SpreadAngle = Vector2.new(180, 180),
			Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.025), NumberSequenceKeypoint.new(0.5, 0.06), NumberSequenceKeypoint.new(1, 0.015)}),
			Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.22), NumberSequenceKeypoint.new(0.5, 0.08), NumberSequenceKeypoint.new(1, 0.88)}),
			Color = ColorSequence.new(WHITE, col), LightEmission = 0.85,
		}, starmap.dustPart)
	end
	StarfieldMapMod = Module({
		name = "Starfield Map",
		settings = {
			{type = "slider", name = "Stars", min = 8, max = 84, step = 4, default = 48},
			{type = "slider", name = "Spread", min = 50, max = 240, step = 10, default = 130},
			{type = "color", name = "Color", default = Color3.fromRGB(205, 232, 255)},
		},
		onToggle = function(on) if on then starmapBuild() else starmapClear() end end,
		onChange = function() if StarfieldMapMod.enabled then starmapBuild() end end,
	})

	local corona = {bloom = nil, rays = nil}
	local SolarCoronaMod
	local function coronaClear()
		pcall(function() if corona.bloom then corona.bloom:Destroy() end end); pcall(function() if corona.rays then corona.rays:Destroy() end end)
		corona.bloom, corona.rays = nil, nil
	end
	local function coronaApply()
		if unloaded or not (SolarCoronaMod and SolarCoronaMod.enabled) then coronaClear(); return end
		corona.bloom = corona.bloom or new("BloomEffect", {Name = "AVCoronaBloom"}, Lighting)
		corona.rays = corona.rays or new("SunRaysEffect", {Name = "AVCoronaRays"}, Lighting)
		pcall(function()
			if corona.bloom then corona.bloom.Intensity, corona.bloom.Size, corona.bloom.Threshold = math.clamp((SolarCoronaMod.v.Glow or 0.55) * 0.65, 0.1, 0.65), 24, 0.84 end
			if corona.rays then corona.rays.Intensity, corona.rays.Spread = math.clamp((SolarCoronaMod.v.Glow or 0.55) * 0.35, 0.06, 0.35), 0.72 end
		end)
	end
	SolarCoronaMod = Module({
		name = "Solar Corona",
		settings = {
			{type = "slider", name = "Glow", min = 0.15, max = 1.2, step = 0.05, default = 0.55},
			{type = "color", name = "Color", default = Color3.fromRGB(255, 224, 175)},
		},
		onToggle = function(on) if on then coronaApply() else coronaClear() end end,
		onChange = function() if SolarCoronaMod.enabled then coronaApply() end end,
	})

	local shoot = {folder = nil, part = nil, em = nil, sparkEm = nil, dustEm = nil, bloom = nil}
	local ShootingStarsMod
	local function shootClear()
		if shoot.folder then pcall(function() shoot.folder:Destroy() end); shoot.folder = nil end
		shoot.part, shoot.em, shoot.sparkEm, shoot.dustEm = nil, nil, nil, nil
		pcall(function() if shoot.bloom then shoot.bloom:Destroy() end end); shoot.bloom = nil
	end
	local function shootApply()
		if unloaded or not (ShootingStarsMod and ShootingStarsMod.enabled) then shootClear(); return end
		shoot.bloom = shoot.bloom or new("BloomEffect", {Name = "AVShootBloom", Intensity = 0.32, Size = 22, Threshold = 0.84}, Lighting)
		if not shoot.folder then
			shoot.folder = new("Folder", {Name = "AreVisualsShoot"}, workspace)
			if not shoot.folder then return end
			shoot.part = makeFxPart(shoot.folder, Enum.PartType.Block, Enum.Material.SmoothPlastic, WHITE, 1, Vector3.new(136, 44, 136), PARK_CF)
			shoot.em = new("ParticleEmitter", {
				EmissionDirection = Enum.NormalId.Bottom, Lifetime = NumberRange.new(0.85, 1.45), Speed = NumberRange.new(48, 82),
				SpreadAngle = Vector2.new(26, 26), Acceleration = Vector3.new(-24, -46, 10),
				Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.06), NumberSequenceKeypoint.new(0.45, 0.11), NumberSequenceKeypoint.new(1, 0.02)}),
				Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(0.6, 0.2), NumberSequenceKeypoint.new(1, 0.9)}),
				LightEmission = 0.85,
			}, shoot.part)
			shoot.sparkEm = new("ParticleEmitter", {
				EmissionDirection = Enum.NormalId.Bottom, Lifetime = NumberRange.new(0.55, 0.95), Speed = NumberRange.new(36, 62),
				SpreadAngle = Vector2.new(34, 34), Acceleration = Vector3.new(-18, -38, 8),
				Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.035), NumberSequenceKeypoint.new(0.5, 0.065), NumberSequenceKeypoint.new(1, 0.015)}),
				Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.14), NumberSequenceKeypoint.new(1, 0.88)}),
				LightEmission = 0.85,
			}, shoot.part)
			shoot.dustEm = new("ParticleEmitter", {
				SpreadAngle = Vector2.new(180, 180), Lifetime = NumberRange.new(3.0, 5.2), Speed = NumberRange.new(0.2, 0.65),
				Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.03), NumberSequenceKeypoint.new(0.5, 0.07), NumberSequenceKeypoint.new(1, 0.02)}),
				Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.28), NumberSequenceKeypoint.new(0.5, 0.16), NumberSequenceKeypoint.new(1, 0.92)}),
				LightEmission = 0.85,
			}, shoot.part)
		end
		local c, r = ShootingStarsMod.v.Color or Color3.fromRGB(165, 230, 255), ShootingStarsMod.v.Rate or 50
		if shoot.em then shoot.em.Rate, shoot.em.Color = math.max(20, r), ColorSequence.new(WHITE, c) end
		if shoot.sparkEm then shoot.sparkEm.Rate, shoot.sparkEm.Color = math.max(15, math.floor(r * 0.7)), ColorSequence.new(c, WHITE) end
		if shoot.dustEm then shoot.dustEm.Rate, shoot.dustEm.Color = math.max(35, math.floor(r * 1.1)), ColorSequence.new(c, Color3.fromRGB(220, 195, 255)) end
	end
	ShootingStarsMod = Module({
		name = "Shooting Stars",
		settings = {
			{type = "slider", name = "Rate", min = 10, max = 100, step = 5, default = 50},
			{type = "color", name = "Color", default = Color3.fromRGB(165, 230, 255)},
		},
		onToggle = function(on) if on then shootApply() else shootClear() end end,
		onChange = function() if ShootingStarsMod.enabled then shootApply() end end,
	})

	local warp = {folder = nil, part = nil, em = nil, glowEm = nil, dustEm = nil, bloom = nil}
	local WarpStarsMod
	local function warpClear()
		if warp.folder then pcall(function() warp.folder:Destroy() end); warp.folder = nil end
		warp.part, warp.em, warp.glowEm, warp.dustEm = nil, nil, nil, nil
		pcall(function() if warp.bloom then warp.bloom:Destroy() end end); warp.bloom = nil
	end
	local function warpApply()
		if unloaded or not (WarpStarsMod and WarpStarsMod.enabled) then warpClear(); return end
		warp.bloom = warp.bloom or new("BloomEffect", {Name = "AVWarpBloom", Intensity = 0.34, Size = 22, Threshold = 0.84}, Lighting)
		if not warp.folder then
			warp.folder = new("Folder", {Name = "AreVisualsWarp"}, workspace)
			if not warp.folder then return end
			warp.part = makeFxPart(warp.folder, Enum.PartType.Block, Enum.Material.SmoothPlastic, WHITE, 1, Vector3.new(92, 46, 92), PARK_CF)
			warp.em = new("ParticleEmitter", {
				EmissionDirection = Enum.NormalId.Front, Lifetime = NumberRange.new(0.75, 1.35), Speed = NumberRange.new(28, 50), SpreadAngle = Vector2.new(65, 45),
				Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.05), NumberSequenceKeypoint.new(0.5, 0.11), NumberSequenceKeypoint.new(1, 0.025)}),
				Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.12), NumberSequenceKeypoint.new(0.6, 0.18), NumberSequenceKeypoint.new(1, 0.88)}),
				LightEmission = 0.85,
			}, warp.part)
			warp.glowEm = new("ParticleEmitter", {
				EmissionDirection = Enum.NormalId.Front, Lifetime = NumberRange.new(0.65, 1.15), Speed = NumberRange.new(22, 40), SpreadAngle = Vector2.new(75, 55),
				Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.09), NumberSequenceKeypoint.new(0.5, 0.16), NumberSequenceKeypoint.new(1, 0.035)}),
				Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.48), NumberSequenceKeypoint.new(1, 0.94)}),
				LightEmission = 0.85,
			}, warp.part)
			warp.dustEm = new("ParticleEmitter", {
				SpreadAngle = Vector2.new(180, 180), Lifetime = NumberRange.new(2.5, 4.4), Speed = NumberRange.new(0.3, 1.1),
				Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.025), NumberSequenceKeypoint.new(0.5, 0.065), NumberSequenceKeypoint.new(1, 0.015)}),
				Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(0.5, 0.14), NumberSequenceKeypoint.new(1, 0.9)}),
				LightEmission = 0.85,
			}, warp.part)
		end
		local c, d = WarpStarsMod.v.Color or Color3.fromRGB(145, 220, 255), WarpStarsMod.v.Density or 95
		if warp.em then warp.em.Rate, warp.em.Color = math.max(35, d), ColorSequence.new(WHITE, c) end
		if warp.glowEm then warp.glowEm.Rate, warp.glowEm.Color = math.max(20, math.floor(d * 0.55)), ColorSequence.new(c, WHITE) end
		if warp.dustEm then warp.dustEm.Rate, warp.dustEm.Color = math.max(40, math.floor(d * 0.85)), ColorSequence.new(c, Color3.fromRGB(165, 245, 235)) end
	end
	WarpStarsMod = Module({
		name = "Warp Stars",
		settings = {
			{type = "slider", name = "Density", min = 15, max = 160, step = 5, default = 95},
			{type = "color", name = "Color", default = Color3.fromRGB(145, 220, 255)},
		},
		onToggle = function(on) if on then warpApply() else warpClear() end end,
		onChange = function() if WarpStarsMod.enabled then warpApply() end end,
	})

	local nebulaPulse = {cc = nil, bloom = nil, atmo = nil, atmoCreated = false}
	local NebulaPulseMod
	local function nebulaPulseClear()
		pcall(function() if nebulaPulse.cc then nebulaPulse.cc:Destroy() end end); pcall(function() if nebulaPulse.bloom then nebulaPulse.bloom:Destroy() end end)
		if nebulaPulse.atmoCreated then pcall(function() if nebulaPulse.atmo then nebulaPulse.atmo:Destroy() end end) end
		nebulaPulse.cc, nebulaPulse.bloom, nebulaPulse.atmo, nebulaPulse.atmoCreated = nil, nil, nil, false
	end
	local function nebulaPulseApply()
		if unloaded or not (NebulaPulseMod and NebulaPulseMod.enabled) then nebulaPulseClear(); return end
		nebulaPulse.cc = nebulaPulse.cc or new("ColorCorrectionEffect", {Name = "AVNebulaPulseCC"}, Lighting)
		nebulaPulse.bloom = nebulaPulse.bloom or new("BloomEffect", {Name = "AVNebulaPulseBloom"}, Lighting)
		if not nebulaPulse.atmo then
			local ex = Lighting:FindFirstChildOfClass("Atmosphere")
			nebulaPulse.atmo, nebulaPulse.atmoCreated = ex or new("Atmosphere", {Name = "AVNebulaPulseAtmo", Density = 0.24, Offset = 0.18, Haze = 1.6, Glare = 0.22}, Lighting), (ex == nil)
		end
	end
	NebulaPulseMod = Module({
		name = "Nebula Pulse",
		settings = {
			{type = "slider", name = "Speed", min = 0.5, max = 6, step = 0.25, default = 2.4},
			{type = "slider", name = "Depth", min = 0.1, max = 0.75, step = 0.05, default = 0.35},
			{type = "color", name = "Color", default = Color3.fromRGB(175, 135, 255)},
		},
		onToggle = function(on) if on then nebulaPulseApply() else nebulaPulseClear() end end,
		onChange = function() if NebulaPulseMod.enabled then nebulaPulseApply() end end,
	})

	local spaceSky = {cc = nil, atmo = nil, atmoCreated = false, snap = nil}
	local SpaceSkyTintMod
	local function spaceSkyClear()
		pcall(function() if spaceSky.cc then spaceSky.cc:Destroy() end end); spaceSky.cc = nil
		if spaceSky.atmoCreated then pcall(function() if spaceSky.atmo then spaceSky.atmo:Destroy() end end)
		elseif spaceSky.atmo and spaceSky.atmoSnap then for k, v in pairs(spaceSky.atmoSnap) do pcall(function() spaceSky.atmo[k] = v end) end end
		spaceSky.atmo, spaceSky.atmoCreated, spaceSky.atmoSnap = nil, false, nil
		if spaceSky.snap then for k, v in pairs(spaceSky.snap) do pcall(function() Lighting[k] = v end) end; spaceSky.snap = nil end
	end
	local function spaceSkyApply()
		if unloaded or not (SpaceSkyTintMod and SpaceSkyTintMod.enabled) then spaceSkyClear(); return end
		local tint, contr = SpaceSkyTintMod.v.Tint or Color3.fromRGB(175, 195, 255), SpaceSkyTintMod.v.Contrast or 0.16
		spaceSky.snap = spaceSky.snap or {Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient}
		if not spaceSky.atmo then
			local ex = Lighting:FindFirstChildOfClass("Atmosphere")
			spaceSky.atmo, spaceSky.atmoCreated = ex or new("Atmosphere", {Name = "AVSpaceSkyAtmo"}, Lighting), (ex == nil)
			if ex then spaceSky.atmoSnap = {Density = ex.Density, Offset = ex.Offset, Haze = ex.Haze, Glare = ex.Glare, Color = ex.Color, Decay = ex.Decay} end
		end
		spaceSky.cc = spaceSky.cc or new("ColorCorrectionEffect", {Name = "AVSpaceSkyTint"}, Lighting)
		pcall(function()
			Lighting.Ambient = Color3.fromRGB(math.clamp(math.floor(tint.R * 165), 25, 210), math.clamp(math.floor(tint.G * 165), 25, 210), math.clamp(math.floor(tint.B * 180), 35, 225))
			Lighting.OutdoorAmbient = Color3.fromRGB(math.clamp(math.floor(tint.R * 200), 40, 230), math.clamp(math.floor(tint.G * 200), 40, 230), math.clamp(math.floor(tint.B * 215), 50, 240))
			if spaceSky.atmo and spaceSky.atmo.Parent then
				spaceSky.atmo.Density, spaceSky.atmo.Offset, spaceSky.atmo.Haze, spaceSky.atmo.Glare = math.max(spaceSky.atmo.Density, 0.22), 0.2, 1.8, 0.25
				spaceSky.atmo.Color, spaceSky.atmo.Decay = tint, tint:Lerp(Color3.fromRGB(35, 40, 75), 0.45)
			end
			if spaceSky.cc then spaceSky.cc.TintColor, spaceSky.cc.Contrast, spaceSky.cc.Saturation = WHITE:Lerp(tint, 0.55), contr, 0.24 end
		end)
	end
	SpaceSkyTintMod = Module({
		name = "Space Sky Tint",
		settings = {
			{type = "color", name = "Tint", default = Color3.fromRGB(175, 195, 255)},
			{type = "slider", name = "Contrast", min = 0.05, max = 0.5, step = 0.05, default = 0.16},
		},
		onToggle = function(on) if on then spaceSkyApply() else spaceSkyClear() end end,
		onChange = function() if SpaceSkyTintMod.enabled then spaceSkyApply() end end,
	})

	local vibCc
	local VibrantBoostMod = Module({
		name = "Vibrant Boost",
		settings = {
			{type = "slider", name = "Saturation", min = 0.1, max = 0.95, step = 0.05, default = 0.35},
			{type = "slider", name = "Contrast", min = 0.05, max = 0.5, step = 0.05, default = 0.18},
		},
		onToggle = function(on)
			if on then
				vibCc = vibCc or new("ColorCorrectionEffect", {Name = "AVVibrantCC"}, Lighting)
				if vibCc then pcall(function() vibCc.Saturation, vibCc.Contrast = VibrantBoostMod.v.Saturation, VibrantBoostMod.v.Contrast end) end
			else pcall(function() if vibCc then vibCc:Destroy() end end); vibCc = nil end
		end,
		onChange = function()
			if VibrantBoostMod.enabled and vibCc then pcall(function() vibCc.Saturation, vibCc.Contrast = VibrantBoostMod.v.Saturation, VibrantBoostMod.v.Contrast end) end
		end,
	})

	-- ПОГОДА FX: реалистичный снег из облаков, тонкие струи дождя и чёткие ветвистые молнии без крупных пятен
	local wfx = {
		folder = nil, snowPart = nil, snowEm = nil, flakeEm = nil, driftEm = nil, cloudEm = nil,
		rainPart = nil, rainEm = nil, heavyRainEm = nil, stormCloudEm = nil,
		flashCc = nil, flashAcc = 0, nextStrike = 1.5, echoTimer = 0, boltFolder = nil, boltIdx = 0, gustT = 0, lastGustPush = 0,
	}
	local SnowfallMod, ThunderstormMod

	local function ensureWfxFolder() wfx.folder = wfx.folder or new("Folder", {Name = "AreVisualsWeatherFX"}, workspace) end
	local function clearBolt() if wfx.boltFolder then pcall(function() wfx.boltFolder:Destroy() end); wfx.boltFolder = nil end end

	local function cleanupWfxIfEmpty()
		local snowOn, stormOn = SnowfallMod and SnowfallMod.enabled, ThunderstormMod and ThunderstormMod.enabled
		if not stormOn then
			clearBolt()
			pcall(function() if wfx.flashCc then wfx.flashCc:Destroy() end end); wfx.flashCc = nil
			if wfx.rainPart then pcall(function() wfx.rainPart:Destroy() end); wfx.rainPart, wfx.rainEm, wfx.heavyRainEm, wfx.stormCloudEm = nil, nil, nil, nil end
		end
		if not snowOn and not stormOn then
			if wfx.folder then pcall(function() wfx.folder:Destroy() end); wfx.folder = nil end
			wfx.snowPart, wfx.snowEm, wfx.flakeEm, wfx.driftEm, wfx.cloudEm = nil, nil, nil, nil, nil
		end
	end

	local function pickBoltShape(modeSel)
		if modeSel >= 2 and modeSel <= 5 then return modeSel - 1 end
		wfx.boltIdx = (wfx.boltIdx % 4) + 1; return wfx.boltIdx
	end

	local function spawnSingleBolt(parentFolder, originPos, shapeType, windX, idx, total)
		local angle = (idx - 1) * (math.pi * 2 / math.max(total, 1)) + math.random(-28, 28) * 0.01
		local startPos = originPos + Vector3.new(math.cos(angle) * math.random(24, 58), 86, math.sin(angle) * math.random(24, 58))
		local endOffset = Vector3.new(math.random(-14, 14) + windX * 0.65, -86, math.random(-14, 14))
		if shapeType == 1 then endOffset = Vector3.new(math.random(-3, 3) + windX * 0.3, -86, math.random(-3, 3))
		elseif shapeType == 3 then endOffset = Vector3.new(((math.random(0, 1) == 0) and -1 or 1) * math.random(28, 46), -84, math.random(-12, 12))
		elseif shapeType == 4 then endOffset = Vector3.new(math.random(-8, 8), -86, math.random(-8, 8)) end
		local segments = (shapeType == 4) and 18 or 14
		local prev = startPos
		for i = 1, segments do
			local t = i / segments
			local pt = startPos:Lerp(startPos + endOffset, t)
			if shapeType == 1 then pt += Vector3.new(math.sin(i * 1.7) * 0.45, 0, math.cos(i * 1.7) * 0.45)
			elseif shapeType == 2 or shapeType == 3 then
				local jMag = (i < segments) and ((shapeType == 2) and 5.2 or 2.4) or 0
				pt += Vector3.new(math.random(-100, 100) * 0.01 * jMag, 0, math.random(-100, 100) * 0.01 * jMag)
			elseif shapeType == 4 then
				local rad, ang = 4.2 * math.sin(t * math.pi) + 0.8, t * math.pi * 4.5
				pt += Vector3.new(math.cos(ang) * rad, 0, math.sin(ang) * rad)
			end
			local mid, len = (prev + pt) * 0.5, math.max((pt - prev).Magnitude, 0.25)
			local cf = CFrame.lookAt(mid, pt)
			makeFxPart(parentFolder, Enum.PartType.Block, Enum.Material.Neon, Color3.fromRGB(165, 220, 255), 0.16, Vector3.new(0.26, 0.26, len), cf)
			makeFxPart(parentFolder, Enum.PartType.Block, Enum.Material.Neon, WHITE, 0.02, Vector3.new(0.11, 0.11, len * 0.99), cf)
			if i % 4 == 0 and i < segments then
				local branchEnd = pt + Vector3.new(math.random(-10, 10), -math.random(7, 15), math.random(-10, 10))
				local bMid, bLen = (pt + branchEnd) * 0.5, math.max((branchEnd - pt).Magnitude, 0.2)
				makeFxPart(parentFolder, Enum.PartType.Block, Enum.Material.Neon, Color3.fromRGB(190, 232, 255), 0.2, Vector3.new(0.1, 0.1, bLen), CFrame.lookAt(bMid, branchEnd))
			end
			prev = pt
		end
	end

	local function spawnMultiBolts(originPos, count, modeSel, windX)
		if unloaded then return end
		clearBolt(); ensureWfxFolder()
		if not wfx.folder then return end
		local folder = new("Folder", {Name = "LightningBolts"}, wfx.folder)
		if not folder then return end
		wfx.boltFolder = folder
		local n = math.clamp(math.floor(count or 2), 1, 6)
		for idx = 1, n do pcall(spawnSingleBolt, folder, originPos, pickBoltShape(modeSel), windX, idx, n) end
		task.delay(0.28, function() if wfx.boltFolder == folder then clearBolt() end end)
	end

	local function rebuildRain()
		if wfx.rainPart then pcall(function() wfx.rainPart:Destroy() end); wfx.rainPart, wfx.rainEm, wfx.heavyRainEm, wfx.stormCloudEm = nil, nil, nil, nil end
		if unloaded or not (ThunderstormMod and ThunderstormMod.enabled and ThunderstormMod.v.Rain) then return end
		ensureWfxFolder()
		if not wfx.folder then return end
		local hard = (ThunderstormMod.v.Mode == 2)
		local dens = (ThunderstormMod.v["Rain Density"] or 280) * (hard and 1.75 or 1.0)
		local wind = (ThunderstormMod.v.Wind or 6.0) * (hard and 1.65 or 1.0)
		wfx.rainPart = makeFxPart(wfx.folder, Enum.PartType.Block, Enum.Material.SmoothPlastic, WHITE, 1, Vector3.new(136, 2, 136), PARK_CF)
		wfx.rainEm = new("ParticleEmitter", {
			EmissionDirection = Enum.NormalId.Bottom,
			Rate = math.clamp(math.floor(dens * 1.4), 140, 820),
			Lifetime = NumberRange.new(0.68, 1.05),
			Speed = NumberRange.new(hard and 72 or 58, hard and 96 or 78),
			SpreadAngle = Vector2.new(5, 5),
			Acceleration = Vector3.new(wind * 2.8, hard and -78 or -64, -wind * 0.85),
			RotSpeed = NumberRange.new(0, 0),
			Rotation = NumberRange.new(0, 0),
			Squash = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.84), NumberSequenceKeypoint.new(1, 0.88)}),
			Size = NumberSequence.new({NumberSequenceKeypoint.new(0, hard and 0.34 or 0.28), NumberSequenceKeypoint.new(0.5, hard and 0.52 or 0.42), NumberSequenceKeypoint.new(1, hard and 0.3 or 0.24)}),
			Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.34), NumberSequenceKeypoint.new(0.5, 0.24), NumberSequenceKeypoint.new(1, 0.76)}),
			Color = ColorSequence.new(Color3.fromRGB(178, 214, 244), Color3.fromRGB(220, 238, 255)),
			LightEmission = 0.35,
		}, wfx.rainPart)
		wfx.heavyRainEm = new("ParticleEmitter", {
			EmissionDirection = Enum.NormalId.Bottom,
			Rate = math.clamp(math.floor(dens * (hard and 1.15 or 0.72)), 80, 560),
			Lifetime = NumberRange.new(0.58, 0.92),
			Speed = NumberRange.new(78, 104),
			SpreadAngle = Vector2.new(7, 7),
			Acceleration = Vector3.new(wind * 3.2, -84, -wind * 1.0),
			Squash = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.86), NumberSequenceKeypoint.new(1, 0.9)}),
			Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(0.5, 0.6), NumberSequenceKeypoint.new(1, 0.34)}),
			Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.38), NumberSequenceKeypoint.new(0.7, 0.28), NumberSequenceKeypoint.new(1, 0.8)}),
			Color = ColorSequence.new(Color3.fromRGB(162, 204, 240), Color3.fromRGB(210, 232, 252)),
			LightEmission = 0.4,
		}, wfx.rainPart)
		wfx.stormCloudEm = new("ParticleEmitter", {
			EmissionDirection = Enum.NormalId.Top,
			Rate = 18,
			Lifetime = NumberRange.new(4.5, 7.0),
			Speed = NumberRange.new(1.2, 3.2),
			SpreadAngle = Vector2.new(180, 180),
			Acceleration = Vector3.new(wind * 1.3, 0, -wind * 0.4),
			RotSpeed = NumberRange.new(-3, 3),
			Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 4.5), NumberSequenceKeypoint.new(0.5, 8.5), NumberSequenceKeypoint.new(1, 5.5)}),
			Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.95), NumberSequenceKeypoint.new(0.45, 0.76), NumberSequenceKeypoint.new(1, 0.98)}),
			Color = ColorSequence.new(Color3.fromRGB(62, 72, 92), Color3.fromRGB(84, 96, 118)),
			LightEmission = 0.08,
		}, wfx.rainPart)
	end

	local function syncSnowProps()
		if unloaded or not (SnowfallMod and SnowfallMod.enabled) then return end
		local dens, wind, wide = SnowfallMod.v.Density or 210, SnowfallMod.v.Wind or 4.0, (SnowfallMod.v["Wide Area"] ~= false)
		local gust = 1 + 0.32 * math.sin(wfx.gustT * 1.35) + 0.12 * math.cos(wfx.gustT * 2.7)
		local wEff = wind * gust
		if wfx.snowPart then wfx.snowPart.Size = wide and Vector3.new(136, 2, 136) or Vector3.new(84, 2, 84) end
		if wfx.snowEm then wfx.snowEm.Rate, wfx.snowEm.Acceleration = wide and math.floor(dens * 2.1) or math.floor(dens * 1.55), Vector3.new(wEff * 1.4, -10.5, -wEff * 0.6) end
		if wfx.flakeEm then wfx.flakeEm.Rate, wfx.flakeEm.Acceleration = wide and math.floor(dens * 1.25) or math.floor(dens * 0.9), Vector3.new(wEff * 1.1, -8.5, -wEff * 0.45) end
		if wfx.driftEm then wfx.driftEm.Rate, wfx.driftEm.Acceleration = wide and math.floor(dens * 1.55) or math.floor(dens * 1.15), Vector3.new(wEff * 2.2, -13.0, -wEff * 0.9) end
		if wfx.cloudEm then wfx.cloudEm.Acceleration = Vector3.new(wEff * 1.2, 0, -wEff * 0.4) end
	end

	local function rebuildSnow()
		if wfx.snowPart then pcall(function() wfx.snowPart:Destroy() end); wfx.snowPart, wfx.snowEm, wfx.flakeEm, wfx.driftEm, wfx.cloudEm = nil, nil, nil, nil, nil end
		if unloaded or not (SnowfallMod and SnowfallMod.enabled) then cleanupWfxIfEmpty(); return end
		ensureWfxFolder()
		if not wfx.folder then return end
		wfx.snowPart = makeFxPart(wfx.folder, Enum.PartType.Block, Enum.Material.SmoothPlastic, WHITE, 1, Vector3.new(136, 2, 136), PARK_CF)
		wfx.cloudEm = new("ParticleEmitter", {
			EmissionDirection = Enum.NormalId.Top,
			Rate = 20,
			Lifetime = NumberRange.new(5.0, 8.0),
			Speed = NumberRange.new(1.0, 2.8),
			SpreadAngle = Vector2.new(180, 180),
			Acceleration = Vector3.new(4.0, 0, -1.5),
			RotSpeed = NumberRange.new(-3, 3),
			Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 5.0), NumberSequenceKeypoint.new(0.5, 9.5), NumberSequenceKeypoint.new(1, 6.0)}),
			Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.96), NumberSequenceKeypoint.new(0.45, 0.78), NumberSequenceKeypoint.new(1, 0.98)}),
			Color = ColorSequence.new(Color3.fromRGB(205, 216, 232), Color3.fromRGB(232, 240, 250)),
			LightEmission = 0.15,
		}, wfx.snowPart)
		wfx.snowEm = new("ParticleEmitter", {
			EmissionDirection = Enum.NormalId.Bottom, Rate = 380, Lifetime = NumberRange.new(4.2, 6.6), Speed = NumberRange.new(8.5, 14.5),
			SpreadAngle = Vector2.new(26, 26), Acceleration = Vector3.new(4.5, -10.5, -2.0), RotSpeed = NumberRange.new(-90, 90), Rotation = NumberRange.new(0, 360),
			Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.14), NumberSequenceKeypoint.new(0.25, 0.24), NumberSequenceKeypoint.new(0.75, 0.26), NumberSequenceKeypoint.new(1, 0.14)}),
			Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.12), NumberSequenceKeypoint.new(0.2, 0.08), NumberSequenceKeypoint.new(0.85, 0.16), NumberSequenceKeypoint.new(1, 0.65)}),
			Color = ColorSequence.new(WHITE, Color3.fromRGB(232, 246, 255)), LightEmission = 0.55,
		}, wfx.snowPart)
		wfx.flakeEm = new("ParticleEmitter", {
			EmissionDirection = Enum.NormalId.Bottom, Rate = 220, Lifetime = NumberRange.new(4.5, 7.0), Speed = NumberRange.new(6.5, 11.5),
			SpreadAngle = Vector2.new(22, 22), Acceleration = Vector3.new(3.2, -8.5, -1.5), RotSpeed = NumberRange.new(-60, 60), Rotation = NumberRange.new(0, 360),
			Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.16), NumberSequenceKeypoint.new(0.5, 0.28), NumberSequenceKeypoint.new(1, 0.16)}),
			Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.14), NumberSequenceKeypoint.new(0.8, 0.2), NumberSequenceKeypoint.new(1, 0.68)}),
			Color = ColorSequence.new(Color3.fromRGB(240, 248, 255), WHITE), LightEmission = 0.62,
		}, wfx.snowPart)
		wfx.driftEm = new("ParticleEmitter", {
			EmissionDirection = Enum.NormalId.Bottom, Rate = 270, Lifetime = NumberRange.new(3.2, 5.0), Speed = NumberRange.new(12, 19),
			SpreadAngle = Vector2.new(34, 34), Acceleration = Vector3.new(6.8, -13.0, -2.8), RotSpeed = NumberRange.new(-110, 110),
			Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.09), NumberSequenceKeypoint.new(0.5, 0.16), NumberSequenceKeypoint.new(1, 0.09)}),
			Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.14), NumberSequenceKeypoint.new(0.85, 0.22), NumberSequenceKeypoint.new(1, 0.68)}),
			Color = ColorSequence.new(Color3.fromRGB(218, 240, 255), WHITE), LightEmission = 0.55,
		}, wfx.snowPart)
		syncSnowProps()
		pcall(function() wfx.cloudEm:Emit(10); wfx.snowEm:Emit(70); wfx.flakeEm:Emit(40); wfx.driftEm:Emit(50) end)
	end

	SnowfallMod = Module({
		name = "Snowfall",
		settings = {
			{type = "slider", name = "Density", min = 60, max = 300, step = 10, default = 210},
			{type = "slider", name = "Wind", min = 0, max = 12, step = 0.5, default = 4.0},
			{type = "toggle", name = "Wide Area", default = true},
		},
		onToggle = function() rebuildSnow() end,
		onChange = function() if SnowfallMod.enabled then if not wfx.snowPart then rebuildSnow() else syncSnowProps() end end end,
	})

	ThunderstormMod = Module({
		name = "Thunderstorm",
		settings = {
			{type = "list", name = "Mode", options = {"Storm", "Hard Storm"}, default = 1},
			{type = "slider", name = "Bolts Count", min = 1, max = 6, step = 1, default = 2},
			{type = "list", name = "Bolt Type", options = {"Mixed", "Straight", "Jagged", "Slanted", "Spiral"}, default = 1},
			{type = "slider", name = "Flash Power", min = 0.08, max = 0.55, step = 0.02, default = 0.2},
			{type = "toggle", name = "Rain", default = true},
			{type = "slider", name = "Rain Density", min = 100, max = 420, step = 10, default = 280},
			{type = "slider", name = "Wind", min = 0, max = 14, step = 0.5, default = 6.0},
		},
		onToggle = function(on)
			if on then
				wfx.flashCc = wfx.flashCc or new("ColorCorrectionEffect", {Name = "AVThunderFlash", TintColor = Color3.fromRGB(190, 216, 255), Brightness = 0}, Lighting)
				wfx.flashAcc, wfx.nextStrike, wfx.echoTimer = 0, math.random(100, 300) * 0.01, 0
				rebuildRain()
			else cleanupWfxIfEmpty() end
		end,
		onChange = function(n)
			if ThunderstormMod.enabled and (n == "Mode" or n == "Rain" or n == "Rain Density" or n == "Wind") then rebuildRain() end
		end,
	})

	local fbSnap
	local FullbrightMod = Module({
		name = "Fullbright",
		settings = {
			{type = "slider", name = "Brightness", min = 1, max = 5, step = 0.5, default = 2.4},
			{type = "color", name = "Tint", default = Color3.fromRGB(215, 222, 245)},
		},
		onToggle = function(on)
			pcall(function()
				if on then
					fbSnap = {Brightness = Lighting.Brightness, Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient}
					local t = FullbrightMod.v.Tint
					Lighting.Brightness, Lighting.Ambient, Lighting.OutdoorAmbient = FullbrightMod.v.Brightness, Color3.new(t.R * 0.95, t.G * 0.95, t.B * 0.95), t
				elseif fbSnap then Lighting.Brightness, Lighting.Ambient, Lighting.OutdoorAmbient = fbSnap.Brightness, fbSnap.Ambient, fbSnap.OutdoorAmbient; fbSnap = nil end
			end)
		end,
		onChange = function()
			if FullbrightMod.enabled then pcall(function() local t = FullbrightMod.v.Tint; Lighting.Brightness, Lighting.Ambient, Lighting.OutdoorAmbient = FullbrightMod.v.Brightness, Color3.new(t.R * 0.95, t.G * 0.95, t.B * 0.95), t end) end
		end,
	})

	local hdSnap, hdCc, hdBloom
	local HdLightingMod = Module({
		name = "HD Lighting",
		settings = {
			{type = "slider", name = "Sharpness", min = 0, max = 0.5, step = 0.05, default = 0.22},
			{type = "slider", name = "Soft Glow", min = 0, max = 0.95, step = 0.05, default = 0.25},
			{type = "slider", name = "Saturation", min = -0.2, max = 0.6, step = 0.05, default = 0.22},
		},
		onToggle = function(on)
			if on then
				hdSnap = hdSnap or {Brightness = Lighting.Brightness, ExposureCompensation = Lighting.ExposureCompensation, Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient}
				hdCc = hdCc or new("ColorCorrectionEffect", {Name = "AVHDCC"}, Lighting)
				hdBloom = hdBloom or new("BloomEffect", {Name = "AVHDBloom", Size = 22, Threshold = 0.88}, Lighting)
				pcall(function()
					Lighting.Brightness, Lighting.ExposureCompensation, Lighting.Ambient, Lighting.OutdoorAmbient = math.max(Lighting.Brightness, 2.4), 0.12, Color3.fromRGB(132, 138, 152), Color3.fromRGB(172, 180, 198)
					if hdCc then hdCc.Contrast, hdCc.Saturation = HdLightingMod.v.Sharpness, HdLightingMod.v.Saturation end
					if hdBloom then hdBloom.Intensity = HdLightingMod.v["Soft Glow"] end
				end)
			else
				pcall(function() if hdCc then hdCc:Destroy() end end); pcall(function() if hdBloom then hdBloom:Destroy() end end); hdCc, hdBloom = nil, nil
				if hdSnap then for k, v in pairs(hdSnap) do pcall(function() Lighting[k] = v end) end; hdSnap = nil end
			end
		end,
		onChange = function()
			if HdLightingMod.enabled then pcall(function()
				if hdCc then hdCc.Contrast, hdCc.Saturation = HdLightingMod.v.Sharpness, HdLightingMod.v.Saturation end
				if hdBloom then hdBloom.Intensity = HdLightingMod.v["Soft Glow"] end
			end) end
		end,
	})

	local grRays
	local GodRaysMod = Module({
		name = "God Rays",
		settings = {
			{type = "slider", name = "Intensity", min = 0.1, max = 0.95, step = 0.05, default = 0.35},
			{type = "slider", name = "Spread", min = 0.2, max = 1, step = 0.05, default = 0.8},
		},
		onToggle = function(on)
			if on then
				grRays = grRays or new("SunRaysEffect", {Name = "AVGodRays"}, Lighting)
				if grRays then pcall(function() grRays.Intensity, grRays.Spread = GodRaysMod.v.Intensity, GodRaysMod.v.Spread end) end
			else pcall(function() if grRays then grRays:Destroy() end end); grRays = nil end
		end,
		onChange = function() if GodRaysMod.enabled and grRays then pcall(function() grRays.Intensity, grRays.Spread = GodRaysMod.v.Intensity, GodRaysMod.v.Spread end) end end,
	})

	local SKYBOXES = {
		{name = "Default", faces = {Bk = "rbxasset://textures/sky/sky512_bk.tex", Dn = "rbxasset://textures/sky/sky512_dn.tex", Ft = "rbxasset://textures/sky/sky512_ft.tex", Lf = "rbxasset://textures/sky/sky512_lf.tex", Rt = "rbxasset://textures/sky/sky512_rt.tex", Up = "rbxasset://textures/sky/sky512_up.tex"}},
	}
	local function addSky(bk, dn, ft, lf, rt, up)
		local function id(n) return "rbxassetid://" .. n end
		table.insert(SKYBOXES, {name = tostring(#SKYBOXES), preview = "rbxthumb://type=Asset&id=" .. ft .. "&w=150&h=150", faces = {Bk = id(bk), Dn = id(dn), Ft = id(ft), Lf = id(lf), Rt = id(rt), Up = id(up)}})
	end
	addSky(144933338, 144931530, 144933262, 144933244, 144933299, 144931564)
	addSky(2570432999, 2570433005, 2570432998, 2570433000, 2570432997, 2570432996)
	addSky(151165214, 151165197, 151165224, 151165191, 151165206, 151165227)
	addSky(323494035, 323494368, 323494130, 323494252, 323494067, 323493360)

	local skyState = {sky = nil, hidden = {}}
	local SkyMod
	local function applySky()
		if unloaded or not (SkyMod and SkyMod.enabled) then return end
		if skyState.sky then pcall(function() skyState.sky:Destroy() end); skyState.sky = nil end
		local def = SKYBOXES[SkyMod.v.Sky] or SKYBOXES[1]
		local sky = new("Sky", {Name = "AVSky"}, Lighting)
		if sky then for k, v in pairs(def.faces) do pcall(function() sky["Skybox" .. k] = v end) end; skyState.sky = sky end
	end
	local function clearSky()
		if skyState.sky then pcall(function() skyState.sky:Destroy() end); skyState.sky = nil end
		for _, c in ipairs(skyState.hidden) do if c then pcall(function() c.Parent = Lighting end) end end
		table.clear(skyState.hidden)
	end
	SkyMod = Module({
		name = "Skybox", key = Enum.KeyCode.J,
		settings = {{type = "gallery", name = "Sky", items = SKYBOXES, default = 2}},
		onToggle = function(on)
			if on then
				for _, c in ipairs(Lighting:GetChildren()) do if c:IsA("Sky") then table.insert(skyState.hidden, c); pcall(function() c.Parent = nil end) end end
				applySky()
			else clearSky() end
		end,
		onChange = function() applySky() end,
	})

	--------------------------------------------------------------------
	-- PLAYER (CHAMS, BODY GLOW, HALOS, SOUL WISPS, GROUND RUNE, HAT, AURA)
	--------------------------------------------------------------------
	local chams = {hl = nil, saved = {}, hue = 0, acc = 0}
	local ChamsMod
	local function chamsClear()
		for part, st in pairs(chams.saved) do if part and part.Parent then pcall(function() part.Material, part.Color = st.m, st.c end) end end
		table.clear(chams.saved)
		if chams.hl then pcall(function() chams.hl:Destroy() end); chams.hl = nil end
	end
	local function chamsApply()
		local char = player.Character
		if unloaded or not (char and ChamsMod and ChamsMod.enabled) then return end
		local mode, col = ChamsMod.v.Mode, ChamsMod.v.Color
		if mode == 1 then
			if chams.hl then pcall(function() chams.hl:Destroy() end); chams.hl = nil end
			for _, d in ipairs(char:GetDescendants()) do
				if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" then
					chams.saved[d] = chams.saved[d] or {m = d.Material, c = d.Color}
					pcall(function() d.Material, d.Color = Enum.Material.ForceField, col end)
				end
			end
		else
			for part, st in pairs(chams.saved) do if part and part.Parent then pcall(function() part.Material, part.Color = st.m, st.c end) end end
			table.clear(chams.saved)
			chams.hl = chams.hl or new("Highlight", {Name = "AVChams", Adornee = char, DepthMode = Enum.HighlightDepthMode.Occluded}, char)
			if chams.hl then pcall(function()
				if mode == 2 then chams.hl.FillColor, chams.hl.FillTransparency, chams.hl.OutlineTransparency = col, 0, 1
				else chams.hl.FillTransparency, chams.hl.OutlineColor, chams.hl.OutlineTransparency = 0.2, WHITE, 0.2 end
			end) end
		end
	end
	ChamsMod = Module({
		name = "Self Chams", key = Enum.KeyCode.K,
		settings = {
			{type = "list", name = "Mode", options = {"ForceField", "Flat", "Chromatic"}, default = 1},
			{type = "color", name = "Color", default = ACCENT},
		},
		onToggle = function(on) if on then chamsApply() else chamsClear() end end,
		onChange = function() chamsApply() end,
	})
	trackConn(RunService.Heartbeat:Connect(function(dt)
		if unloaded or not (ChamsMod and ChamsMod.enabled) then return end
		chams.acc += dt
		if ChamsMod.v.Mode == 3 and chams.hl then
			chams.hue = (chams.hue + dt * 0.25) % 1
			pcall(function() chams.hl.FillColor = Color3.fromHSV(chams.hue, 0.9, 1) end)
		end
		if chams.acc > 0.75 then chams.acc = 0; chamsApply() end
	end))
	trackConn(player.CharacterAdded:Connect(function() if unloaded then return end; task.wait(0.7); table.clear(chams.saved); chams.hl = nil; chamsApply() end))

	local bodyGlowHl
	local BodyGlowMod
	local function bodyGlowApply()
		local char = player.Character
		if unloaded or not (BodyGlowMod and BodyGlowMod.enabled and char) then
			if bodyGlowHl then pcall(function() bodyGlowHl:Destroy() end); bodyGlowHl = nil end; return
		end
		bodyGlowHl = bodyGlowHl or new("Highlight", {Name = "AVBodyGlow", Adornee = char, DepthMode = Enum.HighlightDepthMode.Occluded}, char)
		if bodyGlowHl then pcall(function()
			bodyGlowHl.FillColor, bodyGlowHl.OutlineColor = BodyGlowMod.v.Color or ACCENT, (BodyGlowMod.v.Color or ACCENT):Lerp(WHITE, 0.35)
			bodyGlowHl.FillTransparency, bodyGlowHl.OutlineTransparency = math.clamp(1 - (BodyGlowMod.v.Glow or 0.45), 0.2, 0.92), 0.15
		end) end
	end
	BodyGlowMod = Module({
		name = "Body Glow",
		settings = {
			{type = "color", name = "Color", default = ACCENT},
			{type = "slider", name = "Glow", min = 0.1, max = 0.8, step = 0.05, default = 0.45},
		},
		onToggle = function() bodyGlowApply() end,
		onChange = function() bodyGlowApply() end,
	})
	trackConn(player.CharacterAdded:Connect(function() if unloaded then return end; bodyGlowHl = nil; if BodyGlowMod.enabled then task.defer(bodyGlowApply) end end))

	local halos = {folder = nil, items = {}, t = 0}
	local HalosMod
	local function halosClear()
		if halos.folder then pcall(function() halos.folder:Destroy() end); halos.folder = nil end
		table.clear(halos.items)
	end
	local function halosBuild()
		halosClear()
		if unloaded or not (HalosMod and HalosMod.enabled) then return end
		halos.folder = new("Folder", {Name = "AreVisualsHalos"}, workspace)
		if not halos.folder then return end
		local style = HalosMod.v.Style or 1
		local count = math.clamp(math.floor(HalosMod.v.Count or 2), 1, 5)
		local rad = HalosMod.v.Radius or 1.45
		local col = HalosMod.v.Color or Color3.fromRGB(255, 225, 130)
		for i = 1, count do
			local r = rad * (1 + (i - 1) * 0.24)
			local ringCol = (i % 2 == 1) and col or col:Lerp(WHITE, 0.42)
			local mainRing = makeFxPart(halos.folder, Enum.PartType.Cylinder, Enum.Material.Neon, ringCol, 0.22, Vector3.new(0.05, r * 2, r * 2), PARK_CF)
			local subList = {}
			if style == 2 or style == 4 or style == 5 then
				for s = 1, 6 do
					local seg = makeFxPart(halos.folder, Enum.PartType.Block, Enum.Material.Neon, WHITE, 0.12, Vector3.new(0.09, 0.09, 0.34), PARK_CF)
					if seg then table.insert(subList, {part = seg, ang = (s - 1) * (math.pi / 3), rad = r + 0.16}) end
				end
			end
			if mainRing then table.insert(halos.items, {ring = mainRing, subs = subList, idx = i, baseR = r}) end
		end
	end
	HalosMod = Module({
		name = "Halos",
		settings = {
			{type = "list", name = "Style", options = {"Solar Ring", "Seraph Crown", "Astral Halo", "Eclipse Arc", "Halo Shards"}, default = 1},
			{type = "slider", name = "Count", min = 1, max = 5, step = 1, default = 2},
			{type = "slider", name = "Radius", min = 0.8, max = 2.6, step = 0.1, default = 1.45},
			{type = "slider", name = "Speed", min = 0.5, max = 6, step = 0.25, default = 2.2},
			{type = "color", name = "Color", default = Color3.fromRGB(255, 225, 130)},
		},
		onToggle = function(on) if on then halosBuild() else halosClear() end end,
		onChange = function(n) if HalosMod.enabled and n ~= "Speed" then halosBuild() end end,
	})

	local wisps = {folder = nil, list = {}, t = 0}
	local SoulWispsMod
	local function wispsClear()
		if wisps.folder then pcall(function() wisps.folder:Destroy() end); wisps.folder = nil end
		table.clear(wisps.list)
	end
	local function wispsBuild()
		wispsClear()
		if unloaded or not (SoulWispsMod and SoulWispsMod.enabled) then return end
		wisps.folder = new("Folder", {Name = "AreVisualsWisps"}, workspace)
		if not wisps.folder then return end
		local n = math.clamp(math.floor(SoulWispsMod.v.Count or 6), 2, 12)
		local col = SoulWispsMod.v.Color or Color3.fromRGB(110, 245, 220)
		for i = 1, n do
			local wCol = (i % 2 == 1) and col or col:Lerp(WHITE, 0.45)
			local core = makeFxPart(wisps.folder, Enum.PartType.Ball, Enum.Material.Neon, WHITE, 0.05, Vector3.new(0.14, 0.14, 0.14), PARK_CF)
			local auraP = makeFxPart(wisps.folder, Enum.PartType.Ball, Enum.Material.Neon, wCol, 0.58, Vector3.new(0.28, 0.28, 0.28), PARK_CF)
			if core and auraP then table.insert(wisps.list, {core = core, aura = auraP, idx = i}) end
		end
	end
	SoulWispsMod = Module({
		name = "Soul Wisps",
		settings = {
			{type = "list", name = "Orbit", options = {"Float Ring", "Wave Ribbon", "Shoulder Pair"}, default = 1},
			{type = "slider", name = "Count", min = 2, max = 12, step = 1, default = 6},
			{type = "slider", name = "Radius", min = 1.5, max = 5.5, step = 0.25, default = 3.1},
			{type = "color", name = "Color", default = Color3.fromRGB(110, 245, 220)},
		},
		onToggle = function(on) if on then wispsBuild() else wispsClear() end end,
		onChange = function(n) if SoulWispsMod.enabled and n ~= "Radius" then wispsBuild() end end,
	})

	local rune = {folder = nil, outer = nil, inner = nil, ticks = {}, t = 0}
	local GroundRuneMod
	local function runeClear()
		if rune.folder then pcall(function() rune.folder:Destroy() end); rune.folder = nil end
		rune.outer, rune.inner = nil, nil
		table.clear(rune.ticks)
	end
	local function runeBuild()
		runeClear()
		if unloaded or not (GroundRuneMod and GroundRuneMod.enabled) then return end
		rune.folder = new("Folder", {Name = "AreVisualsRune"}, workspace)
		if not rune.folder then return end
		local rad = GroundRuneMod.v.Radius or 3.6
		local col = GroundRuneMod.v.Color or ACCENT
		rune.outer = makeFxPart(rune.folder, Enum.PartType.Cylinder, Enum.Material.Neon, col, 0.45, Vector3.new(0.04, rad * 2, rad * 2), PARK_CF)
		rune.inner = makeFxPart(rune.folder, Enum.PartType.Cylinder, Enum.Material.Neon, col:Lerp(WHITE, 0.35), 0.32, Vector3.new(0.05, rad * 1.25, rad * 1.25), PARK_CF)
		for i = 1, 8 do
			local tk = makeFxPart(rune.folder, Enum.PartType.Block, Enum.Material.Neon, WHITE, 0.2, Vector3.new(0.12, 0.05, 0.65), PARK_CF)
			if tk then table.insert(rune.ticks, {part = tk, ang = (i - 1) * (math.pi / 4), rad = rad * 0.85}) end
		end
	end
	GroundRuneMod = Module({
		name = "Ground Rune",
		settings = {
			{type = "slider", name = "Radius", min = 2.0, max = 6.5, step = 0.25, default = 3.6},
			{type = "slider", name = "Spin", min = 0.2, max = 4.0, step = 0.2, default = 1.2},
			{type = "color", name = "Color", default = ACCENT},
		},
		onToggle = function(on) if on then runeBuild() else runeClear() end end,
		onChange = function(n) if GroundRuneMod.enabled and n ~= "Spin" then runeBuild() end end,
	})

	local hat = {parts = {}, halo = nil, folder = nil, head = nil, t = 0}
	local HatMod
	local function hatClear()
		if hat.folder then pcall(function() hat.folder:Destroy() end); hat.folder = nil end
		hat.head, hat.halo = nil, nil
		table.clear(hat.parts)
	end
	local function hatBuild(head)
		hatClear()
		if unloaded or not head then return end
		hat.head = head
		hat.folder = new("Folder", {Name = "AreVisualsHat"}, workspace)
		if not hat.folder then return end
		local style, col, scaleK = HatMod.v.Style or 1, HatMod.v.Color or ACCENT, HatMod.v.Scale or 1.0
		local layers = (style == 2 and 16) or (style == 3 and 15) or (style == 5 and 14) or 12
		local maxR = ((style == 2 and 1.75) or (style == 4 and 1.55) or (style == 5 and 1.45) or 1.28) * scaleK
		local heightK = ((style == 2 and 0.56) or (style == 3 and 0.88) or (style == 6 and 0.45) or 0.7) * scaleK
		local dy = heightK / layers
		for i = 0, layers - 1 do
			local prog = i / layers
			local r = (style == 5) and (maxR * (0.45 + 0.55 * math.sin(prog * math.pi))) + 0.04 or (maxR * (1 - prog) + 0.03)
			local disc = makeFxPart(hat.folder, Enum.PartType.Cylinder, Enum.Material.Neon, col, 0.65, Vector3.new(dy + 0.01, r * 2, r * 2), PARK_CF)
			if disc then table.insert(hat.parts, {part = disc, rel = CFrame.new(0, 0.14 + i * dy, 0) * CFrame.Angles(0, 0, math.pi / 2), idx = i}) end
		end
		if HatMod.v.Halo ~= false then
			hat.halo = makeFxPart(hat.folder, Enum.PartType.Cylinder, Enum.Material.Neon, col:Lerp(WHITE, 0.3), 0.62, Vector3.new(0.03, maxR * 2.28, maxR * 2.28), PARK_CF)
		end
	end
	HatMod = Module({
		name = "China Hat", key = Enum.KeyCode.H,
		settings = {
			{type = "list", name = "Style", options = {"Classic Cone", "Wide Samurai", "Astral Spire", "Ronin Cap", "Lotus Crown", "Eclipse Hat"}, default = 1},
			{type = "color", name = "Color", default = ACCENT},
			{type = "slider", name = "Scale", min = 0.6, max = 1.6, step = 0.1, default = 1.0},
			{type = "slider", name = "Spin Speed", min = 0.5, max = 8, step = 0.5, default = 2.5},
			{type = "toggle", name = "Halo", default = true},
			{type = "toggle", name = "Rainbow", default = false},
		},
		onToggle = function(on)
			if on then local _, h, b = getActiveRoot(); local head = h and b and b:FindFirstChild("Head"); if head then hatBuild(head) end
			else hatClear() end
		end,
		onChange = function(n) if HatMod.enabled and hat.head and (n == "Style" or n == "Scale" or n == "Halo") then hatBuild(hat.head) end end,
	})

	local aura = {folder = nil, orbs = {}, t = 0}
	local AuraMod
	local function auraClear() if aura.folder then pcall(function() aura.folder:Destroy() end); aura.folder = nil end; table.clear(aura.orbs) end
	local function auraBuild()
		auraClear()
		if unloaded or not (AuraMod and AuraMod.enabled) then return end
		aura.folder = new("Folder", {Name = "AreVisualsAura"}, workspace)
		if not aura.folder then return end
		local col, count, sz, mode = AuraMod.v.Color or ACCENT, math.clamp(math.floor(AuraMod.v["Orbs Count"] or 14), 2, 28), AuraMod.v["Orb Size"] or 0.18, AuraMod.v.Mode or 1
		local shape = (mode == 4) and Enum.PartType.Block or Enum.PartType.Ball
		for i = 1, count do
			local oCol = (i % 2 == 1) and col or col:Lerp(WHITE, 0.38)
			local core = makeFxPart(aura.folder, shape, Enum.Material.Neon, oCol, 0.12, Vector3.one * sz, PARK_CF)
			local glow = makeFxPart(aura.folder, Enum.PartType.Ball, Enum.Material.Neon, col, 0.66, Vector3.one * (sz * 1.45), PARK_CF)
			if core and glow then table.insert(aura.orbs, {core = core, glow = glow, baseSz = sz}) end
		end
	end
	AuraMod = Module({
		name = "Character Aura", key = Enum.KeyCode.R,
		settings = {
			{type = "list", name = "Mode", options = {"Orbit Ring", "Double Helix", "Pulse Halo", "Prism Vortex", "Solar Crown", "Spiral Wave", "Breath Vortex", "Twin Orbit", "Lotus Ring"}, default = 1},
			{type = "slider", name = "Orbs Count", min = 2, max = 28, step = 1, default = 14},
			{type = "slider", name = "Orb Size", min = 0.08, max = 0.45, step = 0.02, default = 0.18},
			{type = "slider", name = "Radius", min = 1.2, max = 6.0, step = 0.1, default = 2.9},
			{type = "slider", name = "Speed", min = 0.5, max = 5.5, step = 0.1, default = 1.8},
			{type = "color", name = "Color", default = ACCENT},
		},
		onToggle = function(on) if on then auraBuild() else auraClear() end end,
		onChange = function(n) if AuraMod.enabled and (n == "Mode" or n == "Orbs Count" or n == "Orb Size" or n == "Color") then auraBuild() end end,
	})
	trackConn(player.CharacterAdded:Connect(function() if not unloaded and AuraMod.enabled then task.defer(function() if not unloaded and AuraMod.enabled then auraBuild() end end) end end))

	--------------------------------------------------------------------
	-- SETTINGS & UI
	--------------------------------------------------------------------
	local sm = {tracked = {}, conns = {}, applying = false}
	local PH = "__AV_PH__"
	local function smName()
		local n = StreamerMod and StreamerMod.v and StreamerMod.v.Name
		return (not n or n:match("^%s*$")) and "Streamer" or tostring(n)
	end
	local function smEsc(s) return (s:gsub("[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%0")) end
	local function smReplace(str)
		if type(str) ~= "string" then return str end
		local out = str
		for _, n in ipairs({player.DisplayName, player.Name}) do
			if type(n) == "string" and n ~= "" and out:find(n, 1, true) then out = out:gsub("%f[%w_]" .. smEsc(n) .. "%f[^%w_]", PH) end
		end
		if out:find(PH, 1, true) then local nn = smName(); out = out:gsub(PH, function() return nn end) end
		return out
	end
	local function smFix(obj)
		if unloaded or not (obj and obj.Parent) then return end
		local t, n = obj.Text, smReplace(obj.Text)
		if n ~= t and sm.tracked[obj] then sm.applying = true; sm.tracked[obj].orig, sm.tracked[obj].repl, obj.Text = t, n, n; sm.applying = false end
	end
	local function smProcess(obj)
		if unloaded or not (obj and (obj:IsA("TextLabel") or obj:IsA("TextButton"))) then return end
		local sg = obj:FindFirstAncestorOfClass("ScreenGui")
		if sg and sg.Name:sub(1, 10) == "AreVisuals" then return end
		if not sm.tracked[obj] then sm.tracked[obj] = {conn = obj:GetPropertyChangedSignal("Text"):Connect(function() if not unloaded and not sm.applying and StreamerMod.enabled then smFix(obj) end end)} end
		smFix(obj)
	end
	StreamerMod = Module({
		name = "Streamer Mode", key = Enum.KeyCode.P,
		settings = {
			{type = "input", name = "Name", placeholder = "Fake nickname", default = "Streamer"},
			{type = "toggle", name = "Hide Playerlist", default = true},
		},
		onToggle = function(on)
			if on then
				for _, d in ipairs(playerGui:GetDescendants()) do smProcess(d) end
				table.insert(sm.conns, playerGui.DescendantAdded:Connect(function(d) task.defer(smProcess, d) end))
				if StreamerMod.v["Hide Playerlist"] then pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false) end) end
			else
				for _, c in ipairs(sm.conns) do pcall(function() c:Disconnect() end) end
				table.clear(sm.conns); table.clear(sm.tracked)
				pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, true) end)
			end
		end,
	})
	shownName = function() return (StreamerMod and StreamerMod.enabled) and smName() or tostring(player.Name or "Player") end

	local menuProxy = setmetatable({}, {
		__index = function(_, k) if k == "key" then return MENU_KEY end end,
		__newindex = function(_, k, v) if k == "key" then MENU_KEY = v or Enum.KeyCode.RightShift end end,
	})
	local UIMod = Module({
		name = "UI Theme", noToggle = true, noBind = true,
		settings = {
			{type = "color", name = "Accent", default = ACCENT},
			{type = "menubind", name = "Menu Bind"},
			{type = "slider", name = "Blur", min = 0, max = 30, step = 1, default = 14},
		},
		onChange = function(n, v)
			if n == "Accent" then setAccent(v)
			elseif n == "Blur" then BLUR_SIZE = v; if menuOpen and blur then tw(blur, 0.3, {Size = v}) end end
		end,
	})
	local WMStyleMod = Module({
		name = "Watermark Style", noToggle = true, noBind = true,
		settings = {{type = "color", name = "Accent", default = ACCENT}},
		onChange = function(_, v) wmAccent = v end,
	})

	local UnloadMod
	local function fullUnload()
		if unloaded then return end
		unloaded = true
		for _, m in ipairs(modules) do
			if m.enabled then m.enabled = false; pcall(m.onToggle, false) end
		end
		clearWeather(); fogClear(); spaceClear(); starmapClear(); coronaClear(); shootClear(); warpClear(); nebulaPulseClear(); spaceSkyClear(); clearSky()
		chamsClear(); bodyGlowHl = nil; halosClear(); wispsClear(); runeClear(); hatClear(); auraClear()
		for _, c in ipairs(sm.conns) do pcall(function() c:Disconnect() end) end
		table.clear(sm.conns); table.clear(sm.tracked)
		pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, true) end)
		for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
		table.clear(conns)
		pcall(cleanupOld)
		print("[AreVisuals] unloaded cleanly.")
	end
	UnloadMod = Module({
		name = "Unload Script", noBind = true,
		settings = {},
		onToggle = function(on) if on then fullUnload() end end,
	})

	local PW, GAP, HEADER, ROW_H, PADX = 176, 8, 38, 32, 3
	local MOD_H = ROW_H + PADX * 2
	local TABS_LIST = {
		{name = "World", mods = {WeatherMod, FogModesMod, DeepSpaceMod, StarfieldMapMod, SolarCoronaMod, ShootingStarsMod, WarpStarsMod, NebulaPulseMod, SpaceSkyTintMod, SnowfallMod, ThunderstormMod, FullbrightMod, HdLightingMod, GodRaysMod, VibrantBoostMod, SkyMod}},
		{name = "Player", mods = {ChamsMod, BodyGlowMod, HalosMod, SoulWispsMod, GroundRuneMod, HatMod, AuraMod}},
		{name = "Camera", mods = {AspectMod, HyperFovMod, FovPulseMod, LookAheadMod, DbdMod, ShakeMod, ZoomMod, StrafeTiltMod, RollOffsetMod, SprintKickMod}},
		{name = "HUD", mods = {WatermarkMod}},
		{name = "Settings", mods = {StreamerMod, UIMod, WMStyleMod, UnloadMod}},
	}

	local gui = new("ScreenGui", {Name = "AreVisuals", IgnoreGuiInset = false, ResetOnSpawn = false, DisplayOrder = 10}, playerGui)
	local holder = new("Frame", {BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = true}, gui)
	local uiScale = holder and new("UIScale", {}, holder) or nil
	local scale = 1
	blur = new("BlurEffect", {Name = "AreVisualsBlur", Size = 0}, Lighting)

	setMenu = function(open)
		if unloaded then return end
		menuOpen = not not open
		if holder then pcall(function() holder.Visible = menuOpen end) end
		if blur then pcall(function() blur.Size = menuOpen and BLUR_SIZE or 0 end) end
	end

	local function updateScale()
		if unloaded or not (gui and holder and uiScale) then return end
		local okS, s = pcall(function() return gui.AbsoluteSize end)
		if not okS or not s or s.X <= 0 or s.Y <= 0 then scale = 1; uiScale.Scale = 1; holder.Size = UDim2.fromOffset(1280, 720); return end
		scale = math.clamp(math.min(s.X / (#TABS_LIST * PW + (#TABS_LIST - 1) * GAP + 32), s.Y / 380), 0.48, 1)
		uiScale.Scale = scale
		holder.Size = UDim2.fromOffset(s.X / scale, s.Y / scale)
	end
	if gui then pcall(updateScale); pcall(function() trackConn(gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateScale)) end) end

	local listening
	local function rowFrame(parent, h, order)
		local r = new("Frame", {Size = UDim2.new(1, 0, 0, h), BackgroundColor3 = WHITE, BackgroundTransparency = 0.9, BorderSizePixel = 0, LayoutOrder = order}, parent)
		if r then corner(r, 9) end
		return r
	end
	local function hitButton(parent) return new("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", AutoButtonColor = false}, parent) end

	local function buildSlider(parent, def, mod, order, ctx)
		local row = rowFrame(parent, 42, order)
		if not row then return 42 end
		text(row, def.name, 12, {Size = UDim2.new(0.5, 0, 0, 18), Position = UDim2.fromOffset(10, 4)})
		local val = text(row, "", 12, {Size = UDim2.new(0.4, 0, 0, 18), Position = UDim2.new(0.6, -10, 0, 4), TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = ACCENT})
		local track = new("Frame", {Size = UDim2.new(1, -20, 0, 4), Position = UDim2.new(0, 10, 1, -13), BackgroundColor3 = WHITE, BackgroundTransparency = 0.78, BorderSizePixel = 0}, row)
		local fill = track and new("Frame", {Size = UDim2.fromScale(0, 1), BackgroundColor3 = ACCENT, BorderSizePixel = 0}, track) or nil
		local knob = track and new("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(13, 13), Position = UDim2.fromScale(0, 0.5), BackgroundColor3 = WHITE, BorderSizePixel = 0}, track) or nil
		if track then corner(track, 2) end; if fill then corner(fill, 2) end; if knob then corner(knob, 10) end
		local function render(v)
			local a = math.clamp((v - def.min) / math.max(def.max - def.min, 1e-5), 0, 1)
			if fill and knob then fill.Size, knob.Position = UDim2.fromScale(a, 1), UDim2.fromScale(a, 0.5) end
			if val then val.Text = (v % 1 == 0) and tostring(v) or string.format("%.2f", v) end
		end
		render(mod.v[def.name])
		onAccent(function() if fill then fill.BackgroundColor3 = ACCENT end; if val then val.TextColor3 = ACCENT end end)
		local function fromX(x)
			if not track then return end
			local a = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
			local v = def.min + a * (def.max - def.min)
			if def.step then v = math.floor(v / def.step + 0.5) * def.step end
			v = math.clamp(v, def.min, def.max)
			render(v); if mod.v[def.name] ~= v then mod.changed(def.name, v) end
		end
		local hit = hitButton(row)
		if hit then hit.InputBegan:Connect(function(i) if isPress(i) then fromX(i.Position.X); startDrag(function(pos) fromX(pos.X) end, nil, ctx.scroller) end end) end
		return 42
	end

	local function buildToggle(parent, def, mod, order)
		local row = rowFrame(parent, 32, order)
		if not row then return 32 end
		text(row, def.name, 12, {Size = UDim2.new(0.6, 0, 1, 0), Position = UDim2.fromOffset(12, 0)})
		local box = new("Frame", {AnchorPoint = Vector2.new(1, 0.5), Size = UDim2.fromOffset(34, 18), Position = UDim2.new(1, -12, 0.5, 0), BackgroundColor3 = WHITE, BackgroundTransparency = 0.78, BorderSizePixel = 0}, row)
		local knob = box and new("Frame", {Size = UDim2.fromOffset(14, 14), Position = UDim2.fromOffset(2, 2), BackgroundColor3 = WHITE, BorderSizePixel = 0}, box) or nil
		if box then corner(box, 999) end; if knob then corner(knob, 999) end
		local function render(on)
			if box and knob then box.BackgroundColor3, box.BackgroundTransparency, knob.Position = on and ACCENT or WHITE, on and 0.08 or 0.78, on and UDim2.fromOffset(18, 2) or UDim2.fromOffset(2, 2) end
		end
		render(mod.v[def.name])
		local hit = hitButton(row)
		if hit then hit.MouseButton1Click:Connect(function() local on = not mod.v[def.name]; render(on); mod.changed(def.name, on) end) end
		onAccent(function() render(mod.v[def.name]) end)
		return 32
	end

	local function buildList(parent, def, mod, order)
		local n, h = #def.options, #def.options * 28 + (#def.options - 1) * 4
		local cont = new("Frame", {Size = UDim2.new(1, 0, 0, h), BackgroundTransparency = 1, LayoutOrder = order}, parent)
		if not cont then return h end
		new("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}, cont)
		local items = {}
		local function render(sel)
			for i, f in ipairs(items) do if f then f.BackgroundColor3, f.BackgroundTransparency = i == sel and ACCENT or WHITE, i == sel and 0.45 or 0.9 end end
		end
		for i, o in ipairs(def.options) do
			local f = rowFrame(cont, 28, i)
			if f then
				text(f, o, 12, {Size = UDim2.new(1, -20, 1, 0), Position = UDim2.fromOffset(12, 0)}); items[i] = f
				local hit = hitButton(f); if hit then hit.MouseButton1Click:Connect(function() render(i); mod.changed(def.name, i, false) end) end
			end
		end
		render(mod.v[def.name]); onAccent(function() render(mod.v[def.name]) end)
		return h
	end

	local function buildColor(parent, def, mod, order, ctx)
		local row = rowFrame(parent, 134, order)
		if not row then return 134 end
		local h, s, v = Color3.toHSV(mod.v[def.name] or ACCENT)
		local sv = new("TextButton", {Size = UDim2.new(1, -12, 0, 100), Position = UDim2.fromOffset(6, 6), BackgroundColor3 = Color3.fromHSV(h, 1, 1), Text = "", AutoButtonColor = false, BorderSizePixel = 0}, row)
		local w = sv and new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, BorderSizePixel = 0}, sv) or nil
		local b = sv and new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0}, sv) or nil
		local svKnob = sv and new("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(14, 14), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 3}, sv) or nil
		if sv then corner(sv, 8) end
		if w then corner(w, 8); new("UIGradient", {Transparency = NumberSequence.new(0, 1)}, w) end
		if b then corner(b, 8); new("UIGradient", {Rotation = 90, Transparency = NumberSequence.new(1, 0)}, b) end
		if svKnob then corner(svKnob, 10); new("UIStroke", {Color = WHITE, Thickness = 2}, svKnob) end
		local hue = new("TextButton", {Size = UDim2.new(1, -12, 0, 14), Position = UDim2.fromOffset(6, 114), BackgroundColor3 = WHITE, Text = "", AutoButtonColor = false, BorderSizePixel = 0}, row)
		if hue then
			corner(hue, 7)
			new("UIGradient", {Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromHSV(0, 1, 1)), ColorSequenceKeypoint.new(0.2, Color3.fromHSV(0.2, 1, 1)),
				ColorSequenceKeypoint.new(0.4, Color3.fromHSV(0.4, 1, 1)), ColorSequenceKeypoint.new(0.6, Color3.fromHSV(0.6, 1, 1)),
				ColorSequenceKeypoint.new(0.8, Color3.fromHSV(0.8, 1, 1)), ColorSequenceKeypoint.new(1, Color3.fromHSV(1, 1, 1)),
			})}, hue)
		end
		local hueKnob = hue and new("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(8, 18), BackgroundColor3 = WHITE, BorderSizePixel = 0, ZIndex = 3}, hue) or nil
		if hueKnob then corner(hueKnob, 4) end
		local function render()
			if sv then sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1) end
			if svKnob then svKnob.Position = UDim2.fromScale(s, 1 - v) end
			if hueKnob then hueKnob.Position = UDim2.fromScale(h, 0.5) end
		end
		local function push() render(); mod.changed(def.name, Color3.fromHSV(h, s, v)) end
		render()
		if sv then sv.InputBegan:Connect(function(i) if isPress(i) then
			local function upd(pos) s = math.clamp((pos.X - sv.AbsolutePosition.X) / math.max(sv.AbsoluteSize.X, 1), 0, 1); v = 1 - math.clamp((pos.Y - sv.AbsolutePosition.Y) / math.max(sv.AbsoluteSize.Y, 1), 0, 1); push() end
			upd(i.Position); startDrag(upd, nil, ctx.scroller)
		end end) end
		if hue then hue.InputBegan:Connect(function(i) if isPress(i) then
			local function upd(pos) h = math.clamp((pos.X - hue.AbsolutePosition.X) / math.max(hue.AbsoluteSize.X, 1), 0, 0.999); push() end
			upd(i.Position); startDrag(upd, nil, ctx.scroller)
		end end) end
		return 134
	end

	local function buildInput(parent, def, mod, order)
		local row = rowFrame(parent, 54, order)
		if not row then return 54 end
		text(row, def.name, 12, {Size = UDim2.new(1, -20, 0, 18), Position = UDim2.fromOffset(10, 4)})
		local box = new("TextBox", {Size = UDim2.new(1, -20, 0, 24), Position = UDim2.fromOffset(10, 24), BackgroundColor3 = WHITE, BackgroundTransparency = 0.88, Text = tostring(mod.v[def.name] or ""), PlaceholderText = def.placeholder or "", TextColor3 = WHITE, TextSize = 12, Font = FONT_REG, ClearTextOnFocus = false, BorderSizePixel = 0}, row)
		if box then corner(box, 8); box.FocusLost:Connect(function() mod.changed(def.name, box.Text) end) end
		return 54
	end

	local function buildGallery(parent, def, mod, order)
		local items = def.items or {}
		local rows = math.max(1, math.ceil(#items / 2))
		local h = rows * 62 + (rows - 1) * 6
		local cont = new("Frame", {Size = UDim2.new(1, 0, 0, h), BackgroundTransparency = 1, LayoutOrder = order}, parent)
		if not cont then return h end
		new("UIGridLayout", {CellSize = UDim2.new(0.5, -3, 0, 62), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder}, cont)
		for i, it in ipairs(items) do
			local tile = new("ImageButton", {BackgroundColor3 = Color3.fromRGB(44, 52, 58), Image = it.preview or "", ScaleType = Enum.ScaleType.Crop, AutoButtonColor = false, BorderSizePixel = 0, ClipsDescendants = true, LayoutOrder = i}, cont)
			if tile then
				corner(tile, 9)
				text(tile, it.name, 11, {Size = UDim2.new(1, 0, 0, 18), Position = UDim2.new(0, 0, 1, -18), TextXAlignment = Enum.TextXAlignment.Center, Font = FONT_BOLD, TextColor3 = WHITE})
				tile.MouseButton1Click:Connect(function() mod.changed(def.name, i, false) end)
			end
		end
		return h
	end

	local function buildBind(parent, mod, order, label)
		local row = rowFrame(parent, 30, order)
		if not row then return 30 end
		text(row, label or "Bind", 12, {Size = UDim2.new(0.5, 0, 1, 0), Position = UDim2.fromOffset(10, 0)})
		local val = text(row, "", 12, {Size = UDim2.new(0.5, -10, 1, 0), Position = UDim2.new(0.5, 0, 0, 0), TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = ACCENT})
		local function update() if val then val.Text = mod.key and tostring(mod.key.Name) or "None"; val.TextColor3 = ACCENT end end
		update(); onAccent(update)
		local hit = hitButton(row)
		if hit then hit.MouseButton1Click:Connect(function() listening = {mod = mod, update = update}; if val then val.Text = "..." end end) end
		return 30
	end

	local function buildModule(body, mod, order, ctx)
		if not (body and mod) then return end
		local holderM = new("Frame", {Name = mod.name, Size = UDim2.new(1, 0, 0, MOD_H), BackgroundTransparency = 1, ClipsDescendants = true, LayoutOrder = order}, body)
		if not holderM then return end
		mod.holder = holderM
		local row = new("Frame", {Position = UDim2.fromOffset(PADX, PADX), Size = UDim2.new(1, -PADX * 2, 0, ROW_H), BackgroundColor3 = WHITE, BackgroundTransparency = 0.88, BorderSizePixel = 0}, holderM)
		if not row then return end
		corner(row, 10)
		local nameBtn = new("TextButton", {Size = UDim2.new(1, -34, 1, 0), Position = UDim2.fromOffset(10, 0), BackgroundTransparency = 1, Text = mod.name, TextSize = 12, Font = FONT_REG, TextColor3 = Color3.fromRGB(225, 232, 238), TextXAlignment = Enum.TextXAlignment.Left, AutoButtonColor = false}, row)
		local setBtn = new("TextButton", {Size = UDim2.new(0, 34, 1, 0), Position = UDim2.new(1, -34, 0, 0), BackgroundTransparency = 1, Text = "≡", TextSize = 13, TextColor3 = Color3.fromRGB(210, 218, 224), AutoButtonColor = false}, row)
		local sFrame = new("Frame", {Position = UDim2.fromOffset(PADX, MOD_H + 2), BackgroundTransparency = 1, Size = UDim2.new(1, -PADX * 2, 0, 10)}, holderM)
		if sFrame then new("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}, sFrame) end
		local total, count = 0, 0
		local function add(h) if h then total += h; count += 1 end end
		if sFrame then
			for i, def in ipairs(mod.settings) do
				pcall(function()
					if def.type == "slider" then add(buildSlider(sFrame, def, mod, i, ctx))
					elseif def.type == "toggle" then add(buildToggle(sFrame, def, mod, i))
					elseif def.type == "list" then add(buildList(sFrame, def, mod, i))
					elseif def.type == "color" then add(buildColor(sFrame, def, mod, i, ctx))
					elseif def.type == "input" then add(buildInput(sFrame, def, mod, i))
					elseif def.type == "gallery" then add(buildGallery(sFrame, def, mod, i))
					elseif def.type == "menubind" then add(buildBind(sFrame, menuProxy, i, def.name)) end
				end)
			end
			if not mod.noBind then pcall(function() add(buildBind(sFrame, mod, 100)) end) end
			total += math.max(count - 1, 0) * 4
			sFrame.Size = UDim2.new(1, -PADX * 2, 0, total)
		end
		local openH, open = MOD_H + 2 + total + 6, false
		function mod.setVisual(on)
			pcall(function() row.BackgroundColor3, row.BackgroundTransparency, nameBtn.TextColor3 = on and rowOnColor() or WHITE, on and 0.35 or 0.88, on and WHITE or Color3.fromRGB(225, 232, 238) end)
		end
		local function toggleOpen()
			open = not open
			holderM.Size = UDim2.new(1, 0, 0, open and openH or MOD_H)
			if setBtn then setBtn.TextColor3 = open and ACCENT or Color3.fromRGB(210, 218, 224) end
		end
		if nameBtn then nameBtn.MouseButton1Click:Connect(function() if mod.noToggle then toggleOpen() else setEnabled(mod, not mod.enabled) end end); nameBtn.MouseButton2Click:Connect(toggleOpen) end
		if setBtn then setBtn.MouseButton1Click:Connect(toggleOpen) end
	end

	local panels, zTop = {}, 1
	local function clampX(x)
		local w = (holder and holder.AbsoluteSize.X > 0) and (holder.AbsoluteSize.X / scale) or 1280
		local half = w / 2 - PW / 2
		return math.clamp(x, -half, half)
	end

	if holder then
		for idx, tab in ipairs(TABS_LIST) do
			pcall(function()
				local dx = (idx - (#TABS_LIST + 1) / 2) * (PW + GAP)
				local frame = new("Frame", {Name = tab.name, AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.fromOffset(PW, 120), BackgroundColor3 = DARK, BackgroundTransparency = 0.28, BorderSizePixel = 0, ClipsDescendants = true}, holder)
				if not frame then return end
				corner(frame, 16)
				local header = new("TextButton", {Size = UDim2.new(1, 0, 0, HEADER), BackgroundTransparency = 1, Text = "", AutoButtonColor = false}, frame)
				if header then text(header, tab.name, 14, {Size = UDim2.fromScale(1, 1), Font = FONT_BOLD, TextXAlignment = Enum.TextXAlignment.Center, TextColor3 = WHITE}) end
				local body = new("ScrollingFrame", {Position = UDim2.fromOffset(6, HEADER + 6), Size = UDim2.new(1, -12, 0, 100), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = ACCENT, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.None}, frame)
				if body then new("UIListLayout", {Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder}, body) end
				local p = {name = tab.name, frame = frame, body = body, mods = tab.mods, tx = dx, ty = 50, cx = dx, cy = 50, collapsed = false, searchEmpty = false}
				table.insert(panels, p)
				for i, mod in ipairs(tab.mods) do pcall(buildModule, body, mod, i, {scroller = body}) end
				if header then
					header.InputBegan:Connect(function(i)
						if isPress(i) then
							zTop += 1; frame.ZIndex = zTop
							local sx, sy, ox, oy, moved = i.Position.X, i.Position.Y, p.tx, p.ty, false
							startDrag(function(pos)
								if not moved and (Vector2.new(pos.X, pos.Y) - Vector2.new(sx, sy)).Magnitude > 7 then moved = true end
								if moved then
									local hMax = (holder.AbsoluteSize.Y > 0) and math.max(holder.AbsoluteSize.Y / scale - 70, 0) or 650
									p.tx = clampX(ox + (pos.X - sx) / scale); p.ty = math.clamp(oy + (pos.Y - sy) / scale, 0, hMax)
								end
							end, function() if not moved then p.collapsed = not p.collapsed end end)
						end
					end)
				end
			end)
		end
	end

	local searchBar = holder and new("Frame", {Name = "Search", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -12), Size = UDim2.fromOffset(250, 36), BackgroundColor3 = DARK, BackgroundTransparency = 0.28, BorderSizePixel = 0}, holder) or nil
	if searchBar then corner(searchBar, 12) end
	local searchBox = searchBar and new("TextBox", {Size = UDim2.new(1, -24, 1, 0), Position = UDim2.fromOffset(12, 0), BackgroundTransparency = 1, Text = "", PlaceholderText = "Search", TextColor3 = WHITE, TextSize = 13, Font = FONT_REG, ClearTextOnFocus = false, BorderSizePixel = 0}, searchBar) or nil
	if searchBox then
		searchBox:GetPropertyChangedSignal("Text"):Connect(function()
			if unloaded then return end
			pcall(function()
				local q = searchBox.Text:lower():match("^%s*(.-)%s*$")
				for _, p in ipairs(panels) do
					local tabHit, any = q ~= "" and p.name:lower():find(q, 1, true) ~= nil, false
					for _, m in ipairs(p.mods) do
						if m and m.holder then local match = q == "" or tabHit or m.name:lower():find(q, 1, true) ~= nil; if match then any = true end; m.holder.Visible = match end
					end
					p.searchEmpty = q ~= "" and not any
				end
			end)
		end)
	end

	--------------------------------------------------------------------
	-- ЕДИНЫЙ RENDERSTEPPED
	--------------------------------------------------------------------
	local partsBuf, cfsBuf = {}, {}
	local function pushPart(p, cf)
		if p and p.Parent and cf then local idx = #partsBuf + 1; partsBuf[idx], cfsBuf[idx] = p, cf end
	end
	local fxClock = 0

	trackConn(RunService.RenderStepped:Connect(function(dt)
		if unloaded then return end
		pcall(function()
			local stepDt = math.min(dt, 1 / 20)
			fxClock += stepDt
			local cam = workspace.CurrentCamera
			local root, hum, char = getActiveRoot()

			local spd, flat = 0, Vector3.zero
			if root and hum then
				local okV, v = pcall(function() return root.AssemblyLinearVelocity end)
				if okV and typeof(v) == "Vector3" then flat = Vector3.new(v.X, 0, v.Z); spd = flat.Magnitude end
			end

			if cam then
				if HyperFovMod.enabled then
					local extra = (spd > 12) and (HyperFovMod.v["Sprint Boost"] or 12) or 0
					local pulse = 0
					if FovPulseMod.enabled then hyperFov.pulseT += stepDt * (FovPulseMod.v.Speed or 3.2); pulse = math.sin(hyperFov.pulseT) * (FovPulseMod.v.Amount or 2.0) end
					local targetFov = (HyperFovMod.v.FOV or 108) + extra + pulse
					hyperFov.cur += (targetFov - hyperFov.cur) * (1 - math.exp(-stepDt * (HyperFovMod.v.Smooth or 16)))
					cam.FieldOfView = hyperFov.cur
				end
				local cf = cam.CFrame
				if LookAheadMod.enabled then
					local wantAhead = cf.LookVector * (LookAheadMod.v.Distance or 1.1)
					lookAheadCur += (wantAhead - lookAheadCur) * (1 - math.exp(-stepDt * (LookAheadMod.v.Smooth or 8)))
					cf = cf + lookAheadCur * 0.22
				end
				if DbdMod.enabled and root then
					local kStiff = DbdMod.v.Stiffness or 55
					local target = -flat * (0.09 * DbdMod.v.Lag)
					dbd.vel += ((target - dbd.off) * kStiff - dbd.vel * (2 * math.sqrt(kStiff) * 0.55)) * stepDt
					dbd.off += dbd.vel * stepDt
					local targetRoll = math.clamp(-flat:Dot(cf.RightVector) * 0.004 * DbdMod.v.Sway, -0.08, 0.08)
					dbd.roll += (targetRoll - dbd.roll) * (1 - math.exp(-stepDt * 6))
					cf = (cf + dbd.off) * CFrame.Angles(0, 0, dbd.roll)
				end
				if SprintKickMod.enabled and root and spd > 10 then
					cf = cf * CFrame.new(0, 0, -math.clamp((spd - 10) / 14, 0, 1) * (SprintKickMod.v.Kick or 0.45))
				end
				if ShakeMod.enabled and root and spd > 9 then
					shakeT += stepDt * ShakeMod.v.Speed
					local factor = math.clamp((spd - 9) / 12, 0.25, 1) * 0.22 * ShakeMod.v.Intensity
					local tiltZ = ShakeMod.v.Tilt and (math.sin(shakeT * 0.5) * math.rad(1.4 * ShakeMod.v.Intensity)) or 0
					cf = cf * CFrame.new(math.cos(shakeT * 0.5) * factor, math.abs(math.sin(shakeT)) * factor, 0) * CFrame.Angles(0, 0, tiltZ)
				end
				if StrafeTiltMod.enabled and root then
					local goalTilt = -math.clamp(flat:Dot(cf.RightVector) / 16, -1, 1) * math.rad(StrafeTiltMod.v["Tilt Deg"])
					strafeTiltCur += (goalTilt - strafeTiltCur) * (1 - math.exp(-stepDt * StrafeTiltMod.v.Smooth))
					cf = cf * CFrame.Angles(0, 0, strafeTiltCur)
				end
				if RollOffsetMod.enabled then
					local ang = math.rad(RollOffsetMod.v.Angle or 0)
					if RollOffsetMod.v["Auto Strafe"] and root then ang += -math.clamp(flat:Dot(cf.RightVector) / 16, -1, 1) * math.rad(5) end
					cf = cf * CFrame.Angles(0, 0, ang)
				end
				local wantAspect = AspectMod.enabled and math.max(AspectMod.v.Ratio, 0.05) or 1
				aspect.cur += (wantAspect - aspect.cur) * (1 - math.exp(-stepDt * (AspectMod.v.Smooth or 12)))
				if math.abs(aspect.cur - 1) > 0.002 then cf = cf * CFrame.new(0, 0, 0, 1, 0, 0, 0, aspect.cur, 0, 0, 0, 1) end
				cam.CFrame = cf
			end

			if WeatherMod.enabled and weather.atmo and weather.atmo.Parent then
				weather.breathT += stepDt * 1.15
				local w = WEATHERS[weather.idx] or WEATHERS[1]
				local b = math.sin(weather.breathT) * 0.03
				weather.atmo.Density = math.clamp(w.dens + b, 0.05, 0.95)
				weather.atmo.Haze = math.max(0.1, w.haze + b * 2.0)
			end
			if FogModesMod.enabled and fogState.atmo and fogState.atmo.Parent then
				fogState.breathT += stepDt * 0.9
				local fp = FOG_PRESETS[FogModesMod.v.Fog or 1] or FOG_PRESETS[1]
				local mult = FogModesMod.v.Density or 1.0
				local b = math.sin(fogState.breathT) * 0.035
				fogState.atmo.Density = math.clamp(fp.dens * mult + b, 0.05, 0.95)
			end
			if SnowfallMod.enabled and wfx.snowPart then
				wfx.gustT += stepDt
				if wfx.gustT - wfx.lastGustPush >= 0.08 then
					wfx.lastGustPush = wfx.gustT
					syncSnowProps()
				end
			end

			if NebulaPulseMod.enabled then
				local wave = 0.5 + 0.5 * math.sin(fxClock * (NebulaPulseMod.v.Speed or 2.4))
				local pCol, depth = NebulaPulseMod.v.Color or Color3.fromRGB(175, 135, 255), NebulaPulseMod.v.Depth or 0.35
				if nebulaPulse.cc and nebulaPulse.cc.Parent then
					nebulaPulse.cc.TintColor, nebulaPulse.cc.Saturation, nebulaPulse.cc.Contrast = WHITE:Lerp(pCol, wave * depth * 0.7), wave * depth * 0.35, wave * depth * 0.16
				end
				if nebulaPulse.bloom and nebulaPulse.bloom.Parent then nebulaPulse.bloom.Intensity, nebulaPulse.bloom.Size, nebulaPulse.bloom.Threshold = 0.15 + wave * depth * 0.55, 22, 0.85 end
				if nebulaPulse.atmo and nebulaPulse.atmo.Parent then nebulaPulse.atmo.Color = Color3.fromRGB(190, 204, 236):Lerp(pCol, wave * depth) end
			end

			if StarfieldMapMod.enabled and #starmap.stars > 0 then
				starmap.t += stepDt
				for _, s in ipairs(starmap.stars) do
					if s.core and s.core.Parent then
						local twk = 0.85 + 0.25 * math.sin(starmap.t * 2.5 + s.phase)
						s.core.Size = Vector3.one * (s.baseSz * twk)
						pushPart(s.core, CFrame.new(s.base.X, s.base.Y + math.sin(starmap.t * 0.7 + s.phase) * 0.55, s.base.Z))
					end
				end
			end

			if ThunderstormMod.enabled and wfx.flashCc and wfx.flashCc.Parent then
				local power = (ThunderstormMod.v["Flash Power"] or 0.2) * ((ThunderstormMod.v.Mode == 2) and 1.25 or 1.0)
				wfx.flashAcc += stepDt
				if wfx.flashAcc >= wfx.nextStrike then
					wfx.flashAcc, wfx.nextStrike, wfx.flashCc.Brightness, wfx.echoTimer = 0, math.random(110, 320) * 0.01, power, 0.14
					local anchorPos = (root and root.Position) or (cam and cam.CFrame.Position) or Vector3.zero
					spawnMultiBolts(anchorPos, ThunderstormMod.v["Bolts Count"] or 2, ThunderstormMod.v["Bolt Type"] or 1, ThunderstormMod.v.Wind or 6.0)
				elseif wfx.echoTimer > 0 then
					wfx.echoTimer -= stepDt
					wfx.flashCc.Brightness = (wfx.echoTimer <= 0) and math.max(wfx.flashCc.Brightness, power * 0.5) or math.max(0, wfx.flashCc.Brightness - stepDt * power * 4.2)
				else wfx.flashCc.Brightness = math.max(0, wfx.flashCc.Brightness - stepDt * power * 3.8) end
			end

			table.clear(partsBuf); table.clear(cfsBuf)

			local anchorCenter = (root and root.Position) or (cam and cam.CFrame.Position)
			if cam then
				local cPos = anchorCenter or cam.CFrame.Position
				if DeepSpaceMod.enabled and space.part then pushPart(space.part, CFrame.new(cPos.X, cPos.Y + 6, cPos.Z)) end
				if StarfieldMapMod.enabled and starmap.dustPart then pushPart(starmap.dustPart, CFrame.new(cPos.X, cPos.Y + 14, cPos.Z)) end
				if ShootingStarsMod.enabled and shoot.part then pushPart(shoot.part, CFrame.new(cPos.X, cPos.Y + 24, cPos.Z)) end
				if SnowfallMod.enabled and wfx.snowPart then pushPart(wfx.snowPart, CFrame.new(cPos.X, cPos.Y + 42, cPos.Z)) end
				if ThunderstormMod.enabled and wfx.rainPart then pushPart(wfx.rainPart, CFrame.new(cPos.X, cPos.Y + 38, cPos.Z)) end
				if WarpStarsMod.enabled and warp.part then pushPart(warp.part, CFrame.lookAt(cPos, cPos + cam.CFrame.LookVector)) end
			end

			if HatMod.enabled then
				local head = hum and char and char:FindFirstChild("Head")
				if head then
					if head ~= hat.head then hatBuild(head) end
					hat.t += stepDt
					local breathHat = 1 + 0.04 * math.sin(hat.t * 2.2)
					local anchor = CFrame.new(head.Position.X, head.Position.Y + head.Size.Y * 0.5 + (breathHat - 1) * 0.25, head.Position.Z) * CFrame.Angles(0, hat.t * (HatMod.v["Spin Speed"] or 2.5), 0)
					for i, it in ipairs(hat.parts) do
						if it.part and it.part.Parent then
							it.part.Color = HatMod.v.Rainbow and Color3.fromHSV((hat.t * 0.25 + i * 0.04) % 1, 0.85, 1) or (HatMod.v.Color or ACCENT):Lerp(WHITE, (i / math.max(#hat.parts, 1)) * 0.35)
							pushPart(it.part, anchor * it.rel)
						end
					end
					if hat.halo then pushPart(hat.halo, anchor * CFrame.new(0, 0.28, 0) * CFrame.Angles(0, -hat.t * 1.8, math.pi / 2)) end
				elseif hat.head then hatClear() end
			end

			if HalosMod.enabled and #halos.items > 0 then
				local head = hum and char and char:FindFirstChild("Head")
				local hPos = (head and head.Position + Vector3.new(0, head.Size.Y * 0.5 + 0.55, 0)) or (root and root.Position + Vector3.new(0, 2.8, 0))
				if hPos then
					halos.t += stepDt * (HalosMod.v.Speed or 2.2)
					local style = HalosMod.v.Style or 1
					for _, it in ipairs(halos.items) do
						local dir = (it.idx % 2 == 0) and -1 or 1
						local tiltX = (style == 3) and math.rad(24) or ((style == 4) and math.rad(16) or math.rad(8))
						local breathY = math.sin(halos.t * 2.0 + it.idx) * 0.08
						local ringCf = CFrame.new(hPos + Vector3.new(0, (it.idx - 1) * 0.14 + breathY, 0)) * CFrame.Angles(tiltX, halos.t * dir, math.pi / 2)
						pushPart(it.ring, ringCf)
						for _, sb in ipairs(it.subs) do
							local a = sb.ang + halos.t * 1.6 * dir
							local rPulse = sb.rad + math.sin(halos.t * 2.6 + sb.ang) * 0.06
							local sp = hPos + Vector3.new(math.cos(a) * rPulse, math.sin(halos.t * 2.5 + sb.ang) * 0.14 + breathY, math.sin(a) * rPulse)
							pushPart(sb.part, CFrame.lookAt(sp, sp + Vector3.new(-math.sin(a), 0, math.cos(a))))
						end
					end
				end
			end

			if root and hum then
				local rPos = root.Position

				if GroundRuneMod.enabled and rune.outer and rune.inner then
					rune.t += stepDt * (GroundRuneMod.v.Spin or 1.2)
					local gPos = rPos - Vector3.new(0, 2.75, 0)
					local rBreath = 1 + 0.06 * math.sin(rune.t * 2.2)
					pushPart(rune.outer, CFrame.new(gPos) * CFrame.Angles(0, rune.t, math.pi / 2))
					pushPart(rune.inner, CFrame.new(gPos + Vector3.new(0, 0.02, 0)) * CFrame.Angles(0, -rune.t * 1.4, math.pi / 2))
					for _, tk in ipairs(rune.ticks) do
						local a = tk.ang + rune.t
						local tp = gPos + Vector3.new(math.cos(a) * tk.rad * rBreath, 0.03, math.sin(a) * tk.rad * rBreath)
						pushPart(tk.part, CFrame.lookAt(tp, tp + Vector3.new(-math.sin(a), 0, math.cos(a))))
					end
				end

				if SoulWispsMod.enabled and #wisps.list > 0 then
					wisps.t += stepDt * 2.1
					local rad, oMode, nW = SoulWispsMod.v.Radius or 3.1, SoulWispsMod.v.Orbit or 1, #wisps.list
					for i, w in ipairs(wisps.list) do
						local a = wisps.t + ((i - 1) / math.max(nW, 1)) * math.pi * 2
						local breath = 1 + 0.08 * math.sin(wisps.t * 2.4 + i)
						local pos
						if oMode == 2 then pos = rPos + Vector3.new(math.cos(a) * rad * breath, math.sin(a * 2 + wisps.t) * 1.25 + 0.4, math.sin(a) * rad * breath)
						elseif oMode == 3 then
							local side = (i % 2 == 0) and 1 or -1
							pos = rPos + Vector3.new(math.cos(wisps.t * 1.5 + i) * 0.9 + side * (rad * 0.45), 1.35 + math.sin(wisps.t * 3 + i) * 0.3, math.sin(wisps.t * 1.5 + i) * 0.9)
						else pos = rPos + Vector3.new(math.cos(a) * rad * breath, 0.55 + math.sin(wisps.t * 2.4 + i) * 0.48, math.sin(a) * rad * breath) end
						local szBreath = 0.88 + 0.24 * math.sin(wisps.t * 3.2 + i)
						w.core.Size = Vector3.one * (0.14 * szBreath)
						w.aura.Size = Vector3.one * (0.28 * szBreath)
						local cf = CFrame.new(pos)
						pushPart(w.core, cf); pushPart(w.aura, cf)
					end
				end

				if AuraMod.enabled and #aura.orbs > 0 then
					aura.t += stepDt * (AuraMod.v.Speed or 1.8)
					local rad, mode, n = AuraMod.v.Radius or 2.9, AuraMod.v.Mode or 1, #aura.orbs
					for i, item in ipairs(aura.orbs) do
						local ang = aura.t * 2.4 + ((i - 1) / math.max(n, 1)) * math.pi * 2
						local breath = 0.86 + 0.22 * math.sin(aura.t * 3.0 + i * 0.9)
						local pos
						if mode == 2 then
							local s = (i % 2 == 0) and 1 or -1
							pos = rPos + Vector3.new(math.cos(ang) * rad, math.sin(ang * 2 + i * s) * 0.95, math.sin(ang) * rad)
						elseif mode == 3 then
							local pr = rad + math.sin(aura.t * 3 + i) * 0.5
							pos = rPos + Vector3.new(math.cos(ang) * pr, 0.45, math.sin(ang) * pr)
						elseif mode == 4 then
							pos = rPos + Vector3.new(math.cos(ang) * rad, math.cos(ang + aura.t) * 1.2, math.sin(ang) * rad)
						elseif mode == 5 then
							local cr = rad * (0.75 + 0.25 * math.cos(aura.t * 2 + i))
							pos = rPos + Vector3.new(math.cos(ang) * cr, 1.35 + math.sin(aura.t * 3.5 + i) * 0.35, math.sin(ang) * cr)
						elseif mode == 6 then
							local wr = rad + math.sin(ang * 3 + aura.t * 2) * 0.45
							pos = rPos + Vector3.new(math.cos(ang) * wr, math.sin(ang * 2 - aura.t * 2.5) * 1.1, math.sin(ang) * wr)
						elseif mode == 7 then
							local bRad = rad * (0.76 + 0.28 * math.sin(aura.t * 2.1))
							pos = rPos + Vector3.new(math.cos(ang) * bRad, math.sin(aura.t * 2.1 + i * 0.5) * 1.05, math.sin(ang) * bRad)
						elseif mode == 8 then
							local tier = (i % 2 == 0) and 1 or -1
							local tAng = ang * tier
							pos = rPos + Vector3.new(math.cos(tAng) * rad, tier * 0.75 + math.sin(aura.t * 2.5 + i) * 0.25, math.sin(tAng) * rad)
						elseif mode == 9 then
							local petal = 0.5 + 0.5 * math.sin(aura.t * 2.2)
							local lRad = rad * (0.65 + 0.38 * petal)
							pos = rPos + Vector3.new(math.cos(ang) * lRad, -0.4 + petal * 1.9 + math.sin(i * 1.7) * 0.2, math.sin(ang) * lRad)
						else
							pos = rPos + Vector3.new(math.cos(ang) * rad, math.sin(ang * 2 + i) * 0.55, math.sin(ang) * rad)
						end
						item.core.Size = Vector3.one * (item.baseSz * breath)
						item.glow.Size = Vector3.one * (item.baseSz * 1.45 * breath)
						local cf = CFrame.new(pos) * CFrame.Angles(aura.t * 2.2, i, 0)
						pushPart(item.core, cf); pushPart(item.glow, cf)
					end
				end
			end

			for i = 1, #partsBuf do
				local p, cf = partsBuf[i], cfsBuf[i]
				if p and p.Parent and cf then p.CFrame = cf end
			end
		end)
	end))

	trackConn(RunService.RenderStepped:Connect(function(dt)
		if unloaded or not (holder and holder.Parent) then return end
		pcall(function()
			local k = 1 - math.exp(-math.max(math.min(dt, 1 / 20), 1 / 120) * 16)
			local holderH = holder.AbsoluteSize.Y / scale
			if holderH <= 0 then holderH = 720 end
			for _, p in ipairs(panels) do
				p.cx += (p.tx - p.cx) * k; p.cy += (p.ty - p.cy) * k
				local content, visN = 0, 0
				for _, m in ipairs(p.mods) do if m and m.holder and m.holder.Visible then content += m.holder.Size.Y.Offset; visN += 1 end end
				content += math.max(visN - 1, 0) * 2
				if visN == 0 then content = 30 end
				local bodyH = math.min(content, math.max(90, holderH - p.cy - HEADER - 66))
				local openK = (p.collapsed or p.searchEmpty) and 0 or 1
				if p.body then p.body.Size, p.body.CanvasSize, p.body.Visible = UDim2.new(1, -12, 0, bodyH * openK), UDim2.fromOffset(0, content), openK > 0 end
				if p.frame then p.frame.Size, p.frame.Position = UDim2.fromOffset(PW, HEADER + (6 + bodyH + 10) * openK), UDim2.new(0.5, p.cx, 0, p.cy) end
			end
		end)
	end))

	local menuBtn = gui and new("TextButton", {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 8), Size = UDim2.fromOffset(120, 34), BackgroundColor3 = DARK, BackgroundTransparency = 0.28, Text = "AreVisuals", Font = FONT_BOLD, TextSize = 13, TextColor3 = WHITE, BorderSizePixel = 0, ZIndex = 50}, gui) or nil
	if menuBtn then corner(menuBtn, 12); menuBtn.MouseButton1Click:Connect(function() setMenu(not menuOpen) end) end
	setMenu(true)

	trackConn(UIS.InputBegan:Connect(function(input, gpe)
		if unloaded then return end
		pcall(function()
			if listening then
				if input.UserInputType == Enum.UserInputType.Keyboard then
					local l = listening; listening = nil
					l.mod.key = (input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.Backspace) and nil or input.KeyCode
					pcall(l.update)
				end
				return
			end
			if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
			local okF, foc = pcall(function() return UIS:GetFocusedTextBox() end)
			if input.KeyCode == MENU_KEY and not (okF and foc) then setMenu(not menuOpen); return end
			if gpe then return end
			for _, m in ipairs(modules) do if m.key and m.key == input.KeyCode then setEnabled(m, not m.enabled) end end
		end)
	end))

	print("[AreVisuals] ready!")
end)
