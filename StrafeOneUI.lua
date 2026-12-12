-- strafe.one | standalone Roblox client GUI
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
local tabNames = {"aimbot", "visual", "misc", "skins", "settings"}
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
	},
	["pistol"] = {
		"......................................................",
		"......................................................",
		"......................................................",
		"......................................................",
		"......................................................",
		"......................................................",
		"......................................................",
		"......................................................",
		"......................................................",
		"./1111111111111111111111111111111111111111111111111/..",
		"/4BDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDB4/.",
		"/9RWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWS:0.",
		"/9UYZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZYU:0.",
		"/9UZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZU:0.",
		"/9UZZZZZZZZZZZXVVVVVVVVVVVVVVVVVVVVVVVVVVVVVWYZZZZU:0.",
		"/9UZZZZZZZZZZXL>?@AAAAAAAAAAAAAAAAAAAAAAAA@=FVZZZZU:0.",
		"/9UZZZZZZZZZZU:101111111111111111111111111105LXZZZU:0.",
		"/9UZZZZZZZZZZV<211111111111111111111111111116NXZZZU:0.",
		"/9UZZZZZZZZZZXPDAAAAAAAAAAAAAAAAAAAAAAAAAAABLWZZZZU:0.",
		"/9UZZZZZZZZZZZYWVVVVVVVVVVVVVVVVVVVVVVVVVVVWXYZZZZU:0.",
		"/9UZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZU:0.",
		"/9TYZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZYU:0.",
		"/6JSVXYZZZZZZZZZZZZZZZZYWUTTTUWYZZYVUTTTTTTTTTTTTTP90.",
		"./36?IRVXYZZZZZZZZZZZZZWG64448JXZZVA5444444444444430..",
		".../026>IRYZZZZZZZZZZZZT:/..0;SYZXL4/.................",
		"....../03>VZZZZZZZZZZZXI2../4KXZYT=0..................",
		"........1DWZZZZZZZZZZZU<0..0?UZZWI3...................",
		"........3MXZZZZZZZZZZYO4../5NXZYR90...................",
		"......./8TZZZZZZZZZZZWD1//2BVZZVC1....................",
		".......1CWZZZZZZZZZZZV?544;RYZXN5/....................",
		".......3KXZZZZZZZZZZZYVTTTVYZZU@0.....................",
		"....../7TZZZZZZZZZZZZZZZZZZZZXK4......................",
		"......0@VZZZZZZZZZZZYZZZZZZZYR:0......................",
		"......2GXZZZZZZZZZZXSUUUUUUUP>1.......................",
		"......4PYZZZZZZZZZYR9999999940/.......................",
		".....0;UZZZZZZZZZZXG2////////.........................",
		".....1EWZZZZZZZZZZU<0.................................",
		".....3NYZZZZZZZZZYN4..................................",
		"..../9UZZZZZZZZZZVA0..................................",
		"....1CWZZZZZZZZZYR6/..................................",
		"....3LWXXXXXXXXXVE1...................................",
		".../4IMNNNNNNNNNJ6/...................................",
		"..../233333333332/....................................",
		"......................................................",
		"......................................................",
		"......................................................",
		"......................................................",
		"......................................................",
		"......................................................",
		"......................................................",
		"......................................................"
	},
	["knife"] = {
		"......................................................",
		"......................................................",
		"......................................................",
		"...................................//.........///.....",
		"................................./167444444444584/....",
		"................................04CSUTTTTTTTTTTTM8/...",
		"............................../2;KVYZZZZZZZZZZZYWE1...",
		".............................07FTXZZZZZZZZZZZZZZXI2...",
		"............................1=QWYZYXVUUUUUUUVWYZXI2...",
		"...........................1<RYZZYUK=:::::::<HWZXI2...",
		"..........................09PXZZWO@4000000002BVZXI2...",
		".........................09OXZYWK71/........0AVZXI2...",
		"........................09OXZZWH5/..........0AVZXI2...",
		".......................08MXZZXM6/...........0AVZXI2...",
		"....................../6KWZZZV<0............0AVZXI2...",
		"...................../6KWZZZZXL6/...........0AVZXI2...",
		"..................../6JWZZYWYYWJ6/..........2FWZXI2...",
		".................../5JWYZXPESYYWK6/......../6QYZWE1...",
		".............0232//4GVYZXO:3@SYYWK6/.......1AVZZT;0...",
		".........../1;MRI95FVYZXO;0/2@RYYWJ6/...../5OYZXJ3....",
		"........../2>RXYWQLVYZYQ:0../1=RYYWK6/....1@VZZT;0....",
		"........./4CTYZZZYXYZYR=1.....2@SYYWK6/..1:PYZXK3.....",
		"......../8IUYZZZZZZZYS>1....../2@RYYWJ6/1<OXZYU<0.....",
		"........3MWYZZZZZZZZWE3/......./1=RYYWK8=QXZZWL3......",
		"......./9TYZZYWVYZZZYP90.........2@SYYXQSYZYWK8/......",
		"......./6QYZYSEEWZZZZXN90......../2@RYZYYZYVH6/.......",
		"........1ASVSBARYZZZZZXN90......../2?VZZZZVH5/........",
		"......../1:?:9PYZZZZZZZXO90........0;TYZYWK6/.........",
		"..........002CVZZZZZZZZZXN90......09NXZYVH6/..........",
		".........../8RYZZZZZZZZZZXN90....09NXZZWH5/...........",
		"........../3IWZYXYZZZZZZZZXO90..07LWZZWK6/............",
		"..........1@UYZVKSYZZZZZZZZXN9009LWZZWL8/.............",
		"........./8QYZXJ6=RYZZZZZZZZXO::NWZZWL70..............",
		".........2FWZYR:01=SYZZZZZZZZXRPXZZWN90...............",
		"........0<SYZUA1./2BTYZZZZZZZZYYZZWL90................",
		"......./6NXZXL4/../2BVZZZZYYZZZZZXM70.................",
		".......2CVZYT<0....1:PYZZYTRXZZZZV@1..................",
		"......0;SYZWG3.../2;NXZZYUF<OXZZZYN7/.................",
		"...../4KXZXO6/../4ARXZZYTF51<RYZZZWF1.................",
		".....1?UZYT>0..06IUYZZXQ?3//2BWZZZXK2.................",
		"..../8PYZWH3//2<MWYZYVK91/./8PYZZZVC1.................",
		"....3IWZYR9//4ESXZZYTE4/../5LWZZZYP8/.................",
		"...0>TYZXJ517IVYZZWP=2/...1AVYZZYS>1..................",
		"...0AVZZYUF@OWYZYUJ90.....1EWZZYS@2/..................",
		".../9QXYZYWVYZZYSA4/......0<SYYUC2/...................",
		"....0;JUYZZZZYWP=2/........2APQE3/....................",
		".....04BRXZZYUH80........../1331/.....................",
		"....../1;NWXRA3/......................................",
		"........07GJ=2/.......................................",
		"........./220/........................................",
		"......................................................"
	},
	["glove"] = {
		"......................................................",
		"......................................................",
		"......................................................",
		"......................./0/............................",
		"......................17=92/../00.....................",
		".....................0?RVSF3/18?:2/...................",
		".....................4PYZYT>3ARVSF3...................",
		".............../233009UZZZWG;SYZYT=0.///..............",
		"............../6HRN>16TZZZXIAVZZZWC105951/............",
		"..............2IVYXQ:5TZZZXI>VZZZWD3=PTQ?1............",
		"............./7SYZZWD7TZZZXI=UZZZWE:QYZYQ7/...........",
		"............./7UZZZXG7TZZZXI=UZZZWFBVZZZV?0...........",
		"..............4TZZZXH7TZZZXI=UZZZWF@VZZZVA0...........",
		"..............4TZZZXH8TZZZXI=UZZZWF>VZZZVA0...........",
		".............09UZZZXJ<UZZZXJ@VZZZWG?VZZZWC2/..........",
		"............0=QYZZZZXVYZZZYURYZZZYQNXZZZXN>2/.........",
		"............2NXZZZZZZZZZZZZYYZZZZZYXZZZZZXSB1.........",
		"............4RYZZZZZZZZZZZZZZZZZZZZZZZZZZZYQ8/........",
		"............3OYZZZZYXXYZZZZXXYZZZZYYZZZZZZZWG3/.......",
		"............3OYZZZYVJGSYZYVMLUYZYWQPVYZZYZZYT?1.......",
		".........../3OYZZYUH54@RVTG54BSVTG65BSVUQXZZYS;0......",
		"........./125OYZYSB7325<C?6325<C>6325=C><QYZZWE1......",
		"........05AHDSYZYUKIIIJJLKJIIJJLKJIIJKLKKSYZZWF2......",
		"....../3;LUXWYZZZYXXXXXXXXXXXXXXXXXXXXXXXYZZZVA0......",
		"...../8JTXZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZV?0......",
		".....2JWZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZV=0......",
		"..../7TYZZYXYZZZZZZYXXXXXWWVVVVVUUUUUTTTUXZZZU:/......",
		"....1CWZZYRJTXZZZZYTMHGGGFBAAA@=::::74447LXZZU9/......",
		"....4PYZZV>4<NWZZYU@422221100000000//../3MXZZU6/......",
		".../8TYZZU8/08KVYWK4/...................3NXZZT4.......",
		"....3NXZZVB1/06GQJ80....................3RYZYR4.......",
		"....0>TZZYQ<2//232/.....................4TZZXN3.......",
		".....3HXZZXR@2/.........................5TZZXM3.......",
		".....09SYZZYS@2/......................./9UZZXK2.......",
		"......2DTYZZYS@3/......................0?VZZXK2.......",
		"....../3@RYZZYTF4/.....................2IXZZU@0.......",
		"......./2=RYZZYUD3/.................../7SZZXM4/.......",
		".........1>RYZZYUE5/................./4FWZZV@0........",
		"........./1;OXZZYVK920............../3FVYZYR6/........",
		"...........09OXZZZXSH;433333333333334@TYZZWJ2.........",
		"............0:NWZZZYXUROOOOOOOOOOOOOPUYZZXO;0.........",
		".............07LWZZZZZYYYYYYYYYYYYYYYYZZXO:1..........",
		"..............08LTWYZZZZZZZZZZZZZZZZZZZYR<1...........",
		".............../39COUXXXXXXXXXXXXXXXXXWR>1............",
		"................./14>JNNNNNNNNNNNNNNNMH:1/............",
		".................../02333333333333333220..............",
		"......................................................",
		"......................................................",
		"......................................................",
		"......................................................",
		"......................................................"
	},
	["agent"] = {
		"......................................................",
		"......................../12210........................",
		"....................../29EMMG<3/......................",
		"...................../3CSWXXWTH5/.....................",
		".....................2DUYZZZZYVH3.....................",
		"..................../9SYZZZZZZYU?0....................",
		"....................1DWZZZZZZZZXK2....................",
		"....................2LXZZZZZZZZZR4....................",
		"....................3MXZZZZZZZZZS4....................",
		"....................2GWZZZZZZZZYN3....................",
		"....................0<TYZZZZZZZVC1....................",
		".....................3IWZZZZZZXM5/....................",
		"...................../8MVXZZYWP;0.....................",
		"......................06DNUUPF91/.....................",
		"..................../27:=?@@?=;930....................",
		"................../29ISUVVVVVVUTL<3/..................",
		"................/17ESXYZZZZZZZZZXTH92/................",
		".............../4BRWYZZZZZZZZZZZZYXSF6/...............",
		"...............2EUYZZZZZZZZZZZZZZZZYVJ4/..............",
		"..............0<TYZZZZZZZZZZZZZZZZZZYUA1..............",
		"..............3KXZZZZZZZZZZZZZZZZZZZZYP6/.............",
		".............0=UZZZZZZZZZZZZZZZZZZZZZZVC1.............",
		".............4LXZZZYZZZZZZZZZZZZZZYZZZYQ6/............",
		"............0>UZZZYVYZZZZZZZZZZZZYVYZZZVC1............",
		"............4MXZZZWKWZZZZZZZZZZZZWKVZZZYQ6/...........",
		"...........0>UZZZXO@VZZZZZZZZZZZZVCLXZZZWD1...........",
		"........../4NXZZZU>;UZZZZZZZZZZZZV@:RYZZYR8/..........",
		"..........1AVZZZXK5:UZZZZZZZZZZZZV?4EWZZZWF2..........",
		"........./6QYZZZT<1:UZZZZZZZZZZZZV?17RYZZYT;0.........",
		".........0=VZZZXK30=VZZZZZZZZZZZZWC12FWZZZWC1.........",
		".........0;UYZZVB10>VZZZZZZZZZZZZWD10<UYZZVA1.........",
		"..........4LVXWN7//:UZZZZZZZZZZZZWD1/4LVXWN7/.........",
		"........../5DLF80./9UZZZZZYYYZZZZWD1./5DLF80..........",
		".........../121/../9UZZZZYQOWZZZZWD1../121/...........",
		"................../9UZZZZV>8PYZZZWD1..................",
		"................../9UZZZZU;4OYZZZWD1..................",
		"................../9UZZZZU;4OYZZZWD1..................",
		"................../9UZZZZU;4OYZZZWD1..................",
		"................../9UZZZZU;4OYZZZWD1..................",
		"................../9UZZZZU;4OYZZZWD1..................",
		"................../9UZZZZU;4OYZZZWD1..................",
		"................../9UZZZZU;4OYZZZWD1..................",
		"................../9UZZZZU;4OYZZZWD1..................",
		"................../:UZZZZU;4OYZZZWD1..................",
		"..................0;VZZZZU;5QYZZZWD1..................",
		"..................0>VZZZZU:5SYZZZWC1..................",
		"................../9SYZZYQ63MXZZYU>0..................",
		"...................2ETXXTC10>SXXVJ3...................",
		".................../3?KK?2/.1<ILA5/...................",
		"..................../0220/...0221/....................",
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
	local samples = #rows/height
	local maximum = samples*samples*44
	for rowIndex = 1,height do
		local alpha = {}
		local visible = false
		for column = 1,width do
			local sum = 0
			for row = (rowIndex-1)*samples+1,rowIndex*samples do
				for pixel = (column-1)*samples+1,column*samples do
					sum = sum+rows[row]:byte(pixel)-46
				end
			end
			alpha[column] = 1-sum/maximum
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
		else
			mark.BackgroundColor3,mark.BackgroundTransparency = color,1-opacity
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
	local initial = valueObject(state, key, "BoolValue", false).Value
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
		local binding = valueObject(state, key.."_bind", "StringValue", "None")
		if key ~= "misc_custom_menu_key" then valueObject(state, key.."_mode", "StringValue", "hold") end
		lane = lane + 61
		bindField(entry, binding.Name, binding.Value, U(1, -lane, .5, -8), px(61, 16))
	end
	if spec.colors then
		local swatchWidth = spec.gear == "reticle" and 20 or 30
		for index = #spec.colors, 1, -1 do
			local color = valueObject(state, key.."_color_"..index, "Color3Value", spec.colors[index])
			lane = lane + 30
			local swatch = role(button(entry, "Color"..index, U(1, -lane, .5, -7), px(30, 15)), "color", color.Name)
			lane = lane + swatchWidth
			local swatch = role(button(entry, "Color"..index, U(1, -lane, .5, -7), px(swatchWidth, 15)), "color", color.Name)
			field(swatch, color.Value)
			lane = lane + 7
		end
	end
	local reserved = (spec.colors or spec.bind or spec.gear) and (lane + 4) or 0
	checkbox(entry, key, spec.name, initial, px(10, 0), U(1, -10-reserved, 1, 0))
	local toggle = checkbox(entry, key, spec.name, initial, px(10, 0), U(1, -10-reserved, 1, 0))
	if spec.gear == "reticle" then toggle.Caption.TextSize = 14 end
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
				group("camera",prefix,{option("force crosshair"),option("camera fov",{gear="fov"}),
					option("scope fov",{gear="fov"}),option("thirdperson",{bind=true,gear="thirdperson"}),
					option("custom scope",{colors={white,white}})}),
				group("viewmodel",prefix,{option("viewmodel position",{gear="axes"}),option("viewmodel rotation",{gear="axes"}),
					option("viewmodel fov",{gear="fov"}),option("aspect ratio",{gear="aspect"})}),
				group("camera",prefix,{
					option("force crosshair",{colors={white},gear="reticle"}),
					option("camera fov",{gear="fov"}),
					option("thirdperson",{bind=true,gear="thirdperson"}),
					option("custom scope",{colors={white,white},gear="reticle"}),
				}),
				group("viewmodel",prefix,{option("aspect ratio",{gear="aspect"})}),
			})
			local groups = {}
			for _, title in ipairs({"local player chams","viewmodel chams","weapon chams"}) do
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
	local pages = sidebar(page, names, {"pistol","knife","glove","agent"})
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

