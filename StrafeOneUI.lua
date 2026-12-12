-- strafe.one | standalone Roblox client GUI
-- Insert opens the menu. Profiles and controls belong to the local player's UI.
local U = UDim2.new
local px = UDim2.fromOffset
local full = UDim2.fromScale(1, 1)
local origin = px(0, 0)
local white = Color3.fromRGB(255, 255, 255)
local function gray(value)
	return Color3.fromRGB(value, value, value)
end

local theme = {
	background = gray(20), section = gray(29), field = gray(39), edge = gray(48),
	muted = gray(101), normal = gray(171), active = gray(203),
	accent = Color3.fromRGB(158, 174, 215),
}
local medium = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold)
local bold = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold)
local tabNames = {"aimbot", "visual", "misc", "skins", "settings"}
local windowWidth, windowHeight = 660, 548
local rowHeight, headingHeight = 28, 23
local defaultValues = {}
local watermarkParts = {
	{name="build", initial="stable", width=50},
	{name="fps", initial="-- fps", width=66},
	{name="ping", initial="-- ms", width=65},
	{name="time", initial="--:--", width=48},
}

local function create(class, parent, name, properties)
	local object = Instance.new(class)
	object.Name = name
	for property, value in pairs(properties or {}) do
		object[property] = value
	end
	object.Parent = parent
	return object
end

local function frame(parent, name, position, size, color)
	return create("Frame", parent, name, {
		Position = position, Size = size, BorderSizePixel = 0,
		BackgroundColor3 = color or theme.background, BackgroundTransparency = color and 0 or 1,
	})
end

local function text(parent, name, caption, position, size, color, fontSize, class)
	class = class or "TextLabel"
	local object = create(class, parent, name, {
		Position = position, Size = size, BorderSizePixel = 0, BackgroundTransparency = 1,
		FontFace = medium, TextSize = (fontSize or 15)*1.1, TextColor3 = color or theme.normal,
		Text = caption, TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center, TextTruncate = Enum.TextTruncate.AtEnd,
	})
	if class == "TextButton" then object.AutoButtonColor = false end
	if class == "TextBox" then object.ClearTextOnFocus = false end
	return object
end

local function button(parent, name, position, size)
	return text(parent, name, "", position, size, theme.normal, 15, "TextButton")
end

local function rounded(object, radius)
	create("UICorner", object, "Corners", {CornerRadius = UDim.new(0, radius)})
end

local function border(object, color, thickness)
	create("UIStroke", object, "Border", {
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = color, Thickness = thickness or 1,
	})
end

local function field(object, color)
	object.BackgroundTransparency = 0
	object.BackgroundColor3 = color or theme.background
	rounded(object, 3)
	border(object, theme.edge, 1.4)
end

local function role(object, kind, key)
	object:SetAttribute("Role", kind)
	if key then object:SetAttribute("Key", key) end
	return object
end

local function accent(object)
	object:SetAttribute("Accent", true)
	return object
end

local function slug(value)
	return (value:lower():gsub("[^%w]+", "_"):gsub("_$", ""))
end

