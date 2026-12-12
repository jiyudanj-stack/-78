--==================================================
-- 银行 + 仓库 + 8个装备卡槽 + 三星级系统
-- LocalScript
--==================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local pg = Player:WaitForChild("PlayerGui")

-- 安全获取 Event
local Event
pcall(function()
    Event = ReplicatedStorage.Events.RemoteFunction.SandboxSpawn
end)

-- 安全获取 GameValues
local GameValues = {}
pcall(function()
    GameValues = require(game:GetService("ReplicatedStorage").Modules.GameValues)
end)

local function isInGame() 
    return GameValues and GameValues.InStage == true 
end
local function isSandbox() 
    return GameValues and GameValues.IsSandbox == true 
end

--==================================================
-- 沙盒菜单隐藏逻辑
--==================================================
local bs = pg:FindFirstChild("BattleScreen")
local SandboxMenuBackup = nil

local function killSandboxMenuButton()
    if not isInGame() then return false end
    if not bs or not bs.Parent then bs = pg:FindFirstChild("BattleScreen") end
    if not bs then return false end
    
    local menu = bs:FindFirstChild("Menu")
    if menu then
        SandboxMenuBackup = { clone = menu:Clone(), parent = menu.Parent }
        menu:Destroy()
    end
    local sm = bs:FindFirstChild("SpawnMenu")
    if sm and sm:IsA("GuiObject") then sm.Visible = false end
    return true
end

local function restoreSandboxMenuButton()
    local b = SandboxMenuBackup
    if b and b.clone and b.parent and b.parent.Parent then
        b.clone.Parent = b.parent
        SandboxMenuBackup = nil
        return true
    end
    return false
end

killSandboxMenuButton()

task.spawn(function()
    while pg and pg.Parent do
        if not bs or not bs.Parent then bs = pg:FindFirstChild("BattleScreen") end
        if bs then
            if isInGame() then
                if bs:FindFirstChild("Menu") then killSandboxMenuButton() end
                local sm = bs:FindFirstChild("SpawnMenu")
                if sm and sm:IsA("GuiObject") and sm.Visible then sm.Visible = false end
            elseif SandboxMenuBackup then
                restoreSandboxMenuButton()
            end
        end
        task.wait(0.3)
    end
end)

local IsPC = UserInputService.KeyboardEnabled and not UserInputService.TouchEnabled

--==================================================
-- 银行数据
--==================================================

local Money = 600
local Level = 0
local MaxMoney = 70000
local MaxLevel = 9
local Running = false 

local UpgradeCosts = {
440,880,1320,1760,2200,
2640,3080,3520,3960
}

--==================================================
-- 队伍人数统计
--==================================================
local SquadCount = 0
local SquadMembers = {}

--==================================================
-- 星级系统
--==================================================

local StarLevel = 1

local StarMultipliers = {
[1] = 1,
[2] = 3,
[3] = 6
}

local StarButtons = {}

local function GetUnitPrice(unit)
return unit.Price
end

local function GetScaledArgs(unit)
local args = {}

for key,value in pairs(unit.Args or {}) do
    args[key] = value
end

local multiplier = StarMultipliers[StarLevel]

if args.Health ~= nil then
    args.Health = args.Health * multiplier
end

if args.Damage ~= nil then
    args.Damage = args.Damage * multiplier
end

return args

end

local function UpdateStars()
for i,button in ipairs(StarButtons) do
button.AutoButtonColor = not Running
button.Active = not Running

if i == StarLevel then
        button.BackgroundTransparency = 0
        button.BorderSizePixel = 2
    else
        button.BackgroundTransparency = 0.45
        button.BorderSizePixel = 0
    end

    if Running then
        button.TextTransparency = 0.35
    else
        button.TextTransparency = 0
    end
end

end

--==================================================
-- 按键设置
--==================================================

local SlotKeys = {1,2,3,4,5,6,7,8}

local SlotKeyCodes = {
[1] = Enum.KeyCode.One,
[2] = Enum.KeyCode.Two,
[3] = Enum.KeyCode.Three,
[4] = Enum.KeyCode.Four,
[5] = Enum.KeyCode.Five,
[6] = Enum.KeyCode.Six,
[7] = Enum.KeyCode.Seven,
[8] = Enum.KeyCode.Eight
}

--==================================================
-- 单位数据
--==================================================