local revision = "client-ui-6"
local revision = "client-ui-8"
local function buildLayout(screen)
	screen:SetAttribute("MenuRevision",revision)
	local state = create("Folder", screen, "State")
	local stage = frame(screen, "Desktop", origin, full)
	local surface = frame(stage, "Canvas", origin, full)
	create("UIScale", surface, "Scale", {Scale=1})
	local window = panel(surface, "Window", U(.5,-330,.5,-274), px(windowWidth,windowHeight))
	local drag = role(button(window, "TitleBar", px(5,3), U(1,-440,0,44)), "drag")
	local drag = role(button(window,"TitleBar",px(5,3),px(185,44)),"drag")
	drag.Modal = true
	icon(drag, "rabbit", px(20,6), px(32,29), theme.accent, true)
	local brand = text(drag, "Brand", "strafe.one", px(59,0), U(1,-60,1,0), theme.accent, 17)
	brand.FontFace = bold
	brand:SetAttribute("AccentText", true)
	local tabs = frame(window, "Tabs", U(1,-438,0,4), px(430,40))
	local tabs = frame(window,"Tabs",px(190,4),U(1,-205,0,40))
	local tabWidth = 1/#tabNames
	for index, name in ipairs(tabNames) do
		local item = role(button(tabs, name, px((index-1)*86,0),px(86,40)), "tab", name)
		local item = role(button(tabs,name,U((index-1)*tabWidth,0,0,0),U(tabWidth,0,1,0)),"tab",name)
		item.Text = name
		item.TextXAlignment = Enum.TextXAlignment.Center
		item.TextColor3 = name == "misc" and theme.active or theme.muted
		underline(item, name == "misc")
	end
	local pages = frame(window, "Pages", px(15,49), U(1,-30,1,-61))
	local builders = {misc=buildMisc, visual=buildVisual, aimbot=buildAim, skins=buildSkins, settings=buildSettings}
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
if not runService:IsClient() then return end
assert(runService:IsClient(), "StrafeOneUI needs a Roblox client with a local player")
local localPlayer = players.LocalPlayer
while not localPlayer do
	players:GetPropertyChangedSignal("LocalPlayer"):Wait()
	localPlayer = players.LocalPlayer