-- Alpha masks for the traced rabbit and the navigation icons. The two rabbit
-- sizes have their own pixel grid. Rectangle opacity is in eighths.
local iconMasks = {
	["rabbit"] = {w=32, h=29, rects={
		{10,1,1,2,4},{11,1,1,1,6},{12,1,1,1,2},{16,1,1,1,1},{17,1,1,1,7},{18,1,1,1,4},{11,2,2,1,8},
		{13,2,1,1,5},{14,2,1,1,1},{16,2,1,1,2},{17,2,2,1,8},{19,2,1,1,6},{20,2,1,1,1},{10,3,1,1,2},
		{11,3,3,1,8},{14,3,1,1,7},{15,3,2,1,2},{17,3,3,1,8},{20,3,1,1,7},{11,4,1,1,7},{12,4,4,1,8},
		{16,4,1,1,3},{17,4,4,1,8},{21,4,1,1,5},{11,5,1,1,4},{12,5,10,1,8},{22,5,1,1,3},{12,6,1,1,7},
		{13,6,9,1,8},{22,6,1,1,7},{12,7,1,1,1},{13,7,10,1,8},{23,7,1,1,3},{13,8,1,1,2},{14,8,9,1,8},
		{23,8,1,1,6},{14,9,1,1,2},{15,9,1,1,7},{16,9,8,1,8},{15,10,1,1,1},{16,10,1,1,6},{17,10,7,1,8},
		{24,10,1,1,5},{17,11,1,1,4},{18,11,7,1,8},{25,11,1,1,5},{18,12,1,1,4},{19,12,7,1,8},{26,12,1,1,7},
		{27,12,1,1,1},{18,13,1,1,5},{19,13,8,1,8},{27,13,1,1,7},{28,13,1,1,2},{8,14,1,1,2},{9,14,1,1,4},
		{10,14,2,1,6},{12,14,1,1,7},{13,14,4,1,6},{17,14,12,1,8},{29,14,1,1,2},{6,15,1,1,2},{7,15,1,1,6},
		{8,15,21,1,8},{29,15,1,1,7},{5,16,1,1,2},{6,16,24,1,8},{30,16,1,1,3},{4,17,1,1,2},{5,17,25,2,8},
		{30,17,1,1,4},{4,18,1,1,7},{30,18,1,1,2},{3,19,1,1,3},{4,19,25,1,8},{29,19,1,1,4},{3,20,1,1,6},
		{4,20,21,1,8},{25,20,1,1,7},{26,20,1,1,4},{27,20,1,1,2},{3,21,21,1,8},{24,21,1,1,4},{2,22,1,1,2},
		{3,22,20,2,8},{23,22,1,1,6},{2,23,1,1,7},{23,23,1,1,5},{1,24,1,2,1},{2,24,15,2,8},{17,24,1,1,6},
		{18,24,5,1,8},{23,24,1,1,7},{17,25,2,1,5},{19,25,5,1,8},{24,25,1,1,7},{25,25,1,1,1},{2,26,1,1,5},
		{3,26,15,1,8},{19,26,1,1,3},{20,26,1,1,7},{21,26,5,1,8},{3,27,1,1,1},{4,27,1,1,2},{5,27,2,1,3},
		{7,27,10,1,4},{17,27,1,1,1},{21,27,1,1,1},{22,27,1,1,2},{23,27,2,1,3},{25,27,1,1,2}
	}},
	["rabbit_small"] = {w=18, h=16, rects={
		{6,0,1,1,2},{9,0,2,1,1},{5,1,1,1,1},{6,1,1,1,8},{7,1,1,1,4},{9,1,1,1,5},{10,1,1,1,8},
		{11,1,1,1,3},{6,2,1,1,6},{7,2,1,1,8},{8,2,1,1,5},{9,2,1,1,4},{10,2,2,2,8},{12,2,1,1,2},
		{6,3,1,1,2},{7,3,2,1,8},{9,3,1,1,7},{12,3,1,1,7},{7,4,1,1,3},{8,4,5,1,8},{13,4,1,1,2},
		{8,5,1,1,3},{9,5,4,1,8},{13,5,1,1,5},{9,6,1,1,1},{10,6,1,1,7},{11,6,3,1,8},{14,6,1,1,5},
		{5,7,4,1,1},{9,7,1,1,2},{10,7,1,1,6},{11,7,4,1,8},{15,7,1,1,7},{16,7,1,1,1},{3,8,1,1,1},
		{4,8,1,1,6},{5,8,11,1,8},{16,8,1,1,6},{2,9,1,1,2},{3,9,14,1,8},{17,9,1,1,1},{2,10,1,1,7},
		{3,10,13,1,8},{16,10,1,1,6},{1,11,1,1,2},{2,11,12,1,8},{14,11,1,1,4},{15,11,1,1,1},{1,12,1,1,4},
		{2,12,11,1,8},{13,12,1,1,3},{1,13,8,1,8},{9,13,1,1,6},{10,13,1,1,7},{11,13,2,1,8},{13,13,1,1,4},
		{1,14,1,1,5},{2,14,8,1,8},{10,14,1,1,2},{11,14,1,1,6},{12,14,2,1,8},{14,14,1,1,4},{3,15,2,1,1},
		{5,15,4,1,2},{9,15,1,1,1},{13,15,1,1,1}
	}},
	["enemy"] = {w=18, h=17, rects={
		{1,1,1,1,1},{2,1,1,1,2},{3,1,1,1,3},{4,1,1,1,2},{5,1,1,1,1},{12,1,1,1,1},{13,1,3,1,2},
		{1,2,1,1,2},{2,2,1,1,6},{3,2,2,1,7},{5,2,1,1,6},{6,2,1,1,2},{11,2,1,1,2},{12,2,1,1,6},
		{13,2,2,1,7},{15,2,1,1,6},{16,2,1,3,2},{1,3,1,2,3},{2,3,2,1,8},{4,3,1,1,7},{5,3,1,1,8},
		{6,3,1,1,6},{7,3,1,1,2},{10,3,1,1,3},{11,3,1,1,6},{12,3,2,1,7},{14,3,1,2,8},{15,3,1,1,7},
		{2,4,2,1,7},{4,4,1,1,4},{5,4,1,1,5},{6,4,1,1,8},{7,4,1,1,7},{8,4,1,1,3},{9,4,1,1,2},
		{10,4,1,1,6},{11,4,1,1,7},{12,4,2,1,4},{15,4,1,1,6},{1,5,1,1,1},{2,5,1,1,5},{3,5,1,1,8},
		{4,5,1,1,7},{5,5,1,1,4},{6,5,1,1,5},{7,5,1,1,8},{8,5,1,1,7},{9,5,1,1,5},{10,5,1,2,4},
		{11,5,1,2,3},{12,5,1,1,4},{13,5,2,1,7},{15,5,1,1,3},{16,5,1,1,1},{2,6,1,1,1},{3,6,1,1,4},
		{4,6,2,1,7},{6,6,2,1,4},{8,6,2,1,8},{12,6,1,1,5},{13,6,1,1,6},{14,6,1,1,3},{3,7,1,2,1},
		{4,7,1,1,4},{5,7,2,1,7},{7,7,1,1,5},{8,7,1,1,4},{9,7,1,1,7},{10,7,1,1,8},{11,7,1,1,6},
		{12,7,1,1,4},{13,7,1,1,3},{14,7,1,1,1},{4,8,1,1,3},{5,8,1,1,4},{6,8,1,1,7},{7,8,1,1,8},
		{8,8,1,1,5},{9,8,1,1,4},{10,8,1,1,7},{11,8,1,1,8},{12,8,1,1,6},{13,8,1,1,5},{14,8,1,2,2},
		{2,9,1,1,1},{3,9,1,2,3},{4,9,1,1,6},{5,9,1,1,5},{6,9,1,1,4},{7,9,1,1,6},{8,9,1,1,8},
		{9,9,1,1,6},{10,9,1,1,5},{11,9,1,1,7},{12,9,1,1,8},{13,9,1,1,7},{4,10,1,2,7},{5,10,1,1,8},
		{6,10,1,1,6},{7,10,1,2,4},{8,10,1,1,6},{9,10,1,1,8},{10,10,1,1,7},{11,10,2,1,8},{13,10,1,1,4},
		{1,11,1,1,1},{2,11,1,1,2},{3,11,1,1,5},{5,11,2,1,8},{8,11,1,1,3},{9,11,1,1,7},{10,11,3,1,8},
		{13,11,1,1,6},{14,11,1,1,4},{15,11,1,1,2},{1,12,1,1,2},{2,12,1,1,6},{3,12,2,1,8},{5,12,1,1,5},
		{6,12,1,1,4},{7,12,2,1,2},{9,12,2,1,5},{11,12,1,1,3},{12,12,1,1,5},{13,12,2,1,8},{15,12,1,1,5},
		{16,12,1,1,1},{1,13,1,1,1},{2,13,1,1,4},{3,13,1,1,7},{4,13,1,1,6},{5,13,1,2,1},{8,13,3,1,1},
		{12,13,1,1,2},{13,13,2,1,7},{15,13,1,1,3},{2,14,1,1,1},{3,14,2,1,2},{12,14,1,1,1},{13,14,1,1,3},
		{14,14,1,1,2}
	}},
	["team"] = {w=18, h=17, rects={
		{8,1,2,1,1},{6,2,1,1,1},{7,2,1,1,3},{8,2,2,1,5},{10,2,1,1,3},{11,2,1,1,1},{3,3,1,1,1},
		{4,3,1,1,2},{5,3,1,1,3},{6,3,1,1,5},{7,3,4,1,7},{11,3,1,1,5},{12,3,1,1,3},{13,3,1,1,2},
		{14,3,1,1,1},{2,4,1,1,2},{3,4,1,1,5},{4,4,1,2,6},{5,4,2,1,7},{7,4,1,1,5},{8,4,2,1,3},
		{10,4,1,1,6},{11,4,1,1,7},{12,4,2,1,6},{14,4,1,1,4},{15,4,1,1,1},{2,5,1,1,4},{3,5,1,1,8},
		{5,5,1,1,4},{6,5,1,1,2},{7,5,1,1,1},{10,5,1,1,1},{11,5,1,1,3},{12,5,1,1,4},{13,5,2,1,7},
		{15,5,1,6,3},{2,6,1,4,5},{3,6,1,6,7},{4,6,1,1,4},{12,6,1,1,1},{13,6,1,4,4},{14,6,1,4,8},
		{4,7,1,3,3},{2,10,1,1,4},{4,10,1,1,4},{12,10,1,1,1},{13,10,1,1,5},{14,10,1,1,7},{2,11,1,1,3},
		{4,11,1,1,5},{5,11,1,1,1},{12,11,1,1,2},{13,11,2,1,6},{15,11,1,1,2},{2,12,1,1,1},{3,12,1,1,5},
		{4,12,1,1,7},{5,12,1,1,4},{6,12,1,1,1},{11,12,1,1,1},{12,12,1,1,5},{13,12,1,1,8},{14,12,1,1,5},
		{15,12,1,1,1},{3,13,1,1,3},{4,13,2,1,7},{6,13,1,1,4},{7,13,1,1,2},{8,13,2,1,1},{10,13,1,1,2},
		{11,13,1,1,5},{12,13,1,1,8},{13,13,1,1,6},{14,13,1,1,2},{3,14,1,1,1},{4,14,1,1,3},{5,14,1,1,6},
		{6,14,1,1,8},{7,14,1,1,7},{8,14,2,1,5},{10,14,1,1,7},{11,14,1,1,8},{12,14,1,1,5},{13,14,1,1,2},
		{5,15,1,1,2},{6,15,1,1,4},{7,15,3,1,7},{10,15,1,1,6},{11,15,1,1,3},{12,15,1,1,1},{6,16,1,1,1},
		{7,16,1,1,2},{8,16,1,1,3},{9,16,1,1,2},{10,16,1,1,1}
	}},
	["world"] = {w=18, h=17, rects={
		{7,1,1,1,1},{8,1,2,1,2},{7,2,1,2,2},{8,2,1,2,6},{9,2,1,2,5},{10,2,1,2,1},{3,3,2,1,2},
		{5,3,1,1,1},{12,3,1,1,1},{13,3,1,1,2},{14,3,1,1,1},{3,4,1,1,3},{4,4,1,1,6},{5,4,1,2,4},
		{6,4,2,1,1},{8,4,2,1,3},{10,4,2,1,1},{12,4,1,2,4},{13,4,1,2,5},{14,4,1,1,2},{3,5,1,1,2},
		{4,5,1,1,5},{6,5,1,1,2},{7,5,1,1,3},{8,5,1,1,5},{9,5,1,1,4},{10,5,1,1,3},{11,5,1,1,2},
		{14,5,1,1,1},{4,6,1,2,1},{5,6,1,1,3},{6,6,1,1,5},{7,6,3,1,8},{10,6,1,1,7},{11,6,1,1,5},
		{12,6,1,1,2},{13,6,1,2,1},{1,7,1,1,1},{2,7,2,1,2},{5,7,1,1,4},{6,7,1,3,8},{7,7,1,1,6},
		{8,7,2,1,3},{10,7,2,1,7},{12,7,1,1,3},{14,7,2,1,2},{16,7,1,1,1},{0,8,1,1,1},{1,8,1,1,4},
		{2,8,1,1,7},{3,8,1,1,6},{4,8,1,1,3},{5,8,1,1,5},{7,8,1,1,3},{10,8,1,1,4},{11,8,1,2,8},
		{12,8,1,2,4},{13,8,1,1,3},{14,8,2,1,6},{16,8,1,1,3},{1,9,1,1,3},{2,9,1,1,5},{3,9,1,1,4},
		{4,9,1,1,2},{5,9,1,1,4},{7,9,1,1,4},{8,9,2,1,1},{10,9,1,1,5},{13,9,1,1,2},{14,9,2,1,5},
		{16,9,1,1,2},{4,10,1,1,1},{5,10,1,1,3},{6,10,2,1,7},{8,10,2,1,6},{10,10,1,1,8},{11,10,1,1,6},
		{12,10,1,1,2},{13,10,3,1,1},{3,11,1,1,1},{4,11,2,1,3},{6,11,1,1,4},{7,11,1,1,6},{8,11,2,1,7},
		{10,11,1,1,5},{11,11,1,1,4},{12,11,2,1,3},{14,11,1,1,1},{2,12,1,2,1},{3,12,1,2,3},{4,12,1,1,6},
		{5,12,1,1,5},{6,12,2,1,1},{8,12,1,1,3},{9,12,1,1,2},{10,12,1,1,1},{11,12,1,1,2},{12,12,1,1,5},
		{13,12,1,1,6},{14,12,1,2,2},{4,13,1,1,4},{5,13,1,1,2},{7,13,1,2,2},{8,13,1,1,5},{9,13,1,1,4},
		{10,13,2,1,1},{12,13,1,1,3},{13,13,1,1,5},{4,14,1,1,1},{8,14,1,1,7},{9,14,1,1,6},{10,14,1,2,1},
		{13,14,2,1,1},{7,15,1,1,1},{8,15,1,1,4},{9,15,1,1,3}
	}},
	["local"] = {w=18, h=17, rects={
		{7,2,1,1,2},{8,2,1,1,3},{9,2,1,1,2},{10,2,1,1,1},{5,3,1,1,1},{6,3,1,1,3},{7,3,1,1,6},
		{8,3,2,1,7},{10,3,1,1,6},{11,3,1,1,3},{12,3,1,1,1},{5,4,1,1,3},{6,4,2,1,7},{8,4,2,1,6},
		{10,4,1,1,8},{11,4,1,1,7},{12,4,1,1,2},{4,5,1,2,1},{5,5,1,2,5},{6,5,1,2,8},{7,5,1,1,4},
		{8,5,2,1,1},{10,5,1,1,5},{11,5,1,2,8},{12,5,1,2,4},{7,6,1,1,3},{10,6,1,1,4},{5,7,1,1,4},
		{6,7,1,1,7},{7,7,1,2,6},{8,7,2,1,4},{10,7,2,1,7},{12,7,1,1,3},{5,8,1,2,1},{6,8,1,1,4},
		{8,8,2,1,7},{10,8,1,1,6},{11,8,1,1,3},{12,8,1,2,1},{6,9,1,1,2},{7,9,1,1,4},{8,9,1,1,5},
		{9,9,1,1,4},{10,9,1,1,3},{11,9,1,1,2},{4,10,1,1,2},{5,10,1,1,4},{6,10,4,1,6},{10,10,1,1,7},
		{11,10,1,1,6},{12,10,1,1,4},{13,10,1,1,2},{3,11,1,1,2},{4,11,1,1,5},{5,11,8,1,7},{13,11,1,1,5},
		{14,11,1,1,2},{2,12,1,3,1},{3,12,1,1,4},{4,12,1,2,7},{5,12,1,1,4},{6,12,1,1,2},{7,12,4,1,1},
		{11,12,1,1,2},{12,12,1,1,5},{13,12,1,2,7},{14,12,1,1,3},{3,13,1,1,5},{5,13,1,1,2},{12,13,1,1,3},
		{14,13,1,1,4},{3,14,1,1,4},{4,14,1,1,5},{5,14,1,1,1},{12,14,1,1,2},{13,14,1,1,6},{14,14,1,1,3},
		{3,15,2,1,2},{12,15,1,1,1},{13,15,1,1,2},{14,15,1,1,1}
	}},
	["pistol"] = {w=18, h=17, rects={
		{1,4,16,4,7},{4,8,5,1,7},{4,9,4,1,7},{3,10,5,1,7},{3,11,4,1,7},{2,12,5,1,7},{2,13,4,1,7},
		{5,14,1,1,7}
	}},
	["knife"] = {w=18, h=17, rects={
		{16,2,1,1,7},{14,3,2,1,7},{12,4,4,1,7},{10,5,5,1,7},{8,6,6,1,7},{7,7,7,1,7},{5,8,8,1,7},
		{6,9,5,1,7},{5,10,2,1,7},{8,10,1,1,7},{4,11,2,1,7},{3,12,3,1,7},{2,13,3,1,7},{3,14,1,1,7}
	}},
	["glove"] = {w=18, h=17, rects={
		{6,2,5,1,7},{6,3,6,1,7},{5,4,3,1,7},{9,4,6,1,7},{2,5,6,1,7},{10,5,2,1,7},{13,5,2,2,7},
		{2,6,2,1,7},{6,6,2,2,7},{9,6,3,2,7},{16,6,1,1,7},{3,7,1,1,7},{13,7,5,1,7},{3,8,2,1,7},
		{6,8,3,1,7},{12,8,3,1,7},{16,8,2,1,7},{1,9,4,1,7},{13,9,1,1,7},{15,9,2,2,7},{2,10,3,2,7},
		{14,11,2,1,7},{3,12,3,1,7},{13,12,3,1,7},{4,13,3,1,7},{12,13,3,1,7},{5,14,9,1,7},{11,15,2,1,7}
	}}
}

local function icon(parent, name, position, size, color, useAccent)
	local mask = iconMasks[name]
	local holder = frame(parent, "Icon", position, size)
	for _, run in ipairs(mask.rects) do
		local part = frame(holder, "Ink", U(run[1]/mask.w, 0, run[2]/mask.h, 0),
			U(run[3]/mask.w, 0, run[4]/mask.h, 0), color)
		part.BackgroundTransparency = 1 - run[5]/8
		if useAccent then accent(part) end
	end
	return holder
end

local function underline(parent, visible)
	local line = accent(frame(parent, "Underline", U(.08, 0, 1, -3), U(.84, 0, 0, 2), theme.accent))
	create("UIGradient", line, "Fade", {Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(.5, .05),
		NumberSequenceKeypoint.new(1, 1),
	})})
	line.Visible = visible
end

local function panel(parent, name, position, size)
	local outer = frame(parent, name, position, size, gray(13))
	outer.Active = true
	rounded(outer, 8)
	border(outer, gray(41))
	local inner = frame(outer, "Surface", px(3, 3), U(1, -6, 1, -6), theme.background)
	rounded(inner, 6)
	border(inner, gray(31))
	return outer
end

local function valueObject(state, key, class, default)
	if defaultValues[key] == nil then defaultValues[key] = default end
	local value = state:FindFirstChild(key)
	if not value then value = create(class, state, key, {Value = default}) end
	return value
end

local function heading(parent, caption, y)
	local bar = frame(parent, slug(caption).."_heading", px(0, y), U(1, 0, 0, headingHeight), theme.section)
	rounded(bar, 2)
	rounded(accent(frame(bar, "Accent", origin, px(3, headingHeight), theme.accent)), 1)
	text(bar, "Caption", caption, px(12, 0), U(1, -15, 1, 0), theme.normal, 15)
	return y + headingHeight + 7
end

local function scroll(parent, name, position, size)
	return create("ScrollingFrame", parent, name, {
		Position = position, Size = size, BackgroundTransparency = 1, BorderSizePixel = 0,
		CanvasSize = px(0, 0), ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 6, ScrollBarImageColor3 = gray(59), ScrollBarImageTransparency = .12,
		VerticalScrollBarInset = Enum.ScrollBarInset.None, ClipsDescendants = true,
		ElasticBehavior = Enum.ElasticBehavior.Never, Active = true,
	})
end

local function checkbox(parent, key, label, initial, position, size)
	local control = role(button(parent, "Toggle", position, size), "toggle", key)
	local square = frame(control, "Box", U(0, 1, .5, -7), px(14, 14), theme.field)
	rounded(square, 2)
	border(square, gray(53))
	local dot = accent(frame(square, "Dot", px(2, 2), U(1, -4, 1, -4), theme.accent))
	rounded(dot, 1)
	dot.Visible = initial
	text(control, "Caption", label, px(26, 0), U(1, -26, 1, 0), initial and theme.active or theme.muted, 15)
	return control