local Units = {
-- 普通
{Name="真理鹈鹕",ID=151,Rank="B",Amount=8,Price=20000,Cooldown=200,Image=102009551876604,Category="普通",Args={Health=10000,Damage=2000}},
{Name="生化人棍棒战斗",ID=109,Rank="B",Amount=8,Price=10000,Cooldown=100,Image=81963847967960,Category="普通",Args={Health=2800,Damage=95}},
{Name="黑暗轰炸机战士",ID=22,Rank="B",Amount=4,Price=1000,Cooldown=25,Image=93022672755160,Category="普通",Args={Health=30,Damage=150}},
{Name="魔法生成器",ID=24,Rank="B",Amount=4,Price=1600,Cooldown=50,Image=101930259026845,Category="普通",Args={Health=300,Damage=20}},
{Name="爱国者弹头",ID=108,Rank="B",Amount=8,Price=15000,Cooldown=300,Image=71963794967775,Category="普通",Args={Health=4000,Damage=100}},

-- 僵尸
{Name="保持微笑",ID=144,Rank="A",Amount=2,Price=1000,Cooldown=35,Image=134391460910247,Category="僵尸",Args={Health=600}},
{Name="披萨",ID=136,Rank="A",Amount=2,Price=500,Cooldown=50,Image=76810868926793,Category="僵尸",Args={Health=400,Damage=50}},
{Name="保护僵尸",ID=135,Rank="A",Amount=2,Price=900,Cooldown=70,Image=117471233334728,Category="僵尸",Args={Health=300,Damage=20}},
{Name="双毒剑",ID=130,Rank="B",Amount=4,Price=300,Cooldown=16,Image=137473628664504,Category="僵尸",Args={Health=100,Damage=60}},
{Name="软骨",ID=131,Rank="B",Amount=4,Price=600,Cooldown=15,Image=139690196499289,Category="僵尸",Args={Health=200,Damage=20}},
{Name="查迪",ID=132,Rank="B",Amount=4,Price=450,Cooldown=32,Image=78231041706891,Category="僵尸",Args={Health=150,Damage=0}},
{Name="鱼伙伴",ID=135,Rank="B",Amount=10,Price=900,Cooldown=30,Image=72390765352885,Category="僵尸",Args={Health=300,Damage=20}},
{Name="送货伙伴",ID=136,Rank="B",Amount=4,Price=1200,Cooldown=60,Image=122013823024945,Category="僵尸",Args={Health=400,Damage=50}},
{Name="骑自行车的人",ID=138,Rank="B",Amount=4,Price=1000,Cooldown=37,Image=126505147221066,Category="僵尸",Args={Health=150,Damage=25}},
{Name="恐怖",ID=139,Rank="B",Amount=4,Price=1000,Cooldown=3,Image=103037773753471,Category="僵尸",Args={Health=60,Damage=10}},
{Name="被困住",ID=142,Rank="B",Amount=4,Price=1200,Cooldown=25,Image=118316574317495,Category="僵尸",Args={Health=100,Damage=30}},
{Name="嫁接",ID=144,Rank="B",Amount=4,Price=300,Cooldown=13,Image=125219292542460,Category="僵尸",Args={Health=100,Damage=30}},
{Name="树枝状",ID=145,Rank="B",Amount=4,Price=600,Cooldown=25,Image=139652900337511,Category="僵尸",Args={Health=200,Damage=30}},
{Name="埃德蒙",ID=148,Rank="B",Amount=4,Price=6000,Cooldown=180,Image=91204855646428,Category="僵尸",Args={Health=2000,Damage=120}},
{Name="士官",ID=137,Rank="B",Amount=5,Price=10000,Cooldown=800,Image=120579122629718,Category="僵尸",Args={Health=5000,Damage=40}},
{Name="Gamek1D",ID=143,Rank="B",Amount=5,Price=8000,Cooldown=900,Image=100259324607587,Category="僵尸",Args={Health=4000,Damage=100}},
{Name="死亡者",ID=149,Rank="B",Amount=2,Price=70000,Cooldown=math.huge,Image=134478473605813,Category="僵尸",Args={Health=60000,Damage=600}},

-- 天使
{Name="诺曼",ID=104,Rank="B",Amount=2,Price=2000,Cooldown=15,Image=76163313488934,Category="天使",Args={Health=650,Damage=80}},
{Name="审判",ID=115,Rank="B",Amount=6,Price=2000,Cooldown=50,Image=76008989733506,Category="天使",Args={Health=300,Damage=60}},
{Name="克罗诺斯",ID=122,Rank="B",Amount=5,Price=22500,Cooldown=600,Image=125817598848664,Category="天使",Args={Health=3000,Damage=50}},
{Name="Pwnsalot",ID=101,Rank="B",Amount=5,Price=1200,Cooldown=15,Image=100746586925732,Category="天使",Args={Health=80,Damage=100}},
{Name="斯温伯恩",ID=141,Rank="A",Amount=2,Price=300,Cooldown=15,Image=95131874018607,Category="天使",Args={Health=168}},
{Name="维京人",ID=104,Rank="A",Amount=4,Price=2000,Cooldown=15,Image=132758376686081,Category="天使",Args={Health=200,Damage=50}},
{Name="双幽灵行者",ID=134,Rank="B",Amount=4,Price=300,Cooldown=32,Image=106644788903002,Category="天使",Args={Health=50,Damage=111}},
{Name="阿尔杰农",ID=141,Rank="B",Amount=4,Price=333,Cooldown=28,Image=70483559714743,Category="天使",Args={Health=111,Damage=111}},
{Name="风之力",ID=99,Rank="A",Amount=5.5,Price=300,Cooldown=9,Image=89191283969974,Category="天使",Args={Health=60,Damage=15}},
{Name="飞行",ID=100,Rank="A",Amount=5.5,Price=600,Cooldown=7,Image=93817023702830,Category="天使",Args={Health=40,Damage=10}},
{Name="骑士",ID=101,Rank="A",Amount=5.5,Price=800,Cooldown=19,Image=119413282549790,Category="天使",Args={Health=120,Damage=100}},
{Name="空中笨蛋",ID=102,Rank="A",Amount=5.5,Price=600,Cooldown=38,Image=111144189385725,Category="天使",Args={Health=60,Damage=15}},
{Name="怒火",ID=112,Rank="A",Amount=5.5,Price=300,Cooldown=12,Image=118459459202392,Category="天使",Args={Health=70,Damage=30}},
{Name="格斗高手",ID=113,Rank="A",Amount=5.5,Price=1000,Cooldown=33,Image=92441964055276,Category="天使",Args={Health=60,Damage=10}},
{Name="歌手",ID=114,Rank="A",Amount=5.5,Price=2000,Cooldown=60,Image=71997060930862,Category="天使",Args={Health=30,Damage=0}},
{Name="判断",ID=115,Rank="A",Amount=5.5,Price=600,Cooldown=35,Image=88870050708549,Category="天使",Args={Health=300,Damage=60}},
{Name="灯标",ID=119,Rank="A",Amount=5.5,Price=600,Cooldown=47,Image=140312283548461,Category="天使",Args={Health=150,Damage=0}},

-- 死亡
{Name="McBlast",ID=116,Rank="B",Amount=4,Price=300,Cooldown=30,Image=83665706736688,Category="死亡",Args={Health=60,Damage=20}},
{Name="粉碎机",ID=121,Rank="B",Amount=4,Price=8000,Cooldown=800,Image=132780898159572,Category="死亡",Args={Health=4000,Damage=1000}},
{Name="极限",ID=72,Rank="B",Amount=4,Price=20000,Cooldown=500,Image=90530027731674,Category="死亡",Args={Health=3000,Damage=40}},
{Name="巨魔袭击",ID=105,Rank="B",Amount=4,Price=200,Cooldown=25,Image=119281801828499,Category="死亡",Args={Health=40,Damage=60}},
{Name="束缚状态",ID=69,Rank="B",Amount=4,Price=1200,Cooldown=20,Image=90355776344408,Category="死亡",Args={Health=40,Damage=100}},
{Name="双黑暗之心",ID=54,Rank="B",Amount=10,Price=300,Cooldown=10,Image=90816086906198,Category="死亡",Args={Health=50,Damage=20}},
{Name="贝蒂",ID=56,Rank="B",Amount=10,Price=300,Cooldown=15,Image=112152174802483,Category="死亡",Args={Health=60,Damage=30}},
{Name="血角",ID=65,Rank="B",Amount=10,Price=800,Cooldown=20,Image=73907201693668,Category="死亡",Args={Health=200,Damage=30}},
{Name="原子",ID=118,Rank="B",Amount=10,Price=500,Cooldown=20,Image=72643510567320,Category="死亡",Args={Health=50}},
{Name="顶级",ID=94,Rank="B",Amount=10,Price=1000,Cooldown=25,Image=103544184383951,Category="死亡",Args={Health=50,Damage=10}},
{Name="闪耀",ID=92,Rank="B",Amount=2,Price=400,Cooldown=20,Image=78409354291455,Category="死亡",Args={Health=40,Damage=10}},
{Name="弹头",ID=70,Rank="B",Amount=4,Price=1000,Cooldown=100,Image=98839631179168,Category="死亡",Args={Health=400,Damage=100}},
{Name="边缘之主",ID=91,Rank="B",Amount=4,Price=300,Cooldown=5,Image=76479036833202,Category="死亡",Args={Health=120,Damage=65}},

-- 地狱
{Name="地狱",ID=39,Rank="B",Amount=8,Price=2000,Cooldown=50,Image=113366045982105,Category="地狱",Args={Health=600,Damage=20}},
{Name="天才",ID=89,Rank="B",Amount=4,Price=1200,Cooldown=60,Image=139624564209954,Category="地狱",Args={Health=60}},
{Name="疯狂化学家",ID=60,Rank="B",Amount=4,Price=3000,Cooldown=100,Image=134686338431581,Category="地狱",Args={Health=200,Damage=75}},
{Name="Speeddemon",ID=150,Rank="B",Amount=4,Price=2400,Cooldown=70,Image=73440841269995,Category="地狱",Args={Health=100,Damage=60}},
{Name="盾牌战士",ID=29,Rank="B",Amount=4,Price=300,Cooldown=30,Image=87500073270346,Category="地狱",Args={Health=90,Damage=0}},
{Name="吉他英雄",ID=35,Rank="B",Amount=4,Price=2000,Cooldown=100,Image=117913123207840,Category="地狱",Args={Health=60}},
{Name="地狱火",ID=40,Rank="B",Amount=4,Price=12000,Cooldown=500,Image=95516325060350,Category="地狱",Args={Health=6000,Damage=20}},
{Name="雇佣兵",ID=32,Rank="B",Amount=5,Price=300,Cooldown=10,Image=121186955802358,Category="地狱",Args={Health=60,Damage=6}},
{Name="瓶装",ID=88,Rank="B",Amount=8,Price=600,Cooldown=15,Image=109161080608846,Category="地狱",Args={Health=80,Damage=15}}
}

