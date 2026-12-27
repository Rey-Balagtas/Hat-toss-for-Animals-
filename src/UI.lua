local A=require(script.Parent.Art)
local R=require(script.Parent.Rules)
local U={}
local dark,white,yellow,lime,cyan,red=0x211A48,0xFFFCED,0xFFC539,0x72FFD1,0x69DFFE,0xFC4866
local gui=Instance.new("ScreenGui")
gui.Name="HatThrowUI" gui.ResetOnSpawn=false gui.DisplayOrder=5
gui.Parent=game.Players.LocalPlayer:WaitForChild("PlayerGui")
U.gui=gui
local function box(parent,name,x,y,w,h,bg,button)
 local l=Instance.new(button and "TextButton" or "TextLabel")
 l.Name=name l.AnchorPoint=Vector2.new(.5,.5) l.Position=UDim2.fromScale(x,y)
 l.Size=UDim2.fromScale(w,h) l.BackgroundTransparency=bg and .04 or 1
 l.BackgroundColor3=A.color(bg or dark) l.TextColor3=A.color(white)
 l.Text="" l.Font=Enum.Font.FredokaOne l.TextScaled=true l.TextWrapped=true
 l.TextStrokeColor3=A.color(dark) l.TextStrokeTransparency=.08
 local t=Instance.new("UITextSizeConstraint",l) t.MaxTextSize=button and 23 or 32
 if bg then
  Instance.new("UICorner",l).CornerRadius=UDim.new(.21,0)
  local stroke=Instance.new("UIStroke",l) stroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
  stroke.Color=A.color(dark) stroke.Thickness=2.6
 end
 if button then
  local s=Instance.new("UIScale",l)
  l.InputBegan:Connect(function(input)
   if input.UserInputType.Name=="MouseButton1" or input.UserInputType.Name=="Touch" then s.Scale=.92 end
  end)
  l.InputEnded:Connect(function() game.TweenService:Create(s,TweenInfo.new(.2,Enum.EasingStyle.Back),{Scale=1}):Play() end)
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
 label.Font=Enum.Font.GothamBlack
 local stroke=Instance.new("UIStroke",label)
 stroke.Color=A.color(0x100D19) stroke.Thickness=math.clamp(gui.AbsoluteSize.Y/250,1.4,4)
 return label
end
local function shine(o)
 local g=Instance.new("UIGradient",o)
 g.Rotation=65
 g.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.new(1,1,1)),ColorSequenceKeypoint.new(.5,Color3.new(.94,.98,1)),ColorSequenceKeypoint.new(1,Color3.new(.42,.48,.79))})
 o.UIStroke.Color=A.color(0x110D1B) o.UIStroke.Thickness=3
 o.UICorner.CornerRadius=UDim.new(.21,0)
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
 p.Font=Enum.Font.GothamBlack
 p.TextColor3=A.color(color)
 return p