end

local function option(label, options)
	options = options or {}
	options.name = label
	return options
end

local function bindField(parent, key, value, position, size)
	local control = role(button(parent, "Binding", position, size), "binding", key)
	field(control)
	control.TextXAlignment = Enum.TextXAlignment.Center
	control.Text = ({MouseButton1="m1", MouseButton2="m2", MouseButton3="m3", Insert="ins", None="none"})[value] or value:lower()
	return control
end

local function row(parent, state, prefix, spec, y)
	local key = prefix.."_"..slug(spec.name)
	local entry = frame(parent, slug(spec.name), px(0, y), U(1, 0, 0, rowHeight))
	local initial = valueObject(state, key, "BoolValue", spec.on == true).Value
	local lane = 26
	if spec.gear then
		local gear = role(button(entry, "Gear", U(1, -18, .5, -8), px(17, 16)), "gear", key)
		gear:SetAttribute("Panel", spec.gear)
		field(gear)
		create("ImageLabel", gear, "Cog", {
			Position = px(1, 0), Size = U(1, -2, 1, 0), BackgroundTransparency = 1,
			Image = "rbxasset://textures/ui/Settings/MenuBarIcons/GameSettingsTab.png",
			ImageColor3 = gray(116), ScaleType = Enum.ScaleType.Fit,
		})
	end
	if spec.bind then
		local binding = valueObject(state, key.."_bind", "StringValue", spec.bind)
		if key ~= "misc_custom_menu_key" then valueObject(state, key.."_mode", "StringValue", "hold") end
		lane = lane + 61
		bindField(entry, binding.Name, binding.Value, U(1, -lane, .5, -8), px(61, 16))
	end
	if spec.colors then
		for index = #spec.colors, 1, -1 do
			local color = valueObject(state, key.."_color_"..index, "Color3Value", spec.colors[index])
			lane = lane + 30
			local swatch = role(button(entry, "Color"..index, U(1, -lane, .5, -7), px(30, 15)), "color", color.Name)
			field(swatch, color.Value)
			lane = lane + 7
		end
	end
	local reserved = (spec.colors or spec.bind or spec.gear) and (lane + 4) or 0
	checkbox(entry, key, spec.name, initial, px(10, 0), U(1, -10-reserved, 1, 0))
	return y + rowHeight
end

local function slider(parent, state, key, caption, low, high, initial, y)
	local value = valueObject(state, key, "NumberValue", initial)
	local lane = frame(parent, slug(caption), px(6, y), U(1, -12, 0, 54))
	text(lane, "Caption", caption, origin, U(1, 0, 0, 19), theme.normal, 13)
	for _,spec in ipairs({{"Minus","−",px(0,17)},{"Plus","+",U(1,-15,0,17)}}) do
		local part=text(lane,spec[1],spec[2],spec[3],px(15,15),theme.normal,12,"TextButton")
		part.TextXAlignment=Enum.TextXAlignment.Center
	end
	local hit = role(button(lane, "Slider", px(16, 17), U(1, -32, 0, 15)), "slider", key)
	hit:SetAttribute("Min", low)
	hit:SetAttribute("Max", high)
	local bar = frame(hit, "Rail", U(0, 0, .5, -1), U(1, 0, 0, 2), theme.edge)
	local fraction = (initial - low)/(high - low)
	accent(frame(bar, "Fill", origin, U(fraction, 0, 1, 0), theme.accent))
	local valueLabel = text(lane, "Value", string.format("%.2f", value.Value), U(.5,-24,0,32), px(48,17), theme.normal, 12,"TextBox")
	field(valueLabel)
	valueLabel.TextXAlignment = Enum.TextXAlignment.Center
	return y + 54
end

local function choiceLine(parent, state, key, caption, options, initial, y)
	local value = valueObject(state, key, "StringValue", initial)
	local lane = frame(parent, slug(caption).."_choice", px(5, y), U(1, -10, 0, 25))
	local control = role(button(lane, "Choice", px(0, 2), U(.64, 0, 1, -4)), "choice", key)
	control.BackgroundTransparency = 0
	control.BackgroundColor3 = theme.field
	rounded(control, 2)
	control:SetAttribute("Items", table.concat(options, "|"))
	text(control, "Value", value.Value, px(5, 0), U(1, -9, 1, 0), theme.active, 13)
	text(lane, "Caption", caption, U(.64, 5, 0, 0), U(.36, -5, 1, 0), theme.normal, 13)
	return y + 25
end

local function column(parent, state, name, index, sections, fraction)
	fraction = fraction or .5
	local isRight = index == 2
	local view = scroll(parent, name, isRight and U(fraction, 5, 0, 0) or origin,
		U(isRight and 1-fraction or fraction, -5, 1, 0))
	local content = frame(view, "Content", origin, U(1, 0, 0, 0))
	local y = 0
	for _, section in ipairs(sections) do
		y = heading(content, section.title, y)
		for _, spec in ipairs(section.rows) do
			if spec.range then
				y = slider(content, state, section.prefix.."_"..slug(spec.name), spec.name,
					spec.range[1], spec.range[2], spec.range[3], y)
			elseif spec.items then
				y = choiceLine(content, state, section.prefix.."_"..slug(spec.name), spec.name, spec.items, spec.items[1], y)
			else
				y = row(content, state, section.prefix, spec, y)
			end
		end
		y = y + 10
	end
	view.CanvasSize = px(0, math.max(0, y - 5))
	local visible = y > windowHeight-60
	content.Size = U(1, visible and -16 or 0, 0, y)
	view.ScrollBarImageTransparency = 1
	local endX = view.Position.X.Scale + view.Size.X.Scale
	local endOffset = view.Position.X.Offset + view.Size.X.Offset
	local track = frame(parent, name.."Scrollbar", U(endX,endOffset-9,0,4), U(0,7,1,-8))
	track.ZIndex = 3
	track.Visible = visible
	local thumb = button(track,"Thumb",origin,U(1,0,math.min(1,(windowHeight-61)/math.max(1,y)),0))
	thumb.BackgroundTransparency = 0
	thumb.BackgroundColor3 = gray(53)
	rounded(thumb,2)
	return view
end

local function group(title, prefix, rows)
	return {title = title, prefix = prefix, rows = rows}
end

local function sidebar(page, names, icons)
	local side = frame(page, "Navigation", origin, U(0, 124, 1, 0))
	for index, name in ipairs(names) do
		local selected = index == 1
		local item = role(button(side, name, px(0, (index-1)*36), U(1, 0, 0, 31)), "subtab", name)
		item.BackgroundColor3 = theme.section
		item.BackgroundTransparency = selected and 0 or 1
		local stripe = accent(frame(item, "Marker", px(0, 5), U(0, 2, 1, -10), theme.accent))
		stripe.Visible = selected
		if icons and iconMasks[icons[index]] then
			icon(item, icons[index], px(14, 7), px(18, 17), selected and theme.active or theme.muted, false)
		end
		text(item, "Caption", name, px(41, 0), U(1, -43, 1, 0), selected and theme.active or theme.muted, 15)
	end
	return frame(page, "Sections", px(134, 0), U(1, -134, 1, 0))
end

local function buildMisc(page, state)
	column(page, state, "Left", 1, {group("movement", "misc", {
		option("bhop", {on=true}), option("edge jump", {bind="None", gear="binding"}),
		option("edge bug", {bind="None", gear="binding"}), option("long jump", {bind="None", gear="binding"}),
		option("mini jump", {bind="None", gear="binding"}), option("fast ladder", {bind="None"}),
		option("jump bug", {bind="None"}), option("pixelsurf", {bind="MouseButton1", gear="binding"}),
	})})
	column(page, state, "Right", 2, {
		group("other", "misc", {
			option("velocity indicator", {colors={white, gray(20)}, gear="indicator"}),
			option("keybind indicator", {colors={white, Color3.fromRGB(0,200,0)}, gear="indicator"}),
			option("keystrokes", {colors={white}, gear="indicator"}), option("keybind list"),
			option("spect list", {gear="spectators"}), option("practice", {gear="practice"}),
			option("pixelsurf helper", {colors={gray(190)}, gear="basic"}),
			option("watermark", {on=true, gear="watermark"}),
			option("custom menu accent", {colors={theme.accent}}), option("custom menu key", {bind="Insert"}),
		}),
		group("removals", "misc", {
			option("remove smoke"), option("remove flashbang"), option("remove view bobbing"),
			option("remove legs"), option("remove team intro"), option("remove 2d sky"), option("remove 3d sky"),
		}),
		group("fun", "misc", {option("force fps", {gear="basic"}), option("clantag changer", {gear="basic"})}),
	})
end

local function buildVisual(page, state)
	local names = {"enemy", "team", "world", "local"}
	local pages = sidebar(page, names, names)
	for index, name in ipairs(names) do
		local sub = frame(pages, name, origin, full)
		sub.Visible = index == 1
		local prefix = "visual_"..name
		if name == "enemy" or name == "team" then
			column(sub, state, "Left", 1, {group(name.." esp", prefix, {
				option("enable esp"), option("box", {colors={white,white}}),
				option("health bar", {colors={white,white},gear="bar"}), option("armor bar", {colors={white,white},gear="bar"}),
				option("name", {colors={white},gear="label"}), option("weapon", {colors={white},gear="label"}),
				option("distance", {colors={white},gear="label"}), option("bones", {colors={white,white}}),
			})})
			column(sub, state, "Right", 2, {group(name.." chams", prefix, {
				option("enable chams", {colors={white,white},gear="material"}), option("enable glow", {colors={white}}),
			})})
		elseif name == "world" then
			column(sub, state, "Left", 1, {
				group("world", prefix, {
					option("ambient particles", {colors={white},gear="basic"}), option("world modulation", {colors={white},gear="basic"}),
					option("prop modulation", {gear="material_simple"}), option("light override", {colors={gray(170)}}),
					option("exposure modulation", {gear="amount"}), option("sunset mode", {gear="amount"}),
					option("sky modulation"), option("full bright"), option("dof override", {gear="dof"}),
				}),
				group("effects", prefix, {option("hit marker", {colors={white},gear="basic"}), option("hit logs")}),
				group("shaders", prefix, {option("color correction", {gear="shaders"})}),
			})
			local right = {}
			for _, category in ipairs({"projectile", "item", "c4", "chicken"}) do
				local rows = {option("enable esp"), option("box", {colors={white}}), option("name", {colors={white}})}
				if category == "projectile" then
					for _, label in ipairs({"damage","timer","show molotov spread","show molotov timer"}) do
						table.insert(rows, option(label, {colors={white}}))
					end
				else
					if category == "item" then table.insert(rows, option("ammo bar", {colors={white,white},gear="bar"})) end
					if category == "c4" then table.insert(rows, option("timer", {colors={white}})) end
					table.insert(rows, option("enable chams", {colors={white,white},gear="material"}))
				end
				table.insert(right, group(category.." esp", prefix.."_"..category, rows))
			end
			column(sub, state, "Right", 2, right)
		else
			column(sub,state,"Left",1,{
				group("camera",prefix,{option("force crosshair"),option("camera fov",{gear="fov"}),
					option("scope fov",{gear="fov"}),option("thirdperson",{bind="MouseButton3",gear="thirdperson"}),
					option("custom scope",{colors={white,white}})}),
				group("viewmodel",prefix,{option("viewmodel position",{gear="axes"}),option("viewmodel rotation",{gear="axes"}),
					option("viewmodel fov",{gear="fov"}),option("aspect ratio",{gear="aspect"})}),
			})
			local groups = {}
			for _, title in ipairs({"local player chams","viewmodel chams","weapon chams"}) do
				table.insert(groups,group(title,prefix.."_"..slug(title),{option("enable chams",{colors={white,white},gear="material"})}))
			end
			column(sub,state,"Right",2,groups)
		end
	end
end

local function buildAim(page, state)
	column(page, state, "Left", 1, {
		group("main settings", "aim", {
			option("enable aimbot", {on=true,bind="MouseButton1"}), option("prefer baim", {on=true}),
			option("silent"), option("only visible", {on=true}), option("override visible", {bind="MouseButton4"}),
			option("aim at chickens"), option("fov", {range={0,180,180}}), option("smoothing", {range={1,100,1}}),
		}),
		group("recoil control", "aim", {
			option("enable rcs"), option("rcs x", {range={0,1,.5}}), option("rcs y", {range={0,1,.5}}),
		}),
	})
	column(page, state, "Right", 2, {
		group("targeting", "aim", {option("hitbox", {items={"head, upper body","head","upper body","body"}})}),
		group("triggerbot", "aim", {
			option("enable triggerbot", {bind="MouseButton3"}), option("delay (ms)", {range={0,1000,150}}),
			option("hitchance", {range={0,100,60}}),
		}),
	})