--==================================================
-- 卡槽数据
--==================================================

local Slots = {}
local SlotCards = {}
local WarehouseCards = {}
local SelectedUnit = nil

for i=1,8 do
Slots[i] = {Unit=nil}
end

--==================================================
-- GUI
--==================================================

local Gui = Instance.new("ScreenGui")
Gui.Name = "BankAndInventory"
Gui.ResetOnSpawn = false
Gui.IgnoreGuiInset = true
Gui.DisplayOrder = 999999
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Global
Gui.Parent = Player:WaitForChild("PlayerGui")

-- 右上角队伍人数 UI
local SquadUI = Instance.new("TextLabel")
SquadUI.Name = "SquadUI"
SquadUI.Size = UDim2.new(0, 180, 0, 22)
SquadUI.Position = UDim2.new(1, -190, 0, 15)
SquadUI.BackgroundTransparency = 1
SquadUI.TextColor3 = Color3.fromRGB(0, 255, 100)
SquadUI.TextStrokeTransparency = 0.3
SquadUI.TextXAlignment = Enum.TextXAlignment.Right
SquadUI.Text = "队伍人数：0"
SquadUI.Font = Enum.Font.GothamBold
SquadUI.TextSize = 16
SquadUI.ZIndex = 100000
SquadUI.Parent = Gui

local function UpdateSquadCount()
    SquadUI.Text = "队伍人数：" .. SquadCount
end

local function Corner(obj,radius)
local c = Instance.new("UICorner")
c.CornerRadius = UDim.new(0,radius or 7)
c.Parent = obj
end

local function Button(parent,name,text,size,pos,z)
local b = Instance.new("TextButton")
b.Name = name
b.Size = size
b.Position = pos
b.BackgroundColor3 = Color3.fromRGB(45,45,45)
b.TextColor3 = Color3.new(1,1,1)
b.Text = text
b.TextScaled = true
b.Font = Enum.Font.GothamBold
b.BorderSizePixel = 0
b.ZIndex = z or 100
b.Parent = parent
Corner(b,7)
return b
end

local function Label(parent,name,text,size,pos,z)
local l = Instance.new("TextLabel")
l.Name = name
l.Size = size
l.Position = pos
l.BackgroundTransparency = 1
l.TextColor3 = Color3.new(1,1,1)
l.Text = text
l.TextScaled = true
l.Font = Enum.Font.GothamBold
l.ZIndex = z or 100
l.Parent = parent
return l
end

--==================================================
-- 银行界面
--==================================================

local Bank = Instance.new("Frame")
Bank.Name = "Bank"
Bank.Size = UDim2.new(0,230,0,155)
Bank.Position = UDim2.new(0,15,0,45)
Bank.BackgroundColor3 = Color3.fromRGB(20,20,20)
Bank.BorderSizePixel = 0
Bank.ZIndex = 100
Bank.Parent = Gui
Corner(Bank,10)

Label(Bank,"Title","银行",
UDim2.new(1,0,0,30),
UDim2.new(0,0,0,3))

local MoneyLabel = Label(Bank,"Money","资金：600",
UDim2.new(1,-10,0,28),
UDim2.new(0,5,0,35))

local LevelLabel = Label(Bank,"Level","等级：0",
UDim2.new(1,-10,0,25),
UDim2.new(0,5,0,65))

local UpgradeButton = Button(Bank,"Upgrade","升级银行",
UDim2.new(0.94,0,0,35),
UDim2.new(0.03,0,0,105))

local function UpdateMoney()
MoneyLabel.Text = "资金："..math.floor(Money)
LevelLabel.Text = "等级："..Level

if Level >= MaxLevel then
    UpgradeButton.Text = "等级已满"
else
    UpgradeButton.Text = "升级："..UpgradeCosts[Level+1]
end

end

--==================================================
-- 主按钮
--==================================================

local WarehouseButton = Button(Gui,"WarehouseButton","仓库",
UDim2.new(0,85,0,38),
UDim2.new(1,-95,0,90))

--==================================================
-- 卡槽区域：4列2行
--==================================================