end
U.cash=patch(U.hud,"Money",.122,.098,.215,.096,lime)
U.range=patch(U.hud,"Range",.122,.195,.215,.068,yellow)
U.goal=patch(U.hud,"Objective",.5,.079,.46,.077,white)
U.goal.UIStroke.Color=A.color(0x9473FF)
U.collection=patch(U.hud,"Found",.774,.079,.069,.066,cyan)
local progress=box(U.hud,"Journey",.5,.139,.4,.016,dark)
U.progress=box(progress,"Fill",0,.5,.5,1,0xFFCC46)
U.progress.AnchorPoint=Vector2.new(0,.5) U.progress.UIStroke.Enabled=false
U.progress.UICorner.CornerRadius=UDim.new(1,0)
local function resize()
 local portrait=gui.AbsoluteSize.Y>gui.AbsoluteSize.X
 U.cash.Size=UDim2.fromScale(portrait and .3 or .215,portrait and .071 or .096)
 U.cash.Position=UDim2.fromScale(portrait and .17 or .122,portrait and .17 or .098)
 U.range.Size=UDim2.fromScale(portrait and .3 or .215,portrait and .049 or .068)
 U.range.Position=UDim2.fromScale(portrait and .17 or .122,portrait and .24 or .195)
 U.goal.Size=UDim2.fromScale(portrait and .7 or .46,portrait and .057 or .077)
 U.goal.Position=UDim2.fromScale(portrait and .375 or .5,portrait and .051 or .079)
 progress.Position=UDim2.fromScale(portrait and .375 or .5,portrait and .096 or .139)
 progress.Size=UDim2.fromScale(portrait and .6 or .4,.012)
 U.collection.Size=UDim2.fromScale(portrait and .18 or .12,portrait and .044 or .066)
 U.collection.Position=UDim2.fromScale(portrait and .875 or .797,portrait and .17 or .079)
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize) resize()
for i,name in ipairs({"Hats","Index","Pen","Settings"}) do
 local l=box(U.hud,name,i<3 and .067 or .933,({.42,.61,.49,.095})[i],.122,i==4 and .082 or .145,({0xFC5369,0x18BEE3,0xBE65FF,0x675AB9})[i],true)
 Instance.new("UIAspectRatioConstraint",l).AspectRatio=1
 shine(l)
 if i==1 then portrait(l,A.hat(nil,1,1),0,0,1,.83,false)
 elseif i==3 then portrait(l,A.animal(nil,2,1),0,0,1,.85,true)
 else
  local icon=A.model(nil,"Patch")
  local function tile(x,y,z,w,h,d,col)
   return A.block(icon,Vector3.new(w,h,d),Vector3.new(x,y,z),col)
  end
  if i==2 then
   tile(0,0,0,1.6,1.86,.36,0x783950)
   tile(0,0,.18,1.49,1.75,.23,0xFFF5BE)
   tile(0,0,.34,1.63,1.88,.14,0xFF653D)
   tile(.63,0,.44,.21,1.87,.09,0xAF323B)
   A.disc(icon,Vector3.new(0,0,.47),.46,.07,yellow,true)
   tile(0,0,.54,.4,.4,.08,white).CFrame*=CFrame.Angles(0,0,.785)
  else
   A.disc(icon,Vector3.zero,.81,.42,white,true)
   A.disc(icon,Vector3.new(0,0,.23),.38,.09,dark,true)
   for j=1,8 do
    tile(0,0,0,.34,.44,.37,white).CFrame=CFrame.Angles(0,0,j*math.pi/4)*CFrame.new(0,.83,0)
   end
  end
  portrait(l,icon,0,0,1,i==4 and 1 or .83,false)
 end
 if i~=4 then ink(box(l,"Caption",.5,.909,1.12,.29),30).Text=({"HATS","INDEX","PEN"})[i] end
end
U.arrow=box(U.hud,"Guide",.5,.32,.11,.1)
U.arrow.TextColor3=A.color(yellow) U.arrow.Text="▼"
U.prompt=box(U.hud,"Interact",.5,.823,.42,.117,yellow,true)
shine(U.prompt)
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
 U.confirm.BackgroundColor3=A.color(perfect and 0x25CD91 or yellow)
