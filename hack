-- CoinGui v9 - LocalScript in StarterPlayer > StarterPlayerScripts

local Players        = game:GetService("Players")
local TweenService   = game:GetService("TweenService")
local UIS            = game:GetService("UserInputService")
local RunService     = game:GetService("RunService")
local LocalPlayer    = Players.LocalPlayer
local Camera         = workspace.CurrentCamera
local PlayerGui      = LocalPlayer:WaitForChild("PlayerGui")

-- STATE
local accentColor       = Color3.fromRGB(255, 200, 50)
local espEnabled        = false
local espShowNames      = false
local espShowDist       = false
local espColor          = Color3.fromRGB(255, 60, 60)
local espBoxes          = {}
local espLabels         = {}
local flyEnabled        = false
local flySpeed          = 50
local mDir              = {up=false,dn=false,lft=false,rgt=false,fwd=false,bck=false}
local walkEnabled       = false
local walkSpeed         = 50
local clickEnabled      = false
local clickTarget       = nil
local clickInterval     = 0.1
local lastClickTime     = 0
local picking           = false

-- ════════════════════════════════════════
-- SCREENGUI
-- ════════════════════════════════════════
local SG = Instance.new("ScreenGui")
SG.Name           = "CoinGui"
SG.ResetOnSpawn   = false
SG.IgnoreGuiInset = true
SG.DisplayOrder   = 999
SG.Parent         = PlayerGui

-- ════════════════════════════════════════
-- ICON  -  TextButton so MouseButton1Click always fires
-- ════════════════════════════════════════
local IconBtn = Instance.new("TextButton")
IconBtn.Name                 = "Icon"
IconBtn.Size                 = UDim2.new(0, 60, 0, 60)
IconBtn.Position             = UDim2.new(0, 16, 0.5, -30)
IconBtn.BackgroundColor3     = Color3.fromRGB(14, 14, 24)
IconBtn.Text                 = ""
IconBtn.AutoButtonColor      = false
IconBtn.ZIndex               = 10
IconBtn.BorderSizePixel      = 0
IconBtn.Parent               = SG
Instance.new("UICorner", IconBtn).CornerRadius = UDim.new(1, 0)

local IconStroke = Instance.new("UIStroke", IconBtn)
IconStroke.Color     = accentColor
IconStroke.Thickness = 2.5

local IconImg = Instance.new("ImageLabel", IconBtn)
IconImg.Size                  = UDim2.new(0.72, 0, 0.72, 0)
IconImg.Position              = UDim2.new(0.14, 0, 0.14, 0)
IconImg.BackgroundTransparency = 1
IconImg.Image                 = "rbxassetid://10734894697"
IconImg.ZIndex                = 11

-- pulse
task.spawn(function()
    while true do
        TweenService:Create(IconStroke,
            TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, true),
            {Thickness = 5}):Play()
        task.wait(1.8)
    end
end)

-- ════════════════════════════════════════
-- PANEL
-- ════════════════════════════════════════
local Panel = Instance.new("Frame")
Panel.Name             = "Panel"
Panel.Size             = UDim2.new(0, 270, 0, 400)
Panel.Position         = UDim2.new(0, 86, 0.5, -200)
Panel.BackgroundColor3 = Color3.fromRGB(10, 10, 20)
Panel.BorderSizePixel  = 0
Panel.Visible          = false
Panel.ZIndex           = 20
Panel.Parent           = SG
Instance.new("UICorner", Panel).CornerRadius = UDim.new(0, 12)
local PanelStroke = Instance.new("UIStroke", Panel)
PanelStroke.Color     = accentColor
PanelStroke.Thickness = 1.5

-- ════════════════════════════════════════
-- TOGGLE: click icon → show/hide Panel
-- THIS IS THE CORE FIX - simple and reliable
-- ════════════════════════════════════════
IconBtn.MouseButton1Click:Connect(function()
    Panel.Visible = not Panel.Visible
end)