local SlotArea = Instance.new("Frame")
SlotArea.Name = "EquipmentSlots"
SlotArea.Size = UDim2.new(0.54,0,0,112)
SlotArea.Position = UDim2.new(0.5,0,1,-115)
SlotArea.AnchorPoint = Vector2.new(0.5,0)
SlotArea.BackgroundTransparency = 1
SlotArea.ZIndex = 100
SlotArea.Parent = Gui

local SlotGrid = Instance.new("UIGridLayout")
SlotGrid.CellSize = UDim2.new(0.235,0,0,48)
SlotGrid.CellPadding = UDim2.new(0.01,0,0,6)
SlotGrid.FillDirectionMaxCells = 4
SlotGrid.SortOrder = Enum.SortOrder.LayoutOrder
SlotGrid.HorizontalAlignment = Enum.HorizontalAlignment.Center
SlotGrid.VerticalAlignment = Enum.VerticalAlignment.Center
SlotGrid.Parent = SlotArea

--==================================================
-- 冷却
--==================================================

local function GetRemaining(unit)
if not unit or not unit.Last then
return 0
end

return math.max(0,unit.Cooldown-(os.clock()-unit.Last))

end

local function UpdateSlots()
for i,data in ipairs(SlotCards) do
local unit = Slots[i].Unit

if unit then
        data.Icon.Image = "rbxassetid://"..unit.Image
        data.Icon.Visible = true
        data.NameText.Text = unit.Name
        data.NameText.Visible = true
        data.PriceText.Text = "$"..GetUnitPrice(unit)
        data.PriceText.Visible = true

        local remaining = GetRemaining(unit)

        if remaining > 0 then
            data.CooldownMask.Visible = true
            
            local progress = math.clamp(1 - (remaining / unit.Cooldown), 0, 1)
            data.CooldownFill.Size = UDim2.new(1, 0, progress, 0)
            data.CooldownFill.Position = UDim2.new(0, 0, 1 - progress, 0)
            
            data.CooldownText.Text = tostring(math.ceil(remaining))
            data.CooldownText.Visible = true
        else
            data.CooldownMask.Visible = false
        end
        
        if Running and Money >= GetUnitPrice(unit) then
            data.Border.Color = Color3.fromRGB(0, 190, 220)
            data.Border.Thickness = 2
        else
            data.Border.Color = Color3.fromRGB(0, 70, 90)
            data.Border.Thickness = 1
        end
        
    else
        data.Icon.Image = "rbxassetid://86734651797119"
        data.Icon.Visible = true
        data.NameText.Visible = false
        data.PriceText.Visible = false
        data.CooldownMask.Visible = false
        
        data.Border.Color = Color3.fromRGB(0, 190, 220)
        data.Border.Thickness = 2
    end
end

end
--==================================================
-- 仓库界面
--==================================================

local Warehouse = Instance.new("Frame")
Warehouse.Name = "WarehousePanel"
Warehouse.Size = UDim2.new(0,370,0,420)
Warehouse.Position = UDim2.new(0.5,-185,0.5,-210)
Warehouse.BackgroundColor3 = Color3.fromRGB(20,20,20)
Warehouse.BorderSizePixel = 0
Warehouse.Visible = false
Warehouse.ZIndex = 120
Warehouse.Parent = Gui
Corner(Warehouse,10)

local WarehouseScale = Instance.new("UIScale")
WarehouseScale.Scale = 1
WarehouseScale.Parent = Warehouse

Label(Warehouse,"Title","单位仓库",
UDim2.new(0.7,0,0,35),
UDim2.new(0,5,0,3),121)

local CloseButton = Button(Warehouse,"Close","X",
UDim2.new(0,35,0,30),
UDim2.new(1,-42,0,5),130)

CloseButton.MouseButton1Click:Connect(function()
Warehouse.Visible = false
end)

WarehouseButton.MouseButton1Click:Connect(function()
Warehouse.Visible = not Warehouse.Visible
end)

--==================================================
-- 仓库缩放
--==================================================

local ScaleButton = Button(Warehouse,"ScaleButton","−",
UDim2.new(0,32,0,30),
UDim2.new(1,-80,0,5),130)

local IsSmall = false

ScaleButton.MouseButton1Click:Connect(function()
IsSmall = not IsSmall
WarehouseScale.Scale = IsSmall and 0.75 or 1
ScaleButton.Text = IsSmall and "+" or "−"
end)

--==================================================
-- 仓库拖拽
--==================================================

local DragBar = Instance.new("TextButton")
DragBar.Name = "DragBar"
DragBar.Size = UDim2.new(1,-120,0,38)
DragBar.BackgroundTransparency = 1
DragBar.Text = ""
DragBar.AutoButtonColor = false
DragBar.Active = true
DragBar.ZIndex = 125
DragBar.Parent = Warehouse

local Dragging = false
local DragStart
local StartPosition
local DragInput

DragBar.InputBegan:Connect(function(input)
if input.UserInputType == Enum.UserInputType.MouseButton1
or input.UserInputType == Enum.UserInputType.Touch then
Dragging = true
DragStart = input.Position
StartPosition = Warehouse.Position
DragInput = input
end
end)

UserInputService.InputChanged:Connect(function(input)
if not Dragging then return end

if input.UserInputType == Enum.UserInputType.MouseMovement
or input.UserInputType == Enum.UserInputType.Touch then
    local delta = input.Position-DragStart

    Warehouse.Position = UDim2.new(
        StartPosition.X.Scale,
        StartPosition.X.Offset+delta.X,
        StartPosition.Y.Scale,
        StartPosition.Y.Offset+delta.Y
    )
end

end)

UserInputService.InputEnded:Connect(function(input)
if input == DragInput
or input.UserInputType == Enum.UserInputType.MouseButton1 then
Dragging = false
DragInput = nil
end
end)

--==================================================
-- 仓库列表
--==================================================

local Scroll = Instance.new("ScrollingFrame")
Scroll.Name = "UnitList"
Scroll.Size = UDim2.new(1,-12,1,-120)
Scroll.Position = UDim2.new(0,6,0,113)
Scroll.BackgroundColor3 = Color3.fromRGB(30,30,30)
Scroll.BorderSizePixel = 0
Scroll.ScrollBarThickness = 6
Scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
Scroll.CanvasSize = UDim2.new(0,0,0,0)
Scroll.ZIndex = 121
Scroll.Parent = Warehouse
Corner(Scroll,7)

local WarehouseGrid = Instance.new("UIGridLayout")
WarehouseGrid.CellSize = UDim2.new(0,75,0,75)
WarehouseGrid.CellPadding = UDim2.new(0,7,0,7)
WarehouseGrid.SortOrder = Enum.SortOrder.LayoutOrder
WarehouseGrid.Parent = Scroll