end
U.back=box(U.picker,"Back",.155,.925,.17,.085,red,true)
U.confirm=box(U.picker,"Throw",.824,.925,.245,.093,yellow,true)
ink(U.back,32) ink(U.confirm,32)
U.hint=box(U.picker,"Help",.473,.925,.392,.073,dark)
U.training=group("Training")
U.power=box(U.training,"Power",.5,.11,.45,.113,dark)
U.power.TextColor3=A.color(cyan)
local track=box(U.training,"Track",.5,.19,.4,.029,dark)
U.bar=Instance.new("Frame",track) U.bar.BackgroundColor3=A.color(cyan) U.bar.BorderSizePixel=0
U.boost=box(U.training,"Boost",.5,.716,.48,.09,0x1799BA,true)
U.stop=box(U.training,"Stop",.5,.856,.33,.136,red,true)
U.stop.Text="STOP"
U.cinema=group("Cinema")
U.shade=box(U.cinema,"Dim",.5,.5,1,1)
U.shade.BackgroundTransparency=.45
local palette={0x5AF99B,0x4EEAFF,0x5B9CFF,0xBD79FF,0xFF64B8,0xFFD435,0xFF9242,0xFD5283,0xFFF8AD}
U.die=box(U.cinema,"LuckRoll",.5,.49,1,.87)
local heading=box(U.die,"LuckTitle",.5,.12,.76,.24)
heading.UITextSizeConstraint.MaxTextSize=126
local strip=box(U.die,"Reel",.5,.61,1,.56)
strip.ClipsDescendants=true
local patches={}
for i=1,18 do
 local card=box(strip,"Patch"..i,.5,.5,.128,.77,0x182449)
 local thread=box(card,"Seam",.5,.5,.87,.9)
 local outline=Instance.new("UIStroke",thread)
 outline.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
 outline.Thickness=3
 Instance.new("UICorner",thread).CornerRadius=UDim.new(.15,0)
 local badge=box(card,"Star",.5,.21,.7,.28)
 badge.Text="★"
 local value=box(card,"Multiplier",.5,.62,.86,.46)
 value.UITextSizeConstraint.MaxTextSize=93
 patches[i]={card,badge,value,outline}
end
local pointer=box(U.die,"Selector",.5,.305,.11,.16)
pointer.Text="▼" pointer.TextColor3=A.color(yellow)
function U.roll(v,u,reduced)
 local stop=reduced or u>=1
 local shift=stop and 0 or 10*(1-u)^2
 local n=math.floor(shift+.5)
 heading.Text=v.first and "★  FIRST CATCH  ★" or stop and (v.perfect and "PERFECT  •  ×" or "LUCK  ×")..v.luck or "☘  ROLLING LUCK  ☘"
 heading.TextColor3=A.color(stop and yellow or lime)
 for i,row in ipairs(patches) do
  local offset=i-14
  local k=(offset+(table.find(R.multipliers,v.luck) or 1)-1)%#R.multipliers+1
  local selected=offset==-n
  local color=A.color(palette[k])
  local card,star,value,line=unpack(row)
  card.Visible=not v.first or offset==0
  card.Position=UDim2.fromScale(.5+(offset+shift)*.148,.5)
  card.Size=UDim2.fromScale(v.first and .31 or .128,selected and .95 or .76)
  card.BackgroundColor3=A.color(selected and 0x623994 or 0x182449)
  card.UIStroke.Thickness=selected and 6 or 3 card.UIStroke.Color=color line.Color=color star.TextColor3=color value.TextColor3=color
  value.Text=v.first and "BIG!" or "×"..R.multipliers[k]
 end
 return n
end
U.chip=patch(U.cinema,"Luck",.5,.079,.38,.079,lime)
U.chip.UITextSizeConstraint.MaxTextSize=90
U.chip.TextColor3=A.color(lime)
U.word=box(U.cinema,"Callout",.5,.807,.68,.146)
U.word.UITextSizeConstraint.MaxTextSize=106 U.word.Rotation=-5
U.name=box(U.cinema,"Name",.5,.735,.93,.09)
U.name.UITextSizeConstraint.MaxTextSize=83
U.size=box(U.cinema,"Size",.5,.12,.78,.094)
U.pay=box(U.cinema,"Income",.5,.829,.48,.079)
U.pay.TextColor3=A.color(lime)
U.odds=box(U.cinema,"Odds",.5,.206,.64,.062)
U.size.UITextSizeConstraint.MaxTextSize=105
U.pay.UITextSizeConstraint.MaxTextSize=46
U.odds.UITextSizeConstraint.MaxTextSize=64
for _,label in ipairs({U.name,U.size,U.pay,U.odds,U.word,heading}) do
 local stroke=Instance.new("UIStroke",label)
 stroke.Color=A.color(0x151330)
 stroke.Thickness=math.clamp(workspace.CurrentCamera.ViewportSize.Y/185,1.4,6)
