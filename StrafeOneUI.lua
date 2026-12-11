-- strafe.one menu study for Roblox Studio. All option values belong to this ScreenGui.
-- The .rbxmx contains the editable layout. This same LocalScript can also build it on its own.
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
local minimumWidth, minimumHeight = 500, 320
local rowHeight, headingHeight = 28, 23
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

-- Supersampled reference trace and symmetric cog. No external asset download.
local smoothMasks = {
 rabbit = {w=128,h=116,data=
"47030102460401084704010e4804010d490401094a040101450501024605040f4a05010c4b0501042d0601052e06010a2f06020b310601083206010733060102450601094606060f4c06010b4d0601022c0701092d07070f3407010b3507010736070101440701024507080f4d07010e4e0701062b0801032c080a0f3608010e37080109380801024408010845080a0f4f08010a500801032b0901082c090c0f3809010e390901073a0901014409010d45090c0f510901062b0a010a2c0a0e0f3a0a010e3b0a0108430a0101440a010e450a0d0f520a0109530a01012b0b010b2c0b100f3c0b010c3d0b0105430b0107440b0f0f530b010c540b01022b0c010b2c0c120f3e0c01093f0c0104420c0104430c010e440c100f540c010d550c01022b0d01092c0d140f400d020c420d130f550d010d560d01012b0e01072c0e2a0f560e01092b0f01052c0f2b0f570f01062b1001022c102b0f5710010e581001012c11010c2d112b0f581101082c1201082d122b0f5812010e591201012c1301042d132c0f591301052d14010c2e142b0f5914010b2d1501082e152b0f5915010e5a1501012d1601032e162c0f5a1601052e1701092f172b0f5a1701092e1801022f18010e30182a0f5a18010d5b1801012f19010730192b0f5b1901042f1a0101301a010e311a2a0f5b1a0106301b0105311b2a0f" ..
"5b1b010a311c0109321c290f5b1c010d5c1c0101311d0101321d010d331d290f5c1d0104321e0102331e010e341e280f5c1e0108331f0104341f280f5c1f010b342001073520270f5c20010e5d2001013521010a3621270f5d210105352201013622010c3722260f5d22010b362301023723010d3823260f5e230101372401033824010d3924250f5e240108382501023925010d3a25250f5f250102392601023a26010c3b26240f5f2601093a2701013b27010b3c27240f602701043c2801073d28230f6028010e612801023d2901033e29010b3f29220f6129010b3f2a0104402a010b412a210f622a010c632a0101412b0106422b010c432b200f632b010c642b0101432c0107442c200f642c010d652c0103442d0103452d010b462d1f0f652d010e662d0104462e0108472e200f672e0108472f0106482f200f682f010b692f0103483001064930200f6930010e6a3001054931010a4a31210f6b310107493201074a32220f6c32010a6d320101493301084a33230f6d33010c6e3301014934010c4a34240f6e34010c6f340102483501084935260f6f35010d70350102473601084836280f7036010c71360101453701014637010b47372a0f7137010943380103443801074538010d46382c0f723801042b3901022c3901042d3901072e3901082f3901093039090b393901093a390708" ..
"4139010b4239010d43392f0f7239010e73390101273a0102283a0106293a01082a3a010c2b3a010e2c3a470f733a0108243b0102253b0106263b010c273b4c0f733b010e743b0101223c0103233c0109243c500f743c0108203d0104213d010b223d520f743d010e753d01011e3e01031f3e010b203e550f753e01081d3f01061e3f010e1f3f560f753f010c1b4001011c4001091d40580f7540010e764001021a4101031b41010d1c415a0f76410106194201041a42010e1b425b0f7642010a184301051943010e1a435c0f7643010b1744010618445e0f7644010d77440101164501041745010e18455e0f7645010e77450101154601021646010d17465f0f7646010e774601011547010b1647600f7647010d77470101144801081548610f7648010b134901021449620f76490108134a0109144a620f764a0104124b0103134b620f754b010b124c010b134c620f754c0103114d0104124d620f744d0106114e010b124e600f724e010e734e0104104f0102114f600f714f010b724f01031050010711505d0f6e50010e6f500108705001041051010a11515b0f6c51010c6d5101086e5101010f5201011052010d1152580f6952010c6a5201086b5201040f5301021053010e1153550f6653010d67530107685301020f5401041054540f6454010b65540104665401010f5501041055520f" ..
"6255010b635501040f5601041056500f6056010e615601040f57010410574f0f5f57010e605701030f58010410584e0f5e58010e5f5801030f59010610594e0f5e5901060f5a0108105a4d0f5d5a010b0f5b010c105b4d0f5d5b01060e5c01090f5c4e0f5d5c01040d5d01060e5d4e0f5c5d010e5d5d01010c5e01060d5e4f0f5c5e010e5d5e01010b5f01060c5f500f5c5f010e5d5f01020a6001060b60520f5d600105096101020a61530f5d61010b096201090a62540f5e6201090963010d0a63550f5f630109086401010964010e0a64560f6064010b616401010965010c0a65570f6165010d62650103096601080a66580f6266010e63660103096701020a675a0f646701030a6801070b683d0f4868010d4968010b4a68010c4b68010e4c68180f6468010d0b69010a0c693b0f476901074b6901024c6901094d69180f656901050c6a010a0d6a390f466a01084d6a01034e6a01094f6a010e506a150f656a01080d6b01090e6b370f456b010c4f6b0102506b010b516b140f656b01050e6c01060f6c010d106c340f446c010e456c0102516c0106526c010e536c110f646c010b0f6d0101106d0108116d010e126d310f436d010e446d0104526d0101536d0107546d010c556d0e0f636d010a116e0102126e0108136e010c146e2e0f426e010c436e0103556e0106566e010c576e0a0f" ..
"616e010c626e0104146f0102156f0106166f0107176f010a186f010b196f010d1a6f0a0e246f010d256f040b296f010a2a6f0608306f040b346f010c356f0a0e3f6f010b406f0107416f0103576f0104586f0108596f010b5a6f010d5b6f030e5e6f010b5f6f0109606f010419700c01357005013a7001023b7004015a700401"},
 cog = {w=64,h=64,data=
"190101011a0101061b010a0725010106260101011902010b1a020c0f2602010b180301031903040f1d03060e2303040f270301031804010419040e0f27040104180501041905030f1c05010d1d0506082305010d2405030f270501040d0601010e0601080f06010b10060105180601041906030f1c06010b2306010b2406030f270601042f0601053006010b31060108320601010c0701010d07010c0e07030f11070106180701031907030f1c07010b2307010b2407030f270701032e0701062f07030f3207010c330701010b0801010c08010c0d08050f1208010616080101170801051808010a1908030f1c08010b2308010b2408030f2708010a28080105290801012d0801062e08050f3308010c340801010a0901010b09010c0c09070f13090109150901041609010d1709050f1c09010c2309010c2409050f2909010d2a0901042c0901092d09070f3409010c35090101090a01010a0a010c0b0a090f140a010d150a070f1c0a0107230a0107240a070f2b0a010d2c0a090f350a010c360a0101080b0101090b010c0a0b040f0e0b010c0f0b0104100b010d110b090f1a0b010d1b0b0107240b0107250b010d260b090f2f0b010d300b0104310b010c320b040f360b010c370b0101070c0101080c010c090c040f0d0c010c0e0c0101100c0101110c010c120c050f170c010d180c0109" ..
"190c01051a0c0101250c0101260c0105270c0109280c010d290c050f2e0c010c2f0c0101310c0101320c010c330c040f370c010c380c0101060d0101070d010c080d040f0c0d010c0d0d0101110d0101120d010b130d020f150d010b160d0105170d0101280d0101290d01052a0d010b2b0d020f2d0d010b2e0d0101320d0101330d010c340d040f380d010c390d0101060e0108070e040f0b0e010c0c0e0101130e02032b0e0203330e0101340e010c350e040f390e0108060f010b070f040f0b0f0102340f0102350f040f390f010b061001070710040f0b10010a3410010a3510040f39100107071101090811040f0c110109331101093411040f38110109081201090912040f0d120109321201093312040f37120109081301010913010c0a13040f0e130103311301033213040f3613010c37130101091401030a14040f0e140102311401023214040f36140103091501090a15030f0d1501091f150301321501093315030f36150109081601020916030f0c16010e0d1601021c1601051d1601091e16010d1f16020e2116010d2216010a2316010624160101321601023316010e3416020f3616010e37160102081701080917030f0c17010b1a1701041b17010c1c17080f2417010e251701063317010b3417030f37170108031805010818010d0918030f0c180108191801071a180c0f" ..
"2618010a27180101331801083418030f3718010d38180501011901010219010b0319050e0819040f0c190103181901081919060f1f19020e2119060f2719010b331901033419040f3819050e3d19010b3e190101011a0108021a090f0b1a010d171a0104181a050f1d1a01091e1a01041f1a0201211a0103221a0107231a010e241a040f281a0107341a010d351a090f3e1a0108011b010b021b090f0b1b0107161b0101171b010d181b030f1b1b010e1c1b0103231b0102241b010c251b040f291b0102341b0107351b090f3e1b010b011c010b021c030f051c040e091c010d0a1c0107161c0104171c040f1b1c0103241c0101251c010d261c030f291c0108351c0107361c010d371c040e3b1c030f3e1c010b011d010b021d030f051d0105061d0401161d0109171d030f1a1d0109251d0105261d030f291d010d361d04013a1d01053b1d030f3e1d010b011e010b021e030f051e0104151e0101161e010d171e030f1a1e0104251e0101261e010e271e030f2a1e01023a1e01043b1e030f3e1e010b011f010b021f030f051f0104151f0101161f010e171f020f191f010e1a1f0101261f010b271f030f2a1f01043a1f01043b1f030f3e1f010b0120010b0220030f05200104152001011620010e1720020f1920010e1a2001012620010b2720030f2a2001043a2001043b20030f3e20010b" ..
"0121010b0221030f05210104152101011621010d1721030f1a2101032621010d2721030f2a2101033a2101043b21030f3e21010b0122010b0222030f05220105062204011622010a1722030f1a220107252201042622030f2922010d2a220101362204013a2201053b22030f3e22010b0123010b0223030f0523040e0923010d0a230107162301061723030f1a23010e1b2301012523010b2623030f2923010a352301073623010d3723040e3b23030f3e23010b0124010b0224090f0b240107162401011724010e1824030f1b24010c1c240101242401092524040f29240104342401073524090f3e24010b012501080225090f0b25010d172501061825040f1c25010d1d2501061e25010121250101222501042325010b2425040f2825010a3425010d3525090f3e250108012601010226010b0326050e0826040f0c2601031826010a1926050f1e26010e1f26020b2126010d2226050f2726010d28260101332601033426040f3826050e3d26010b3e260101032705010827010d0927030f0c270108182701011927010b1a270c0f2627010d27270103332701083427030f3727010d38270501082801080928030f0c28010b1a2801081b280a0f2528010a262801013328010b3428030f37280108082901020929030f0c29010e0d2901021b2901031c2901081d29010d1e29040f2229010d" ..
"2329010924290104322901023329010e3429020f3629010e37290102092a01090a2a030f0d2a01091e2a01021f2a0204212a0103222a0101322a0109332a030f362a0109092b01030a2b040f0e2b0102312b0102322b040f362b0103082c0101092c010c0a2c040f0e2c0103312c0103322c040f362c010c372c0101082d0109092d040f0d2d0109322d0109332d040f372d0109072e0109082e040f0c2e0109332e0109342e040f382e0109062f0107072f040f0b2f010a342f010a352f040f392f01070630010b0730040f0b300102343001023530040f3930010b063101080731040f0b31010c0c310101133102032b310203333101013431010c3531040f39310108063201010732010c0832040f0c32010c0d320101113201011232010b1332020f1532010b163201051732010128320101293201052a32010b2b32020f2d32010b2e320101323201013332010c3432040f3832010c39320101073301010833010c0933040f0d33010c0e330101103301011133010c1233050f1733010d18330109193301051a3301012533010126330105273301092833010d2933050f2e33010c2f330101313301013233010c3333040f3733010c38330101083401010934010c0a34040f0e34010c0f3401041034010d1134090f1a34010d1b340107243401072534010d2634090f2f34010d30340104" ..
"3134010c3234040f3634010c37340101093501010a35010c0b35090f1435010d1535070f1c350107233501072435070f2b35010d2c35090f3535010c363501010a3601010b36010c0c36070f13360109153601041636010d1736050f1c36010c2336010c2436050f2936010d2a3601042c3601092d36070f3436010c353601010b3701010c37010c0d37050f1237010616370101173701051837010a1937030f1c37010b2337010b2437030f2737010a28370105293701012d3701062e37050f3337010c343701010c3801010d38010c0e38030f11380106183801031938030f1c38010b2338010b2438030f273801032e3801062f38030f3238010c333801010d3901010e3901080f39010b10390105183901041939030f1c39010b2339010b2439030f273901042f3901053039010b3139010832390101183a0104193a030f1c3a010d1d3a0608233a010d243a030f273a0104183b0104193b0e0f273b0104183c0103193c040f1d3c060e233c040f273c0103193d010b1a3d0c0f263d010b193e01011a3e01061b3e0a07253e0106263e0101"},
 rabbitFallback = {w=32,h=29,data=
"0b0101050c0101060d010102110101081201010c130101030a0201030b02020f0d02010e0e0201090f0202011102010e1202020f140201070a0301030b03040f0f03010d1003010c1103040f150301080a0401010b04010d0c040a0f160401030b0501090c050a0f160501080b0601020c06010e0d06090f1606010c0c0701060d070a0f170701020d0801080e08090f170801060e0901090f09080f1709010c0f0a0105100a010d110a070f180a0109100b0101110b0108120b070f190b010a1a0b0101120c010a130c070f1a0c010d1b0c0103110d0103120d010d130d080f1b0d010e1c0d0102090e01030a0e01060b0e01090c0e030a0f0e0109100e010a110e010e120e0a0f1c0e010c070f0103080f010b090f140f1d0f0105061001060710160f1d100109051101060611170f1d11010b041201020512180f1d120109041301090513170f1c13010c1d130102031401010414010e0514140f1914010e1a14010a1b140105031501020415010e0515130f1815010819150102031601020416130f171601080317010a0417130f17170103021801090318140f171801090219010a0319150f18190109021a0102031a010d041a0d0f111a010b121a0104131a0109141a050f191a0105031b0101041b0108051b010c061b010d071b020e091b020d0b1b010c0c1b010d0d1b030e101b010a" ..
"111b0101141b0103151b0109161b020d181b0109191b0101061c04010c1c0401161c0201"},
 smallFallback = {w=18,h=16,data=
"0600010207000101090001010a0001050601010c0701010d08010106090101080a01010f0b0101090602010c0702050f0c020107060301050703010f0803010e0903030f0c03010c070401090804050f0d040102080501080905040f0d050109090601020a06010d0b06030f0e0601090f06010106070302090701030a07010d0b07040f0f07010b10070101040801060508010c0608010e0708090f100801070309010a04090c0f1009010b020a0106030a0d0f100a0107020b010b030b0a0f0d0b010e0e0b01080f0b0103020c010d030c0a0f0d0c0103010d0109020d0b0f0d0d0104010e0106020e070f090e010e0a0e01080b0e010d0c0e020f0e0e0103020f0103030f0307060f0106070f0207090f01030b0f01010c0f02060e0f0101"},
 cogFallback = {w=15,h=15,data=
"050001010600010a0700010b0800010a090001010301010704010101050101040601010e070101050801010e090101040a0101010b0101070202010a0302010d0402010c0502010d06020108080201080902010d0a02010c0b02010d0c02010a010301070203010d0403010405030102090301020a0301040c03010d0d030107010401010204010c030401040b0401040c04010c0d04010100050101010501040205010d0305010205050101060501090705010c0805010a090501010b0501020c05010d0d0501040e0501010006010a0106010d02060108050601090606010b070601030806020a0c0601080d06010d0e06010a0007010c010701040507010d06070102080701010907010d0d0701040e07010c0008010a0108010d020801080508020a07080102080801090908010a0c0801080d08010d0e08010a00090101010901040209010d03090102050901010609010a0709010c0809010a090901010b0901020c09010d0d0901040e090101010a0101020a010c030a01040b0a01040c0a010c0d0a0101010b0107020b010d040b0104050b0102090b01020a0b01040c0b010d0d0b0107020c010a030c010d040c010c050c010d060c0108080c0108090c010d0a0c010c0b0c010d0c0c010a030d0107040d0101050d0104060d010e070d0105080d010e090d01040a0d01010b0d0107" ..
"050e0101060e010a070e010b080e010a090e0101"},
}
local smoothCache = {}
local function eachRun(mask, callback)
 for i=1,#mask.data,8 do
  local x=tonumber(mask.data:sub(i,i+1),16)
  local y=tonumber(mask.data:sub(i+2,i+3),16)
  local w=tonumber(mask.data:sub(i+4,i+5),16)
  local a=tonumber(mask.data:sub(i+6,i+7),16)
  callback(x,y,w,a)
 end