local EmptyLabel = Label(Warehouse,"Empty","没有符合条件的单位",
UDim2.new(1,-20,0,50),
UDim2.new(0,10,0,250),140)

EmptyLabel.Visible = false

--==================================================
-- 分类筛选（必须先声明）
--==================================================

local Categories = {
"全部","普通","地狱","死亡","天使","僵尸"
}

local CurrentCategory = "全部"
local CurrentRank = "全部"

local CategoryFrame = Instance.new("Frame")
CategoryFrame.Size = UDim2.new(1,-10,0,32)
CategoryFrame.Position = UDim2.new(0,5,0,42)
CategoryFrame.BackgroundTransparency = 1
CategoryFrame.ZIndex = 121
CategoryFrame.Parent = Warehouse

local CategoryGrid = Instance.new("UIGridLayout")
CategoryGrid.CellSize = UDim2.new(1/6,-3,1,0)
CategoryGrid.CellPadding = UDim2.new(0,2,0,0)
CategoryGrid.Parent = CategoryFrame

local CategoryButtons = {}

local RankFrame = Instance.new("Frame")
RankFrame.Size = UDim2.new(1,-10,0,30)
RankFrame.Position = UDim2.new(0,5,0,78)
RankFrame.BackgroundTransparency = 1
RankFrame.ZIndex = 121
RankFrame.Parent = Warehouse

local RankA = Button(RankFrame,"RankA","A",
UDim2.new(0.5,-3,1,0),
UDim2.new(0,0,0,0),122)

local RankB = Button(RankFrame,"RankB","B",
UDim2.new(0.5,-3,1,0),
UDim2.new(0.5,3,0,0),122)

--==================================================
-- 装备检测
--==================================================

local function IsUnitEquipped(unit)
for _,slot in ipairs(Slots) do
if slot.Unit == unit then
return true
end
end
return false
end

--==================================================
-- 更新仓库
--==================================================

local function UpdateWarehouse()
for _,card in ipairs(WarehouseCards) do
card:Destroy()
end

table.clear(WarehouseCards)

local count = 0

for _,unit in ipairs(Units) do
    local categoryMatch =
        CurrentCategory == "全部"
        or unit.Category == CurrentCategory

    local rankMatch =
        CurrentRank == "全部"
        or unit.Rank == CurrentRank

    if categoryMatch and rankMatch then
        count += 1

        local equipped = IsUnitEquipped(unit)

        local card = Button(Scroll,unit.Name,"",
            UDim2.new(0,75,0,75),
            UDim2.new(0,0,0,0),122)

        local icon = Instance.new("ImageLabel")
        icon.Name = "UnitImage"
        icon.Size = UDim2.new(1,0,1,0)
        icon.BackgroundTransparency = 1
        icon.Image = "rbxassetid://"..unit.Image
        icon.ScaleType = Enum.ScaleType.Fit
        icon.ZIndex = 123
        icon.Parent = card
        Corner(icon,8)

        if equipped then
            card.BackgroundColor3 = Color3.fromRGB(65,65,65)

            local mask = Instance.new("Frame")
            mask.Size = UDim2.new(1,0,1,0)
            mask.BackgroundColor3 = Color3.new(0,0,0)
            mask.BackgroundTransparency = 0.45
            mask.BorderSizePixel = 0
            mask.ZIndex = 125
            mask.Parent = card
            Corner(mask,8)

            Label(mask,"Equipped","已装备",
                UDim2.new(1,0,0,25),
                UDim2.new(0,0,0.5,-12),126)
        end

        if SelectedUnit == unit then
            local stroke = Instance.new("UIStroke")
            stroke.Color = Color3.fromRGB(255,220,0)
            stroke.Thickness = 3
            stroke.Parent = card
        end

        card.MouseButton1Click:Connect(function()
            if Running then return end
            if IsUnitEquipped(unit) then return end

            SelectedUnit = unit
            UpdateWarehouse()
        end)

        table.insert(WarehouseCards,card)
    end
end

EmptyLabel.Visible = count == 0
Scroll.CanvasPosition = Vector2.new(0,0)
end

--==================================================
-- 分类按钮
--==================================================

for _,category in ipairs(Categories) do
local button = Button(CategoryFrame,category,category,
UDim2.new(1,0,1,0),
UDim2.new(0,0,0,0),122)

CategoryButtons[category] = button

button.MouseButton1Click:Connect(function()
    CurrentCategory = category

    for name,other in pairs(CategoryButtons) do
        other.BackgroundColor3 =
            name == category
            and Color3.fromRGB(40,130,70)
            or Color3.fromRGB(45,45,45)
    end

    UpdateWarehouse()
end)
end

CategoryButtons["全部"].BackgroundColor3 =
Color3.fromRGB(40,130,70)

--==================================================
-- A / B 筛选
--==================================================

RankA.MouseButton1Click:Connect(function()
CurrentRank = CurrentRank == "A" and "全部" or "A"

RankA.BackgroundColor3 =
    CurrentRank == "A"
    and Color3.fromRGB(40,130,70)
    or Color3.fromRGB(45,45,45)

RankB.BackgroundColor3 = Color3.fromRGB(45,45,45)

UpdateWarehouse()
end)

RankB.MouseButton1Click:Connect(function()
CurrentRank = CurrentRank == "B" and "全部" or "B"

RankB.BackgroundColor3 =
    CurrentRank == "B"
    and Color3.fromRGB(40,130,70)
    or Color3.fromRGB(45,45,45)

RankA.BackgroundColor3 = Color3.fromRGB(45,45,45)

UpdateWarehouse()
end)

--==================================================
-- 召唤单位 (带人数统计和0.1s静默检测)
--==================================================

local function SummonUnit(unit)
if not Running or not unit then return end
if GetRemaining(unit) > 0 then return end

local summonPrice = GetUnitPrice(unit)
if Money < summonPrice then return end

Money -= summonPrice
unit.Last = os.clock()

UpdateMoney()
UpdateSlots()