end
local prize=box(U.cinema,"RewardRibbon",.5,.793,.64,.175,dark)
prize.Visible=false
prize.UIStroke.Color=A.color(yellow)
prize.UIStroke.Thickness=3
U.name.Parent=prize U.name.Size=UDim2.fromScale(.94,.4) U.name.Position=UDim2.fromScale(.5,.31)
U.pay.Parent=prize U.pay.Size=UDim2.fromScale(.92,.31) U.pay.Position=UDim2.fromScale(.5,.731)
U.prize=prize
local pop=Instance.new("UIScale",U.size)
function U.reward(v,u,reduced)
 local tier=R.sizes[v.k]
 local rare=v.m>1 or v.k>=4
 prize.Visible=true
 prize.UIStroke.Color=A.color(v.m==2 and yellow or v.m==3 and 0xD581FF or tier[4])
 U.chip.Visible=false
 U.size.Text=v.m==3 and "RAINBOW JACKPOT!" or v.m==2 and "GOLD CATCH!" or v.perfect and "PERFECT THROW!" or v.first and "FIRST CATCH!" or "CAUGHT!"
 U.size.TextColor3=v.m==3 and Color3.fromHSV((.53+(reduced and 0 or .28*math.sin(u*4)))%1,.57,1) or A.color(v.m==2 and yellow or tier[4])
 pop.Scale=reduced and 1 or 1+.23*math.sin(math.pi*math.clamp((u-7.64)/.43,0,1))
 U.name.Text=string.upper(tier[1].." "..(v.m>1 and R.finishes[v.m][1].." " or "")..v.name)
 U.name.TextColor3=A.color(rare and (v.m==2 and yellow or cyan) or white)
 U.pay.Text=(v.demo and "VALUE  " or "PLACE TO EARN  ")..R.money(v.income).."/s"
 U.odds.Text=(v.demo and "PREVIEW  •  " or "")..(v.first and "FIRST CATCH" or v.odds and "≈ 1 IN "..v.odds.."  AT ×"..v.luck or "NO REWARD")
end
U.skip=box(U.cinema,"Skip",.903,.929,.154,.09,dark,true) U.skip.Text="SKIP"
U.bars=group("Entry")
for _,y in ipairs({.03,.97}) do box(U.bars,"Bar",.5,y,1,.06).BackgroundTransparency=0 end
U.toast=box(gui,"Notice",.5,.284,.68,.077)
U.toast.TextColor3=A.color(yellow) U.toast.ZIndex=6
U.panel=group("Menu")
local blur=Instance.new("BlurEffect",workspace.CurrentCamera) blur.Size=12 blur.Enabled=false
U.panel:GetPropertyChangedSignal("Visible"):Connect(function() blur.Enabled=U.panel.Visible end)
local panel=box(U.panel,"Panel",.5,.5,.82,.85,dark)
panel.Active=true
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
for _,b in ipairs(buttons) do ink(b,32) shine(b) end
local shop=box(panel,"Collection",.5,.46,.76,.56)
local header=box(panel,"ShopHeader",.5,.088,1,.176,0x248CC5)
header.ZIndex=1
title.ZIndex=2 close.ZIndex=2
header.UICorner.CornerRadius=UDim.new(.09,0)
title.UITextSizeConstraint.MaxTextSize=40
for _,b in ipairs({close,prev,nextBtn}) do b.UITextSizeConstraint.MaxTextSize=46 end
shine(header) shine(close) ink(title,52)
local cards={}
for i=1,3 do
 local card=box(shop,"Pick"..i,.5+(i-2)*.337,.5,.308,.91,dark,true)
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
 shop.Visible=page~=nil header.Visible=shop.Visible
 panel.UICorner.CornerRadius=UDim.new(page and .035 or .09,0)
 panel.Size=page and UDim2.fromScale(.74,.72) or UDim2.fromScale(.82,.85)
 if page and workspace.CurrentCamera.ViewportSize.X<workspace.CurrentCamera.ViewportSize.Y then panel.Size=UDim2.fromScale(.97,.54) end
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
  c.card.BackgroundColor3=A.color(({0x138BC9,0x1EA570,0x354BE5,0x9338CF,0xF46435,0x348A4D,0x5441CE,0xE93969})[id])
  c.card.UIStroke.Color=A.color(page==id and white or 0x110D1B)
  c.card.UICorner.CornerRadius=UDim.new(.045,0)
  c.card.Size=UDim2.fromScale(.315,page==id and .99 or .91)
  c.card.UIStroke.Thickness=page==id and 4 or 2
  if not c.card:FindFirstChildOfClass("UIGradient") then
   local gradient=Instance.new("UIGradient",c.card)
   gradient.Rotation=90
   gradient.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.new(1,1,1)),ColorSequenceKeypoint.new(.68,Color3.new(.89,.94,1)),ColorSequenceKeypoint.new(1,Color3.new(.35,.4,.6))})
  end
  c.active=page==id
 end