end
local function smoothIcon(parent, name, position, size, color, useAccent, small)
 local holder=frame(parent,name=="cog" and "Cog" or "Icon",position,size)
 local mask=smoothMasks[name]
 local image=smoothCache[name]
 if image==nil then
  local ok, result=pcall(function()
   local editable=game:GetService("AssetService"):CreateEditableImage({Size=Vector2.new(mask.w,mask.h)})
   if not editable then return false end
   local pixels=buffer.create(mask.w*mask.h*4)
   eachRun(mask,function(x,y,w,a)
    for n=x,x+w-1 do
     local offset=(y*mask.w+n)*4
     buffer.writeu32(pixels,offset,0xFFFFFF+math.round(a*17)*0x1000000)
    end
   end)
   editable:WritePixelsBuffer(Vector2.zero,Vector2.new(mask.w,mask.h),pixels)
   return editable
  end)
  image=ok and result or false
  smoothCache[name]=image
 end
 if image then
  local ok=pcall(function()
   local label=create("ImageLabel",holder,"InkImage",{Size=full,BackgroundTransparency=1,ImageColor3=color,ScaleType=Enum.ScaleType.Fit})
   label.ImageContent=Content.fromObject(image)
   if useAccent then label:SetAttribute("AccentImage",true) end
  end)
  if ok then return holder end
  holder:ClearAllChildren()
 end
 -- Compatibility path when EditableImage is unavailable or disabled.
 local fallback=smoothMasks[name=="cog" and "cogFallback" or (small and "smallFallback" or "rabbitFallback")]
 eachRun(fallback,function(x,y,w,a)
  local part=frame(holder,"Ink",U(x/fallback.w,0,y/fallback.h,0),U(w/fallback.w,0,1/fallback.h,0),color)
  part.BackgroundTransparency=1-a/15
  if useAccent then accent(part) end
 end)
 return holder
