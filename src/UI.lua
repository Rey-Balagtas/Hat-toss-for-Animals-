local A=require(script.Parent.Art)
local R=require(script.Parent.Rules)
local Skin=require(script.Parent:WaitForChild("Skin"))
local tween=game:GetService("TweenService")
local U={}
local dark,white,yellow,lime,cyan,red=0x2B0E3D,0xFFFFFF,0xFFD21A,0x8CFF1E,0x6FE0FF,0xFF5A78
local gui=Instance.new("ScreenGui")
gui.Name="HatThrowUI" gui.ResetOnSpawn=false gui.DisplayOrder=5
gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
gui.Parent=game.Players.LocalPlayer:WaitForChild("PlayerGui")
U.gui=gui
local function box(parent,name,x,y,w,h,bg,button)
 local l=Instance.new(button and "TextButton" or "TextLabel")
 l.Name=name l.AnchorPoint=Vector2.new(.5,.5) l.Position=UDim2.fromScale(x,y)
 l.Size=UDim2.fromScale(w,h) l.BackgroundTransparency=bg and .04 or 1
 l.BackgroundColor3=A.color(bg or dark) l.TextColor3=A.color(white)
 l.Text="" l.Font=Enum.Font.FredokaOne l.TextScaled=true l.TextWrapped=true
 l.TextStrokeColor3=A.color(0x14101F) l.TextStrokeTransparency=.02
 local t=Instance.new("UITextSizeConstraint",l) t.MaxTextSize=button and 23 or 32
 if bg then
  Instance.new("UICorner",l).CornerRadius=UDim.new(.21,0)
  local stroke=Instance.new("UIStroke",l) stroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
  stroke.Color=A.color(dark) stroke.Thickness=2.6
 end
 if button then
  Skin.press(l)
  l.Activated:Connect(function() U.action(name) end)
 end
 l.Parent=parent
 return l
end
local function group(name)
 local f=Instance.new("Frame",gui) f.Name=name f.Size=UDim2.fromScale(1,1) f.BackgroundTransparency=1 f.Visible=false
 return f
end
U.hud=group("HUD")
local function ink(label,size)
 label.UITextSizeConstraint.MaxTextSize=size
 label.TextStrokeTransparency=1
 local stroke=Instance.new("UIStroke",label)
 stroke.Color=A.color(0x14101F) stroke.Thickness=math.clamp(gui.AbsoluteSize.Y/250,1.4,4)
 return label
end
local function shine(o)
 local c=o.BackgroundColor3
 local function hex(v)
  return math.round(v.R*255)*65536+math.round(v.G*255)*256+math.round(v.B*255)
 end
 Skin.finish(o,hex(c:Lerp(Color3.new(1,1,1),.22)),hex(c:Lerp(A.color(0x240537),.35)))
end
local function portrait(parent,m,x,y,w,h,animal)
 local f=Instance.new("ViewportFrame",parent)
 f.Size=UDim2.fromScale(w,h) f.Position=UDim2.fromScale(x,y) f.BackgroundTransparency=1
 f.Ambient=A.color(0xEEEEFF)
 local eye=Instance.new("Camera",f) f.CurrentCamera=eye eye.FieldOfView=40
 m.Parent=f m:PivotTo(CFrame.Angles(0,-.45,animal and 0 or -.18))
 local bounds,size=m:GetBoundingBox()
 local function fit()
  local r=math.max(size.X*f.AbsoluteSize.Y/math.max(1,f.AbsoluteSize.X),size.Y)
  eye.CFrame=CFrame.lookAt(bounds.Position+Vector3.new(0,.48,1.56)*r,bounds.Position)
 end
 f:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit) fit()
 return f
end
local function patch(parent,name,x,y,w,h,color)
 local p=box(parent,name,x,y,w,h,dark)
 p.UIStroke.Color=A.color(color) p.UIStroke.Thickness=2
 local inner=Instance.new("UIPadding",p)
 inner.PaddingLeft=UDim.new(.046,0) inner.PaddingRight=UDim.new(.046,0)

 p.TextColor3=A.color(color)
 return p