end
local inputService = game:GetService("UserInputService")
local playerGui = localPlayer:WaitForChild("PlayerGui")
local screen, previous
local retired = {}
for _, child in ipairs(playerGui:GetChildren()) do
	if child.Name == "StrafeOneUI" and child:IsA("ScreenGui") then
		local desktop = child:FindFirstChild("Desktop")
		local canvas = desktop and desktop:FindFirstChild("Canvas")
		if canvas and canvas:FindFirstChild("Window") and canvas:FindFirstChild("Watermark")
			and canvas:FindFirstChild("Reopen") and child:FindFirstChild("State") then
			if child:GetAttribute("Mounted") then
				previous = child
			else
				screen = child
			end
		-- Only the controller included in an editable model owns that layout.
		-- An interrupted standalone launch can leave a partial, hidden copy.
		if script and script.Parent == child then
			screen = child
		elseif child:GetAttribute("MenuRevision") or (child:FindFirstChild("Desktop") and child:FindFirstChild("State")) then
			table.insert(retired,child)
			if child:FindFirstChild("SavedProfiles") then previous = child end
		end
	end
end
screen = screen or create("ScreenGui", nil, "StrafeOneUI")
screen.ResetOnSpawn = false
screen.DisplayOrder = 30
screen.DisplayOrder = 100
screen.IgnoreGuiInset = true
screen.ScreenInsets = Enum.ScreenInsets.None
screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
if not screen:FindFirstChild("Desktop") then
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
	buildLayout(screen)