end

local function icon(parent, name, position, size, color, useAccent)
	if name == "rabbit" or name == "rabbit_small" then
		return smoothIcon(parent,"rabbit",position,size,color,useAccent,name == "rabbit_small")
	end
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
	control.TextYAlignment = Enum.TextYAlignment.Center
	control.Text = ({MouseButton1="m1", MouseButton2="m2", MouseButton3="m3", Insert="ins", None="none"})[value] or value:lower()
	return control
end

-- Restore the stock settings icon and center its image in the control.
local function originalGear(parent)
 local old=parent:FindFirstChild("Cog")
 if old then old:Destroy() end
 return create("ImageLabel",parent,"Cog",{
  AnchorPoint=Vector2.new(.5,.5), Position=U(.5,0,.5,0), Size=px(14,14),
  BackgroundTransparency=1, Image="rbxasset://textures/ui/Settings/MenuBarIcons/GameSettingsTab.png",
  ImageColor3=gray(116), ScaleType=Enum.ScaleType.Fit,
 })
end

local function row(parent, state, prefix, spec, y)
	local key = prefix.."_"..slug(spec.name)
	local entry = frame(parent, slug(spec.name), px(0, y), U(1, 0, 0, rowHeight))
	local initial = valueObject(state, key, "BoolValue", spec.on == true).Value
	local lane = 26
	if spec.gear then
		local gear = role(button(entry, "Gear", U(1, -2, .5, 0), px(16, 16)), "gear", key)
		gear.AnchorPoint = Vector2.new(1,.5)
		gear:SetAttribute("Panel", spec.gear)
		field(gear)
		originalGear(gear)
	end
	if spec.bind then
		local binding = valueObject(state, key.."_bind", "StringValue", spec.bind)
		lane = lane + 61
		local control=bindField(entry, binding.Name, binding.Value, U(1, -26, .5, 0), px(61, 16))
		control.AnchorPoint=Vector2.new(1,.5)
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
	local hit = role(button(lane, "Slider", px(0, 17), U(1, 0, 0, 15)), "slider", key)
	hit:SetAttribute("Min", low)
	hit:SetAttribute("Max", high)
	local bar = frame(hit, "Rail", U(0, 0, .5, -1), U(1, 0, 0, 2), theme.edge)
	local fraction = (initial - low)/(high - low)
	accent(frame(bar, "Fill", origin, U(fraction, 0, 1, 0), theme.accent))
	local valueLabel = text(lane, "Value", string.format("%.2f", value.Value), px(0, 31), U(1, 0, 0, 19), theme.normal, 12)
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
			option("spect list", {gear="basic"}), option("practice", {gear="basic"}),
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
			-- This view is not opened in the supplied captures. Keep an editable matching section.
			column(sub, state, "Left", 1, {group("local", prefix, {})})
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
	local drag = role(button(window, "TitleBar", px(5,3), U(.35,-11,0,44)), "drag")
	icon(drag, "rabbit", px(20,6), px(32,29), theme.accent, true)
	local brand = text(drag, "Brand", "strafe.one", px(59,0), U(1,-60,1,0), theme.accent, 17)
	brand.FontFace = bold
	brand:SetAttribute("AccentText", true)
	local tabs = frame(window, "Tabs", U(.35,-9,0,4), U(.65,1,0,40))
	for index, name in ipairs(tabNames) do
		local item = role(button(tabs, name, U((index-1)/5,0,0,0),U(1/5,0,1,0)), "tab", name)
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