-- ════════════════════════════════════════
-- ICON DRAG (separate from click)
-- ════════════════════════════════════════
local dragStart, iconStart, dragging
IconBtn.MouseButton1Down:Connect(function()
    dragging  = false
    local mp  = UIS:GetMouseLocation()
    dragStart = mp
    iconStart = IconBtn.Position
end)
UIS.InputChanged:Connect(function(i)
    if not dragStart then return end
    local pos
    if i.UserInputType == Enum.UserInputType.MouseMovement then
        pos = UIS:GetMouseLocation()
    elseif i.UserInputType == Enum.UserInputType.Touch then
        pos = Vector2.new(i.Position.X, i.Position.Y)
    else return end
    local d = pos - dragStart
    if d.Magnitude > 10 then
        dragging = true
        IconBtn.Position = UDim2.new(
            iconStart.X.Scale, iconStart.X.Offset + d.X,
            iconStart.Y.Scale, iconStart.Y.Offset + d.Y)
    end
end)
IconBtn.MouseButton1Up:Connect(function() dragStart = nil end)

-- mobile touch drag
IconBtn.InputBegan:Connect(function(i)
    if i.UserInputType ~= Enum.UserInputType.Touch then return end
    dragging  = false
    dragStart = Vector2.new(i.Position.X, i.Position.Y)
    iconStart = IconBtn.Position
end)
IconBtn.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.Touch then
        dragStart = nil
        if not dragging then
            Panel.Visible = not Panel.Visible
        end
    end
end)

-- ════════════════════════════════════════
-- TITLE BAR  (drag panel)
-- ════════════════════════════════════════
local TitleBar = Instance.new("Frame", Panel)
TitleBar.Size             = UDim2.new(1, 0, 0, 40)
TitleBar.BackgroundColor3 = Color3.fromRGB(18, 18, 34)
TitleBar.BorderSizePixel  = 0
TitleBar.ZIndex           = 21
Instance.new("UICorner", TitleBar).CornerRadius = UDim.new(0, 12)
local TFix = Instance.new("Frame", TitleBar)
TFix.Size             = UDim2.new(1, 0, 0, 14)
TFix.Position         = UDim2.new(0, 0, 1, -14)
TFix.BackgroundColor3 = Color3.fromRGB(18, 18, 34)
TFix.BorderSizePixel  = 0; TFix.ZIndex = 21

local TitleImg = Instance.new("ImageLabel", TitleBar)
TitleImg.Size = UDim2.new(0,22,0,22); TitleImg.Position = UDim2.new(0,10,0.5,-11)
TitleImg.BackgroundTransparency = 1; TitleImg.Image = "rbxassetid://10734894697"; TitleImg.ZIndex = 22

local TitleLbl = Instance.new("TextLabel", TitleBar)
TitleLbl.Size = UDim2.new(1,-40,1,0); TitleLbl.Position = UDim2.new(0,38,0,0)
TitleLbl.BackgroundTransparency = 1; TitleLbl.Text = "MENU"
TitleLbl.Font = Enum.Font.GothamBold; TitleLbl.TextSize = 15
TitleLbl.TextColor3 = accentColor; TitleLbl.TextXAlignment = Enum.TextXAlignment.Left; TitleLbl.ZIndex = 22

local pDragStart, pPanelStart, pDragging = nil, nil, false
TitleBar.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        pDragging  = true
        pDragStart = Vector2.new(i.Position.X, i.Position.Y)
        pPanelStart = Panel.Position
    end
end)
UIS.InputChanged:Connect(function(i)
    if not pDragging then return end
    if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
        local d = Vector2.new(i.Position.X, i.Position.Y) - pDragStart
        Panel.Position = UDim2.new(pPanelStart.X.Scale, pPanelStart.X.Offset + d.X,
                                   pPanelStart.Y.Scale, pPanelStart.Y.Offset + d.Y)
    end
end)
UIS.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        pDragging = false
    end
end)

-- ════════════════════════════════════════
-- TABS
-- ════════════════════════════════════════
local TABS     = {"Players","ESP","Fly","Speed","Clicker","Theme"}
local pages    = {}
local tabBtns  = {}
local activeTab = ""