elseif screen:GetAttribute("MenuRevision") ~= revision or not screen.Desktop.Canvas.Watermark:FindFirstChild("ping") then
	screen.Desktop:Destroy()
	screen.State:Destroy()
	buildLayout(screen)
end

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
local currentSubtab = {visual="enemy", skins="weapons"}
local popup, dropdown, popupAnchor, dropdownAnchor
local waitingBind, bindingShield, gesture
local activeAccent = theme.accent
local accentOpacity = 1
local accentAlphaValue = valueObject(state,"misc_custom_menu_accent_color_1_alpha","NumberValue",255)
local accentFills, accentLabels = {}, {}
local profileData, selectedProfiles = {}, {}
local resetBindings
local inventory = {}
local selectedSkins, selectedFinishes = {}, {}
local bindControl, openGear, openColor, openChoices, updateInventory, updateProfiles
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
	local function range(label,lo,hi,initial)
		local id = key.."_"..slug(label)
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
		check("change player alpha when scoped", key.."_scoped_alpha")
		check("smooth",key.."_smooth")
	elseif kind == "axes" then
		local limit = key == "visual_local_viewmodel_position" and 10 or 180
		for _,axis in ipairs({"x","y","z"}) do range(axis,-limit,limit,0) end
	elseif kind == "reticle" then
		local scope = key == "visual_local_custom_scope"
		width = 248
		if inner then
			local count = scope and 2 or 1
			for index = 1,count do
				local swatch = owner.Parent["Color"..index]
				local pick = button(inner,"Color"..index,px(6+(index-1)*42,y+3),px(35,16))
				field(pick,swatch.BackgroundColor3)
				pick.BackgroundTransparency = swatch.BackgroundTransparency
				pick.Activated:Connect(function() openColor(swatch) end)
			end
			local caption = scope and "horizontal / vertical" or "color"
			text(inner,"Colors",caption,px(6+count*42,y),U(1,-12-count*42,0,22),theme.normal,12)
			y = y+25
		end
		local shapes = scope and {"cross","t","x"} or {"cross","t","x","circle","dot"}
		choice("shape",shapes,"cross")
		if scope then
			range("length (0 = full)",0,800,0,"length")
		else
			range("length",1,64,6)
		end
		range("gap",0,scope and 120 or 48,scope and 12 or 3)
		range("thickness",1,12,scope and 1 or 2)
		check("center dot",key.."_center_dot")
		check("outline",key.."_outline")
		check("fade",key.."_fade")
		check("rgb",key.."_rgb")
		range("animation speed",.1,5,1)
	elseif kind == "fov" then
		local initial = ({visual_local_camera_fov=90,visual_local_scope_fov=40,visual_local_viewmodel_fov=65})[key]
		range("fov",10,120,initial)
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
	target.Size = px(width,height)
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