-- Standalone client-side mounting (Potassium / executor)
local inputService = game:GetService("UserInputService")
local players = game:GetService("Players")
local localPlayer = players.LocalPlayer

assert(localPlayer, "StrafeOneUI: LocalPlayer is unavailable")

local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
    or localPlayer:WaitForChild("PlayerGui", 10)

assert(playerGui, "StrafeOneUI: PlayerGui is unavailable")

local screen = playerGui:FindFirstChild("StrafeOneUI")
if screen and not screen:IsA("ScreenGui") then
    screen:Destroy()
    screen = nil
end

if not screen then
    screen = create("ScreenGui", playerGui, "StrafeOneUI")
end

if screen:GetAttribute("Mounted") then
    return
end

screen:SetAttribute("Mounted", true)
screen.ResetOnSpawn = false
screen.DisplayOrder = 30
screen.IgnoreGuiInset = true
pcall(function()
    screen.ScreenInsets = Enum.ScreenInsets.None
end)
screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

if not screen:FindFirstChild("Desktop") then
    buildLayout(screen)
end

local state = screen.State
local stage, surface = screen.Desktop, screen.Desktop.Canvas
local window, badge = surface.Window, surface.Watermark
-- A controller pasted into the earlier editable model upgrades its existing UI.
if not badge:FindFirstChild("ping") then
	badge:Destroy()
	badge = buildWatermark(surface, state)
	local oldLogo = window.TitleBar:FindFirstChild("Icon")
	if oldLogo then oldLogo:Destroy() end
	icon(window.TitleBar, "rabbit", px(20,6), px(32,29), theme.accent, true)