end

local catalogue = {
	weapons = {"Desert Eagle","Dual Berettas","Five-SeveN","Glock-18","AK-47","AUG","AWP","FAMAS","G3SG1",
		"Galil AR","M249","M4A4","MAC-10","P90","MP5-SD","UMP-45","XM1014","PP-Bizon","MAG-7","Negev",
		"Sawed-Off","Tec-9","P2000","MP7","MP9","Nova","P250","SCAR-20","SG 553","SSG 08","M4A1-S","USP-S"},
	knives = {"Bayonet","Classic Knife","Flip Knife","Gut Knife","Karambit","M9 Bayonet","Huntsman Knife",
		"Falchion Knife","Bowie Knife","Butterfly Knife","Shadow Daggers","Paracord Knife","Survival Knife",
		"Ursus Knife","Navaja Knife","Nomad Knife","Stiletto Knife","Talon Knife","Skeleton Knife"},
	gloves = {"Bloodhound Gloves","Sport Gloves","Driver Gloves","Hand Wraps","Moto Gloves","Specialist Gloves",
		"Hydra Gloves","Broken Fang Gloves"},
	agents = {"Phoenix","Elite Crew","SAS","FBI","SEAL Team 6"},
}
local finishLists = {
	weapons={"none","Graphite","Redline","Fade","Asiimov","Printstream","Case Hardened"},
	knives={"none","Forest DDPAT","Crimson Web","Fade","Night","Blue Steel","Stained","Case Hardened",
		"Slaughter","Safari Mesh","Boreal Forest","Doppler"},
	gloves={"none","Nocts","Vice","Pandora's Box","Hedge Maze","Crimson Weave"}, agents={"original"},
}

local function inputField(parent, name, position, size)
	local input = text(parent, name, "", position, size, theme.active, 13, "TextBox")
	input.BackgroundColor3 = theme.field
	input.BackgroundTransparency = 0
	rounded(input, 2)
	create("UIPadding", input, "Padding", {PaddingLeft = UDim.new(0, 5), PaddingRight = UDim.new(0, 4)})
	return input
end

local function smallButton(parent, name, caption, position, size)
	local item = button(parent, name, position, size)
	field(item)
	item.Text = caption
	item.TextSize = 13
	item.TextXAlignment = Enum.TextXAlignment.Center
	return item
end