local TabBar = Instance.new("Frame", Panel)
TabBar.Size = UDim2.new(1,-12,0,28); TabBar.Position = UDim2.new(0,6,0,44)
TabBar.BackgroundColor3 = Color3.fromRGB(16,16,28); TabBar.BorderSizePixel = 0; TabBar.ZIndex = 21
Instance.new("UICorner", TabBar).CornerRadius = UDim.new(0,7)
local TBL = Instance.new("UIListLayout", TabBar)
TBL.FillDirection = Enum.FillDirection.Horizontal; TBL.SortOrder = Enum.SortOrder.LayoutOrder; TBL.Padding = UDim.new(0,2)
local TBP = Instance.new("UIPadding", TabBar)
TBP.PaddingLeft=UDim.new(0,3);TBP.PaddingRight=UDim.new(0,3);TBP.PaddingTop=UDim.new(0,3);TBP.PaddingBottom=UDim.new(0,3)

local Content = Instance.new("Frame", Panel)
Content.Size = UDim2.new(1,-12,1,-80); Content.Position = UDim2.new(0,6,0,76)
Content.BackgroundTransparency=1; Content.ZIndex=21; Content.ClipsDescendants=true

local function newPage(name)
    local sf = Instance.new("ScrollingFrame", Content)
    sf.Name=name; sf.Size=UDim2.new(1,0,1,0); sf.BackgroundTransparency=1
    sf.BorderSizePixel=0; sf.ScrollBarThickness=3; sf.ScrollBarImageColor3=accentColor
    sf.AutomaticCanvasSize=Enum.AutomaticSize.Y; sf.CanvasSize=UDim2.new(0,0,0,0)
    sf.Visible=false; sf.ZIndex=22
    local ul=Instance.new("UIListLayout",sf); ul.Padding=UDim.new(0,5); ul.SortOrder=Enum.SortOrder.LayoutOrder
    local up=Instance.new("UIPadding",sf)
    up.PaddingTop=UDim.new(0,4);up.PaddingLeft=UDim.new(0,3);up.PaddingRight=UDim.new(0,3);up.PaddingBottom=UDim.new(0,4)
    pages[name]=sf; return sf
end

local function switchTab(name)
    activeTab=name
    for t,pg in pairs(pages) do pg.Visible=(t==name) end
    for t,b in pairs(tabBtns) do
        b.BackgroundColor3 = (t==name) and accentColor or Color3.fromRGB(26,26,42)
        b.TextColor3       = (t==name) and Color3.fromRGB(10,10,20) or Color3.fromRGB(150,140,120)
    end
end