end
-- Upgrade the editable model as well as a newly built layout.
window.TitleBar.Size=U(.35,-11,0,44)
-- A dedicated transparent drag strip sits above all tab buttons.
-- The uppermost 3 pixels remain reserved for edge resizing.
window.Tabs.Position=U(.35,-9,0,14)
window.Tabs.Size=U(.65,1,0,30)
local topDrag=role(button(window,"TopDrag",U(.35,-9,0,3),U(.65,-3,0,11)),"drag")
topDrag.ZIndex=4
for index,name in ipairs(tabNames) do
 local tab=window.Tabs[name]
 tab.Position=U((index-1)/5,0,0,0)
 tab.Size=U(1/5,0,1,0)
end
for _,pair in ipairs({{window.TitleBar,"rabbit",px(21,7),px(30,27)}, {badge,"rabbit_small",px(10,6),px(18,16)}}) do
 local old=pair[1]:FindFirstChild("Icon")
 if old then old:Destroy() end
 icon(pair[1],pair[2],pair[3],pair[4],theme.accent,true)
end
local rabbitLogo=window.TitleBar.Icon
-- Fixed right-hand slots, even on rows without a gear.
for _,object in ipairs(window:GetDescendants()) do
 local roleName=object:GetAttribute("Role")
 if roleName=="binding" then
  object.Size=px(61,16)
  object.AnchorPoint=Vector2.new(1,.5)
  object.Position=U(1,-26,.5,0)
  object.TextXAlignment=Enum.TextXAlignment.Center
  object.TextYAlignment=Enum.TextYAlignment.Center
 elseif roleName=="gear" then
  object.Size=px(16,16)
  object.AnchorPoint=Vector2.new(1,.5)
  object.Position=U(1,-2,.5,0)
  originalGear(object)
 end