end
local function stat(name,icon,color)
 local base=box(U.hud,name,0,0,.2,.08,dark)
 base.UIStroke.Color=A.color(0x100818)
 Skin.finish(base,0x4A1E66,0x1C102C)
 Skin.icon(base,icon,.14,.5,1.03).Size=UDim2.fromScale(.272,1.03)
 local label=ink(box(base,"Value",.622,.5,.696,.86),30)
 label.TextColor3=A.color(color)
 return label
end
U.cash=stat("Money","Cash",lime)
U.range=stat("Range","Range",yellow)
U.collection=stat("Found","Found",white)
local quest=box(U.hud,"Quest",.5,.08,.45,.088,dark)
Skin.finish(quest,0x4A1E66,0x2B0E3D)
U.goal=ink(box(quest,"Objective",.5,.41,.94,.61),32)
local progress=box(quest,"Journey",.5,.919,.92,.169,0x1C102C)
progress.UIStroke.Thickness=1.6
U.progress=box(progress,"Fill",0,.5,.5,1,lime)
U.progress.AnchorPoint=Vector2.new(0,.5) U.progress.UIStroke.Enabled=false
Skin.finish(U.progress,0xB8FF5A,0x20D414)
local shortcuts={}
local colors={{0xFFCA42,0xFF7021},{cyan,0x1A8AE0},{0xD65CFF,0x8A12D6},{0x949FB9,0x3A3E4A},{0xFF5A78,0xD6123A}}
for i,name in ipairs({"Hats","Index","Pen","Settings","Daily"}) do
 local b=box(U.hud,name,0,0,.1,.1,dark,true)
 shortcuts[i]=b
 Instance.new("UIAspectRatioConstraint",b).AspectRatio=1
 b.UIStroke.Color=A.color(0x100818)
 Skin.finish(b,unpack(colors[i]))
 Skin.icon(b,name,.5,i==4 and .5 or .39,i==4 and .88 or .79)
 if i~=4 then ink(box(b,"Caption",.5,.89,1.08,.31),28).Text=string.upper(name) end
end
local function place(o,x,y,w,h)
 o.Position=UDim2.fromScale(x,y) o.Size=UDim2.fromScale(w,h)
end
local function resize()
 local size=gui.AbsoluteSize
 local tall=size.Y>size.X
 place(quest,.5,tall and .049 or .072,tall and .93 or .46,tall and .066 or .089)
 place(U.cash.Parent,tall and .185 or .119,tall and .148 or .109,tall and .31 or .198,tall and .077 or .102)
 place(U.range.Parent,tall and .185 or .119,tall and .228 or .214,tall and .31 or .198,tall and .054 or .068)
 place(U.collection.Parent,tall and .752 or .821,tall and .143 or .072,tall and .238 or .132,tall and .056 or .073)
 local side=math.min(size.X*.135,size.Y*.131,114)
 for i,b in ipairs(shortcuts) do
  local s=i==4 and math.max(42,side*.68) or side
  local x=i==4 and size.X-s*.7 or size.X*.023+side*(.5+((i==2 or i==5) and 1.19 or 0))
  local y=i==4 and size.Y*(tall and .143 or .33) or size.Y*.29+side*(.5+((i==3 or i==5) and 1.25 or 0))
  b.Position=UDim2.fromOffset(x,y) b.Size=UDim2.fromOffset(s,s)
 end
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize) resize()
U.arrow=box(U.hud,"Guide",.5,.32,.11,.1)
U.arrow.TextColor3=A.color(yellow) U.arrow.Text="▼"
U.prompt=box(U.hud,"Interact",.5,.823,.42,.117,yellow,true)
Skin.finish(U.prompt,lime,0x20D414)
U.picker=group("TargetPicker")
U.aim=ink(box(U.picker,"Aim",.5,.14,.71,.066),58)
U.badge=ink(box(U.picker,"Equipped",.5,.049,.26,.065,0x392153),29)
local rainbow=Instance.new("UIGradient",U.badge.UIStroke)
U.badge.UIStroke.Color=Color3.new(1,1,1) U.badge.UIStroke.Thickness=4
rainbow.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,A.color(0xFF4D78)),ColorSequenceKeypoint.new(.4,A.color(yellow)),ColorSequenceKeypoint.new(.68,A.color(cyan)),ColorSequenceKeypoint.new(1,A.color(0xBD66FF))})
local reticle=box(U.picker,"Sight",.5,.5,.075,.09)
Instance.new("UIAspectRatioConstraint",reticle).AspectRatio=1
for i=1,4 do
 local a=math.pi*i/2
 local line=box(reticle,"Tick",.5+.32*math.cos(a),.5+.32*math.sin(a),.36,.065,red)
 line.Rotation=i*90 line.UIStroke.Thickness=1.5