end
function U.pick(i) return cards[i].id end
local roster=Instance.new("ScrollingFrame",panel)
roster.Name="Roster" roster.BackgroundTransparency=1 roster.BorderSizePixel=0
roster.Position=UDim2.fromScale(.035,.18) roster.Size=UDim2.fromScale(.93,.56)
roster.ScrollBarThickness=6 roster.Visible=false
local empty=ink(box(panel,"Empty",.5,.44,.88,.12),30)
empty.Visible=false empty.Text="Catch an animal to start your collection!"
function U.list(all,page,d,sell)
 roster.Visible=all~=nil empty.Visible=all~=nil and #all==0
 header.Visible=true
 header.BackgroundColor3=A.color(all and 0x18A88F or shop.Visible and 0x8249EB or 0x217EDA)
 title.TextXAlignment=header.Visible and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center
 title.Position=UDim2.fromScale(header.Visible and .45 or .5,.09)
 title.Size=UDim2.fromScale(.82,.116)
 panel.BackgroundColor3=A.color(0x211A48)
 panel.UIStroke.Color=A.color(0x100D18)
 panel.UICorner.CornerRadius=UDim.new(.047,0)
 prev.Position=UDim2.fromScale(header.Visible and -.053 or .078,.5)
 nextBtn.Position=UDim2.fromScale(header.Visible and 1.053 or .922,.5)
 shop.Size=UDim2.fromScale(.965,.561)
 if not shop.Visible and not all then return end
 local mobile=gui.AbsoluteSize.X<gui.AbsoluteSize.Y
 panel.Size=UDim2.fromScale(mobile and .83 or all and .56 or .7,mobile and .59 or .81)
 if not all then return end
 info.Visible=false view.Visible=false
 roster:ClearAllChildren()
 local h=math.max(76,math.floor(gui.AbsoluteSize.Y*(mobile and .099 or .116)))
 roster.CanvasSize=UDim2.fromOffset(0,#all*h+8)
 for i,item in ipairs(all) do
  local v,loc=item[1],item[2]
  local card=box(roster,"Row"..i,.5,0,.96,0,({0x687A99,0xEFA321,0xBA34EF})[v.m],true)
  card.Size=UDim2.new(.96,0,0,h-10)
  card.Position=UDim2.new(.495,0,0,(i-.5)*h+3)
  shine(card)
  if page==i then card.UIStroke.Color=A.color(white) end
  portrait(card,A.animal(nil,v.s,1,v),0,.01,.2,.98,true)
  local n=ink(box(card,"Animal",.45,.29,.48,.34),39)
  n.Text=(v.locked and "♥ " or "")..v.name
  local detail=ink(box(card,"Info",.45,.72,.49,.38),27)
  detail.Text=R.sizes[v.k][1].." "..R.finishes[v.m][1].."  •  "..loc.."\n+"..R.money(v.income).."/s"
  local act=ink(box(card,"Open",.85,.5,.265,.63,sell and 0xF02D29 or 0x188FFF),24)
  act.Text=page==i and "SELECTED" or sell and "VIEW SALE" or "MANAGE"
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
function U.menu(heading,text,object,items)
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
  b.Position=UDim2.fromScale(.5+(j-(#items+1)/2)*.235,.86)
 end
end
return U