end
-- Eight independent edge/corner resize handles; only the original grip is visible.
local grip=window.Resize
 grip:SetAttribute("ResizeX",1)
 grip:SetAttribute("ResizeY",1)
 grip.ZIndex=5
local edges={
 {"ResizeLeft",-1,0,px(0,12),U(0,6,1,-24)},
 {"ResizeRight",1,0,U(1,-6,0,12),U(0,6,1,-24)},
 {"ResizeTop",0,-1,px(12,0),U(1,-24,0,3)},
 {"ResizeBottom",0,1,U(0,12,1,-6),U(1,-24,0,6)},
 {"ResizeTopLeft",-1,-1,origin,px(12,12)},
 {"ResizeTopRight",1,-1,U(1,-12,0,0),px(12,12)},
 {"ResizeBottomLeft",-1,1,U(0,0,1,-12),px(12,12)},
}
for _,edge in ipairs(edges) do
 local handle=role(button(window,edge[1],edge[4],edge[5]),"resize")
 handle.ZIndex=5
 handle:SetAttribute("ResizeX",edge[2])
 handle:SetAttribute("ResizeY",edge[3])
end
local pages = window.Pages
local currentTab = "misc"
local currentSubtab = {visual="enemy", skins="weapons"}
local popup, dropdown, popupAnchor, dropdownAnchor
local waitingBind, bindingShield, gesture
local activeAccent = theme.accent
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

local function updateClock()
 local segment=badge:FindFirstChild("time")
 if not segment then return end
 local label=segment:FindFirstChild("Value")
 if not label then return end
 local ok, value=pcall(function()
  local t=DateTime.now():ToLocalTime()
  return string.format("%02d:%02d",t.Hour,t.Minute)
 end)
 if not ok then ok,value=pcall(os.date,"%H:%M") end
 if ok and type(value)=="string" then label.Text=value end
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
	if badge.Visible and state.watermark_time.Value then updateClock() end
	surface.Reopen.Visible = not window.Visible and not badge.Visible
end

local function toggleMenu()
	closePopup()
	cancelBinding()
	window.Visible = not window.Visible
	updateBadge()
end

local function setColors()
	activeAccent = state.misc_custom_menu_accent.Value and state.misc_custom_menu_accent_color_1.Value or theme.accent
	for _, object in ipairs(surface:GetDescendants()) do
		if object:GetAttribute("Accent") then object.BackgroundColor3 = activeAccent end
		if object:GetAttribute("AccentText") then object.TextColor3 = activeAccent end
		if object:GetAttribute("AccentImage") then object.ImageColor3 = activeAccent end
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