end
local held=box(U.picker,"Hand",.891,.917,.206,.335)
local sleeve=box(held,"Sleeve",.58,.82,.32,.94,0x201827)
sleeve.Rotation=-24
box(sleeve,"Cuff",.5,.155,1,.22,0xF43349)
local equipped,previewHat
function U.hand(id)
 if equipped==id then return end
 equipped=id
 if previewHat then previewHat:Destroy() end
 previewHat=portrait(held,A.hat(nil,id,1),-.1,-.08,1,.83,false)
 U.badge.Text="★  "..string.upper(R.hats[id][1])
end
U.limit=box(U.picker,"Limit",.5,.207,.62,.045)
ink(U.limit,26) U.limit.TextColor3=A.color(cyan)
U.edge=ink(box(U.picker,"Edge",.5,.5,.18,.032),24) U.edge.Text="MAX RANGE" U.edge.TextColor3=A.color(red)
U.focus=ink(box(U.picker,"Focus",.5,.5,.38,.047),29)
local timing=box(U.picker,"Timing",.5,.819,.385,.035,dark)
local zone=box(timing,"Perfect",.5,.5,.28,.93,0x28DE9F)
zone.UIStroke.Enabled=false
local needle=box(timing,"Needle",.5,.5,.027,1.65,white)
needle.UIStroke.Thickness=1.4
local tip=ink(box(U.picker,"TimingHint",.5,.765,.56,.048),26)
function U.timing(t,enabled,reduced)
 reticle.Visible=not U.focus.Visible
 timing.Visible=enabled and not reduced tip.Visible=enabled
 if not enabled then return end
 local phase,perfect=R.beat(t)
 needle.Position=UDim2.fromScale(phase,.5)
 tip.Text=perfect and "PERFECT  •  THROW NOW!" or reduced and "Wait for PERFECT to raise luck" or "Throw in green for +1 luck tier"
 tip.TextColor3=A.color(perfect and lime or white)
 U.confirm.BackgroundColor3=A.color(perfect and lime or yellow)