task.spawn(function()
    local existingModels = {}
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("Model") then existingModels[obj] = true end
    end

    local success,err = pcall(function()
        Event:InvokeServer("Enemy", unit.ID, unit.Rank, unit.Amount, GetScaledArgs(unit))
    end)

    if not success then
        warn("召唤失败：",err)
        return
    end

    task.wait(0.5)

    local newModels = {}
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("Model") and not existingModels[obj] then
            if obj:FindFirstChildOfClass("Humanoid") then table.insert(newModels, obj) end
        end
    end

    for _, model in ipairs(newModels) do
        SquadCount += 1
        UpdateSquadCount()

        table.insert(SquadMembers, model)
        
        task.spawn(function()
            local hum = model:FindFirstChildOfClass("Humanoid")
            while model and model.Parent and hum and hum.Health > 0 do 
                task.wait(0.1)
            end
            
            if SquadMembers then
                local idx = table.find(SquadMembers, model)
                if idx then
                    table.remove(SquadMembers, idx)
                    SquadCount = math.max(0, SquadCount - 1)
                    UpdateSquadCount()
                end
            end
        end)
    end
end)
end

--==================================================
-- 卡槽操作
--==================================================

local function ActivateSlot(i)
if not Running then

if SelectedUnit then
        for slotIndex,slot in ipairs(Slots) do
            if slotIndex ~= i and slot.Unit == SelectedUnit then
                return
            end
        end

        Slots[i].Unit = SelectedUnit
        SelectedUnit = nil

        UpdateSlots()
        UpdateWarehouse()
        return
    end

    if Slots[i].Unit then
        Slots[i].Unit = nil
        UpdateSlots()
        UpdateWarehouse()
    end

    return
end

SummonUnit(Slots[i].Unit)
end

--==================================================
-- 创建8个卡槽
--==================================================

for i=1,8 do
local card = Button(SlotArea,"Slot"..i,"",
UDim2.new(0,0,0,0),
UDim2.new(0,0,0,0),101)

card.LayoutOrder = i
card.BackgroundColor3 = Color3.fromRGB(20,35,50)

-- 去掉卡槽圆角
local corner = card:FindFirstChildOfClass("UICorner")
if corner then corner:Destroy() end

local border = Instance.new("UIStroke")
border.Color = Color3.fromRGB(0,190,220)
border.Thickness = 2
border.Parent = card

local icon = Instance.new("ImageLabel")
icon.Name = "Icon"
icon.Size = UDim2.new(1,0,1,0)
icon.BackgroundTransparency = 1
icon.ScaleType = Enum.ScaleType.Crop
icon.Visible = true
icon.Image = "rbxassetid://86734651797119"
icon.ZIndex = 102
icon.Parent = card

local nameText = Label(card,"NameText","",
    UDim2.new(1,0,0,15),
    UDim2.new(0,0,0,0),107)
nameText.BackgroundColor3 = Color3.fromRGB(0,0,0)
nameText.BackgroundTransparency = 0.25
nameText.TextColor3 = Color3.new(1,1,1)
nameText.Visible = false

local priceText = Instance.new("TextLabel")
priceText.Name = "PriceText"
priceText.Size = UDim2.new(1,0,0,18)
priceText.Position = UDim2.new(0,0,1,-18)
priceText.BackgroundColor3 = Color3.fromRGB(0,0,0)
priceText.BackgroundTransparency = 0.2
priceText.TextColor3 = Color3.fromRGB(255,190,35)
priceText.TextStrokeTransparency = 0
priceText.TextScaled = true
priceText.Font = Enum.Font.GothamBold
priceText.ZIndex = 107
priceText.Visible = false
priceText.Parent = card

local cooldownMask = Instance.new("Frame")
cooldownMask.Name = "CooldownMask"
cooldownMask.Size = UDim2.new(1,0,1,0)
cooldownMask.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
cooldownMask.BackgroundTransparency = 0.5
cooldownMask.BorderSizePixel = 0
cooldownMask.ClipsDescendants = true
cooldownMask.Visible = false
cooldownMask.ZIndex = 104
cooldownMask.Parent = card

local cooldownFill = Instance.new("Frame")
cooldownFill.Name = "CooldownFill"
cooldownFill.Size = UDim2.new(1, 0, 0, 0)
cooldownFill.Position = UDim2.new(0, 0, 1, 0)
cooldownFill.BackgroundColor3 = Color3.fromRGB(30, 150, 255)
cooldownFill.BackgroundTransparency = 0.1
cooldownFill.BorderSizePixel = 0
cooldownFill.ZIndex = 105
cooldownFill.Parent = cooldownMask

local fillGradient = Instance.new("UIGradient")
fillGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(100, 200, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(30, 120, 220))
})
fillGradient.Rotation = 90
fillGradient.Parent = cooldownFill

local cooldownText = Label(cooldownMask,"CooldownText","",
    UDim2.new(1,0,1,0),
    UDim2.new(0,0,0,0),106)
cooldownText.TextColor3 = Color3.new(1,1,1)
cooldownText.TextStrokeTransparency = 0
cooldownText.TextStrokeColor3 = Color3.new(0,0,0)
cooldownText.Font = Enum.Font.GothamBlack

SlotCards[i] = {
    Button = card,
    Border = border,
    Icon = icon,
    NameText = nameText,
    PriceText = priceText,
    CooldownMask = cooldownMask,
    CooldownFill = cooldownFill,
    CooldownText = cooldownText
}

card.MouseButton1Click:Connect(function()
    ActivateSlot(i)
end)
end

--==================================================
-- 设置面板
--==================================================

local SettingsButton = Button(Gui,"SettingsButton","设置",
    UDim2.new(0,85,0,38),
    UDim2.new(1,-95,0,45),1000)

local SettingsPanel = Instance.new("Frame")
SettingsPanel.Name = "SettingsPanel"
SettingsPanel.Size = UDim2.new(0,300,0,520)
SettingsPanel.Position = UDim2.new(0.5,-150,0.5,-260)
SettingsPanel.BackgroundColor3 = Color3.fromRGB(20,20,20)
SettingsPanel.BorderSizePixel = 0
SettingsPanel.Visible = false
SettingsPanel.ZIndex = 200
SettingsPanel.Parent = Gui
Corner(SettingsPanel,10)

Label(SettingsPanel,"Title","设置",
    UDim2.new(1,-45,0,38),UDim2.new(0,8,0,5),201)

local CloseSettings = Button(SettingsPanel,"CloseSettings","X",
    UDim2.new(0,35,0,30),UDim2.new(1,-40,0,5),205)

CloseSettings.MouseButton1Click:Connect(function()
    SettingsPanel.Visible = false
end)

--==================================================
-- 星级选择
--==================================================

local StarColors = {
    Color3.fromRGB(0,190,255),
    Color3.fromRGB(255,160,0),
    Color3.fromRGB(255,45,45)
}