for i,name in ipairs(TABS) do
    local b=Instance.new("TextButton",TabBar)
    b.Size=UDim2.new(1/#TABS,-2,1,0); b.BackgroundColor3=Color3.fromRGB(26,26,42)
    b.Text=name; b.Font=Enum.Font.GothamBold; b.TextSize=9
    b.TextColor3=Color3.fromRGB(150,140,120); b.BorderSizePixel=0; b.ZIndex=22; b.LayoutOrder=i
    b.AutoButtonColor=false
    Instance.new("UICorner",b).CornerRadius=UDim.new(0,5)
    tabBtns[name]=b
    b.MouseButton1Click:Connect(function() switchTab(name) end)
end

-- helpers
local function sec(parent, txt)
    local f=Instance.new("Frame",parent); f.Size=UDim2.new(1,0,0,16); f.BackgroundTransparency=1; f.ZIndex=23
    local l=Instance.new("TextLabel",f); l.Size=UDim2.new(1,-6,1,0); l.Position=UDim2.new(0,4,0,0)
    l.BackgroundTransparency=1; l.Text=txt; l.Font=Enum.Font.GothamBold; l.TextSize=10
    l.TextColor3=accentColor; l.TextXAlignment=Enum.TextXAlignment.Left; l.ZIndex=24
end

local function card(parent, h)
    local f=Instance.new("Frame",parent); f.Size=UDim2.new(1,0,0,h or 42)
    f.BackgroundColor3=Color3.fromRGB(18,18,30); f.BorderSizePixel=0; f.ZIndex=23
    Instance.new("UICorner",f).CornerRadius=UDim.new(0,8); return f
end

local function toggle(parent, label, cb)
    local row=card(parent,42)
    local lbl=Instance.new("TextLabel",row); lbl.Size=UDim2.new(1,-56,1,0); lbl.Position=UDim2.new(0,10,0,0)
    lbl.BackgroundTransparency=1; lbl.Text=label; lbl.Font=Enum.Font.GothamBold; lbl.TextSize=12
    lbl.TextColor3=Color3.fromRGB(225,215,195); lbl.TextXAlignment=Enum.TextXAlignment.Left; lbl.ZIndex=24
    local pill=Instance.new("Frame",row); pill.Size=UDim2.new(0,40,0,22); pill.Position=UDim2.new(1,-48,0.5,-11)
    pill.BackgroundColor3=Color3.fromRGB(45,45,65); pill.BorderSizePixel=0; pill.ZIndex=24
    Instance.new("UICorner",pill).CornerRadius=UDim.new(1,0)
    local knob=Instance.new("Frame",pill); knob.Size=UDim2.new(0,16,0,16); knob.Position=UDim2.new(0,3,0.5,-8)
    knob.BackgroundColor3=Color3.fromRGB(160,150,130); knob.BorderSizePixel=0; knob.ZIndex=25
    Instance.new("UICorner",knob).CornerRadius=UDim.new(1,0)
    local pb=Instance.new("TextButton",pill); pb.Size=UDim2.new(1,0,1,0); pb.BackgroundTransparency=1
    pb.Text=""; pb.ZIndex=26; pb.AutoButtonColor=false
    local on=false
    pb.MouseButton1Click:Connect(function()
        on=not on
        local ti=TweenInfo.new(0.15)
        TweenService:Create(pill,ti,{BackgroundColor3=on and accentColor or Color3.fromRGB(45,45,65)}):Play()
        TweenService:Create(knob,ti,{
            Position=on and UDim2.new(1,-19,0.5,-8) or UDim2.new(0,3,0.5,-8),
            BackgroundColor3=on and Color3.new(1,1,1) or Color3.fromRGB(160,150,130)
        }):Play()
        cb(on)
    end)
end

local function slider(parent, label, mn, mx, def, cb)
    local row=card(parent,54)
    local lbl=Instance.new("TextLabel",row); lbl.Size=UDim2.new(0.62,0,0.45,0); lbl.Position=UDim2.new(0,10,0,6)
    lbl.BackgroundTransparency=1; lbl.Text=label; lbl.Font=Enum.Font.GothamBold; lbl.TextSize=12
    lbl.TextColor3=Color3.fromRGB(225,215,195); lbl.TextXAlignment=Enum.TextXAlignment.Left; lbl.ZIndex=24
    local vl=Instance.new("TextLabel",row); vl.Size=UDim2.new(0.3,0,0.45,0); vl.Position=UDim2.new(0.66,0,0,6)
    vl.BackgroundTransparency=1; vl.Text=tostring(def); vl.Font=Enum.Font.GothamBold; vl.TextSize=12
    vl.TextColor3=accentColor; vl.TextXAlignment=Enum.TextXAlignment.Right; vl.ZIndex=24
    local track=Instance.new("Frame",row); track.Size=UDim2.new(1,-20,0,5); track.Position=UDim2.new(0,10,0,36)
    track.BackgroundColor3=Color3.fromRGB(36,36,54); track.BorderSizePixel=0; track.ZIndex=24
    Instance.new("UICorner",track).CornerRadius=UDim.new(1,0)
    local f0=(def-mn)/(mx-mn)
    local fill=Instance.new("Frame",track); fill.Size=UDim2.new(f0,0,1,0); fill.BackgroundColor3=accentColor
    fill.BorderSizePixel=0; fill.ZIndex=25; Instance.new("UICorner",fill).CornerRadius=UDim.new(1,0)
    local thumb=Instance.new("Frame",track); thumb.Size=UDim2.new(0,14,0,14); thumb.Position=UDim2.new(f0,-7,0.5,-7)
    thumb.BackgroundColor3=Color3.new(1,1,1); thumb.BorderSizePixel=0; thumb.ZIndex=26
    Instance.new("UICorner",thumb).CornerRadius=UDim.new(1,0)
    local sliding=false
    local function upd(x)
        local f=math.clamp((x-track.AbsolutePosition.X)/track.AbsoluteSize.X,0,1)
        local v=math.round(mn+f*(mx-mn))
        fill.Size=UDim2.new(f,0,1,0); thumb.Position=UDim2.new(f,-7,0.5,-7)
        vl.Text=tostring(v); cb(v)
    end
    track.InputBegan:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
            sliding=true; upd(i.Position.X)
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if sliding and(i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then
            upd(i.Position.X)
        end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
            sliding=false
        end
    end)
end

-- ════════════════════════════════════════
-- PLAYERS PAGE
-- ════════════════════════════════════════
local pPage  = newPage("Players")
local pCards = {}

local function addCard(p)
    if pCards[p.Name] then return end
    local row=card(pPage,48)
    local bar=Instance.new("Frame",row); bar.Size=UDim2.new(0,3,0.6,0); bar.Position=UDim2.new(0,0,0.2,0)
    bar.BackgroundColor3=accentColor; bar.BorderSizePixel=0; bar.ZIndex=25
    Instance.new("UICorner",bar).CornerRadius=UDim.new(0,4)
    local av=Instance.new("ImageLabel",row); av.Size=UDim2.new(0,34,0,34); av.Position=UDim2.new(0,10,0.5,-17)
    av.BackgroundColor3=Color3.fromRGB(26,26,44); av.BorderSizePixel=0; av.ZIndex=25
    Instance.new("UICorner",av).CornerRadius=UDim.new(0,6)
    task.spawn(function()
        local ok,url=pcall(Players.GetUserThumbnailAsync,Players,p.UserId,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size48x48)
        if ok then av.Image=url end
    end)
    local dn=Instance.new("TextLabel",row); dn.Size=UDim2.new(1,-54,0,20); dn.Position=UDim2.new(0,52,0,6)
    dn.BackgroundTransparency=1; dn.Text=p.DisplayName; dn.Font=Enum.Font.GothamBold; dn.TextSize=12
    dn.TextColor3=Color3.fromRGB(225,215,195); dn.TextXAlignment=Enum.TextXAlignment.Left; dn.ZIndex=25
    local un=Instance.new("TextLabel",row); un.Size=UDim2.new(1,-54,0,14); un.Position=UDim2.new(0,52,0,27)
    un.BackgroundTransparency=1; un.Text="@"..p.Name; un.Font=Enum.Font.Gotham; un.TextSize=10
    un.TextColor3=Color3.fromRGB(110,100,85); un.TextXAlignment=Enum.TextXAlignment.Left; un.ZIndex=25
    pCards[p.Name]=row
end
local function remCard(p) if pCards[p.Name] then pCards[p.Name]:Destroy(); pCards[p.Name]=nil end end
for _,p in ipairs(Players:GetPlayers()) do addCard(p) end
Players.PlayerAdded:Connect(addCard); Players.PlayerRemoving:Connect(remCard)

-- ════════════════════════════════════════
-- ESP PAGE
-- ════════════════════════════════════════
local ePage=newPage("ESP")
sec(ePage,"HIGHLIGHT")
toggle(ePage,"Enable ESP",function(on)
    espEnabled=on
    if not on then
        for k,v in pairs(espBoxes) do if v and v.Parent then v:Destroy() end espBoxes[k]=nil end
        for k,v in pairs(espLabels) do if v and v.Parent then v:Destroy() end espLabels[k]=nil end
    end
end)
toggle(ePage,"Show Names",function(on) espShowNames=on end)
toggle(ePage,"Show Distance",function(on) espShowDist=on end)
sec(ePage,"COLOR")
local cRow=card(ePage,36)
local cList=Instance.new("UIListLayout",cRow); cList.FillDirection=Enum.FillDirection.Horizontal
cList.HorizontalAlignment=Enum.HorizontalAlignment.Center; cList.VerticalAlignment=Enum.VerticalAlignment.Center; cList.Padding=UDim.new(0,10)
for _,col in ipairs({Color3.fromRGB(255,60,60),Color3.fromRGB(60,160,255),Color3.fromRGB(255,200,50),Color3.fromRGB(80,220,120),Color3.fromRGB(200,80,255)}) do
    local dot=Instance.new("TextButton",cRow); dot.Size=UDim2.new(0,22,0,22); dot.BackgroundColor3=col
    dot.Text=""; dot.BorderSizePixel=0; dot.ZIndex=24; dot.AutoButtonColor=false
    Instance.new("UICorner",dot).CornerRadius=UDim.new(1,0)
    dot.MouseButton1Click:Connect(function()
        espColor=col
        for _,b in pairs(espBoxes) do if b and b.Parent then b.Color3=col;b.SurfaceColor3=col end end
        for _,b in pairs(espLabels) do if b and b.Parent then local l=b:FindFirstChild("L");if l then l.TextColor3=col end end end
    end)
end

-- ════════════════════════════════════════
-- FLY PAGE
-- ════════════════════════════════════════
local fPage=newPage("Fly")
sec(fPage,"FLIGHT")
toggle(fPage,"Enable Fly",function(on)
    flyEnabled=on
    if not on then
        local c=LocalPlayer.Character; if not c then return end
        local h=c:FindFirstChild("HumanoidRootPart")
        if h then
            local bv=h:FindFirstChild("_bv");if bv then bv:Destroy() end
            local bg=h:FindFirstChild("_bg");if bg then bg:Destroy() end
        end
        local hm=c:FindFirstChildOfClass("Humanoid");if hm then hm.PlatformStand=false end
    end
end)
sec(fPage,"SPEED")
slider(fPage,"Fly Speed",10,300,50,function(v) flySpeed=v end)

-- mobile d-pad
local DPad=Instance.new("Frame",SG)
DPad.Size=UDim2.new(0,128,0,128);DPad.Position=UDim2.new(0,16,1,-146)
DPad.BackgroundTransparency=1;DPad.Visible=false;DPad.ZIndex=50
local AltBtns=Instance.new("Frame",SG)
AltBtns.Size=UDim2.new(0,44,0,86);AltBtns.Position=UDim2.new(0,152,1,-146)
AltBtns.BackgroundTransparency=1;AltBtns.Visible=false;AltBtns.ZIndex=50

local function dBtn(parent,txt,px,py,pw,ph,key)
    local b=Instance.new("TextButton",parent)
    b.Size=UDim2.new(pw,-2,ph,-2);b.Position=UDim2.new(px,1,py,1)
    b.BackgroundColor3=Color3.fromRGB(28,28,46);b.Text=txt
    b.Font=Enum.Font.GothamBold;b.TextSize=16;b.TextColor3=accentColor
    b.BorderSizePixel=0;b.ZIndex=51;b.AutoButtonColor=false
    Instance.new("UICorner",b).CornerRadius=UDim.new(0,8)
    b.MouseButton1Down:Connect(function() mDir[key]=true end)
    b.MouseButton1Up:Connect(function()   mDir[key]=false end)
    b.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch then mDir[key]=true end end)
    b.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch then mDir[key]=false end end)
end
dBtn(DPad,"^",  1/3,0,  1/3,1/3,"fwd")
dBtn(DPad,"v",  1/3,2/3,1/3,1/3,"bck")
dBtn(DPad,"<",  0,  1/3,1/3,1/3,"lft")
dBtn(DPad,">",  2/3,1/3,1/3,1/3,"rgt")
dBtn(AltBtns,"^",0,0,  1,0.5,"up")
dBtn(AltBtns,"v",0,0.5,1,0.5,"dn")

-- ════════════════════════════════════════
-- SPEED PAGE
-- ════════════════════════════════════════
local sPage=newPage("Speed")
sec(sPage,"WALK SPEED")
toggle(sPage,"Enable Speed",function(on)
    walkEnab