end
U.back=box(U.picker,"Back",.155,.925,.17,.085,red,true)
U.confirm=box(U.picker,"Throw",.824,.925,.245,.093,yellow,true)
ink(U.back,32) ink(U.confirm,32)
U.hint=box(U.picker,"Help",.473,.925,.392,.073,dark)
U.training=group("Training")
U.power=box(U.training,"Power",.5,.11,.45,.113,dark)
U.power.TextColor3=A.color(cyan)
Skin.icon(U.power,"Energy",.025,.5,1.15)
local track=box(U.training,"Track",.5,.19,.4,.029,dark)
U.bar=Instance.new("Frame",track) U.bar.BackgroundColor3=A.color(cyan) U.bar.BorderSizePixel=0
U.boost=box(U.training,"Boost",.5,.716,.48,.09,0x1799BA,true)
U.stop=box(U.training,"Stop",.5,.856,.33,.136,red,true)
Skin.finish(U.boost,cyan,0x1A8AE0) Skin.finish(U.stop,red,0xD6123A)
U.stop.Text="STOP"
U.cinema=group("Cinema")
require(script.Parent:WaitForChild("CatchUI"))(U,box,ink)
U.skip=box(U.cinema,"Skip",.926,.961,.123,.061,dark,true)
U.skip.Text="SKIP" U.skip.ZIndex=7
U.bars=group("Entry")
for _,y in ipairs({.03,.97}) do box(U.bars,"Bar",.5,y,1,.06).BackgroundTransparency=0 end
local messages={}
function U.clearNotices()
 for _,row in messages do row.label:Destroy() end
 table.clear(messages)
end
function U.notify(msg,duration)
 local row
 for _,old in messages do if old.msg==msg then row=old break end end
 if not row then
  if #messages==4 then table.remove(messages,1).label:Destroy() end
  local l=ink(box(gui,"Notice",.5,.18,.61,.053),32)
  l.ZIndex=6
  l.TextColor3=A.color(duration>=4 and yellow or msg:match("^Needs") and red or 0x5BFF3B)
  row={label=l,msg=msg,count=0}
  table.insert(messages,row)
 end
 row.count+=1
 row.label.Text=msg..(row.count>1 and " (x"..row.count..")" or "")
 local function layout()
  for i,v in messages do v.label.Position=UDim2.fromScale(.5,.127+i*.056) end
 end
 layout()
 local count=row.count
 task.delay(duration,function()
  local i=table.find(messages,row)
  if i and count==row.count then table.remove(messages,i) row.label:Destroy() layout() end
 end)
end
U.panel=group("Menu")
local blur=Instance.new("BlurEffect",workspace.CurrentCamera)
blur.Name="PanelBlur" blur.Size=0
local panel=box(U.panel,"Panel",.5,.535,.74,.76,dark)
panel.Active=true
panel.UICorner.CornerRadius=UDim.new(0,14)
panel.UIStroke.Color=A.color(0) panel.UIStroke.Thickness=3
Skin.finish(panel,0x4A1E66,0x2B0E3D)
local open=Instance.new("UIScale",panel) open.Name="OpenScale"
local starter=game:GetService("StarterGui")
local restoreChat=false
local function updateChat()
 local covered=U.panel.Visible or U.cinema.Visible or U.picker.Visible or U.training.Visible or U.bars.Visible
 if covered and not restoreChat then
  restoreChat=starter:GetCoreGuiEnabled(Enum.CoreGuiType.Chat)
  if restoreChat then starter:SetCoreGuiEnabled(Enum.CoreGuiType.Chat,false) end
 elseif not covered and restoreChat then
  starter:SetCoreGuiEnabled(Enum.CoreGuiType.Chat,true)
  restoreChat=false
 end
end
for _,layer in {U.panel,U.cinema,U.picker,U.training,U.bars} do
 layer:GetPropertyChangedSignal("Visible"):Connect(function() task.defer(updateChat) end)