local function SetStarLevel(level)
    if Running then return end
    if not StarMultipliers[level] then return end

    StarLevel = level
    MaxMoney = 70000
    Money = math.min(Money,MaxMoney)

    UpdateStars()
    UpdateMoney()
    UpdateSlots()
    UpdateWarehouse()
end

for i=1,3 do
    local button = Button(
        SettingsPanel,
        "Star"..i,
        string.rep("★",i),
        UDim2.new(0,85,0,38),
        UDim2.new(0,10+(i-1)*95,0,48),
        202
    )

    button.BackgroundColor3 = StarColors[i]
    StarButtons[i] = button

    button.MouseButton1Click:Connect(function()
        SetStarLevel(i)
    end)
end

--==================================================
-- 沙盒专属与交换队伍重生点
--==================================================

local SandboxOnly = true
local SpawnSwapEnabled = false

local TextureAsset = "rbxassetid://114504093003897"
local OriginalTextures = {}
local TexturePatched = false

local function PatchOneTexture(obj)
    if not TexturePatched then return end
    if not (obj:IsA("Decal") or obj:IsA("Texture")) then return end
    if OriginalTextures[obj] ~= nil then return end

    local ok,oldTexture = pcall(function()
        return obj.Texture
    end)

    if not ok then return end

    OriginalTextures[obj] = oldTexture

    pcall(function()
        obj.Texture = TextureAsset
    end)
end

local function SetLocalTexturePatch(enabled)
    if enabled and not TexturePatched then
        TexturePatched = true
        table.clear(OriginalTextures)

        for _,obj in ipairs(workspace:GetDescendants()) do
            PatchOneTexture(obj)
        end

    elseif not enabled and TexturePatched then
        TexturePatched = false

        for obj,oldTexture in pairs(OriginalTextures) do
            if obj and obj.Parent then
                pcall(function()
                    obj.Texture = oldTexture
                end)
            end
        end

        table.clear(OriginalTextures)
    end
end

workspace.DescendantAdded:Connect(function(obj)
    if TexturePatched then
        PatchOneTexture(obj)
    end
end)

local SandboxOnlyButton = Button(
    SettingsPanel,
    "SandboxOnlyToggle",
    "沙盒专属：开启",
    UDim2.new(1,-20,0,34),
    UDim2.new(0,10,0,96),
    202
)

local SpawnSwapButton = Button(
    SettingsPanel,
    "SpawnSwapToggle",
    "交换队伍重生点：关闭",
    UDim2.new(1,-20,0,36),
    UDim2.new(0,10,0,137),
    202
)

local function UpdateSandboxButtons()
    SandboxOnlyButton.Text =
        SandboxOnly and "沙盒专属：开启" or "沙盒专属：关闭"

    SandboxOnlyButton.BackgroundColor3 =
        SandboxOnly
        and Color3.fromRGB(45,125,65)
        or Color3.fromRGB(45,45,45)

    SpawnSwapButton.Text =
        SpawnSwapEnabled
        and "交换队伍重生点：开启"
        or "交换队伍重生点：关闭"

    SpawnSwapButton.BackgroundColor3 =
        SpawnSwapEnabled
        and Color3.fromRGB(45,125,65)
        or Color3.fromRGB(45,45,45)
end

UpdateSandboxButtons()

SandboxOnlyButton.MouseButton1Click:Connect(function()
    SandboxOnly = not SandboxOnly
    UpdateSandboxButtons()

    if SandboxOnly then
        SetLocalTexturePatch(false)
    end
end)

--==================================================
-- 服务器沙盒设置
--==================================================

local SpawnSwapApplied = false

local function GetSandboxSettingsRemote()
    local events = ReplicatedStorage:FindFirstChild("Events")
    local remoteFolder = events and events:FindFirstChild("RemoteFunction")
    local remote = remoteFolder and remoteFolder:FindFirstChild("SandboxSettings")

    if remote and remote:IsA("RemoteFunction") then
        return remote
    end

    return nil
end

local function ApplySpawnSwap(enabled)
    if enabled == SpawnSwapApplied then
        return
    end

    local remote = GetSandboxSettingsRemote()
    if not remote then return end

    local success,result = pcall(function()
        return remote:InvokeServer("SpawnTeamsSwap",enabled)
    end)

    if success and result ~= false then
        SpawnSwapApplied = enabled
    elseif not success then
        warn("交换队伍重生点设置失败：",result)
    end
end

local function SetSpawnSwap(enabled)
    SpawnSwapEnabled = enabled
    UpdateSandboxButtons()

    if not enabled then
        ApplySpawnSwap(false)
        SetLocalTexturePatch(false)
    end
end

SpawnSwapButton.MouseButton1Click:Connect(function()
    SetSpawnSwap(not SpawnSwapEnabled)
end)

--==================================================
-- 更新日志
--==================================================

local UpdateLogButton = Button(
    SettingsPanel,
    "UpdateLogButton",
    "更新日志",
    UDim2.new(1,-20,0,34),
    UDim2.new(0,10,0,180),
    202
)

local UpdateLogFrame = Instance.new("Frame")
UpdateLogFrame.Name = "UpdateLogFrame"
UpdateLogFrame.Size = UDim2.new(0,280,0,220)
UpdateLogFrame.Position = UDim2.new(0.5,-140,0.5,-110)
UpdateLogFrame.BackgroundColor3 = Color3.fromRGB(20,20,20)
UpdateLogFrame.BorderSizePixel = 0
UpdateLogFrame.Visible = false
UpdateLogFrame.ZIndex = 400
UpdateLogFrame.Parent = Gui
Corner(UpdateLogFrame,10)

Label(UpdateLogFrame,"LogTitle","更新日志",
    UDim2.new(1,-45,0,35),UDim2.new(0,8,0,5),401)

local CloseLog = Button(UpdateLogFrame,"CloseLog","X",
    UDim2.new(0,35,0,28),UDim2.new(1,-40,0,5),405)

local LogText = Label(
    UpdateLogFrame,
    "LogText",
    "当前版本更新\n\n"
    .."1. 加入 isInGame() 自动检测\n"
    .."2. 移除开始/停止按钮\n"
    .."3. 队伍人数实时检测\n"
    .."4. 星级属性倍率为 ×1、×3、×6",
    UDim2.new(1,-20,1,-50),
    UDim2.new(0,10,0,42),
    401
)

LogText.TextWrapped = true
LogText.TextYAlignment = Enum.TextYAlignment.Top

UpdateLogButton.MouseButton1Click:Connect(function()
    UpdateLogFrame.Visible = not UpdateLogFrame.Visible
end)

