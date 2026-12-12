-- Standalone entry point; execute as a complete chunk in the Roblox client.
print("[StrafeOneUI] visual-r6 | starting")
local function startStrafeOne()
-- strafe.one | standalone client GUI (executor-compatible)
-- Insert opens the menu. Profiles and controls belong to the local player's UI.
local sessionStarted = os.clock()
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
local tabNames = {"aimbot", "visual", "misc", "settings"}
local windowWidth, windowHeight = 660, 548
local rowHeight, headingHeight = 28, 23
local defaultValues = {}
local practiceActions = {"Checkpoint","Teleport","Clear","Noclip"}
local watermarkParts = {
	{name="build", initial="stable", width=50},
	{name="fps", initial="-- fps", width=66},
	{name="ping", initial="-- ms", width=65},
	{name="time", label="session time", initial="00:00:00", width=80},
}

local function create(class, parent, name, properties)
	local object = Instance.new(class)
	object.Name = name
	for property, value in pairs(properties or {}) do
		if property == "FontFace" then
			local ok = pcall(function() object.FontFace = value end)
			if not ok then object.Font = Enum.Font.Gotham end
		else
			object[property] = value
		end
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

-- Each embedded row contains supersampled coverage from '.' to 'Z'.
local iconMasks = {
	["rabbit"] = {
		"................................................................",
		"....................0221/......../331/..........................",
		".................../7GG?61/...../4FJ?50.........................",
		"...................0<RVTM@50....1=SWTI91/.......................",
		"...................0:TYYXTH:2/..2CVYYWO>2/......................",
		".................../6QYZZYWO@4//2EWZZZXR@3/.....................",
		"....................3JXZZZZXSG702DVZZZZYR@2/....................",
		"....................1BVZZZZZYUK:4AVZZZZZXQ=1....................",
		"..................../9RYZZZZZYWM=@UZZZZZZXN9/...................",
		".....................3HWZZZZZZYWOFVZZZZZZZVH5/..................",
		".....................0=SYZZZZZZZXUYZZZZZZZYTA2..................",
		"...................../4IWZZZZZZZZYZZZZZZZZZYO9/.................",
		"......................0;PYZZZZZZZZZZZZZZZZZZVG3.................",
		".......................2ASYZZZZZZZZZZZZZZZZZYR;0................",
		"......................./4GUYZZZZZZZZZZZZZZZZZWF2................",
		"......................../7KWYZZZZZZZZZZZZZZZZYP6/...............",
		".........................0:MWYZZZZZZZZZZZZZZZZT?1...............",
		"..........................1:MWYZZZZZZZZZZZZZZZWH3...............",
		"...........................1:LVYZZZZZZZZZZZZZZYO5/..............",
		"............................08HUYZZZZZZZZZZZZZYT=1..............",
		".............................05ESXZZZZZZZZZZZZZWK7/.............",
		"............................../3>NVYZZZZZZZZZZZYVG60............",
		".............................../18GTYZZZZZZZZZZZYUI81/..........",
		".................................05ARYZZZZZZZZZZZYVM=3/.........",
		"................................../3@TYZZZZZZZZZZZYXRC5/........",
		".................................../6NXZZZZZZZZZZZZZYTG70.......",
		"................................../1:QYZZZZZZZZZZZZZZYVJ90......",
		"................../0122333322222225<LWZZZZZZZZZZZZZZZZYVL90.....",
		".............../136<BEGHIIHGFDDDEGNSXYZZZZZZZZZZZZZZZZZYWK90....",
		"............./16?IQTVVWWWWWWWVVVVWXYZZZZZZZZZZZZZZZZZZZZYVJ6/...",
		"............04?MTWYYZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZYUD2...",
		"........../19HSXYZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZYP9/..",
		"........./1;MVYZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZVC2..",
		".........1;NWZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZXL4..",
		"........0:NWZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZYQ5/.",
		"......./6JWYZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZYQ5/.",
		".......3DUYZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZWK3..",
		"......0;RYZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZYS?1..",
		"......3HWZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZYXSE4/..",
		"...../9RYZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZYYWVSL@4/...",
		".....1BVZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZYWTOIB;51/....",
		".....3JXZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZYWQF;5310/......",
		"..../5PYZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZYUI:30/..........",
		"..../7SYZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZYUE60.............",
		"....1>UZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZXL7/..............",
		".../6LXZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZVB2...............",
		"...2CUYZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZU=0...............",
		"../5NXZZZZZZZZZZZZZZZZZZZZZZZZZZZYXYZZZZZZZZZZU>1...............",
		"..0;TZZZZZZZZZZZZZZZZZZZZZZZZZZZYUQVYZZZZZZZZZVF4/..............",
		"..1@UZZZZZZZZZZZZZZZZZZZZZZZZZZZZVILVYZZZZZZZZYR>2/.............",
		"..1@UZZZZZZZZZZZZZZZZZZZZZZZZZZZZXP@IUYZZZZZZZZXPA50............",
		"..0:RYZZZZZZZZZZZZZZZZZZZZZZZZZZZZVF:FSXZZZZZZZZXTI80...........",
		"...4GUYYZZZZZZZZZZZZZZZZZZZZZZZZZZXN55ANUXYZZZZZZYVI4/..........",
		".../6EQTVVWXYYYYYYYYYYYYYYYYYYYYYXVL4/17BNSVVWWXXWVN6/..........",
		"..../27<AEIMOQSSSSSSSSSSSSSSSSSSRNF:0../25;AEHJJKJG>1...........",
		"....../01234455567777777777777775420...../0123333321/...........",
		"............//////////////////////..............................",
		"................................................................"
	},
	["rabbit_small"] = {
		"........../020/.../32/..............",
		"..........08D<3/..3EC71/............",
		"..........0<QRD6//8QUM<1/...........",
		"........../7RXUI71:TYXO<1...........",
		"...........3JWYVI8:TYZXN:0..........",
		"...........1?TYYUH=SYZZWJ6/.........",
		".........../5KWZYTIUYZZYTB2.........",
		"............0;PXZYWXZZZZXO7/........",
		".............2@RYZZYZZZZZUA1........",
		"............./3BRXZZZZZZZXK4........",
		"............../3@QWYZZZZZYR90.......",
		".............../2<LUYZZZZZVG6/......",
		"................/17ESYZZZZYUG71/....",
		"..................05DVZZZZZYVL<2/...",
		"........../011111114?UYZZZZZYWP@3/..",
		"......./037<>@@?>>?EPXZZZZZZZZXR@2/.",
		"....../4=IQTUUUUUUUVYZZZZZZZZZZXQ=1.",
		".....07GSWYYZZZZZZZZZZZZZZZZZZZZXL5/",
		"....08KVYZZZZZZZZZZZZZZZZZZZZZZZYS:0",
		".../5IVYZZZZZZZZZZZZZZZZZZZZZZZZYT<0",
		"...2BTYZZZZZZZZZZZZZZZZZZZZZZZZYXO7/",
		"../7OYZZZZZZZZZZZZZZZZZZZZZZYXVTM>1.",
		"..1?UZZZZZZZZZZZZZZZZZZZZZYXSKC<51/.",
		"..2FWZZZZZZZZZZZZZZZZZZZZZWL<420/...",
		"./5LXZZZZZZZZZZZZZZYZZZZZYO91/......",
		".1@TYZZZZZZZZZZZZZYVYZZZZWH4/.......",
		"/3LXZZZZZZZZZZZZZZXOVYZZZXJ5/.......",
		"/5QYZZZZZZZZZZZZZZXMKUYZZYSA4/......",
		"/3KVYYZZZZZZZZZZZZYQ?HSXYYXSF4/.....",
		".0:IQSTUUUUUUUUUUUTN95?KRSTSM90.....",
		"..0358<>?@@@@@@@@@>81/1469::71......",
		"....//0111111111111/...///00/......."
	},
	["enemy"] = {
		"......................................................",
		"......................................................",
		"....02210/...................................01220....",
		"...09IKD=63210//......................//01235<CJJ<0...",
		"...2LWXWVTOID=:72/................../179<CHNTVWXWP5/..",
		"...3QYZZZZYXWVUSF3/.................1ARUVWXYYZZZYT8/..",
		"...2KXZZYYYZZZZYT>1/...............1:QYZZZZYYYZZYO4...",
		"...1CWZYVPSUWXYZYR@2/.............1<OXZYXWVTPSYZXH2...",
		"...0<VZYQ75:BJTYZYS@2............1<QXZYUKC<67KXZWB1...",
		".../7TZZT6/013=QXZYR=1/.........1:OXZYTB410/4OYZV<0...",
		"....4QYZV<0...1<PXZYR@2........1<OXZYS@2/../6TZZT7/...",
		"....2JXZWC1....1<RYZYS>1......0:QXZYT@2/...0=VZYP4....",
		"....1BWZXK3.....1=QXZYP:1....07MXZYTA2/....2EWZXH2....",
		"....0<VZYS;0.....1<QYZXO<1..09LWYYS@2/....08OYZWB1....",
		"..../8TYZXO90.....1?SYZXQ<1/5MWYYUC2/....06LWZYU>0....",
		".....3IVYZXO;1/.../2ATYZXO:14JVYUF4/....08KWYYWM5/....",
		"...../4CTYZYR>1..../2@SYZXO<26HRD4/....0:OXYYVG6/.....",
		"....../2ATYZYR=1..../2@TYZXQ<13:2/....09OXZYUG4/......",
		"......./2?RYZYR=1/.../2ATYZXO:10.....0:OXZYTC4/.......",
		"......../1>RYZYR>1..../2@SYZXO<1....0;OXZYTB3/........",
		"........./1=RYZYR=2/.../2@TYZXQ<1..09OXZYTA2/.........",
		"...........1=RYZYR@2/.../2ATYZXO:107MXZYTA2/..........",
		"............1>RYZYTB2/.../2@SYZXO<13GUYTB3/...........",
		"..........0112=QXZYTA2/.../2@TYZXP904DPA3110/.........",
		".........1:EA51:OXZYTA2/.../2ATYZXL702723?E=2.........",
		"........0:QWUH51;OXZYTB3/.../2@TYYWL9003DTWS?0........",
		"........1EWZYVG41:OXZYTB3/.../2DUYYWN94BTYZXK2........",
		"........1AUYZYVG619OXZYTE4/.../4FUYZXNFTYZZVG1........",
		"......../4HVYZYVJ61;OXZYUF4/.../4DUYZXWYZZWL7/........",
		"........./4GVYZYWK71:MWYYVG4/.../3EVZZZZZWK6/.........",
		"........../4GVYZZWK617LWYYVG4/.../8QYZZYWK6/..........",
		".........../4FVYZZWJ618LWYYVF4/./4GWZZZWJ6/...........",
		"............/4HXZZYWK717KWYYVG604GVYZZXM7/............",
		"............/2@VZZZZWK607LWYYVK:GVYZZZWF4/............",
		"............1>RYZZZZZWJ618LVYZXSWYZZZZYTB2/...........",
		"...........1=RYZZZZZZYWK916HVZZYZZZZZZZYTA2/..........",
		"..........1=RYZZZZYXYZZWN805JXZZZYXXYZZZYTA2/.........",
		".........1<RYZZZZWOJVYZZWH54FWZZZWMLVYZZZYTA2/........",
		"........09OYZZZZWK75GVYZYVIEUYZZWK75GVYZZZYR=1........",
		".......0:OXZZZZWL6//4GVYZYXWYZYWK6//4HVYZZZYR=1/......",
		"......0;OXZZZZWL80../4FVYZZZZZWJ6/../5HVYZZZYR>1......",
		".....09OXZZZZWL70..../4GVYZZZWK6/..../4GWYZZZYR=1/....",
		"....1;OXZZZZXO90....../5JTVUUN8/....../6LWZZZZYR>2/...",
		"...0<QYZZZZXO;0......../3;<;<5/......../8LWZZZZYS@0...",
		"...2JXZZZZXO:0........../0000/..........07KWZZZZYO3...",
		"...2MXZZZXO90............................/6LWZZZYS3...",
		"...1GWZZXO;0..............................08LWZZXL2...",
		".../8NUUN90................................07JUVQ;0...",
		"....05==50................................../3<>60....",
		"...../00/..................................../00/.....",
		"......................................................"
	},
	["team"] = {
		"......................................................",
		".........................0220/........................",
		"....................../03;IJ>41/......................",
		".................../026ALTXXUNC720/...................",
		"................./15>GRVXZZZZYWSI@620.................",
		"............../039EPVXYZZZZZZZZYXVQG;30/..............",
		"............014=ITWYZZZZYWVVWYZZZZYXTL?620............",
		"........./14;EPUXYZZZZXVQG=;EOUXYZZZZXVQH=41/.........",
		".......026BNUWYZZZZYWTK?520014<HSWYZZZZYXUPD820.......",
		"......0:HRVXZZZZYXVQE:30/.....027COUXYZZZZYWSI:0......",
		"......4OWYZZZZXVRI?51/........../14=GQVXYZZZYWO5......",
		".....0:UYZZYXUMB720/...............025@KTXYZZZU=0.....",
		".....0:UZZYTI<41/..................../03:GRYZZV@0.....",
		".....0:UZZWD40..........................03>VZZVA0.....",
		".....0:UZZVA1............................0;UZZVA0.....",
		".....0:UZZVA0............................0:UZZVA0.....",
		".....0:UZZVA0............................0:UZZVA0.....",
		".....0:UZZVA0............................0:UZZVA0.....",
		".....0:UZZVA0............................0:UZZVA0.....",
		".....0:UZZVA0............................0:UZZVA0.....",
		".....0:UZZVA0............................0:UZZVA0.....",
		".....0:UZZVA0............................0:UZZVA0.....",
		".....0:UZZVA0............................0:UZZVA0.....",
		".....0:UZZVA0............................0:UZZVA0.....",
		".....0:UZZVB0............................0;UZZV@0.....",
		".....0:UZZXG2............................0AVZZV?0.....",
		"...../6TZZYO3............................2HXZZV;0.....",
		"......3OYZZT7/...........................4PYZZT5......",
		"......2HXZZV>0........................../7TZZXM3......",
		"......1BWZZWF1..........................0?VZZXG2......",
		"......0;VZZXM3..........................2GWZZVA0......",
		"....../6TYZZT9/......................../6QYZZT;0......",
		".......2JXZZXG2........................1BVZZXN4.......",
		"......./:RYZYT;0....................../7QYZYT?0.......",
		"........2CVZZXM6/..................../4HWZZWH3........",
		"......../4LXZZVF3/................../2AUYZYP7/........",
		".........0=TYZYUC4/................/2?RYZZVB1.........",
		"..........3HWZZYUG6/............../4CSYZZXL5/.........",
		"........../6NXZZYWM90............/6JVYZZYQ:0..........",
		"...........0;QXZZZXO:2/......../17LWYZZYR?1...........",
		"............1;MWYZZYSG92/..../16DQXZZZXP>1/...........",
		".............06HVYZZYWRE61/.04AQWYZZYWK91/............",
		"............../4FTYZZZYWP?44=MVYZZZYVI60..............",
		".............../3AQXZZZZYUOMUXZZZZXRE5/...............",
		"................/1:KUYZZZZYXYZZZYVN=2/................",
		"..................04@OVYZZZZZZYWRC50..................",
		".................../15BQVYZZYWRE71/...................",
		"...................../16CRVVSF72/.....................",
		"......................./18==92/.......................",
		"........................./00/.........................",
		"......................................................"
	},
	["world"] = {
		".........................0220/........................",
		"........................0:JK=0........................",
		"........................2MWXQ5/.......................",
		"........................4SYZU9/.......................",
		"........................4TZZT5........................",
		"........................4TZZT4........................",
		"........../0/...........4TZZU6/........../00..........",
		".........19<60..........3QYYS7/........./4<:2/........",
		"........0=QUO90.........1CSTH2........./6LTSB1........",
		"........2JXYXL70......../2<>4/......../5HWYYP3........",
		"........1GVYZWM;0......../00/......../8JVYZXM2........",
		"......../7LWZZXP7/...................3MWYZXP:0........",
		".........09NXZYU=0..../01233220/..../8TYZYR<1.........",
		"..........09OWXQ8/../26?FLOOLG@820...4NWXR=1..........",
		"...........09HI<1..07FRVWXYYXXVSH:1/.09HI<1...........",
		"............/220./1=PWYZZZZZZZZYWR@3/./220............",
		"................/2@RYZZZZYYYYZZZZYTD4/................",
		"................1ATYZZZXVSONRUXYZZYUF3/...............",
		"...............0:RYZZYUL>6334<HTYZZYT?1...............",
		"...............3KXZZYR@40/...03=PXZZYO6/..............",
		"..............0<UZZYT>2/.......1:QYZZVB1..............",
		"..............2HXZZVD2/.........1>UZZYN3..............",
		".../122210/...4QYZYP6/........../4LXZZT9/../0110110...",
		"..08DGGGF?2/.0:UZZXH2............1BWZZV@0..1<EBABD:1..",
		"./6NVXXXWTB1.0@VZZVA0............0<VZZXF2.0=RWWVWWQ:0.",
		".0>UYZZZZXL2.0AVZZV?0............/:UZZXG2.1GWZZZZYWD1.",
		"./8QWXXXXUE1.0@VZZV@0............0;UZZXG2.1@TXXXXXS=0.",
		"..1<IJHHLE5/.0;UZZWG1............0AVZZWA1./3BLNNNK?2..",
		"...0222221/...5RZZYO4/...........3JXZZU:0../1233320/..",
		"..............2KXZZVA1..........0;TZZYP4..............",
		"..............0>UZZYR:1........07NXZZWD1..............",
		"...............4MXZZXP=2/..../1:MWZZYQ7/..............",
		"...............0=TYZZYSF832236CRXZZYVB1...............",
		"................2EUYZZYWTNHHLTWYZZYWJ4/...............",
		"................/3DTYZZZZXXXXZZZZYVH6/................",
		"............/11/./3ASXZZZZZZZZZZXTF4/./11/............",
		".........../5BC80./2;KTWXYZZYXWUN?3/./5AC80...........",
		"........../6LVVN6/..03;ELQTTRMF=40/..3KUVO:0..........",
		"........./6KWZYU=0....0123443210/.../8TYZXO90.........",
		"......../5IVZZYR9/...................5PXZZWL7/........",
		"........1EVYZXP?1.........//.........0;NWZZWJ2........",
		"........2KXZYO:1/........1782/........07LXZYQ3........",
		"........0@SVR<1.........0?RSD1.........09OVTF2........",
		"......../2=B91..........3OXYS6/.........07A?3/........",
		"........./01/...........3RYZU:0........../00/.........",
		"........................3OYZU:0.......................",
		"........................3OYZU:0.......................",
		"........................4RYZU:0.......................",
		"........................3OXYR6/.......................",
		"........................0=OQA1........................",
		".........................0331/........................"
	},
	["local"] = {
		"......................................................",
		"......................................................",
		"......................................................",
		"....................../123443210......................",
		"..................../28CKPTTQLE:2/....................",
		"...................06FRWXYZZYXWTH91...................",
		"..................09MWYZZZZZZZZYWP<1..................",
		"................./9MXZZZZYXXXZZZZXP<1.................",
		"................/6MXZZZXUPHHNTXYZZXQ90................",
		"................2EVZZYVM<4223:IUYZZXK3................",
		".............../8RYZZVF50..../4BUYZZU<0...............",
		"...............1CWZZXL5/....../3GWZZXH2...............",
		"...............2KXZZU<0......../7SYZYQ3...............",
		"...............3PYZYO4..........2IXZZT6/..............",
		"...............4TZZXH2..........1BVZZU:0..............",
		"...............4TZZXH2..........0BVZZU:0..............",
		"...............3QYZXN3..........2HXZZT7/..............",
		"...............2LXZZT90......../5QYZYR4...............",
		"...............1DWZZXI4/....../2CVZZXJ2...............",
		".............../:TYZZUB3/..../2>SYZZU?0...............",
		"................2HWZZYUG721125DSYZZXM4................",
		"................/9PXZZYWRIBBHQWYZZYS=0................",
		".................1<PXZZZYXWWXYZZZYS@1.................",
		"..................1<QXZZZZZZZZZZXS@2/.................",
		"...................19KUXYZZZZYXUM<1/..................",
		"..................../3<HPTUUTQJ?40....................",
		"......................0236::7420/.....................",
		".........................////.........................",
		"......................................................",
		"................/00123333333333332100/................",
		"............./038<AEJMNNNNNNNNNNNKFA=830/.............",
		".........../04>KTVVWXXXXXXXXXXXXXXWVVTM@51/...........",
		"........../4@NUXZZZZZZZZZZZZZZZZZZZZZZXVQB60..........",
		"........./7NVYZZZZZZYYYYYYYYYYYYYYZZZZZZYVN8/.........",
		".........2GWYZZZYVUTPOOOOOOOOOOOOPTUVXZZZZWJ3.........",
		"......../8SYZZYVOA943333333333333348>MUXZZZU=0........",
		"........2FWZZXO@51/................/04>LWZZXK3........",
		"......./9RYZZS:1/..................../07PYZZU>0.......",
		".......2FWZZXH2........................1CWZZXJ2.......",
		".......3MXZZU;0......................../7SYZYR4.......",
		".......3QYZZS5..........................3MXZZT7/......",
		".......4TZZXN3..........................2HXZZU9/......",
		".......4TZZXM3..........................2GXZZU:/......",
		"....../8UZZXL2..........................1EWZZV=0......",
		"....../8TYZXL2..........................1EWZZV=0......",
		".......3NWXTB1..........................0<SXWQ7/......",
		".......09HLC4/...........................2@KJ<0.......",
		"........0221/............................/0220........",
		"......................................................",
		"......................................................",
		"......................................................"
	}
}