end
U.panel:GetPropertyChangedSignal("Visible"):Connect(function()
 local on=U.panel.Visible
 U.hud:SetAttribute("PanelOpen",on)
 tween:Create(blur,TweenInfo.new(.2),{Size=on and 14 or 0}):Play()
 if on then
  open.Scale=U.reduced and 1 or .85
  tween:Create(open,TweenInfo.new(.2,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Scale=1}):Play()
 end
end)
local title=box(panel,"Title",.5,.092,.66,.13)
local close=box(panel,"Close",.925,.098,.104,.121,red,true) close.Text="×"
local prev=box(panel,"Previous",.078,.49,.101,.165,0x387FC2,true) prev.Text="‹"
local nextBtn=box(panel,"Next",.922,.49,.101,.165,0x387FC2,true) nextBtn.Text="›"
local info=box(panel,"Info",.656,.477,.424,.527)
info.UITextSizeConstraint.MaxTextSize=24
local view=Instance.new("ViewportFrame",panel)
view.BackgroundTransparency=1 view.Position=UDim2.fromScale(.13,.16) view.Size=UDim2.fromScale(.32,.57)
view.Ambient=A.color(0xE0E5FF) view.LightColor=A.color(white)
local camera=Instance.new("Camera",view) view.CurrentCamera=camera camera.FieldOfView=43
local buttons={}
for j=1,4 do buttons[j]=box(panel,"Option"..j,.5,.86,.22,.15,j==1 and yellow or 0x3083D6,true) end
for _,b in ipairs(buttons) do shine(b) end
local shop=box(panel,"Collection",.5,.46,.76,.56)
local header=box(panel,"ShopHeader",.36,.027,.69,.161,0x248CC5)
header.ZIndex=1
title.ZIndex=2 close.ZIndex=2
header.UICorner.CornerRadius=UDim.new(.09,0)
title.UITextSizeConstraint.MaxTextSize=40
for _,b in ipairs({close,prev,nextBtn}) do b.UITextSizeConstraint.MaxTextSize=46 end
ink(title,48)
close.Position=UDim2.fromScale(.976,.009)
Instance.new("UIAspectRatioConstraint",close).AspectRatio=1
Skin.finish(close,red,0xD6123A)
Skin.finish(prev,cyan,0x1A8AE0) Skin.finish(nextBtn,cyan,0x1A8AE0)
local tabIcon
local sale=ink(box(panel,"SaleDetails",.5,.864,.535,.142),25)
sale.TextColor3=A.color(yellow)
local function fitMenu()
 local size=gui.AbsoluteSize
 local h=math.min(size.Y*.776,size.X*.86/1.45)
 if size.Y>size.X then h=math.min(size.Y*.62,size.X*1.22) end
 panel.Size=UDim2.fromOffset(math.min(size.X*.844,h*1.45),h)
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitMenu)
fitMenu()
local cards={}
for i=1,3 do
 local card=box(shop,"Pick"..i,.5+(i-2)*.337,.5,.308,.91,dark,true)
 Skin.finish(card,white,0x9591BC)
 local rays=box(card,"Sunburst",.5,.5,1,1)
 rays.ClipsDescendants=true
 for j=1,12 do
  local ray=box(rays,"Ray",.5,.53,2,.056,white)
  ray.Rotation=j*15 ray.BackgroundTransparency=.82 ray.UIStroke.Enabled=false
 end
 local name=ink(box(card,"HatName",.5,.091,.96,.132),44)
 local tier=ink(box(card,"Tier",.5,.197,.92,.079),26)
 name.UITextSizeConstraint.MaxTextSize=46
 local price=ink(box(card,"Price",.5,.894,.93,.15,0x2A2545),38)
 local frame=Instance.new("ViewportFrame",card)
 frame.BackgroundTransparency=1 frame.Size=UDim2.fromScale(.98,.56) frame.Position=UDim2.fromScale(.01,.24)
 frame.Ambient=A.color(0xA9A2C1) frame.LightColor=A.color(0xFFEBCA)
 frame.LightDirection=Vector3.new(.6,-1,-.48)
 local eye=Instance.new("Camera",frame)
 frame.CurrentCamera=eye eye.FieldOfView=37
 cards[i]={tier=tier,card=card,name=name,price=price,frame=frame,eye=eye}