local function fitViewport(center)
	local available = stage.AbsoluteSize
	if available.X < 16 or available.Y < 16 then return end
	local old = canvasPoint(window.AbsolutePosition)
	local scale = math.min(1, math.max(.1,(available.X-10)/windowWidth), math.max(.1,(available.Y-10)/minimumHeight))
	surface.Size = px(math.round(available.X/scale), math.round(available.Y/scale))
	surface.Scale.Scale = scale
	local limit = bounds()
	local w = math.min(window.Size.X.Offset, limit.X-4)
	local h = math.min(window.Size.Y.Offset, limit.Y-4)
	window.Size = px(w,h)
	if center then window.Position = px(math.round((limit.X-w)/2),math.round((limit.Y-h)/2))
	else window.Position = clampOrigin(old.X,old.Y,w,h) end
	closePopup()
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
		if object:GetAttribute("Accent") then object.BackgroundColor3 = activeAccent end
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
	elseif kind == "indicator" then
		choice("style",{"text","slide"},"text")
		range("offset",0,100,50)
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

openColor = function(owner)
	if popupAnchor == owner then closePopup(); return end
	local stored = state[owner:GetAttribute("Key")]
	local h,s,v = stored.Value:ToHSV()
	local target = newPopup(owner,213,166)
	local sv = frame(target,"SaturationValue",px(9,9),px(168,110),Color3.fromHSV(h,1,1))
	local wash = frame(sv,"White",origin,full,white)
	create("UIGradient",wash,"Gradient",{Transparency=NumberSequence.new(0,1)})
	local shade = frame(sv,"Black",origin,full,gray(0))
	create("UIGradient",shade,"Gradient",{Rotation=90,Transparency=NumberSequence.new(1,0)})
	local marker = frame(sv,"Marker",origin,px(6,6))
	marker.AnchorPoint = Vector2.new(.5,.5)
	rounded(marker,3)
	border(marker,white)
	local svHit = button(sv,"Pick",origin,full)
	local hue = frame(target,"Hue",px(185,9),px(18,110),white)
	local spectrum = {}
	for n=0,6 do spectrum[#spectrum+1] = ColorSequenceKeypoint.new(n/6,Color3.fromHSV(n/6,1,1)) end
	create("UIGradient",hue,"Spectrum",{Rotation=90,Color=ColorSequence.new(spectrum)})
	local hueMarker = frame(hue,"Marker",origin,U(1,0,0,2),white)
	local hueHit = button(hue,"Pick",origin,full)
	local hex = inputField(target,"Hex",px(9,130),px(121,24))
	local sample = frame(target,"Sample",px(139,130),px(64,24),stored.Value)
	rounded(sample,3)
	local function draw()
		sv.BackgroundColor3 = Color3.fromHSV(h,1,1)
		marker.Position = U(s,0,1-v,0)
		hueMarker.Position = U(0,0,h,-1)
		local result = Color3.fromHSV(h,s,v)
		sample.BackgroundColor3 = result
		hex.Text = "#"..result:ToHex():upper()
		stored.Value = result
	end
	local function track(control, callback)
		control.InputBegan:Connect(function(input)
			if not pointerInput(input) then return end
			local function move(pos)
				if not target.Parent then return end
				local offset = Vector2.new(pos.X,pos.Y) - control.AbsolutePosition
				callback(math.clamp(offset.X/math.max(1,control.AbsoluteSize.X),0,1),
					math.clamp(offset.Y/math.max(1,control.AbsoluteSize.Y),0,1))
				draw()
			end
			startGesture(input,move)
			move(input.Position)
		end)
	end
	track(svHit,function(x,y) s=x; v=1-y end)
	track(hueHit,function(_,y) h=y end)
	hex.FocusLost:Connect(function()
		local value = hex.Text:match("^#?(%x%x%x%x%x%x)$")
		if value then h,s,v = Color3.fromHex(value):ToHSV() end
		draw()
	end)
	draw()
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

local function snapshot()
	local values = {}
	for _, item in ipairs(state:GetChildren()) do
		if item:IsA("ValueBase") then values[item.Name] = item.Value end
	end
	return values
end

local function profileAction(action)
	local manager = pages.settings.Manager
	local name = manager.ProfileName.Text:match("^%s*(.-)%s*$")
	if name == "" then return end
	local index = table.find(selectedProfiles,name)
	if action == "save" then
		if not index then table.insert(selectedProfiles,name) end
		profileData[name] = snapshot()
	elseif action == "load" and profileData[name] then
		closePopup()
		for key,value in pairs(profileData[name]) do
			local item = state:FindFirstChild(key)
			if item then item.Value = value end
		end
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

local function beginWindowGesture(input, resizeX, resizeY)
 if gesture or waitingBind or not pointerInput(input) then return end
 closePopup()
 cancelBinding()
 local first=canvasPoint(input.Position)
 local top=canvasPoint(window.AbsolutePosition)
 local w,h=window.Size.X.Offset,window.Size.Y.Offset
 local left,upper,right,bottom=top.X,top.Y,top.X+w,top.Y+h
 startGesture(input,function(pos)
  local d=canvasPoint(pos)-first
  if resizeX==0 and resizeY==0 then
   window.Position=clampOrigin(left+d.X,upper+d.Y,w,h)
   return
  end
  local limit=bounds()
  local l,t,r,b=left,upper,right,bottom
  if resizeX<0 then l=math.clamp(left+d.X,0,math.max(0,right-minimumWidth))
  elseif resizeX>0 then r=math.clamp(right+d.X,math.min(left+minimumWidth,limit.X),limit.X) end
  if resizeY<0 then t=math.clamp(upper+d.Y,0,math.max(0,bottom-minimumHeight))
  elseif resizeY>0 then b=math.clamp(bottom+d.Y,math.min(upper+minimumHeight,limit.Y),limit.Y) end
  window.Position=px(l,t)
  window.Size=px(r-l,b-t)
 end)
end
local function tryWindowGesture(input)
 if gesture or not window.Visible or waitingBind or not isInside(window,input.Position) then return end
 local ok, hits=pcall(function()
  return playerGui:GetGuiObjectsAtPosition(input.Position.X,input.Position.Y)
 end)
 if not ok then return end
 for _, hit in ipairs(hits) do
  if hit==window or hit:IsDescendantOf(window) then
   local node=hit
   while node and node~=window do
    local kind=node:GetAttribute("Role")
    if kind=="resize" then
     beginWindowGesture(input,node:GetAttribute("ResizeX") or 1,node:GetAttribute("ResizeY") or 1)
     return
    end
    if kind=="drag" then beginWindowGesture(input,0,0); return end
    if node:IsA("GuiButton") or node:IsA("TextBox") or kind then return end
    if input.UserInputType==Enum.UserInputType.Touch and node:IsA("ScrollingFrame") then return end
    node=node.Parent
   end
   beginWindowGesture(input,0,0)
   return
  elseif hit:IsDescendantOf(surface) then
   -- Overlay/popover above the window must keep its own input.
   return
  end
 end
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
		-- Direct edge/title fallback; global hit-testing handles the free surface.
		control.InputBegan:Connect(function(input)
			if (popup and isInside(popup,input.Position)) or (dropdown and isInside(dropdown,input.Position)) then return end
			if kind=="resize" then
				beginWindowGesture(input,control:GetAttribute("ResizeX") or 1,control:GetAttribute("ResizeY") or 1)
			else beginWindowGesture(input,0,0) end
		end)
	elseif kind == "menu" then
		control.Activated:Connect(toggleMenu)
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
state.misc_watermark.Changed:Connect(updateBadge)
for _, part in ipairs(watermarkParts) do state["watermark_"..part.name].Changed:Connect(updateBadge) end
stage:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() gesture=nil; fitViewport(false) end)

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

	end
	local function restart()
		frames, elapsed = 0, 0
		if badge.Visible then refresh() end
	end
	restart()
	badge:GetPropertyChangedSignal("Visible"):Connect(restart)
	listen(game:GetService("RunService").PreRender, function(deltaTime)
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
		local overOverlay=(popup and isInside(popup,p)) or (dropdown and isInside(dropdown,p))
		if popup and not isInside(popup,p) and not isInside(dropdown,p) and not isInside(popupAnchor,p) then closePopup() end
		if not overOverlay then tryWindowGesture(input) end
	end
	if inputService:GetFocusedTextBox() then return end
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
	if gesture and (input == gesture.input or (not gesture.touch and input.UserInputType==Enum.UserInputType.MouseButton1)) then
		gesture = nil
	end
end)
listen(inputService.WindowFocusReleased,function() gesture=nil; cancelBinding() end)
screen.Destroying:Once(function()
	for _, link in ipairs(globalLinks) do link:Disconnect() end
end)

setTab("misc")
setColors()
updateBadge()
startWatermarkReadings()
-- Clock and logo animation are independent of FPS/ping and menu key handling.
local clockElapsed, animationElapsed = 0,0
listen(game:GetService("RunService").Heartbeat,function(dt)
 clockElapsed=clockElapsed+dt
 if clockElapsed>=1 then
  clockElapsed=clockElapsed%1
  if badge.Visible and state.watermark_time.Value then updateClock() end
 end
end)
-- Render-synchronous animation. Fractional scale avoids integer offset truncation.
listen(game:GetService("RunService").RenderStepped,function(dt)
 if not window.Visible then return end
 animationElapsed=(animationElapsed+dt)%3.2
 local y=7+3*math.sin(animationElapsed*2*math.pi/3.2)
 rabbitLogo.Position=U(0,21,y/44,0)
end)
updateInventory()
updateProfiles()
for _, name in ipairs(selectedProfiles) do profileData[name] = snapshot() end
fitViewport(true)
task.defer(function() if screen.Parent then fitViewport(true) end end)