local function iconTexture(rows)
	local size = Vector2.new(#rows[1], #rows)
	local image = game:GetService("AssetService"):CreateEditableImage({Size=size})
	if not image then return end
	local pixels = buffer.create(size.X*size.Y*4)
	buffer.fill(pixels,0,255)
	local offset = 3
	for _, line in ipairs(rows) do
		for column = 1, #line do
			buffer.writeu8(pixels,offset,math.round((line:byte(column)-46)*255/44))
			offset = offset+4
		end
	end
	image:WritePixelsBuffer(Vector2.new(0,0),size,pixels)
	return Content.fromObject(image)
end

local function drawGradientIcon(holder,rows,color)
	-- A continuous gradient per line also works in places without editable images.
	local width, height = holder.Size.X.Offset,holder.Size.Y.Offset
	-- Area-weighted coverage works for non-integral source/destination ratios.
	local sourceH,sourceW = #rows,#rows[1]
	local sx,sy = sourceW/width,sourceH/height
	local maximum = sx*sy*44
	for rowIndex = 1,height do
		local alpha = {}
		local visible = false
		for column = 1,width do
			local sum = 0
			local x0,x1 = (column-1)*sx,column*sx
			local y0,y1 = (rowIndex-1)*sy,rowIndex*sy
			for row = math.floor(y0)+1,math.min(sourceH,math.ceil(y1)) do
				local wy = math.max(0,math.min(y1,row)-math.max(y0,row-1))
				for pixel = math.floor(x0)+1,math.min(sourceW,math.ceil(x1)) do
					local wx = math.max(0,math.min(x1,pixel)-math.max(x0,pixel-1))
					local coverage = math.clamp((rows[row]:byte(pixel) or 46)-46,0,44)
					sum = sum+coverage*wx*wy
				end
			end
			alpha[column] = math.clamp(1-sum/maximum,0,1)
			if sum > 0 then visible = true end
		end
		if visible then
			local columns = {.5}
			alpha[.5],alpha[width+.5] = alpha[1],alpha[width]
			for column, value in ipairs(alpha) do
				if value ~= (alpha[column-1] or value) or value ~= (alpha[column+1] or value) then
					table.insert(columns,column)
				end
			end
			table.insert(columns,width+.5)
			while #columns > 20 do
				local best, index = math.huge,2
				for point = 2,#columns-1 do
					local left,mid,right = columns[point-1],columns[point],columns[point+1]
					local line = alpha[left]+(alpha[right]-alpha[left])*(mid-left)/(right-left)
					local errorSize = math.abs(alpha[mid]-line)*(right-left)
					if errorSize < best then best,index = errorSize,point end
				end
				table.remove(columns,index)
			end
			local points = {}
			for index,column in ipairs(columns) do
				points[index] = NumberSequenceKeypoint.new((column-.5)/width,alpha[column])
			end
			local band = frame(holder,"Ink",px(0,rowIndex-1),px(width,1),color)
			create("UIGradient",band,"Coverage",{Transparency=NumberSequence.new(points)})
		end
	end
end

local function paintIcon(holder,color,opacity)
	for _, mark in ipairs(holder:GetChildren()) do
		if mark:IsA("ImageLabel") then
			mark.ImageColor3,mark.ImageTransparency = color,1-opacity
		elseif mark:IsA("GuiObject") then
			mark.BackgroundColor3 = color
			mark.BackgroundTransparency = 1-opacity
		end
	end
end

local textures = {}
local texturesAvailable = true
local function icon(parent,name,position,size,color,useAccent)
	local rows = iconMasks[name]
	local holder = frame(parent,"Icon",position,size)
	if useAccent then accent(holder) end
	if texturesAvailable and not textures[name] then
		local ok,texture = pcall(iconTexture,rows)
		if ok and texture then textures[name] = texture else texturesAvailable = false end
	end
	local content = textures[name]
	if content then
		local image = create("ImageLabel",holder,"Ink",{
			Position=origin,Size=full,BackgroundTransparency=1,ImageColor3=color,
		})
		if pcall(function() image.ImageContent = content end) then return holder end
		image:Destroy()
	end
	drawGradientIcon(holder,rows,color)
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
	local caption = text(control, "Caption", label, px(26, 0), U(1, -26, 1, 0), initial and theme.active or theme.muted, 15)
	caption.TextScaled = false
	caption.TextSize = 16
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
	local initial = valueObject(state, key, "BoolValue", false).Value
	local lane = 26
	if spec.gear then
		local gear = role(button(entry, "Gear", U(1, -17, .5, -8), px(16, 16)), "gear", key)
		gear:SetAttribute("Panel", spec.gear)
		field(gear)
		create("ImageLabel", gear, "Cog", {
			-- The built-in cog texture has an optical center about one pixel above its midpoint.
			AnchorPoint = Vector2.new(.5, .5), Position = U(.5, 0, .5, 1),
			Size = px(14, 14), BackgroundTransparency = 1,
			Image = "rbxasset://textures/ui/Settings/MenuBarIcons/GameSettingsTab.png",
			ImageColor3 = gray(116), ScaleType = Enum.ScaleType.Fit,
		})
	end
	if spec.bind then
		local binding = valueObject(state, key.."_bind", "StringValue", "None")
		if key ~= "misc_custom_menu_key" then valueObject(state, key.."_mode", "StringValue", "hold") end
		lane = lane + 61
		bindField(entry, binding.Name, binding.Value, U(1, -lane, .5, -8), px(61, 16))
	end
	if spec.colors then
		local swatchWidth = spec.gear == "reticle" and 20 or 30
		for index = #spec.colors, 1, -1 do
			local color = valueObject(state, key.."_color_"..index, "Color3Value", spec.colors[index])
			lane = lane + swatchWidth
			local swatch = role(button(entry, "Color"..index, U(1, -lane, .5, -7), px(swatchWidth, 15)), "color", color.Name)
			field(swatch, color.Value)
			lane = lane + 7
		end
	end
	local reserved = (spec.colors or spec.bind or spec.gear) and (lane + 4) or 0
	local toggle = checkbox(entry, key, spec.name, initial, px(10, 0), U(1, -10-reserved, 1, 0))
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
		option("bhop"), option("edge jump", {bind=true, gear="binding"}),
		option("edge bug", {bind=true, gear="binding"}), option("long jump", {bind=true, gear="binding"}),
		option("mini jump", {bind=true, gear="binding"}), option("fast ladder", {bind=true}),
		option("jump bug", {bind=true}), option("pixelsurf", {bind=true, gear="binding"}),
	})})
	column(page, state, "Right", 2, {
		group("other", "misc", {
			option("velocity indicator", {colors={white, gray(20)}, gear="indicator"}),
			option("keybind indicator", {colors={white, Color3.fromRGB(0,200,0)}, gear="indicator"}),
			option("keystrokes", {colors={white}, gear="indicator"}), option("keybind list"),
			option("spect list", {gear="spectators"}), option("practice", {gear="practice"}),
			option("pixelsurf helper", {colors={gray(190)}, gear="basic"}),
			option("watermark", { gear="watermark"}),
			option("custom menu accent", {colors={theme.accent}}), option("custom menu key", {bind=true}),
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
				group("camera",prefix,{
					option("force crosshair"),
					option("camera fov",{gear="fov"}),
					option("thirdperson",{bind=true,gear="thirdperson"}),
					option("custom scope",{colors={white,white},gear="reticle"}),
				}),
				group("viewmodel",prefix,{option("aspect ratio",{gear="aspect"})}),
			})
			local groups = {}
			for _, title in ipairs({"local player chams","weapon chams"}) do
				table.insert(groups,group(title,prefix.."_"..slug(title),{option("enable chams",{colors={white,white},gear="material"})}))
			end
			column(sub,state,"Right",2,groups)
		end
	end
end

local function buildAim(page, state)
	column(page, state, "Left", 1, {
		group("main settings", "aim", {
			option("enable aimbot", {bind=true}), option("prefer baim"),
			option("silent"), option("only visible"), option("override visible", {bind=true}),
			option("aim at chickens"), option("fov", {range={0,180,180}}), option("smoothing", {range={1,100,1}}),
		}),
		group("recoil control", "aim", {
			option("enable rcs"), option("rcs x", {range={0,1,.5}}), option("rcs y", {range={0,1,.5}}),
		}),
	})
	column(page, state, "Right", 2, {
		group("targeting", "aim", {option("hitbox", {items={"head, upper body","head","upper body","body"}})}),
		group("triggerbot", "aim", {
			option("enable triggerbot", {bind=true}), option("delay (ms)", {range={0,1000,150}}),
			option("hitchance", {range={0,100,60}}),
		}),
	})
end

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

local function buildSettings(page)
	local left = frame(page,"Manager",origin,U(.5,-5,1,0))
	local right = frame(page,"Lua",U(.5,5,0,0),U(.5,-5,1,0))
	heading(left,"config manager",0)
	heading(right,"lua engine - coming soon...",0)
	scroll(left,"Profiles",px(4,31),U(1,-8,1,-105))
	local editor = inputField(left,"ProfileName",U(0,4,1,-66),U(1,-8,0,21))
	editor.PlaceholderText = "config name"
	for index, name in ipairs({"save", "load", "delete"}) do
		role(smallButton(left,name,name,U((index-1)/3,4,1,-38),U(1/3,-8,0,22)),"profile",name)
	end
	text(left,"Status","",U(0,5,1,-15),U(1,-106,0,15),theme.normal,11)
	local reset = text(left,"reset","reset settings",U(1,-100,1,-15),px(96,15),theme.normal,11,"TextButton")
	reset.TextXAlignment = Enum.TextXAlignment.Right
	role(reset,"profile","reset")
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
		valueObject(state, "watermark_"..part.name, "BoolValue", false)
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

local function addHandles(window)
	local handles = frame(window,"Edges",origin,full)
	handles.ZIndex = 6
	role(button(handles,"MoveN",origin,U(1,0,0,10)),"drag")
	role(button(handles,"MoveW",px(0,10),U(0,13,1,-22)),"drag")
	role(button(handles,"MoveE",U(1,-13,0,10),U(0,13,1,-28)),"drag")
	role(button(handles,"MoveS",U(0,0,1,-12),U(1,-18,0,12)),"drag")
	local resize = role(button(window,"Resize",U(1,-18,1,-18),px(18,18)),"resize")
	resize.ZIndex = 7
	for index=0,8 do
		frame(resize,"Grip",px(14-index,6+index),px(index+1,1),gray(63))
	end
end

local revision = "client-ui-visual-r6"
local function buildLayout(screen)
	screen:SetAttribute("MenuRevision",revision)
	local state = create("Folder", screen, "State")
	local stage = frame(screen, "Desktop", origin, full)
	local surface = frame(stage, "Canvas", origin, full)
	create("UIScale", surface, "Scale", {Scale=1})
	local window = panel(surface, "Window", U(.5,-330,.5,-274), px(windowWidth,windowHeight))
	local drag = role(button(window,"TitleBar",px(5,3),px(185,44)),"drag")
	drag.Modal = true
	icon(drag, "rabbit", px(20,6), px(32,29), theme.accent, true)
	local brand = text(drag, "Brand", "strafe.one r6", px(59,0), U(1,-60,1,0), theme.accent, 15)
	brand.FontFace = bold
	brand:SetAttribute("AccentText", true)
	local tabs = frame(window,"Tabs",px(190,4),U(1,-205,0,40))
	local tabWidth = 1/#tabNames
	for index, name in ipairs(tabNames) do
		local item = role(button(tabs,name,U((index-1)*tabWidth,0,0,0),U(tabWidth,0,1,0)),"tab",name)
		item.Text = name
		item.TextXAlignment = Enum.TextXAlignment.Center
		item.TextColor3 = name == "misc" and theme.active or theme.muted
		underline(item, name == "misc")
	end
	local pages = frame(window, "Pages", px(15,49), U(1,-30,1,-61))
	local builders = {misc=buildMisc, visual=buildVisual, aimbot=buildAim, settings=buildSettings}
	for _, name in ipairs(tabNames) do
		local page = frame(pages, name, origin, full)
		page.Visible = name == "misc"
		builders[name](page, state)
	end
	addHandles(window)
	buildWatermark(surface, state)
	local reopen = role(smallButton(surface, "Reopen", "strafe.one", U(1,-92,0,10), px(82,28)), "menu")
	reopen.Visible = false
end

-- Mount in the local player's UI.
local players = game:GetService("Players")
local runService = game:GetService("RunService")
local renderSignal
local okRender,preRender = pcall(function() return runService.PreRender end)
renderSignal = okRender and preRender or runService.RenderStepped
assert(runService:IsClient(), "StrafeOneUI needs a Roblox client with a local player")
local localPlayer = players.LocalPlayer
local deadline = os.clock()+15
while not localPlayer and os.clock()<deadline do
	task.wait(.1)
	localPlayer = players.LocalPlayer
end
assert(localPlayer,"LocalPlayer unavailable after 15 seconds")
local inputService = game:GetService("UserInputService")
local playerGui = localPlayer:WaitForChild("PlayerGui",15)
assert(playerGui,"PlayerGui unavailable after 15 seconds")
print("[StrafeOneUI] local client ready")
local screen, previous
local retired = {}
for _, child in ipairs(playerGui:GetChildren()) do
	if child.Name == "StrafeOneUI" and child:IsA("ScreenGui") then
		-- Standalone execution does not require a LocalScript instance.
		if child:GetAttribute("MenuRevision") or (child:FindFirstChild("Desktop") and child:FindFirstChild("State")) then
			table.insert(retired,child)
			if child:FindFirstChild("SavedProfiles") then previous = child end
		end
	end
end
screen = screen or create("ScreenGui", nil, "StrafeOneUI")
screen.ResetOnSpawn = false
screen.DisplayOrder = 100
screen.IgnoreGuiInset = true
pcall(function() screen.ScreenInsets = Enum.ScreenInsets.None end)
screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
local function hasLayout(root)
	if root:GetAttribute("MenuRevision") ~= revision or not root:FindFirstChild("State") then return false end
	local desktop = root:FindFirstChild("Desktop")
	local canvas = desktop and desktop:FindFirstChild("Canvas")
	local panel = canvas and canvas:FindFirstChild("Window")
	local title = panel and panel:FindFirstChild("TitleBar")
	local watermark = canvas and canvas:FindFirstChild("Watermark")
	return title and title:FindFirstChild("Icon") and panel:FindFirstChild("Pages")
		and canvas:FindFirstChild("Scale") and canvas:FindFirstChild("Reopen")
		and watermark and watermark:FindFirstChild("ping")
end
if not hasLayout(screen) then
	for _, name in ipairs({"Desktop","State"}) do
		local old = screen:FindFirstChild(name)
		if old then old:Destroy() end
	end
	print("[StrafeOneUI] building layout")
	buildLayout(screen)
end
-- Mount the actual interface before registering controls or optional HUDs.
screen.Parent = playerGui
for _, old in ipairs(retired) do old.Enabled = false end
print("[StrafeOneUI] layout mounted; binding controls")

local state = screen.State
local stage, surface = screen.Desktop, screen.Desktop.Canvas
local window, badge = surface.Window, surface.Watermark
stage.Visible, surface.Visible, window.Visible = true, true, true
screen.Enabled = true
for _, item in ipairs(state:GetChildren()) do
	if item:IsA("BoolValue") then item.Value = false end
	if item:IsA("StringValue") and item.Name:match("_bind$") then item.Value = "None" end
	if item:IsA("ValueBase") then defaultValues[item.Name] = item.Value end
end
local pages = window.Pages
local currentTab = "misc"
local popup, dropdown, popupAnchor, dropdownAnchor
local waitingBind, bindingShield, gesture
local activeAccent = theme.accent
local accentOpacity = 1
local accentAlphaValue = valueObject(state,"misc_custom_menu_accent_color_1_alpha","NumberValue",255)
local accentFills, accentLabels = {}, {}
local profileData, selectedProfiles = {}, {}
local function noop() end
local resetBindings = noop
local bindControl, openGear, openColor, openChoices, updateProfiles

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
				paintIcon(symbol,tab.Caption.TextColor3,1)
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
	gesture = nil
	closePopup()
	cancelBinding()
	window.Visible = not window.Visible
	updateBadge()
end

local function tintAccent(object)
	if object.Name == "Icon" then
		paintIcon(object,activeAccent,accentOpacity)
		return
	end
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

local function gearFields(owner,inner)
	local key,kind = owner:GetAttribute("Key"),owner:GetAttribute("Panel")
	local y = 0
	local function check(label,id)
		local value = valueObject(state,id,"BoolValue",false)
		if inner then checkbox(inner,id,label,value.Value,px(6,y),U(1,-12,0,24)) end
		y = y+24
	end
	local function choice(label,items,initial)
		local id = key.."_"..slug(label)
		local value = valueObject(state,id,"StringValue",initial)
		value:SetAttribute("Options",table.concat(items,"|"))
		if inner then y = choiceLine(inner,state,id,label,items,initial,y) end
	end
	local function range(label,lo,hi,initial,suffix)
		local id = key.."_"..(suffix or slug(label))
		local value = valueObject(state,id,"NumberValue",initial)
		value:SetAttribute("Min",lo)
		value:SetAttribute("Max",hi)
		if inner then y = slider(inner,state,id,label,lo,hi,initial,y) end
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
		for _, part in ipairs(watermarkParts) do check(part.label or part.name,"watermark_"..part.name) end
	elseif kind == "binding" then
		if not inner then return end
		check("enabled",key)
		local binding = state[key.."_bind"]
		bindField(inner,binding.Name,binding.Value,px(5,y+3),px(80,18))
		text(inner,"Caption","keybind",px(93,y),U(1,-98,0,24),theme.normal,13)
		y = y + 24
		choice("mode",{"hold","toggle","always"},"hold")
	elseif kind == "indicator" then
		if key == "misc_velocity_indicator" then
			check("velocity takeoff",key.."_takeoff")
			check("two color velocity",key.."_two_color")
			range("run speed (0 = auto)",0,100,0)
			range("low velocity threshold",0,500,100)
			range("high velocity threshold",0,1000,200)
			range("position offset",0,540,238)
		elseif key == "misc_keybind_indicator" then
			check("fade animation",key.."_fade")
			check("slide animation",key.."_slide")
			range("position offset",0,540,150)
		else
			range("padding",16,72,32)
			range("position offset",0,540,175)
		end
	elseif kind == "practice" then
		if not inner then return end
		for _, action in ipairs(practiceActions) do
			local value = valueObject(state,key.."_"..slug(action).."_bind","StringValue","None")
			bindField(inner,value.Name,value.Value,px(5,y+2),px(68,18))
			text(inner,"Caption",action,px(85,y),U(1,-90,0,23),theme.normal,13)
			y = y + 23
		end
	elseif kind == "spectators" then
		check("only watching me",key.."_only_me")
	elseif kind == "thirdperson" then
		range("distance",50,300,150)
		check("smooth",key.."_smooth")
	elseif kind == "reticle" then
		width = 248
		range("length (0 = full)",0,800,200,"length")
		range("gap",0,120,12)
		range("thickness",1,12,5)
		check("center dot",key.."_center_dot")
		check("outline",key.."_outline")
		check("fade",key.."_fade")
		check("rgb",key.."_rgb")
		range("animation speed",.1,5,1)
	elseif kind == "fov" then
		range("fov",10,120,90)
	elseif kind == "aspect" then
		range("ratio",.5,3,4/3)
		if inner then
			local ratio = state[key.."_ratio"]
			for index,preset in ipairs({{4,3},{5,4},{16,10},{16,9}}) do
				local caption = preset[1]..":"..preset[2]
				local button = smallButton(inner,"Preset"..index,caption,U((index-1)/4,4,0,y+4),U(.25,-8,0,20))
				button.Activated:Connect(function() ratio.Value = preset[1]/preset[2] end)
			end
			y = y+30
			local status = text(inner,"AspectStatus",screen:GetAttribute("AspectStatus") or "disabled",px(6,y),U(1,-12,0,20),theme.normal,11)
			local connection = screen:GetAttributeChangedSignal("AspectStatus"):Connect(function()
				status.Text = screen:GetAttribute("AspectStatus") or "disabled"
			end)
			status.Destroying:Once(function() connection:Disconnect() end)
			y = y+22
		end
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
	return width,y+12
end

openGear = function(owner)
	if popupAnchor == owner then
		closePopup()
		return
	end
	local target = newPopup(owner,228,83)
	local inner = frame(target,"Fields",px(6,6),U(1,-12,1,-12))
	local width,height = gearFields(owner,inner)
	local maxHeight = math.max(100,bounds().Y-16)
	if height > maxHeight then
		local view = scroll(target,"GearScroll",px(6,6),U(1,-12,1,-12))
		view.CanvasSize = px(0,height-12)
		view.ScrollBarThickness = 3
		inner.Parent = view
		inner.Position = origin
		inner.Size = U(1,-5,0,height-12)
	end
	target.Size = px(width,math.min(height,maxHeight))
	placePopup(target,owner)
	connectLocal(inner)
end

local function pointerInput(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function startGesture(input, move, secondary)
	if not pointerInput(input) and not secondary then return end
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

local manager = pages.settings.Manager
local sessionKey = "StrafeOne.Profiles.v1."..tostring(localPlayer.UserId)
local savedCodes = create("Folder",screen,"SavedProfiles")
local profileFile = "StrafeOne_profiles_"..tostring(localPlayer.UserId)..".json"
local httpService = game:GetService("HttpService")
local diskRead = type(readfile) == "function" and readfile or nil
local diskWrite = type(writefile) == "function" and writefile or nil
local function readDiskProfiles()
	if not diskRead then return nil end
	local ok,data = pcall(function()
		local raw = diskRead(profileFile)
		if type(raw) ~= "string" or #raw > 2097152 then return nil end
		return httpService:JSONDecode(raw)
	end)
	return ok and type(data) == "table" and data or nil
end
local function persistProfiles()
	if diskWrite then
		local ok = pcall(function()
			diskWrite(profileFile,httpService:JSONEncode(profileData))
		end)
		if ok then return true end
	end
	return pcall(function()
		game:GetService("TeleportService"):SetTeleportSetting(sessionKey,profileData)
	end)
end

local function encodeProfile()
	local layout = {window.Size.X.Offset,window.Size.Y.Offset,window.Position.X.Offset,
		window.Position.Y.Offset,-badge.Position.X.Offset,badge.Position.Y.Offset}
	local changes = {}
	for _,item in ipairs(state:GetChildren()) do
		if item:IsA("ValueBase") and item.Value ~= defaultValues[item.Name] then
			local value = item.Value
			if item:IsA("Color3Value") then value = value:ToHex() end
			if item:IsA("BoolValue") then value = value and "1" or "0" end
			table.insert(changes,item.Name.."="..tostring(value))
		end
	end
	table.sort(changes)
	table.insert(changes,1,"S1.1:"..table.concat(layout,","))
	return table.concat(changes,"|")
end

local function decodeSetting(item,raw)
	if item:IsA("BoolValue") then
		assert(raw == "1" or raw == "0")
		return raw == "1"
	elseif item:IsA("Color3Value") then
		assert(#raw == 6 and raw:match("^%x+$"))
		return Color3.fromHex(raw)
	elseif item:IsA("NumberValue") then
		local value = tonumber(raw)
		local low = item:GetAttribute("Min") or 0
		local high = item:GetAttribute("Max") or (item.Name:match("_alpha$") and 255 or 1)
		assert(value and value >= low and value <= high)
		return value
	end
	assert(item:IsA("StringValue") and #raw <= 64)
	if item.Name:match("_bind$") then
		assert(raw == "None" or raw:match("^MouseButton[1-5]$") or Enum.KeyCode[raw].Name == raw)
	elseif item.Name:match("_mode$") then
		assert(raw == "hold" or raw == "toggle" or raw == "always")
	else
		assert(table.find(string.split(item:GetAttribute("Options"),"|"),raw))
	end
	return raw
end

local function decodeProfile(code)
	assert(type(code) == "string" and #code <= 32768)
	local fields = string.split(code,"|")
	local layout = string.split(assert(fields[1]:match("^S1%.1:(.+)$")),",")
	assert(#layout == 6)
	for index,raw in ipairs(layout) do
		local value = tonumber(raw)
		assert(value and math.abs(value) <= 65536)
		layout[index] = math.round(value)
	end
	local changes = {}
	for index = 2,#fields do
		local key,raw = fields[index]:match("^([%w_]+)=(.+)$")
		assert(key and changes[key] == nil)
		-- Ignore removed options in older profile exports.
		if not (key:match("^skins_") or key:match("^visual_local_viewmodel_") or key:match("^visual_local_scope_fov") or key:match("^visual_local_force_crosshair_") or key == "visual_local_thirdperson_scoped_alpha" or key == "visual_local_custom_scope_shape") then
			assert(defaultValues[key] ~= nil)
			changes[key] = decodeSetting(state[key],raw)
		end
	end
	return {values=changes,layout=layout}
end

local function applyProfile(profile)
	closePopup()
	cancelBinding()
	resetBindings()
	gesture = nil
	for _,item in ipairs(state:GetChildren()) do
		if item:IsA("ValueBase") then
			local value = profile.values[item.Name]
			if value == nil then value = defaultValues[item.Name] end
			item.Value = value
		end
	end
	local area,rect = bounds(),profile.layout
	if area.X < 16 or area.Y < 16 then return end
	local width = math.min(math.max(615,rect[1]),area.X)
	local height = math.min(math.max(300,rect[2]),area.Y)
	window.Size = px(width,height)
	window.Position = clampOrigin(rect[3],rect[4],width,height)
	updateBadge()
	placeBadge(rect[5],rect[6])
end

local function validProfileName(name)
	return type(name) == "string" and #name > 0 and #name <= 80 and not name:find("%c")
end

local function remember(name,code)
	if not profileData[name] then table.insert(selectedProfiles,name) end
	profileData[name] = code
	local entry = savedCodes:FindFirstChild(name) or create("StringValue",savedCodes,name)
	entry.Value = code
end

local function readProfiles()
	local function import(codes)
		if type(codes) ~= "table" then return end
		for name,code in pairs(codes) do
			if validProfileName(name) and type(code)=="string" and pcall(decodeProfile,code) then
				remember(name,code)
			end
		end
	end
	local ok,codes = pcall(function()
		return game:GetService("TeleportService"):GetTeleportSetting(sessionKey)
	end)
	if ok then import(codes) end
	local disk = readDiskProfiles()
	local old = previous and previous:FindFirstChild("SavedProfiles")
	if disk then
		table.clear(profileData)
		table.clear(selectedProfiles)
		for _,entry in ipairs(savedCodes:GetChildren()) do entry:Destroy() end
		import(disk)
	elseif old then
		for _,entry in ipairs(old:GetChildren()) do
			if entry:IsA("StringValue") and validProfileName(entry.Name) and pcall(decodeProfile,entry.Value) then
				remember(entry.Name,entry.Value)
			end
		end
	end
	table.sort(selectedProfiles)
end

local function profileAction(action)
	local name = manager.ProfileName.Text:match("^%s*(.-)%s*$")
	local status = manager.Status
	local code = profileData[name]
	if action == "reset" then
		local area = bounds()
		applyProfile({values={},layout={windowWidth,windowHeight,math.round((area.X-windowWidth)/2),
			math.round((area.Y-windowHeight)/2),10,10}})
		manager.ProfileName.Text = ""
		status.Text = "settings reset"
	elseif not validProfileName(name) then
		status.Text = "enter a config name"
		return
	elseif action == "save" then
		local nextCode = encodeProfile()
		if not pcall(decodeProfile,nextCode) then
			status.Text = "could not save settings"
			return
		end
		remember(name,nextCode)
		manager.ProfileName.Text = name
		status.Text = "saved · "..name
	elseif not code then
		status.Text = "select a saved config"
		return
	elseif action == "load" then
		applyProfile(decodeProfile(code))
		status.Text = "loaded · "..name
	elseif action == "delete" then
		table.remove(selectedProfiles,table.find(selectedProfiles,name))
		profileData[name] = nil
		savedCodes:FindFirstChild(name):Destroy()
		manager.ProfileName.Text = ""
		status.Text = "deleted · "..name
	end
	if action == "save" or action == "delete" then
		local stored = persistProfiles()
		if not stored then status.Text = "updated locally" end
	end
	updateProfiles()
end

local function watchValue(control, value, render)
	render(value.Value)
	local link = value.Changed:Connect(render)
	control.Destroying:Once(function() link:Disconnect() end)
end

local function dragWindow(control,resizing)
	if resizing then
		control.MouseEnter:Connect(function()
			control.BackgroundColor3 = activeAccent
			control.BackgroundTransparency = .8
		end)
		control.MouseLeave:Connect(function() control.BackgroundTransparency = 1 end)
	end
	control.InputBegan:Connect(function(input)
		local secondary = input.UserInputType == Enum.UserInputType.MouseButton2
		if not pointerInput(input) and not secondary then return end
		closePopup()
		cancelBinding()
		local first = canvasPoint(input.Position)
		local top = canvasPoint(window.AbsolutePosition)
		local width,height = window.Size.X.Offset,window.Size.Y.Offset
		startGesture(input,function(pos)
			local delta = canvasPoint(pos)-first
			local dx,dy = math.round(delta.X),math.round(delta.Y)
			if not resizing or secondary then
				window.Position = clampOrigin(top.X+dx,top.Y+dy,width,height)
				return
			end
			local space = bounds()-top
			window.Size = px(math.min(space.X,math.max(615,width+dx)),
				math.min(space.Y,math.max(300,height+dy)))
		end,secondary)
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
		control.Activated:Connect(function()
			if key == "misc_watermark" and not value.Value then
				local anyPart = false
				for _,part in ipairs(watermarkParts) do
					if state["watermark_"..part.name].Value then anyPart = true end
				end
				if not anyPart then
					for _,part in ipairs(watermarkParts) do state["watermark_"..part.name].Value = true end
				end
			end
			value.Value = not value.Value
		end)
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
		state[key]:SetAttribute("Options",control:GetAttribute("Items"))
		watchValue(control,state[key],function(value) control.Value.Text = value end)
		control.Activated:Connect(function() openChoices(control) end)
	elseif kind == "gear" then
		gearFields(control,nil)
		control.Activated:Connect(function() openGear(control) end)
	elseif kind == "slider" then
		local lo,hi = control:GetAttribute("Min"),control:GetAttribute("Max")
		local value = state[key]
		local pixels = key:match("_length$") or key:match("_gap$") or key:match("_thickness$")
		local format = pixels and "%d" or "%.2f"
		value:SetAttribute("Min",lo)
		value:SetAttribute("Max",hi)
		watchValue(control,value,function(n)
			control.Rail.Fill.Size = U(math.clamp((n-lo)/(hi-lo),0,1),0,1,0)
			control.Parent.Value.Text = string.format(format,pixels and math.round(n) or n)
		end)
		local number = control.Parent.Value
		if number:IsA("TextBox") then
			number.FocusLost:Connect(function()
				local typed = tonumber(number.Text)
				if key == "visual_local_aspect_ratio_ratio" then
					local width,height = number.Text:match("^%s*(%d+)%s*:%s*(%d+)%s*$")
					if width and tonumber(height) > 0 then typed = tonumber(width)/tonumber(height) end
				end
				if typed and typed == typed then
					value.Value = math.clamp(pixels and math.round(typed) or typed,lo,hi)
				end
				number.Text = string.format(format,pixels and math.round(value.Value) or value.Value)
			end)
		end
		local minus,plus=control.Parent:FindFirstChild("Minus"),control.Parent:FindFirstChild("Plus")
		if minus and plus then
			local step = hi-lo<=5 and .01 or 1
			minus.Activated:Connect(function() value.Value=math.clamp(value.Value-step,lo,hi) end)
			plus.Activated:Connect(function() value.Value=math.clamp(value.Value+step,lo,hi) end)
		end
		control.InputBegan:Connect(function(input)
			if not pointerInput(input) then return end
			local function move(pos)
				if not control.Parent then return end
				local fraction = math.clamp((pos.X-control.AbsolutePosition.X)/math.max(1,control.AbsoluteSize.X),0,1)
				local precision = pixels and 1 or 100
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
state.misc_custom_menu_accent.Changed:Connect(setColors)
state.misc_custom_menu_accent_color_1.Changed:Connect(setColors)
accentAlphaValue.Changed:Connect(setColors)
state.misc_watermark.Changed:Connect(updateBadge)
for _, part in ipairs(watermarkParts) do state["watermark_"..part.name].Changed:Connect(updateBadge) end
local firstFit = true
local function viewportChanged()
	gesture = nil
	if fitViewport(firstFit) then firstFit = false end
end
stage:GetPropertyChangedSignal("AbsoluteSize"):Connect(viewportChanged)

local globalLinks = {}
local function listen(signal, callback)
	globalLinks[#globalLinks+1] = signal:Connect(callback)
end

local function startLogoMotion()
	local rabbit = window.TitleBar.Icon
	listen(renderSignal,function()
		if not screen.Enabled or not window.Visible then return end
		local phase = (os.clock()-sessionStarted)*2*math.pi/1.55
		rabbit.Position = U(0,20,(6+5*math.cos(phase))/44,0)
	end)
end

-- Average frames over the elapsed render time. Only read the local player's
-- round-trip latency once per interval, converting seconds to milliseconds.
local function startWatermarkReadings()
	local frames, elapsed = 0, 0
	local lastSecond = -1
	local function updateTimer()
		if not badge.Visible or not badge.time.Visible then return end
		local seconds = math.floor(os.clock()-sessionStarted)
		if seconds == lastSecond then return end
		lastSecond = seconds
		badge.time.Value.Text = string.format("%02d:%02d:%02d",
			math.floor(seconds/3600),math.floor(seconds/60)%60,seconds%60)
	end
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
		updateTimer()
		if badge.Visible then refresh() end
	end
	restart()
	badge:GetPropertyChangedSignal("Visible"):Connect(restart)
	badge.time:GetPropertyChangedSignal("Visible"):Connect(updateTimer)
	listen(renderSignal, function(deltaTime)
		if not badge.Visible or deltaTime <= 0 then return end
		updateTimer()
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
	hud.ZIndex = 2
	local scale = create("UIScale",hud,"Scale",{Scale=1})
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
	local runSpeed = setting("velocity_indicator","run_speed_0_auto","NumberValue",0)
	local takeoff = setting("velocity_indicator","takeoff","BoolValue",false)
	local twoColor = setting("velocity_indicator","two_color","BoolValue",false)
	local low = setting("velocity_indicator","low_velocity_threshold","NumberValue",100)
	local high = setting("velocity_indicator","high_velocity_threshold","NumberValue",200)
	local speedY = setting("velocity_indicator","position_offset","NumberValue",238)
	local speedAlpha1 = opacity("misc_velocity_indicator_color_1")
	local speedAlpha2 = opacity("misc_velocity_indicator_color_2")
	local fade = setting("keybind_indicator","fade","BoolValue",false)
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
	local held, watched = {}, {MouseButton2=true}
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
	local thirdPerson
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
			if key == "visual_local_thirdperson" then thirdPerson = action end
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
	for index,action in ipairs(practiceActions) do
		local binding = setting("practice",slug(action).."_bind","StringValue","None")
		local line = cardRow(practice,index,action)
		table.insert(practiceKeys,{bind=binding,line=line})
	end
	practice.Size = px(190,116)
	-- Experiences can supply spectator rows as StringValues (observer name -> target name).
	local source = create("Folder",screen,"Spectators")
	local onlyMe = setting("spect_list","only_me","BoolValue",false)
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
	local function activeBinding(action)
		local mode = action.bind.Value == "None" and "always" or action.mode.Value
		local active = mode == "always" or (mode == "toggle" and action.toggled) or (mode == "hold" and held[action.bind.Value])
		return action.enabled.Value and active == true,mode
	end
	local function cameraInput()
		return held.MouseButton2 == true,thirdPerson ~= nil and activeBinding(thirdPerson)
	end
	local function resetBindings()
		clear()
		for _,action in ipairs(actions) do
			action.toggled,action.level = false,0
		end
	end
	local previousRoot, previousGround, launchSpeed, normalRun
	local function updateSpeed()
		local char = localPlayer.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if root ~= previousRoot then
			previousRoot,previousGround,launchSpeed,normalRun = root,nil,nil,nil
		end
		if not root or not root:IsA("BasePart") then
			speedText.Text = "--"
			return
		end
		local velocity = root.AssemblyLinearVelocity
		local horizontal = math.sqrt(velocity.X*velocity.X + velocity.Z*velocity.Z)
		local humanoid = char:FindFirstChildOfClass("Humanoid")
		if humanoid then
			-- Keep a fixed reference through crouching, sprinting and takeoff.
			if not normalRun and humanoid.WalkSpeed and humanoid.WalkSpeed > 0 then
				normalRun = humanoid.WalkSpeed
			end
			local ground = humanoid.FloorMaterial ~= Enum.Material.Air
			if previousGround and not ground then launchSpeed = horizontal end
			previousGround = ground
		end
		local reference = runSpeed.Value > 0 and runSpeed.Value or normalRun or 16
		local speed = horizontal * 250 / reference
		speedText.Text = tostring(math.round(speed))
		if takeoff.Value and launchSpeed then
			speedText.Text = string.format("%d (%d)",math.round(speed),math.round(launchSpeed*250/reference))
		end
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
		if not speedText.Visible then previousGround,launchSpeed=nil,nil end
		hud.Visible=speedText.Visible or keys.Visible or strip.Visible or list.Visible or practice.Visible or spectators.Visible
		if not hud.Visible then return end
		local area = bounds()
		if area.Y<16 or area.X<16 then return end
		local unit = math.clamp(math.min(area.Y/1080,area.X/1280),.4,1.0)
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
				local active,mode = activeBinding(act)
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
	listen(renderSignal,function(dt)
		if not hud.Visible then return end
		elapsed=elapsed+dt
		if elapsed>=1/60 then paint(elapsed);elapsed=0 end
	end)
	return keyChanged,clear,cameraInput,resetBindings
end

-- Pixel-aligned UI overlays, independent of camera and menu scale.
local function startFixedCrosshair()
	local enabled = state.visual_local_force_crosshair
	local scoped = state.visual_local_custom_scope
	local overlay = frame(stage,"FixedCrosshairHUD",origin,full)
	overlay.ZIndex = 1
	overlay.Active = false
	overlay.ClipsDescendants = true
	local cross = frame(overlay,"Crosshair",origin,full)
	local scope = frame(overlay,"Scope",origin,full)
	local function rect(parent,name)
		return frame(parent,name,origin,origin,white)
	end
	local normal = {}
	local arms = {}
	for i,name in ipairs({"Left","Right","Top","Bottom"}) do
		normal[i] = rect(cross,name)
		local line = rect(scope,name)
		local tips = {}
		for j=1,12 do tips[j]=rect(scope,name.."Tip"..j) end
		arms[i]={line=line,tips=tips}
	end
	local dot = rect(scope,"Dot")
	local function setting(suffix) return state["visual_local_custom_scope_"..suffix].Value end
	-- For an even-width bar the center is a pixel boundary. For an odd-width
	-- bar it is a pixel center. Every arm and its mirror share that origin.
	local function center(w,h,t)
		local odd=t%2
		return math.floor(w/2)+odd/2,math.floor(h/2)+odd/2
	end
	local function segment(part,direction,cx,cy,from,len,width)
		local x,y,w,h
		if direction==1 then x,y,w,h=cx-from-len,cy-width/2,len,width
		elseif direction==2 then x,y,w,h=cx+from,cy-width/2,len,width
		elseif direction==3 then x,y,w,h=cx-width/2,cy-from-len,width,len
		else x,y,w,h=cx-width/2,cy+from,width,len end
		part.Position=px(math.round(x),math.round(y))
		part.Size=px(w,h)
	end
	local dirty=true
	local function invalidate() dirty=true end
	local function layout()
		local w,h=math.round(overlay.AbsoluteSize.X),math.round(overlay.AbsoluteSize.Y)
		if w<1 or h<1 then return end
		local cx,cy=center(w,h,2)
		for i,part in ipairs(normal) do segment(part,i,cx,cy,3,7,2) end
		local t=math.clamp(math.round(setting("thickness")),1,12)
		local len=math.max(0,math.round(setting("length")))
		local gap=math.max(0,math.round(setting("gap")))
		cx,cy=center(w,h,t)
		-- Round gap consistently for odd/even widths before mirroring.
		local inner=gap+(t%2)/2
		for i,arm in ipairs(arms) do
			local limit=i<=2 and math.min(cx,w-cx) or math.min(cy,h-cy)
			local extent=math.max(0,math.floor(limit-inner))
			local length=len==0 and extent or math.min(len,extent)
			local taper=math.min(12,length)
			local main=length-taper
			arm.line.Visible=main>0
			segment(arm.line,i,cx,cy,inner+taper,main,t)
			for j,tip in ipairs(arm.tips) do
				tip.Visible=j<=taper
				if j<=taper then
					local minimum=t%2==1 and 1 or 2
					local steps=math.max(0,(t-minimum)/2)
					local width=minimum+2*math.floor(steps*(j-1)/math.max(1,taper-1)+.5)
					segment(tip,i,cx,cy,inner+j-1,1,width)
				end
			end
		end
		dot.Visible=setting("center_dot")
		dot.Size=px(t,t); dot.Position=px(math.round(cx-t/2),math.round(cy-t/2))
	end
	local function paint(part,color,alpha)
		part.BackgroundColor3=color
		part.BackgroundTransparency=1-alpha
	end
	-- A single, independent normal crosshair; scope takes precedence if both are on.
	local function refresh()
		cross.Visible=enabled.Value and not scoped.Value
		scope.Visible=scoped.Value
		overlay.Visible=enabled.Value or scoped.Value
		if dirty then layout(); dirty=false end
		if not scoped.Value then return end
		local time=(os.clock()-sessionStarted)*setting("animation_speed")
		local fade=setting("fade") and .6+.4*math.cos(time*math.pi) or 1
		local color1=setting("rgb") and Color3.fromHSV(time/5%1,1,1) or setting("color_1")
		local color2=setting("rgb") and Color3.fromHSV((time/5+.5)%1,1,1) or setting("color_2")
		local alpha1,alpha2=fade*setting("color_1_alpha")/255,fade*setting("color_2_alpha")/255
		local outline=setting("outline")
		for i,arm in ipairs(arms) do
			local c,alpha=color1,alpha1
			if i>2 then c,alpha=color2,alpha2 end
			paint(arm.line,c,alpha)
			-- Avoid strokes on each taper slice: they would create seams.
			local stroke=arm.line:FindFirstChild("Outline")
			if outline and not stroke then stroke=create("UIStroke",arm.line,"Outline",{Color=gray(8),Thickness=1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border}) end
			if stroke then stroke.Enabled=outline; stroke.Transparency=1-alpha end
			for _,tip in ipairs(arm.tips) do paint(tip,c,alpha) end
		end
		paint(dot,color1,alpha1)
	end
	listen(overlay:GetPropertyChangedSignal("AbsoluteSize"),invalidate)
	for _,v in ipairs(state:GetChildren()) do
		if v.Name:match("^visual_local_custom_scope") or v==enabled then listen(v.Changed,invalidate) end
	end
	listen(renderSignal,refresh)
	refresh()
end

-- Hide only the stock shift-lock cursor, not the ordinary mouse pointer.
-- No camera or movement changes. Restore our change when leaving shift lock.
local function startShiftLockIcon()
	local mouse=localPlayer:GetMouse()
	local hidden,previous=false,true
	local function restore()
		if hidden then
			if inputService.MouseIconEnabled==false then inputService.MouseIconEnabled=previous end
			hidden=false
		end
	end
	local function isLockIcon(value)
		if type(value)~="string" then return false end
		local icon=value:lower()
		return icon:find("mouselockedcursor",1,true)~=nil or icon:find("shiftlock",1,true)~=nil
	end
	listen(renderSignal,function()
		local ok,icon=pcall(function() return mouse.Icon end)
		local ok2,icon2=pcall(function() return inputService.MouseIcon end)
		local lock=(ok and isLockIcon(icon)) or (ok2 and isLockIcon(icon2))
		if screen.Enabled and not window.Visible and lock then
			if not hidden then previous=inputService.MouseIconEnabled; hidden=true end
			if inputService.MouseIconEnabled then inputService.MouseIconEnabled=false end
		else restore() end
	end)
	screen.Destroying:Once(restore)
end

local function startLocalView(cameraInput)
	local fields = {}
	for _,entry in ipairs(state:GetChildren()) do
		local key = entry.Name:match("^visual_local_(.+)$")
		if key then fields[key] = entry end
	end
	local function option(key)
		return fields[key].Value
	end

	-- Restore only values still owned by this controller. Other camera scripts
	-- can change their defaults during a respawn or while the menu is hidden.
	local changes = {}
	local function override(object,key,desired)
		local properties = changes[object]
		local record = properties and properties[key]
		if desired == nil then
			if record then
				if object[key] == record.applied then object[key] = record.before end
				properties[key] = nil
			end
			return
		end
		local current = object[key]
		if record and record.applied == current and record.request == desired then return end
		if not properties then
			properties = {}
			changes[object] = properties
		end
		if not record or current ~= record.applied then
			record = {before=current}
			properties[key] = record
		end
		object[key] = desired
		record.applied,record.request = object[key],desired
	end
	local function restore(object)
		local properties = changes[object]
		if not properties then return end
		for key,record in pairs(properties) do
			pcall(function()
				if object[key] == record.applied then object[key] = record.before end
			end)
		end
		changes[object] = nil
	end

	local zoom
	local function pinDistance(distance)
		if distance > localPlayer.CameraMaxZoomDistance then
			localPlayer.CameraMaxZoomDistance = distance
		end
		localPlayer.CameraMinZoomDistance = distance
		localPlayer.CameraMaxZoomDistance = distance
	end
	local function restoreZoom()
		if not zoom then return end
		if localPlayer.CameraMinZoomDistance == zoom.applied and localPlayer.CameraMaxZoomDistance == zoom.applied then
			pinDistance(zoom.start)
			localPlayer.CameraMinZoomDistance = zoom.minimum
			localPlayer.CameraMaxZoomDistance = zoom.maximum
		end
		restore(localPlayer)
		zoom = nil
	end
	local function thirdPerson(camera,active,dt)
		if not active or camera.CameraType == Enum.CameraType.Scriptable then
			restoreZoom()
			return false
		end
		if not zoom then
			local minimum,maximum = localPlayer.CameraMinZoomDistance,localPlayer.CameraMaxZoomDistance
			local distance = (camera.CFrame.Position-camera.Focus.Position).Magnitude
			zoom = {minimum=minimum,maximum=maximum,start=math.clamp(distance,minimum,maximum)}
			zoom.distance = zoom.start
			override(localPlayer,"CameraMode",Enum.CameraMode.Classic)
		end
		local target = math.clamp(option("thirdperson_distance")/18,zoom.minimum,zoom.maximum)
		local step = option("thirdperson_smooth") and 1-math.exp(-12*dt) or 1
		zoom.distance = zoom.distance+(target-zoom.distance)*step
		if math.abs(target-zoom.distance) < .01 then zoom.distance = target end
		if zoom.distance ~= zoom.last then
			pinDistance(zoom.distance)
			zoom.applied = localPlayer.CameraMinZoomDistance
			zoom.last = zoom.distance
		end
		return zoom.distance > 1
	end

	local camera,character
	local nativeStretch,reverseStretch
	local baseFrame,stretchedFrame
	local function clearProjection()
		if stretchedFrame and camera.CFrame == stretchedFrame then camera.CFrame = baseFrame end
		baseFrame,stretchedFrame = nil,nil
	end
	local function aspectStatus(message)
		if screen:GetAttribute("AspectStatus") ~= message then
			screen:SetAttribute("AspectStatus",message)
		end
	end
	local function setStretch(factor)
		if factor == 1 then
			pcall(override,camera,"ViewStretch",nil)
			aspectStatus(option("aspect_ratio") and "native / no stretch" or "disabled")
			return true
		end
		if nativeStretch == false then
			aspectStatus("ViewStretch unavailable")
			return false
		end
		-- Roblox limits native ViewStretch to a 2:1 change in either direction.
		local target = math.clamp(factor,.5,2)
		local ok,applied = pcall(function()
			override(camera,"ViewStretch",target)
			return camera.ViewStretch
		end)
		if not ok or type(applied) ~= "number" or math.abs(applied-target) > .001 then
			nativeStretch = false
			pcall(override,camera,"ViewStretch",nil)
			aspectStatus("ViewStretch unavailable")
			warn("[StrafeOneUI] Aspect ratio: native ViewStretch is unavailable; camera matrix left unchanged")
			return false
		end
		nativeStretch = true
		aspectStatus(target ~= factor and "native / limit 2:1" or "native / applied")
		return true
	end
	local function applyProjection()
		local size = camera.ViewportSize
		local factor = 1
		if option("aspect_ratio") and size.X > 0 and size.Y > 0 then
			factor = (size.X/size.Y)/option("aspect_ratio_ratio")
			if math.abs(factor-1) < .0001 then factor = 1 end
		end
		local fov = option("camera_fov") and option("camera_fov_fov") or nil
		override(camera,"FieldOfViewMode",factor ~= 1 and Enum.FieldOfViewMode.Vertical or nil)
		if not setStretch(factor) then
			override(camera,"FieldOfViewMode",nil)
		end
		override(camera,"FieldOfView",fov)
	end

	local actorStyle = "local_player_chams_enable_chams"
	local itemStyle = "weapon_chams_enable_chams"
	local materials = {glow=Enum.Material.Neon,flat=Enum.Material.SmoothPlastic}
	local function appearance(key,hidden)
		if not option(key) then return end
		local secondary = hidden and option(key.."_occluded")
		local swatch = key..(secondary and "_color_2" or "_color_1")
		local material = option(key..(secondary and "_occluded_material" or "_material"))
		return option(swatch),materials[material],1-option(swatch.."_alpha")/255
	end

	local originals = {}
	local function clearParts()
		for _,entry in ipairs(originals) do restore(entry.part) end
		originals = {}
	end
	local function collect(root,includeBody)
		if not root then return end
		for _,part in ipairs(root:GetDescendants()) do
			if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
				local equipped = part:FindFirstAncestorOfClass("Tool")
				if equipped or includeBody then
					table.insert(originals,{part=part,style=equipped and itemStyle or actorStyle})
				end
			end
		end
	end

	local function shadeBody()
		for _,entry in ipairs(originals) do
			local part = entry.part
			local tint,material,alpha = appearance(entry.style,false)
			override(part,"Color",tint)
			override(part,"Material",material)
			override(part,"LocalTransparencyModifier",alpha and alpha > 0 and alpha or nil)
		end
	end
	local dirty = true
	local observers = {}
	local function watchParts(root)
		if not root then return end
		local function changed(part)
			if part:IsA("BasePart") or part:IsA("Model") then dirty = true end
		end
		table.insert(observers,root.DescendantAdded:Connect(changed))
		table.insert(observers,root.DescendantRemoving:Connect(changed))
	end
	local function resetView()
		clearProjection()
		restoreZoom()
		if camera then restore(camera) end
		clearParts()
		for _,link in ipairs(observers) do link:Disconnect() end
		observers = {}
		nativeStretch,reverseStretch = nil,nil
		camera,character = nil,nil
		dirty = true
	end

	local hadBody
	local function render(dt)
		local nextCamera = workspace.CurrentCamera
		if not screen.Enabled or not nextCamera then
			if camera then resetView() end
			return
		end
		if camera ~= nextCamera or character ~= localPlayer.Character then
			resetView()
			camera,character = nextCamera,localPlayer.Character
			watchParts(camera)
			watchParts(character)
		end
		local _,third = cameraInput()
		thirdPerson(camera,third,dt)
		local drawBody = option(actorStyle) or option(itemStyle)
		if dirty or hadBody ~= drawBody then
			clearParts()
			if drawBody then
				collect(character,true)
				collect(camera,false)
			end
			hadBody,dirty = drawBody,false
		end
		applyProjection()
		if drawBody then shadeBody() end
	end

	local renderName = "StrafeOneView_"..tostring(sessionStarted)
	local beforeName = renderName.."_BeforeCamera"
	runService:BindToRenderStep(beforeName,Enum.RenderPriority.Camera.Value-1,clearProjection)
	-- Apply immediately after the camera controller so that screen-space
	-- labels later in this frame see the same projection as the renderer.
	runService:BindToRenderStep(renderName,Enum.RenderPriority.Camera.Value+1,render)
	screen.Destroying:Once(function()
		runService:UnbindFromRenderStep(beforeName)
		runService:UnbindFromRenderStep(renderName)
		resetView()
	end)
end

local hudInput, clearHudInput, cameraInput = noop, noop, noop

listen(inputService.InputBegan,function(input, processed)
	local name = inputName(input)
	if waitingBind and name then
		local control = waitingBind
		if name ~= "Escape" then
			local key = control:GetAttribute("Key")
			if name == "Backspace" or name == "Delete" then name = "None" end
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
	local menuKey = state.misc_custom_menu_key_bind.Value
	if not state.misc_custom_menu_key.Value or menuKey == "None" then menuKey = "Insert" end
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
	if gesture and (input == gesture.input or (not gesture.touch and input.UserInputType==gesture.input.UserInputType)) then
		gesture = nil
	end
end)
listen(inputService.TextBoxFocused,function() clearHudInput() end)
listen(inputService.WindowFocusReleased,function() gesture=nil; cancelBinding(); clearHudInput() end)
screen.Destroying:Once(function()
	for _, link in ipairs(globalLinks) do link:Disconnect() end
end)

-- Show the usable menu first. Optional readouts must not block launch.
window.ZIndex, badge.ZIndex, surface.Reopen.ZIndex = 3,4,4
setTab("misc")
setColors()
updateBadge()
screen.Parent = playerGui
viewportChanged()
screen:SetAttribute("Mounted",true)
manager.Status.Text = "visual r6"
print("[StrafeOneUI] GUI mounted | "..revision.." | Insert")

local function startOptional(name, callback, ...)
	local ok, reason = pcall(callback, ...)
	if not ok then
		manager.Status.Text = name.." unavailable"
		warn("[StrafeOneUI] "..name..": "..tostring(reason))
	end
end
startOptional("HUD",function()
	hudInput, clearHudInput, cameraInput, resetBindings = startMovementHud()
end)
startOptional("profiles",function()
	readProfiles()
	updateProfiles()
end)
for _, old in ipairs(retired) do old:Destroy() end
startOptional("logo",startLogoMotion)
startOptional("watermark",startWatermarkReadings)
startOptional("crosshair",startFixedCrosshair)
startOptional("shift-lock icon",startShiftLockIcon)
startOptional("camera",startLocalView,cameraInput)
end
local success,reason = xpcall(startStrafeOne,function(err)
	if debug and type(debug.traceback)=="function" then
		return debug.traceback(tostring(err),2)
	end
	return tostring(err)
end)
if not success then
	print("[StrafeOneUI] startup failed: "..tostring(reason))
	warn("[StrafeOneUI] startup failed: "..tostring(reason))
end