local manager = pages.settings.Manager
local sessionKey = "StrafeOne.Profiles.v1."..tostring(localPlayer.UserId)
local savedCodes = create("Folder",screen,"SavedProfiles")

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
		assert(key and changes[key] == nil and defaultValues[key] ~= nil)
		changes[key] = decodeSetting(state[key],raw)
		assert(key and changes[key] == nil)
		-- Older profiles may include the retired pages and lens controls.
		if not (key:match("^skins_") or key:match("^visual_local_viewmodel_") or key:match("^visual_local_scope_fov")) then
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
	local old = previous and previous:FindFirstChild("SavedProfiles")
	if old then
		for _,entry in ipairs(old:GetChildren()) do
			if entry:IsA("StringValue") and validProfileName(entry.Name) and pcall(decodeProfile,entry.Value) then
				remember(entry.Name,entry.Value)
			end
		end
		return
	end
	local ok,codes = pcall(function()
		return game:GetService("TeleportService"):GetTeleportSetting(sessionKey)
	end)
	if ok and type(codes) == "table" then
		for name,code in pairs(codes) do
			if validProfileName(name) and pcall(decodeProfile,code) then remember(name,code) end
		end
		table.sort(selectedProfiles)
	end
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
		local stored = pcall(function()
			game:GetService("TeleportService"):SetTeleportSetting(sessionKey,profileData)
		end)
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
			control.Parent.Value.Text = string.format("%.2f",n)
			control.Parent.Value.Text = string.format(format,n)
		end)
		local number = control.Parent.Value
		if number:IsA("TextBox") then
			number.FocusLost:Connect(function()
				local typed = tonumber(number.Text)
				if key == "visual_local_aspect_ratio_ratio" then
					local width,height = number.Text:match("^%s*(%d+)%s*:%s*(%d+)%s*$")
					if width and tonumber(height) > 0 then typed = tonumber(width)/tonumber(height) end
				end
				if typed and typed == typed then value.Value = math.clamp(typed,lo,hi) end
				number.Text = string.format("%.2f",value.Value)
				if typed and typed == typed then
					value.Value = math.clamp(pixels and math.round(typed) or typed,lo,hi)
				end
				number.Text = string.format(format,value.Value)
			end)
		end
		local minus,plus=control.Parent:FindFirstChild("Minus"),control.Parent:FindFirstChild("Plus")
		if minus and plus then
			local step = hi-lo<=5 and .01 or 1
			if key:match("^visual_local_viewmodel_position_") then step = .1 end
			minus.Activated:Connect(function() value.Value=math.clamp(value.Value-step,lo,hi) end)
			plus.Activated:Connect(function() value.Value=math.clamp(value.Value+step,lo,hi) end)
		end
		control.InputBegan:Connect(function(input)
			if not pointerInput(input) then return end
			local function move(pos)
				if not control.Parent then return end
				local fraction = math.clamp((pos.X-control.AbsolutePosition.X)/math.max(1,control.AbsoluteSize.X),0,1)
				local precision = key:match("_seed$") and 1 or 100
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
	listen(runService.PreRender,function()
		if not screen.Enabled or not window.Visible then return end
		local phase = (os.clock()-sessionStarted)*2*math.pi/.72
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
	listen(runService.PreRender, function(deltaTime)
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
	listen(runService.PreRender,function(dt)
		if not hud.Visible then return end
		elapsed=elapsed+dt
		if elapsed>=1/60 then paint(elapsed);elapsed=0 end
	end)
	return keyChanged,clear,cameraInput,resetBindings
end

local hudInput, clearHudInput, cameraInput
hudInput, clearHudInput, cameraInput, resetBindings = startMovementHud()

local function startLocalView(cameraInput)
	local fields = {}
	for _,entry in ipairs(state:GetChildren()) do
		local key = entry.Name:match("^visual_local_(.+)$")
		if key then fields[key] = entry end
	end
	local function option(key)
		return fields[key].Value
	end

	local overlay = frame(surface,"CameraHUD",origin,full)
	local cross = frame(overlay,"Crosshair",U(.5,0,.5,0),origin)
	cross.ZIndex = 2
	cross.Visible = false
	for _,side in ipairs({-1,1}) do
		local offset = side == 1 and 3 or -9
		frame(cross,"Tick",px(-1,offset),px(2,6),white)
		frame(cross,"Tick",px(offset,-1),px(6,2),white)
	local function makeReticle(name,key,dual)
		local root = frame(overlay,name,U(.5,0,.5,0),origin)
		root.Visible = false
		local zoom = create("UIScale",root,"PixelScale",{Scale=1})
		local arms = frame(root,"Arms",origin,origin)
		local parts = {}
		for _,id in ipairs({"Left","Right","Top","Bottom","Dot"}) do
			local part = frame(id == "Dot" and root or arms,id,origin,origin,white)
			border(part,gray(8))
			parts[id] = part
		end
		local dot = parts.Dot
		dot.AnchorPoint = Vector2.new(.5,.5)
		rounded(dot,100)
		local function circle(id,color)
			local ring = frame(root,id,origin,origin)
			ring.AnchorPoint = Vector2.new(.5,.5)
			rounded(ring,100)
			border(ring,color)
			return ring
		end
		local shadow = circle("RingOutline",gray(8))
		local ring = circle("Ring",white)
		dot.ZIndex = 2
		local function get(suffix)
			return option(key.."_"..suffix)
		end
		local dirty = true
		local function invalidate() dirty = true end
		for id,field in pairs(fields) do
			if id:sub(1,#key) == key then field.Changed:Connect(invalidate) end
		end
		stage:GetPropertyChangedSignal("AbsoluteSize"):Connect(invalidate)
		surface.Scale:GetPropertyChangedSignal("Scale"):Connect(invalidate)

		local function layout()
			zoom.Scale = 1/surface.Scale.Scale
			local shape = get("shape")
			local gap = math.round(get("gap"))
			local length = math.round(get("length"))
			local thickness = math.round(get("thickness"))
			local start = -math.floor(thickness/2)
			local outline = get("outline")
			local horizontal,vertical = length,length
			if dual and length == 0 then
				local size = stage.AbsoluteSize
				horizontal,vertical = math.ceil(size.X/2),math.ceil(size.Y/2)
				if shape == "x" then
					horizontal = math.ceil(math.sqrt(horizontal*horizontal+vertical*vertical))
					vertical = horizontal
				end
			end
			arms.Visible = shape ~= "circle" and shape ~= "dot"
			arms.Rotation = shape == "x" and 45 or 0
			parts.Left.Size,parts.Right.Size = px(horizontal,thickness),px(horizontal,thickness)
			parts.Left.Position,parts.Right.Position = px(-gap-horizontal,start),px(gap,start)
			parts.Top.Size,parts.Bottom.Size = px(thickness,vertical),px(thickness,vertical)
			parts.Top.Position,parts.Bottom.Position = px(start,-gap-vertical),px(start,gap)
			parts.Top.Visible = shape ~= "t"
			for _,part in pairs(parts) do part.Border.Enabled = outline end
			dot.Visible = shape == "dot" or get("center_dot")
			local diameter = shape == "dot" and length or thickness+1
			dot.Size = px(diameter,diameter)
			ring.Visible = shape == "circle"
			shadow.Visible = ring.Visible and outline
			local radius = gap+length
			ring.Size = px(2*radius,2*radius)
			shadow.Size = ring.Size
			ring.Border.Thickness = thickness
			shadow.Border.Thickness = thickness+2
		end

		local function paint(part,color,alpha)
			part.BackgroundColor3 = color
			part.BackgroundTransparency = 1-alpha
			part.Border.Transparency = 1-alpha
		end
		local animated = false
		return function(elapsed)
			if not dirty and not animated then return end
			if dirty then
				dirty = false
				root.Visible = option(key)
				animated = root.Visible and (get("rgb") or get("fade"))
				if not root.Visible then return end
				layout()
			end
			local time = elapsed*get("animation_speed")
			local fade = get("fade") and .6+.4*math.cos(time*math.pi) or 1
			local first = get("rgb") and Color3.fromHSV(time/5%1,1,1) or get("color_1")
			local alpha = fade*get("color_1_alpha")/255
			local second,opacity = first,alpha
			if dual then
				second = get("rgb") and Color3.fromHSV((time/5+.5)%1,1,1) or get("color_2")
				opacity = fade*get("color_2_alpha")/255
			end
			paint(parts.Left,first,alpha)
			paint(parts.Right,first,alpha)
			paint(parts.Top,second,opacity)
			paint(parts.Bottom,second,opacity)
			paint(dot,first,alpha)
			ring.Border.Color = first
			ring.Border.Transparency,shadow.Border.Transparency = 1-alpha,1-alpha
		end
	end
	local scope = frame(overlay,"Scope",origin,full)
	scope.ZIndex = 2
	scope.Visible = false
	local horizontal = frame(scope,"Horizontal",U(0,0,.5,0),U(1,0,0,1),white)
	local vertical = frame(scope,"Vertical",U(.5,0,0,0),U(0,1,1,0),white)
	local function drawReticle(aiming)
		scope.Visible = aiming and option("custom_scope")
		cross.Visible = option("force_crosshair") and not scope.Visible
		if not scope.Visible then return end
		horizontal.BackgroundColor3 = option("custom_scope_color_1")
		vertical.BackgroundColor3 = option("custom_scope_color_2")
		horizontal.BackgroundTransparency = 1-option("custom_scope_color_1_alpha")/255
		vertical.BackgroundTransparency = 1-option("custom_scope_color_2_alpha")/255
	end
	local drawScope = makeReticle("Scope","custom_scope",true)
	local drawCross = makeReticle("Crosshair","force_crosshair",false)
	listen(runService.PreRender,function()
		if not screen.Enabled then return end
		local elapsed = os.clock()-sessionStarted
		drawScope(elapsed)
		drawCross(elapsed)
	end)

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
			if object[key] == record.applied then object[key] = record.before end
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
	local function horizontalScale(factor)
		-- The renderer normalizes basis vectors longer than one. Scale Y and Z
		-- together for a wider picture, preserving the vertical projection.
		local depth = math.min(1,1/factor)
		return CFrame.new(0,0,0, math.min(1,factor),0,0, 0,depth,0, 0,0,depth)
	end
	local function applyStretch()
		local size = camera.ViewportSize
		if not option("aspect_ratio") or size.Y <= 0 or size.X <= 0 then
	local function setStretch(factor)
		if factor == 1 or factor < .5 or factor > 2 or nativeStretch == false then
			override(camera,"ViewStretch",nil)
			override(camera,"FieldOfViewMode",nil)
			return 1
			return false
		end
		local factor = size.X/size.Y/option("aspect_ratio_ratio")
		if nativeStretch == nil then
			nativeStretch = pcall(function()
				assert(type(camera.ViewStretch) == "number")
				camera.ViewStretch = camera.ViewStretch
			end)
			if not nativeStretch then return false end
		end
		if nativeStretch and factor >= .5 and factor <= 2 then
			override(camera,"FieldOfViewMode",Enum.FieldOfViewMode.Vertical)
			local target = reverseStretch and 1/factor or factor
			override(camera,"ViewStretch",target)
			-- Some builds expose ViewStretch but keep its value fixed at 1.
			if math.abs(camera.ViewStretch-target) > .0001 then
				override(camera,"ViewStretch",nil)
				override(camera,"FieldOfViewMode",nil)
		local target = reverseStretch and 1/factor or factor
		override(camera,"ViewStretch",target)
		if math.abs(camera.ViewStretch-target) > .0001 then
			-- Older clients expose this property but keep it fixed at one.
			nativeStretch = false
		elseif reverseStretch == nil and math.abs(factor-1) > .01 then
			local frame = camera.CFrame
			local mid = camera:WorldToViewportPoint(frame*Vector3.new(0,0,-10))
			local point = camera:WorldToViewportPoint(frame*Vector3.new(1,1,-10))
			local ratio = math.abs((point.X-mid.X)/(point.Y-mid.Y))
			reverseStretch = math.abs(ratio-1/factor) < math.abs(ratio-factor)
			if math.abs(ratio-(reverseStretch and 1/factor or factor)) > .01 then
				nativeStretch = false
			elseif reverseStretch == nil and math.abs(factor-1) > .01 then
				local sample = camera:WorldToViewportPoint(camera.CFrame*Vector3.new(1,1,-10))
				local width = math.abs(sample.X-size.X/2)
				local height = math.abs(sample.Y-size.Y/2)
				reverseStretch = (width-height)*(factor-1) < 0
				if reverseStretch then override(camera,"ViewStretch",1/factor) end
			elseif reverseStretch then
				override(camera,"ViewStretch",1/factor)
			end
		else
			override(camera,"ViewStretch",nil)
			override(camera,"FieldOfViewMode",nil)
		end
		if (not nativeStretch or factor < .5 or factor > 2) and factor ~= 1 then
			-- Older cameras render the horizontal basis scale directly. Remove it
			-- before the next camera update to keep movement and rotation stable.
		if not nativeStretch then override(camera,"ViewStretch",nil) end
		return nativeStretch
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
		local native = setStretch(factor)
		if not native and factor ~= 1 then
			-- Keep the forward vector unit length: world-space labels, depth
			-- testing and texture LOD all depend on the original camera depth.
			local scaleX,scaleY = math.min(factor,1),math.min(1/factor,1)
			if scaleY < 1 then
				local lens = changes[camera] and changes[camera].FieldOfView
				local current = camera.FieldOfView
				local original = lens and current == lens.applied and lens.before or current
				local tangent = math.tan(math.rad(fov or original)*.5)
				fov = math.deg(2*math.atan(tangent*scaleY))
			end
			baseFrame = camera.CFrame
			camera.CFrame = baseFrame*horizontalScale(factor)
			camera.CFrame = baseFrame*CFrame.new(0,0,0, scaleX,0,0, 0,scaleY,0, 0,0,1)
			stretchedFrame = camera.CFrame
		end
		return factor
	end

	local function fieldOfView(aiming)
		local fov
		if aiming and option("scope_fov") then
			fov = option("scope_fov_fov")
		elseif option("camera_fov") then
			fov = option("camera_fov_fov")
		end
		override(camera,"FieldOfView",fov)
	end

	local layer = create("ViewportFrame",overlay,"Viewmodel",{
		Size=full,Position=origin,BackgroundTransparency=1,BorderSizePixel=0,Visible=false,
		Ambient=Color3.fromRGB(185,185,185),LightColor=white,LightDirection=Vector3.new(-.35,-1,-.65),
	})
	local lens = create("Camera",layer,"Lens",{CFrame=CFrame.new()})
	layer.CurrentCamera = lens
	local actorStyle = "local_player_chams_enable_chams"
	local handStyle = "viewmodel_chams_enable_chams"
	local itemStyle = "weapon_chams_enable_chams"
	local materials = {glow=Enum.Material.Neon,flat=Enum.Material.SmoothPlastic}
	local function appearance(key,hidden)
		if not option(key) then return end
		local secondary = hidden and option(key.."_occluded")
		local swatch = key..(secondary and "_color_2" or "_color_1")
		local material = option(key..(secondary and "_occluded_material" or "_material"))
		return option(swatch),materials[material],1-option(swatch.."_alpha")/255
	end

	-- The transparent layer contains just the local rig. Copy geometry before
	-- parenting it, discarding scripts, joints, sounds and physical behavior.
	local function geometry(source)
		if not source.Archivable then return end
		local copy = source:Clone()
		if not copy then return end
		for _,descendant in ipairs(copy:GetDescendants()) do
			if not (descendant:IsA("DataModelMesh") or descendant:IsA("SurfaceAppearance")
				or descendant:IsA("Decal")) then
				descendant:Destroy()
			end
		end
		copy.Anchored = true
		copy.CanCollide = false
		copy.CanTouch = false
		copy.CanQuery = false
		copy.LocalTransparencyModifier = 0
		copy.Parent = layer
		return copy
	end

	local armOffsets = {[" Arm"]=0,UpperArm=.65,LowerArm=-.25,Hand=-.95}
	local function armPose(part)
		local side = part.Name:match("^Left") and -1 or 1
		local suffix = part.Name:match("^Left(.+)$") or part.Name:match("^Right(.+)$")
		local height = armOffsets[suffix]
		if not height then return end
		return CFrame.new(.83*side,-.76,-1.26)*CFrame.Angles(0,.22*side,0)
			*CFrame.Angles(math.rad(107),0,0)*CFrame.new(0,height,0)
	end

	local function equipped(part)
		return part:FindFirstAncestorOfClass("Tool") ~= nil
	end
	local function findRig()
		for _,model in ipairs(camera:GetChildren()) do
			local key = slug(model.Name)
			if (model:IsA("Model") or model:IsA("Folder")) and
				(key == "viewmodel" or key == "view_model" or key == "arms" or model:GetAttribute("IsViewmodel")) then
				return model
			end
		end
	end

	local originals,copies = {},{}
	local originals = {}
	local function clearParts()
		for _,entry in ipairs(originals) do restore(entry.part) end
		for _,entry in ipairs(copies) do
			restore(entry.source)
			entry.copy:Destroy()
		end
		originals,copies = {},{}
		layer.Visible = false
		originals = {}
	end
	local function mirror(part,pose,style)
		local copy = geometry(part)
		if not copy then return end
		table.insert(copies,{source=part,copy=copy,pose=pose,style=style})
	end
	local function rebuild(drawHands,drawBody)
		clearParts()
		local rig = (drawHands or option(itemStyle)) and findRig()
		if rig then
			for _,part in ipairs(rig:GetDescendants()) do
				if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
					local style = equipped(part) and itemStyle or handStyle
					if drawHands then
						mirror(part,nil,style)
					elseif style == itemStyle then
						table.insert(originals,{part=part,style=itemStyle})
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
		local useAvatar = drawHands and #copies == 0
		if character and (drawBody or useAvatar) then
			for _,part in ipairs(character:GetDescendants()) do
				if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
					if drawBody then
						table.insert(originals,{part=part,style=equipped(part) and itemStyle or actorStyle})
					end
					if useAvatar and part.Parent == character then
						local pose = armPose(part)
						if pose then mirror(part,pose,handStyle) end
					end
				end
			end
		end
	end

	local function shadeBody(fade)
		for _,entry in ipairs(originals) do
			local part = entry.part
			local tint,material,alpha = appearance(entry.style,fade)
			override(part,"Color",tint)
			override(part,"Material",material)
			if fade then alpha = math.max(alpha or 0,.65) end
			override(part,"LocalTransparencyModifier",alpha and alpha > 0 and alpha or nil)
		end
	end
	local function axes(prefix,unit)
		if not option(prefix) then return 0,0,0 end
		return option(prefix.."_x")*unit,option(prefix.."_y")*unit,option(prefix.."_z")*unit
	end
	local function drawModel(cameraFrame,factor)
		layer.Visible = #copies > 0
		if not layer.Visible then return end
		lens.FieldOfView = option("viewmodel_fov") and option("viewmodel_fov_fov") or camera.FieldOfView
		if nativeStretch and not stretchedFrame then
			override(lens,"ViewStretch",reverseStretch and 1/factor or factor)
			lens.CFrame = CFrame.new()
		else
			override(lens,"ViewStretch",nil)
			lens.CFrame = horizontalScale(factor)
		end
		local offset = CFrame.new(axes("viewmodel_position",.1))
		local turn = CFrame.Angles(axes("viewmodel_rotation",math.pi/180))
		local transform = offset*CFrame.new(0,-.6,-1.25)*turn*CFrame.new(0,.6,1.25)
		for _,entry in ipairs(copies) do
			local source,copy = entry.source,entry.copy
			local pose = entry.pose or cameraFrame:ToObjectSpace(source.CFrame)
			local tint,material,alpha = appearance(entry.style,source.Transparency > .5)
			copy.CFrame = transform*pose
			copy.Color = tint or source.Color
			copy.Material = material or source.Material
			copy.Transparency = math.max(source.Transparency,alpha or 0)
			if not entry.pose then override(source,"LocalTransparencyModifier",1) end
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
		restore(lens)
		clearParts()
		for _,link in ipairs(observers) do link:Disconnect() end
		observers = {}
		nativeStretch,reverseStretch = nil,nil
		camera,character = nil,nil
		cross.Visible,scope.Visible = false,false
		dirty = true
	end

	local hadHands,hadBody
	fields[itemStyle].Changed:Connect(function() dirty = true end)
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
		local aiming,third = cameraInput()
		local behind = thirdPerson(camera,third,dt)
		local fade = behind and aiming and option("thirdperson_scoped_alpha")
		local drawBody = fade or option(actorStyle) or option(itemStyle)
		local drawHands = not behind and (option("viewmodel_position") or option("viewmodel_rotation")
			or option("viewmodel_fov") or option(handStyle))
		if dirty or hadHands ~= drawHands or hadBody ~= drawBody then
			rebuild(drawHands,drawBody)
			hadHands,hadBody,dirty = drawHands,drawBody,false
		if dirty or hadBody ~= drawBody then
			clearParts()
			if drawBody then
				collect(character,true)
				collect(camera,false)
			end
			hadBody,dirty = drawBody,false
		end
		local cameraFrame = camera.CFrame
		fieldOfView(aiming)
		local factor = applyStretch()
		drawReticle(aiming)
		applyProjection()
		if drawBody then shadeBody(fade) end
		if drawHands then drawModel(cameraFrame,factor) end
	end

	local renderName = "StrafeOneView_"..tostring(sessionStarted)
	local beforeName = renderName.."_BeforeCamera"
	runService:BindToRenderStep(beforeName,Enum.RenderPriority.Camera.Value-1,clearProjection)
	-- Apply immediately after the camera controller so that screen-space
	-- labels later in this frame see the same projection as the renderer.
	runService:BindToRenderStep(renderName,Enum.RenderPriority.Last.Value-1,render)
	runService:BindToRenderStep(renderName,Enum.RenderPriority.Camera.Value+1,render)
	screen.Destroying:Once(function()
		runService:UnbindFromRenderStep(beforeName)
		runService:UnbindFromRenderStep(renderName)
		resetView()
	end)
end

readProfiles()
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
listen(inputService.TextBoxFocused,clearHudInput)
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
updateInventory()
updateProfiles()
screen.Parent = playerGui
viewportChanged()
startWatermarkReadings()
screen:SetAttribute("Mounted",true)
if previous then previous:Destroy() end
startLocalView(cameraInput)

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
startOptional("camera",startLocalView,cameraInput)