end
function U.catalog(page,d)
 shop.Visible=page~=nil
 for _,b in ipairs(buttons) do b.UITextSizeConstraint.MaxTextSize=page and 40 or 30 end
 info.Visible=not page view.Visible=not page
 if not page then return end
 local start=math.clamp(page-1,1,#R.hats-2)
 for i,c in ipairs(cards) do
  local id=start+i-1
  local h=R.hats[id]
  c.id=id
  if c.model then c.model:Destroy() end
  c.model=A.hat(c.frame,id,1,d.stitch)
  c.name.Text=h[1]
  c.tier.Text=({"Starter","Uncommon","Rare","Epic","Legendary","Wild","Cosmic","Mythic"})[id]
  c.tier.TextColor3=A.color(({white,lime,cyan,0xFFB7FF,yellow,0xDFFF8B,cyan,0xFFF8B0})[id])
  c.price.Text=d.h==id and "EQUIPPED" or d.owned[id] and "OWNED" or R.money(h[2])
  c.price.TextColor3=A.color(yellow)
  c.card.BackgroundColor3=A.color(({0x68738A,0x1EA570,0x354BE5,0x9338CF,0xF43546,0x348A4D,0x5441CE,0xE93969})[id])
  c.card.UIStroke.Color=A.color(page==id and white or 0x110D1B)
  c.card.UICorner.CornerRadius=UDim.new(.045,0)
  c.card.Size=UDim2.fromScale(.315,page==id and .99 or .91)
  c.card.UIStroke.Thickness=page==id and 4 or 2
  c.active=page==id
 end
end
function U.pick(i) return cards[i].id end
local roster=Instance.new("ScrollingFrame",panel)
roster.Name="Roster" roster.BackgroundTransparency=1 roster.BorderSizePixel=0
roster.Position=UDim2.fromScale(.035,.18) roster.Size=UDim2.fromScale(.93,.56)
roster.ScrollBarThickness=6 roster.Visible=false
local toolbar=box(panel,"Tools",.5,.192,.91,.105)
local search=Instance.new("TextBox",toolbar)
search.Name="Search" search.Size=UDim2.fromScale(.462,1)
search.BackgroundColor3=A.color(0x1C102C) search.TextColor3=A.color(white)
search.ClearTextOnFocus=false search.Text="" search.PlaceholderText="Search animals"
search.PlaceholderColor3=A.color(0xD8C8E8)
search.Font=Enum.Font.FredokaOne search.TextScaled=true
Instance.new("UICorner",search)
Instance.new("UITextSizeConstraint",search).MaxTextSize=22
U.search=search
local filter=box(toolbar,"Filter",.608,.5,.24,1,cyan,true)
local sort=box(toolbar,"Sort",.874,.5,.244,1,lime,true)
Skin.finish(filter,cyan,0x1A8AE0) Skin.finish(sort,0xD65CFF,0x8A12D6)
roster.Position=UDim2.fromScale(.035,.266) roster.Size=UDim2.fromScale(.93,.492)
local empty=ink(box(panel,"Empty",.5,.44,.88,.12),30)
empty.Visible=false empty.Text="Catch an animal to start your collection!"
function U.filters(group,rank,swap,searching)
 filter.Text=group sort.Text=rank and "Top income" or "Default"
 toolbar.Visible=not swap
 empty.Text=(searching or group~="All") and "No matches. Try a different filter." or "Catch an animal to start your collection!"
end
function U.list(all,page,d,sell)
 sale.Visible=false
 if not all then toolbar.Visible=false end
 roster.Visible=all~=nil empty.Visible=all~=nil and #all==0
 title.TextXAlignment=Enum.TextXAlignment.Left
 place(title,.409,.027,.536,.112)
 prev.Position=UDim2.fromScale(-.039,.475)
 nextBtn.Position=UDim2.fromScale(1.039,.475)
 shop.Size=UDim2.fromScale(.965,.561)
 local mobile=gui.AbsoluteSize.X<gui.AbsoluteSize.Y
 if not all then return end
 info.Visible=false view.Visible=false
 if sell and all[page] then
  local v,loc=unpack(all[page])
  sale.Visible=true
  local loss=loc=="Pen" and " • −"..R.money(v.income).."/s" or ""
  sale.Text=v.name..loss.."\n"..(v.locked and "Unlock in Pen first" or (v.k>=4 or v.m>1) and "Rare animal!" or R.money(v.income*30).." sale value")
  sale.Position=UDim2.fromScale(v.locked and .5 or .324,.864)
  buttons[1].Position=UDim2.fromScale(.79,.866)
 end
 roster:ClearAllChildren()
 local h=math.max(76,math.floor(gui.AbsoluteSize.Y*(mobile and .099 or .116)))
 roster.CanvasSize=UDim2.fromOffset(0,#all*h+8)
 for i,item in ipairs(all) do
  local v,loc=item[1],item[2]
  local card=box(roster,"Row"..i,.5,0,.96,0,({0x687A99,0xEFA321,0xBA34EF})[v.m],true)
  card.Size=UDim2.new(.96,0,0,h-10)
  card.Position=UDim2.new(.495,0,0,(i-.5)*h+3)
  shine(card)
  if page==i then card.UIStroke.Color=A.color(yellow) card.UIStroke.Thickness=3 end
  portrait(card,A.animal(nil,v.s,1,v),0,.01,.2,.98,true)
  local n=ink(box(card,"Animal",.45,.29,.48,.34),39)
  n.Text=(v.locked and "♥ " or "")..v.name
  local detail=ink(box(card,"Info",.45,.72,.49,.38),27)
  detail.Text=R.sizes[v.k][1].." "..R.finishes[v.m][1].."  •  "..loc.."\n+"..R.money(v.income).."/s"
  local act=ink(box(card,"Open",.85,.5,.265,.63,sell and 0xF02D29 or 0x188FFF),24)
  act.Text=v.locked and "LOCKED" or page==i and "SELECTED" or sell and "VIEW SALE" or "MANAGE"
  if page==i then act.BackgroundColor3=A.color(0x20AD35) end
 end
 roster.CanvasPosition=Vector2.new(0,math.max(0,(page-2)*h))
end
local model
function U.rotate(t)
 if shop.Visible then
  for _,c in ipairs(cards) do
   local aspect=c.frame.AbsoluteSize.Y/math.max(1,c.frame.AbsoluteSize.X)
   local distance=({4.25,5.3,4.35,5.55,4.8,4.55,4.48,5.17})[c.id]
   local focus=(c.id==5 or c.id==8) and .76 or .37
   c.eye.CFrame=CFrame.lookAt(Vector3.new(0,2.2,distance)*math.max(1,aspect),Vector3.new(0,focus,0))
   local wave=c.active and math.sin(t*2) or 0
   c.model:PivotTo(CFrame.new(0,.08*wave,0)*CFrame.Angles(.08,.76*wave-.37,-.22+.09*wave))
  end
 end
 if model then
  model:PivotTo(CFrame.Angles(0,.7*math.sin(t*1.4)+.23,0))
  camera.CFrame=CFrame.lookAt(Vector3.new(0,3.65,8)*math.max(1,view.AbsoluteSize.Y/math.max(1,view.AbsoluteSize.X)),Vector3.new(0,1.5,0))
 end
end
local special=box(panel,"Details",.5,.48,.91,.68)
for _,b in buttons do b.ZIndex=2 end
local function settingsRows(items)
 for j,label in ipairs({"Music","Sound effects","Reduced motion","Quick throws"}) do
  local row=box(special,"Setting"..j,.5,.125+(j-1)*.25,.98,.211,dark)
  Skin.finish(row,0x67348D,0x35174F)
  Skin.icon(row,({"Music","Sound","Motion","Quick"})[j],.068,.5,.86).Size=UDim2.fromScale(.11,.86)
  local name=ink(box(row,"SettingName",.428,.5,.543,.64),29)
  name.Text=label name.TextXAlignment=Enum.TextXAlignment.Left
  local b=buttons[j]
  place(b,.801,.225+(j-1)*.17,.215,.103)
  b.Text=items[j]:match("(%u+)$")
 end
end
local function dailyCards(d)
 local completed=0
 for j=1,3 do
  local done=d.daily.seen[tostring(j)]
  if done then completed+=1 end
  local card=box(special,"Task"..j,.5+(j-2)*.329,.48,.301,.68,dark)
  Skin.finish(card,done and 0x51C550 or 0x9355CA,done and 0x196B4B or 0x421D68)
  portrait(card,A.animal(nil,j,1),.025,.136,.95,.68,true)
  ink(box(card,"Name",.5,.125,.96,.186),27).Text=R.species[j]
  local status=ink(box(card,"Status",.5,.875,.92,.15),20)
  status.Text=done and "PLACED" or "TO PLACE"
  status.TextColor3=A.color(done and lime or yellow)
 end
 local reward=ink(box(special,"Progress",.56,.93,.81,.137),25)
 reward.Text=d.stitch and "Pink stitches unlocked!" or "Place all three for pink stitches   "..completed.."/3"
 Skin.icon(special,"Gift",.097,.93,.19).Size=UDim2.fromScale(.144,.19)
end
function U.menu(heading,text,object,items,kind,d)
 special:ClearAllChildren()
 local idx=table.find({"Hats","Index","Pen","Settings","Daily"},kind) or (kind=="Sell" and 3 or 2)
 Skin.finish(header,unpack(colors[idx]))
 if tabIcon then tabIcon:Destroy() end
 tabIcon=Skin.icon(header,kind=="Pen" and "Bag" or ({"Hats","Index","Pen","Settings","Daily"})[idx],.074,.43,1.27)
 tabIcon.Size=UDim2.fromScale(.192,1.27)
 prev.Visible=kind~="Daily" and kind~="Slots" and kind~="Dummy"
 nextBtn.Visible=prev.Visible
 if model then model:Destroy() end
 model=object
 if object then object.Parent=view end
 U.panel.Visible=true
 info.Position=UDim2.fromScale(object and .656 or .5,.475)
 info.Size=UDim2.fromScale(object and .424 or .729,.546)
 info.Text=text title.Text=heading
 for j,b in ipairs(buttons) do
  b.Visible=items[j]~=nil
  b.Text=items[j] or ""
  if b.Text:match(" OFF$") or b.Text:match("sale") or b.Text:match("^Sell") then Skin.finish(b,red,0xD6123A)
  elseif j==1 or b.Text:match(" ON$") then Skin.finish(b,lime,0x20D414)
  elseif j==3 then Skin.finish(b,0xD65CFF,0x8A12D6)
  else Skin.finish(b,cyan,0x1A8AE0) end
  local stride=math.min(.95/math.max(1,#items),.32)
  place(b,.5+(j-(#items+1)/2)*stride,.866,stride-.02,.142)
 end
 view.ImageColor3=A.color(white)
 if kind=="Index" then
  local count=0
  for _,species in R.species do if d.index[species] then count+=1 end end
  local track=box(special,"Discovery",.5,.829,.88,.099,0x1C102C)
  local fill=box(track,"Progress",0,.5,count/#R.species,1,lime)
  fill.AnchorPoint=Vector2.new(0,.5) fill.Visible=count>0
  Skin.finish(fill,lime,0x20D414)
  ink(box(track,"Count",.5,.5,.92,.96),21).Text=count.." / "..#R.species.." discovered"
  if text:find("Unseen",1,true) then
   view.ImageColor3=A.color(0x160D24)
   info.Text=text:gsub("^[^•]+","??? ")
  end
  place(info,.68,.424,.472,.452)
  view.Position=UDim2.fromScale(.087,.13)
  view.Size=UDim2.fromScale(.36,.5)
 elseif kind=="Settings" and #items==4 then
  info.Visible=false settingsRows(items)
 elseif kind=="Daily" then
  info.Visible=false dailyCards(d)
 end
end
return U