local function itemList(parent, options, position, size, stripe, kind)
	local list = scroll(parent, "List", position, size)
	for index, caption in ipairs(options) do
		local item = role(button(list, "Item"..index, px(0, (index-1)*20), U(1, -8, 0, 20)), kind, caption)
		item:SetAttribute("Order", index)
		item.BackgroundColor3 = theme.field
		frame(item, "Stripe", px(0, 1), U(0, 2, 1, -2), stripe)
		text(item, "Caption", caption, px(7, 0), U(1, -10, 1, 0), theme.normal, 13)
	end
	list.CanvasSize = px(0, #options*20)
	return list
end

local function buildSkins(page, state)
	local names = {"weapons","knives","gloves","agents","inventory"}
	local pages = sidebar(page, names, {"pistol","knife","glove","local"})
	for index, name in ipairs(names) do
		local sub = frame(pages, name, origin, full)
		sub.Visible = index == 1
		if name == "inventory" then
			heading(sub, "inventory", 0)
			scroll(sub, "List", px(5, 31), U(1, -10, 1, -31))
		else
			local left = frame(sub, "Items", origin, U(.42, -5, 1, 0))
			local right = frame(sub, "Options", U(.42, 5, 0, 0), U(.58, -5, 1, 0))
			heading(left, "items", 0)
			inputField(left, "Search", px(4, 37), U(1, -9, 0, 21))
			local stripe = name == "weapons" and theme.accent or Color3.fromRGB(194, 82, 85)
			itemList(left, catalogue[name], px(4, 66), U(1, -6, 1, -113), stripe, "skinItem")
			text(left, "Selection", "", px(5, 0), U(1,-8,0,36), theme.normal, 12).Position = U(0,5,1,-42)
			heading(right, "skin options", 0)
			text(right, "Hint", "select a weapon on the left", px(7, 64), U(1,-12,0,18), theme.muted, 12)
			local edits = frame(right, "Editor", px(0, 30), U(1, 0, 1, -30))
			edits.Visible = false
			inputField(edits, "Search", px(4, 7), U(1, -9, 0, 21))
			itemList(edits, finishLists[name], px(4, 36), U(1, -6, 1, -176), stripe, "finish")
			local bottom = frame(edits, "Details", U(0, 0, 1, -132), U(1, 0, 0, 132))
			slider(bottom, state, "skins_"..name.."_wear", "wear", 0, 1, 0, 0)
			slider(bottom, state, "skins_"..name.."_seed", "seed", 0, 1000, 0, 50)
			role(smallButton(bottom, "Add", "add to inventory", px(5,106), px(118,21)), "inventoryAdd", name)
		end
	end
end

local function buildSettings(page)
	local left = frame(page, "Manager", origin, U(.5,-5,1,0))
	local right = frame(page, "Lua", U(.5,5,0,0), U(.5,-5,1,0))
	heading(left, "config manager", 0)
	heading(right, "lua engine - coming soon...", 0)
	scroll(left, "Profiles", px(4,31), U(1,-8,1,-105))
	local editor = inputField(left, "ProfileName", U(0,4,1,-66), U(1,-8,0,21))
	editor.Text = "review"
	for index, name in ipairs({"save", "load", "delete"}) do
		role(smallButton(left, name, name, U((index-1)/3,4,1,-38), U(1/3,-8,0,22)), "profile", name)
	end
end

local function buildWatermark(surface, state)
	local badge = panel(surface, "Watermark", U(1,-10,0,10), px(337,28))
	badge.AnchorPoint = Vector2.new(1,0)
	icon(badge, "rabbit_small", px(10,6), px(18,16), theme.accent, true)
	local brand = text(badge, "Brand", "strafe.one", px(31,0),px(66,28),theme.accent,13)
	brand.FontFace = bold
	brand:SetAttribute("AccentText", true)
	local x = 100
	for _, part in ipairs(watermarkParts) do
		valueObject(state, "watermark_"..part.name, "BoolValue", true)
		local segment = frame(badge, part.name, px(x,0), px(part.width,28))
		frame(segment, "Separator", px(0,11), px(1,7), gray(98))
		local label = text(segment,"Value",part.initial,px(3,0),U(1,-3,1,0),theme.active,13)
		label.TextXAlignment = Enum.TextXAlignment.Center
		x = x + part.width
	end
	badge.Size = px(x+8,28)
	role(button(badge, "Open", origin, full), "menu")
	return badge
end

local function buildLayout(screen)
	local state = create("Folder", screen, "State")
	local stage = frame(screen, "Desktop", origin, full)
	local surface = frame(stage, "Canvas", origin, full)
	create("UIScale", surface, "Scale", {Scale=1})
	local window = panel(surface, "Window", U(.5,-330,.5,-274), px(windowWidth,windowHeight))
	local drag = role(button(window, "TitleBar", px(5,3), U(1,-440,0,44)), "drag")
	drag.Modal = true
	icon(drag, "rabbit", px(20,6), px(32,29), theme.accent, true)
	local brand = text(drag, "Brand", "strafe.one", px(59,0), U(1,-60,1,0), theme.accent, 17)
	brand.FontFace = bold
	brand:SetAttribute("AccentText", true)
	local tabs = frame(window, "Tabs", U(1,-438,0,4), px(430,40))
	for index, name in ipairs(tabNames) do
		local item = role(button(tabs, name, px((index-1)*86,0),px(86,40)), "tab", name)
		item.Text = name
		item.TextXAlignment = Enum.TextXAlignment.Center
		item.TextColor3 = name == "misc" and theme.active or theme.muted
		underline(item, name == "misc")
	end
	local pages = frame(window, "Pages", px(15,49), U(1,-30,1,-61))
	local builders = {misc=buildMisc, visual=buildVisual, aimbot=buildAim, skins=buildSkins, settings=buildSettings}
	for _, name in ipairs(tabNames) do
		local page = frame(pages, name, origin, full)
		page.Visible = name == "misc"
		builders[name](page, state)
	end
	local resize = role(button(window, "Resize", U(1,-20,1,-20), px(18,18)), "resize")
	for i=0,8 do
		frame(resize,"Grip",px(16-i,8+i),px(i+1,1),gray(63))
	end
	buildWatermark(surface, state)
	local reopen = role(smallButton(surface, "Reopen", "strafe.one", U(1,-92,0,10), px(82,28)), "menu")
	reopen.Visible = false
end

-- Mount in the local player's UI.
local players = game:GetService("Players")
local runService = game:GetService("RunService")
if not runService:IsClient() then return end
local localPlayer = players.LocalPlayer
while not localPlayer do
	players:GetPropertyChangedSignal("LocalPlayer"):Wait()
	localPlayer = players.LocalPlayer
end
local inputService = game:GetService("UserInputService")
local playerGui = localPlayer:WaitForChild("PlayerGui")
local revision = "client-ui-4"
local screen, previous
for _, child in ipairs(playerGui:GetChildren()) do
	if child.Name == "StrafeOneUI" and child:IsA("ScreenGui") then
		local desktop = child:FindFirstChild("Desktop")
		local canvas = desktop and desktop:FindFirstChild("Canvas")
		if canvas and canvas:FindFirstChild("Window") and canvas:FindFirstChild("Watermark")
			and canvas:FindFirstChild("Reopen") and child:FindFirstChild("State") then
			if child:GetAttribute("MenuRevision") == revision and child:GetAttribute("Mounted") then
				child.Enabled = true
				canvas.Window.Visible = true
				canvas.Reopen.Visible = false
				return
			elseif child:GetAttribute("Mounted") then
				previous = child
			else
				screen = child
			end
		end
	end
end
screen = screen or create("ScreenGui", nil, "StrafeOneUI")
screen.ResetOnSpawn = false
screen.DisplayOrder = 30
screen.IgnoreGuiInset = true
screen.ScreenInsets = Enum.ScreenInsets.None
screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
if not screen:FindFirstChild("Desktop") then buildLayout(screen) end

local state = screen.State
local stage, surface = screen.Desktop, screen.Desktop.Canvas
local window, badge = surface.Window, surface.Watermark
-- Earlier layouts used a three-part badge.
if not badge:FindFirstChild("ping") then
	badge:Destroy()
	badge = buildWatermark(surface, state)
	local oldLogo = window.TitleBar:FindFirstChild("Icon")
	if oldLogo then oldLogo:Destroy() end
	icon(window.TitleBar, "rabbit", px(20,6), px(32,29), theme.accent, true)
end
for _, item in ipairs(state:GetChildren()) do
	if item:IsA("ValueBase") and defaultValues[item.Name] == nil then defaultValues[item.Name] = item.Value end
end
if previous then
	for _, old in ipairs(previous.State:GetChildren()) do
		local item = state:FindFirstChild(old.Name)
		if item and item.ClassName == old.ClassName then
			item.Value = old.Value
		elseif not item and (old:IsA("BoolValue") or old:IsA("Color3Value") or old:IsA("NumberValue") or old:IsA("StringValue")) then
			create(old.ClassName, state, old.Name, {Value=old.Value})
		end
	end
end
local pages = window.Pages
local currentTab = "misc"
local currentSubtab = {visual="enemy", skins="weapons"}
local popup, dropdown, popupAnchor, dropdownAnchor
local waitingBind, bindingShield, gesture
local activeAccent = theme.accent
local accentOpacity = 1
local accentAlphaValue = valueObject(state,"misc_custom_menu_accent_color_1_alpha","NumberValue",255)
local accentFills, accentLabels = {}, {}
local profileData, selectedProfiles = {}, {"cfg1337", "icy222", "review"}
local inventory = {
	"AWP | Graphite","Skeleton Knife | Doppler","M9 Bayonet | Doppler","Sport Gloves | Nocts","Butterfly Knife | Crimson Web",
}
local selectedSkins, selectedFinishes = {}, {}
local bindControl, openGear, openColor, openChoices, updateInventory, updateProfiles

local function removeDropdown()
	if dropdown then dropdown:Destroy(); dropdown = nil end
	dropdownAnchor = nil
end

local function closePopup()
	removeDropdown()
	if popup then popup:Destroy(); popup = nil end
	popupAnchor = nil
end

local function bindCaption(value)
	local aliases = {None="none",Insert="ins",MouseButton1="m1",MouseButton2="m2",MouseButton3="m3",
		MouseButton4="m4",MouseButton5="m5",LeftControl="lctrl",RightControl="rctrl",LeftShift="lshift",
		RightShift="rshift",LeftAlt="lalt",RightAlt="ralt",Backspace="bksp",Delete="del",Return="enter"}
	return aliases[value] or value:lower()
end

local function cancelBinding()
	local control = waitingBind
	waitingBind = nil
	if bindingShield then bindingShield:Destroy(); bindingShield = nil end
	if control and control.Parent then
		control.Text = bindCaption(state[control:GetAttribute("Key")].Value)
		control.TextColor3 = theme.normal
	end
end

local function setTab(name)
	closePopup()
	cancelBinding()
	currentTab = name
	for _, tabName in ipairs(tabNames) do
		local selected = tabName == name
		pages[tabName].Visible = selected
		local tab = window.Tabs[tabName]
		tab.TextColor3 = selected and theme.active or theme.muted
		tab.Underline.Visible = selected
	end
end

local function setSubtab(page, name)
	closePopup()
	cancelBinding()
	currentSubtab[page.Name] = name
	for _, sub in ipairs(page.Sections:GetChildren()) do
		if sub:IsA("Frame") then
			local selected = sub.Name == name
			local tab = page.Navigation[sub.Name]
			sub.Visible = selected
			tab.BackgroundTransparency = selected and 0 or 1
			tab.Marker.Visible = selected
			tab.Caption.TextColor3 = selected and theme.active or theme.muted
			local symbol = tab:FindFirstChild("Icon")
			if symbol then
				for _, ink in ipairs(symbol:GetChildren()) do ink.BackgroundColor3 = tab.Caption.TextColor3 end
			end
		end
	end
end

local function canvasPoint(position)
	local p = Vector2.new(position.X, position.Y) - surface.AbsolutePosition
	return p / surface.Scale.Scale
end

local function bounds()
	return stage.AbsoluteSize / surface.Scale.Scale
end

local function clampOrigin(x,y,w,h)
	local size = bounds()
	return px(math.clamp(x, 0, math.max(0,size.X-w)), math.clamp(y, 0, math.max(0,size.Y-h)))
end

local function placeBadge(rightInset, top)
	local area = bounds()
	if area.X < 16 or area.Y < 16 then return end
	local right = math.clamp(rightInset, 0, math.max(0,area.X-badge.Size.X.Offset))
	local y = math.clamp(top, 0, math.max(0,area.Y-badge.Size.Y.Offset))
	badge.Position = U(1,-math.round(right),0,math.round(y))
end

local function updateBadge()
	badge.Visible = state.misc_watermark.Value
	local x = 100
	for _, spec in ipairs(watermarkParts) do
		local part = badge[spec.name]
		part.Visible = state["watermark_"..spec.name].Value
		if part.Visible then
			part.Position = px(x,0)
			x = x + part.Size.X.Offset
		end
	end
	badge.Size = px(x+8,28)
	placeBadge(-badge.Position.X.Offset, badge.Position.Y.Offset)
	surface.Reopen.Visible = not window.Visible and not badge.Visible
end

local function toggleMenu()
	closePopup()
	cancelBinding()
	window.Visible = not window.Visible
	updateBadge()
end

local function tintAccent(object)
	local original = object:GetAttribute("InkTransparency")
	if original == nil then
		original = object.BackgroundTransparency
		object:SetAttribute("InkTransparency",original)
	end
	object.BackgroundColor3 = activeAccent
	object.BackgroundTransparency = 1-(1-original)*accentOpacity
end

local function setColors()
	local selected = state.misc_custom_menu_accent.Value and state.misc_custom_menu_accent_color_1.Value or theme.accent
	local opacity = state.misc_custom_menu_accent.Value and accentAlphaValue.Value/255 or 1
	if selected == activeAccent and opacity == accentOpacity then return end
	activeAccent,accentOpacity = selected,opacity
	for _, object in ipairs(accentFills) do tintAccent(object) end
	for _, object in ipairs(accentLabels) do
		object.TextColor3 = selected
		object.TextTransparency = 1-opacity
	end
	if popup then
		for _, object in ipairs(popup:GetDescendants()) do
			if object:GetAttribute("Accent") then tintAccent(object) end
		end
	end
end

local function fitViewport(center)
	local available = stage.AbsoluteSize
	if available.X < 16 or available.Y < 16 then return false end
	local old = canvasPoint(window.AbsolutePosition)
	local scale = math.min(1, math.max(.1,(available.X-10)/windowWidth), math.max(.1,(available.Y-10)/400))
	surface.Size = px(math.round(available.X/scale), math.round(available.Y/scale))
	surface.Scale.Scale = scale
	local limit = bounds()
	local w = math.min(window.Size.X.Offset, limit.X-4)
	local h = math.min(window.Size.Y.Offset, limit.Y-4)
	window.Size = px(w,h)
	if center then window.Position = px(math.round((limit.X-w)/2),math.round((limit.Y-h)/2))
	else window.Position = clampOrigin(old.X,old.Y,w,h) end
	placeBadge(-badge.Position.X.Offset, badge.Position.Y.Offset)
	closePopup()
	return true
end

local function placePopup(box, owner)
	local pos = canvasPoint(owner.AbsolutePosition)
	local extent = owner.AbsoluteSize/surface.Scale.Scale
	local w,h = box.Size.X.Offset,box.Size.Y.Offset
	local x,y = pos.X + extent.X + 5,pos.Y
	if x+w > bounds().X then x = pos.X-w-5 end
	box.Position = clampOrigin(x,y,w,h)
end

local function newPopup(owner, width, height)
	closePopup()
	cancelBinding()
	popupAnchor = owner
	popup = panel(surface, "Popover", origin, px(width,height))
	popup.ZIndex = 8
	placePopup(popup,owner)
	return popup
end

local function connectLocal(parent)
	for _, object in ipairs(parent:GetDescendants()) do
		if object:GetAttribute("Role") then bindControl(object) end
		if object:GetAttribute("Accent") then tintAccent(object) end
	end
end

openChoices = function(owner)
	if dropdown then
		local same = dropdown:GetAttribute("OwnerKey") == owner:GetAttribute("Key")
		removeDropdown()
		if same then return end
	end
	local key = owner:GetAttribute("Key")
	local options = string.split(owner:GetAttribute("Items"),"|")
	local width = math.max(95,math.round(owner.AbsoluteSize.X/surface.Scale.Scale))
	dropdown = panel(surface,"Options",origin,px(width,8+#options*22))
	dropdownAnchor = owner
	dropdown:SetAttribute("OwnerKey",key)
	dropdown.ZIndex = 10
	local pos = canvasPoint(owner.AbsolutePosition)
	local y = pos.Y + owner.AbsoluteSize.Y/surface.Scale.Scale + 2
	if y+dropdown.Size.Y.Offset > bounds().Y then y = pos.Y-dropdown.Size.Y.Offset-2 end
	dropdown.Position = clampOrigin(pos.X,y,width,dropdown.Size.Y.Offset)
	for i, caption in ipairs(options) do
		local item = text(dropdown,"Item"..i,caption,px(6,4+(i-1)*22),U(1,-12,0,22),
			state[key].Value==caption and activeAccent or theme.normal,13,"TextButton")
		item.Activated:Connect(function()
			state[key].Value = caption
			owner.Value.Text = caption
			removeDropdown()
		end)
	end
end

openGear = function(owner)
	if popupAnchor == owner then closePopup(); return end
	local key, kind = owner:GetAttribute("Key"),owner:GetAttribute("Panel")
	local target = newPopup(owner, 228, 83)
	local inner = frame(target,"Fields",px(6,6),U(1,-12,1,-12))
	local y = 0
	local function check(label, id, initial)
		local value = valueObject(state,id,"BoolValue",initial == true)
		checkbox(inner,id,label,value.Value,px(6,y),U(1,-12,0,24))
		y = y + 24
	end
	local function choice(label, items, initial)
		y = choiceLine(inner,state,key.."_"..slug(label),label,items,initial,y)
	end
	local function range(label, lo, hi, initial)
		y = slider(inner,state,key.."_"..slug(label),label,lo,hi,initial,y)
	end
	local width = 228
	if kind == "material" or kind == "material_simple" then
		width = 365
		choice("material",{"glow","original","flat"},"glow")
		if kind == "material" then
			check("draw occluded",key.."_occluded")
			choice("occluded material",{"original","glow","flat"},"original")
		end
	elseif kind == "watermark" then
		for _, part in ipairs(watermarkParts) do check(part.name,"watermark_"..part.name,true) end
	elseif kind == "binding" then
		check("enabled",key)
		local binding = state[key.."_bind"]
		bindField(inner,binding.Name,binding.Value,px(5,y+3),px(80,18))
		text(inner,"Caption","keybind",px(93,y),U(1,-98,0,24),theme.normal,13)
		y = y + 24
		choice("mode",{"hold","toggle","always"},"hold")
	elseif kind == "indicator" then
		if key == "misc_velocity_indicator" then
			check("velocity takeoff",key.."_takeoff",true)
			check("two color velocity",key.."_two_color")
			range("low velocity threshold",0,500,100)
			range("high velocity threshold",0,1000,200)
			range("position offset",0,540,238)
		elseif key == "misc_keybind_indicator" then
			check("fade animation",key.."_fade",true)
			check("slide animation",key.."_slide")
			range("position offset",0,540,150)
		else
			range("padding",16,72,32)
			range("position offset",0,540,175)
		end
	elseif kind == "practice" then
		for _, spec in ipairs({{"Checkpoint","Q"},{"Teleport","E"},{"Clear","P"},{"Noclip","None"}}) do
			local value = valueObject(state,key.."_"..slug(spec[1]).."_bind","StringValue",spec[2])
			bindField(inner,value.Name,value.Value,px(5,y+2),px(68,18))
			text(inner,"Caption",spec[1],px(85,y),U(1,-90,0,23),theme.normal,13)
			y = y + 23
		end
	elseif kind == "spectators" then
		check("only watching me",key.."_only_me",true)
	elseif kind == "thirdperson" then
		range("distance",0,300,150)
		check("change player alpha when scoped", key.."_scoped_alpha")
		check("smooth",key.."_smooth")
	elseif kind == "axes" then
		for _,axis in ipairs({"x","y","z"}) do range(axis,-180,180,0) end
	elseif kind == "fov" then range("fov",1,180,90)
	elseif kind == "aspect" then range("ratio",.5,3,1.78)
	elseif kind == "bar" or kind == "label" then
		choice("position",{"left","right","top","bottom"},kind == "bar" and "left" or "top")
	elseif kind == "amount" then
		range("amount",0,100,50)
	elseif kind == "dof" then
		for _, spec in ipairs({{"near blurry",0,500,114.61},{"near crisp",0,1000,351.12},
			{"far crisp",0,1000,623.60},{"far blurry",0,1500,900},{"tilt to ground",0,1,.5}}) do
			range(spec[1],spec[2],spec[3],spec[4])
		end
	elseif kind == "shaders" then
		for _, label in ipairs({"brightness","contrast","saturation"}) do range(label,0,200,100) end
		for _, label in ipairs({"color r","color g","color b"}) do range(label,0,255,255) end
	else
		check("enabled",key)
	end
	target.Size = px(width,y+12)
	placePopup(target,owner)
	connectLocal(inner)
end

local function pointerInput(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function startGesture(input, move)
	if not pointerInput(input) then return end
	gesture = {input=input, touch=input.UserInputType == Enum.UserInputType.Touch, move=move}
end

local hueMemory = {}
openColor = function(owner)
	if popupAnchor == owner then closePopup(); return end
	local key = owner:GetAttribute("Key")
	local stored = state[key]
	local h,s,v = stored.Value:ToHSV()
	if s == 0 and hueMemory[key] then h = hueMemory[key] end
	local alphaValue = valueObject(state,key.."_alpha","NumberValue",255)
	local alpha = alphaValue.Value
	local target = newPopup(owner,238,252)
	local sv = frame(target,"SaturationValue",px(9,9),px(168,150),Color3.fromHSV(h,1,1))
	local wash = frame(sv,"White",origin,full,white)
	create("UIGradient",wash,"Gradient",{Transparency=NumberSequence.new(0,1)})
	local shade = frame(sv,"Black",origin,full,gray(0))
	create("UIGradient",shade,"Gradient",{Rotation=90,Transparency=NumberSequence.new(1,0)})
	local marker = frame(sv,"Marker",origin,px(6,6))
	marker.AnchorPoint = Vector2.new(.5,.5)
	rounded(marker,3)
	border(marker,white)
	local svHit = button(sv,"Pick",origin,full)
	local hue = frame(target,"Hue",px(182,9),px(18,150),white)
	local spectrum = {}
	for n=0,6 do spectrum[#spectrum+1] = ColorSequenceKeypoint.new(n/6,Color3.fromHSV(n/6,1,1)) end
	create("UIGradient",hue,"Spectrum",{Rotation=90,Color=ColorSequence.new(spectrum)})
	local hueMarker = frame(hue,"Marker",origin,U(1,0,0,2),white)
	local hueHit = button(hue,"Pick",origin,full)
	local alphaBar = frame(target,"Opacity",px(206,9),px(21,150),gray(67))
	for i=0,14 do
		frame(alphaBar,"Check",U((i%2)*.5,0,i/15,0),U(.5,0,1/15,0),gray(118))
	end
	local ink = frame(alphaBar,"Ink",origin,full,stored.Value)
	create("UIGradient",ink,"Fade",{Rotation=90,Transparency=NumberSequence.new(0,1)})
	local alphaMarker = frame(alphaBar,"Marker",origin,U(1,0,0,2),white)
	local alphaHit = button(alphaBar,"Pick",origin,full)
	local fields={}
	for i,name in ipairs({"R","G","B","A","H","S","V","Alpha"}) do
		local box = inputField(target,name,px(9+55*((i-1)%4),166+25*math.floor((i-1)/4)),px(51,22))
		box.TextSize=12
		fields[name]=box
	end
	local hex = inputField(target,"Hex",px(9,219),px(130,24))
	local sample = frame(target,"Sample",px(147,219),px(80,24),stored.Value)
	rounded(sample,3)
	local function draw(commit)
		sv.BackgroundColor3 = Color3.fromHSV(h,1,1)
		marker.Position = U(s,0,1-v,0)
		hueMarker.Position = U(0,0,h,-1)
		local result = Color3.fromHSV(h,s,v)
		sample.BackgroundColor3 = result
		sample.BackgroundTransparency = 1-alpha/255
		ink.BackgroundColor3=result
		alphaMarker.Position=U(0,0,1-alpha/255,-1)
		local values={R=result.R*255,G=result.G*255,B=result.B*255,A=alpha,H=h*360,S=s*255,V=v*255,Alpha=alpha}
		for name,box in pairs(fields) do
			box.Text=(name=="Alpha" and "A" or name)..":"..math.round(values[name])
		end
		hex.Text = "#"..result:ToHex():upper()..(alpha<255 and string.format("%02X",alpha) or "")
		if commit then
			hueMemory[key] = h
			stored.Value = result
			alphaValue.Value = alpha
			if key == "misc_custom_menu_accent_color_1" then state.misc_custom_menu_accent.Value = true end
		end
	end
	local function track(control, callback)
		control.InputBegan:Connect(function(input)
			if not pointerInput(input) then return end
			local function move(pos)
				if not target.Parent then return end
				local offset = Vector2.new(pos.X,pos.Y) - control.AbsolutePosition
				callback(math.clamp(offset.X/math.max(1,control.AbsoluteSize.X),0,1),
					math.clamp(offset.Y/math.max(1,control.AbsoluteSize.Y),0,1))
				draw(true)
			end
			startGesture(input,move)
			move(input.Position)
		end)
	end
	track(svHit,function(x,y) s=x; v=1-y end)
	track(hueHit,function(_,y) h=y end)
	track(alphaHit,function(_,y) alpha=math.round((1-y)*255) end)
	local function setRGB(rgb)
		local hueValue,saturation,brightness=rgb:ToHSV()
		if saturation>0 then h=hueValue end
		s,v=saturation,brightness
	end
	for name,box in pairs(fields) do
		box.FocusLost:Connect(function()
			local n=tonumber(box.Text:match("([^:]+)$"))
			if not n or n~=n then draw(false); return end
			n=math.round(math.clamp(n,0,name=="H" and 360 or 255))
			if name=="H" then h=n/360
			elseif name=="S" then s=n/255
			elseif name=="V" then v=n/255
			elseif name=="A" or name=="Alpha" then alpha=n
			else
				local rgb=Color3.fromHSV(h,s,v)
				setRGB(Color3.new(name=="R" and n/255 or rgb.R,name=="G" and n/255 or rgb.G,name=="B" and n/255 or rgb.B))
			end
			draw(true)
		end)
	end
	hex.FocusLost:Connect(function()
		local value = hex.Text:match("^%s*#?(%x+)%s*$")
		if value and (#value == 3 or #value == 4) then value = value:gsub("%x","%0%0") end
		if value and (#value == 6 or #value == 8) then
			if #value==8 then alpha=tonumber(value:sub(7),16) end
			setRGB(Color3.fromHex(value:sub(1,6)))
			draw(true)
		else
			draw(false)
		end
	end)
	draw(false)
end

local function isInside(object, point)
	if not object then return false end
	local a,b = object.AbsolutePosition,object.AbsoluteSize
	return point.X >= a.X and point.X <= a.X+b.X and point.Y >= a.Y and point.Y <= a.Y+b.Y
end

local function styleList(list, filterText, selection)
	local items = {}
	for _, child in ipairs(list:GetChildren()) do
		if child:IsA("TextButton") then items[#items+1] = child end
	end
	table.sort(items,function(a,b) return a:GetAttribute("Order") < b:GetAttribute("Order") end)
	local y = 0
	for _, item in ipairs(items) do
		local name = item:GetAttribute("Key")
		item.Visible = name:lower():find(filterText:lower(),1,true) ~= nil
		item.BackgroundTransparency = name == selection and 0 or 1
		if item.Visible then item.Position = px(0,y); y = y + 20 end
	end
	list.CanvasSize = px(0,y)
end

local function updateSkinPage(name)
	local page = pages.skins.Sections[name]
	local item, finish = selectedSkins[name],selectedFinishes[name]
	page.Options.Editor.Visible = item ~= nil
	page.Options.Hint.Visible = item == nil
	page.Options.skin_options_heading.Caption.Text = item or "skin options"
	page.Items.Selection.Text = item and (item.."\nskin: "..(finish or "none")) or ""
	styleList(page.Items.List,page.Items.Search.Text,item)
	local editor = page.Options.Editor
	styleList(editor.List,editor.Search.Text,finish)
end

updateInventory = function()
	local list = pages.skins.Sections.inventory.List
	for _, child in ipairs(list:GetChildren()) do child:Destroy() end
	for index, caption in ipairs(inventory) do
		local line = frame(list,"Item"..index,px(0,(index-1)*26),U(1,-8,0,26))
		local dot = frame(line,"Rarity",px(4,10),px(6,6),index==1 and Color3.fromRGB(177,92,183) or Color3.fromRGB(186,85,90))
		rounded(dot,3)
		text(line,"Caption",caption,px(16,0),U(1,-85,1,0),theme.normal,13)
		local erase = smallButton(line,"Remove","remove",U(1,-63,0,3),px(60,19))
		erase.Activated:Connect(function()
			table.remove(inventory,index)
			updateInventory()
		end)
	end
	list.CanvasSize = px(0,#inventory*26)
end

updateProfiles = function()
	local manager = pages.settings.Manager
	local list = manager.Profiles
	for _, child in ipairs(list:GetChildren()) do child:Destroy() end
	for index, name in ipairs(selectedProfiles) do
		local item = text(list,"Profile"..index,name,px(0,(index-1)*20),U(1,-6,0,20),theme.normal,13,"TextButton")
		item.BackgroundColor3 = gray(52)
		item.BackgroundTransparency = name == manager.ProfileName.Text and 0 or 1
		item.Activated:Connect(function()
			manager.ProfileName.Text = name
			updateProfiles()
		end)
	end
	list.CanvasSize = px(0,20*#selectedProfiles)
end

local function captureLayout(sourceWindow, sourceBadge)
	return {size=sourceWindow.Size, position=sourceWindow.Position, watermark=sourceBadge.Position}
end

local function restoreLayout(layout)
	local area = bounds()
	if area.X < 16 or area.Y < 16 then return end
	local width = math.min(layout.size.X.Offset, area.X-4)
	local height = math.min(layout.size.Y.Offset, area.Y-4)
	window.Size = px(width,height)
	window.Position = clampOrigin(layout.position.X.Scale*area.X + layout.position.X.Offset,
		layout.position.Y.Scale*area.Y + layout.position.Y.Offset, width, height)
	placeBadge(-layout.watermark.X.Offset,layout.watermark.Y.Offset)
end

local function snapshot()
	local values = {}
	for _, item in ipairs(state:GetChildren()) do
		if item:IsA("ValueBase") then values[item.Name] = item.Value end
	end
	return {values=values, layout=captureLayout(window,badge)}
end

local function profileAction(action)
	local manager = pages.settings.Manager
	local name = manager.ProfileName.Text:match("^%s*(.-)%s*$")
	if name == "" then return end
	local index = table.find(selectedProfiles,name)
	if action == "save" then
		manager.ProfileName.Text = name
		if not index then table.insert(selectedProfiles,name) end
		profileData[name] = snapshot()
	elseif action == "load" and profileData[name] then
		closePopup()
		local profile = profileData[name]
		for _, item in ipairs(state:GetChildren()) do
			if item:IsA("ValueBase") then
				local value = profile.values[item.Name]
				if value == nil then value = defaultValues[item.Name] end
				if value ~= nil then item.Value = value end
			end
		end
		restoreLayout(profile.layout)
	elseif action == "delete" and index then
		table.remove(selectedProfiles,index)
		profileData[name] = nil
		manager.ProfileName.Text = selectedProfiles[1] or ""
	end
	updateProfiles()
end

local function watchValue(control, value, render)
	render(value.Value)
	local link = value.Changed:Connect(render)
	control.Destroying:Once(function() link:Disconnect() end)
end

local function dragWindow(control, resizing)
	control.InputBegan:Connect(function(input)
		if not pointerInput(input) then return end
		closePopup()
		cancelBinding()
		local first = canvasPoint(input.Position)
		local top = canvasPoint(window.AbsolutePosition)
		local w,h = window.Size.X.Offset,window.Size.Y.Offset
		startGesture(input,function(pos)
			local d = canvasPoint(pos) - first
			if resizing then
				local space = bounds() - top
				window.Size = px(math.clamp(w+d.X,math.min(615,space.X),space.X),
					math.clamp(h+d.Y,math.min(300,space.Y),space.Y))
			else
				window.Position = clampOrigin(top.X+d.X,top.Y+d.Y,w,h)
			end
		end)
	end)
end

local function bindBadge(control)
	local dragged = false
	control.InputBegan:Connect(function(input)
		if not pointerInput(input) then return end
		dragged = false
		if not window.Visible then return end
		local start = canvasPoint(input.Position)
		local right, top = -badge.Position.X.Offset, badge.Position.Y.Offset
		startGesture(input,function(pos)
			local delta = canvasPoint(pos) - start
			if not dragged and delta.X*delta.X + delta.Y*delta.Y < 16 then return end
			dragged = true
			placeBadge(right-delta.X, top+delta.Y)
		end)
	end)
	control.Activated:Connect(function()
		if not dragged then toggleMenu() end
		dragged = false
	end)
end

bindControl = function(control)
	local kind, key = control:GetAttribute("Role"),control:GetAttribute("Key")
	if kind == "toggle" then
		local value = state[key]
		local hover = false
		local function paint()
			control.Box.Dot.Visible = value.Value
			control.Caption.TextColor3 = value.Value and theme.active or (hover and theme.normal or theme.muted)
		end
		watchValue(control,value,paint)
		control.MouseEnter:Connect(function() hover=true; paint() end)
		control.MouseLeave:Connect(function() hover=false; paint() end)
		control.Activated:Connect(function() value.Value = not value.Value end)
	elseif kind == "binding" then
		watchValue(control,state[key],function(value) control.Text = bindCaption(value) end)
		local modeKey = key:gsub("_bind$","_mode")
		if state:FindFirstChild(modeKey) then
			control.MouseButton2Click:Connect(function()
				local box = newPopup(control,215,38)
				choiceLine(box,state,modeKey,"mode",{"hold","toggle","always"},"hold",6)
				connectLocal(box)
			end)
		end
		control.Activated:Connect(function()
			cancelBinding()
			waitingBind = control
			bindingShield = button(surface,"BindingCapture",origin,full)
			bindingShield.ZIndex = 12
			bindingShield.Activated:Connect(function() if waitingBind then cancelBinding() end end)
			control.Text = "..."
			control.TextColor3 = activeAccent
		end)
	elseif kind == "color" then
		watchValue(control,state[key],function(value) control.BackgroundColor3 = value end)
		watchValue(control,valueObject(state,key.."_alpha","NumberValue",255),function(a) control.BackgroundTransparency=1-a/255 end)
		control.Activated:Connect(function() openColor(control) end)
	elseif kind == "choice" then
		watchValue(control,state[key],function(value) control.Value.Text = value end)
		control.Activated:Connect(function() openChoices(control) end)
	elseif kind == "gear" then
		control.Activated:Connect(function() openGear(control) end)
	elseif kind == "slider" then
		local lo,hi = control:GetAttribute("Min"),control:GetAttribute("Max")
		local value = state[key]
		watchValue(control,value,function(n)
			control.Rail.Fill.Size = U(math.clamp((n-lo)/(hi-lo),0,1),0,1,0)
			control.Parent.Value.Text = string.format("%.2f",n)
		end)
		local number = control.Parent.Value
		if number:IsA("TextBox") then
			number.FocusLost:Connect(function()
				local typed = tonumber(number.Text)
				if typed and typed == typed then value.Value = math.clamp(typed,lo,hi) end
				number.Text = string.format("%.2f",value.Value)
			end)
		end
		local minus,plus=control.Parent:FindFirstChild("Minus"),control.Parent:FindFirstChild("Plus")
		if minus and plus then
			local step=hi-lo<=5 and .01 or 1
			minus.Activated:Connect(function() value.Value=math.clamp(value.Value-step,lo,hi) end)
			plus.Activated:Connect(function() value.Value=math.clamp(value.Value+step,lo,hi) end)
		end
		control.InputBegan:Connect(function(input)
			if not pointerInput(input) then return end
			local function move(pos)
				if not control.Parent then return end
				local fraction = math.clamp((pos.X-control.AbsolutePosition.X)/math.max(1,control.AbsoluteSize.X),0,1)
				local precision = key:match("_seed$") and 1 or 100
				value.Value = math.round((lo + fraction*(hi-lo))*precision)/precision
			end
			startGesture(input,move)
			move(input.Position)
		end)
	elseif kind == "tab" then
		control.Activated:Connect(function() setTab(key) end)
	elseif kind == "subtab" then
		control.Activated:Connect(function() setSubtab(control.Parent.Parent,key) end)
	elseif kind == "drag" or kind == "resize" then
		dragWindow(control,kind == "resize")
	elseif kind == "menu" then
		if control.Parent == badge then bindBadge(control) else control.Activated:Connect(toggleMenu) end
	elseif kind == "profile" then
		control.Activated:Connect(function() profileAction(key) end)
	elseif kind == "skinItem" or kind == "finish" then
		control.Activated:Connect(function()
			local category = currentSubtab.skins
			if kind == "skinItem" then
				selectedSkins[category] = key
				selectedFinishes[category] = finishLists[category][1]
			else selectedFinishes[category] = key end
			updateSkinPage(category)
		end)
	elseif kind == "inventoryAdd" then
		control.Activated:Connect(function()
			if not selectedSkins[key] then return end
			table.insert(inventory,selectedSkins[key].." | "..(selectedFinishes[key] or "none"))
			updateInventory()
		end)
	end
end

local function connectScroll(view)
	local content = view:FindFirstChild("Content")
	if not content then return end
	local track = view.Parent:FindFirstChild(view.Name.."Scrollbar")
	local thumb = track.Thumb
	local function scrollRange()
		return math.max(0, view.AbsoluteCanvasSize.Y - view.AbsoluteWindowSize.Y)
	end
	local function gutter()
		if view.AbsoluteSize.Y <= 0 then return end
		local total = view.CanvasSize.Y.Offset
		local limit = scrollRange()
		local overflow = limit > 1
		content.Size = U(1,overflow and -16 or 0,0,total)
		track.Visible = overflow
		if overflow then
			local fraction = math.clamp(view.AbsoluteWindowSize.Y/math.max(1,view.AbsoluteCanvasSize.Y),0,1)
			local travel = (1-fraction)*math.clamp(view.CanvasPosition.Y/limit,0,1)
			thumb.Size = U(1,0,fraction,0)
			thumb.Position = U(0,0,travel,0)
		end
	end
	gutter()
	view:GetPropertyChangedSignal("AbsoluteSize"):Connect(gutter)
	view:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(gutter)
	view:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(gutter)
	thumb.InputBegan:Connect(function(input)
		if not pointerInput(input) then return end
		closePopup()
		local startY, offset = input.Position.Y, view.CanvasPosition.Y
		startGesture(input,function(pos)
			local travel = math.max(1,track.AbsoluteSize.Y-thumb.AbsoluteSize.Y)
			local limit = scrollRange()
			view.CanvasPosition = Vector2.new(0,math.clamp(offset+(pos.Y-startY)/travel*limit,0,limit))
		end)
	end)
	view:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		gutter()
		if popupAnchor and popupAnchor:IsDescendantOf(view) then closePopup() end
		if dropdown then removeDropdown() end
	end)
end

for _, object in ipairs(surface:GetDescendants()) do
	if object:GetAttribute("Accent") then table.insert(accentFills, object) end
	if object:GetAttribute("AccentText") then table.insert(accentLabels, object) end
	if object:GetAttribute("Role") then bindControl(object) end
	if object:IsA("ScrollingFrame") then connectScroll(object) end
end
for category in pairs(catalogue) do
	local sub = pages.skins.Sections[category]
	for _, box in ipairs({sub.Items.Search,sub.Options.Editor.Search}) do
		box:GetPropertyChangedSignal("Text"):Connect(function() updateSkinPage(category) end)
	end
end

state.misc_custom_menu_accent.Changed:Connect(setColors)
state.misc_custom_menu_accent_color_1.Changed:Connect(setColors)
accentAlphaValue.Changed:Connect(setColors)
state.misc_watermark.Changed:Connect(updateBadge)
for _, part in ipairs(watermarkParts) do state["watermark_"..part.name].Changed:Connect(updateBadge) end
local firstFit = true
local carriedLayout
if previous then carriedLayout = captureLayout(previous.Desktop.Canvas.Window, previous.Desktop.Canvas.Watermark) end
local function viewportChanged()
	if fitViewport(firstFit) then
		firstFit = false
		if carriedLayout then
			restoreLayout(carriedLayout)
			carriedLayout = nil
		end
	end
end
stage:GetPropertyChangedSignal("AbsoluteSize"):Connect(viewportChanged)

local globalLinks = {}
local function listen(signal, callback)
	globalLinks[#globalLinks+1] = signal:Connect(callback)
end

-- Average frames over the elapsed render time. Only read the local player's
-- round-trip latency once per interval, converting seconds to milliseconds.
local function startWatermarkReadings()
	local frames, elapsed = 0, 0
	local function refresh()
		if badge.fps.Visible then
			badge.fps.Value.Text = elapsed > 0 and string.format("%d fps", math.round(frames/elapsed)) or "-- fps"
		end
		if badge.ping.Visible then
			local ok, seconds = pcall(localPlayer.GetNetworkPing, localPlayer)
			local valid = ok and type(seconds) == "number" and seconds >= 0 and seconds < math.huge
			badge.ping.Value.Text = valid and string.format("%d ms", math.round(seconds*1000)) or "-- ms"
		end
		if badge.time.Visible then
			badge.time.Value.Text = DateTime.now():FormatLocalTime("HH:mm", "en-us")
		end
	end
	local function restart()
		frames, elapsed = 0, 0
		if badge.Visible then refresh() end
	end
	restart()
	badge:GetPropertyChangedSignal("Visible"):Connect(restart)
	listen(runService.PreRender, function(deltaTime)
		if not badge.Visible or deltaTime <= 0 then return end
		frames = frames + 1
		elapsed = elapsed + deltaTime
		if elapsed >= 0.5 then
			refresh()
			frames, elapsed = 0, 0
		end
	end)
end

local function inputName(input)
	if input.UserInputType == Enum.UserInputType.Keyboard then return input.KeyCode.Name end
	local name = input.UserInputType.Name
	return name:match("^MouseButton%d$") and name or nil
end

-- The HUD reads the local character's horizontal speed and displays local input.
local function startMovementHud()
	local hud = frame(surface,"MovementHUD",origin,full)
	local scale = create("UIScale",hud,"Scale",{Scale=1})
	window.ZIndex, badge.ZIndex, surface.Reopen.ZIndex = 3,4,4
	local function setting(prefix,suffix,kind,initial)
		return valueObject(state,"misc_"..prefix.."_"..suffix,kind,initial)
	end
	local function opacity(key)
		return valueObject(state,key.."_alpha","NumberValue",255)
	end
	local function caption(parent,name,title,pos,size,fontSize)
		local label = text(parent,name,title,pos,size,white,fontSize)
		label.TextXAlignment = Enum.TextXAlignment.Center
		label.FontFace = bold
		label.TextStrokeColor3 = gray(12)
		label.TextStrokeTransparency = .55
		return label
	end
	local speedText = caption(hud,"Velocity","0",origin,px(340,44),28)
	speedText.AnchorPoint = Vector2.new(.5,.5)
	local takeoff = setting("velocity_indicator","takeoff","BoolValue",true)
	local twoColor = setting("velocity_indicator","two_color","BoolValue",false)
	local low = setting("velocity_indicator","low_velocity_threshold","NumberValue",100)
	local high = setting("velocity_indicator","high_velocity_threshold","NumberValue",200)
	local speedY = setting("velocity_indicator","position_offset","NumberValue",238)
	local speedAlpha1 = opacity("misc_velocity_indicator_color_1")
	local speedAlpha2 = opacity("misc_velocity_indicator_color_2")
	local fade = setting("keybind_indicator","fade","BoolValue",true)
	local slide = setting("keybind_indicator","slide","BoolValue",false)
	local bindY = setting("keybind_indicator","position_offset","NumberValue",150)
	local bindAlpha1 = opacity("misc_keybind_indicator_color_1")
	local bindAlpha2 = opacity("misc_keybind_indicator_color_2")
	local padding = setting("keystrokes","padding","NumberValue",32)
	local keysY = setting("keystrokes","position_offset","NumberValue",175)
	local keysAlpha = opacity("misc_keystrokes_color_1")
	local keys = frame(hud,"Keystrokes",origin,px(1,1))
	local strokes = {
		{"a","A"},{"w","W"},{"d","D"},
		{"c","LeftControl","RightControl"},{"s","S"},{"j","Space"},
	}
	local held, watched = {}, {}
	for i,slot in ipairs(strokes) do
		watched[slot[2]] = true
		if slot[3] then watched[slot[3]] = true end
		local label = caption(keys,"Key"..i,"_",origin,px(42,38),26)
		label.AnchorPoint = Vector2.new(.5,.5)
	end
	local strip = frame(hud,"KeybindIndicator",origin,px(1,1))
	local function card(name,title,sideX,sideY)
		local box = panel(hud,name,origin,px(190,34))
		box.Active = false
		local titleLabel = caption(box,"Heading",title,px(5,1),U(1,-10,0,31),15)
		titleLabel.TextStrokeTransparency = 1
		local x = setting(name,"x","NumberValue",sideX)
		local y = setting(name,"y","NumberValue",sideY)
		local handle = button(box,"Drag",origin,U(1,0,0,32))
		local function freeSpace()
			local area = bounds()/scale.Scale
			return math.max(1,area.X-box.Size.X.Offset-20),math.max(1,area.Y-box.Size.Y.Offset-20)
		end
		local function place()
			local dx,dy = freeSpace()
			box.Position = px(10+math.round(x.Value*dx),10+math.round(y.Value*dy))
			handle.Visible = window.Visible
		end
		handle.InputBegan:Connect(function(input)
			if not window.Visible or not pointerInput(input) then return end
			closePopup()
			local point,ox,oy = canvasPoint(input.Position),x.Value,y.Value
			startGesture(input,function(pos)
				local delta = (canvasPoint(pos)-point)/scale.Scale
				local dx,dy = freeSpace()
				x.Value = math.clamp(ox+delta.X/dx,0,1)
				y.Value = math.clamp(oy+delta.Y/dy,0,1)
				place()
			end)
		end)
		return box,place
	end
	local list, placeList = card("KeybindList","keybinds",0,.49)
	local practice, placePractice = card("Practice","practice",0,.56)
	local spectators, placeSpectators = card("Spectators","spectators",1,.5)
	local function cardRow(parent,index,left)
		local line = frame(parent,"Row"..index,px(10,30+(index-1)*20),U(1,-20,0,20))
		text(line,"Action",left,origin,U(.55,0,1,0),theme.active,13)
		local detail = text(line,"Detail","",U(.45,0,0,0),U(.55,0,1,0),theme.normal,13)
		detail.TextXAlignment = Enum.TextXAlignment.Right
		return line
	end
	local actions = {}
	for _,spec in ipairs({
		{"misc_edge_bug","edge bug","eb"},{"misc_jump_bug","jump bug","jb"},{"misc_long_jump","long jump","lj"},
		{"misc_edge_jump","edge jump","ej"},{"misc_mini_jump","mini jump","mj"},{"misc_fast_ladder","fast ladder","fl"},
		{"misc_pixelsurf","pixelsurf","ps"},{"aim_enable_aimbot","aimbot"},{"aim_enable_triggerbot","triggerbot"},
		{"aim_override_visible","override visible"},{"visual_local_thirdperson","thirdperson"},
	}) do
		local key,bind = spec[1], state:FindFirstChild(spec[1].."_bind")
		if bind then
			local mode = valueObject(state,key.."_mode","StringValue","hold")
			local action = {bind=bind,mode=mode,enabled=state[key],level=0,toggled=false}
			action.row = cardRow(list,#actions+1,spec[2])
			if spec[3] then
				action.label = caption(strip,spec[3],spec[3],origin,px(38,40),27)
				action.label.AnchorPoint = Vector2.new(.5,.5)
			end
			local function reset() action.toggled=false; action.level=0 end
			mode.Changed:Connect(reset)
			bind.Changed:Connect(reset)
			action.enabled.Changed:Connect(reset)
			table.insert(actions,action)
		end
	end
	local practiceKeys = {}
	for i,pair in ipairs({{"Checkpoint","Q"},{"Teleport","E"},{"Clear","P"},{"Noclip","None"}}) do
		local binding = setting("practice",slug(pair[1]).."_bind","StringValue",pair[2])
		local line = cardRow(practice,i,pair[1])
		table.insert(practiceKeys,{bind=binding,line=line})
	end
	practice.Size = px(190,116)
	-- Experiences can supply spectator rows as StringValues (observer name -> target name).
	local source = create("Folder",screen,"Spectators")
	local onlyMe = setting("spect_list","only_me","BoolValue",true)
	local observerRows = {}
	local function refreshObservers()
		for _,row in ipairs(observerRows) do row:Destroy() end
		observerRows = {}
		for _,entry in ipairs(source:GetChildren()) do
			if entry:IsA("StringValue") and (not onlyMe.Value or entry.Value==localPlayer.Name) then
				local row = cardRow(spectators,#observerRows+1,entry.Name)
				row.Detail.Text = onlyMe.Value and "" or entry.Value
				table.insert(observerRows,row)
			end
		end
		spectators.Size = px(190,34+20*#observerRows)
	end
	source.ChildAdded:Connect(function(entry)
		if entry:IsA("StringValue") then
			local link = entry.Changed:Connect(refreshObservers)
			local rename = entry:GetPropertyChangedSignal("Name"):Connect(refreshObservers)
			entry.AncestryChanged:Once(function() link:Disconnect(); rename:Disconnect() end)
		end
		refreshObservers()
	end)
	source.ChildRemoved:Connect(refreshObservers)
	onlyMe.Changed:Connect(refreshObservers)
	local function keyChanged(name,down)
		if not down then held[name]=nil; return end
		if held[name] then return end
		local relevant = watched[name]
		for _,act in ipairs(actions) do
			if act.bind.Value == name then
				relevant = true
				if act.enabled.Value and act.mode.Value=="toggle" then act.toggled=not act.toggled end
			end
		end
		for _,item in ipairs(practiceKeys) do
			if item.bind.Value == name then relevant=true end
		end
		if relevant then held[name]=true end
	end
	local function clear() held = {} end
	local previousRoot, previousGround, launchSpeed
	local function updateSpeed()
		local char = localPlayer.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if root~=previousRoot then previousRoot,previousGround,launchSpeed=root,nil,nil end
		if not root or not root:IsA("BasePart") then speedText.Text="--"; return end
		local velocity = root.AssemblyLinearVelocity
		local speed = math.sqrt(velocity.X*velocity.X + velocity.Z*velocity.Z)
		local n = math.round(speed)
		local humanoid = char:FindFirstChildOfClass("Humanoid")
		if humanoid then
			local ground = humanoid.FloorMaterial~=Enum.Material.Air
			if previousGround==true and not ground then launchSpeed=n end
			previousGround = ground
		end
		speedText.Text = takeoff.Value and launchSpeed and string.format("%d (%d)",n,launchSpeed) or tostring(n)
		local t=0
		if twoColor.Value then
			local span=high.Value-low.Value
			if span==0 then t=speed>=high.Value and 1 or 0 else t=math.clamp((speed-low.Value)/span,0,1) end
		end
		speedText.TextColor3=state.misc_velocity_indicator_color_1.Value:Lerp(state.misc_velocity_indicator_color_2.Value,t)
		local alpha=(speedAlpha1.Value+(speedAlpha2.Value-speedAlpha1.Value)*t)/255
		speedText.TextTransparency=1-alpha
		speedText.TextStrokeTransparency=1-.45*alpha
	end
	local function paint(dt)
		speedText.Visible = state.misc_velocity_indicator.Value
		keys.Visible = state.misc_keystrokes.Value
		strip.Visible = state.misc_keybind_indicator.Value
		list.Visible = state.misc_keybind_list.Value
		practice.Visible = state.misc_practice.Value
		spectators.Visible = state.misc_spect_list.Value
		if not speedText.Visible then previousRoot,previousGround,launchSpeed=nil,nil,nil end
		hud.Visible=speedText.Visible or keys.Visible or strip.Visible or list.Visible or practice.Visible or spectators.Visible
		if not hud.Visible then return end
		local area = bounds()
		if area.Y<16 or area.X<16 then return end
		local unit = math.clamp(math.min(area.Y/1080,area.X/1280),.4,1.6)
		scale.Scale=unit
		hud.Size=px(math.round(area.X/unit),math.round(area.Y/unit))
		if speedText.Visible then
			speedText.Position=U(.5,0,1,-speedY.Value)
			updateSpeed()
		end
		if keys.Visible then
			keys.Position=U(.5,0,1,-keysY.Value)
			for i,slot in ipairs(strokes) do
				local label=keys["Key"..i]
				label.Position=px(((i-1)%3-1)*padding.Value,(math.floor((i-1)/3)-.5)*padding.Value)
				label.Text=(held[slot[2]] or (slot[3] and held[slot[3]])) and slot[1] or "_"
				label.TextColor3=state.misc_keystrokes_color_1.Value
				label.TextTransparency=1-keysAlpha.Value/255
				label.TextStrokeTransparency=1-.45*keysAlpha.Value/255
			end
		end
		if list.Visible or strip.Visible then
			strip.Position=U(.5,0,1,-bindY.Value)
			local rows,letters=0,0
			for _,act in ipairs(actions) do
				local mode=act.bind.Value=="None" and "always" or act.mode.Value
				local active=act.enabled.Value and (mode=="always" or (mode=="toggle" and act.toggled) or (mode=="hold" and held[act.bind.Value]))
				act.active=active
				if list.Visible then
					act.row.Visible=active or false
					if active then
						act.row.Position=px(10,30+rows*20)
						local key=act.bind.Value=="None" and "" or bindCaption(act.bind.Value).." "
						act.row.Detail.Text=key.."["..mode.."]"
						rows=rows+1
					end
				end
				if strip.Visible and act.label then
					local target=active and 1 or 0
					if fade.Value or slide.Value then
						act.level=math.clamp(act.level+(active and 1 or -1)*dt*8,0,1)
					else act.level=target end
					act.label.Visible=act.level>0
					if act.label.Visible then letters=letters+1 end
				end
			end
			if list.Visible then list.Size=px(190,34+rows*20);placeList() end
			local index=0
			if strip.Visible then
				for _,act in ipairs(actions) do
					if act.label and act.label.Visible then
						local phase=act.level
						local offset=slide.Value and (1-phase)*28 or 0
						act.label.Position=px((index-(letters-1)/2)*39+offset,0)
						local lit=act.active and act.bind.Value~="None" and held[act.bind.Value]
						act.label.TextColor3=lit and state.misc_keybind_indicator_color_2.Value or state.misc_keybind_indicator_color_1.Value
						local alpha=(lit and bindAlpha2.Value or bindAlpha1.Value)/255*(fade.Value and phase or 1)
						act.label.TextTransparency=1-alpha
						act.label.TextStrokeTransparency=1-.45*alpha
						index=index+1
					end
				end
			end
		end
		if practice.Visible then
			for _,item in ipairs(practiceKeys) do
				item.line.Detail.Text=bindCaption(item.bind.Value)
				item.line.Detail.TextColor3=held[item.bind.Value] and activeAccent or theme.normal
			end
			placePractice()
		end
		if spectators.Visible then placeSpectators() end
	end
	for _,option in ipairs({"velocity_indicator","keystrokes","keybind_indicator","keybind_list","practice","spect_list"}) do
		state["misc_"..option].Changed:Connect(function() paint(0) end)
	end
	paint(0)
	local elapsed=0
	listen(runService.PreRender,function(dt)
		if not hud.Visible then return end
		elapsed=elapsed+dt
		if elapsed>=1/60 then paint(elapsed);elapsed=0 end
	end)
	return keyChanged,clear
end

local hudInput, clearHudInput = startMovementHud()

listen(inputService.InputBegan,function(input, processed)
	local name = inputName(input)
	if waitingBind and name then
		local control = waitingBind
		if name ~= "Escape" then
			local key = control:GetAttribute("Key")
			if name == "Backspace" or name == "Delete" then name = key=="misc_custom_menu_key_bind" and "Insert" or "None" end
			state[key].Value = name
		end
		cancelBinding()
		return
	end
	if pointerInput(input) then
		local p = input.Position
		if dropdown and not isInside(dropdown,p) and not isInside(dropdownAnchor,p) then removeDropdown() end
		if popup and not isInside(popup,p) and not isInside(dropdown,p) and not isInside(popupAnchor,p) then closePopup() end
	end
	if inputService:GetFocusedTextBox() then return end
	if name and not processed then hudInput(name,true) end
	if name == "Escape" and (popup or dropdown) then closePopup(); return end
	local menuKey = state.misc_custom_menu_key.Value and state.misc_custom_menu_key_bind.Value or "Insert"
	if name == menuKey and not processed then toggleMenu() end
end)
listen(inputService.InputChanged,function(input)
	if not gesture then return end
	if (gesture.touch and input==gesture.input) or (not gesture.touch and input.UserInputType==Enum.UserInputType.MouseMovement) then
		gesture.move(input.Position)
	end
end)
listen(inputService.InputEnded,function(input)
	local name = inputName(input)
	if name then hudInput(name,false) end
	if gesture and (input == gesture.input or (not gesture.touch and input.UserInputType==Enum.UserInputType.MouseButton1)) then
		gesture = nil
	end
end)
listen(inputService.TextBoxFocused,clearHudInput)
listen(inputService.WindowFocusReleased,function() gesture=nil; cancelBinding(); clearHudInput() end)
screen.Destroying:Once(function()
	for _, link in ipairs(globalLinks) do link:Disconnect() end
end)

setTab("misc")
setColors()
updateBadge()
updateInventory()
updateProfiles()
screen.Parent = playerGui
viewportChanged()
startWatermarkReadings()
for _, name in ipairs(selectedProfiles) do profileData[name] = snapshot() end
screen:SetAttribute("MenuRevision",revision)
screen:SetAttribute("Mounted",true)
if previous then previous:Destroy() end