CloseLog.MouseButton1Click:Connect(function()
    UpdateLogFrame.Visible = false
end)

--==================================================
-- PC端卡槽数字键设置
--==================================================

local KeyButtons = {}

if IsPC then
    Label(
        SettingsPanel,
        "KeyDescription",
        "卡槽数字键设置：点击按钮轮换数字键",
        UDim2.new(1,-20,0,28),
        UDim2.new(0,10,0,220),
        201
    )

    local function RefreshKeyButtons()
        for i=1,8 do
            KeyButtons[i].Text =
                "卡槽 "..i.."     数字键 "..SlotKeys[i]
        end
    end

    for i=1,8 do
        local keyButton = Button(
            SettingsPanel,
            "Key"..i,
            "",
            UDim2.new(1,-20,0,27),
            UDim2.new(0,10,0,250+(i-1)*31),
            202
        )

        KeyButtons[i] = keyButton

        keyButton.MouseButton1Click:Connect(function()
            local current = SlotKeys[i]
            local nextKey = current % 8 + 1
            local otherSlot

            for j=1,8 do
                if j ~= i and SlotKeys[j] == nextKey then
                    otherSlot = j
                    break
                end
            end

            if otherSlot then
                SlotKeys[otherSlot] = current
            end

            SlotKeys[i] = nextKey
            RefreshKeyButtons()
        end)
    end

    RefreshKeyButtons()
end

SettingsButton.MouseButton1Click:Connect(function()
    SettingsPanel.Visible = not SettingsPanel.Visible
end)

--==================================================
-- 持续检测沙盒状态
--==================================================

task.spawn(function()
    while Gui.Parent do
        local stateOK,gameValues = pcall(function()
            return require(ReplicatedStorage.Modules.GameValues)
        end)

        if stateOK and type(gameValues) == "table" then
            local isSandbox = gameValues.IsSandbox == true
            local inStage = gameValues.InStage == true

            if SpawnSwapEnabled and isSandbox and inStage then
                SetLocalTexturePatch(false)
                ApplySpawnSwap(true)
            else
                ApplySpawnSwap(false)

                if SpawnSwapEnabled and not isSandbox and not SandboxOnly then
                    SetLocalTexturePatch(true)
                else
                    SetLocalTexturePatch(false)
                end
            end
        else
            SetLocalTexturePatch(false)
            ApplySpawnSwap(false)
        end

        task.wait(1)
    end

    SetLocalTexturePatch(false)
    ApplySpawnSwap(false)
end)

--==================================================
-- PC数字键监听
--==================================================

if IsPC then
    UserInputService.InputBegan:Connect(function(input,gameProcessed)
        if gameProcessed then return end
        if UserInputService:GetFocusedTextBox() then return end
        if SettingsPanel.Visible then return end
        if Warehouse.Visible then return end

        for i=1,8 do
            if input.KeyCode == SlotKeyCodes[SlotKeys[i]] then
                ActivateSlot(i)
                return
            end
        end
    end)
end

--==================================================
-- 银行升级
--==================================================

UpgradeButton.MouseButton1Click:Connect(function()
    if not Running then return end
    if Level >= MaxLevel then return end

    local cost = UpgradeCosts[Level+1]

    if Money >= cost then
        Money -= cost
        Level += 1
        UpdateMoney()
    end
end)

--==================================================
-- 自动检测 inGame 代替开始/停止
--==================================================

task.spawn(function()
    while Gui.Parent do
        local success, inGame = pcall(isInGame)
        
        if success then
            if Running ~= inGame then
                Running = inGame
                
                if Running then
                    -- 进入战斗
                    SelectedUnit = nil
                    for _,unit in ipairs(Units) do
                        if unit.Name == "粉碎机" then
                            unit.Last = os.clock()
                        else
                            unit.Last = nil
                        end
                    end
                    
                    SquadCount = 0
                    SquadMembers = {}
                    UpdateSquadCount()
                else
                    -- 退出战斗
                    Level = 0
                    Money = 600
                    MaxMoney = 70000
                    SelectedUnit = nil
                    for _,unit in ipairs(Units) do
                        unit.Last = nil
                    end
                    
                    SquadCount = 0
                    SquadMembers = {}
                    UpdateSquadCount()
                end
                
                UpdateMoney()
                UpdateSlots()
                UpdateWarehouse()
                UpdateStars()
            end
        end
        
        task.wait(0.5)
    end
end)

--==================================================
-- 隐藏 / 显示
--==================================================

local Hidden = false

local HideButton = Button(Gui,"HideButton","隐藏",
    UDim2.new(0,85,0,38),
    UDim2.new(1,-95,0,135),1000000)
HideButton.ZIndex = 1000000

HideButton.MouseButton1Click:Connect(function()
    Hidden = not Hidden

    Bank.Visible = not Hidden
    WarehouseButton.Visible = not Hidden
    SlotArea.Visible = not Hidden
    SquadUI.Visible = not Hidden

    if SettingsButton then
        SettingsButton.Visible = not Hidden
    end

    Warehouse.Visible = false
    SettingsPanel.Visible = false
    UpdateLogFrame.Visible = false

    HideButton.Text = Hidden and "显示" or "隐藏"
end)

--==================================================
-- 银行收入
--==================================================

task.spawn(function()
    while Gui.Parent do
        task.wait(0.1)

        if Running then
            Money = math.min(
                MaxMoney,
                Money + 1 + Level*10
            )

            UpdateMoney()
        end
    end
end)

--==================================================
-- 冷却刷新
--==================================================

task.spawn(function()
    while Gui.Parent do
        UpdateSlots()
        task.wait(0.1)
    end
end)

--==================================================
-- 初始化
--==================================================

UpdateMoney()
UpdateSlots()
UpdateWarehouse()
UpdateStars()
UpdateSquadCount()

print("银行 + 仓库 + 8卡槽 + 星级系统加载完成")
print("单位总数："..#Units)

--==================================================
-- 自动加载并运行 Times Illusion（999.lua）
--==================================================

task.spawn(function()
    local success, err = pcall(function()
        local source = game:HttpGet(
            "https://raw.githubusercontent.com/jiyudanj-stack/-78/main/999.lua"
        )

        assert(type(source) == "string" and #source > 0, "999.lua 内容为空")

        local chunk, compileError = loadstring(source)
        assert(chunk, compileError or "loadstring 编译失败")

        chunk()
    end)

    if not success then
        warn("[Times Illusion] 自动加载失败：", err)
    end
end)
